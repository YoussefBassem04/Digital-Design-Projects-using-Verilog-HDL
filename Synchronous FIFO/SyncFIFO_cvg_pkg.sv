package SyncFIFO_cvg_pkg;
import SyncFIFO_trans_pkg :: *;
    
    class FIFO_coverage;
        FIFO_transaction F_cvg_txn;


        covergroup CovCode;

        w_e_c:coverpoint F_cvg_txn.wr_en;
        r_e_c:coverpoint F_cvg_txn.rd_en;
        f_c:coverpoint F_cvg_txn.full;
        a_f_c:coverpoint F_cvg_txn.almostfull;
        e_c:coverpoint F_cvg_txn.empty;
        a_e_c:coverpoint F_cvg_txn.almostempty;
        ov_c:coverpoint F_cvg_txn.overflow;
        uf_c:coverpoint F_cvg_txn.underflow;
        ack_c:coverpoint F_cvg_txn.wr_ack;

        cross w_e_c,r_e_c,f_c{
            illegal_bins z_o_o = binsof(w_e_c) intersect {0} && binsof(r_e_c) intersect {1} && binsof(f_c) intersect {1};
        }
        cross w_e_c,r_e_c,a_f_c;
        cross w_e_c,r_e_c,e_c;
        cross w_e_c,r_e_c,a_e_c;
        cross w_e_c,r_e_c,ov_c{
            illegal_bins z_o_o = binsof(w_e_c) intersect {0} && binsof(r_e_c) intersect {1} && binsof(ov_c) intersect {1};

        }
        cross w_e_c,r_e_c,uf_c{
            illegal_bins o_o_o = binsof(w_e_c) intersect {1} && binsof(r_e_c) intersect {1} && binsof(uf_c) intersect {1};
            illegal_bins o_z_o = binsof(w_e_c) intersect {1} && binsof(r_e_c) intersect {0} && binsof(uf_c) intersect {1};
        }
        
        cross w_e_c,r_e_c,ack_c{
            illegal_bins z_o_o = binsof(w_e_c) intersect {0} && binsof(r_e_c) intersect {1} && binsof(ack_c) intersect {1};

        }



        endgroup

        function new();
            CovCode = new();
        endfunction

        function void sample_data(input FIFO_transaction F_txn);
            F_cvg_txn = F_txn;
            CovCode.sample();
        endfunction


    endclass

endpackage