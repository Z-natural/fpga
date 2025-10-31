module adc_get(
input wire clk_50M,
input wire rst_n,
//input wire [7:0] adc_data,
output wire [7:0] adc_data_out,
output wire adc_clk,
output wire adc_sign,
output wire [9:0] ram_rd_addr,    // RAM读地址(0~1023)
output wire [7:0] ram_rd_data,    // RAM读出数据
output reg data_full             // 1024点存满标志
);
wire [7:0] adc_data;
reg [7:0] adc_data_jicun;
reg [7:0] adc_data_end;
reg [7:0] adc_data_sys;
reg adc_end_sign;
wire pll_lock;
wire ad_clk;

///////////////////////////////////////////////////////////////////
// RAM控制信号
reg [9:0]  wr_addr;                 // 写地址计数器(0~1023)
wire       wr_en;                   // RAM写使能
wire       wr_rst_int;              // RAM写复位(高有效)
wire       rd_rst_int;              // RAM读复位(高有效)
reg [9:0]  read_counter;

// 复位信号转换（全局低有效→RAM高有效）
assign wr_rst_int = ~rst_n;
assign rd_rst_int = ~rst_n;

// 写使能：数据有效且未存满时允许写入
assign wr_en = adc_end_sign & pll_lock & (~data_full);

///////////////////////////////////////////////////////////adc数据采集
pll adc_pll(
.clkin1(clk_50M),
.pll_lock(pll_lock),
.clkout0(ad_clk));

always@(posedge ad_clk or negedge rst_n)
begin if(rst_n==1'b0)begin
		adc_data_jicun<=8'b0;
		adc_data_end<=8'b0;
		adc_data_sys<=8'b0;
		adc_end_sign<=1'b0;
		end else if(pll_lock==1'b1)begin
			adc_data_jicun<=adc_data;
			adc_data_end<=adc_data_jicun;
			adc_data_sys<=adc_data_end;
			adc_end_sign<=(adc_data_sys!=adc_data_jicun);
		end else begin 
			adc_data_jicun<=8'b0;
			adc_data_end<=8'b0;
			adc_data_sys<=8'b0;
			adc_end_sign<=1'b0;
			adc_end_sign<=1'b0;
		end
end

/////////////////////////////////////////////////////////
// 写地址计数与存满标志（核心：连续存储1024点）
always @(posedge ad_clk or negedge rst_n) begin
    if (!rst_n) begin
        wr_addr <= 10'd0;
        data_full <= 1'b0;
    end else if (wr_en) begin  // 数据有效且未存满
		if(wr_addr == 10'd1023)begin
		wr_addr<=10'b0;
		data_full<=1'b1;
		end else begin
        wr_addr <= wr_addr + 1'b1;               // 地址递增
        data_full <= (wr_addr == 10'd1022)? 1'b1:data_full;      // 第1023地址写入后标志置位
		end
    end
end

always @(posedge ad_clk or negedge rst_n) begin
	if(!rst_n) begin
		read_counter<=10'd0;
	end else if(data_full) begin
		read_counter<=read_counter+1'b1;
	end
end

assign ram_rd_addr=read_counter;

// 例化RAM IP核（1024x8，双端口，与ADC同时钟）
ram u_ram (
    .wr_data (adc_data_end),  // 写数据：ADC处理后的数据
    .wr_addr (wr_addr),       // 写地址：自动递增的计数器
    .wr_en   (wr_en),         // 写使能：控制数据写入
    .wr_clk  (ad_clk),        // 写时钟：与ADC时钟同步
    .wr_rst  (wr_rst_int),    // 写复位：全局复位转换
    .rd_data (ram_rd_data),   // 读数据：输出到外部
    .rd_addr (read_counter),   // 读地址：外部输入
    .rd_clk  (ad_clk),        // 读时钟：与ADC时钟同步
    .rd_rst  (rd_rst_int)     // 读复位：全局复位转换
);
///////////////////////////////////////////////////////////

assign adc_clk=ad_clk;
assign adc_data_out=adc_data_end;
assign adc_sign=adc_end_sign&pll_lock;
///////////////////////////////////////////////////
wire	[9:0]		addr	;
adc_rom u_adc_rom (
  .addr(addr),          // input [9:0]
  .clk(ad_clk),            // input
  .rst(rst_n),            // input
  .rd_data(adc_data)     // output [7:0]
);

assign	addr=wr_addr;

endmodule