module DSP48A1 #(
    parameter A0REG = 0,
    parameter A1REG = 1, 
    parameter B0REG = 0, 
    parameter B1REG = 1,
    parameter CREG = 1,
    parameter DREG = 1,
    parameter MREG = 1,
    parameter PREG = 1,
    parameter CARRYINREG = 1,
    parameter CARRYOUTREG = 1,
    parameter OPMODEREG = 1,
    parameter CARRYINSEL = "OPMODE5",
    parameter B_INPUT = "DIRECT",
    parameter RSTTYPE = "SYNC"
) (
    input               CLK,
    input [17:0]        A,
    input [17:0]        B,
    input [47:0]        C,
    input [17:0]        D,
    input               CARRYIN,
    
    input [7:0]         OPMODE,

    input               CEA,
    input               CEB,
    input               CEC,
    input               CECARRYIN,
    input               CED,
    input               CEM,
    input               CEOPMODE,
    input               CEP,

    input               RSTA,
    input               RSTB,
    input               RSTC,
    input               RSTCARRYIN,
    input               RSTD,
    input               RSTM,
    input               RSTOPMODE,
    input               RSTP,

    input [17:0]        BCIN,
    input [47:0]        PCIN,

    output logic [47:0] P,
    output logic [35:0] M,
    output logic        CARRYOUT,
    output logic        CARRYOUTF,

    output logic [17:0] BCOUT,
    output logic [47:0] PCOUT
);

// 1st stage
logic [7:0] OPMODE_REG;
logic [17:0] A0_REG, B0_REG,D_REG;
logic [47:0] C_REG;
logic [17:0] B_SEL;
assign B_SEL = (B_INPUT == "DIRECT")? B : ((B_INPUT == "CASCADE")? BCIN : 17'b0);

logic [17:0] A_STG1;
assign A_STG1 = (A0REG)? A0_REG : A;

logic [17:0] B_STG1;
assign B_STG1 = (B0REG)? B0_REG : B_SEL;

logic [47:0] C_STG1;
assign C_STG1 = (CREG)? C_REG : C;

logic [17:0] D_STG1;
assign D_STG1 = (DREG)? D_REG : D;

logic [17:0] B_D_PRE_ADDER_SUB;
assign B_D_PRE_ADDER_SUB = (OPMODE_REG[6])? (D_STG1 - B_STG1) : (D_STG1 + B_STG1);

logic [17:0] B_STG1_SEL;
assign B_STG1_SEL = (OPMODE_REG[4])? B_D_PRE_ADDER_SUB : B_STG1;

// 2nd stage
logic [17:0] A1_REG, B1_REG;

logic [17:0] A_STG2;
assign A_STG2 = (A1REG)? A1_REG : A_STG1;

logic [17:0] B_STG2;
assign B_STG2 = (B1REG)? B1_REG : B_STG1_SEL;
assign BCOUT = B_STG2;

logic [35:0] A_B_MUL;
assign A_B_MUL = A_STG2 * B_STG2;

logic CYI_SEL;
assign CYI_SEL = (CARRYINSEL == "OPMODE5")? OPMODE_REG[5] : ((CARRYINSEL == "CARRYIN")? CARRYIN : 0);



// 3rd stage
logic [35:0] M_REG;
logic CYI;
logic [47:0] X_SEL,Z_SEL;


logic [35:0] M_SEL;
assign M_SEL = (MREG)? M_REG : A_B_MUL;
assign M = M_SEL;

logic CIN;
assign CIN = (CARRYINREG)? CYI : CYI_SEL;

always @* begin
    case (OPMODE_REG[1:0])
        2'b00: X_SEL = 48'b0;
        2'b01: X_SEL = {12'b0,M_SEL};
        2'b10: X_SEL = P;
        2'b11: X_SEL = {D_STG1,A_STG2,B_STG2};
        default: X_SEL = 48'b0;
    endcase
end

always @* begin
    case (OPMODE_REG[3:2])
        2'b00: Z_SEL = 48'b0;
        2'b01: Z_SEL = PCIN;
        2'b10: Z_SEL = P;
        2'b11: Z_SEL = C_STG1;
        default: Z_SEL = 48'b0;
    endcase
end

logic [47:0] X_Z_POST_ADDER_SUB;
logic COUT;
assign {COUT,X_Z_POST_ADDER_SUB} = (OPMODE_REG[7])? (Z_SEL - X_SEL - CIN) : (Z_SEL + X_SEL + CIN);




