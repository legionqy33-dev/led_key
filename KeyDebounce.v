module KeyDebounce #(
    parameter CLK_FREQ = 50_000_000,  
    parameter KEY_CNT  = 8          
)(
    input                  clk,    
    input      [KEY_CNT-1:0] keys,    
    output reg [KEY_CNT-1:0] keys_stable
);

parameter DEBOUNCE_TIME_MS = 20;  
parameter DEBOUNCE_CNT = (CLK_FREQ * DEBOUNCE_TIME_MS) / 1000 - 1;  

reg [19:0] debounce_cnt [KEY_CNT-1:0];  
reg [KEY_CNT-1:0] keys_sync1, keys_sync2;
reg [KEY_CNT-1:0] key_state=8'b11111111; // 记录按键当前状态

// 声明 i 变量，用于循环
integer i;

// 初始化按键状态为释放（高电平）
always @(posedge clk) begin
    for (i = 0; i < KEY_CNT; i = i + 1) begin
        debounce_cnt[i] <= 20'd0;
    end
    // 三重同步寄存器消除亚稳态
    keys_sync1 <= keys;
    keys_sync2 <= keys_sync1;
end

// 按键消抖逻辑 - 对按下和释放都进行消抖
genvar j;
generate
    for (j = 0; j < KEY_CNT; j = j + 1) begin : DEBOUNCE_LOOP
        always @(posedge clk) begin
            if (keys_sync2[j] == 1'b0 && key_state[j] == 1'b1) begin
                // 检测到按键按下，开始按下消抖
                if (debounce_cnt[j] < DEBOUNCE_CNT) begin
                    debounce_cnt[j] <= debounce_cnt[j] + 20'd1;
                end else begin
                    // 按下消抖完成，更新按键状态
                    key_state[j] <= 1'b0;
                    keys_stable[j] <= 1'b0;
                    debounce_cnt[j] <= 20'd0;
                end
            end
            else if (keys_sync2[j] == 1'b1 && key_state[j] == 1'b0) begin
                // 检测到按键释放，开始释放消抖
                if (debounce_cnt[j] < DEBOUNCE_CNT) begin
                    debounce_cnt[j] <= debounce_cnt[j] + 20'd1;
                end else begin
                    // 释放消抖完成，更新按键状态
                    key_state[j] <= 1'b1;
                    keys_stable[j] <= 1'b1;
                    debounce_cnt[j] <= 20'd0;
                end
            end
            else begin
                // 没有状态变化，重置计数器
                debounce_cnt[j] <= 20'd0;
            end
        end
    end
endgenerate

endmodule
