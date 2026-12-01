`timescale 1ns/1ps
`include "constant.v"

module mips (
    input clk,
    input reset
);

// F
wire [31:0] F_pc, F_npc, F_pcplus8, F_Instr;

// D
wire [31:0] D_Instr, D_pc, D_pcplus8;
wire [4:0] D_rs, D_rt, D_rd;
wire [15:0] D_imm16;
wire [25:0] D_imm26;
wire [2:0] D_NPC_sel;
wire D_instr_type;
wire [1:0] D_EXT_sel, D_A3_sel;
wire [3:0] D_t_rs, D_t_rt;
wire [31:0] D_RD1, D_RD2, D_imm32;
wire [31:0] D_fixedRD1, D_fixedRD2;
wire [4:0] D_A3;
reg D_condition;

// E
wire [31:0] E_Instr, E_pc, E_pcplus8, E_RD1, E_RD2, E_imm32;
wire [4:0]  E_A3, E_rs, E_rt;
wire E_condition;
wire [3:0] E_ALU_sel, E_t;
wire E_RT_in, E_GRF_we;
wire [2:0] E_WD_sel;
wire [31:0] E_fixedRD1, E_fixedRD2, E_A, E_B, E_result, E_FD;

// M
wire [31:0] M_Instr, M_pc, M_pcplus8, M_result, M_RD2;
wire [4:0] M_A3, M_rt;
wire M_condition, M_DM_we, M_GRF_we;
wire [2:0] M_WD_sel;
wire [3:0] M_t;
wire [31:0] M_fixedRD2, M_data, M_FD;

// W
wire [31:0] W_Instr, W_pc, W_pcplus8, W_result, W_data;
wire [4:0]  W_A3;
wire W_condition, W_GRF_we;
wire [2:0] W_WD_sel;
wire [3:0] W_t;
wire [31:0] W_WD, W_FD;

// forward and stall
wire [3:0] D_t_rsuse, D_t_rtuse, E_t_new, M_t_new, W_t_new;
wire fw_D_rs_E, fw_D_rs_M, fw_D_rt_E, fw_D_rt_M;
wire fw_E_rs_M, fw_E_rs_W, fw_E_rt_M, fw_E_rt_W, fw_M_rt_W;
wire D_stall;
wire PC_en, FD_en, DE_en, EM_en, MW_en;

// [NEW] signal
wire D_new, E_new, M_new, W_new;
wire [4:0] D_A3_raw, E_rd, M_rs, M_rd;
wire        D_new_clr;
wire [31:0] D_new_npc, D_new_val;
wire [4:0]  D_new_A3;
wire [31:0] E_new_res;
wire [4:0]  E_new_A3;
wire [31:0] M_new_data;
wire [4:0]  M_new_A3;
wire new_stall;
wire FD_clear, DE_clear, EM_clear, MW_clear;
wire [31:0] M_new_wd;  wire M_new_we;  wire cand_M;

// F Instantiation
PC PC (.clk(clk), .reset(reset), .PC_en(PC_en), .NPC(F_npc), .PC(F_pc));
IM IM (.address(F_pc), .order(F_Instr));
NPC NPC (.F_PC(F_pc), .imm16(D_imm16), .imm26(D_imm26), .GRF(D_fixedRD1), .custom(D_new_npc),
         .NPC_sel(D_NPC_sel), .D_condition(D_condition), .NPC(F_npc));
FDreg FDreg (.clk(clk), .reset(reset), .FD_en(FD_en), .FD_clear(FD_clear),
             .F_Instr(F_Instr), .F_pc(F_pc), .F_pcplus8(F_pcplus8),
             .D_Instr(D_Instr), .D_pc(D_pc), .D_pcplus8(D_pcplus8));

// D Instantiation
Controller DCtrl (.Instr(D_Instr), .NPC_sel(D_NPC_sel), .instr_type(D_instr_type),
                  .EXT_sel(D_EXT_sel), .A3_sel(D_A3_sel),
                  .t_rs(D_t_rs), .t_rt(D_t_rt));
GRF GRF (.clk(clk), .reset(reset), .WE(W_GRF_we), .A1(D_rs), .A2(D_rt),
         .A3(W_A3), .WD(W_WD), .WPC(W_pc), .RD1(D_RD1), .RD2(D_RD2));
EXT EXT (.imm16(D_imm16), .EXT_sel(D_EXT_sel), .imm32(D_imm32));
DEreg DEreg (.clk(clk), .reset(reset), .DE_en(DE_en), .DE_clear(DE_clear),
             .D_Instr(D_Instr), .D_pc(D_pc), .D_pcplus8(D_pcplus8),
             .D_RD1(D_fixedRD1), .D_RD2(D_fixedRD2), .D_imm32(D_new ? D_new_val : D_imm32),
             .D_A3(D_A3), .D_condition(D_condition),
             .E_Instr(E_Instr), .E_pc(E_pc), .E_pcplus8(E_pcplus8),
             .E_RD1(E_RD1), .E_RD2(E_RD2), .E_imm32(E_imm32),
             .E_A3(E_A3), .E_condition(E_condition));

