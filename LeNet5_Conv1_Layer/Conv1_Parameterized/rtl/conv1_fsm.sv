// Parameterized controller for valid 5x5 convolution (stride 1).
// One window at a time. The image ROM has one registered read stage.
module conv1_fsm #(
    parameter integer IMG_W = 32,
    parameter integer IMG_H = 32,
    parameter integer KERNEL = 5,
    parameter integer ROW_W = (IMG_H <= 2) ? 1 : $clog2(IMG_H),
    parameter integer COL_W = (IMG_W <= 2) ? 1 : $clog2(IMG_W),
    parameter integer OUT_W = IMG_W - KERNEL + 1,
    parameter integer OUT_H = IMG_H - KERNEL + 1,
    parameter integer NWIN = OUT_W * OUT_H,
    parameter integer INDEX_W = (NWIN <= 2) ? 1 : $clog2(NWIN)
)(
    input  logic clk, rst, start, result_valid,
    output logic mem_rd_en,
    output logic [ROW_W-1:0] mem_row,
    output logic [COL_W-1:0] mem_col,
    output logic row_valid, row_first, row_last,
    output logic [2:0] row_index,
    output logic [INDEX_W-1:0] window_index,
    output logic busy, done
);
    typedef enum logic [2:0] {S_IDLE, S_PRIME, S_ISSUE, S_WAIT, S_DONE} state_t;
    state_t state;
    logic [2:0] issue_row;
    logic [ROW_W-1:0] output_row;
    logic [COL_W-1:0] output_col;

    // Keep the previously validated one-cycle memory prefetch/issue sequence.
    always_comb begin
        mem_rd_en = 1'b0;
        mem_row = output_row;
        mem_col = output_col;
        row_valid = 1'b0;
        row_first = 1'b0;
        row_last = 1'b0;
        row_index = issue_row;
        busy = (state != S_IDLE && state != S_DONE);
        done = (state == S_DONE);
        case (state)
            S_PRIME: begin
                mem_rd_en = 1'b1;
                mem_row = output_row;
            end
            S_ISSUE: begin
                row_valid = 1'b1;
                row_first = (issue_row == 0);
                row_last = (issue_row == 4);
                if (issue_row < 4) begin
                    mem_rd_en = 1'b1;
                    mem_row = output_row + issue_row + 1;
                end
            end
            default: ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= S_IDLE;
            issue_row <= '0;
            output_row <= '0;
            output_col <= '0;
            window_index <= '0;
        end else begin
            case (state)
                S_IDLE: if (start) begin
                    output_row <= '0;
                    output_col <= '0;
                    window_index <= '0;
                    issue_row <= '0;
                    state <= S_PRIME;
                end
                S_PRIME: begin issue_row <= '0; state <= S_ISSUE; end
                S_ISSUE: if (issue_row == 4) state <= S_WAIT;
                         else issue_row <= issue_row + 3'd1;
                S_WAIT: if (result_valid) begin
                    if (window_index == NWIN-1) state <= S_DONE;
                    else begin
                        window_index <= window_index + 1'b1;
                        if (output_col == OUT_W-1) begin
                            output_col <= '0;
                            output_row <= output_row + 1'b1;
                        end else output_col <= output_col + 1'b1;
                        state <= S_PRIME;
                    end
                end
                S_DONE: if (!start) state <= S_IDLE;
                default: state <= S_IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    initial begin
        assert (IMG_W >= KERNEL && IMG_H >= KERNEL && KERNEL == 5)
        else $fatal(1,"Only 5x5 kernel, with image >= 5x5, is supported");
    end
`endif
endmodule
