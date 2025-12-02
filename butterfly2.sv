module butterfly2 #(parameter BITS = 50) (
    input logic signed [BITS-1:0] a, b, ia, ib,
    output logic signed [BITS-1:0] c, d, ic, id
);
    assign c = a+b;
    assign ic = ia+ib;
    assign d = a-b;
    assign id = ia-ib;
endmodule