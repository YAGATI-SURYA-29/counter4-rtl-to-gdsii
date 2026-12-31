`timescale 1ns/1ps

module tb_counter_4bit_gls;
    reg        clk;
    reg        rst_n;
    reg        en;
    wire [3:0] count;
    integer    i;
    integer    errors;

    counter_4bit dut (
        .clk   (clk),
        .rst_n (rst_n),
        .en    (en),
        .count (count)
    );

    // 50 MHz clock (20 ns period)
    initial clk = 1'b0;
    always #10 clk = ~clk;

    task tick_and_check;
        input [3:0]   expected;
        input [255:0] label;
        begin
            @(posedge clk);
            #8;
            if (count !== expected) begin
                $display("FAIL [%0s] t=%0t: expected=%0d got=%0d", label, $time, expected, count);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("sim/counter_4bit_gls.vcd");
        $dumpvars(0, tb_counter_4bit_gls);

        errors = 0;
        rst_n  = 1'b0;
        en     = 1'b0;

        // 1. Synchronous reset holds count at 0 (even when en=1)
        tick_and_check(4'd0, "reset_init");
        @(negedge clk);
        en = 1'b1;
        tick_and_check(4'd0, "reset_overrides_en");

        // 2. Release reset with en=0: stays at 0
        @(negedge clk);
        rst_n = 1'b1;
        en    = 1'b0;
        tick_and_check(4'd0, "hold_zero_1");
        tick_and_check(4'd0, "hold_zero_2");

        // 3. Count 1..15, wrap to 0, continue to 2
        @(negedge clk);
        en = 1'b1;
        for (i = 1; i <= 18; i = i + 1) begin
            tick_and_check(i[3:0], "count_and_wrap");
        end

        // 4. Pause with en=0: holds at 2
        @(negedge clk);
        en = 1'b0;
        tick_and_check(4'd2, "hold_two_1");
        tick_and_check(4'd2, "hold_two_2");

        // 5. Resume counting: 3, 4
        @(negedge clk);
        en = 1'b1;
        tick_and_check(4'd3, "resume_3");
        tick_and_check(4'd4, "resume_4");

        // 6. Mid-count synchronous reset overrides en=1
        @(negedge clk);
        rst_n = 1'b0;
        tick_and_check(4'd0, "mid_count_reset");

        #20;
        if (errors == 0) begin
            $display("PASS [GLS]: All 4-bit counter gate-level checks passed (0 errors).");
        end else begin
            $display("FAIL [GLS]: %0d error(s) detected.", errors);
        end

        $finish;
    end
endmodule
