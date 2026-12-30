package SyncFIFO_sb_pkg;
import SyncFIFO_trans_pkg :: *;
import SyncFIFO_shared_pkg :: *;


    class FIFO_scoreboard;
        bit [FIFO_WIDTH - 1:0] data_out_ref;
        bit full_ref, almostfull_ref, empty_ref, almostempty_ref,overflow_ref, underflow_ref, wr_ack_ref;
        bit [15:0] queue_ref[$]; // fifo model
        int q_size;

        function void reference_model(input FIFO_transaction f_txn);
            if (!f_txn.rst_n) begin
                queue_ref = {};
                q_size = 0;
                data_out_ref = 0;
                overflow_ref = 0;
                underflow_ref = 0;
                wr_ack_ref = 0;
            end 
            else if (f_txn.wr_en) begin
                if (q_size == FIFO_DEPTH) begin
                    overflow_ref = 1;
                    wr_ack_ref = 0;
                end
                else begin
                    queue_ref.push_back(f_txn.data_in);
                    q_size = queue_ref.size();
                    wr_ack_ref = 1;
                    overflow_ref = 0;
                    underflow_ref = 0;
                end
            end
            else if (f_txn.rd_en) begin
                if (q_size == 0) begin
                    underflow_ref = 1;
                    wr_ack_ref = 0;
                end else begin
                    data_out_ref = queue_ref.pop_front();
                    q_size = queue_ref.size();
                    overflow_ref = 0;
                    underflow_ref = 0;
                    wr_ack_ref = 0;
                end
            end
            full_ref = (q_size == FIFO_DEPTH);
            almostfull_ref = (q_size == FIFO_DEPTH - 1);
            empty_ref = (q_size == 0);
            almostempty_ref = (q_size == 1);

        endfunction

        function void check_data(input FIFO_transaction f_txn);
            reference_model (f_txn);
            if (data_out_ref !== f_txn.data_out) begin
                $display("Error! Data_out_ref = %0h, Got = %0h, at time = %t",
                data_out_ref,f_txn.data_out,$time);
                error_count++;
            end else begin
                correct_count++;
            end
            if (wr_ack_ref != f_txn.wr_ack) begin
                $display("Error! wr_ack_ref = %0h, Got = %0h, at time = %t",
                wr_ack_ref,f_txn.wr_ack,$time);
                error_count++;
            end else begin
                correct_count++;
            end
            if (overflow_ref != f_txn.overflow) begin
                $display("Error! overflow_ref = %0h, Got = %0h, at time = %t",
                overflow_ref,f_txn.overflow,$time);
                error_count++;
            end else begin
                correct_count++;
            end
            if (empty_ref != f_txn.empty) begin
                $display("Error! empty_ref = %0h, Got = %0h, at time = %t",
                empty_ref,f_txn.empty,$time);
                error_count++;
            end else begin
                correct_count++;
            end
            if (almostfull_ref != f_txn.almostfull) begin
                $display("Error! almostfull_ref = %0h, Got = %0h, at time = %t",
                almostfull_ref,f_txn.empty,$time);
                error_count++;
            end else begin
                correct_count++;
            end
            if (almostempty_ref != f_txn.almostempty) begin
                $display("Error! almostempty_ref = %0h, Got = %0h, at time = %t",
                almostempty_ref,f_txn.almostempty,$time);
                error_count++;
            end else begin
                correct_count++;
            end
            if (underflow_ref != f_txn.underflow) begin
                $display("Error! underflow_ref = %0h, Got = %0h, at time = %t",
                underflow_ref,f_txn.underflow,$time);
                error_count++;
            end else begin
                correct_count++;
            end
        endfunction
    endclass

endpackage