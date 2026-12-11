`timescale 1ns/1ps

// Bonus: extra testbench for corner cases and the bonus LEDs
module test_corner();

    //DUT Inputs
    reg clk;
    reg btnC;                   //Reset
    reg mode;                   //0 = stopwatch, 1 = timer
    reg run;                    //Run/Pause
    reg load;                   //Load Signal
    reg [5:0] load_value;       //Value to Load into Timer
    reg [6:0] unused_sw;        //unused switches

    //DUT Outputs
    wire [5:0] stopwatch_cnt;   //led[8:3]
    wire [5:0] timer_cnt;       //led[15:10]
    wire mode_led;              //led[9]
    wire [2:0] done_leds;       //led[2:0]
    wire [3:0] an;
    wire [6:0] seg;

    //count going into the seven segment display
    wire [5:0] display_cnt = uut.seven_segment_inf_inst.count;

    integer passed = 0;
    integer total = 0;

    // DUT
    top uut(
        .clk(clk),
        .btnC(btnC),
        .sw({load_value, unused_sw, load, run, mode}),
        .led({timer_cnt, mode_led, stopwatch_cnt, done_leds}),
        .an(an),
        .seg(seg)
    );

    // advance clk by 1 cycle, same as test.v
    task automatic advance_clock;
    begin
        #1 clk = ~clk;
        #1 clk = ~clk;
    end
    endtask

    // run the clock for n cycles
    task automatic run_cycles(input integer n);
        integer j;
    begin
        for (j = 0; j < n; j = j + 1) begin
            advance_clock();
        end
    end
    endtask

    // press and release reset without touching the clock
    task automatic press_reset;
    begin
        #1 btnC = 1;
        #1 btnC = 0;
    end
    endtask

    // compare what we got to what we expected and print it
    task automatic check(input [8*48:1] name, input integer got, input integer expected);
    begin
        total = total + 1;
        if (got === expected) begin
            passed = passed + 1;
            $display("  PASS: %0s (got %0d)", name, got);
        end else begin
            $display("  FAIL: %0s (expected %0d, got %0d)", name, expected, got);
        end
    end
    endtask

    initial begin
        //Set Initial Values of all inputs to 0
        clk = 0;
        btnC = 0;
        {load_value, unused_sw, load, run, mode} = 0;
        press_reset();

        // TEST 1: reset is asynchronous
        // reset in the middle of counting should clear both counters right away, no clock needed
        $display("Corner1: Reset in the middle of counting");
        mode = 1; load_value = 6'd30; load = 1;
        run_cycles(1);
        load = 0; run = 1;
        run_cycles(5);              //timer is at 25
        mode = 0;
        run_cycles(7);              //stopwatch is at 7
        run = 0;
        press_reset();
        check("stopwatch cleared without a clock edge", stopwatch_cnt, 0);
        check("timer cleared without a clock edge", timer_cnt, 0);

        // TEST 2: pausing on 59 should hold 59, not wrap
        $display("Corner2: Pause on 59");
        run = 1;
        run_cycles(59);
        run = 0;
        check("stopwatch reached 59", stopwatch_cnt, 59);
        run_cycles(5);
        check("stopwatch held 59 while paused", stopwatch_cnt, 59);
        run = 1;
        run_cycles(1);
        check("stopwatch wrapped to 0 after resume", stopwatch_cnt, 0);

        // TEST 3: stopwatch holds while the timer is running
        $display("Corner3: Stopwatch holds in timer mode");
        run_cycles(4);              //stopwatch is at 4
        mode = 1;
        run_cycles(10);
        check("stopwatch held in timer mode", stopwatch_cnt, 4);

        // TEST 4: load has priority over run
        $display("Corner4: Load wins over run");
        load_value = 6'd20; load = 1;   //run is still 1
        run_cycles(3);
        check("timer held load value while load is on", timer_cnt, 20);
        load = 0;
        run_cycles(3);
        check("timer counts down after load is off", timer_cnt, 17);

        // TEST 5: loading a new value while counting
        $display("Corner5: Reload while counting");
        load_value = 6'd45; load = 1;
        run_cycles(1);
        load = 0;
        check("timer reloaded to new value", timer_cnt, 45);

        // TEST 6: loading 0 with run on should stay at 0 and not wrap to 63
        $display("Corner6: Load 0");
        load_value = 6'd0; load = 1;
        run_cycles(1);
        load = 0;
        run_cycles(5);
        check("timer stayed at 0", timer_cnt, 0);
        check("done flag off since it never counted down", uut.timer_done, 0);

        // TEST 7: full countdown from 59, done alert turns on only at the end
        $display("Corner7: Countdown from 59 and done alert");
        load_value = 6'd59; load = 1;
        run_cycles(1);
        load = 0;
        run_cycles(58);
        check("timer at 1 after 58 cycles", timer_cnt, 1);
        check("done flag still off at 1", uut.timer_done, 0);
        run_cycles(1);
        check("timer at 0 after 59 cycles", timer_cnt, 0);
        check("done flag on at 0", uut.timer_done, 1);
        // done LEDs should blink with clk_1Hz, so look at them with the clock high and low
        // wait a little after each edge so the LEDs have time to update before checking
        #1 clk = 1;
        #0.5 check("done LEDs on while clk_1Hz is high", done_leds, 7);
        #0.5 clk = 0;
        #0.5 check("done LEDs off while clk_1Hz is low", done_leds, 0);
        #0.5;
        run_cycles(10);
        check("timer still at 0", timer_cnt, 0);
        check("done flag stays on", uut.timer_done, 1);

        // TEST 8: done alert turns off on load and on reset
        $display("Corner8: Clear done alert");
        load_value = 6'd3; load = 1;
        run_cycles(1);
        load = 0;
        check("done flag cleared by load", uut.timer_done, 0);
        run_cycles(3);
        check("done flag back on after counting to 0", uut.timer_done, 1);
        press_reset();
        check("done flag cleared by reset", uut.timer_done, 0);

        // TEST 9: mode LED and the display mux
        $display("Corner9: Mode LED and display select");
        load_value = 6'd12; load = 1;
        run_cycles(1);
        load = 0;
        mode = 0;
        run_cycles(9);              //stopwatch is at 9, timer is at 12
        run = 0;
        #1;
        check("mode LED off in stopwatch mode", mode_led, 0);
        check("display shows stopwatch in stopwatch mode", display_cnt, 9);
        mode = 1;
        #1;
        check("mode LED on in timer mode", mode_led, 1);
        check("display shows timer in timer mode", display_cnt, 12);

        if (passed == total)
            $display("All Corner Tests Passed! Checks Passed = %0d/%0d", passed, total);
        else
            $error("Corner Tests Failing! Checks Passed = %0d/%0d", passed, total);

        $finish;
    end

endmodule
