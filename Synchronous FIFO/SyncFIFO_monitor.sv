import SyncFIFO_trans_pkg :: *;
import SyncFIFO_cvg_pkg :: *;
import SyncFIFO_sb_pkg :: *;
import SyncFIFO_shared_pkg :: *;
module SyncFIFO_monitor(
    SyncFIFO_if.MONITOR f_if
);

FIFO_transaction f_txn = new();
FIFO_coverage f_cvg = new();
FIFO_scoreboard f_sb = new();
initial begin
    forever begin
        @(posedge f_if.clk);
        #1step
        f_txn.rst_n = f_if.rst_n;
        f_txn.data_in = f_if.data_in;
        f_txn.wr_en = f_if.wr_en;
        f_txn.rd_en = f_if.rd_en;
        f_txn.data_out =f_if.data_out;
        f_txn.full = f_if.full;
        f_txn.almostfull = f_if.almostfull;
        f_txn.empty = f_if.empty;
        f_txn.almostempty = f_if.almostempty;
        f_txn.overflow = f_if.overflow;
        f_txn.underflow = f_if.underflow;
        f_txn.wr_ack = f_if.wr_ack;

        fork
            begin
                f_cvg.sample_data(f_txn);
            end
            
            begin
                f_sb.check_data(f_txn);
            end
        join

        if (test_finished) begin
            $display("TB Finished! Correct = %0d, Error = %0d",correct_count,error_count);
            $stop;
        end
    end
end
    
endmodule