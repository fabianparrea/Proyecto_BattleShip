`timescale 1ns / 1ps

module grid #(
    parameter SIZE = 10
)(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,

    // bitmap data para cada celda (10x10 = 100 bits)
    input  logic [99:0] ships,
    input  logic [99:0] hits,
    input  logic [99:0] misses,

    // grid bounding box
    input  logic [9:0]  x0, y0,     // esquina superior izquierda
    input  logic [9:0]  x1, y1,     // esquina inferior derecha (exclusive)
    input  logic [11:0] grid_color,
    input  logic [11:0] fill_color,

    // highlight de cursor
    input  logic        cursor_en,       // 1 = dibujar highlight
    input  logic [3:0]  cursor_x,       // coordenada de celda (col 0..9)
    input  logic [3:0]  cursor_y,       // coordenada de celda (fila 0..9)
    input  logic [11:0] cursor_color,   // color del highlight

    output logic [11:0] rgb
);

    // ------------------------------------------------------------
    // Tamaño de cada celda
    // ------------------------------------------------------------
    logic [9:0] cell_w, cell_h;
    assign cell_w = (x1 - x0) / SIZE;
    assign cell_h = (y1 - y0) / SIZE;

    // ------------------------------------------------------------
    // Detección de región
    // ------------------------------------------------------------
    logic inside_grid;
    assign inside_grid = (x >= x0 && x < x1 && y >= y0 && y < y1);

    // ------------------------------------------------------------
    // Fila y columna
    // ------------------------------------------------------------
    logic [3:0] row, col;
    assign col = inside_grid ? (x - x0) / cell_w : 4'd0;
    assign row = inside_grid ? (y - y0) / cell_h : 4'd0;

    // Índice 0..99 (7 bits)
    logic [6:0] cell_index;
    assign cell_index = row * SIZE + col;  // 0..99 para SIZE=10

    // ------------------------------------------------------------
    // Líneas del grid
    // ------------------------------------------------------------
    logic is_outer_border;
    logic is_vertical_line;
    logic is_horizontal_line;

    // Borde externo
    assign is_outer_border =
        (x == x0) || (x == (x1 - 1)) ||
        (y == y0) || (y == (y1 - 1));

    // Líneas internas
    assign is_vertical_line =
        inside_grid &&
        (x > x0) && (((x - x0) % cell_w) == 0);

    assign is_horizontal_line =
        inside_grid &&
        (y > y0) && (((y - y0) % cell_h) == 0);

    // ------------------------------------------------------------
    // Lectura de ships/hits/misses
    // ------------------------------------------------------------
    logic has_ship, has_hit, has_miss;

    always_comb begin
        has_ship = 1'b0;
        has_hit  = 1'b0;
        has_miss = 1'b0;

        // Para SIZE=10, cell_index siempre 0..99, así que no hace falta
        // chequear límites, pero lo dejamos por claridad:
        if (cell_index < 7'd100) begin
            has_ship = ships [cell_index];
            has_hit  = hits  [cell_index];
            has_miss = misses[cell_index];
        end
    end

    // ------------------------------------------------------------
    // Señal: ¿estamos en la celda del cursor?
    // ------------------------------------------------------------
    logic is_cursor_cell;
    assign is_cursor_cell =
        cursor_en &&
        inside_grid &&
        (row == cursor_y) &&
        (col == cursor_x);

    // ------------------------------------------------------------
    // RGB Output selection
    // ------------------------------------------------------------
    always_comb begin
        rgb = 12'h000;

        if (!video_on) begin
            rgb = 12'h000;
        end
        else if (inside_grid) begin
            // Borde externo / líneas
            if (is_outer_border || is_vertical_line || is_horizontal_line) begin
                rgb = grid_color;
            end
            // Estado del juego
            else if (has_hit) begin
                rgb = 12'hF00;      // HIT: rojo
            end
            else if (has_miss) begin
                rgb = 12'hFF0;      // MISS: amarillo
            end
            else if (has_ship) begin
                rgb = 12'h0F0;      // SHIP: verde
            end
            // Celda vacía pero con cursor encima
            else if (is_cursor_cell) begin
                rgb = cursor_color;
            end
            // Celda vacía sin cursor
            else begin
                rgb = fill_color;
            end
        end
        else begin
            rgb = 12'h000;
        end
    end

endmodule
