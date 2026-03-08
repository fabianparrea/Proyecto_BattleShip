module gui(
    input  logic        clk,        // YA ES EL PIXEL CLOCK (salida de vga_clk)
    input  logic        reset,
    input  logic [1:0]  game_stage,

    input  logic        shipNext,

    input  logic [31:0] player_ships,
    input  logic [31:0] player_hits,
    input  logic [31:0] player_misses,
    input  logic [31:0] enemy_hits,
    input  logic [31:0] enemy_misses,

    input  logic        winner,

    output logic        hsync,
    output logic        vsync,
    output logic [11:0] rgb
);

    logic video_on;
    logic [9:0] x, y;

    // Timing VGA con clk de píxel
    vga_sync vga_sync_unit (
        .clk      (clk),
        .reset    (reset),
        .hsync    (hsync),
        .vsync    (vsync),
        .video_on (video_on),
        .x        (x),
        .y        (y)
    );

    logic [11:0] rgb_INIT, rgb_CONF, rgb_GAME, rgb_END;

    INIT INIT_inst (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .rgb      (rgb_INIT)
    );

    CONF CONF_inst (
        .clk         (clk),
        .reset       (reset),
        .x           (x),
        .y           (y),
        .video_on    (video_on),
        .player_ships(player_ships),
        .accept      (shipNext),
        .rgb         (rgb_CONF)
    );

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
        .rgb          (rgb_GAME)
    );

    ENDGAME END_inst (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .winner   (winner),
        .rgb      (rgb_END)
    );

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

