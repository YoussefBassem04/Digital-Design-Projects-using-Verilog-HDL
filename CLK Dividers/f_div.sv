module f_div(
    input clk, i_rst,
    input [15:0] divisor_reg,
    output reg clk_div
);
logic [15:0] pos_cnt, neg_cnt;
logic odd_ratio;
logic [15:0] half_period;
assign half_period = divisor_reg >> 1;
assign odd_ratio = divisor_reg[0];

always @(posedge clk, posedge i_rst) begin
    if (i_rst) begin
        clk_div <= 0;
        pos_cnt <= 0;
    end
    else if (divisor_reg > 1) begin
        if (pos_cnt == divisor_reg - 1) begin
            pos_cnt <= 0;
        end
        else pos_cnt <= pos_cnt + 1;
    end
end

always @(negedge clk, posedge i_rst) begin
    if (i_rst) begin
        neg_cnt <= 0;
    end
    else if (divisor_reg > 1) begin
        if (neg_cnt == divisor_reg - 1) begin
            neg_cnt <= 0;
        end else begin
            neg_cnt <= neg_cnt + 1;
        end
    end
end

always @* begin  
    if (divisor_reg > 1) begin
        clk_div = odd_ratio? ((pos_cnt > half_period) | (neg_cnt > half_period)) : (pos_cnt >= half_period);
    end
    else clk_div = clk;
end

endmodule