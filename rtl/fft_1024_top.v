module fft_1024_top(	
input						clk						,
input						rst						,//低电平复位	
input			[7:0]		rd_data	 				,

output	reg		[9:0]		addr					,
output  reg		[8:0]		wr_addr					,
output 			[7:0] 		amplitude						 
);
/************************/
localparam idle = 0;
localparam read_rom = 2;

reg                 [2:0]       state                   ;
reg                 [2:0]       next_state              ;

wire     						o_axi4s_data_tvalid		;
reg 				[15:0]		i_axi4s_data_tdata 		;
reg 							i_axi4s_data_tlast 		;
reg								i_axi4s_data_tvalid		;
wire 				[15:0]		o_axi4s_data_tdata 		;
wire		         			o_axi4s_data_tready		;
wire     						o_axi4s_data_tlast		;
wire	signed		[7:0]		o_real_date				;
wire	signed		[7:0]		o_imag_date				;
wire				[23:0]		o_axi4s_data_tuser		;
always @(posedge clk) begin
    if (~rst) begin
        state <= idle;
        addr  <= 10'd0;
    end else begin
        state <= next_state;
        if (state == read_rom) begin
            addr <= addr + 1;
        end else begin
            addr <= 10'd0;
        end
    end
end

always @(*) begin
    next_state           = state;
    i_axi4s_data_tvalid  = 1'b0;
    i_axi4s_data_tlast   = 1'b0;
    i_axi4s_data_tdata   = 16'd0;

    case (state)
        idle: begin
            if (o_axi4s_data_tready)
                next_state = read_rom;
        end
        read_rom: begin
            i_axi4s_data_tvalid = 1'b1;
            i_axi4s_data_tdata  = {8'd0, rd_data-8'b0111_1111};
            if (addr == 10'd1023) begin
                next_state = idle;
                i_axi4s_data_tlast = 1'b1;
            end
        end
    endcase
end
assign o_real_date = o_axi4s_data_tvalid ? o_axi4s_data_tdata[7:0]: 0;
assign o_imag_date = o_axi4s_data_tvalid ? o_axi4s_data_tdata[15:8]: 0;
/****************/	
fft_1024 u_fft_1024 (
  .i_axi4s_data_tdata(i_axi4s_data_tdata),      // input [15:0]
  .i_axi4s_data_tvalid(i_axi4s_data_tvalid),    // input
  .i_axi4s_data_tlast(i_axi4s_data_tlast),      // input
  .o_axi4s_data_tready(o_axi4s_data_tready),    // output
  .i_axi4s_cfg_tdata(1'b1),        				// input fft模式
  .i_axi4s_cfg_tvalid(1'b1),      				// input 动态配置
  .i_aclk(clk),                              	// input
  .o_axi4s_data_tdata(o_axi4s_data_tdata),      // output [15:0]
  .o_axi4s_data_tvalid(o_axi4s_data_tvalid),    // output
  .o_axi4s_data_tlast(o_axi4s_data_tlast),      // output
  .o_axi4s_data_tuser(o_axi4s_data_tuser),      // output [23:0]
  .o_alm(o_alm),                                // output
  .o_stat(o_stat)                               // output
);
/*****************/

wire signed[16:0]		x			;
wire signed[16:0]		y			;
wire 		[7:0]		mozhi		;
cordic u_cordic(
.	clk		(clk)		,
.	rst		(rst)		,
.	x		(x	)		,
.	y		(y	)		,
.	mozhi	(mozhi)		
);
assign  x = {o_real_date[7],o_real_date}<<<8 ;
assign  y = {o_imag_date[7],o_imag_date}<<<8 ;
/*****************/
wire [4:0] room ;
assign room = o_axi4s_data_tuser[20:16]-5'b01001;
assign amplitude=mozhi<<<room;

always@(*)begin
if(o_axi4s_data_tvalid == 1&&o_axi4s_data_tuser[9:0]>9&&o_axi4s_data_tuser[9:0]<522)	
	wr_addr=o_axi4s_data_tuser[8:0]-10;
	else
	wr_addr=0;
end
/*************/

endmodule




