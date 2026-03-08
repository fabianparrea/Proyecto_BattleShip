`timescale 1ns / 1ps

module vga_test_tb;

    // Testbench signals
    logic clk;
    logic reset;
    logic [11:0] sw;
    logic hsync, vsync;
    logic [11:0] rgb;

    // Clock generation (100 MHz)
    localparam CLK_PERIOD = 10; // ns
    always #(CLK_PERIOD/2) clk = ~clk;

    // Instantiate DUT
    vga_test uut (
        .clk(clk),
        .reset(reset),
        .sw(sw),
        .hsync(hsync),
        .vsync(vsync),
        .rgb(rgb)
    );

    // Test sequence
    initial begin
        $display("=== VGA Testbench Start ===");
        clk   = 0;
        reset = 1;
        sw    = 12'h0F0;   // Initial color pattern

        // Hold reset for a few cycles
        repeat(5) @(posedge clk);
        reset = 0;
        $display("[%0t ns] Reset deasserted", $time);

        // Run for some time and monitor activity
        repeat(1000) begin
            @(posedge clk);
            if (uut.vga_sync_unit.video_on)
                $display("[%0t ns] VIDEO_ON active | x=%0d y=%0d | RGB=%h",
                         $time, uut.vga_sync_unit.h_count_reg,
                         uut.vga_sync_unit.v_count_reg, rgb);
        end

        // Change switch value mid-sim to check color update
        sw = 12'hF00;
        $display("[%0t ns] Switch value changed to %h", $time, sw);

        repeat(1000) @(posedge clk);

        // Report some signal states
        $display("[%0t ns] hsync=%b vsync=%b rgb=%h video_on=%b",
                 $time, hsync, vsync, rgb, uut.vga_sync_unit.video_on);

        $display("=== VGA Testbench Completed ===");
        $finish;
    end

    // Optional: continuous monitor for quick debug
    initial
        $monitor("[%0t ns] hsync=%b vsync=%b video_on=%b rgb=%h",
                 $time, hsync, vsync, uut.vga_sync_unit.video_on, rgb);

endmodule
