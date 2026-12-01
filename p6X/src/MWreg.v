`timescale 1ns/1ps
module MWreg (
    input clk,
    input reset,
    input MW_en,
    input MW_clear,
    input [31:0] M_Instr,
    input [31:0] M_pcplus8,
    input [31:0] M_pc,
    input [31:0] M_result,
    input [31:0] M_data,
    input [4:0] M_A3,
    input M_condition,
    output reg [31:0] W_Instr,
    output reg [31:0] W_pcplus8,
    output reg [31:0] W_pc,
    output reg [31:0] W_result,
    output reg [31:0] W_data,
    output reg [4:0] W_A3,
    output reg W_condition
);

always @(posedge clk) begin
    if (reset || MW_clear) begin
        W_Instr <= 32'd0;
        W_pcplus8 <= 32'd0;
        W_pc <= 32'd0;
        W_result <= 32'd0;
        W_data <= 32'd0;
        W_A3 <= 5'd0;
        W_condition <= 1'b0;
    end
    else if (MW_en) begin
        W_Instr <= M_Instr;
        W_pcplus8 <= M_pcplus8;
        W_pc <= M_pc;
        W_result <= M_result;
        W_data <= M_data;
        W_A3 <= M_A3;
        W_condition <= M_condition;
    end
end

endmodule