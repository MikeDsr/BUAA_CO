`timescale 1ns/1ps
module PC (
    input clk,
    input reset,
    input [31:0] NPC,
    input PC_en,
    output [31:0] PC
);

reg [31:0] temp;

always @(posedge clk) begin
    if (reset) begin
        temp <= 32'h00003000;
    end
    else if (PC_en) begin
        temp <= NPC;
    end
end

assign PC = temp;

endmodule