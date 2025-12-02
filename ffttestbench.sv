`timescale 1ns/1ps

module fft_tb;

    localparam int NFFT  = 8;
    localparam int BITS  = 50;
    localparam int LOG2N = $clog2(NFFT);

    logic clock;
    logic reset;
    logic in_valid;
    logic signed [BITS-1:0] xre [NFFT-1:0];
    logic signed [BITS-1:0] xim [NFFT-1:0];
    logic signed [BITS-1:0] wre [NFFT-1:0];
    logic signed [BITS-1:0] wim [NFFT-1:0];

    logic signed [BITS-1:0] yre [NFFT-1:0];
    logic signed [BITS-1:0] yim [NFFT-1:0];
    logic out_valid;

    fullFFT #(.NFFT(NFFT), .BITS(BITS), .LOG2N(LOG2N)) fftdut (.*);

    integer xre_conf, xim_conf, wre_conf, wim_conf, yre_conf, yim_conf;
    always #5 clock = ~clock;
    initial begin
        clock = 0;
        reset = 1;
        in_valid = 0;
        xre = '{default:'0};
        xim = '{default:'0};
        wre = '{default:'0};
        wim = '{default:'0};
        xre_conf = $fopen("xre.txt","r");
        xim_conf = $fopen("xim.txt","r");
        wre_conf = $fopen("wre.txt","r");
        wim_conf = $fopen("wim.txt","r");
        yre_conf = $fopen("yre.txt","w");
        yim_conf = $fopen("yim.txt","w");
        if (!xre_conf || !xim_conf || !wre_conf || !wim_conf) begin
            $fatal("ERROR: Failed to open one or more input files (xre.txt, xim.txt, wre.txt, wim.txt)");
        end
        $display("Reading the files");
        for (int i=0; i<NFFT; i++) begin
            $fscanf(xre_conf, "%d", xre[i]);
            $fscanf(xim_conf, "%d", xim[i]);
            $fscanf(wre_conf, "%d", wre[i]);
            $fscanf(wim_conf, "%d", wim[i]);
            // $display("xre and xim are %d and %d", xre[i], xim[i]);
            // $display("wre and wim are %d and %d", wre[i], wim[i]);
        end

        // for (int i=0; i<NFFT; i++) begin
        //     $display("xre and xim are %d and %d", xre[i], xim[i]);
        //     $display("wre and wim are %d and %d", wre[i], wim[i]);
        // end
            

        repeat(5) @(posedge clock);
        reset = 0;
        @(posedge clock);
        in_valid = 1;
        @(posedge clock);
        in_valid = 0;

        @(posedge out_valid);
        $display("Writing FFT Outputs");
        //repeat(5000) @(posedge clock);
        if (out_valid) begin
            for (int i = 0; i < NFFT; i++) begin
                $fdisplay(yre_conf, "%0d", yre[i]);
                $fdisplay(yim_conf, "%0d", yim[i]);
            end
        end

        $fclose(xre_conf);
        $fclose(xim_conf);
        $fclose(wre_conf);
        $fclose(wim_conf);
        $fclose(yre_conf);
        $fclose(yim_conf);

        $display("Simulation finished.");
        $finish;

    end

endmodule
