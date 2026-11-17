module CP0 (
    input clk,
    input reset,
    input en,
    input [4:0] CP0_address,
    input [31:0] CP0_in,
    input [31:0] VPC,
    input [4:0] EXC_code,
    input EXC_clear,
    output [31:0] CP0_out,
    output [31:0] EXC_pc,
    output Req
);
reg EXL;
reg [31:0] EPC;
reg [4:0] code; 

assign Req = ((EXC_code != 5'b0) && !EXL);

always @(posedge clk) begin
    if (reset) begin
        EXL <= 1'b0; EPC <= 32'b0; code <= 5'b0; 
    end
    else if (Req) begin
        EXL <= 1'b1; EPC <= VPC; code <= EXC_code;
    end
    else if (EXC_clear) begin
        EXL <= 1'b0;
    end
    else if (en) begin
        case (CP0_address)
            5'd12 : EXL <= CP0_in[1];
            5'd14 : EPC <= CP0_in;
        endcase
    end
end

assign CP0_out = (CP0_address == 5'd12) ? {{30{1'b0}},EXL,1'b0} :
                 (CP0_address == 5'd13) ? {{25{1'b0}},code,2'b0} :
                 (CP0_address == 5'd14) ? EPC : 32'b0;

assign EXC_pc = EPC;

endmodule