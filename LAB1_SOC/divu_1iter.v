module divu_liter(
    input  [31:0] i_dividend,
    input  [31:0] i_remainder,
    input  [31:0] i_divisor,
    input  [31:0] i_quotient,
    output [31:0] o_dividend,
    output [31:0] o_quotient,
    output [31:0] o_remainder
);

wire [31:0] remainder_shifted;
assign remainder_shifted = { i_remainder[30:0], i_dividend[31] };

wire [31:0] quotient_shifted;
assign quotient_shifted  = { i_quotient[30:0], i_quotient[31] };

wire ge = (remainder_shifted >= i_divisor);

assign o_remainder = ge ? (remainder_shifted - i_divisor) : remainder_shifted;
assign o_quotient  = ge ? (quotient_shifted | 32'b1)      : quotient_shifted;

assign o_dividend = i_dividend << 1;

endmodule