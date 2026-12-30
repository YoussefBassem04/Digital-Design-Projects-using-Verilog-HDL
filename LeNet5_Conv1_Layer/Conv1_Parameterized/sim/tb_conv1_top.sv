`timescale 1ns/1ps
module tb_conv1_top;
    parameter bit IMAGE_USE_BRAM = 1'b0;
    parameter integer IMG_W = 32;
    parameter integer IMG_H = 32;
    parameter integer ACTIVE_CHANNELS = 6;
    localparam integer NWIN=(IMG_W-4)*(IMG_H-4);
    localparam integer INDEX_W=(NWIN<=2)?1:$clog2(NWIN);
    logic clk=1'b0;
    always #5 clk = ~clk;
    logic rst=1'b1, start=1'b0;
    wire busy, done, out_valid;
    wire [INDEX_W-1:0] out_index;
    wire signed [31:0] out_ch0, out_ch1, out_ch2;
    wire signed [31:0] out_ch3, out_ch4, out_ch5;
    wire signed [31:0] out_channel [0:5];
    assign out_channel[0] = out_ch0;
    assign out_channel[1] = out_ch1;
    assign out_channel[2] = out_ch2;
    assign out_channel[3] = out_ch3;
    assign out_channel[4] = out_ch4;
    assign out_channel[5] = out_ch5;
    logic [31:0] golden [0:5][0:NWIN-1];
    integer received=0, errors=0;

    conv1_top #(.IMG_W(IMG_W),.IMG_H(IMG_H),.ACTIVE_CHANNELS(ACTIVE_CHANNELS),
                .IMAGE_USE_BRAM(IMAGE_USE_BRAM), .COEFF_USE_BRAM(1'b0)) dut(
        .clk(clk),.rst(rst),.start(start),.busy(busy),.done(done),
        .out_valid(out_valid),.out_index(out_index),
        .out_ch0(out_ch0), .out_ch1(out_ch1), .out_ch2(out_ch2),
        .out_ch3(out_ch3), .out_ch4(out_ch4), .out_ch5(out_ch5)
    );

    initial begin
        for (integer c=0; c<ACTIVE_CHANNELS; c=c+1) begin
            string fname;
            integer fd;
            fname = $sformatf("vectors/conv_biased_ch%0d_32b.mem", c);
            fd = $fopen(fname, "r");
            if (fd == 0) $fatal(1, "Missing golden file: %s. Run vsim from project root.", fname);
            $fclose(fd);
            $readmemh(fname, golden[c]);
        end
        repeat(5) @(negedge clk);
        rst=0;
        @(negedge clk) start=1;
        @(negedge clk) start=0;
    end

    // Sample at falling edges to avoid races with posedge nonblocking updates.
    always @(negedge clk) begin
        if (!rst && out_valid) begin
            if (received >= NWIN) $fatal(1,"More outputs than NWIN");
            if (out_index !== INDEX_W'(received)) begin
                $display("FAIL index: got %0d expected %0d",out_index,received);
                errors=errors+1;
            end
            for (integer c=0;c<ACTIVE_CHANNELS;c=c+1) begin
                if (out_channel[c] !== golden[c][received]) begin
                    if (errors < 25)
                        $display("FAIL win=%0d ch=%0d got=%h exp=%h",received,c,
                          out_channel[c],golden[c][received]);
                    errors=errors+1;
                end
            end
            if ((received%100)==0) $display("checked window %0d",received);
            received=received+1;
        end
        if (!rst && done) begin
            if (received != NWIN || errors != 0)
                $fatal(1,"FAIL received=%0d errors=%0d",received,errors);
            $display("PASS %0d windows x %0d channels, image BRAM=%0d",NWIN,ACTIVE_CHANNELS,IMAGE_USE_BRAM);
            $stop;
        end
    end
    initial begin
        repeat(NWIN*20+100) @(posedge clk);
        $fatal(1,"TIMEOUT: received=%0d",received);
    end
endmodule
