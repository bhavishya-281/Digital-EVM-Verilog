`timescale 1ns/1ps
module tb_evm;
    logic clk=0, rst_n=0, mode=0;
    logic [3:0] buttons=0;
    wire [31:0] tally;
    wire vote_valid;
    wire [1:0] selected;
    integer accepted=0;
    always #5 clk=~clk;
    evm #(.HOLD_CYCLES(4)) dut(.*);
    always @(negedge clk) if(vote_valid) accepted=accepted+1;
    task automatic press(input logic [3:0] b);
        @(negedge clk); buttons=b;
        repeat(15) @(negedge clk);
        buttons=0;
        repeat(15) @(negedge clk);
    endtask
    initial begin
        $dumpfile("evm.vcd"); $dumpvars(0,tb_evm);
        repeat(3) @(negedge clk); rst_n=1;
        buttons=1; @(negedge clk); buttons=0; repeat(10) @(negedge clk);
        if(accepted!=0) $fatal(1,"short pulse counted");
        press(4'b0001); press(4'b0010); press(4'b0011); press(4'b1000);
        if(accepted!=4) $fatal(1,"vote count mismatch");
        if(tally!=0) $fatal(1,"tally visible in vote mode");
        mode=1; press(1); if(tally!=2 || selected!=0) $fatal(1,"candidate 0");
        press(2); if(tally!=1) $fatal(1,"candidate 1");
        press(4); if(tally!=0) $fatal(1,"candidate 2");
        press(8); if(tally!=1) $fatal(1,"candidate 3");
        if(accepted!=4) $fatal(1,"tally mode voted");
        $display("PASS: EVM debounce, hold, priority and tally"); $finish;
    end
    initial #100000 $fatal(1,"timeout");
endmodule
