module EXT (
    input [15:0] imm16,
    input EXT_sel,
    output [31:0] imm32
);

wire [31:0] zero_extend , sign_extend;
assign zero_extend = {{16{1'b0}},imm16};
assign sign_extend = {{16{imm16[15]}},imm16};

assign imm32 = (EXT_sel == 1'b0) ? zero_extend : sign_extend;

endmodule