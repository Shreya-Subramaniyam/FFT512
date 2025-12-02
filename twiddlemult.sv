module twiddlemult #( parameter NFFT=512, parameter BITS=50) (
    input logic clock,
    input logic reset,
    input logic signed [BITS-1:0] xre [NFFT-1:0],
    input logic signed [BITS-1:0] xim [NFFT-1:0],
    input logic signed [BITS-1:0] wre [NFFT-1:0],
    input logic signed [BITS-1:0] wim [NFFT-1:0],
    input logic in_valid,

    output logic signed [BITS-1:0] yre [NFFT-1:0],
    output logic signed [BITS-1:0] yim [NFFT-1:0],
    output logic out_valid
);

    logic signed [BITS-1:0] yre_t [(NFFT/2)-1:0];
    logic signed [BITS-1:0] yim_t [(NFFT/2)-1:0];

    always_ff @(posedge clock) begin
        if (in_valid) begin
            $display("TWIDDLEMULT xre and xim are ", xre, xim);
            $display("TWIDDLEMULT wre and wim are ", wre, wim);
        end
    end

    logic [(NFFT/2)-1:0] out_val;
    genvar i;
    generate
        for(i=NFFT/2;i<NFFT;i++) begin
            complex_mult cm (
                .clock(clock),
                .reset(reset),
                .in_valid(in_valid),
                .xr(xre[i]),
                .xim(xim[i]),
                .wr(wre[i-(NFFT/2)]),
                .wim(wim[i-(NFFT/2)]),
                .yr(yre_t[i-(NFFT/2)]),
                .yim(yim_t[i-(NFFT/2)]),
                .out_valid(out_val[i-(NFFT/2)])
            );
        end
    endgenerate

    //assign out_valid = out_val[(NFFT/2)-1];

    always_ff @(posedge clock) begin
        if (reset) begin
            yre <= '{default:'0};
            yim <= '{default:'0};
            out_valid <= '0;
        end else begin 
            if (out_val[(NFFT/2)-1]) begin
                for(int j=0;j<NFFT/2;j++) begin
                    yre[j] <= xre[j];
                    yim[j] <= xim[j];
                end
                for(int j=0;j<NFFT/2;j++) begin
                    yre[(NFFT/2)+j] <= yre_t[j];
                    yim[(NFFT/2)+j] <= yim_t[j];
                end
            end
            out_valid <= out_val[(NFFT/2)-1];
        end
    end
    
endmodule