// 4th stage
logic [47:0] P_REG;
logic CYO;

assign P = (PREG)? P_REG : X_Z_POST_ADDER_SUB;
assign PCOUT = P;

assign CARRYOUT = (CARRYOUTREG)? CYO : COUT;
assign CARRYOUTF = CARRYOUT;




generate;
    if (RSTTYPE == "SYNC") begin
        always @(posedge CLK) begin
            if (RSTOPMODE) begin
                OPMODE_REG <= 0;
            end
            else if (CEOPMODE) begin
                OPMODE_REG <= OPMODE;
            end
            if (RSTA) begin
                A0_REG <= 0;
                A1_REG <= 0;
                A_STG1 <= 0;
                A_STG2 <= 0;
            end else if (CEA) begin
                A0_REG <= A;
                A1_REG <= A_STG1;
            end
            if (RSTB) begin
                BCOUT <= 0;
                B0_REG <= 0;
                B1_REG <= 0;
                B_STG1 <= 0;
                B_STG2 <= 0;
                B_STG1_SEL <= 0;
            end else if (CEB) begin
                B0_REG <= B_SEL;
                B1_REG <= B_STG1_SEL;
            end
            if (RSTC) begin
                C_REG <= 0;
                C_STG1 <= 0;
            end else if (CEC) begin
                C_REG <= C;
            end
            if (RSTD) begin
                D_REG <= 0;
                D_STG1 <= 0;
            end else if (CED) begin
                D_REG <= D;
            end
            if (RSTM) begin
                M <= 0;
                M_REG <= 0;
                A_B_MUL <= 0;
            end else if (CEM) begin
                M_REG <= A_B_MUL;
            end
            if (RSTCARRYIN) begin
                CARRYOUT <= 0;
                CARRYOUTF <= 0;
                CYI <= 0;
                CYO <= 0;
                CIN <= 0;
                COUT <= 0;
            end else if (CECARRYIN) begin
                CYI <= CYI_SEL;
                CYO <= COUT;
            end
            if (RSTP) begin
                P <= 0;
                P_REG <= 0;
                PCOUT <= 0;
            end
            else if (CEP) begin
                P_REG <= X_Z_POST_ADDER_SUB;
            end
        end
    end
    else if (RSTTYPE == "ASYNC") begin
        always @(posedge CLK, posedge RSTA, posedge RSTB, posedge RSTC, posedge RSTCARRYIN,
        posedge RSTD, posedge RSTM, posedge RSTOPMODE, posedge RSTP) begin
            if (RSTOPMODE) begin
                OPMODE_REG <= 0;
            end
            else if (CEOPMODE) begin
                OPMODE_REG <= OPMODE;
            end
            if (RSTA) begin
                A0_REG <= 0;
                A1_REG <= 0;
                A_STG1 <= 0;
                A_STG2 <= 0;
            end else if (CEA) begin
                A0_REG <= A;
                A1_REG <= A_STG1;
            end
            if (RSTB) begin
                BCOUT <= 0;
                B0_REG <= 0;
                B1_REG <= 0;
                B_STG1 <= 0;
                B_STG2 <= 0;
                B_STG1_SEL <= 0;
            end else if (CEB) begin
                B0_REG <= B_SEL;
                B1_REG <= B_STG1_SEL;
            end
            if (RSTC) begin
                C_REG <= 0;
                C_STG1 <= 0;
            end else if (CEC) begin
                C_REG <= C;
            end
            if (RSTD) begin
                D_REG <= 0;
                D_STG1 <= 0;
            end else if (CED) begin
                D_REG <= D;
            end
            if (RSTM) begin
                M <= 0;
                M_REG <= 0;
                A_B_MUL <= 0;
            end else if (CEM) begin
                M_REG <= A_B_MUL;
            end
            if (RSTCARRYIN) begin
                CARRYOUT <= 0;
                CARRYOUTF <= 0;
                CYI <= 0;
                CYO <= 0;
                CIN <= 0;
                COUT <= 0;
            end else if (CECARRYIN) begin
                CYI <= CYI_SEL;
                CYO <= COUT;
            end
            if (RSTP) begin
                P <= 0;
                P_REG <= 0;
                PCOUT <= 0;
            end
            else if (CEP) begin
                P_REG <= X_Z_POST_ADDER_SUB;
            end
        end
    end
endgenerate

endmodule