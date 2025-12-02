module fftmodule #(parameter NFFT=512, parameter BITS=50) (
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
    logic valid;
    logic signed [BITS-1:0] yre_t [NFFT-1:0];
    logic signed [BITS-1:0] yim_t [NFFT-1:0];
    
    always_ff @(posedge clock) begin
        if (in_valid)
            $display("fftmodule inputs xre and xim are ", xre, xim);
    end

    fftradix2 #(.NFFT(NFFT), .BITS(BITS)) fft2 (
        .clock(clock),
        .reset(reset),
        .in_valid(in_valid),
        .xre(xre),
        .xim(xim),
        
        .yre(yre_t),
        .yim(yim_t),
        .out_valid(valid)
    );

    always_ff @(posedge clock) begin
        if (valid) begin
            $display("output of fftradix2 (input to twiddlemult) yre and yim are ", yre_t, xim);
            $display("input to fftradix2 wre and wim are", wre, wim);
        end
    end

    twiddlemult #(.NFFT(NFFT), .BITS(BITS)) twm2 (
        .clock(clock),
        .reset(reset),
        .in_valid(valid),
        .xre(yre_t),
        .xim(yim_t),
        .wre(wre),
        .wim(wim),

        .yre(yre),
        .yim(yim),
        .out_valid(out_valid)
    );

    always_ff @(posedge clock) begin
        if (out_valid) 
            $display("output of twiddle mult yre and yim are ", yre, yim);
    end

endmodule