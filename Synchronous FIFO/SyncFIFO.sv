module SyncFIFO (
    SyncFIFO_if.DUT f_if
);

localparam FIFO_WIDTH = 16, FIFO_DEPTH = 8;


logic [$clog2(FIFO_DEPTH):0] wr_ptr, rd_ptr;
logic [FIFO_WIDTH - 1:0] fifo [FIFO_DEPTH];
always @* begin
    f_if.full = (wr_ptr[$clog2(FIFO_DEPTH)] != rd_ptr[$clog2(FIFO_DEPTH)]) && (wr_ptr[$clog2(FIFO_DEPTH)-1:0] == rd_ptr[$clog2(FIFO_DEPTH)-1:0]);
    f_if.almostfull = (((rd_ptr[$clog2(FIFO_DEPTH)-1:0] - wr_ptr[$clog2(FIFO_DEPTH)-1:0]) == 1) || (wr_ptr - rd_ptr) == FIFO_DEPTH - 1);
    f_if.empty = (wr_ptr == rd_ptr);
    f_if.almostempty = ((wr_ptr - rd_ptr) == 1);
end

always @(posedge f_if.clk, negedge f_if.rst_n) begin
    if (!f_if.rst_n) begin
        f_if.data_out <= 0;
        f_if.overflow <= 0;
        f_if.underflow <= 0;
        f_if.wr_ack <= 0;
        wr_ptr <= 0;
        rd_ptr <= 0;
        for (int i=0; i<FIFO_DEPTH; ++i) begin
            fifo[i] <= 0;
        end
    end
    else if (f_if.wr_en) begin
        if (f_if.full) begin
            f_if.overflow <= 1;
            f_if.wr_ack <= 0;
        end
        else begin
            fifo[wr_ptr[$clog2(FIFO_DEPTH)-1:0]] <= f_if.data_in;
            wr_ptr <= wr_ptr + 1;
            f_if.overflow <= 0;
            f_if.underflow <= 0;
            f_if.wr_ack <= 1;
        end
    end
    else if (f_if.rd_en) begin
        if (f_if.empty) begin
            f_if.underflow <= 1;
            f_if.wr_ack <= 0;
        end
        else begin
            f_if.data_out <= fifo[rd_ptr[$clog2(FIFO_DEPTH)-1:0]];
            rd_ptr <= rd_ptr + 1;
            f_if.underflow <= 0;
            f_if.overflow <= 0;
            f_if.wr_ack <= 0;
            
        end
    end
end

`ifdef SIM
    // Assertions only compiled in simulation

    // 1. Reset Behavior
    always_comb begin
        if (!f_if.rst_n) begin
            reset_check: assert final (wr_ptr == 0 && rd_ptr == 0)
                        else $error("reset_check failed");
            reset_check_C: cover final (wr_ptr == 0 && rd_ptr == 0);
        end
    end

    // 2. Write Acknowledge
    property Write_Acknowledge;
        disable iff (!f_if.rst_n) @(posedge f_if.clk)  (f_if.wr_en && !f_if.full) |=> f_if.wr_ack;
    endproperty

    // 3. Overflow Detection
    property Overflow_Detection;
        disable iff (!f_if.rst_n) @(posedge f_if.clk) (f_if.wr_en && f_if.full) |=> f_if.overflow;
    endproperty

    // 4. Underflow Detection
    property Underflow_Detection;
        disable iff (!f_if.rst_n) @(posedge f_if.clk) (f_if.rd_en && f_if.empty && !f_if.wr_en) |=> f_if.underflow;
    endproperty

    // 5. Empty Flag Assertion
    always_comb begin
        if (wr_ptr == rd_ptr) begin
            Empty_Flag: assert final (f_if.empty == 1)
                        else $error("Empty_Flag failed");
        end
    end

    // 6. Full Flag Assertion
    always_comb begin
        if (wr_ptr[$clog2(FIFO_DEPTH)] != rd_ptr[$clog2(FIFO_DEPTH)] && (wr_ptr[$clog2(FIFO_DEPTH)-1:0] == rd_ptr[$clog2(FIFO_DEPTH)-1:0])) begin
            Full_Flag: assert final (f_if.full == 1)
                       else $error("Full_Flag failed");

        end
    end

    // 7. Almost Full Condition
    always_comb begin
        if ((wr_ptr - rd_ptr) == FIFO_DEPTH - 1) begin
            Almost_Full: assert final (f_if.almostfull == 1)
                         else $error("Almost_Full failed");
        end
    end

    // 8. Almost Empty Condition
    always_comb begin
        if ((wr_ptr - rd_ptr) == 1) begin
            Almost_Empty: assert final (f_if.almostempty == 1)
                          else $error("Almost_Empty failed");
        end
    end

    // 9. Write Pointer Wraparound
    property Write_Pointer_Wraparound;
        disable iff (!f_if.rst_n) @(posedge f_if.clk) (f_if.wr_en && !f_if.full && wr_ptr[$clog2(FIFO_DEPTH)-1:0] == 3'b111) |=> (wr_ptr[$clog2(FIFO_DEPTH)-1:0] == 3'b000);
    endproperty

    // 10. Read Pointer Wraparound
    property Read_Pointer_Wraparound;
        disable iff (!f_if.rst_n) @(posedge f_if.clk) (!f_if.wr_en && f_if.rd_en && !f_if.empty && rd_ptr[$clog2(FIFO_DEPTH)-1:0] == 3'b111) |=>  (rd_ptr[$clog2(FIFO_DEPTH)-1:0] == 3'b000);
    endproperty



    WR_ACK: assert property (Write_Acknowledge)
        else $error("Assertion WR_ACK failed!");
    
    OVERFLOW: assert property (Overflow_Detection)
        else $error("Assertion OVERFLOW failed!");

    UNDERFLOW: assert property (Underflow_Detection)
        else $error("Assertion UNDERFLOW failed!");
    
    WR_WRAP: assert property (Write_Pointer_Wraparound)
        else $error("Assertion WR_WRAP failed!");
    
    RD_WRAP: assert property (Read_Pointer_Wraparound)
        else $error("Assertion RD_WRAP failed!");
    
    


    WR_ACK_C: cover property (Write_Acknowledge);
    
    OVERFLOW_C: cover property (Overflow_Detection);

    UNDERFLOW_C: cover property (Underflow_Detection);
    
    WR_WRAP_C: cover property (Write_Pointer_Wraparound);
    
    RD_WRAP_C: cover property (Read_Pointer_Wraparound);


`endif
    
endmodule