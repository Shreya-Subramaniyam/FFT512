module complex_mult #(
    parameter BITS = 50
)(
    input logic clock,
    input logic reset,
    input logic in_valid,
    input logic signed [BITS-1:0] xr,
    input logic signed [BITS-1:0] xim,
    input logic signed [BITS-1:0] wr,
    input logic signed [BITS-1:0] wim,
    output logic signed [BITS-1:0] yr,
    output logic signed [BITS-1:0] yim,
    output logic out_valid
);

    logic [1:0] s;
    logic [1:0] ns;
    logic signed [BITS+1:0] add1;
    logic signed [BITS+1:0] add2;
    logic signed [BITS+1:0] add3;
    logic signed [2*BITS+1:0] mult1;
    logic signed [2*BITS+1:0] mult2;
    logic signed [2*BITS+1:0] mult3;
    logic signed [2*BITS+2:0] fadd1;
    logic signed [2*BITS+2:0] fadd2;
    logic signed [BITS-1:0] xr_d1, xim_d1, wim_d1;
    logic v1,v2,v3,v4;



    always_ff @(posedge clock) begin
        if (reset) begin
            
            s <= '0;
            add1 <= '0;
            add2 <= '0;
            add3 <= '0;
            xr_d1 <= '0;
            xim_d1 <= '0;
            wim_d1 <= '0;
            v1 <= '0;

        end
        else begin
            if (in_valid) begin
                $display("xr=%0d xim=%0d wr=%0d wim=%0d",xr,xim,wr,wim);
                add1 <= wr - wim;
                add2 <= xr - xim;
                add3 <= wr + wim;
                xr_d1 <= xr;
                xim_d1 <= xim;
                wim_d1 <= wim;
                //$display("add1=%0d, add2=%0d, add3=%0d", add1, add2, add3);
            end
            v1 <= in_valid;
        end
    end
    // Stage 2 (clock2): multiplications
    always_ff @(posedge clock) begin
        if (reset) begin
            mult1 <= '0;
            mult2 <= '0;
            mult3 <= '0;
            v2 <= '0;
            
        end else begin 
            if (v1) begin
                $display("add1=%0d add2=%0d add3=%0d",add1,add2,add3);
                mult1 <= add1 * xr_d1;
                mult2 <= add2 * wim_d1;
                mult3 <= add3 * xim_d1;
                //$display("mult1=%0d, mult2=%0d, mult3=%0d", mult1, mult2, mult3);
            end
            v2 <= v1;
        end
    end

    // Stage 3 (clock3): additions
    always_ff @(posedge clock) begin
        if (reset) begin
            fadd1 <= '0;
            fadd2 <= '0;
            v3 <= '0;
        end else begin
            if (v2) begin
                $display("mult1=%0d mult2=%0d mult3=%0d",mult1,mult2,mult3);
                fadd1 <= mult1 + mult2;
                fadd2 <= mult2 + mult3;
                //$display("fadd1=%0d, fadd2=%0d", fadd1, fadd2);
            end
            v3 <= v2;
        end
    end

    // Rounding + scaling (combinational)
    // localparam int SHIFT = BITS-1;

    // logic signed [2*BITS+2:0] fadd1_round_in;
    // logic signed [2*BITS+2:0] fadd2_round_in;
    // logic signed [2*BITS+2:0] fadd1_shifted;
    // logic signed [2*BITS+2:0] fadd2_shifted;
    // logic signed [BITS-1:0]   yr_rounded;
    // logic signed [BITS-1:0]   yim_rounded;

    // always_comb begin
    //     // add 0.5 LSB of the target position for rounding
    //     fadd1_round_in = fadd1 + (1 <<< (SHIFT-1));
    //     fadd2_round_in = fadd2 + (1 <<< (SHIFT-1));

    //     // arithmetic shift down
    //     fadd1_shifted  = fadd1_round_in >>> SHIFT;
    //     fadd2_shifted  = fadd2_round_in >>> SHIFT;

    //     // take lower BITS bits of the shifted value
    //     yr_rounded     = fadd1_shifted[BITS-1:0];
    //     yim_rounded    = fadd2_shifted[BITS-1:0];
    // end


    // Stage 4 (clock4): output
    always_ff @(posedge clock) begin
        if (reset) begin
            yr <= '0;
            yim <= '0;
            out_valid <='0;
        end else begin
            if (v3) begin
                $display("fadd1=%0d fadd2=%0d",fadd1,fadd2);
                yr <= fadd1;
                yim <= fadd2;
                // $display("realvalue=%0d, imvalue=%0d", yr, yim);
            end
            out_valid <= v3;
        end
    end

endmodule