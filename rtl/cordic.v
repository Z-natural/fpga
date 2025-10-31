module cordic(
input 						clk,
input 						rst,
input	signed [16:0]		x,
input	signed [16:0]		y,
output  reg    [7:0]	mozhi
);

parameter pipeline = 16;
parameter K = 17'h9B74;			//0.60725294*2^16,

reg signed 	[16:0] 		x0 =0,y0 =0,z0 =0;
reg signed 	[16:0] 		x1 =0,y1 =0,z1 =0;
reg signed 	[16:0] 		x2 =0,y2 =0,z2 =0;
reg signed 	[16:0] 		x3 =0,y3 =0,z3 =0;
reg signed 	[16:0] 		x4 =0,y4 =0,z4 =0;
reg signed 	[16:0] 		x5 =0,y5 =0,z5 =0;
reg signed 	[16:0] 		x6 =0,y6 =0,z6 =0;
reg signed 	[16:0] 		x7 =0,y7 =0,z7 =0;
reg signed 	[16:0] 		x8 =0,y8 =0,z8 =0;
wire signed	[34:0]			 p	  		 ;

always @(posedge clk or negedge rst) begin
    if (!rst) begin
        x0 <= 0; y0 <= 0; z0 <= 0;
    end else begin
        case ({x[16], y[16]})
            2'b00: begin // 第一象限
                x0 <= x;
                y0 <= y; 
                z0 <= 32'd0;
            end
            2'b01: begin // 第四象限 (x≥0, y<0)
                x0 <= x;
                y0 <= -y;  // 镜像到第一象限
                z0 <= -32'd2949120; // -90度补偿
            end
            2'b10: begin // 第二象限 (x<0, y≥0)  
                x0 <= -x; // 镜像到第一象限
                y0 <= y;
                z0 <= 32'd5898240; // 180度补偿
            end
            2'b11: begin // 第三象限 (x<0, y<0)
                x0 <= -x; // 镜像到第一象限
                y0 <= -y;
                z0 <= 32'd2949120; // 90度补偿
            end
        endcase
    end
end

always@(posedge clk or negedge rst)begin//第一次迭代
	if(!rst)begin
		x1 <= 0;
		y1 <= 0;
		z1 <= 0;
	end
	else if(!y0[16]) begin					//和A不同的是，每次判断y坐标的正负，从而决定是顺时针还是逆时针旋转。
		x1 <= x0 + y0;
		y1 <= y0 - x0;
		z1 <= z0 ;
	end
	else begin
		x1 <= x0 - y0;
		y1 <= y0 + x0;
		z1 <= z0 ;		
	end
end 

always@(posedge clk or negedge rst)begin//第二次迭代
	if(!rst)begin
		x2 <= 0;
		y2 <= 0;
		z2 <= 0;
	end
	else if(!y1[16]) begin
		x2 <= x1 + (y1>>>1);
		y2 <= y1 - (x1>>>1);
		z2 <= z1 ;
	end
	else begin
		x2 <= x1 - (y1>>>1);
		y2 <= y1 + (x1>>>1);
		z2 <= z1 ;	
	end
end 

always@(posedge clk or negedge rst)begin//第3次迭代
	if(!rst)begin
		x3 <= 0;
		y3 <= 0;
		z3 <= 0;
	end
	else if(!y2[16]) begin
		x3 <= x2 + (y2>>>2);
		y3 <= y2 - (x2>>>2);
		z3 <= z2 ;
	end
	else begin
		x3 <= x2 - (y2>>>2);
		y3 <= y2 + (x2>>>2);
		z3 <= z2 ;	
	end
end 

always@(posedge clk or negedge rst)begin//第4次迭代
	if(!rst)begin
		x4 <= 0;
		y4 <= 0;
		z4 <= 0;
	end
	else if(!y3[16]) begin
		x4 <= x3 + (y3>>>3);
		y4 <= y3 - (x3>>>3);
		z4 <= z3 ;
	end
	else begin
		x4 <= x3 - (y3>>>3);
		y4 <= y3 + (x3>>>3);
		z4 <= z3 ;	
	end
end 

always@(posedge clk or negedge rst)begin//第5次迭代
	if(!rst)begin
		x5 <= 0;
		y5 <= 0;
		z5 <= 0;
	end
	else if(!y4[16]) begin
		x5 <= x4 + (y4>>>4);
		y5 <= y4 - (x4>>>4);
		z5 <= z4 ;
	end
	else begin
		x5 <= x4 - (y4>>>4);
		y5 <= y4 + (x4>>>4);
		z5 <= z4 ;	
	end
end 

always@(posedge clk or negedge rst)begin//第6次迭代
	if(!rst)begin
		x6 <= 0;
		y6 <= 0;
		z6 <= 0;
	end
	else if(!y5[16]) begin
		x6 <= x5 + (y5>>>5);
		y6 <= y5 - (x5>>>5);
		z6 <= z5 ;
	end
	else begin
		x6 <= x5 - (y5>>>5);
		y6 <= y5 + (x5>>>5);
		z6 <= z5 ;	
	end
end 

always@(posedge clk or negedge rst)begin//第7次迭代
	if(!rst)begin
		x7 <= 0;
		y7 <= 0;
		z7 <= 0;
	end
	else if(!y6[16]) begin
		x7 <= x6 + (y6>>>6);
		y7 <= y6 - (x6>>>6);
		z7 <= z6 ;
	end
	else begin
		x7 <= x6 - (y6>>>6);
		y7 <= y6 + (x6>>>6);
		z7 <= z6 ;	
	end
end 

always@(posedge clk or negedge rst)begin//第8次迭代
	if(!rst)begin
		x8 <= 0;
		y8 <= 0;
		z8 <= 0;
	end
	else if(!y7[16]) begin
		x8 <= x7 + (y7>>>7);
		y8 <= y7 - (x7>>>7);
		z8 <= z7 ;
	end
	else begin
		x8 <= x7 - (y7>>>7);
		y8 <= y7 + (x7>>>7);
		z8 <= z7 ;	
	end
end 
always@(*)begin
mozhi = p[31:24];
end
assign p=x8*K	;
endmodule