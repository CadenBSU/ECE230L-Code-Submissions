//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);

    wire [5:0] sum;
    wire [5:0] next;
    wire c1, c2, c3, c4, c5;
    wire wrap;

    // adds 0 to the count, en is the carry in
    // so it adds 1 only when running
    full_adder fa0(.A(state[0]), .B(1'b0), .Cin(en), .Y(sum[0]), .Cout(c1));
    full_adder fa1(.A(state[1]), .B(1'b0), .Cin(c1), .Y(sum[1]), .Cout(c2));
    full_adder fa2(.A(state[2]), .B(1'b0), .Cin(c2), .Y(sum[2]), .Cout(c3));
    full_adder fa3(.A(state[3]), .B(1'b0), .Cin(c3), .Y(sum[3]), .Cout(c4));
    full_adder fa4(.A(state[4]), .B(1'b0), .Cin(c4), .Y(sum[4]), .Cout(c5));
    full_adder fa5(.A(state[5]), .B(1'b0), .Cin(c5), .Y(sum[5]), .Cout());

    // true when running and the count is 59
    assign wrap = en & state[5] & state[4] & state[3] & ~state[2] & state[1] & state[0];

    // go back to 0 after 59
    assign next = wrap ? 6'b000000 : sum;

    dff ff0(.d(next[0]), .clk(clk), .rst(rst), .q(state[0]));
    dff ff1(.d(next[1]), .clk(clk), .rst(rst), .q(state[1]));
    dff ff2(.d(next[2]), .clk(clk), .rst(rst), .q(state[2]));
    dff ff3(.d(next[3]), .clk(clk), .rst(rst), .q(state[3]));
    dff ff4(.d(next[4]), .clk(clk), .rst(rst), .q(state[4]));
    dff ff5(.d(next[5]), .clk(clk), .rst(rst), .q(state[5]));

endmodule