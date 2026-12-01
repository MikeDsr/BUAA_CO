`timescale 1ns/1ps
module EMreg (
    input clk,
    input reset,
    input EM_en,
    input EM_clear,
    input [31:0] E_Instr,
    input [31:0] E_pcplus8,
    input [31:0] E_pc,
    input [31:0] E_result,
    input [31:0] E_RD2,
    input [4:0] E_A3,
    input E_condition,
    output reg [31:0] M_Instr,
    output reg [31:0] M_pcplus8,
    output reg [31:0] M_pc,
    output reg [31:0] M_result,
    output reg [31:0] M_RD2,
    output reg [4:0] M_A3,
    output reg M_condition
);

always @(posedge clk) begin
    if (reset || EM_clear) begin
        M_Instr <= 32'd0;
        M_pcplus8 <= 32'd0;
        M_pc <= 32'd0;
        M_result <= 32'd0;
        M_RD2 <= 32'd0;
        M_A3 <= 5'd0;
        M_condition <= 1'b0;
    end
    else if (EM_en) begin
        M_Instr <= E_Instr;
        M_pcplus8 <= E_pcplus8;
        M_pc <= E_pc;
        M_result <= E_result;
        M_RD2 <= E_RD2;
        M_A3 <= E_A3;
        M_condition <= E_condition;
    end
end

endmodule