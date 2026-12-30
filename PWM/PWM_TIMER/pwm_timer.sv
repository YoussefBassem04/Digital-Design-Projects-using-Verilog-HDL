module pwm_timer (
    input  wire        i_clk,
    input  wire        i_rst,
    input  wire        i_wb_cyc,
    input  wire        i_wb_stb,
    input  wire        i_wb_we,
    input  wire [15:0] i_wb_adr,
    input  wire [15:0] i_wb_data,
    input  wire        i_extclk,
    input  wire [15:0] i_DC ,
    input  wire        i_DC_valid,
    output reg         o_wb_ack,
    output reg  [15:0] o_wb_data, // addr & counter
    output reg         o_pwm 
);

// reg bank signals
localparam BASE = 0;
logic [7:0] ctrl_reg;
logic [15:0] divisor_reg;
logic [15:0] period_reg;
logic [15:0] dc_reg;
logic [15:0] o_wb_data_reg;


// down clocking signals
logic clk;
bit clk_div;
assign clk = ctrl_reg[0]? i_extclk : i_clk;
logic [15:0] pos_cnt, neg_cnt;
logic odd_ratio;
logic [15:0] half_period;
assign half_period = divisor_reg >> 1;
assign odd_ratio = divisor_reg[0];


// main counter signals
logic [15:0] main_counter;

// PWM Signals
localparam MAX_DC = 10;
logic [15:0] duty_cycle;
assign duty_cycle = (ctrl_reg[6])? i_DC : dc_reg;



// wb_write
always @(posedge i_clk, posedge i_rst) begin
    if (i_rst) begin
        o_wb_data <= 0;
        o_wb_ack <= 0;
        ctrl_reg <= 0;
        divisor_reg <= 0;
        period_reg <= 0;
        dc_reg <= 0;
        o_wb_data_reg <= 0;
    end
    else if (i_wb_cyc && i_wb_stb) begin
        if (i_wb_we) begin
            case (BASE + i_wb_adr)
                0: ctrl_reg <= i_wb_data[7:0];
                2: divisor_reg <= i_wb_data;
                4: period_reg <= i_wb_data;
                6: dc_reg <= i_wb_data;
            endcase
        end
        else begin
            case (BASE + i_wb_adr)
                0: o_wb_data_reg <= ctrl_reg;
                2: o_wb_data_reg <= divisor_reg;
                4: o_wb_data_reg <= period_reg;
                6: o_wb_data_reg <= dc_reg;
            endcase
        end
        o_pwm <= 0;
        main_counter <= 0;
    end
end
always @* o_wb_data <= (!o_wb_ack && (!ctrl_reg[1] && (ctrl_reg[3] || (ctrl_reg[2] && !o_pwm && !ctrl_reg[5]))))? main_counter : o_wb_data_reg;
always @* o_wb_ack = i_wb_cyc & i_wb_stb;
 

// clk division
always @(posedge clk, posedge i_rst) begin
    if (i_rst) begin
        pos_cnt <= 0;
    end
    else if (!o_wb_ack) begin
        if (divisor_reg > 1) begin
            if (pos_cnt == divisor_reg - 1) 
                pos_cnt <= 0;
            else pos_cnt <= pos_cnt + 1;
        end
    end
end

always @(negedge clk, posedge i_rst) begin
    if (i_rst) begin
        neg_cnt <= 0;
        clk_div <= 0;
    end
    else if (!o_wb_ack) begin
        if (divisor_reg > 1) begin
            if (neg_cnt == divisor_reg - 1) 
                neg_cnt <= 0;
             else neg_cnt <= neg_cnt + 1;
        end
    end
end

always @* begin  
    if (!o_wb_ack) begin
        if (divisor_reg > 1) begin
            clk_div = odd_ratio? ((pos_cnt > half_period) | (neg_cnt > half_period)) : (pos_cnt >= half_period);
        end
        else clk_div = clk;
    end
    else begin
        clk_div = clk;
    end
end

// Timer mode
always @(posedge clk_div, posedge i_rst) begin
    if (i_rst || ctrl_reg[7]) begin
        main_counter <= 0;
        ctrl_reg[5] <= 0;
    end
    else if (!o_wb_ack) begin
        if (!ctrl_reg[1]) begin
            if (ctrl_reg[3]) begin
                main_counter <= main_counter + 1;
            end
            else if (ctrl_reg[2] && !o_pwm && !ctrl_reg[5]) begin
                if (main_counter < period_reg) main_counter <= main_counter + 1;
                else begin
                    main_counter <= 0;
                    o_pwm <= 1;
                    ctrl_reg[5] <= 1;
                end
            end
        end
    end
end


// PWM mode
always @(posedge clk_div, posedge i_rst) begin
    if (i_rst) begin
        o_pwm <= 0;
    end
    else if (!o_wb_ack) begin
        if (ctrl_reg[1]) begin
            if (ctrl_reg[2] && ctrl_reg[4]) begin
                main_counter <= (main_counter < MAX_DC)? main_counter + 1 : 1;
            end
        end 
    end
end

always @(main_counter) begin
    o_pwm = ((main_counter <= duty_cycle) && !o_wb_ack);
end








    

endmodule