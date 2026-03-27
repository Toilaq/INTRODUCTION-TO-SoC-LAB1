module divider_unsigned(
input [31:0]i_dividend,
input [31:0]i_divisor,
output [31:0]o_dividend,
output [31:0]o_quotient,
output [31:0]o_remainder
);
wire [31:0]quotient[0:32]; 
wire [31:0]remainder[0:32];
wire [31:0]dividend[0:32];
assign quotient[0]=0;
assign remainder[0]=0;
assign dividend[0]=i_dividend;
genvar i;
generate
for(i=0;i<32;i=i+1)begin
divu_1iter uut(
.i_dividend(dividend[i]),
.i_remainder(remainder[i]),
.i_divisor(i_divisor),
.i_quotient(quotient[i]),
.o_dividend(dividend[i+1]),
.o_quotient(quotient[i+1]),
.o_remainder(remainder[i+1])
);
end
endgenerate
assign o_remainder=remainder[32];
assign o_quotient=quotient[32];
endmodule
