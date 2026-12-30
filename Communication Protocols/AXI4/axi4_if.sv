interface axi4_if(input bit ACLK);
    parameter ADDR_WIDTH = 16, DATA_WIDTH = 32;
    bit ARESETn;
    bit [ADDR_WIDTH - 1:0] AWADDR;
    bit [7:0] AWLEN;
    bit [2:0] AWSIZE;
    bit AWVALID;
    bit logic AWREADY;
    bit [DATA_WIDTH - 1:0] WDATA;
    bit WLAST;
    bit WVALID;
    bit logic WREADY;
    bit logic [1:0] BRESP;
    bit logic BVALID;
    bit BREADY;
    bit [ADDR_WIDTH - 1:0] ARADDR;
    bit [7:0] ARLEN;
    bit [2:0] ARSIZE;
    bit ARVALID;
    bit logic ARREADY;
    bit logic [DATA_WIDTH - 1:0] RDATA;
    bit logic [1:0] RRESP;
    bit logic RLAST;
    bit logic RVALID;
    bit RREADY;

    modport DUT (input ACLK,ARESETn,AWLEN,AWSIZE,AWVALID,WDATA,WLAST,
                    WVALID,BREADY,ARADDR,ARLEN,ARSIZE,ARVALID,RREADY, output AWREADY,WREADY,BRESP,BVALID
                    ARREADY,RDATA,RRESP,RLAST,RVALID);
    
endinterface