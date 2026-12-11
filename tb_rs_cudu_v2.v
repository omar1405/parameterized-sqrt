`timescale 1ns/1ps
// Self-checking testbench for rs_cudu_v2: compares data_out with floor(sqrt(data_in)).
module tb_rs_cudu_v2;
    reg clock = 0, reset = 1, start = 0;
    reg [19:0] din = 0;
    wire done;
    wire [9:0] dout;
    wire [3:0] state;
    integer i, errors = 0, cycles, maxcyc = 0, n = 0;
    reg [19:0] v;
    rs_cudu_v2 dut(.clock(clock), .reset(reset), .sqrt_start(start), .data_in(din),
                   .sqrt_done(done), .data_out(dout), .SQRTstate(state));
    always #5 clock = ~clock;
    function [9:0] isqrt(input [19:0] x);
        integer r;
        begin
            r = 0;
            while ((r + 1) * (r + 1) <= x) r = r + 1;
            isqrt = r;
        end
    endfunction
    task run(input [19:0] x);
        begin
            @(negedge clock); din = x; start = 1;
            @(negedge clock); start = 0;
            cycles = 1;
            while (!done) begin @(negedge clock); cycles = cycles + 1; end
            @(negedge clock);
            if (cycles > maxcyc) maxcyc = cycles;
            n = n + 1;
            if (dout !== isqrt(x)) begin
                errors = errors + 1;
                if (errors < 10) $display("FAIL sqrt(%0d) = %0d, expected %0d", x, dout, isqrt(x));
            end
        end
    endtask
    initial begin
        repeat (3) @(negedge clock); reset = 0;
        run(0); run(1); run(2); run(3); run(4); run(1048575); run(1046529); run(1046528);
        for (i = 0; i < 20000; i = i + 1) begin v = $random; run(v); end
        for (i = 0; i < 1024; i = i + 1) begin run(i * i); run(i * i + 2 * i); if (i > 0) run(i * i - 1); end
        $display("%0d inputs, %0d errors, %0d cycles from start to done", n, errors, maxcyc);
        if (errors == 0) $display("PASS"); else $display("FAIL");
        $finish;
    end
endmodule
