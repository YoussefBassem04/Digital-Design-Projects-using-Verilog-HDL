module axi4_slave (
    axi4_if.DUT a_if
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
logic [a_if.DATA_WIDTH -1:0] mem_rdata;
axi4_mem #(.WIDTH(a_if.DATA_WIDTH),.DEPTH(DEPTH)) mem (
    .clk(a_if.ACLK),
    .rst_n(a_if.ARESETn),
    .mem_addr(a_if.mem_addr),
    .mem_wdata(a_if.mem_wdata),
    .mem_en(a_if.mem_en),
    .mem_we(a_if.mem_we),
    .mem_rdata(a_if.mem_rdata)
);
assign a_if.RDATA = mem_rdata;
logic [a_if.ADDR_WIDTH - 1:0] base_addr_w;
logic [a_if.ADDR_WIDTH - 1:0] base_addr_r;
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
always @(posedge a_if.ACLK, negedge a_if.ARESETn) begin
    if (!a_if.ARESETn) begin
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
            ns_w = (a_if.AWVALID)? W_ADDR : W_IDLE;
            base_addr_w = a_if.AWADDR;
            beats_w = a_if.AWLEN + 1;
            bytes_w = 1 << a_if.AWSIZE;
        end
        W_ADDR: ns_w = (a_if.WVALID)? W_DATA : W_ADDR;
        W_DATA: ns_w = (wlast_reg)? W_RESPONSE : W_DATA;
        W_RESPONSE: ns_w = (a_if.BREADY)? W_IDLE : W_RESPONSE;
        default: ns_w = W_IDLE;

    endcase
end

// write burst outputs
always @* begin
    case (ps_w)
        W_IDLE: {a_if.AWREADY,a_if.WREADY,a_ifBRESP,a_if.BVALID} = 5'b00110;
        W_ADDR: {a_if.AWREADY,a_if.WREADY,a_if.BRESP,a_if.BVALID} = 5'b10110;
        W_DATA: {a_if.AWREADY,a_if.WREADY,a_if.BRESP,a_if.BVALID} = 5'b11110;
        W_RESPONSE: begin 
            {a_if.AWREADY,a_if.WREADY,a_if.BVALID} = 3'b101; 
            if (valid_addr_w) begin
                a_if.BRESP = 2'b00;
            end else begin
                a_if.BRESP = 2'b10;
            end
        end
        default: {a_if.AWREADY,a_if.WREADY,a_if.BRESP,a_if.BVALID} = 5'b00000;
    endcase
end

// mem write
always @* begin
    if (ns_w == W_DATA && valid_addr_w) begin
        mem_en = 1'b1;
        mem_we = 1'b1;
        mem_addr = (base_addr_w) >> 2;
        mem_wdata = a_if.WDATA;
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
            ns_r = (a_if.ARVALID)? R_ADDR : R_IDLE;
            beats_r = a_if.ARLEN + 1;
            bytes_r = 1 << a_if.ARSIZE;
            i_r = 0;
        end
        R_ADDR: ns_r = (a_if.RREADY)? R_DATA : R_ADDR;
        R_DATA: ns_r = (i_r < beats_r)? R_DATA: R_IDLE; 
        default: ns_r = R_IDLE;

    endcase
end

// read burst output
always @* begin
    case (ps_r)
        R_IDLE: {a_if.ARREADY,a_if.RVALID,a_if.RRESP,a_if.RLAST} = 5'b00110;
        R_ADDR: {a_if.ARREADY,a_if.RVALID,a_if.RRESP,a_if.RLAST} = 5'b10110;
        R_DATA: begin 
            {a_if.ARREADY,a_if.RVALID} = 2'b01; 
            if (valid_addr_r) begin
                a_if.RRESP = 2'b00;
            end
            else begin
                a_if.RRESP = 2'b10;
            end
            a_if.RLAST = (i_r == beats_r);
        end
        
        default: {a_if.ARREADY,a_if.RVALID,a_if.RRESP,a_if.RLAST} = 5'b00110;
    endcase
end

always @(negedge a_if.ACLK, negedge a_if.ARESETn) begin
    if (!a_if.ARESETn) begin
        base_addr_r <= 0;
    end else if (ns_r == R_ADDR) begin
        base_addr_r <= a_if.ARADDR;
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