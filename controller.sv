module controller #(parameter int BITS = 50, parameter int NFFT=512, parameter int LOG2N = $clog2(NFFT)) (
    input logic clock,
    input logic reset,
    input logic [3:0] stage,
    input logic in_valid,
    input logic signed [BITS-1:0] xre [NFFT-1:0],
    input logic signed [BITS-1:0] xim [NFFT-1:0],
    input logic signed [BITS-1:0] wre_in [NFFT-1:0],
    input logic signed [BITS-1:0] wim_in [NFFT-1:0],

    output logic signed [BITS-1:0] yre [NFFT-1:0],
    output logic signed [BITS-1:0] yim [NFFT-1:0],
    output logic signed [BITS-1:0] wre_out [NFFT-1:0],
    output logic signed [BITS-1:0] wim_out [NFFT-1:0],
    output logic out_valid
);

    localparam int HALF = NFFT/2;

    logic signed [BITS-1:0] yre_temp [NFFT-1:0];
    logic signed [BITS-1:0] yim_temp [NFFT-1:0];
    logic signed [BITS-1:0] wre_out_temp [NFFT-1:0];
    logic signed [BITS-1:0] wim_out_temp [NFFT-1:0];


    // input control logic
    function automatic [LOG2N-1:0] permute_addr;
        input [LOG2N-1:0] a;
        input int         s;

        logic [LOG2N-1:0] b;
        int msb, k;
        begin
            b   = a;
            msb = LOG2N - 1;        
            if (s <= 1 || s > LOG2N) begin
                permute_addr = a;
            end
            else begin
                k      = LOG2N - s; 
                b[msb] = a[k];
                b[k]   = a[msb];
                permute_addr = b;
            end
        end
    endfunction


    function automatic int twiddle_index (
        input int stage_user,  
        input int j            
    );
        int stage_algo;
        int L, r, halfL;
        int k, idx;
        begin
            if (stage_user < 1 || stage_user > LOG2N) begin
                twiddle_index = j % HALF;
            end
            else begin

                stage_algo = LOG2N - stage_user + 1;

                L     = 1 << stage_algo;
                r     = NFFT / L;
                halfL = L >> 1;

                k   = j % halfL;

                idx = (k * r) % HALF;

                twiddle_index = idx;
            end
        end
    endfunction


    always_comb begin : permute

        for (int n = 0; n < NFFT; n++) begin
            yre_temp[n]     = '0;
            yim_temp[n]     = '0;
            wre_out_temp[n] = '0;
            wim_out_temp[n] = '0;
        end

        for (int n = 0; n < NFFT; n++) begin
            logic [LOG2N-1:0] n_bits;
            logic [LOG2N-1:0] idx_bits;

            n_bits   = n[LOG2N-1:0];

            idx_bits = permute_addr(n_bits, stage);

            // $display("controller xre and xim are %d and %d", xre[n], xim[n]);

            yre_temp[n] = xre[idx_bits];
            yim_temp[n] = xim[idx_bits];
        end

        // Twiddle permutation
        for (int j = 0; j < HALF; j++) begin
            int idx;
            idx = twiddle_index(stage, j);  

            // $display("controller wre and wim are %d and %d", wre_in[j], wim_in[j]);

            wre_out_temp[j] = wre_in[idx];
            wim_out_temp[j] = wim_in[idx];
        end
        
    end

    always_ff @(posedge clock) begin
        if (reset) begin
            yre <= '{default:'0};
            yim <= '{default:'0};
            wre_out <= '{default:'0};
            wim_out <= '{default:'0};
            out_valid <= '0;
        end else begin 
            if (in_valid) begin
                yre <= yre_temp;
                yim <= yim_temp;
                wre_out <= wre_out_temp;
                wim_out <= wim_out_temp;
            
                $display("controller xre1 and xim1 are" , xre, xim);

            end
            out_valid <= in_valid;
        end
    end

    always_ff @(posedge clock) begin
        if(out_valid) begin
            $display("controller yre1 and yim1 are" , yre, yim);
        end
    end

endmodule