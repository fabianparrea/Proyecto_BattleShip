`timescale 1ns / 1ps

module GAME(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,

    input  logic [31:0] data,           // no lo usamos por ahora

    input  logic [99:0] player_ships,
    input  logic [99:0] player_hits,
    input  logic [99:0] player_misses,
    input  logic [99:0] enemy_hits,
    input  logic [99:0] enemy_misses,

    // cursor para hover
    input  logic [3:0]  cursor_x,
    input  logic [3:0]  cursor_y,

    output logic [11:0] rgb
);

    // ===========================================================
    // COLORES
    // ===========================================================
    localparam logic [11:0] BACKGROUND = 12'h47D;  // azul (como en INIT/CONF)
    localparam logic [11:0] GRID_LINES = 12'h001;  // negro
    localparam logic [11:0] CURSOR_COL = 12'h027;  // azul más oscuro

    // ===========================================================
    // GRIDS (jugador y enemigo)
    // ===========================================================
    logic [11:0] grid_rgb1, grid_rgb2;

    // GRID JUGADOR 1 (izquierda, SIN hover)
    grid #(.SIZE(10)) player_grid (
        .clk        (clk),
        .reset      (reset),
        .x          (x),
        .y          (y),
        .video_on   (video_on),

        .ships      (player_ships),
        .hits       (player_hits),
        .misses     (player_misses),

        .x0         (60),
        .y0         (80),
        .x1         (320),
        .y1         (340),

        .grid_color (GRID_LINES),
        .fill_color (BACKGROUND),

        .cursor_en    (1'b0),
        .cursor_x     (4'd0),
        .cursor_y     (4'd0),
        .cursor_color (12'h000),

        .rgb        (grid_rgb1)
    );

    // GRID ENEMIGO (derecha, CON hover)
    grid #(.SIZE(10)) enemy_grid (
        .clk        (clk),
        .reset      (reset),
        .x          (x),
        .y          (y),
        .video_on   (video_on),

        .ships      (100'b0),         // barcos ocultos
        .hits       (enemy_hits),
        .misses     (enemy_misses),

        .x0         (360),
        .y0         (80),
        .x1         (620),
        .y1         (340),

        .grid_color (GRID_LINES),
        .fill_color (BACKGROUND),

        .cursor_en    (1'b1),
        .cursor_x     (cursor_x),
        .cursor_y     (cursor_y),
        .cursor_color (CURSOR_COL),

        .rgb        (grid_rgb2)
    );

    // ===========================================================
    // TEXTOS: "JUGADOR 1" y "JUGADOR 2"
    // ===========================================================
    logic [11:0] text_rgb1, text_rgb2;

    text #(
        .TEXT_LEN(9),
        .MESSAGE({"J","U","G","A","D","O","R"," ","1"}),
        .X_POS(80),
        .Y_POS(40),
        .COLOR(12'hFFF),          // blanco
        .BG_COLOR(BACKGROUND)     // mismo fondo azul
    ) label_player (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y), 
        .video_on (video_on),
        .rgb      (text_rgb1)
    );

    text #(
        .TEXT_LEN(9),
        .MESSAGE({"J","U","G","A","D","O","R"," ","2"}),
        .X_POS(360),
        .Y_POS(40),
        .COLOR(12'hFFF),
        .BG_COLOR(BACKGROUND)
    ) label_enemy (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .rgb      (text_rgb2)
    );

    // ===========================================================
    // COMBINACIÓN DE CAPAS
    // ===========================================================
    always_comb begin
        // Por defecto, fondo azul
        rgb = BACKGROUND;

        if (video_on) begin
            // 1) Texto JUGADOR 1
            if      (text_rgb1 != 12'h000) rgb = text_rgb1;
            // 2) Texto JUGADOR 2
            else if (text_rgb2 != 12'h000) rgb = text_rgb2;
            // 3) GRID jugador 1
            else if (grid_rgb1 != 12'h000) rgb = grid_rgb1;
            // 4) GRID jugador 2 (con hover)
            else if (grid_rgb2 != 12'h000) rgb = grid_rgb2;
            // 5) Resto del área visible
            else                           rgb = BACKGROUND;
        end
        else begin
            // fuera de video_on: negro (blanking)
            rgb = 12'h000;
        end
    end

endmodule

