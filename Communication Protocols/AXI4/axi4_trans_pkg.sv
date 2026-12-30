package axi4_trans_pkg;
    localparam ADDR_WIDTH = 16, DATA_WIDTH = 32;
    class axi4_transaction;
        randc bit ARESETn;
        randc bit [ADDR_WIDTH - 1:0] AWADDR;
        randc bit [7:0] AWLEN;
        randc bit [2:0] AWSIZE;
        randc bit AWVALID;
        randc bit logic AWREADY;
        randc bit [DATA_WIDTH - 1:0] WDATA;
        randc bit WLAST;
        randc bit WVALID;
        randc bit logic WREADY;
        randc bit logic [1:0] BRESP;
        randc bit logic BVALID;
        randc bit BREADY;
        randc bit [ADDR_WIDTH - 1:0] ARADDR;
        randc bit [7:0] ARLEN;
        randc bit [2:0] ARSIZE;
        randc bit ARVALID;
        randc bit logic ARREADY;
        randc bit logic [DATA_WIDTH - 1:0] RDATA;
        randc bit logic [1:0] RRESP;
        randc bit logic RLAST;
        randc bit logic RVALID;
        randc bit RREADY;

        constraint rst_c {
            ARESETn dist {1:/97, 0:/3};
        }

        constraint AWSIZE_c {
            AWSIZE == 
        }
        
        

    endclass
endpackage