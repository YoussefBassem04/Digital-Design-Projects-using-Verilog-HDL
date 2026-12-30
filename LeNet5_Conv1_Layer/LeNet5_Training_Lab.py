import random
from pathlib import Path

import torch
from torch import nn
from torch.utils.data import DataLoader
from torchvision import datasets, transforms


class LeNet5(nn.Module):

    def __init__(self):
        super().__init__()
        self.features = nn.Sequential(
            nn.Conv2d(in_channels=1, out_channels=6, kernel_size=5, stride=1),
            nn.ReLU(),
            nn.MaxPool2d(kernel_size=2, stride=2),
            nn.Conv2d(in_channels=6, out_channels=16, kernel_size=5, stride=1),
            nn.ReLU(),
            nn.MaxPool2d(kernel_size=2, stride=2),
            nn.Conv2d(in_channels=16, out_channels=120,
                      kernel_size=5, stride=1),
            nn.ReLU(),
        )
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Linear(120, 84),
            nn.ReLU(),
            nn.Linear(84, 10),
        )

    def forward(self, x):
        x = self.features(x)
        # Raw logits; CrossEntropyLoss includes softmax.
        return self.classifier(x)


def build_loaders(data_dir, batch_size):
    # MNIST is 28x28. Two zero pixels on each side produce the required 32x32.
    transform = transforms.Compose([
        transforms.Pad(2, fill=0),
        transforms.ToTensor(),  # [0, 255] uint8 -> [0.0, 1.0] float32
    ])
    train_ds = datasets.MNIST(
        root=data_dir, train=True, download=True, transform=transform
    )
    test_ds = datasets.MNIST(
        root=data_dir, train=False, download=True, transform=transform
    )
    train_loader = DataLoader(train_ds, batch_size=batch_size, shuffle=True)
    test_loader = DataLoader(test_ds, batch_size=batch_size)
    return train_loader, test_loader


def train_one_epoch(model, loader, loss_fn, optimizer, epoch):
    model.train()
    total_loss, correct, total = 0.0, 0, 0
    for batch_num, (images, labels) in enumerate(loader, start=1):

        predictions = model(images)              # Forward pass
        loss = loss_fn(predictions, labels)       # Cross-entropy
        optimizer.zero_grad(set_to_none=True)    # Clear old gradients
        loss.backward()                          # Backpropagation
        optimizer.step()                         # SGD weight update

        batch_size = labels.size(0)
        total_loss += loss.item() * batch_size
        correct += (predictions.argmax(dim=1) == labels).sum().item()
        total += batch_size

        if batch_num % 100 == 0:
            print(
                f"  Epoch {epoch:02d} | Batch {batch_num:04d}/{len(loader):04d} | "
                f"Batch loss: {loss.item():.4f} | "
                f"Train accuracy (so far): {100.0 * correct / total:.2f}%",
                flush=True,
            )
    return total_loss / total, 100.0 * correct / total


@torch.inference_mode()
def evaluate(model, loader, loss_fn):
    model.eval()
    total_loss, correct, total = 0.0, 0, 0
    for images, labels in loader:
        predictions = model(images)
        total_loss += loss_fn(predictions, labels).item() * labels.size(0)
        correct += (predictions.argmax(dim=1) == labels).sum().item()
        total += labels.size(0)
    return total_loss / total, 100.0 * correct / total


def main():
    batch_size = 32
    epochs = 10
    random.seed(42)
    torch.manual_seed(42)

    model = LeNet5()
    print(
        f"Trainable parameters: {sum(p.numel() for p in model.parameters()):,}")

    train_loader, test_loader = build_loaders("./datasets", batch_size)
    loss_fn = nn.CrossEntropyLoss()
    optimizer = torch.optim.SGD(model.parameters(), lr=0.01, momentum=0.9)

    print(f"Training samples: {len(train_loader.dataset):,} | "
          f"Test samples: {len(test_loader.dataset):,}")
    print(f"Mini-batch size: {batch_size} | Epochs: {epochs} | "
          f"Loss: CrossEntropyLoss | Optimizer: SGD\n")

    for epoch in range(1, epochs + 1):
        train_loss, train_acc = train_one_epoch(
            model, train_loader, loss_fn, optimizer, epoch
        )
        test_loss, test_acc = evaluate(model, test_loader, loss_fn)
        print(
            f"Epoch {epoch:02d}/{epochs:02d} | "
            f"Train loss: {train_loss:.4f} | Train acc: {train_acc:.2f}% | "
            f"Test loss: {test_loss:.4f} | Test acc: {test_acc:.2f}%\n",
            flush=True,
        )

    # Store weights, not the Python module, for portability.
    output_path = Path("lenet5_mnist.pth")
    torch.save(model.state_dict(), output_path)
    print(f"Saved trained LeNet-5 weights: {output_path.resolve()}")
    print(f"Final test accuracy: {test_acc:.2f}%")
    if test_acc >= 98.0:
        print("PASS: Accuracy requirement (>= 98%) achieved.")
    else:
        print("BELOW TARGET: Accuracy requirement (>= 98%) not yet achieved.")
        print("Try another random seed or tune the SGD learning rate if needed.")


if __name__ == "__main__":
    main()
