module top 
(
    input clk,           // 100 MHz
    input btnC,          // reset
    input [15:0] sw,     // switches
    output [15:0] led,    //LEDs
    output [3:0] an,     //Outputs for 7-segment display
    output [6:0] seg     //Outputs for 7-segment display
);

// count has to be declared before the seven segment instance uses it
// otherwise verilog makes it a separate 1-bit wire and the display gets nothing in simulation
wire [5:0] count;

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

/******** UNCOMMENT & UPDATE THIS SECTION ********/
//wire "count" feeds in count value to seven segment display. This should be a 6-bit value
//This will decide if seven segment display shows stopwatch count or timer count
wire [5:0] stopwatch_state;     // stopwatch count
wire [5:0] timer_state;         // timer count
assign count = sw[0] ? timer_state : stopwatch_state;  // sw[0] is mode, 1 shows timer

/******** UPDATE THIS SECTION ********/
/******* INITIALIZE STOPWATCH AND TIMER MODULE ***********/
// Control signals
wire mode   = sw[0];        // 0 = stopwatch, 1= timer
wire run    = sw[1];        // 0 = pause (circuit holds it state), 1 = run (counter increments/decrements)
wire load   = sw[2];        // 1 = load value from load_value into timer counter, 0 = do nothing
wire [5:0] load_value = sw[15:10];      //Set Timer Value (Value to load in timer)

// only the counter for the current mode runs, the other one holds
wire stopwatch_en = run & ~mode;
wire timer_en     = run & mode;

//Stopwatch Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules
stopwatch stopwatch_inst(
    .clk(clk_1Hz),
    .rst(btnC),
    .en(stopwatch_en),
    .state(stopwatch_state)
);

//Timer Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules
timer timer_inst(
    .clk(clk_1Hz),
    .rst(btnC),
    .en(timer_en),
    .load(load),
    .load_value(load_value),
    .state(timer_state)
);

// Bonus: timer done alert
// done turns on when the timer counts from 1 down to 0
// it stays on until a new value is loaded or reset is pressed
wire timer_done;
wire done_next = load ? 1'b0 : (timer_done | (timer_en & (timer_state == 6'd1)));
dff done_ff(.D(done_next), .clk(clk_1Hz), .reset(btnC), .Q(timer_done), .NotQ());

// LEDs
assign led[15:10] = timer_state;               // timer value
assign led[9]     = mode;                      // bonus: on in timer mode
assign led[8:3]   = stopwatch_state;           // stopwatch value
assign led[2:0]   = {3{timer_done & clk_1Hz}}; // bonus: blinks once a second when the timer is done

endmodule