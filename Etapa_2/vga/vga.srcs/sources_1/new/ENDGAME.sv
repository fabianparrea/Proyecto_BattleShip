`timescale 1ns / 1ps

module ENDGAME(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,
    input  logic        winner,      // 1 = P1 wins, 0 = P2 wins
    output logic [11:0] rgb
);

    //===========================================================
    // TEXT COLOR AND POSITIONS
    //===========================================================
    localparam int COLOR_TEXT = 12'hFFF;     // white
    localparam int BG_COLOR   = 12'h47D;     // background

    // GANA JUGADOR X (centered)
    localparam int WIN_LEN   = 15;
    localparam int WIN_W     = WIN_LEN * 8;
    localparam int WIN_X     = (640 - WIN_W) / 2;   // = 260
    localparam int WIN_Y     = 150;

    // PRESIONE EL BOTON... (centered)
    localparam int PRESS_LEN = 33;
    localparam int PRESS_W   = PRESS_LEN * 8;
    localparam int PRESS_X   = (640 - PRESS_W) / 2; // = 188
    localparam int PRESS_Y   = 240;

    //===========================================================
    // TEXT BLOCKS
    //===========================================================

    logic [11:0] text_rgb_p1;
    logic [11:0] text_rgb_p2;
    logic [11:0] text_rgb_press;

    //-----------------------------------------------------------
    // PLAYER 1 WINS: "GANA JUGADOR 1"
    //-----------------------------------------------------------
    text #(
        .TEXT_LEN(WIN_LEN),
        .MESSAGE({
            "G","A","N","A"," ",
            "J","U","G","A","D","O","R"," ","1"
        }),
        .X_POS(WIN_X),
        .Y_POS(WIN_Y),
        .COLOR(COLOR_TEXT),
        .BG_COLOR(BG_COLOR)
    ) text_p1 (
        .clk(clk),
        .reset(reset),
        .x(x), .y(y),
        .video_on(video_on),
        .rgb(text_rgb_p1)
    );

    //-----------------------------------------------------------
    // PLAYER 2 WINS: "GANA JUGADOR 2"
    //-----------------------------------------------------------
    text #(
        .TEXT_LEN(WIN_LEN),
        .MESSAGE({
            "G","A","N","A"," ",
            "J","U","G","A","D","O","R"," ","2"
        }),
        .X_POS(WIN_X),
        .Y_POS(WIN_Y),
        .COLOR(COLOR_TEXT),
        .BG_COLOR(BG_COLOR)
    ) text_p2 (
        .clk(clk),
        .reset(reset),
        .x(x), .y(y),
        .video_on(video_on),
        .rgb(text_rgb_p2)
    );

    //-----------------------------------------------------------
    // PRESS BUTTON MESSAGE
    //-----------------------------------------------------------
    text #(
        .TEXT_LEN(PRESS_LEN),
        .MESSAGE({
            "P","R","E","S","I","O","N","E"," ",
            "E","L"," ",
            "B","O","T","O","N"," ",
            "D","E"," ",
            "C","O","N","F","I","R","M","A","C","I","O","N"
        }),
        .X_POS(PRESS_X),
        .Y_POS(PRESS_Y),
        .COLOR(COLOR_TEXT)
    ) press_text (
        .clk(clk),
        .reset(reset),
        .x(x), .y(y),
        .video_on(video_on),
        .rgb(text_rgb_press)
    );

    //===========================================================
    // RGB MERGING
    //===========================================================
    always_comb begin
        rgb = BG_COLOR;

        if (video_on) begin
            if (winner && (text_rgb_p1 != 12'h000))
                rgb = text_rgb_p1;
            else if (!winner && (text_rgb_p2 != 12'h000))
                rgb = text_rgb_p2;
            else if (text_rgb_press != 12'h000)
                rgb = text_rgb_press;
        end
    end

endmodule
