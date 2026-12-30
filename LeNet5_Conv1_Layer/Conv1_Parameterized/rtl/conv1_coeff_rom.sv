// 5 phases x five 21-bit {WH,R} coefficients per channel.
// Registered output is identical for both ROM variants.
module conv1_coeff_rom #(
    parameter integer CHANNEL = 0,
    parameter bit USE_BRAM = 1'b0
)(
    input  logic         clk,
    input  logic [2:0]   addr,
    output logic [104:0] coeff_q
);
    generate if (USE_BRAM) begin : bram_implementation
        // One 105-bit word every cycle.  On VCU118 this is wider than a
        // RAMB36E2 72-bit SDP port, so >1 block is expected per channel.
        // rom_style requests block ROM, but actual mapping must be inspected.
        if (CHANNEL == 0) begin : ch0
            (* rom_style="block" *) reg [104:0] mem [0:7];
            initial $readmemh("ch0_105b.mem", mem);
            always_ff @(posedge clk) coeff_q <= mem[addr];
        end
        else if (CHANNEL == 1) begin : ch1
            (* rom_style="block" *) reg [104:0] mem [0:7];
            initial $readmemh("ch1_105b.mem", mem);
            always_ff @(posedge clk) coeff_q <= mem[addr];
        end
        else if (CHANNEL == 2) begin : ch2
            (* rom_style="block" *) reg [104:0] mem [0:7];
            initial $readmemh("ch2_105b.mem", mem);
            always_ff @(posedge clk) coeff_q <= mem[addr];
        end
        else if (CHANNEL == 3) begin : ch3
            (* rom_style="block" *) reg [104:0] mem [0:7];
            initial $readmemh("ch3_105b.mem", mem);
            always_ff @(posedge clk) coeff_q <= mem[addr];
        end
        else if (CHANNEL == 4) begin : ch4
            (* rom_style="block" *) reg [104:0] mem [0:7];
            initial $readmemh("ch4_105b.mem", mem);
            always_ff @(posedge clk) coeff_q <= mem[addr];
        end
        else if (CHANNEL == 5) begin : ch5
            (* rom_style="block" *) reg [104:0] mem [0:7];
            initial $readmemh("ch5_105b.mem", mem);
            always_ff @(posedge clk) coeff_q <= mem[addr];
        end
        else begin : invalid_channel
            initial $error("Invalid CHANNEL");
        end
    end else begin : lut_implementation
        // Five compile-time constants per channel (elaboration removes
        // the other channels).  Compiler may use logic, LUT ROM, or muxes.
        logic [104:0] selected;
        always_comb begin
            selected = '0;
            case (CHANNEL)
                0: begin
                    case (addr)
                        3'd0: selected = 105'h1C860500193FAC0F119E3A28042;
                        3'd1: selected = 105'h1BE35D0DB3FA22EC0FAE05BECF5;
                        3'd2: selected = 105'h042B715E74C290D55422464D65F;
                        3'd3: selected = 105'h1E172FF8E6E05B394062A3CC1CB;
                        3'd4: selected = 105'h1AE12DF341C6C65136AE3189707;
                        default: selected = '0;
                    endcase
                end
                1: begin
                    case (addr)
                        3'd0: selected = 105'h1320A1FD8F7FE7B5BD0573A6BD7;
                        3'd1: selected = 105'h188278EC46419F6BBB5125D4671;
                        3'd2: selected = 105'h03DA9549E2428720422475D575A;
                        3'd3: selected = 105'h04935664E699DC0AC85D442F802;
                        3'd4: selected = 105'h1E12FD2095BF314E80E377B4D8B;
                        default: selected = '0;
                    endcase
                end
                2: begin
                    case (addr)
                        3'd0: selected = 105'h02D22D4B69708F713935135EE86;
                        3'd1: selected = 105'h1AFF6937AF5B3AE84B1735D4250;
                        3'd2: selected = 105'h180A6CE81AC28E2A5613CC1B21F;
                        3'd3: selected = 105'h168B54BC262776968EF0F9F1DEA;
                        3'd4: selected = 105'h1B5698DC0A400298CB15FA332BE;
                        default: selected = '0;
                    endcase
                end
                3: begin
                    case (addr)
                        3'd0: selected = 105'h0A70AE169FB765D3EBEC7D993C6;
                        3'd1: selected = 105'h0807291EBE78DBEBEF7B0391826;
                        3'd2: selected = 105'h1FA168193C40783E4430F3A4FAE;
                        3'd3: selected = 105'h1477BE386572E4CC013303E4D79;
                        3'd4: selected = 105'h1562C0AC9EB64C438CC543EC6C0;
                        default: selected = '0;
                    endcase
                end
                4: begin
                    case (addr)
                        3'd0: selected = 105'h19BC58AF4447935408101DB16DF;
                        3'd1: selected = 105'h17CBEFADDF8F246E42E8822E771;
                        3'd2: selected = 105'h18795696C6F6EE55843CF298C30;
                        3'd3: selected = 105'h1A86C8C4EE75954243F50E2D0A9;
                        3'd4: selected = 105'h1A1B16B1EB8E960E3A2C906A8C7;
                        default: selected = '0;
                    endcase
                end
                5: begin
                    case (addr)
                        3'd0: selected = 105'h1F64362BA105D0CBB26E5F9345E;
                        3'd1: selected = 105'h1E663F30CFF5A123B988D039AEF;
                        3'd2: selected = 105'h1BDE1027DDBEC74035925FE94E6;
                        3'd3: selected = 105'h1B557EF74F327E1FF90FC0440BF;
                        3'd4: selected = 105'h1BF9EE666742B346478E40086E8;
                        default: selected = '0;
                    endcase
                end
                default: selected = '0;
            endcase
        end
        always_ff @(posedge clk) coeff_q <= selected;
    end endgenerate
endmodule
