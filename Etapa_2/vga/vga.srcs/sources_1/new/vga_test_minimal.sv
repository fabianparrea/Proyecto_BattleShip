`timescale 1ns / 1ps
module vga_test_minimal (
    input  logic clk,       // 100 MHz
    input  logic reset,
    output logic hsync,
    output logic vsync,
    output logic [11:0] rgb
);

    // Divide 100 MHz to ~25 MHz for VGA
    logic [1:0] div;
    always_ff @(posedge clk or posedge reset)
        if (reset) div <= 0;
        else       div <= div + 1;

    logic vga_clk = div[1];  // ~25 MHz

    // VGA timing generator
    logic video_on;
    logic [9:0] x, y;
    vga_sync vga_sync_unit (
        .clk(vga_clk),
        .reset(reset),
        .hsync(hsync),
        .vsync(vsync),
        .video_on(video_on),
        .x(x),
        .y(y)
    );

    // Simple test: color bars by region
    always_comb begin
        if (!video_on)
            rgb = 12'h000; // blank
        else if (x < 213)
            rgb = 12'hF00; // red
        else if (x < 426)
            rgb = 12'h0F0; // green
        else
            rgb = 12'h00F; // blue
    end
endmodule
