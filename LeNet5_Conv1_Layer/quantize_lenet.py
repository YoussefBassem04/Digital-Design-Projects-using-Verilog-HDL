import os

import torch
import torch.nn.functional as F
import torchvision.transforms as transforms
from torchvision import datasets

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
OUTPUT_DIR = "verilog_data"
CHECKPOINT = "lenet5_mnist.pth"

# Fixed-point format: signed Q12.20 (1 sign bit + 11 integer bits + 20 fractional bits)
INT_BITS = 12        # includes the sign bit
FRAC_BITS = 20
TOTAL_BITS = INT_BITS + FRAC_BITS   # 32
SCALE_FACTOR = 2 ** FRAC_BITS

MAX_INT = (1 << (TOTAL_BITS - 1)) - 1
MIN_INT = -(1 << (TOTAL_BITS - 1))

# Rounding used when re-quantizing after each layer. Match your RTL:
#   "round" = round to nearest, "floor" = truncate toward -inf (plain arithmetic shift right)
ROUNDING = "round"

# Map the checkpoint's key names to the names used below
KEY_MAP = {
    "features.0": "model.0",
    "features.3": "model.3",
    "features.6": "model.6",
    "classifier.1": "model.9",
    "classifier.3": "model.11",
}


# ---------------------------------------------------------------------------
# Fixed-point helpers
# ---------------------------------------------------------------------------
def to_int(x):
    """Float tensor -> saturated fixed-point integer tensor (int64 holding 32-bit values)."""
    scaled = x * SCALE_FACTOR
    scaled = torch.floor(
        scaled) if ROUNDING == "floor" else torch.round(scaled)
    return torch.clamp(scaled, MIN_INT, MAX_INT).to(torch.int64)


def quantize(x):
    """Snap a float tensor onto the Q12.20 grid (with saturation). Stays float64."""
    return to_int(x).to(torch.float64) / SCALE_FACTOR


def int_to_bin(v):
    """Signed int -> two's-complement TOTAL_BITS binary string."""
    return format(int(v) & ((1 << TOTAL_BITS) - 1), f"0{TOTAL_BITS}b")


def quantize_to_fixed_point(value):
    """Python float -> two's-complement binary string in Q12.20."""
    return int_to_bin(to_int(torch.tensor(value, dtype=torch.float64)).item())


# ---------------------------------------------------------------------------
# File output
# ---------------------------------------------------------------------------
def write_values(tensor, filepath):
    ints = to_int(tensor.detach().to(torch.float64).flatten()).tolist()
    with open(filepath, "w") as f:
        for v in ints:
            f.write(int_to_bin(v) + "\n")
    print(f"Saved: {filepath}")


def save_tensor_to_text(tensor, filename_prefix, output_dir=OUTPUT_DIR):
    """
    Saves each channel of a >=3D tensor (with spatial dims > 1) as its own file;
    otherwise saves the whole tensor to a single file.
    """
    os.makedirs(output_dir, exist_ok=True)

    if tensor.ndim >= 3 and tensor.shape[-1] > 1 and tensor.shape[-2] > 1:
        for i, channel in enumerate(tensor):
            write_values(channel, os.path.join(
                output_dir, f"{filename_prefix}_ch{i}.txt"))
    else:
        write_values(tensor, os.path.join(
            output_dir, f"{filename_prefix}.txt"))


def quantize_state_dict(state_dict):
    """Saves all weights and biases of the (remapped) state_dict."""
    for key, value in state_dict.items():
        save_tensor_to_text(value, key)


# ---------------------------------------------------------------------------
# Layers (each output is re-quantized, like a hardware datapath would do)
# ---------------------------------------------------------------------------
def fixed_point_conv(input_image, weights, bias, output_filename, padding):
    x = quantize(input_image)
    w = quantize(weights)
    b = quantize(bias)

    if x.dim() == 3:
        x = x.unsqueeze(0)  # [N, C, H, W]

    out = F.conv2d(x, w, b, stride=1, padding=padding).squeeze(0)
    out = quantize(out)
    save_tensor_to_text(out, output_filename)
    return out


def fixed_point_relu(tensor):
    return torch.clamp(tensor, min=0)


def fixed_point_pooling(feature_map, output_filename, kernel_size=2, stride=2):
    out = F.max_pool2d(feature_map.unsqueeze(
        0), kernel_size=kernel_size, stride=stride).squeeze(0)
    save_tensor_to_text(out, output_filename)
    return out


def fixed_point_fc(input_vector, weights, bias, output_filename):
    x = quantize(input_vector)
    w = quantize(weights)
    b = quantize(bias)

    out = quantize(F.linear(x, w, b))
    save_tensor_to_text(out, output_filename)
    return out


# ---------------------------------------------------------------------------
# Network
# ---------------------------------------------------------------------------
def remap_keys(state_dict):
    """Rename checkpoint keys (layer1.0.weight -> model.0.weight, ...) and cast to float64."""
    new_sd = {}
    for k, v in state_dict.items():
        for old, new in KEY_MAP.items():
            if k.startswith(old + "."):
                k = new + k[len(old):]
                break
        new_sd[k] = v.to(torch.float64)
    return new_sd


def process_lenet5(state_dict, input_image):
    quantize_state_dict(state_dict)
    input_image = input_image.to(torch.float64)

    # Conv1 -> ReLU -> Pool   (input is 28x28, padding=2 gives 32x32 effective)
    conv1 = fixed_point_conv(
        input_image, state_dict["model.0.weight"], state_dict["model.0.bias"], "conv1_output", 2)
    relu1 = fixed_point_relu(conv1)
    pool1 = fixed_point_pooling(relu1, "pool1_output")

    # Conv2 -> ReLU -> Pool
    conv2 = fixed_point_conv(
        pool1, state_dict["model.3.weight"], state_dict["model.3.bias"], "conv2_output", 0)
    relu2 = fixed_point_relu(conv2)
    pool2 = fixed_point_pooling(relu2, "pool2_output")

    # Conv3 -> ReLU
    conv3 = fixed_point_conv(
        pool2, state_dict["model.6.weight"], state_dict["model.6.bias"], "conv3_output", 0)
    relu3 = fixed_point_relu(conv3)

    # Flatten
    flattened = relu3.reshape(-1)
    save_tensor_to_text(flattened, "flattened_output")

    # FC1 -> ReLU
    fc1 = fixed_point_fc(
        flattened, state_dict["model.9.weight"], state_dict["model.9.bias"], "fc1_output")
    relu_fc1 = fixed_point_relu(fc1)

    # FC2 (logits)
    fc2 = fixed_point_fc(
        relu_fc1, state_dict["model.11.weight"], state_dict["model.11.bias"], "fc2_output")

    print("Fixed-Point LeNet-5 Execution Complete! All outputs saved.")
    return fc2


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
if __name__ == "__main__":
    state_dict = remap_keys(torch.load(CHECKPOINT, map_location="cpu"))

    transform = transforms.Compose([transforms.ToTensor()])
    mnist_test = datasets.MNIST(
        root="./datasets", train=False, download=True, transform=transform)

    index = 0  # change to pick a different test image
    image_tensor, label = mnist_test[index]

    # Padded 32x32 copy of the input (for hardware that expects a pre-padded image)
    padded_image = F.pad(image_tensor, (2, 2, 2, 2), mode="constant", value=0)
    save_tensor_to_text(padded_image, "input_padded")

    logits = process_lenet5(state_dict, image_tensor)

    print("Label:", label)
    print("Fixed-point prediction:", int(torch.argmax(logits)))
