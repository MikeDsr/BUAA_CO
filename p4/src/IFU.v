module IFU (
    input clk,
    input reset,
    input [31:0] NPC,
    output [31:0] order,
    output [31:0] PC
);

wire [31:0] address;

PC IFU_PC (
    .clk(clk),
    .reset(reset),
    .NPC(NPC),
    .PC(address)
);

IM IFU_IM (
    .address(address),
    .order(order)
);

assign PC = address;

endmodule