// E Instantiation
Controller ECtrl (.Instr(E_Instr), .ALU_sel(E_ALU_sel), .RT_in(E_RT_in),
                  .GRF_we(E_GRF_we), .WD_sel(E_WD_sel), .t(E_t));
ALU ALU (.A(E_A), .B(E_B), .ALU_sel(E_ALU_sel), .result(E_result));
EMreg EMreg (.clk(clk), .reset(reset), .EM_en(EM_en), .EM_clear(EM_clear),
             .E_Instr(E_Instr), .E_pc(E_pc), .E_pcplus8(E_pcplus8),
             .E_result(E_new ? E_new_res : E_result), .E_RD2(E_fixedRD2),
             .E_A3(E_new ? E_new_A3 : E_A3), .E_condition(E_condition),
             .M_Instr(M_Instr), .M_pc(M_pc), .M_pcplus8(M_pcplus8),
             .M_result(M_result), .M_RD2(M_RD2),
             .M_A3(M_A3), .M_condition(M_condition));

// M Instantiation
Controller MCtrl (.Instr(M_Instr), .DM_we(M_DM_we), .GRF_we(M_GRF_we),
                  .WD_sel(M_WD_sel), .t(M_t));
DM DM (.clk(clk), .reset(reset), .WE(M_new ? M_new_we : M_DM_we), .address(M_result),
       .WD(M_new ? M_new_wd : M_fixedRD2), .M_PC(M_pc), .data(M_data));
MWreg MWreg (.clk(clk), .reset(reset), .MW_en(MW_en), .MW_clear(MW_clear),
             .M_Instr(M_Instr), .M_pc(M_pc), .M_pcplus8(M_pcplus8),
             .M_result(M_result), .M_data(M_new ? M_new_data : M_data),
             .M_A3(M_new ? M_new_A3 : M_A3), .M_condition(M_condition),
             .W_Instr(W_Instr), .W_pc(W_pc), .W_pcplus8(W_pcplus8),
             .W_result(W_result), .W_data(W_data),
             .W_A3(W_A3), .W_condition(W_condition));

// W Instantiation
Controller WCtrl (.Instr(W_Instr), .GRF_we(W_GRF_we), .WD_sel(W_WD_sel), .t(W_t));

// Instr
assign D_rs = D_Instr[25:21];
assign D_rt = D_Instr[20:16];
assign D_rd = D_Instr[15:11];
assign D_imm16 = D_Instr[15:0];
assign D_imm26 = D_Instr[25:0];
assign E_rs = E_Instr[25:21];
assign E_rt = E_Instr[20:16];
assign M_rt = M_Instr[20:16];
assign E_rd = E_Instr[15:11];
assign M_rs = M_Instr[25:21];
assign M_rd = M_Instr[15:11];

// data path
assign F_pcplus8 = F_pc + 32'd8;

assign D_A3_raw = (D_A3_sel == `A3_RD) ? D_rd : (D_A3_sel == `A3_RA) ? 5'd31 : (D_A3_sel == `A3_RT) ? D_rt : 5'd0;

always @(*) begin
    if (!D_instr_type) begin
        D_condition = (D_fixedRD1 == D_fixedRD2);
    end
    else begin
        D_condition = 1'b0;
    end
end

assign E_A = E_fixedRD1;
assign E_B = (E_RT_in) ? E_imm32 : E_fixedRD2;

