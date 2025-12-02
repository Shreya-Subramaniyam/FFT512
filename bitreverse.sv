module bit_reverse #(
    parameter int NFFT  = 512,
    parameter int BITS  = 50,
    parameter int LOG2N = $clog2(NFFT)
) (
    input  logic signed [BITS-1:0] xre  [NFFT-1:0],
    input  logic signed [BITS-1:0] xim  [NFFT-1:0],
    output logic signed [BITS-1:0] yre [NFFT-1:0],
    output logic signed [BITS-1:0] yim [NFFT-1:0]
);

    // Reverse LOG2N bits of an index
    function automatic [LOG2N-1:0] bit_reverse_idx;
        input [LOG2N-1:0] a;
        logic [LOG2N-1:0] r;
        begin
            for (int i = 0; i < LOG2N; i++) begin
                r[i] = a[LOG2N-1-i];
            end
            bit_reverse_idx = r;
        end
    endfunction

    always_comb begin
        // Optional: init, not strictly needed if all indices are assigned
        for (int i = 0; i < NFFT; i++) begin
            yre[i] = '0;
            yim[i] = '0;
        end

        // Map input index i → output index rev(i)
        for (int i = 0; i < NFFT; i++) begin
            logic [LOG2N-1:0] idx_rev;
            idx_rev = bit_reverse_idx(i[LOG2N-1:0]);
            yre[idx_rev] = yre[i];
            yim[idx_rev] = yim[i];
        end
    end

endmodule
