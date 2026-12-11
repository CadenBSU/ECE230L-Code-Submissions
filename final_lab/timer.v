//Timer: Mod-60 downcounter with synchronous load
// counts down to 0 and stays at 0 until a new value is loaded
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);

    wire [5:0] down;    // state - 1
    wire zero;          // high when the count is 0
    wire count_en;      // high when the timer should count down
    wire [5:0] next;    // next state that goes into the dffs

    // down counter logic from appendix 2
    // bit 0 always flips, the other bits flip when all the bits below them are 0
    assign down[0] = ~state[0];
    assign down[1] = state[1] ^ ~state[0];
    assign down[2] = state[2] ^ (~state[1] & ~state[0]);
    assign down[3] = state[3] ^ (~state[2] & ~state[1] & ~state[0]);
    assign down[4] = state[4] ^ (~state[3] & ~state[2] & ~state[1] & ~state[0]);
    assign down[5] = state[5] ^ (~state[4] & ~state[3] & ~state[2] & ~state[1] & ~state[0]);

    // check if all the bits are 0
    assign zero = ~(state[5] | state[4] | state[3] | state[2] | state[1] | state[0]);

    // only count when enabled and not at 0, so it stops at 0 instead of going to 63
    assign count_en = en & ~zero;

    // muxes in front of the dffs
    // load wins first, then count_en picks between counting down and holding
    assign next = load ? load_value : (count_en ? down : state);

    // state flip flops, rst is asynchronous
    dff bit0(.D(next[0]), .clk(clk), .reset(rst), .Q(state[0]), .NotQ());
    dff bit1(.D(next[1]), .clk(clk), .reset(rst), .Q(state[1]), .NotQ());
    dff bit2(.D(next[2]), .clk(clk), .reset(rst), .Q(state[2]), .NotQ());
    dff bit3(.D(next[3]), .clk(clk), .reset(rst), .Q(state[3]), .NotQ());
    dff bit4(.D(next[4]), .clk(clk), .reset(rst), .Q(state[4]), .NotQ());
    dff bit5(.D(next[5]), .clk(clk), .reset(rst), .Q(state[5]), .NotQ());

endmodule
