`timescale 1ns/1ps
`include "constant.v"

module EXT (
    input [15:0] imm16,
    input [1:0] EXT_sel,
    output [31:0] imm32
);

wire [31:0] zero_extend , sign_extend , lui_extend;
assign zero_extend = {{16{1'b0}},imm16};
assign sign_extend = {{16{imm16[15]}},imm16};
assign lui_extend = {imm16,16'b0};

assign imm32 = (EXT_sel == `EXT_ZERO) ? zero_extend : 
               (EXT_sel == `EXT_SIGN) ? sign_extend :
               (EXT_sel == `EXT_LUI) ? lui_extend : zero_extend;

endmodule