`timescale 1ns/1ps
`include "constant.v"

module ALU (
    input [31:0] A,
    input [31:0] B,
    input [3:0] ALU_sel,
    output [31:0] result
);

assign result = (ALU_sel == `ALU_ADD) ? (A + B) :
                (ALU_sel == `ALU_SUB) ? (A - B) :
                (ALU_sel == `ALU_OR) ? (A | B) :
                (ALU_sel == `ALU_AND) ? (A & B) :
                (ALU_sel == `ALU_SLT) ? {31'b0, ($signed(A) < $signed(B))} :
                (ALU_sel == `ALU_PASSA) ? A :
                (ALU_sel == `ALU_PASSB) ? B : 32'b0;

endmodule