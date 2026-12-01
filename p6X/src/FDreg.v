`timescale 1ns/1ps
module FDreg (
    input clk,
    input reset,
    input FD_en,
    input FD_clear,
    input [31:0] F_Instr,
    input [31:0] F_pcplus8,
    input [31:0] F_pc,
    output reg [31:0] D_Instr,
    output reg [31:0] D_pcplus8,
    output reg [31:0] D_pc
);

always @(posedge clk) begin
    if (reset || FD_clear) begin
        D_Instr <= 32'd0;
        D_pcplus8 <= 32'd0;
        D_pc <= 32'd0;
    end
    else if (FD_en) begin
        D_Instr <= F_Instr;
        D_pcplus8 <= F_pcplus8;
        D_pc <= F_pc;
    end
end

endmodule