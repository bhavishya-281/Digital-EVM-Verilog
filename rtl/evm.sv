`timescale 1ns/1ps
module evm #(
    parameter integer HOLD_CYCLES = 1000000,
    parameter integer CW = 31
)(
    input logic clk, rst_n, mode,
    input logic [3:0] buttons,
    output logic [31:0] tally,
    output logic vote_valid,
    output logic [1:0] selected
);
    logic [3:0] sync1, sync2, stable, pulse;
    logic [CW-1:0] count [0:3];
    logic [31:0] votes [0:3];
    integer i;
    // Two-stage synchronizer; independent stable-state filters debounce press/release.
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) begin sync1 <= 0; sync2 <= 0; end
        else begin sync1 <= buttons; sync2 <= sync1; end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pulse <= 0; stable <= 0;
            for (i=0;i<4;i=i+1) count[i] <= 0;
        end else begin
            pulse <= 0;
            for (i=0;i<4;i=i+1) begin
                if (sync2[i] == stable[i]) count[i] <= 0;
                else if (count[i] == HOLD_CYCLES-1) begin
                    count[i] <= 0; stable[i] <= sync2[i];
                    if (sync2[i]) pulse[i] <= 1;
                end else count[i] <= count[i]+1'b1;
            end
        end
    end
    logic has_press;
    logic [1:0] candidate;
    always_comb begin
        has_press = 1;
        if (pulse[0]) candidate = 0;
        else if (pulse[1]) candidate = 1;
        else if (pulse[2]) candidate = 2;
        else if (pulse[3]) candidate = 3;
        else begin candidate = 0; has_press = 0; end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            votes[0]<=0; votes[1]<=0; votes[2]<=0; votes[3]<=0;
            vote_valid<=0; selected<=0;
        end else begin
            vote_valid <= 0;
            if (has_press) begin
                selected <= candidate;
                if (!mode) begin
                    if (votes[candidate] != 32'hffffffff)
                        votes[candidate] <= votes[candidate]+1'b1;
                    vote_valid <= 1;
                end
            end
        end
    end
    assign tally = mode ? votes[selected] : 32'd0;
endmodule
