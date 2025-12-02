module fullFFT #(parameter int BITS = 50, parameter int NFFT=512, parameter int LOG2N = $clog2(NFFT)) (
    input logic clock,
    input logic reset,
    input logic in_valid,
    input logic signed [BITS-1:0] xre [NFFT-1:0],
    input logic signed [BITS-1:0] xim [NFFT-1:0],
    input logic signed [BITS-1:0] wre [NFFT-1:0],
    input logic signed [BITS-1:0] wim [NFFT-1:0],

    output logic signed [BITS-1:0] yre [NFFT-1:0],
    output logic signed [BITS-1:0] yim [NFFT-1:0],
    output logic out_valid
);


    logic signed [BITS-1:0] wre_t [LOG2N:0][NFFT-1:0];
    logic signed [BITS-1:0] wim_t [LOG2N:0][NFFT-1:0];

    logic signed [BITS-1:0] xre_t [LOG2N:0][NFFT-1:0];
    logic signed [BITS-1:0] xim_t [LOG2N:0][NFFT-1:0];

    logic signed [BITS-1:0] datare_t [LOG2N:0][NFFT-1:0];
    logic signed [BITS-1:0] dataim_t [LOG2N:0][NFFT-1:0];

    logic signed [BITS-1:0] yre1 [NFFT-1:0];
    logic signed [BITS-1:0] yim1 [NFFT-1:0];
    logic [LOG2N:0] val, temp_val;

    genvar s;
    assign xre_t[0] = xre;
    assign xim_t[0] = xim;
    assign val[0] = in_valid;

    // always_comb begin
    //     for(int i=0; i<NFFT; i++) begin
    //         // $display("fullFFT xre and xim is %d and %d", xre[i], xim[i]);
    //     end
    //     // $display("xre_t and xim_t are", xre_t[0][0], xim_t[0][0]);
    // end

    generate
        for(s=1; s<=LOG2N; s++) begin : stage
            controller #(.BITS(BITS), .NFFT(NFFT), .LOG2N(LOG2N)) ctrl1 (
                .clock(clock),
                .reset(reset),
                .stage(4'(s)),
                .xre(xre_t[s-1]),
                .xim(xim_t[s-1]),
                .wre_in(wre),
                .wim_in(wim),
                .in_valid(val[s-1]),

                .yre(datare_t[s]),
                .yim(dataim_t[s]),
                .wre_out(wre_t[s]),
                .wim_out(wim_t[s]),
                .out_valid(temp_val[s])
            );

            fftmodule #(.BITS(BITS), .NFFT(NFFT)) fft1 (
                .clock(clock),
                .reset(reset),
                .in_valid(temp_val[s]),
                .xre(datare_t[s]),
                .xim(dataim_t[s]),
                .wre(wre_t[s]),
                .wim(wim_t[s]),

                .yre(xre_t[s]),
                .yim(xim_t[s]),
                .out_valid(val[s])
            );
        end
    endgenerate

        // logic out_valid_final;
        // bit_reverse #(.BITS(BITS), .NFFT(NFFT), .LOG2N(LOG2N)) br (
        //     .xre(xre_t[LOG2N]),
        //     .xim(xim_t[LOG2N]),
        //     .yre(yre1),
        //     .yim(yim1)

        // );

    always_ff @(posedge clock) begin
        if (reset) begin
            yre <= '{default:'0};
            yim <= '{default:'0};
            out_valid <= '0;
        end else begin
            if (val[LOG2N]) begin
                yre <= xre_t[LOG2N];
                yim <= xim_t[LOG2N];
            end
            out_valid <= val[LOG2N];
        end
    end

endmodule