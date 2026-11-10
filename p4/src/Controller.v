module Controller (
    input [5:0] opcode,
    input [5:0] funct,
    output reg [1:0] NPC_sel,
    output reg GRF_we,
    output reg [3:0] ALU_sel,
    output reg EXT_sel,
    output reg [1:0] WD_sel,
    output reg DM_we,
    output reg RS_in,
    output reg RT_in,
    output reg [1:0] A3_sel,
    output reg instr_type
);

parameter [3:0] none = 4'b0000,
                ADD = 4'b0001,
                SUB = 4'b0010,
                OR = 4'b0011,
                AND = 4'b0100,
                SLT = 4'b0101,
                EQUALS = 4'b0110,
                NOTEQUALS = 4'b0111,
                LUI = 4'b1000;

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

always @(*) begin
    // default = nop
    NPC_sel = 2'd0;  GRF_we = 1'b0;   ALU_sel = none; EXT_sel = 1'b0;
    WD_sel  = 2'd1;  DM_we  = 1'b0;   RS_in   = 1'b1; RT_in   = 1'b0;
    A3_sel  = 2'd1;  instr_type = 1'd0; 

    if (add) begin
        GRF_we = 1'b1; ALU_sel = ADD;
    end
    else if (sub) begin
        GRF_we = 1'b1; ALU_sel = SUB;
    end
    else if (ori) begin
        GRF_we = 1'b1; ALU_sel = OR; RT_in = 1'b1; A3_sel = 2'd0;
    end
    else if (lw) begin
        GRF_we = 1'b1; ALU_sel = ADD; EXT_sel = 1'b1; RT_in = 1'b1;
        A3_sel = 2'd0; WD_sel = 2'd0;
    end
    else if (sw) begin
        DM_we = 1'b1; ALU_sel = ADD; EXT_sel = 1'b1; RT_in = 1'b1;
    end
    else if (beq) begin
        NPC_sel = 2'd3; ALU_sel = EQUALS;
    end
    else if (lui) begin
        GRF_we = 1'b1; ALU_sel = LUI; RS_in = 1'b0; A3_sel = 2'd0;
    end
    else if (j) begin
        NPC_sel = 2'd1;
    end
    else if (jal) begin
        NPC_sel = 2'd1; GRF_we = 1'b1; A3_sel = 2'd2; WD_sel = 2'd2;
    end
    else if (jr) begin
        NPC_sel = 2'd2;
    end
    else if (jalr) begin
        NPC_sel = 2'd2; GRF_we = 1'b1; WD_sel = 2'd2;
    end



    // nop and unknown instr : stay default
end

//ALU_sel (default)none, ADD,SUB,OR,AND,SLT,EQUALS,NOTEQUALS,LUI
//NPC_sel 2'd0->+4(default) ; 2'd1->+imm26 ; 2'd2->+GRF ; 2'd3->+imm16
//GRF_we 1'b1->write in register ;                        (default 1'b0)
//EXT_sel 1'b0->0_expand ； 1'b1->sign_expand             (default 1'b0)
//WD_sel 2'd0->memory data ; 2'd1->ALU result ; 2'd2->PC+4     (value written in register)(default 2'd1)
//DM_we 1'b1->write in memory                             (default 1'b0)
//RS_in 1'b0->rs->imm,for lui                            (default 1'b1)
//RT_in 1'b1->I_instr ,rt->imm                            (default 1'b0)
//A3_sel 2'd0->rt ; 2'd1->rd(default) ; 2'd2->ra          (which register to write)

endmodule