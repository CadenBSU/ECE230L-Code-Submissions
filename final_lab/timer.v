//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);

    wire zero;
    wire t0, t1, t2, t3, t4, t5;
    wire [5:0] counted;
    wire [5:0] next;

    // true when every bit is 0
    assign zero = ~(state[0] | state[1] | state[2] | state[3] | state[4] | state[5]);

    // bit 0 flips only when running and not at 0
    assign t0 = en & ~zero;

    // a bit flips if the bit below flipped and was 0
    assign t1 = t0 & ~state[0];
    assign t2 = t1 & ~state[1];
    assign t3 = t2 & ~state[2];
    assign t4 = t3 & ~state[3];
    assign t5 = t4 & ~state[4];

    // flip the bits that are marked to flip
    assign counted = state ^ {t5, t4, t3, t2, t1, t0};

    // load wins over counting
    assign next = load ? load_value : counted;

    dff ff0(.d(next[0]), .clk(clk), .rst(rst), .q(state[0]));
    dff ff1(.d(next[1]), .clk(clk), .rst(rst), .q(state[1]));
    dff ff2(.d(next[2]), .clk(clk), .rst(rst), .q(state[2]));
    dff ff3(.d(next[3]), .clk(clk), .rst(rst), .q(state[3]));
    dff ff4(.d(next[4]), .clk(clk), .rst(rst), .q(state[4]));
    dff ff5(.d(next[5]), .clk(clk), .rst(rst), .q(state[5]));

endmodule