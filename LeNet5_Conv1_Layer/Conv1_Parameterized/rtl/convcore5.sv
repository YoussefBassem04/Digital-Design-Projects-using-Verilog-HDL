// Five column accumulators; 5 rows per window, one MAC per clock.
// Rows, ROM address and pixel data presented together before a rising edge.
// Stage 1: input/ROM register. Stages 2-6: 5 accumulated products per lane.
// Stages 7-9: 3-cycle tree. Bias stage is in conv1_channel_top (stage 10).
// No FSM. External controller/testbench supplies row_valid, row_first, row_last.
module convcore5 #(
    parameter integer CHANNEL = 0,
    parameter bit USE_BRAM = 1'b0
)(
    input logic clk, rst,
    input logic row_valid, row_first, row_last,
    input logic [2:0] row_index,
    input logic signed [159:0] row_pixels,
    output logic out_valid,
    output logic signed [47:0] sum_raw
);
    localparam integer K_CONST = (CHANNEL < 3) ? 3 : 2;

    // Stage 1: synchronous ROM and pixels/control registered on SAME edge.
    logic [104:0] coeff_q;
    logic signed [159:0] pixels_q;
    logic valid_q, first_q, last_q;
    conv1_coeff_rom #(.CHANNEL(CHANNEL), .USE_BRAM(USE_BRAM)) rom (
        .clk(clk), .addr(row_index), .coeff_q(coeff_q)
    );
    always_ff @(posedge clk) begin
        if (rst) begin
            pixels_q <= '0;
            valid_q <= 1'b0;
            first_q <= 1'b0;
            last_q <= 1'b0;
        end else begin
            pixels_q <= row_pixels;
            valid_q <= row_valid;
            first_q <= row_valid && row_first;
            last_q <= row_valid && row_last;
        end
    end

    // Stages 2..6: one complete MAC per valid row per DSP lane.
    logic signed [47:0] accum [0:4];
    for (genvar j=0; j<5; j++) begin : lane
        wire signed [17:0] wh = $signed(coeff_q[j*21+3 +: 18]);
        wire signed [2:0]  rem = $signed(coeff_q[j*21 +: 3]);
        mult_acc_1stage #(.FIXED_K(K_CONST)) mac (
            .clk(clk), .rst(rst), .en(valid_q), .first(first_q),
            .Xq(pixels_q[j*32 +: 32]), .WH(wh), .R(rem),
            .accum(accum[j])
        );
    end

    // last_q rises on stage 1 of the fifth row; one edge later
    // last_mac_q rises while the last row reaches the accumulators.
    logic last_mac_q, reduce2_en, reduce3_en;
    logic signed [47:0] s01, s23, s4, s0123, s4_d;
    always_ff @(posedge clk) begin
        if (rst) begin
            last_mac_q <= 1'b0;
            reduce2_en <= 1'b0;
            reduce3_en <= 1'b0;
            s01 <= '0; s23 <= '0; s4 <= '0;
            s0123 <= '0; s4_d <= '0;
            sum_raw <= '0; out_valid <= 1'b0;
        end else begin
            last_mac_q <= last_q;
            reduce2_en <= last_mac_q;
            reduce3_en <= reduce2_en;
            out_valid <= reduce3_en;
            // Stage 7: captures *completed* five MAC accumulators.
            if (last_mac_q) begin
                s01 <= accum[0] + accum[1];
                s23 <= accum[2] + accum[3];
                s4 <= accum[4];
            end
            // Stage 8
            if (reduce2_en) begin
                s0123 <= s01 + s23;
                s4_d <= s4;
            end
            // Stage 9
            if (reduce3_en) sum_raw <= s0123 + s4_d;
        end
    end
endmodule
