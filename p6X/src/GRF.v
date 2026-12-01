`timescale 1ns/1ps
module GRF (
    input clk,
    input reset,
    input WE,
    input [4:0] A1,
    input [4:0] A2,
    input [4:0] A3,
    input [31:0] WD,
    input [31:0] WPC,
    output [31:0] RD1,
    output [31:0] RD2
);

reg [31:0] register[0:31];
integer i;
wire real_we;
assign real_we = (WE && A3 != 5'b0);

always @(posedge clk) begin
    if (reset) begin
        for (i = 0;i < 32;i = i + 1) begin
            register[i] <= 32'b0;
        end
    end
    else if (real_we) begin
        $display("%d@%h: $%d <= %h",$time,WPC,A3,WD);
        register[A3] <= WD;
    end
end   

assign RD1 = (real_we && A3 == A1) ? WD : register[A1];
assign RD2 = (real_we && A3 == A2) ? WD : register[A2];

endmodule