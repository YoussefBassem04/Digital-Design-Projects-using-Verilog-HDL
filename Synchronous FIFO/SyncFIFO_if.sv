interface SyncFIFO_if (input bit clk);
    parameter FIFO_WIDTH = 16, FIFO_DEPTH = 8;
    bit rst_n;
    bit [FIFO_WIDTH - 1:0] data_in;
    bit wr_en, rd_en;
    logic [FIFO_WIDTH - 1:0] data_out;
    logic full, almostfull, empty, almostempty,overflow, underflow, wr_ack;
    logic [$clog2(FIFO_DEPTH):0] wr_ptr, rd_ptr;


    modport DUT (input clk, rst_n, data_in, wr_en, rd_en, output data_out,full, almostfull, empty, almostempty,overflow, underflow, wr_ack);
    
    modport TEST (input clk, data_out,full, almostfull, empty, almostempty,overflow, underflow, wr_ack, output rst_n, data_in, wr_en, rd_en);

    modport MONITOR (input clk, rst_n, data_in, wr_en, rd_en,data_out,full, almostfull, empty, almostempty,overflow, underflow, wr_ack, wr_ptr, rd_ptr);

    
endinterface