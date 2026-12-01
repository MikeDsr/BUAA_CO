`timescale 1ns/1ps
`include "constant.v"

module NPC (
    input [31:0] F_PC,
    input [15:0] imm16,
    input [25:0] imm26,
    input [31:0] GRF,
    input [31:0] custom,
    input [2:0] NPC_sel,
    input D_condition,
    output [31:0] NPC
);
    wire [31:0] npc_pc4 = F_PC + 32'd4;
    wire [31:0] npc_imm16 = F_PC + {{14{imm16[15]}},imm16,2'b00};
    wire [31:0] npc_imm26 = {F_PC[31:28],imm26,2'b00};
    wire [31:0] npc_grf = GRF;

    assign NPC = (NPC_sel == `NPC_CUSTOM) ? custom :
                 (NPC_sel == `NPC_IMM26) ? npc_imm26 :
                 (NPC_sel == `NPC_GRF) ? npc_grf :
                 (NPC_sel == `NPC_IMM16 && D_condition) ? npc_imm16 : npc_pc4;
endmodule