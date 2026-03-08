`timescale 1ns / 1ps
// ===== Registros del periph_vga =====
//
// addr 0x0 (CONTROL):
//   bit0 = gameChange_flag   -> avanzar etapa (INIT?CONF?GAME?END)
//   bit1 = shipNext_flag     -> pasar al siguiente barco
//   bit2 = winner            -> quién ganó (0 = P2, 1 = P1)
//   bit3 = soft_reset        -> resetear periferico VGA
//
// addr 0x1 (STATUS):
//   game_stage[1:0]          -> 00 INIT, 01 CONF, 10 GAME, 11 ENDGAME
//
// addr 0x2..0x6 (DATA MAPS):
//   0x2 = player_ships
//   0x3 = player_hits
//   0x4 = player_misses
//   0x5 = enemy_hits
//   0x6 = enemy_misses
//
// addr 0x7 (CURSOR):
//   [3:0]  cursor_x
//   [7:4]  cursor_y
//
// ready = pulso 1 ciclo cuando se atiende wen/ren



module periph_vga (
    // Dominio CPU (SoC)
    input  logic        clk_sys,
    input  logic        reset_sys,

    // Dominio VGA (25 MHz)
    input  logic        clk_vga,

    // Interfaz MMIO de 32 bits
    input  logic        wen,        // write enable
    input  logic        ren,        // read enable
    input  logic [3:0]  addr,       // palabra (offset/4)
    input  logic [31:0] wdata,
    output logic [31:0] rdata,
    output logic        ready,

    // Señales VGA físicas
    output logic        hsync,
    output logic        vsync,
    output logic [11:0] rgb
);

    // ============================================================
    // 1) Registros visibles para la CPU (dominio clk_sys)
    // ============================================================

    // CONTROL
    logic        reg_gameChange_flag;  // bit 0
    logic        reg_shipNext_flag;    // bit 1
    logic        reg_winner;           // bit 2
    logic        reg_soft_reset;       // bit 3

    // DATA (mapas de 32 bits)
    logic [31:0] reg_player_ships;
    logic [31:0] reg_player_hits;
    logic [31:0] reg_player_misses;
    logic [31:0] reg_enemy_hits;
    logic [31:0] reg_enemy_misses;

    // CURSOR
    logic [3:0]  reg_cursor_x;
    logic [3:0]  reg_cursor_y;

    // STATUS (solo lectura, viene del dominio VGA)
    logic [1:0]  game_stage;  // 00 INIT, 01 CONF, 10 GAME, 11 ENDGAME

    // READY: respondemos 1 ciclo por operación
    always_ff @(posedge clk_sys or posedge reset_sys) begin
        if (reset_sys)
            ready <= 1'b0;
        else
            ready <= (wen || ren);
    end

    // Escritura desde CPU
    always_ff @(posedge clk_sys or posedge reset_sys) begin
        if (reset_sys) begin
            reg_gameChange_flag <= 1'b0;
            reg_shipNext_flag   <= 1'b0;
            reg_winner          <= 1'b1;   // gana J1 por defecto
            reg_soft_reset      <= 1'b0;

            reg_player_ships    <= 32'b0;
            reg_player_hits     <= 32'b0;
            reg_player_misses   <= 32'b0;
            reg_enemy_hits      <= 32'b0;
            reg_enemy_misses    <= 32'b0;

            reg_cursor_x        <= 4'd0;
            reg_cursor_y        <= 4'd0;
        end
        else if (wen) begin
            unique case (addr)
                4'h0: begin
                    reg_gameChange_flag <= wdata[0];
                    reg_shipNext_flag   <= wdata[1];
                    reg_winner          <= wdata[2];
                    reg_soft_reset      <= wdata[3];
                end
                4'h2: reg_player_ships   <= wdata;
                4'h3: reg_player_hits    <= wdata;
                4'h4: reg_player_misses  <= wdata;
                4'h5: reg_enemy_hits     <= wdata;
                4'h6: reg_enemy_misses   <= wdata;
                4'h7: begin
                    reg_cursor_x <= wdata[3:0];
                    reg_cursor_y <= wdata[7:4];
                end
                default: ; // resto sin uso por ahora
            endcase
        end
    end

    // Lectura hacia CPU
    always_comb begin
        rdata = 32'b0;

        if (ren) begin
            unique case (addr)
                4'h0: begin
                    rdata[0] = reg_gameChange_flag;
                    rdata[1] = reg_shipNext_flag;
                    rdata[2] = reg_winner;
                    rdata[3] = reg_soft_reset;
                end
                4'h1: begin
                    rdata[1:0] = game_stage;
                end
                4'h2: rdata = reg_player_ships;
                4'h3: rdata = reg_player_hits;
                4'h4: rdata = reg_player_misses;
                4'h5: rdata = reg_enemy_hits;
                4'h6: rdata = reg_enemy_misses;
                4'h7: rdata = {24'b0, reg_cursor_y, reg_cursor_x};
                default: rdata = 32'b0;
            endcase
        end
    end

    // ============================================================
    // 2) Sincronización de gameChange / shipNext / cursor al clk_vga
    // ============================================================
    logic gameChange_sync0, gameChange_sync1;
    logic shipNext_sync0,   shipNext_sync1;

    logic [3:0] cursor_x_sync0, cursor_x_sync1;
    logic [3:0] cursor_y_sync0, cursor_y_sync1;

    wire reset_vga = reset_sys | reg_soft_reset;

    always_ff @(posedge clk_vga or posedge reset_vga) begin
        if (reset_vga) begin
            gameChange_sync0 <= 1'b0;
            gameChange_sync1 <= 1'b0;
            shipNext_sync0   <= 1'b0;
            shipNext_sync1   <= 1'b0;

            cursor_x_sync0   <= 4'd0;
            cursor_x_sync1   <= 4'd0;
            cursor_y_sync0   <= 4'd0;
            cursor_y_sync1   <= 4'd0;
        end
        else begin
            gameChange_sync0 <= reg_gameChange_flag;
            gameChange_sync1 <= gameChange_sync0;

            shipNext_sync0   <= reg_shipNext_flag;
            shipNext_sync1   <= shipNext_sync0;

            cursor_x_sync0   <= reg_cursor_x;
            cursor_x_sync1   <= cursor_x_sync0;
            cursor_y_sync0   <= reg_cursor_y;
            cursor_y_sync1   <= cursor_y_sync0;
        end
    end

    // Pulsos de 1 ciclo en clk_vga
    wire gameChange_pulse = gameChange_sync0 & ~gameChange_sync1;
    wire shipNext_pulse   = shipNext_sync0   & ~shipNext_sync1;

    wire [3:0] cursor_x_vga = cursor_x_sync1;
    wire [3:0] cursor_y_vga = cursor_y_sync1;

    // ============================================================
    // 3) FSM de etapas de juego (clk_vga)
    // ============================================================
    game_logic game_logic_inst (
        .clk               (clk_vga),
        .reset             (reset_vga),
        .game_stage_change (gameChange_pulse),
        .data              (32'b0),   // si luego quieres usar DATA extra
        .game_stage        (game_stage)
    );

    // ============================================================
    // 4) GUI (clk_vga): la misma que ya usas
    // ============================================================
    gui gui_inst (
        .clk          (clk_vga),
        .reset        (reset_vga),
        .game_stage   (game_stage),

        .shipNext     (shipNext_pulse),

        .player_ships (reg_player_ships),
        .player_hits  (reg_player_hits),
        .player_misses(reg_player_misses),
        .enemy_hits   (reg_enemy_hits),
        .enemy_misses (reg_enemy_misses),

        .winner       (reg_winner),

        .cursor_x     (cursor_x_vga),
        .cursor_y     (cursor_y_vga),

        .hsync        (hsync),
        .vsync        (vsync),
        .rgb          (rgb)
    );

endmodule

