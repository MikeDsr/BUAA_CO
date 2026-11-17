module ALU (
    input [31:0] A,
    input [31:0] B,
    input [3:0] ALU_sel,
    output [31:0] result,
    output zero,
    output overflow
);

parameter [3:0] ADD = 4'b0001,
                SUB = 4'b0010,
                OR = 4'b0011,
                AND = 4'b0100,
                SLT = 4'b0101,
                EQUALS = 4'b0110,
                NOTEQUALS = 4'b0111,
                LUI = 4'b1000;

wire [31:0] none,A_plus_B , A_minus_B , A_or_B , A_and_B , A_slt_B , A_lui;
wire A_equals_B , A_notequals_B , A_less_B , A_greater_B;
wire [32:0] ext_add , ext_sub;
assign ext_add = {A[31],A} + {B[31],B};
assign ext_sub = {A[31],A} - {B[31],B};
assign overflow = (ALU_sel == ADD) ? (ext_add[32] != ext_add[31]) :
                  (ALU_sel == SUB) ? (ext_sub[32] != ext_sub[31]) : 1'b0;

assign none = 32'b0;
assign A_plus_B = A + B;
assign A_minus_B = A - B;
assign A_or_B = A | B;
assign A_and_B = A & B;
assign A_equals_B = (A == B) ? 1'b1 : 1'b0;
assign A_notequals_B = (A != B) ? 1'b1 : 1'b0;
assign A_less_B = ($signed(A) < $signed(B)) ? 1'b1 : 1'b0;             //signed comparation
assign A_greater_B = ($signed(A) > $signed(B)) ? 1'b1 : 1'b0;
assign A_slt_B = {{31{1'b0}},A_less_B};
assign A_lui = {A[15:0],{16{1'b0}}};

assign result = (ALU_sel == ADD) ? A_plus_B :
                (ALU_sel == SUB) ? A_minus_B :
                (ALU_sel == OR) ? A_or_B :
                (ALU_sel == AND) ? A_and_B :
                (ALU_sel == SLT) ? A_slt_B :
                (ALU_sel == LUI) ? A_lui : none;

assign zero = (ALU_sel == EQUALS) ? A_equals_B :
              (ALU_sel == NOTEQUALS) ? A_notequals_B : 1'b0;

endmodule