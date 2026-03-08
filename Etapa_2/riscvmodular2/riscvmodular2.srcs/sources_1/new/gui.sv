`timescale 1ns / 1ps

module gui(
    input  logic        clk,
    input  logic        reset,
    input  logic [1:0]  game_stage,

    // Pulsos para CONF (preview de barcos)
    input  logic        shipNext,

    // GAME DATA (tableros 10x10)
    input  logic [99:0] player_ships,
    input  logic [99:0] player_hits,
    input  logic [99:0] player_misses,
    input  logic [99:0] enemy_hits,
    input  logic [99:0] enemy_misses,

    // ENDGAME
    input  logic        winner,

    // Cursor lógico (0..9, 0..9)
    input  logic [3:0]  cursor_x,
    input  logic [3:0]  cursor_y,

    // VGA OUT
    output logic        hsync,
    output logic        vsync,
    output logic [11:0] rgb
);

    // ============================================================
    // VGA timing
    // ============================================================
    logic video_on;
    logic [9:0] x, y;

    vga_sync vga_sync_unit (
        .clk      (clk),     // pixel clock (25 MHz)
        .reset    (reset),
        .hsync    (hsync),
        .vsync    (vsync),
        .video_on (video_on),
        .x        (x),
        .y        (y)
    );

    // ============================================================
    // RGB sources
    // ============================================================
    logic [11:0] rgb_INIT;
    logic [11:0] rgb_CONF;
    logic [11:0] rgb_GAME;
    logic [11:0] rgb_END;

    // Pantalla INIT
    INIT INIT_inst (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .rgb      (rgb_INIT)
    );

    // Pantalla CONF (configuración de barcos)
    CONF CONF_inst (
        .clk         (clk),
        .reset       (reset),
        .x           (x),
        .y           (y),
        .video_on    (video_on),

        .player_ships(player_ships),
        .accept      (shipNext),

        .cursor_x    (cursor_x),
        .cursor_y    (cursor_y),

        .rgb         (rgb_CONF)
    );

    // Pantalla GAME (tableros de juego)
    GAME GAME_inst (
        .clk          (clk),
        .reset        (reset),
        .x            (x),
        .y            (y),
        .video_on     (video_on),

        .data         (32'b0),
        .player_ships (player_ships),
        .player_hits  (player_hits),
        .player_misses(player_misses),
        .enemy_hits   (enemy_hits),
        .enemy_misses (enemy_misses),

        .cursor_x     (cursor_x),
        .cursor_y     (cursor_y),

        .rgb          (rgb_GAME)
    );

    // Pantalla ENDGAME
    ENDGAME END_inst (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .winner   (winner),
        .rgb      (rgb_END)
    );

    // ============================================================
    // Global RGB MUX
    // ============================================================
    always_comb begin
        case (game_stage)
            2'b00: rgb = rgb_INIT;
            2'b01: rgb = rgb_CONF;
            2'b10: rgb = rgb_GAME;
            2'b11: rgb = rgb_END;
            default: rgb = 12'h47D;
        endcase
    end

endmodule