assign W_WD = (W_WD_sel == `WD_DM)  ? W_data : (W_WD_sel == `WD_PC8) ? W_pcplus8 : (W_WD_sel == `WD_ALU) ? W_result : 32'd0;

// AT
assign D_t_rsuse = D_t_rs;
assign D_t_rtuse = D_t_rt;
assign E_t_new = (E_t == `T_NONE) ? `T_NONE : (E_t >= 4'd1) ? (E_t - 4'd1) : 4'd0;
assign M_t_new = (M_t == `T_NONE) ? `T_NONE : (M_t >= 4'd2) ? (M_t - 4'd2) : 4'd0;
assign W_t_new = (W_t == `T_NONE) ? `T_NONE : (W_t >= 4'd3) ? (W_t - 4'd3) : 4'd0;


// forward
assign E_FD = (E_WD_sel == `WD_PC8) ? E_pcplus8 : E_imm32;
assign M_FD = (M_WD_sel == `WD_PC8) ? M_pcplus8 : M_result;
assign W_FD = W_WD;

assign fw_D_rs_E = `FW(E_t_new,D_rs,E_A3,E_GRF_we);
assign fw_D_rs_M = `FW(M_t_new,D_rs,M_A3,M_GRF_we);
assign fw_D_rt_E = `FW(E_t_new,D_rt,E_A3,E_GRF_we);
assign fw_D_rt_M = `FW(M_t_new,D_rt,M_A3,M_GRF_we);
assign fw_E_rs_M = `FW(M_t_new,E_rs,M_A3,M_GRF_we);
assign fw_E_rs_W = `FW(W_t_new,E_rs,W_A3,W_GRF_we);
assign fw_E_rt_M = `FW(M_t_new,E_rt,M_A3,M_GRF_we);
assign fw_E_rt_W = `FW(W_t_new,E_rt,W_A3,W_GRF_we);
assign fw_M_rt_W = `FW(W_t_new,M_rt,W_A3,W_GRF_we);

assign D_fixedRD1 = (fw_D_rs_E) ? E_FD : (fw_D_rs_M) ? M_FD : D_RD1;
assign D_fixedRD2 = (fw_D_rt_E) ? E_FD : (fw_D_rt_M) ? M_FD : D_RD2;
assign E_fixedRD1 = (fw_E_rs_M) ? M_FD : (fw_E_rs_W) ? W_FD : E_RD1;
assign E_fixedRD2 = (fw_E_rt_M) ? M_FD : (fw_E_rt_W) ? W_FD : E_RD2;
assign M_fixedRD2 = (fw_M_rt_W) ? W_FD : M_RD2;

// stall
assign new_stall = (E_new & ((D_t_rsuse < E_t_new & cand(D_rs, E_rs, E_rt)) | (D_t_rtuse < E_t_new & cand(D_rt, E_rs, E_rt))))
                 | (cand_M & M_new & ((D_t_rsuse < M_t_new & cand(D_rs, M_rs, M_rt)) | (D_t_rtuse < M_t_new & cand(D_rt, M_rs, M_rt))));
assign D_stall = new_stall
               | `ST(D_t_rsuse,E_t_new,D_rs,E_A3,E_GRF_we)
               | `ST(D_t_rtuse,E_t_new,D_rt,E_A3,E_GRF_we)
               | `ST(D_t_rsuse,M_t_new,D_rs,M_A3,M_GRF_we)
               | `ST(D_t_rtuse,M_t_new,D_rt,M_A3,M_GRF_we);

assign PC_en = ~D_stall;
assign FD_en = ~D_stall;
assign DE_en = 1'b1;
assign EM_en = 1'b1;
assign MW_en = 1'b1;

assign FD_clear = D_new & D_new_clr & ~D_stall;   // cancel delay slot
assign DE_clear = D_stall;
assign EM_clear = 1'b0;
assign MW_clear = 1'b0;


// ===================== [NEW] ============================
assign D_new = `IS_NEW(D_Instr);
assign E_new = `IS_NEW(E_Instr);
assign M_new = `IS_NEW(M_Instr);
assign W_new = `IS_NEW(W_Instr);
assign D_A3  = D_new ? D_new_A3 : D_A3_raw;

//<<NEW-REGION
// ---- D ----(can use : D_fixedRD1/2,D_imm16, D_imm32, D_rs, D_rt, D_rd, D_pc, F_pc)
assign D_new_clr  = 1'b0;             // 1 = cancel delay slot
assign D_new_npc  = F_pc + 32'd4;     // next pc(Controller -> NPC_sel=`NPC_CUSTOM) F_pc = PC+4
assign D_new_val  = D_imm32;          // D calculate(to imm32 , with ALU_PASSB + RT_in=1)
assign D_new_A3   = D_A3_raw;         // D can determine aim A3

// ---- E ----(can use : E_fixedRD1/2, E_imm32, E_Instr, E_rs, E_rt, E_rd, E_A3)
assign E_new_res  = E_result;         // E claculate(WD_sel=`WD_ALU)
assign E_new_A3   = E_A3;             // E can determine aim A3
assign cand_M = 1'b1;                 // dest <- E_new_A3

// ---- M ----(can use : M_data, M_result(address), M_fixedRD2, M_Instr, M_rs, M_rt, M_pc, M_A3)
assign M_new_data = M_data;           // M calculate (WD_sel=`WD_DM)
assign M_new_A3   = M_A3;             // M can determine aim A3
assign M_new_wd = M_fixedRD2;         // write in DM
assign M_new_we = M_DM_we;            // whether to write in DM

// ---- stall  A3_sel=`A3_ZERO -> x might conflict ----
function cand;
    input [4:0] x; input [4:0] rs; input [4:0] rt;
    begin
        cand = (x != 5'd0) && (1'b0);
    end
endfunction
//>>NEW-REGION

// ===================== TOOLS FUNCTION =====================
function [5:0] f_clz;               // front 0 count
    input [31:0] x; integer k; reg stop;
    begin
        f_clz = 6'd0; stop = 1'b0;
        for (k = 31; k >= 0; k = k - 1)
            if (!stop) begin
                if (x[k] == 1'b0) f_clz = f_clz + 6'd1;
                else stop = 1'b1;
            end
    end
endfunction

function [5:0] f_clo;               // front 1 count
    input [31:0] x;
    begin
        f_clo = f_clz(~x);
    end
endfunction

function [5:0] f_pop;               // 1 count
    input [31:0] x; integer k;
    begin
        f_pop = 6'd0;
        for (k = 0; k < 32; k = k + 1) f_pop = f_pop + x[k];
    end
endfunction

function [31:0] f_rev;              // bit reverse
    input [31:0] x; integer k;
    begin
        for (k = 0; k < 32; k = k + 1) f_rev[k] = x[31 - k];
    end
endfunction


endmodule