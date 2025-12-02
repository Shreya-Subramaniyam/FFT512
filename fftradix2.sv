module fftradix2 #(parameter NFFT=512, parameter BITS=50) (
    input logic clock,
    input logic reset,
    input logic in_valid,
    input logic signed [BITS-1:0] xre [NFFT-1:0],
    input logic signed [BITS-1:0] xim [NFFT-1:0],

    output logic signed [BITS-1:0] yre [NFFT-1:0],
    output logic signed [BITS-1:0] yim [NFFT-1:0],
    output logic out_valid
);
    logic signed [BITS-1:0] yre_t [NFFT-1:0];
    logic signed [BITS-1:0] yim_t [NFFT-1:0];
    genvar i;
    generate
        for(i=0;i<NFFT/2;i++) begin
            butterfly2 BT2 (
                .a(xre[i]),
                .ia(xim[i]),
                .b(xre[NFFT/2+i]),
                .ib(xim[NFFT/2+i]),
                .c(yre_t[i]),
                .ic(yim_t[i]),
                .d(yre_t[NFFT/2+i]),
                .id(yim_t[NFFT/2+i])
            );
        end
    endgenerate

    always_ff @(posedge clock) begin
        if (reset) begin
            yre <= '{default:0};
            yim <= '{default:0};
            out_valid <= '0;
        end else begin
            if (in_valid) begin
                yre <= yre_t;
                yim <= yim_t;
                // $display("fft radix2 input xre and xim are", xre, xim);
                // $display("fft radix2 output yre and yim are", yre, yim);
            end
            out_valid <= in_valid;
        end
    end
endmodule