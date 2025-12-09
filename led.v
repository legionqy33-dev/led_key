module led #(
    parameter CLK_FREQ = 50_000_000  
)(
    input         clk,
    input  [7:0]  keys,   
    output reg [7:0] led = 8'b00010000  // 初始值为 LED 4 亮
);

wire [7:0] keys_stable;  

localparam CLK_1S_MAX = CLK_FREQ - 1;
reg [25:0] clk_cnt = 26'd0;  // 初始化计数器
reg clk_1s_reg;  // 1秒周期标志

reg [3:0] time_state;    
localparam TIME_STATE_MAX = 15;  // 最大时间状态

reg [7:0] keys_stable_reg;
wire [7:0] key_press;

KeyDebounce #(
    .CLK_FREQ(CLK_FREQ),
    .KEY_CNT(8)
) u_keydeb (
    .clk(clk),
    .keys(keys),
    .keys_stable(keys_stable)
);

// 1秒计时器
always @(posedge clk) begin
    if (clk_cnt >= CLK_1S_MAX) begin
        clk_cnt <= 26'd0;
        clk_1s_reg <= 1'b1;  
    end else begin
        clk_cnt <= clk_cnt + 26'd1;
        clk_1s_reg <= 1'b0; 
    end
end

// 时间状态逻辑，控制LED的闪烁
always @(posedge clk) begin
    if (clk_1s_reg) begin 
        if (time_state >= TIME_STATE_MAX) begin
            time_state <= 4'd0;
        end else begin
            time_state <= time_state + 4'd1;
        end
    end else begin
        time_state <= time_state; // 保持状态
    end
end

// 同步 keys_stable 信号
always @(posedge clk) begin
    keys_stable_reg <= keys_stable;
end

// 按键按下检测信号
assign key_press = (~keys_stable) & keys_stable_reg;  

// LED 控制逻辑
always @(posedge clk) begin
    // LED 0 ~ 3 闪烁逻辑
    if (clk_1s_reg) begin
        led[0] <= ~led[0];  // 每 1 秒翻转 LED 0
        if (time_state[0] == 1'b0) led[1] <= ~led[1];  // 每 2 秒翻转 LED 1
        if (time_state[1:0] == 2'b00) led[2] <= ~led[2];  // 每 4 秒翻转 LED 2
        if (time_state[2:0] == 3'b000) led[3] <= ~led[3];  // 每 8 秒翻转 LED 3
    end
    
    // LED 4 ~ 7 按键控制
    if (key_press[0]) led[0] <= ~led[0];
    if (key_press[1]) led[1] <= ~led[1];
    if (key_press[2]) led[2] <= ~led[2];
    if (key_press[3]) led[3] <= ~led[3];
    if (key_press[4]) led[4] <= ~led[4];
    if (key_press[5]) led[5] <= ~led[5];
    if (key_press[6]) led[6] <= ~led[6];
    if (key_press[7]) led[7] <= ~led[7];
end

endmodule
