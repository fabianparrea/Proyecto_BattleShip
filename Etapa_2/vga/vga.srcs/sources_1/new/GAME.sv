`timescale 1ns / 1ps
module GAME(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,

    input logic [31:0] data,
    input logic [31:0] player_ships,
    input logic [31:0] player_hits,
    input logic [31:0] player_misses,
    input logic [31:0] enemy_hits,
    input logic [31:0] enemy_misses,

    output logic [11:0] rgb
);

    // ===========================================================
    // COLOR CONSTANTS
    // ===========================================================
    localparam logic [11:0] BACKGROUND = 12'h47D;  // cell color
    localparam logic [11:0] GRID_LINES = 12'h001;  // black
    localparam logic [11:0] TEXT_WHITE = 12'hFFF;  // white

    // ===========================================================
    // GRID INSTANCES (Player + Enemy)
    // ===========================================================
    logic [11:0] grid_rgb1, grid_rgb2;

    // PLAYER GRID
    grid #(.SIZE(10)) player_grid (
        .clk(clk),
        .reset(reset),
        .x(x), .y(y), .video_on(video_on),

        .ships(player_ships),
        .hits(player_hits),
        .misses(player_misses),

        .x0(60), .y0(80),
        .x1(320), .y1(340),

        .grid_color(GRID_LINES),    // LINES = BLACK
        .fill_color(BACKGROUND),    // CELLS = BACKGROUND
        .rgb(grid_rgb1)
    );

    // ENEMY GRID - SAME DESIGN
    grid #(.SIZE(10)) enemy_grid (
        .clk(clk),
        .reset(reset),
        .x(x), .y(y), .video_on(video_on),

        .ships(32'b0),              // hidden ships
        .hits(enemy_hits),
        .misses(enemy_misses),

        .x0(360), .y0(80),
        .x1(620), .y1(340),

        .grid_color(GRID_LINES),    // LINES = BLACK
        .fill_color(BACKGROUND),    // CELLS = BACKGROUND
        .rgb(grid_rgb2)
    );

    // ===========================================================
    // TEXT LABELS
    // ===========================================================
    logic [11:0] text_rgb1, text_rgb2;

    // JUGADOR 1
    text #(
        .TEXT_LEN(9),
        .MESSAGE({"J","U","G","A","D","O","R"," ","1"}),
        .X_POS(80),
        .Y_POS(40),
        .COLOR(TEXT_WHITE),
        .BG_COLOR(BACKGROUND)
    ) label_player (
        .clk(clk),
        .reset(reset),
        .x(x), .y(y), 
        .video_on(video_on),
        .rgb(text_rgb1)
    );

    // JUGADOR 2
    text #(
        .TEXT_LEN(9),
        .MESSAGE({"J","U","G","A","D","O","R"," ","2"}),
        .X_POS(360),
        .Y_POS(40),
        .COLOR(TEXT_WHITE),
        .BG_COLOR(BACKGROUND)
    ) label_enemy (
        .clk(clk),
        .reset(reset),
        .x(x), .y(y),
        .video_on(video_on),
        .rgb(text_rgb2)
    );

    // ===========================================================
    // RGB PRIORITY LAYERING
    // ===========================================================
    always_comb begin
        rgb = BACKGROUND;

        if (video_on) begin
            // TEXT - ANY non-zero value means we draw white
            if      (text_rgb1 != 12'h000) rgb = TEXT_WHITE;
            else if (text_rgb2 != 12'h000) rgb = TEXT_WHITE;

            // GRIDS - grid module outputs 0 only outside the grid
            else if (grid_rgb1 != 12'h000) rgb = grid_rgb1;
            else if (grid_rgb2 != 12'h000) rgb = grid_rgb2;

            else rgb = BACKGROUND;
        end
    end

endmodule
