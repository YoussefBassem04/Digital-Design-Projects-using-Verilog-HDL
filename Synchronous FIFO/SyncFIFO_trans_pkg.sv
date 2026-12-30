package SyncFIFO_trans_pkg;

    parameter FIFO_WIDTH = 16, FIFO_DEPTH = 8;

    class FIFO_transaction;
        bit clk;
        rand bit rst_n;
        rand bit [FIFO_WIDTH - 1:0] data_in;
        rand bit wr_en, rd_en;
        logic [FIFO_WIDTH - 1:0] data_out;
        logic full, almostfull, empty, almostempty,overflow, underflow, wr_ack;
        int RD_EN_ON_DIST, WR_EN_ON_DIST;


        // Assert reset less often
        constraint rst_n_c {
            rst_n dist {1:/97, 0:/3};
        }

        // Constraint the write enable to be high with distribution of the value WR_EN_ON_DIST and to be low with 100-WR_EN_ON_DIST
        constraint wr_en_c {
            wr_en dist {1:=WR_EN_ON_DIST, 0:= 100 - WR_EN_ON_DIST };
        }

        constraint rd_en_c {
            rd_en dist {1:=RD_EN_ON_DIST, 0:= 100 - RD_EN_ON_DIST };
        }


        function new(int RD_EN_ON_DIST = 30, int WR_EN_ON_DIST = 70);
            this.RD_EN_ON_DIST = RD_EN_ON_DIST;
            this.WR_EN_ON_DIST = WR_EN_ON_DIST;
        endfunction

        

    endclass


endpackage