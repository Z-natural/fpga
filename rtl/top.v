module top(
    input               clk,
    input               rst,//低位有效
	input				start
);
parameter Idle = 3'd0;
parameter Adc=3'd1;
parameter FFt =3'd2;
parameter MAX8=3'd3
parameter Uart=3'd4;
reg[1:0] current_state;
reg[1:0] next_state;

reg					en_fft			;
reg	wr_rst_max8;
reg	rd_rst_max8;

reg		[8:0]		rd_uartaddr		;
wire	[8:0]		wr_uartaddr		;
reg  				wr_en			;
reg 				max8_en			;
reg					rd_rst			;
reg					wr_rst			;
reg					adc_en			;
wire	[9:0]		ram_rd_addr 	;
reg		[8:0]		rd_maxdata		;
//wire				data_full		;
reg 	[9:0]		test_cnt		;
wire	[7:0] 		wr_uartdata		;
wire	[7:0]		rd_uartdata		;
wire 	[7:0]		ram_rd_data		;

always@(posedge clk or negedge rst)begin
if(!rst)
	current_state<=Idle;
else
	current_state<=next_state;
end

always@(*)begin
case(current_state)
	Idle:begin
if(start)
	next_state=Adc;
else 
	next_state=Idle;end
	Adc:begin
if(1)
	next_state=FFt;
else 
	next_state=Adc;end
	FFt:begin
if(wr_uartaddr==511)
	next_state=MAX8;
else 
	next_state=FFt;end
	MAX8:begin
if(big_data_addr==63)
	next_state=Uart;
else 
	next_state=MAX8;end
	Uart:begin
if(rd_uartaddr==511)
	next_state=FFt;
else	
	next_state=Uart;end	
endcase
end

always@(*)begin
case(current_state)
	Idle:begin
	adc_en=1;
	rd_rst=1;
	wr_rst=1;
	en_fft=0;
	max8_en=0;
	wr_en=0;end
	Adc:begin
	adc_en=0;//0
	rd_rst=1;
	wr_rst=1;
	en_fft=0;
	max8_en=0;
	wr_en=0;end
	FFt:begin//fft
	adc_en=1;
	rd_rst=1;
	wr_rst=0;//0
	en_fft=1;//1
	max8_en=0;
	wr_en=1;//1
	end
	MAX8:begin//max8
	adc_en=1;
	rd_rst=1;
	wr_rst=1;
	en_fft=0;
	max8_en=1;//1
	wr_en=0;end
	Uart:begin//uart
	adc_en=1;
	rd_rst=0;//0
	wr_rst=1;
	en_fft=0;
	max8_en=0;
	wr_en=0;end
endcase
end

adc_rom u_adc_rom (
  .addr(ram_rd_addr),          // input [9:0]
  .clk(clk),            // input
  .rst(adc_en),            // input
  .rd_data(ram_rd_data)     // output [7:0]
);

//adc_get	u_adc_get(
//. clk_50M		(clk		)	,
//. rst_n			(adc_en		)	,
////. adc_data		(adc_data	)	,
//. adc_data_out	(adc_data_out)	,
//. adc_clk		(adc_clk	)	,
//. adc_sign		(adc_sign	)	,
//. ram_rd_addr	(ram_rd_addr)	,    // RAM读地址(0~1023)
//. ram_rd_data	(ram_rd_data)	,    // RAM读出数据
//. data_full     (data_full  )        // 1024点存满标志
//);
wire [7:0]  wr_data_fft ;
wire [8:0] 	wr_addr_fft ;
fft_1024_top u_fft_1024_top(	
.		clk			(clk)				, 
.		rst			(en_fft)			,//低电平复位	
.		rd_data		(ram_rd_data) 		,
.		addr		(ram_rd_addr)		,
.		wr_addr		(wr_addr_fft)		,
.		amplitude	(wr_data_fft)		 				 
);
wire [8:0]	rd_addr_max8;
wire [7:0]	rd_data_max8;
max8_ram u_max8_ram (
  .wr_data(wr_data_fft),    // input [7:0]
  .wr_addr(wr_addr_fft),    // input [8:0]
  .wr_en(wr_en),        // input
  .wr_clk(clk),      // input
  .wr_rst(wr_rst_max8),      // input
  .rd_addr(rd_addr_max8),    // input [8:0]
  .rd_data(rd_data_max8),    // output [7:0]
  .rd_clk(clk),      // input
  .rd_rst(rd_rst_max8)       // input	
);
wire [7:0] wr_uartdata;
wire [8:0] wr_uartaddr;
max8 u_max8(
.	clk				(clk			)	,//input
.	max8_en			(max8_en		)	,//input
.	data			(rd_data_max8	)	,//input             
.	big_data_addr	(wr_addr_uart	)	,//output  
.	big_data		(wr_addr_uart	)	,//output        
.	data_addr       (rd_addr_max8   )	//output 
);
uart_ram u_uart_ram (
  .wr_data(wr_uartdata),    // input [7:0]
  .wr_addr(wr_uartaddr),    // input [8:0]
  .wr_en(wr_en),        // input
  .wr_clk(clk),      // input
  .wr_rst(wr_rst),      // input
  .rd_addr(rd_maxaddr),    // input [8:0]
  .rd_data(rd_maxdata),    // output [7:0]
  .rd_clk(clk),      // input
  .rd_rst(rd_rst)       // input
);

always@(posedge clk or negedge rst)begin
if(!rst)
	rd_uartaddr<=0;
else if(current_state==Uart&&test_cnt==200)
		rd_uartaddr <= rd_uartaddr+1;
	 else
		rd_uartaddr<=0;
end
always@(posedge clk or negedge rst)begin
	if(!rst)
	test_cnt<=0;
else if(current_state==Uart)begin
		if(test_cnt==200)
			test_cnt<=test_cnt;
		else
			test_cnt<=test_cnt+1;end
else
	test_cnt<=0;	
end

GTP_GRS GRS_INST(
    .GRS_N (1'b1)
);
endmodule