module DSP48A1_tb;

parameter A0REG = 0;
parameter A1REG = 1; 
parameter B0REG = 0; 
parameter B1REG = 1;
parameter CREG = 1;
parameter DREG = 1;
parameter MREG = 1;
parameter PREG = 1;
parameter CARRYINREG = 1;
parameter CARRYOUTREG = 1;
parameter OPMODEREG = 1;
parameter CARRYINSEL = "OPMODE5";
parameter B_INPUT = "DIRECT";
parameter RSTTYPE = "SYNC";

bit               CLK;
reg [17:0]        A;
reg [17:0]        B;
reg [47:0]        C;
reg [17:0]        D;
reg               CARRYIN;

reg [7:0]         OPMODE;

reg               CEA;
reg               CEB;
reg               CEC;
reg               CECARRYIN;
reg               CED;
reg               CEM;
reg               CEOPMODE;
reg               CEP;

reg               RSTA;
reg               RSTB;
reg               RSTC;
reg               RSTCARRYIN;
reg               RSTD;
reg               RSTM;
reg               RSTOPMODE;
reg               RSTP;

reg [17:0]        BCIN;
reg [47:0]        PCIN;

logic [47:0] P;
logic [35:0] M;
logic        CARRYOUT;
logic        CARRYOUTF;

logic [17:0] BCOUT;
logic [47:0] PCOUT;

DSP48A1 #(A0REG, A1REG, B0REG, B1REG, CREG, DREG, MREG, PREG, CARRYINREG,
CARRYOUTREG, OPMODEREG, CARRYINSEL, B_INPUT, RSTTYPE) uut (.*);

always #5 CLK = ~CLK;

task check_result(input bit [47:0] P_tb,bit [35:0] M_tb, bit CARRYOUT_tb, bit CARRYOUTF_tb,
                        bit [17:0] BCOUT_tb, bit [47:0] PCOUT_tb);
    if (P !== P_tb) $display("At time = %0t, Expected P = %h, got = %h", $time, P_tb, P);
    if (M !== M_tb) $display("At time = %0t, Expected M = %h, got = %h", $time, M_tb, M);
    if (CARRYOUT !== CARRYOUT_tb) $display("At time = %0t, Expected CARRYOUT = %h, got = %h", $time, CARRYOUT_tb, CARRYOUT);
    if (CARRYOUTF !== CARRYOUTF_tb) $display("At time = %0t, Expected CARRYOUTF = %h, got = %h", $time, CARRYOUTF_tb, CARRYOUTF);
    if (BCOUT !== BCOUT_tb) $display("At time = %0t, Expected BCOUT = %h, got = %h", $time,BCOUT_tb, BCOUT);
    if (PCOUT !== PCOUT_tb) $display("At time = %0t, Expected PCOUT = %h, got = %h", $time,PCOUT_tb, PCOUT);
endtask

task assert_reset();
    RSTA = 1;RSTB = 1;RSTC = 1;RSTCARRYIN = 1;RSTD = 1;RSTM = 1;
    RSTOPMODE = 1; RSTP = 1;
    @(negedge CLK);
    check_result(0,0,0,0,0,0);
    RSTA = 0;RSTB = 0;RSTC = 0;RSTCARRYIN = 0;RSTD = 0;RSTM = 0;
    RSTOPMODE = 0; RSTP = 0;
endtask

initial begin
    // Verify Reset Operation
    A = 0; B = 0; C = 0; D = 0; CARRYIN = 0; OPMODE = 0;
    CEA = 0; CEB = 0; CEC = 0;CECARRYIN = 0; CED = 0; CEM = 0;
    CEOPMODE = 0; CEP = 0;
    BCIN = 0; PCIN = 0;
    assert_reset;
    CEA = 1; CEB = 1; CECARRYIN = 1; CED = 1; CEM = 1;
    CEOPMODE = 1; CEP = 1; CEC = 1;

    // Verify DSP Path 1
    OPMODE = 8'b11011101;
    A = 20; B = 10; C = 350; D = 25;
    BCIN = $random;
    PCIN = $random;
    CARRYIN = $random;
    repeat (4) @(negedge CLK);
    check_result(48'h32, 36'h12c,0,0, 18'hf, 48'h32);

    // Verify DSP Path 2
    OPMODE = 8'b00010000;
    A = 20; B = 10; C = 350; D = 25;
    BCIN = $random;
    PCIN = $random;
    CARRYIN = $random;
    repeat (3) @(negedge CLK);
    check_result(48'h0, 36'h2bc,0,0, 18'h23, 48'h0);

    // Verify DSP Path 3
    OPMODE = 8'b00001010;
    A = 20; B = 10; C = 350; D = 25;
    BCIN = $random;
    PCIN = $random;
    CARRYIN = $random;
    repeat (3) @(negedge CLK);
    check_result(uut.P_REG, 36'hc8,uut.CYO,uut.CYO, 18'ha, uut.P_REG);

    // Verify DSP Path 4
    OPMODE = 8'b10100111;
    A = 5; B = 6; C = 350; D = 25; PCIN = 3000;
    BCIN = $random;
    CARRYIN = $random;
    repeat (3) @(negedge CLK);
    check_result(48'hfe6fffec0bb1, 36'h1e,1,1, 18'h6, 48'hfe6fffec0bb1);

    repeat (20) @(negedge CLK);
    RSTA = 1;RSTB = 1;RSTC = 1;RSTCARRYIN = 1;RSTD = 1;RSTM = 1;
    RSTOPMODE = 1; RSTP = 1;
    $stop;

end


endmodule