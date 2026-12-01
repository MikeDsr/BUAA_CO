`timescale 1ns/1ps
module IM (
    input [31:0] address,
    output [31:0] order
);

reg  [31:0] ROM[0:4095];
wire [11:0] ROM_address;
wire [31:0] offset;

integer i;
initial begin
    for (i = 0;i < 4096;i = i + 1) begin
        ROM[i] = 32'b0;
    end
    $readmemh("code.txt",ROM);
end

assign offset = (address - 32'h00003000);
assign ROM_address = offset[13:2];
assign order = ROM[ROM_address];

endmodule