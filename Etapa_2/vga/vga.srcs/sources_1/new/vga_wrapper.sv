`timescale 1ns / 1ps

module vga_wrapper(
    input  logic clk,        // Reloj de la tarjeta (100 MHz en Basys3)
    input  logic reset,

    // Botones físicos
    input  logic gameChange,
    input  logic shipNext,       
    input  logic [11:0] sw,   // por ahora sin usar

    // VGA
    output logic hsync,
    output logic vsync,
    output logic [11:0] rgb
);

    // ============================================================
    // Clocking Wizard: 100 MHz -> 25 MHz (o lo que configuraste)
    // ============================================================
    logic clk_vga;   // reloj generado por el IP vga_clk
    // si tu IP se llama distinto, solo cambia el nombre del módulo
    vga_clk u_vga_clk (
        .clk_in1 (clk),      // IMPORTANTE: esto viene del pin de reloj
        .reset   (reset),
        .clk_out1(clk_vga)
    );

    // ============================================================
    // Debouncers para los botones (en clk_vga)
    // ============================================================
    logic gameChange_pulse;
    logic shipNext_pulse;

    debouncer #(
        .DIVISOR(160_000)
    ) u_db_gameChange (
        .clk          (clk_vga),
        .rst          (reset),
        .btn_in       (gameChange),
        .pulso_salida (gameChange_pulse)
    );

    debouncer #(
        .DIVISOR(160_000)
    ) u_db_shipNext (
        .clk          (clk_vga),
        .rst          (reset),
        .btn_in       (shipNext),
        .pulso_salida (shipNext_pulse)
    );

    // ============================================================
    // FSM de etapas del juego (en clk_vga también)
    // ============================================================
    logic [1:0] game_stage;

    game_logic game_logic_inst (
        .clk               (clk_vga),
        .reset             (reset),
        .game_stage_change (gameChange_pulse),
        .data              (32'b0),
        .game_stage        (game_stage)
    );

    // ============================================================
    // Datos de prueba para GAME
    // ============================================================
    logic [31:0] player_ships = 32'b11000_1110_0111_0000_0011_1001_1111;
    logic [31:0] player_hits   = 32'b00000000000000000000000001001000;
    logic [31:0] player_misses = 32'b10000000000000000000000000000001;
    logic [31:0] enemy_hits    = 32'b10101010101010101010101010101010;
    logic [31:0] enemy_misses  = 32'b01010101010101010101010101010101;
    logic        winner        = 1'b1;

    // ============================================================
    // GUI principal (usa clk_vga como pixel clock)
    // ============================================================
    gui gui_inst (
        .clk          (clk_vga),          // <<< AQUÍ VA clk_vga
        .reset        (reset),
        .game_stage   (game_stage),

        .shipNext     (shipNext_pulse),

        .player_ships (player_ships),
        .player_hits  (player_hits),
        .player_misses(player_misses),
        .enemy_hits   (enemy_hits),
        .enemy_misses (enemy_misses),

        .winner       (winner),

        .hsync        (hsync),
        .vsync        (vsync),
        .rgb          (rgb)
    );

endmodule
