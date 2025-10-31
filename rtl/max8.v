module max8 (
    input        clk,
    input        max8_en,
    input  [7:0] data,          
    
    output reg [6:0] big_data_addr,  
    output reg [7:0] big_data,       
    output reg [9:0] data_addr       
);

reg [3:0] cnt;  
always @(posedge clk) begin
    if (~max8_en) begin
        cnt           <= 4'd0;
        data_addr     <= 10'd0;
        big_data      <= 8'd0;
        big_data_addr <= 7'd0;
    end else begin
        data_addr <= data_addr + 1;
        if (data > big_data ||cnt == 0) big_data <= data;
        if (cnt == 4'd7)begin
            cnt <= 4'd0;
			big_data_addr <= big_data_addr + 1;  
		end
        else
            cnt <= cnt + 1;
    end
end

endmodule