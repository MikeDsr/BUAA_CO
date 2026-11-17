module mips (
    input clk,
    input reset
);

wire instr_type;
wire [5:0] opcode,funct;
wire [4:0] rs,rt,rd,shamt;

//IFU,NPC
wire [31:0] Instr;
wire [31:0] pc_wire,npc_wire,pcplus4;
wire [25:0] imm26;
wire [15:0] imm16;
wire zero;
reg condition;

//GRF
wire [4:0] A1,A2,A3;
wire [31:0] GRF_WD,RD1,RD2;

//EXT
wire [31:0] imm32;

//ALU
wire [31:0] A,B,result;

//DM
wire [31:0] address,data,DM_WD;

//Controller
wire [1:0] A3_sel;
wire [2:0] NPC_sel,WD_sel;
wire GRF_we,EXT_sel,DM_we,RS_in,RT_in;
wire [3:0] ALU_sel;

//CP0
wire CP0_we,eret,syscall,RI,ov_en,is_load,is_store;
wire overflow,Req,adel_pc,addr_bad;
wire [4:0] EXC_code,CP0_address;
wire [31:0] CP0_out,EXC_pc,CP0_in;

IFU IFU (.clk(clk), .reset(reset), .NPC(npc_wire), .order(Instr), .PC(pc_wire));
NPC NPC (.PC(pc_wire), .imm26(imm26), .GRF(RD1), .imm16(imm16), .NPC_sel(NPC_sel), .condition(condition), .Req(Req), .EXC_pc(EXC_pc), .NPC(npc_wire));
GRF GRF (.clk(clk), .reset(reset), .WE(GRF_we & (~Req)), .A1(A1), .A2(A2), .A3(A3), .WD(GRF_WD), .WPC(pc_wire), .RD1(RD1), .RD2(RD2));
EXT EXT (.imm16(imm16), .EXT_sel(EXT_sel), .imm32(imm32));
ALU ALU (.A(A), .B(B), .ALU_sel(ALU_sel), .result(result), .zero(zero), .overflow(overflow));
DM DM (.clk(clk), .reset(reset), .WE(DM_we & (~Req)), .address(address), .WD(DM_WD), .pc(pc_wire), .data(data));
Controller Controller (.opcode(opcode), .funct(funct), .rs(rs), .NPC_sel(NPC_sel), .GRF_we(GRF_we), .ALU_sel(ALU_sel), .EXT_sel(EXT_sel), 
                       .WD_sel(WD_sel), .DM_we(DM_we), .RS_in(RS_in), .RT_in(RT_in), .A3_sel(A3_sel), .instr_type(instr_type),
                       .CP0_we(CP0_we), .eret(eret), .syscall(syscall), .RI(RI), .ov_en(ov_en), .is_load(is_load), .is_store(is_store));
CP0 CP0 (.clk(clk), .reset(reset), .en(CP0_we), .CP0_address(CP0_address), .CP0_in(CP0_in), .VPC(pc_wire),
         .EXC_code(EXC_code), .EXC_clear(eret), .CP0_out(CP0_out), .EXC_pc(EXC_pc), .Req(Req));

//IFU,NPC
assign opcode = Instr[31:26];
assign rs = Instr[25:21];
assign rt = Instr[20:16];
assign rd = Instr[15:11];
assign shamt = Instr[10:6];
assign funct = Instr[5:0];
assign imm16 = Instr[15:0];
assign imm26 = Instr[25:0];
assign pcplus4 = pc_wire + 32'd4;

always @(*) begin
    if (!instr_type) begin
        condition = zero;
    end
    else begin
        condition = zero;
    end
end

//CP0
assign CP0_address = rd;
assign CP0_in = RD2; 
assign adel_pc = ((pc_wire[1:0] != 2'b00) || (pc_wire < 32'h3000) || (pc_wire > 32'h6ffc));
assign addr_bad = ((result[1:0] != 2'b00) || (result > 32'h00002fff) || overflow);
assign EXC_code = (adel_pc) ? 5'd4 :
                  (RI) ? 5'd10 :
                  syscall ? 5'd8 :
                  (is_load && addr_bad) ? 5'd4 :
                  (is_store && addr_bad) ? 5'd5 :
                  (ov_en && overflow) ? 5'd12 : 5'd0;

//GRF
assign A1 = rs;
assign A2 = rt;
assign A3 = (A3_sel == 2'b00) ? rt : (A3_sel == 2'b01) ? rd : (A3_sel == 2'b10) ? 5'd31 : 5'd0;
assign GRF_WD = (WD_sel == 3'd0) ? data : (WD_sel == 3'd1) ? result : (WD_sel == 3'd2) ? pcplus4 : (WD_sel == 3'd3) ? CP0_out : 32'd0;
//ALU
assign A = (RS_in == 1'b0) ? {{16{1'b0}},imm16} : RD1;
assign B = (RT_in == 1'b0) ? RD2 : imm32;
//DM
assign address = result;
assign DM_WD = RD2;


endmodule