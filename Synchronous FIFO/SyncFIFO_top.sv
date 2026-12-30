module SyncFIFO_top;

bit clk;
always #5 clk = ~clk;

SyncFIFO_if f_if(clk);
SyncFIFO dut (f_if);
SyncFIFO_tb tb(f_if);
SyncFIFO_monitor mon(f_if);

    
endmodule