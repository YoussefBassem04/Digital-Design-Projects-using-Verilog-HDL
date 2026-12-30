// Image stored in five column-interleaved banks, one 32-bit pixel per bank.
// Bank=column%5; address=row*ceil(IMG_W/5)+column/5.
// ROM read is registered, both for LUT and BRAM variants.
module conv1_image_bank #(
    parameter integer BANK = 0,
    parameter bit USE_BRAM = 1'b0,
    parameter integer IMG_W = 32,
    parameter integer IMG_H = 32,
    parameter integer BANK_DEPTH = IMG_H*((IMG_W+4)/5),
    parameter integer ADDR_W = (BANK_DEPTH <= 2) ? 1 : $clog2(BANK_DEPTH)
)(
    input logic clk, en,
    input logic [ADDR_W-1:0] addr,
    output logic [31:0] dout
);
    generate
        if (USE_BRAM) begin: block_rom
            (* rom_style = "block" *) reg [31:0] mem [0:BANK_DEPTH-1];
            if (BANK==0) begin initial $readmemh("image_bank0.mem",mem); end
            else if (BANK==1) begin initial $readmemh("image_bank1.mem",mem); end
            else if (BANK==2) begin initial $readmemh("image_bank2.mem",mem); end
            else if (BANK==3) begin initial $readmemh("image_bank3.mem",mem); end
            else begin initial $readmemh("image_bank4.mem",mem); end
            always_ff @(posedge clk) if(en) dout <= mem[addr];
        end else begin: lut_rom
            (* rom_style = "distributed" *) reg [31:0] mem [0:BANK_DEPTH-1];
            if (BANK==0) begin initial $readmemh("image_bank0.mem",mem); end
            else if (BANK==1) begin initial $readmemh("image_bank1.mem",mem); end
            else if (BANK==2) begin initial $readmemh("image_bank2.mem",mem); end
            else if (BANK==3) begin initial $readmemh("image_bank3.mem",mem); end
            else begin initial $readmemh("image_bank4.mem",mem); end
            always_ff @(posedge clk) if(en) dout <= mem[addr];
        end
    endgenerate
endmodule

module conv1_image_rom #(
    parameter bit USE_BRAM = 1'b0,
    parameter integer IMG_W = 32,
    parameter integer IMG_H = 32,
    parameter integer ROW_W = (IMG_H <= 2) ? 1 : $clog2(IMG_H),
    parameter integer COL_W = (IMG_W <= 2) ? 1 : $clog2(IMG_W),
    parameter integer WORDS_PER_ROW = (IMG_W+4)/5,
    parameter integer BANK_DEPTH = IMG_H*WORDS_PER_ROW,
    parameter integer ADDR_W = (BANK_DEPTH <= 2) ? 1 : $clog2(BANK_DEPTH)
)(
    input logic clk, read_en,
    input logic [ROW_W-1:0] img_row,
    input logic [COL_W-1:0] start_col,
    output logic signed [159:0] row_pixels
);
    logic [ADDR_W-1:0] bank_addr[0:4];
    logic [31:0] bank_data[0:4];
    logic [2:0] bank_sel[0:4];
    integer absolute_col, b;
    always_comb begin
        for (integer i=0; i<5; i++) begin
            bank_addr[i]='0;
            bank_sel[i]='0;
        end
        for (integer n=0; n<5; n++) begin
            absolute_col = int'(start_col)+n;
            b = absolute_col%5;
            bank_addr[b] = int'(img_row)*WORDS_PER_ROW+absolute_col/5;
            bank_sel[n] = b[2:0];
        end
    end
    for (genvar g=0; g<5; g++) begin: banks
        conv1_image_bank #(.BANK(g),.USE_BRAM(USE_BRAM),.IMG_W(IMG_W),
                          .IMG_H(IMG_H),.BANK_DEPTH(BANK_DEPTH),.ADDR_W(ADDR_W)) u_bank (
            .clk(clk),.en(read_en),.addr(bank_addr[g]),.dout(bank_data[g])
        );
    end
    always_comb begin
        row_pixels='0;
        for(integer m=0;m<5;m++)
            row_pixels[m*32+:32]=bank_data[bank_sel[m]];
    end
endmodule
