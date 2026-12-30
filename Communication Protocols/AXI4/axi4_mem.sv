module axi4_mem #(
    parameter WIDTH = 32, DEPTH = 1024
) (
    input clk, rst_n,
    input [$clog2(DEPTH)-1:0] mem_addr,
    input [WIDTH - 1:0] mem_wdata,
    input mem_en, mem_we,
    output logic [WIDTH - 1:0] mem_rdata
);

logic [WIDTH - 1:0] ram [DEPTH];

always @(posedge clk, negedge rst_n) begin
    if (!rst_n) begin
        mem_rdata <= 0;
        for (int i=0; i<DEPTH; ++i) begin
            ram[i] <= 0;
        end
    end
    else if (mem_en) begin
        if (mem_we)
            ram[mem_addr] <= mem_wdata;
        else
            mem_rdata <= ram[mem_addr];
    end
end

endmodule