`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// text.sv
// Parameterized text renderer (8x8 font)
// - Supports packed MESSAGE strings
// - Transparent or colored background
// - Parameterized text color
//////////////////////////////////////////////////////////////////////////////////

module text #(
    parameter int TEXT_LEN = 1,

    // Packed MESSAGE: MSB is first character.
    parameter logic [8*TEXT_LEN-1:0] MESSAGE = '0,

    // Text origin
    parameter int X_POS = 0,
    parameter int Y_POS = 0,

    // Text color
    parameter logic [11:0] COLOR = 12'hFFF,

    // Background color (set to 12'h000 for transparency)
    parameter logic [11:0] BG_COLOR = 12'h000
)(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,
    output logic [11:0] rgb
);

    // ----------------------------
    // Font metrics
    // ----------------------------
    localparam int CHAR_W  = 8;
    localparam int CHAR_H  = 8;
    localparam int WIDTH   = TEXT_LEN * CHAR_W;
    localparam int HEIGHT  = CHAR_H;

    // For TEXT_LEN==1 align clog2
    localparam int IDX_W   = (TEXT_LEN > 1) ? $clog2(TEXT_LEN) : 1;

    // ----------------------------
    // Text region detection
    // ----------------------------
    logic inside_text;
    assign inside_text =
        (x >= X_POS) &&
        (x <  X_POS + WIDTH) &&
        (y >= Y_POS) &&
        (y <  Y_POS + HEIGHT);

    // ----------------------------
    // Compute relative pixel
    // ----------------------------
    logic [9:0] rel_x = x - X_POS;
    logic [9:0] rel_y = y - Y_POS;

    // ----------------------------
    // Character selection
    // ----------------------------
    logic [IDX_W-1:0] char_index;
    logic [2:0]       row_index;
    logic [2:0]       bit_x;

    assign char_index = rel_x[9:3];  // divide by 8
    assign bit_x      = rel_x[2:0];
    assign row_index  = rel_y[2:0];

    // ----------------------------
    // Extract selected character (MSB-first)
    // ----------------------------
    logic [7:0] selected_char;

    always_comb begin
        if (inside_text)
            selected_char = MESSAGE[8*(TEXT_LEN-1 - char_index) +: 8];
        else
            selected_char = 8'h20; // space
    end

    // ----------------------------
    // Font ROM interface
    // ----------------------------
    logic [7:0] font_row_data;

    font_rom font_inst (
        .char_addr(selected_char[6:0]),
        .row_addr(row_index),
        .row_data(font_row_data)
    );

    // ----------------------------
    // Pixel test
    // ----------------------------
    logic pixel_on;
    assign pixel_on = font_row_data[7 - bit_x];

    // ----------------------------
    // Output pixel
    // ----------------------------
    always_comb begin
        if (!video_on)
            rgb = 12'h000; // invisible during blanking

        else if (!inside_text)
            rgb = 12'h000; // fully transparent outside

        else if (pixel_on)
            rgb = COLOR;   // draw white (or chosen color)

        else
            rgb = BG_COLOR;  // either transparent or background color
    end

endmodule
