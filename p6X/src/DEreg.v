`timescale 1ns/1ps
module DEreg (
    input clk,
    input reset,
    input DE_en,
    input DE_clear,
    input [31:0] D_Instr,
    input [31:0] D_pcplus8,
    input [31:0] D_pc,
    input [31:0] D_RD1,
    input [31:0] D_RD2,
    input [4:0] D_A3,
    input [31:0] D_imm32,
    input D_condition,
    output reg [31:0] E_Instr,
    output reg [31:0] E_pcplus8,
    output reg [31:0] E_pc,
    output reg [31:0] E_RD1,
    output reg [31:0] E_RD2,
    output reg [4:0] E_A3,
    output reg [31:0] E_imm32,
    output reg E_condition
);

always @(posedge clk) begin
    if (reset || DE_clear) begin
        E_Instr <= 32'd0;
        E_pcplus8 <= 32'd0;
        E_pc <= 32'd0;
        E_RD1 <= 32'd0;
        E_RD2 <= 32'd0;
        E_A3 <= 5'd0;
        E_imm32 <= 32'd0;
        E_condition <= 1'b0;
    end
    else if (DE_en) begin
        E_Instr <= D_Instr;
        E_pcplus8 <= D_pcplus8;
        E_pc <= D_pc;
        E_RD1 <= D_RD1;
        E_RD2 <= D_RD2;
        E_A3 <= D_A3;
        E_imm32 <= D_imm32;
        E_condition <= D_condition;
    end
end

endmodule