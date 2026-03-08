`timescale 1ns / 1ps

module CONF(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,

    // New input: already placed ships
    input  logic [31:0] player_ships,

    input  logic        accept,       // button to advance ship selection

    output logic [11:0] rgb
);

    // ============================================================
    // FSM - ship selection order
    // ============================================================
    typedef enum logic [2:0] {
        S5, S4, S3A, S3B, S2, DONE
    } state_t;

    state_t state, next;

    // ============================================================
    // Registers
    // ============================================================
    logic [2:0] ship_size;

    // ============================================================
    // FSM: State register
    // ============================================================
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            state <= S5;
        else
            state <= next;
    end

    // ============================================================
    // FSM: Next state logic
    // ============================================================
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

    // ============================================================
    // Output ship size
    // ============================================================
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
    // Graphics
    // ============================================================

    logic [11:0] grid1_rgb, grid2_rgb, text_rgb;

    // Title text
    text #(
        .TEXT_LEN(18),
        .MESSAGE({"C","O","L","O","Q","U","E"," ","S","U","S"," ","P","I","E","Z","A","S"}),
        .X_POS(20),
        .Y_POS(40),
        .COLOR(12'hFFF),
        .BG_COLOR(12'h47D)
    ) title (
        .clk(clk),
        .reset(reset),
        .x(x),
        .y(y),
        .video_on(video_on),
        .rgb(text_rgb)
    );


    // ============================================================
    // TOP GRID - player's current ships
    // ============================================================
    grid #(.SIZE(10)) player_grid (
        .clk(clk),
        .reset(reset),
        .x(x),
        .y(y),
        .video_on(video_on),

        .ships(player_ships),
        .hits(0),
        .misses(0),

        .x0(60), .y0(80),
        .x1(320), .y1(340),

        .grid_color(12'h001),    // GREEN GRID
        .fill_color(12'h47D),    // DARK BLUE
        .rgb(grid1_rgb)
    );

    // ============================================================
    // PREVIEW GRID - only shows the ship size
    // ============================================================

    logic [31:0] preview_ships;

    always_comb begin
        preview_ships = 0;

        if (ship_size != 0) begin
            for (int i = 0; i < ship_size; i++)
                preview_ships[i] = 1'b1;
        end
    end

    // Use same background color for lines + fill
    localparam logic [11:0] PREVIEW_BG = 12'h47D;

    grid #(.SIZE(10)) preview_grid (
        .clk(clk),
        .reset(reset),
        .x(x),
        .y(y),
        .video_on(video_on),

        .ships(preview_ships),
        .hits(0),
        .misses(0),

        .x0(360), .y0(80),
        .x1(620), .y1(340),

        .grid_color(PREVIEW_BG),  // background color (no visible grid)
        .fill_color(PREVIEW_BG),  // background color
        .rgb(grid2_rgb)
    );

    // ============================================================
    // RGB MUX PRIORITY
    // ============================================================
    always_comb begin
        rgb = 12'h000;

        if (video_on) begin
            if      (text_rgb  != 12'h000) rgb = text_rgb;
            else if (grid1_rgb != 12'h000) rgb = grid1_rgb; // player's ships
            else if (grid2_rgb != 12'h000) rgb = grid2_rgb; // preview ship
            else                           rgb = 12'h47D;   // background
        end
    end

endmodule
