module axi4_tb;
localparam ADDR_WIDTH = 16, DATA_WIDTH = 32;

bit ACLK;
reg ARESETn;
reg [ADDR_WIDTH - 1:0] AWADDR;
reg [7:0] AWLEN;
reg [2:0] AWSIZE;
reg AWVALID;
logic AWREADY;
reg [DATA_WIDTH - 1:0] WDATA;
reg WLAST;
reg WVALID;
logic WREADY;
logic [1:0] BRESP;
logic BVALID;
reg BREADY;
reg [ADDR_WIDTH - 1:0] ARADDR;
reg [7:0] ARLEN;
reg [2:0] ARSIZE;
reg ARVALID;
logic ARREADY;
logic [DATA_WIDTH - 1:0] RDATA;
logic [1:0] RRESP;
logic RLAST;
logic RVALID;
reg RREADY;

axi4_slave #(ADDR_WIDTH,DATA_WIDTH) uut (.*);


always #5 ACLK = ~ACLK;

task assert_reset();
    ARESETn = 0;
    @(negedge ACLK);
    ARESETn = 1;
endtask


initial begin
    AWADDR = 0; AWLEN = 0; AWSIZE = 0;
    AWVALID = 0; WDATA = 0; WLAST = 0;
    WVALID = 0; BREADY = 0;

    ARADDR = 0; ARLEN = 0; ARSIZE = 0;
    ARVALID = 0; RREADY = 0; RLAST = 0;
    assert_reset;


    //====================================================
    // VALID WRITE #1
    //====================================================
    AWADDR  = 16'h0010;
    AWLEN   = 3;
    AWSIZE  = 2;
    AWVALID = 1;
    @(negedge ACLK);

    AWVALID = 0;
    WVALID  = 1;
    BREADY  = 1;

    for (int i=0; i<=AWLEN; i++) begin
        WDATA = $urandom_range(0,100);
        WLAST = (i==AWLEN);
        @(negedge ACLK);
    end

    WVALID = 0;
    WLAST  = 0;
    @(negedge ACLK);
    @(negedge ACLK);
    BREADY = 0;


    //====================================================
    // VALID WRITE #2 (Consecutive)
    //====================================================
    AWADDR  = 16'h0040;
    AWLEN   = 2;
    AWSIZE  = 2;
    AWVALID = 1;
    @(negedge ACLK);

    AWVALID = 0;
    WVALID  = 1;
    BREADY  = 1;

    for (int i=0; i<=AWLEN; i++) begin
        WDATA = $urandom_range(101,200);
        WLAST = (i==AWLEN);
        @(negedge ACLK);
    end

    WVALID = 0;
    WLAST  = 0;
    @(negedge ACLK);
    @(negedge ACLK);
    BREADY = 0;


    //====================================================
    // READ SECOND BURST
    //====================================================
    ARADDR  = 16'h0040;
    ARLEN   = 2;
    ARSIZE  = 2;
    ARVALID = 1;

    @(negedge ACLK);

    ARVALID = 0;
    RREADY  = 1;

    for(int i=0;i<=ARLEN;i++)
        @(negedge ACLK);

    RREADY = 0;

    @(negedge ACLK);


    //====================================================
    // OUT OF BOUND WRITE
    //====================================================
    AWADDR  = 16'h1450;
    AWLEN   = 1;
    AWSIZE  = 2;
    AWVALID = 1;

    @(negedge ACLK);

    AWVALID = 0;
    WVALID  = 1;
    BREADY  = 1;

    for(int i=0;i<=AWLEN;i++) begin
        WDATA = $urandom;
        WLAST = (i==AWLEN);
        @(negedge ACLK);
    end

    WVALID = 0;
    WLAST  = 0;

    @(negedge ACLK);
    @(negedge ACLK);

    BREADY = 0;


    //====================================================
    // READ FIRST BURST AGAIN
    //====================================================
    ARADDR  = 16'h0010;
    ARLEN   = 3;
    ARSIZE  = 2;
    ARVALID = 1;

    @(negedge ACLK);

    ARVALID = 0;
    RREADY  = 1;

    for(int i=0;i<=ARLEN;i++)
        @(negedge ACLK);

    RREADY = 0;

    @(negedge ACLK);


    //====================================================
    // OUT OF BOUND READ
    //====================================================
    ARADDR  = 16'h2000;
    ARLEN   = 1;
    ARSIZE  = 2;
    ARVALID = 1;

    @(negedge ACLK);

    ARVALID = 0;
    RREADY  = 1;

    for(int i=0;i<=ARLEN;i++)
        @(negedge ACLK);

    RREADY = 0;

    repeat(5) @(negedge ACLK);

    $stop;

end


endmodule