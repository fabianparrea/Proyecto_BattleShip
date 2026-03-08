`timescale 1ns / 1ps

module CONF(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,

    // Barcos ya colocados (tablero 10x10)
    input  logic [99:0] player_ships,

    input  logic        accept,       // pulso para avanzar selección de barco

    // cursor en coordenadas de celda (0..9, 0..9)
    input  logic [3:0]  cursor_x,
    input  logic [3:0]  cursor_y,

    output logic [11:0] rgb
);

    // ============================================================
    // Colores base
    // ============================================================
    localparam logic [11:0] BG         = 12'h47D; // azul de fondo
    localparam logic [11:0] CURSOR_COL = 12'h027; // azul más oscuro para hover

    // ============================================================
    // FSM - orden de selección de barcos
    // ============================================================
    typedef enum logic [2:0] {
        S5, S4, S3A, S3B, S2, DONE
    } state_t;

    state_t state, next;

    // Solo por si quieres usarlo luego
    logic [2:0] ship_size;

    // Registro de estado
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            state <= S5;
        else
            state <= next;
    end

    // Lógica de siguiente estado (solo controla el preview derecho)
    always_comb begin
        next = state;

        case (state)
            S5:   if (accept) next = S4;
            S4:   if (accept) next = S3A;
            S3A:  if (accept) next = S3B;
            S3B:  if (accept) next = S2;
            S2:   if (accept) next = DONE;
            DONE: next = DONE;
            default: next = S5;
        endcase
    end

    // Tamaño del barco actual (para referencia visual)
    always_comb begin
        case (state)
            S5:   ship_size = 5;
            S4:   ship_size = 4;
            S3A:  ship_size = 3;
            S3B:  ship_size = 3;
            S2:   ship_size = 2;
            default: ship_size = 0;
        endcase
    end

    // ============================================================
    // Gráficos
    // ============================================================
    logic [11:0] grid1_rgb, grid2_rgb, text_rgb;

    // Título
    text #(
        .TEXT_LEN(18),
        .MESSAGE({"C","O","L","O","Q","U","E"," ","S","U","S"," ","P","I","E","Z","A","S"}),
        .X_POS(20),
        .Y_POS(40),
        .COLOR(12'hFFF),
        .BG_COLOR(BG)
    ) title (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .rgb      (text_rgb)
    );

    // ============================================================
    // GRID IZQUIERDO - tablero del jugador (10x10) con hover
    // ============================================================
    grid #(.SIZE(10)) player_grid (
        .clk        (clk),
        .reset      (reset),
        .x          (x),
        .y          (y),
        .video_on   (video_on),

        .ships      (player_ships),
        .hits       (100'b0),
        .misses     (100'b0),

        .x0         (60),
        .y0         (80),
        .x1         (320),
        .y1         (340),

        .grid_color (12'h001),    // líneas negras
        .fill_color (BG),         // fondo azul

        // Highlight de cursor
        .cursor_en    (1'b1),
        .cursor_x     (cursor_x),
        .cursor_y     (cursor_y),
        .cursor_color (CURSOR_COL),

        .rgb        (grid1_rgb)
    );

    // ============================================================
    // PREVIEW GRID - flota base que se va apagando
    // ============================================================
    logic [99:0] preview_ships;

    always_comb begin
        // Fleet base (5,4,3,3,2) esparcidos en la grilla (en 0..31 igual que antes)
        logic [99:0] fleet;
        fleet = '0;

        // Barco de 5 -> fila 0, columnas 1..5 -> bits 1..5
        for (int c = 1; c <= 5; c++)
            fleet[c] = 1'b1;

        // Barco de 4 -> fila 1, columnas 1..4 -> bits 11..14 (fila 1 => base 10)
        for (int c = 1; c <= 4; c++)
            fleet[10 + c] = 1'b1;

        // Barco de 3A -> fila 2, columnas 1..3 -> bits 21..23 (fila 2 => base 20)
        for (int c = 1; c <= 3; c++)
            fleet[20 + c] = 1'b1;

        // Barco de 3B -> fila 2, columnas 6..8 -> bits 26..28
        for (int c = 6; c <= 8; c++)
            fleet[20 + c] = 1'b1;

        // Barco de 2 -> fila 3, columnas 0..1 -> bits 30..31 (fila 3 => base 30)
        for (int c = 0; c <= 1; c++)
            fleet[30 + c] = 1'b1;

        // Por defecto mostramos toda la flota
        preview_ships = fleet;

        // Y ahora apagamos barcos según estado
        case (state)
            S5: begin
                preview_ships = fleet; // todos
            end
            S4: begin
                preview_ships = fleet;
                // quitamos barco de 5 (bits 1..5)
                for (int c = 1; c <= 5; c++)
                    preview_ships[c] = 1'b0;
            end
            S3A: begin
                preview_ships = fleet;
                // quitamos 5 (1..5) y 4 (11..14)
                for (int c = 1; c <= 5; c++)
                    preview_ships[c] = 1'b0;
                for (int c = 1; c <= 4; c++)
                    preview_ships[10 + c] = 1'b0;
            end
            S3B: begin
                preview_ships = fleet;
                // quitamos 5, 4 y 3A (21..23)
                for (int c = 1; c <= 5; c++)
                    preview_ships[c] = 1'b0;
                for (int c = 1; c <= 4; c++)
                    preview_ships[10 + c] = 1'b0;
                for (int c = 1; c <= 3; c++)
                    preview_ships[20 + c] = 1'b0;
            end
            S2: begin
                // solo dejamos el barco de 2 (30..31)
                preview_ships = '0;
                for (int c = 0; c <= 1; c++)
                    preview_ships[30 + c] = 1'b1;
            end
            DONE: begin
                // ningún barco: todos colocados
                preview_ships = '0;
            end
            default: begin
                preview_ships = fleet;
            end
        endcase
    end

    grid #(.SIZE(10)) preview_grid (
        .clk        (clk),
        .reset      (reset),
        .x          (x),
        .y          (y),
        .video_on   (video_on),

        .ships      (preview_ships),
        .hits       (100'b0),
        .misses     (100'b0),

        .x0         (360),
        .y0         (80),
        .x1         (620),
        .y1         (340),

        .grid_color (BG),   // mismo color que el fondo (grid "oculto")
        .fill_color (BG),

        .cursor_en    (1'b0),
        .cursor_x     (4'd0),
        .cursor_y     (4'd0),
        .cursor_color (12'h000),

        .rgb        (grid2_rgb)
    );

    // ============================================================
    // RGB MUX PRIORITY
    // ============================================================
    always_comb begin
        rgb = 12'h000;

        if (video_on) begin
            if      (text_rgb  != 12'h000) rgb = text_rgb;
            else if (grid1_rgb != 12'h000) rgb = grid1_rgb; // tablero jugador
            else if (grid2_rgb != 12'h000) rgb = grid2_rgb; // preview
            else                           rgb = BG;
        end
        else begin
            rgb = 12'h000;
        end
    end

endmodule
