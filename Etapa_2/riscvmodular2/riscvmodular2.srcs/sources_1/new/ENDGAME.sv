module ENDGAME(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,
    input  logic        winner,
    output logic [11:0] rgb
);

    localparam int COLOR_TEXT = 12'hFFF;
    localparam int BG_COLOR   = 12'h47D;

    localparam int WIN_LEN = 15;
    localparam int WIN_W   = WIN_LEN * 8;
    localparam int WIN_X   = (640 - WIN_W) / 2;
    localparam int WIN_Y   = 150;

    localparam int PRESS_LEN = 33;
    localparam int PRESS_W   = PRESS_LEN * 8;
    localparam int PRESS_X   = (640 - PRESS_W) / 2;
    localparam int PRESS_Y   = 240;

    logic [11:0] text_rgb_p1;
    logic [11:0] text_rgb_p2;
    logic [11:0] text_rgb_press;

    // "GANA JUGADOR 1" con fondo transparente
    text #(
        .TEXT_LEN(WIN_LEN),
        .MESSAGE({
            "G","A","N","A"," ",
            "J","U","G","A","D","O","R"," ","1"
        }),
        .X_POS(WIN_X),
        .Y_POS(WIN_Y),
        .COLOR(COLOR_TEXT),
        .BG_COLOR(12'h000)   // <<-- transparente
    ) text_p1 (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .rgb      (text_rgb_p1)
    );

    // "GANA JUGADOR 2" con fondo transparente
    text #(
        .TEXT_LEN(WIN_LEN),
        .MESSAGE({
            "G","A","N","A"," ",
            "J","U","G","A","D","O","R"," ","2"
        }),
        .X_POS(WIN_X),
        .Y_POS(WIN_Y),
        .COLOR(COLOR_TEXT),
        .BG_COLOR(12'h000)
    ) text_p2 (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .rgb      (text_rgb_p2)
    );

    // PRESS BUTTON (ya estaba con BG_COLOR por defecto = 0)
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
        .COLOR(COLOR_TEXT),
        .BG_COLOR(12'h000)
    ) press_text (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .rgb      (text_rgb_press)
    );

    // Merge final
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