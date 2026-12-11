module full_adder(
    input A, B, Cin,
    output Y, Cout
);

    // y is the sum bit
    assign Y = A ^ B ^ Cin;
    assign Cout = (A & B) | (Cin & (A ^ B));

endmodule