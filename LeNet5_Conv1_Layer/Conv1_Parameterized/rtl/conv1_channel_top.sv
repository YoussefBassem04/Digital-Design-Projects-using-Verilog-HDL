// Bias/rounding wrapper, still no FSM or FIFO.
module conv1_channel_top #(
 parameter integer CHANNEL=0,
 parameter bit USE_BRAM=1'b0
)(
 input logic clk,rst,row_valid,row_first,row_last,
 input logic [2:0] row_index,
 input logic signed [159:0] row_pixels,
 output logic out_valid,
 output logic signed [47:0] raw_sum,
 output logic signed [31:0] o_q32
);
 `include "rom/bias_constants.svh"
 localparam logic signed [31:0] BIAS_Q32 =
     CHANNEL==0 ? BIAS_0 : CHANNEL==1 ? BIAS_1 :
     CHANNEL==2 ? BIAS_2 : CHANNEL==3 ? BIAS_3 :
     CHANNEL==4 ? BIAS_4 : BIAS_5;
 logic core_valid;
 logic signed [47:0] core_raw, biased_sum, floor_q, rounded_q;
 logic [19:0] rem;
 logic signed [31:0] final_q;
 convcore5 #(.CHANNEL(CHANNEL),.USE_BRAM(USE_BRAM)) core(
     .clk(clk),.rst(rst),.row_valid(row_valid),.row_first(row_first),
     .row_last(row_last),.row_index(row_index),.row_pixels(row_pixels),
     .out_valid(core_valid),.sum_raw(core_raw)
 );
 assign biased_sum = core_raw + ($signed({{16{BIAS_Q32[31]}},BIAS_Q32}) <<< 20);
 assign floor_q = biased_sum >>> 20;
 assign rem = biased_sum[19:0];
 assign rounded_q = floor_q + ((rem > 20'h80000 ||
     (rem == 20'h80000 && floor_q[0])) ? 48'sd1 : 48'sd0);
 always_comb begin
     if (rounded_q > 48'sd2147483647) final_q = 32'sh7fffffff;
     else if (rounded_q < -48'sd2147483648) final_q = 32'sh80000000;
     else final_q = rounded_q[31:0];
 end
 always_ff @(posedge clk) begin
     if (rst) begin out_valid<=0; raw_sum<='0; o_q32<='0; end
     else begin
         out_valid <= core_valid;
         if (core_valid) begin raw_sum<=core_raw; o_q32<=final_q; end
         //raw_sum<=core_raw; o_q32<=final_q;
     end
 end
endmodule
