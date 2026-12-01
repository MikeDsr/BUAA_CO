`timescale 1ns/1ps
module DM (
    input clk,
    input reset,
    input WE,
    input [31:0] address,
    input [31:0] WD,
    input [31:0] M_PC,
    output [31:0] data
);

reg [31:0] RAM[0:3071];
wire [11:0] RAM_address;
assign RAM_address = address[13:2];
integer i;

always @(posedge clk) begin
    if (reset) begin
        for (i = 0;i < 3072;i = i + 1) begin
            RAM[i] <= 32'b0;
        end
    end
    else begin
        if (WE) begin
            $display("%d@%h: *%h <= %h",$time,M_PC,{address[31:2],2'b00},WD);
            RAM[RAM_address] <= WD;
        end
    end
end

assign data = RAM[RAM_address];

endmodule