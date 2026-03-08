//===============================================================
// Title: VGA Test Top-Level for Basys 3
// Author: ChatGPT (GPT-5)
// Description:
//   Simple VGA color test. The screen color is set by the switches.
//   VGA timing: 640x480 @ 60 Hz (pixel clock = 25 MHz).
//===============================================================

`timescale 1ns / 1ps

module vga_test (
    input  logic        clk,       // 100 MHz on Basys 3
    input  logic        reset,
    input  logic [11:0] sw,        // RGB control from switches
    output logic        hsync,
    output logic        vsync,
    output logic [11:0] rgb        // VGA color output
);


    //===========================================================
    // Clock generator
    //===========================================================
    logic vga_clk;

    vga_clk vga_clk_inst
       (
        // Clock out ports
        .clk_out1(vga_clk),     // output clk_out1
        // Status and control signals
        .reset(reset), // input reset
       // Clock in ports
        .clk_in1(clk));      // input clk_in1

    //===========================================================
    // Internal signals
    //===========================================================
    logic video_on;
    logic [11:0] rgb_reg;
    logic [9:0] x, y;

    // VGA timing generator
    vga_sync vga_sync_unit (
        .clk(vga_clk),
        .reset(reset),
        .hsync(hsync),
        .vsync(vsync),
        .video_on(video_on),
        .p_tick(),  // not used
        .x(),       // not used
        .y()        // not used
    );

    //===========================================================
    // RGB logic
    //===========================================================
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            rgb_reg <= 12'h000;
        else
            rgb_reg <= sw;  // Color from switches
    end

    assign rgb = (video_on) ? rgb_reg : 12'h000;

endmodule
