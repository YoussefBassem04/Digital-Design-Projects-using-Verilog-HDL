module axi4_slave # (
    parameter ADDR_WIDTH = 16, DATA_WIDTH = 32
)(
    input ACLK,
    input ARESETn,
    input [ADDR_WIDTH - 1:0] AWADDR,
    input [7:0] AWLEN,
    input [2:0] AWSIZE,
    input AWVALID,
    output logic AWREADY,
    input [DATA_WIDTH - 1:0] WDATA,
    input WLAST,
    input WVALID,
    output logic WREADY,
    output logic [1:0] BRESP,
    output logic BVALID,
    input BREADY,
    input [ADDR_WIDTH - 1:0] ARADDR,
    input [7:0] ARLEN,
    input [2:0] ARSIZE,
    input ARVALID,
    output logic ARREADY,
    output logic [DATA_WIDTH - 1:0] RDATA,
    output logic [1:0] RRESP,
    output logic RLAST,
    output logic RVALID,
    input RREADY
);


typedef enum logic [1:0] {W_IDLE, W_ADDR, W_DATA, W_RESPONSE} w_state_e;
typedef enum logic [1:0] {R_IDLE, R_ADDR, R_DATA} r_state_e;
    
w_state_e ps_w, ns_w;
r_state_e ps_r, ns_r;

// mem interface
localparam DEPTH = 1024;
bit [$clog2(DEPTH)-1:0] mem_addr;
bit [DATA_WIDTH - 1:0] mem_wdata;
bit mem_en, mem_we;
logic [DATA_WIDTH -1:0] mem_rdata;
axi4_mem #(.WIDTH(DATA_WIDTH),.DEPTH(DEPTH)) mem (
    .clk(ACLK),
    .rst_n(ARESETn),
    .mem_addr(mem_addr),
    .mem_wdata(mem_wdata),
    .mem_en(mem_en),
    .mem_we(mem_we),
    .mem_rdata(mem_rdata)
);
assign RDATA = mem_rdata;
logic [ADDR_WIDTH - 1:0] base_addr_w;
logic [ADDR_WIDTH - 1:0] base_addr_r;
int beats_w;
int beats_r;
int bytes_w;
int bytes_r;
logic wlast_reg;
logic valid_addr_w;
logic valid_addr_r;
assign valid_addr_w = ((base_addr_w >> 2) < DEPTH);
assign valid_addr_r = ((base_addr_r >> 2) < DEPTH);
int i_r = 0;
always @(posedge ACLK, negedge ARESETn) begin
    if (!ARESETn) begin
        ps_w <= W_IDLE;
        ps_r <= R_IDLE;
        wlast_reg <= 0;
        i_r <= 0;
    end
    else begin
        ps_w <= ns_w;
        ps_r <= ns_r;
        wlast_reg <= WLAST;
        i_r <= (ns_r == R_DATA)? i_r+1:i_r;
    end
end

// write burst states
always @* begin
    case (ps_w)
        W_IDLE: begin 
            ns_w = (AWVALID)? W_ADDR : W_IDLE;
            base_addr_w = AWADDR;
            beats_w = AWLEN + 1;
            bytes_w = 1 << AWSIZE;
        end
        W_ADDR: ns_w = (WVALID)? W_DATA : W_ADDR;
        W_DATA: ns_w = (wlast_reg)? W_RESPONSE : W_DATA;
        W_RESPONSE: ns_w = (BREADY)? W_IDLE : W_RESPONSE;
        default: ns_w = W_IDLE;

    endcase
end

// write burst outputs
always @* begin
    case (ps_w)
        W_IDLE: {AWREADY,WREADY,BRESP,BVALID} = 5'b00110;
        W_ADDR: {AWREADY,WREADY,BRESP,BVALID} = 5'b10110;
        W_DATA: {AWREADY,WREADY,BRESP,BVALID} = 5'b11110;
        W_RESPONSE: begin 
            {AWREADY,WREADY,BVALID} = 3'b101; 
            if (valid_addr_w) begin
                BRESP = 2'b00;
            end else begin
                BRESP = 2'b10;
            end
        end
        default: {AWREADY,WREADY,BRESP,BVALID} = 5'b00000;
    endcase
end

// mem write
always @* begin
    if (ns_w == W_DATA && valid_addr_w) begin
        mem_en = 1'b1;
        mem_we = 1'b1;
        mem_addr = (base_addr_w) >> 2;
        mem_wdata = WDATA;
        base_addr_w += bytes_w;
    end
    else begin
        mem_en = mem_en;
        mem_we = mem_we;
        mem_addr = mem_addr;
        mem_wdata = mem_wdata;
    end
end

// read burst states
always @* begin
    case (ps_r)
        R_IDLE: begin 
            ns_r = (ARVALID)? R_ADDR : R_IDLE;
            beats_r = ARLEN + 1;
            bytes_r = 1 << ARSIZE;
            i_r = 0;
        end
        R_ADDR: ns_r = (RREADY)? R_DATA : R_ADDR;
        R_DATA: ns_r = (i_r < beats_r)? R_DATA: R_IDLE; 
        default: ns_r = R_IDLE;

    endcase
end

// read burst output
always @* begin
    case (ps_r)
        R_IDLE: {ARREADY,RVALID,RRESP,RLAST} = 5'b00110;
        R_ADDR: {ARREADY,RVALID,RRESP,RLAST} = 5'b10110;
        R_DATA: begin 
            {ARREADY,RVALID} = 2'b01; 
            if (valid_addr_r) begin
                RRESP = 2'b00;
            end
            else begin
                RRESP = 2'b10;
            end
            RLAST = (i_r == beats_r);
        end
        
        default: {ARREADY,RVALID,RRESP,RLAST} = 5'b00110;
    endcase
end

always @(negedge ACLK, negedge ARESETn) begin
    if (!ARESETn) begin
        base_addr_r <= 0;
    end else if (ns_r == R_ADDR) begin
        base_addr_r <= ARADDR;
    end
    else begin
        base_addr_r <= (ns_r == R_DATA && valid_addr_r)? (base_addr_r+bytes_r):base_addr_r;
    end
end
// mem read
always @* begin
    if (ns_r == R_DATA && valid_addr_r) begin
        mem_en = 1'b1;
        mem_we = 1'b0;
        mem_addr = (base_addr_r) >> 2;
        
    end
    else begin
        mem_en = mem_en;
        mem_we = mem_we;
        mem_addr = mem_addr;
        mem_wdata = mem_wdata;
    end
end

endmodule