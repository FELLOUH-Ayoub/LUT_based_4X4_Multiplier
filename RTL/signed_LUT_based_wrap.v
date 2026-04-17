// -----------------------------------------------------------------------------
// Top module for IO clocking
// -----------------------------------------------------------------------------
module signed_LUT_based_wrap #(
    parameter N = 4,
    parameter M = 4
)(
    input  wire                 topclk,
    input  wire [N-1:0]         topa,
    input  wire [M-1:0]         topb,
    output reg  [N+M-1:0]       topp
);

reg  [N-1:0]   reg_in_a;
reg  [M-1:0]   reg_in_b;
wire [N+M-1:0] reg_out_p;


Proposed_LUT mul (

    .A(reg_in_a),
    .B(reg_in_b),
    .P(reg_out_p)
);



always @(posedge topclk) begin
    reg_in_a <= topa;
    reg_in_b <= topb;
    topp     <= reg_out_p;
end

endmodule
