import SyncFIFO_trans_pkg :: *;
import SyncFIFO_shared_pkg :: *;
module SyncFIFO_tb(
    SyncFIFO_if.TEST f_if
);

FIFO_transaction f_txn = new();

task assert_reset();
    f_if.rst_n = 1;
    #1
    f_if.rst_n = 0;
    @(negedge f_if.clk);
    f_if.rst_n = 1;
endtask
task update_inputs();
    f_if.rst_n = f_txn.rst_n;
    f_if.data_in = f_txn.data_in;
    f_if.wr_en = f_txn.wr_en;
    f_if.rd_en = f_txn.rd_en;
    @(negedge f_if.clk);
endtask

initial begin
    f_if.data_in = 0; f_if.wr_en = 0; f_if.rd_en = 0;
    assert_reset;

    repeat(200000) begin
        assert(f_txn.randomize()) else $stop;
        update_inputs;
    end

    repeat(20) @(negedge f_if.clk);
    test_finished = 1;
end
    
endmodule