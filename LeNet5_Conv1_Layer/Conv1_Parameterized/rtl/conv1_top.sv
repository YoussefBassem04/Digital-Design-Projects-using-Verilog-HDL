// Configurable Conv1 with 5x5 trained LeNet kernels and fixed Q12.20 arithmetic.
// IMG_W/IMG_H and ACTIVE_CHANNELS are adjustable; kernel size and DSP lanes
// remain 5, because these define the trained coefficients and MAC structure.
// Six named 32-bit outputs are retained for waveform/debug compatibility.
module conv1_top #(
    parameter integer IMG_W = 32,
    parameter integer IMG_H = 32,
    parameter integer ACTIVE_CHANNELS = 6, // 1..6; unused outputs are zero
    parameter bit IMAGE_USE_BRAM = 1'b0,
    parameter bit COEFF_USE_BRAM = 1'b0,
    parameter integer KERNEL = 5,
    parameter integer OUT_W = IMG_W-KERNEL+1,
    parameter integer OUT_H = IMG_H-KERNEL+1,
    parameter integer NWIN = OUT_W*OUT_H,
    parameter integer INDEX_W = (NWIN <= 2) ? 1 : $clog2(NWIN),
    parameter integer ROW_W = (IMG_H <= 2) ? 1 : $clog2(IMG_H),
    parameter integer COL_W = (IMG_W <= 2) ? 1 : $clog2(IMG_W)
)(
    input logic clk, rst, start,
    output logic busy, done, out_valid,
    output logic [INDEX_W-1:0] out_index,
    output logic signed [31:0] out_ch0, out_ch1, out_ch2,
    output logic signed [31:0] out_ch3, out_ch4, out_ch5
);
    logic mem_rd_en,row_valid,row_first,row_last;
    logic [ROW_W-1:0] mem_row;
    logic [COL_W-1:0] mem_col;
    logic [2:0] row_index;
    logic [INDEX_W-1:0] window_index;
    logic signed [159:0] row_pixels;
    logic [5:0] ch_valid;
    logic signed [31:0] ch_q[0:5];

    conv1_fsm #(.IMG_W(IMG_W),.IMG_H(IMG_H),.KERNEL(KERNEL)) u_fsm (
        .clk(clk),.rst(rst),.start(start),.result_valid(ch_valid[0]),
        .mem_rd_en(mem_rd_en),.mem_row(mem_row),.mem_col(mem_col),
        .row_valid(row_valid),.row_first(row_first),.row_last(row_last),
        .row_index(row_index),.window_index(window_index),
        .busy(busy),.done(done)
    );
    conv1_image_rom #(.IMG_W(IMG_W),.IMG_H(IMG_H),
                      .USE_BRAM(IMAGE_USE_BRAM)) u_image (
        .clk(clk),.read_en(mem_rd_en),.img_row(mem_row),
        .start_col(mem_col),.row_pixels(row_pixels)
    );
    for (genvar c=0; c<6; c++) begin: channels
        if(c<ACTIVE_CHANNELS) begin: active
            logic signed [47:0] unused_raw;
            conv1_channel_top #(.CHANNEL(c),.USE_BRAM(COEFF_USE_BRAM)) u_channel (
                .clk(clk),.rst(rst),.row_valid(row_valid),.row_first(row_first),
                .row_last(row_last),.row_index(row_index),.row_pixels(row_pixels),
                .out_valid(ch_valid[c]),.raw_sum(unused_raw),.o_q32(ch_q[c])
            );
        end else begin: inactive
            assign ch_valid[c]=1'b0;
            assign ch_q[c]=32'sd0;
        end
    end
    assign out_ch0=ch_q[0]; assign out_ch1=ch_q[1];
    assign out_ch2=ch_q[2]; assign out_ch3=ch_q[3];
    assign out_ch4=ch_q[4]; assign out_ch5=ch_q[5];
    assign out_valid=ch_valid[0];
    assign out_index=window_index;
`ifndef SYNTHESIS
    initial begin
        assert (ACTIVE_CHANNELS>=1 && ACTIVE_CHANNELS<=6)
            else $fatal(1,"ACTIVE_CHANNELS must be 1..6");
        assert (KERNEL==5 && IMG_W>=5 && IMG_H>=5)
            else $fatal(1,"5x5 kernel and image dimensions >=5 are required");
    end
    always @(posedge clk) if (!rst && out_valid) begin
        for (integer c=1;c<ACTIVE_CHANNELS;c++)
            assert(ch_valid[c]==out_valid)
                else $error("Channel %0d out_valid misaligned",c);
    end
`endif
endmodule
