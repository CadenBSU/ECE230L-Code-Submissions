// Edge sensitive D Flip Flop with a reset
// reset is asynchronous so it works even when the clock is not moving
module dff(
    input D,
    input clk,
    input reset,
    output reg Q,
    output NotQ
);

    initial begin
        Q <= 0;
    end

    always @(posedge clk or posedge reset) begin
        if (reset)
            Q <= 0;
        else
            Q <= D;
    end

    assign NotQ = ~Q;

endmodule
