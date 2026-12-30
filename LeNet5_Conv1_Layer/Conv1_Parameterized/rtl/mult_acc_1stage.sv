// One DSP48E2 per lane: the MULT+C+old_P operation is captured in PREG.
// One MAC per rising edge (MREG=0, PREG=1). Critical path longer than
// the earlier two-stage MREG=1 design. Input pixels are [0, 2^20].
//`define USE_DSP48E2
module mult_acc_1stage #(
    parameter integer FIXED_K = 3
)(
    input  logic clk, rst,
    input  logic en, first,
    input  logic signed [31:0] Xq,
    input  logic signed [17:0] WH,
    input  logic signed [2:0] R,
    output logic signed [47:0] accum
);
    logic signed [26:0] A27;
    logic signed [23:0] x24, t0, t1, t2, correction24;
    logic signed [47:0] correction48;
    assign A27 = $signed({6'b0, Xq[20:0]}) <<< FIXED_K;
    assign x24 = $signed({3'b0, Xq[20:0]});
    assign t0 = R[0] ? x24         : 24'sd0;
    assign t1 = R[1] ? (x24 <<< 1) : 24'sd0;
    assign t2 = R[2] ? (x24 <<< 2) : 24'sd0;
    assign correction24 = t0 + t1 - t2;
    assign correction48 = {{24{correction24[23]}}, correction24};

`ifdef USE_DSP48E2
    // OPMODE: first MAC W=0, later MAC W=previous P;
    // Z=C and X/Y=multiplier product for both modes.
    wire [8:0] mode = first ? 9'b00_011_01_01 : 9'b01_011_01_01;
    DSP48E2 #(
        .A_INPUT("DIRECT"), .B_INPUT("DIRECT"),
        .AMULTSEL("A"), .BMULTSEL("B"), .PREADDINSEL("A"),
        .USE_MULT("MULTIPLY"), .USE_SIMD("ONE48"),
        .AREG(0), .ACASCREG(0), .BREG(0), .BCASCREG(0),
        .CREG(0), .MREG(0), .PREG(1),
        .ADREG(0), .DREG(0), .INMODEREG(0),
        .OPMODEREG(0), .ALUMODEREG(0),
        .CARRYINREG(0), .CARRYINSELREG(0)
    ) u_dsp (
        .CLK(clk),
        .A({{3{A27[26]}}, A27}), .B(WH), .C(correction48), .D(27'b0),
        .ACIN(30'b0), .BCIN(18'b0), .PCIN(48'b0),
        .CARRYCASCIN(1'b0), .MULTSIGNIN(1'b0),
        .CARRYIN(1'b0), .CARRYINSEL(3'b000),
        .OPMODE(mode), .ALUMODE(4'b0000), .INMODE(5'b00000),
        .CEA1(1'b0), .CEA2(1'b0), .CEB1(1'b0), .CEB2(1'b0),
        .CEC(1'b0), .CEM(1'b0), .CEP(en),
        .CEAD(1'b0), .CED(1'b0), .CEINMODE(1'b0),
        .CEALUMODE(1'b0), .CECTRL(1'b0), .CECARRYIN(1'b0),
        .RSTA(1'b0), .RSTB(1'b0), .RSTC(1'b0), .RSTM(1'b0),
        .RSTP(rst), .RSTD(1'b0), .RSTINMODE(1'b0),
        .RSTALUMODE(1'b0), .RSTCTRL(1'b0), .RSTALLCARRYIN(1'b0),
        .P(accum), .ACOUT(), .BCOUT(), .PCOUT(),
        .CARRYOUT(), .CARRYCASCOUT(), .MULTSIGNOUT(),
        .XOROUT(), .PATTERNDETECT(), .PATTERNBDETECT(),
        .OVERFLOW(), .UNDERFLOW()
    );
`else
    // Cycle-exact portable behavioral equivalent. Actual one-DSP mapping
    // requires compiling the primitive branch in Vivado.
    always_ff @(posedge clk) begin
        if (rst) accum <= '0;
        else if (en)
            accum <= (first ? 48'sd0 : accum)
                    + ($signed(A27) * $signed(WH)) + correction48;
    end
`endif
endmodule
