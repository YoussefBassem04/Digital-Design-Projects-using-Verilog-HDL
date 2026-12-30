`timescale 1ns/1ns
module pwm_timer_tb;

reg        i_clk;
reg        i_rst;
reg        i_wb_cyc;
reg        i_wb_stb;
reg        i_wb_we;
reg [15:0] i_wb_adr;
reg [15:0] i_wb_data;
reg        i_extclk;
reg [15:0] i_DC ;
reg        i_DC_valid;
logic         o_wb_ack;
logic  [15:0] o_wb_data; // addr & counter
logic         o_pwm;

pwm_timer uut (.*);

initial i_clk = 0;
initial i_extclk = 0;

always #10 i_clk = ~i_clk;
always #5 i_extclk = ~i_extclk;


task wb_write(input bit [15:0] addr_tb, input bit [15:0] data_tb);
    i_wb_cyc = 1;
    i_wb_stb = 1;
    i_wb_we = 1;
    i_wb_adr = addr_tb;
    i_wb_data = data_tb;
    @(negedge i_clk);
    
endtask

task wb_read(input bit [15:0] addr_tb);
    i_wb_cyc = 1;
    i_wb_stb = 1;
    i_wb_we = 0;
    i_wb_adr = addr_tb;

    @(negedge i_clk);
    
endtask

task assert_reset();
    i_rst = 1;
    @(negedge i_clk);
    i_rst = 0;
endtask

initial begin
    i_wb_cyc = 0;
    i_wb_stb = 0;
    i_wb_we = 0;
    i_wb_adr = 0;
    i_wb_data = 0; i_DC = 0; i_DC_valid = 0;

    assert_reset;
    // test pwm
    wb_write(0,16'd22); // ctrl_reg
    wb_write(2,16'd2); //divisor
    wb_write(4,16'd10); // period
    wb_write(6,16'd9); // DC
    i_wb_cyc = 0;
    i_wb_stb = 0;
    i_wb_we = 0;
    repeat (100) @(negedge i_clk);

    // test pwm
    i_DC = 7;
    wb_write(0,16'd86); // ctrl_reg
    wb_write(2,16'd4); //divisor
    wb_write(4,16'd10); // period
    wb_write(6,16'd5); // DC
    i_wb_cyc = 0;
    i_wb_stb = 0;
    i_wb_we = 0;
    repeat (100) @(negedge i_clk);

    // test main counter
    wb_write(0,16'd4); // ctrl_reg
    wb_write(2,16'd3); //divisor
    wb_write(4,16'd10); // period
    wb_write(6,16'd0); // DC
    i_wb_cyc = 0;
    i_wb_stb = 0;
    i_wb_we = 0;
    repeat (50) @(negedge i_clk);

    wb_write(0,16'd4); // ctrl_reg
    wb_write(2,16'd7); //divisor
    wb_write(4,16'd10); // period
    wb_write(6,16'd0); // DC
    i_wb_cyc = 0;
    i_wb_stb = 0;
    i_wb_we = 0;
    repeat (100) @(negedge i_clk);

    wb_write(0,16'd8); // ctrl_reg
    wb_write(2,16'd7); //divisor
    wb_write(4,16'd10); // period
    wb_write(6,16'd0); // DC
    i_wb_cyc = 0;
    i_wb_stb = 0;
    i_wb_we = 0;
    repeat (100) @(negedge i_clk);
    
    // read test
    wb_read(0);
    wb_read(2);
    wb_read(4);
    wb_read(6);

    repeat (5) @(negedge i_clk);
    assert_reset;

    


    $stop;
end

    
endmodule