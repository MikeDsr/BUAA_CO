`ifndef CONSTANT_V
`define CONSTANT_V

// ALU
`define ALU_ADD    4'd0
`define ALU_SUB    4'd1
`define ALU_OR     4'd2
`define ALU_AND    4'd3
`define ALU_SLT    4'd4
`define ALU_PASSA  4'd5
`define ALU_PASSB  4'd6

// NPC
`define NPC_PC4    3'd0
`define NPC_IMM26  3'd1
`define NPC_GRF    3'd2
`define NPC_IMM16  3'd3
`define NPC_CUSTOM 3'd4

// EXT
`define EXT_ZERO   2'd0
`define EXT_SIGN   2'd1
`define EXT_LUI    2'd2

// GRF_WD
`define WD_DM      3'd0
`define WD_ALU     3'd1
`define WD_PC8     3'd2

// A3
`define A3_RT      2'd0
`define A3_RD      2'd1
`define A3_RA      2'd2
`define A3_ZERO    2'd3

// AT : none
`define T_NONE     4'hf

// forward and stall
`define FW(t_new, rX, A3, we) ((we) && (A3) != 5'd0 && (rX) == (A3) && (t_new) == 4'd0)
`define ST(use, t_new, rX, A3, we) ((we) && (A3) != 5'd0 && (rX) == (A3) && (use) != `T_NONE && (t_new) != `T_NONE && (use) < (t_new))

// ===== [NEW-0] =====
`define IS_NEW(ins) (1'b0)

`endif
