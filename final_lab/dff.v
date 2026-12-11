module dff(
    input d,
    input clk,
    input rst,
    output reg q
);

    // start at 0 when the board powers up
    initial begin
        q <= 0;
    end

    // reset works right away, no clock needed
    always @(posedge clk, posedge rst) begin
        if (rst)
            q <= 0;
        else
            q <= d;
    end

endmodule