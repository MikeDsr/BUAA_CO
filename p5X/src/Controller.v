module Controller (
    input [5:0] opcode,
    input [5:0] funct,
    input [4:0] rs,
    output reg [2:0] NPC_sel,
    output reg GRF_we,
    output reg [3:0] ALU_sel,
    output reg EXT_sel,
    output reg [2:0] WD_sel,
    output reg DM_we,
    output reg RS_in,
    output reg RT_in,
    output reg [1:0] A3_sel,
    output reg instr_type,
    output reg CP0_we,
    output reg eret,
    output reg syscall,
    output reg RI,
    output reg ov_en,
    output reg is_load,
    output reg is_store
);

wire op_zero;
wire nop,add,sub,ori,lw,sw,beq,lui,j,jr,jalr,jal;
assign op_zero = (opcode == 6'b0);

wire mfc0,mtc0,eret_i,syscall_i;
assign mfc0 = (opcode == 6'b010000 && rs == 5'b00000);
assign mtc0 = (opcode == 6'b010000 && rs == 5'b00100);
assign eret_i = (opcode == 6'b010000 && rs == 5'b10000 && funct == 6'b011000);
assign syscall_i = (op_zero && funct == 6'h0c);

parameter [3:0] none = 4'b0000,
                ADD = 4'b0001,
                SUB = 4'b0010,
                OR = 4'b0011,
                AND = 4'b0100,
                SLT = 4'b0101,
                EQUALS = 4'b0110,
                NOTEQUALS = 4'b0111,
                LUI = 4'b1000;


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
    NPC_sel = 3'd0;  GRF_we = 1'b0;   ALU_sel = none; EXT_sel = 1'b0;
    WD_sel  = 3'd1;  DM_we  = 1'b0;   RS_in   = 1'b1; RT_in   = 1'b0;
    A3_sel  = 2'd1;  instr_type = 1'd0; CP0_we = 1'b0; eret = 1'b0; syscall = 1'b0; RI = 1'b0;
    ov_en  = 1'b0; is_load = 1'b0; is_store = 1'b0;

    if (nop) begin
        // nop : default
    end
    else if (add) begin
        GRF_we = 1'b1; ALU_sel = ADD; ov_en = 1'b1;
    end
    else if (sub) begin
        GRF_we = 1'b1; ALU_sel = SUB; ov_en = 1'b1;
    end
    else if (ori) begin
        GRF_we = 1'b1; ALU_sel = OR; RT_in = 1'b1; A3_sel = 2'd0;
    end
    else if (lw) begin
        GRF_we = 1'b1; ALU_sel = ADD; EXT_sel = 1'b1; RT_in = 1'b1;
        A3_sel = 2'd0; WD_sel = 3'd0; is_load = 1'b1;
    end
    else if (sw) begin
        DM_we = 1'b1; ALU_sel = ADD; EXT_sel = 1'b1; RT_in = 1'b1;
        is_store = 1'b1;
    end
    else if (beq) begin
        NPC_sel = 3'd3; ALU_sel = EQUALS;
    end
    else if (lui) begin
        GRF_we = 1'b1; ALU_sel = LUI; RS_in = 1'b0; A3_sel = 2'd0;
    end
    else if (j) begin
        NPC_sel = 3'd1;
    end
    else if (jal) begin
        NPC_sel = 3'd1; GRF_we = 1'b1; A3_sel = 2'd2; WD_sel = 3'd2;
    end
    else if (jr) begin
        NPC_sel = 3'd2;
    end
    else if (jalr) begin
        NPC_sel = 3'd2; GRF_we = 1'b1; WD_sel = 3'd2;
    end
    else if (mfc0) begin
        GRF_we = 1'b1; A3_sel = 2'd0; WD_sel = 3'd3;
    end
    else if (mtc0) begin
        CP0_we = 1'b1;
    end
    else if (eret_i) begin
        eret = 1'b1; NPC_sel = 3'd4;
    end
    else if (syscall_i) begin
        syscall = 1'b1;
    end
    else begin
        RI = 1'b1;
    end
end

//ALU_sel (default)none, ADD,SUB,OR,AND,SLT,EQUALS,NOTEQUALS,LUI
//NPC_sel 3'd0->+4(default) ; 3'd1->+imm26 ; 3'd2->+GRF ; 3'd3->+imm16 ; 3'd4->EPC
//GRF_we 1'b1->write in register ;                        (default 1'b0)
//EXT_sel 1'b0->0_expand ； 1'b1->sign_expand             (default 1'b0)
//WD_sel 3'd0->memory data ; 3'd1->ALU result ; 3'd2->PC+4 ; 3'd3->CP0_out   (value written in register)(default 2'd1)
//DM_we 1'b1->write in memory                             (default 1'b0)
//RS_in 1'b0->rs->imm,for lui                            (default 1'b1)
//RT_in 1'b1->I_instr ,rt->imm                            (default 1'b0)
//A3_sel 2'd0->rt ; 2'd1->rd(default) ; 2'd2->ra          (which register to write)
//CP0_we = 1'b1->write in CP0                             (default 1'b0)
//eret = 1'b1->back from CP0                              (default1'b0)
//syscall = 1'b1->is syscall; RI = 1'b1->is RI
//ov_en = 1'b1->can overflow; is_load ; is_store ;

endmodule