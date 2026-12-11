module top 
(
    input clk,           // 100 MHz
    input btnC,          // reset
    input [15:0] sw,     // switches
    output [15:0] led,    //LEDs
    output [3:0] an,     //Outputs for 7-segment display
    output [6:0] seg     //Outputs for 7-segment display
);

/******** DO NOT MODIFY ********/
wire clk_1Hz;       //Generate Internal 1Hz Clock
wire btnC_1Hz;     //Stretch load signal

//If running simulation, output clock frequency is 100MHz, else 1Hz
`ifndef SYNTHESIS
    assign clk_1Hz = clk;
`else
    clk_div #(.INPUT_FREQ(100_000_000), .OUTPUT_FREQ(1)) clk_div_1Hz 
    (.iclk(clk) , .rst(btnC) , .oclk(clk_1Hz));
`endif

// Check stopwatch/timer frequency
initial begin
`ifndef SYNTHESIS
    $display("Stopwatch/Timer Frequency set to 100MHz");
`else
    $display("Stopwatch/Timer Frequency set to 1Hz");
`endif
end

//Seven Segment Display Interface
seven_segment_inf seven_segment_inf_inst (.clk(clk), .rst(btnC), .count(count) , .anode(an), .segs(seg));
/********************************/

wire mode = sw[0];
wire run = sw[1];
wire load = sw[2];
wire [5:0] load_value = sw[15:10];

wire [5:0] stopwatch_state;
wire [5:0] timer_state;

// only the chosen mode runs, the other one holds
wire stopwatch_en = ~mode & run;
wire timer_en = mode & run;

stopwatch stopwatch_inst(
    .clk(clk_1Hz),
    .rst(btnC),
    .en(stopwatch_en),
    .state(stopwatch_state)
);

timer timer_inst(
    .clk(clk_1Hz),
    .rst(btnC),
    .en(timer_en),
    .load(load),
    .load_value(load_value),
    .state(timer_state)
);

// the display shows whichever mode is picked
wire [5:0] count = mode ? timer_state : stopwatch_state;

assign led[15:10] = timer_state;
assign led[8:3] = stopwatch_state;

// unused leds stay off
assign led[9] = 1'b0;
assign led[2:0] = 3'b000;

endmodule