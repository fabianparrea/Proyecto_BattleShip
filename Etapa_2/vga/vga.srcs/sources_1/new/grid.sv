`timescale 1ns / 1ps

module grid #(
    parameter SIZE = 10
)(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,

    // bitmap data for each cell
    input  logic [31:0] ships,
    input  logic [31:0] hits,
    input  logic [31:0] misses,

    // grid bounding box
    input  logic [9:0]  x0, y0,     // top-left corner
    input  logic [9:0]  x1, y1,     // bottom-right corner (exclusive)
    input  logic [11:0] grid_color,
    input  logic [11:0] fill_color,

    output logic [11:0] rgb
);

    // ------------------------------------------------------------
    // Compute cell size
    // ------------------------------------------------------------
    logic [9:0] cell_w, cell_h;
    assign cell_w = (x1 - x0) / SIZE;
    assign cell_h = (y1 - y0) / SIZE;

    // ------------------------------------------------------------
    // Region detection
    // ------------------------------------------------------------
    logic inside_grid;
    assign inside_grid = (x >= x0 && x < x1 && y >= y0 && y < y1);

    // ------------------------------------------------------------
    // Compute row and column
    // ------------------------------------------------------------
    logic [3:0] row, col;
    assign col = inside_grid ? (x - x0) / cell_w : 0;
    assign row = inside_grid ? (y - y0) / cell_h : 0;

    logic [5:0] cell_index;
    assign cell_index = row * SIZE + col;

    // ------------------------------------------------------------
    // Line detection
    // ------------------------------------------------------------
    logic is_outer_border;
    logic is_vertical_line;
    logic is_horizontal_line;

    // Outer border (exclusive x1, y1!)
    assign is_outer_border =
        (x == x0) || (x == (x1 - 1)) ||
        (y == y0) || (y == (y1 - 1));

    // Inner grid lines (avoid double lines)
    assign is_vertical_line =
        inside_grid &&
        (x > x0) && (((x - x0) % cell_w) == 0);

    assign is_horizontal_line =
        inside_grid &&
        (y > y0) && (((y - y0) % cell_h) == 0);

    // ------------------------------------------------------------
    // RGB Output selection
    // ------------------------------------------------------------
    always_comb begin
        rgb = 12'h000;

        if (!video_on)
            rgb = 12'h000;

        else if (inside_grid) begin
            // draw border and lines first
            if (is_outer_border || is_vertical_line || is_horizontal_line)
                rgb = grid_color;

            // then draw game state
            else if (hits[cell_index])
                rgb = 12'hF00;      // hit: red

            else if (misses[cell_index])
                rgb = 12'hBDF;      // miss: light blue

            else if (ships[cell_index])
                rgb = 12'h741;      // ship: brown

            else
                rgb = fill_color;   // empty fill
        end
        else
            rgb = 12'h000;
    end

endmodule
