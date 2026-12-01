`timescale 1ns/1ps
`include "constant.v"

module Controller (
    input [31:0] Instr,
    output reg [2:0] NPC_sel,
    output reg instr_type,
    output reg [3:0] ALU_sel,
    output reg [1:0] EXT_sel,
    output reg RT_in,
    output reg [1:0] A3_sel,
    output reg GRF_we,
    output reg [2:0] WD_sel,
    output reg DM_we,
    output reg [3:0] t_rs,
    output reg [3:0] t_rt,
    output reg [3:0] t
);

wire [5:0] opcode = Instr[31:26];
wire [5:0] funct = Instr[5:0];
wire op_zero;
assign op_zero = (opcode == 6'b0);

wire nop,add,sub,ori,lw,sw,beq,lui,j,jr,jalr,jal;

assign nop = (op_zero && funct == 6'b0);
assign add = (op_zero && funct == 6'h20);
assign sub = (op_zero && funct == 6'h22);
assign ori = (opcode == 6'h0d);
assign lw = (opcode == 6'h23);
assign sw = (opcode == 6'h2b);
assign beq = (opcode == 6'h04);
assign lui = (opcode == 6'h0f);
assign j = (opcode == 6'h02);
assign jr = (op_zero && funct == 6'h08);
assign jalr = (op_zero && funct == 6'h09);
assign jal = (opcode == 6'h03);
wire newi = `IS_NEW(Instr);

always @(*) begin
    // default : nop
    NPC_sel = `NPC_PC4; instr_type = 1'b0; ALU_sel = `ALU_ADD; EXT_sel = `EXT_ZERO; RT_in  = 1'b0;
    A3_sel = `A3_RT; GRF_we = 1'b0; DM_we  = 1'b0; WD_sel = `WD_ALU;
    t_rs = `T_NONE; t_rt = `T_NONE; t = `T_NONE;

    if (add) begin
        GRF_we = 1'b1; A3_sel = `A3_RD; ALU_sel = `ALU_ADD;
        t_rs = 4'd1; t_rt = 4'd1; t = 4'd2;
    end
    else if (sub) begin
        GRF_we = 1'b1; A3_sel = `A3_RD; ALU_sel = `ALU_SUB;
        t_rs = 4'd1; t_rt = 4'd1; t = 4'd2;
    end
    else if (ori) begin
        GRF_we = 1'b1; A3_sel = `A3_RT; ALU_sel = `ALU_OR;
        EXT_sel = `EXT_ZERO; RT_in = 1'b1;
        t_rs = 4'd1; t = 4'd2;
    end
    else if (lui) begin
        GRF_we = 1'b1; A3_sel = `A3_RT; ALU_sel = `ALU_PASSB;
        EXT_sel = `EXT_LUI;  RT_in = 1'b1;
        t = 4'd0;
    end
    else if (lw) begin
        GRF_we = 1'b1; A3_sel = `A3_RT; ALU_sel = `ALU_ADD;
        EXT_sel = `EXT_SIGN; RT_in = 1'b1; WD_sel = `WD_DM;
        t_rs = 4'd1; t = 4'd3;
    end
    else if (sw) begin
        DM_we = 1'b1; ALU_sel = `ALU_ADD;
        EXT_sel = `EXT_SIGN; RT_in = 1'b1;
        t_rs = 4'd1; t_rt = 4'd2;
    end
    else if (beq) begin
        NPC_sel = `NPC_IMM16;
        t_rs = 4'd0; t_rt = 4'd0;
    end
    else if (j) begin
        NPC_sel = `NPC_IMM26;
    end
    else if (jal) begin
        NPC_sel = `NPC_IMM26; GRF_we = 1'b1; A3_sel = `A3_RA; WD_sel = `WD_PC8;
        t = 4'd0;
    end
    else if (jr) begin
        NPC_sel = `NPC_GRF;
        t_rs = 4'd0;
    end
    else if (jalr) begin
        NPC_sel = `NPC_GRF; GRF_we = 1'b1; A3_sel = `A3_RD; WD_sel = `WD_PC8;
        t_rs = 4'd0; t = 4'd0;
    end
    else if (newi) begin
        
    end


    // nop default
end

// ALU_sel : `ALU_ADD(default) ; `ALU_SUB ; `ALU_OR ; `ALU_AND ; ALU_SLT ; `ALU_PASSA ; `ALU_PASSB ;
// NPC_sel : `NPC_PC4(default) ; `NPC_IMM26 ; `NPC_GRF ; `NPC_IMM16 ; `NPC_CUSTOM
// GRF_we : 1'b1->write in register ; 1'b0->default ;
// EXT_sel : `EXT_ZERO(default) ; `EXT_SIGN ; `EXT_LUI ; new : 2'd3
// WD_sel : `WD_DM ; `WD_ALU(default) ; `WD_PC8 ; new : 3'd3       (value to write in register)
// DM_we : 1'b1->write in memory ; 1'b0->default
// RT_in : 1'b1->I(B-imm32) ; 1'b0->R(B-RD2)                       (default : 1'b0)
// A3_sel : `A3_RT(default) ; `A3_RD ; `A3_RA ; `A3_ZERO           (which register to write)

// D->0 ; E->1 ; M->2 ; W->3 ;
// t->time  to write in register ; t_rs->time to use rs ; t_rt->time to use rt ;
endmodule