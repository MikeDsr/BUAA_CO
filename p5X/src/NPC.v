module NPC (
    input [31:0] PC,
    input [25:0] imm26,
    input [31:0] GRF,
    input [15:0] imm16,
    input [2:0] NPC_sel,
    input condition,
    input Req,
    input [31:0] EXC_pc,
    output [31:0] NPC
);

parameter [2:0] PC_PLUS4 = 3'd0 , PC_IMM26 = 3'd1 , PC_GRF = 3'd2 , PC_IMM16 = 3'd3 , PC_EPC = 3'd4;

wire [31:0] NPC_plus4;
wire [31:0] NPC_imm26;
wire [31:0] NPC_GRF;
wire [31:0] NPC_imm16;
wire [31:0] NPC_normal;

assign NPC_plus4 = PC + 32'd4;
assign NPC_imm26 = {NPC_plus4[31:28],imm26,{2'b00}};
assign NPC_GRF = GRF;
assign NPC_imm16 = {{14{imm16[15]}},imm16,{2'b00}} + NPC_plus4;

assign NPC_normal = (NPC_sel == PC_PLUS4) ? NPC_plus4 : 
                    (NPC_sel == PC_IMM26) ? NPC_imm26 : 
                    (NPC_sel == PC_GRF) ? NPC_GRF : 
                    (NPC_sel == PC_EPC) ? EXC_pc :
                    (NPC_sel == PC_IMM16 && condition == 1'b1) ? NPC_imm16 : NPC_plus4;

assign NPC = (Req) ? 32'h00004180 : NPC_normal;
endmodule