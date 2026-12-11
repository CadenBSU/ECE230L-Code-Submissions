//StopWatch: Modulo-60 Counter
// counts 0 to 59 and then goes back to 0
// same idea as the lab 11 modulo counter, full adders add 1 and dffs hold the count
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);

    wire [5:0] sum;     // state + en from the adders
    wire [5:0] carry;   // carry out of each adder
    wire match;         // comparator output, high when the count is 59
    wire wrap;          // high when the count needs to go back to 0
    wire [5:0] next;    // next state that goes into the dffs

    // comparator, 59 is 111011 in binary
    assign match = state[5] & state[4] & state[3] & ~state[2] & state[1] & state[0];

    // only go back to 0 when running, if paused on 59 it should stay on 59
    assign wrap = match & en;

    // adders that add en to the state
    // en = 1 adds 1 so it counts, en = 0 adds 0 so it holds
    full_adder add0(.A(state[0]), .B(en),   .Cin(1'b0),     .Y(sum[0]), .Cout(carry[0]));
    full_adder add1(.A(state[1]), .B(1'b0), .Cin(carry[0]), .Y(sum[1]), .Cout(carry[1]));
    full_adder add2(.A(state[2]), .B(1'b0), .Cin(carry[1]), .Y(sum[2]), .Cout(carry[2]));
    full_adder add3(.A(state[3]), .B(1'b0), .Cin(carry[2]), .Y(sum[3]), .Cout(carry[3]));
    full_adder add4(.A(state[4]), .B(1'b0), .Cin(carry[3]), .Y(sum[4]), .Cout(carry[4]));
    full_adder add5(.A(state[5]), .B(1'b0), .Cin(carry[4]), .Y(sum[5]), .Cout(carry[5]));

    // load 0 when wrapping, otherwise load the sum
    assign next = wrap ? 6'd0 : sum;

    // state flip flops, rst is asynchronous
    dff bit0(.D(next[0]), .clk(clk), .reset(rst), .Q(state[0]), .NotQ());
    dff bit1(.D(next[1]), .clk(clk), .reset(rst), .Q(state[1]), .NotQ());
    dff bit2(.D(next[2]), .clk(clk), .reset(rst), .Q(state[2]), .NotQ());
    dff bit3(.D(next[3]), .clk(clk), .reset(rst), .Q(state[3]), .NotQ());
    dff bit4(.D(next[4]), .clk(clk), .reset(rst), .Q(state[4]), .NotQ());
    dff bit5(.D(next[5]), .clk(clk), .reset(rst), .Q(state[5]), .NotQ());

endmodule
