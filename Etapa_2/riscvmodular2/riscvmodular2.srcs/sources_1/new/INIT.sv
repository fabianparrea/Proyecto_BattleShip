module INIT(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,
    output logic [11:0] rgb
);

    localparam int TEXT_LEN   = 33;
    localparam int TEXT_WIDTH = TEXT_LEN * 8;
    localparam int X_CENTER   = (640 - TEXT_WIDTH) / 2; 
    localparam int Y_CENTER   = (480 - 8) / 2;

    logic [11:0] text_rgb;

    // Texto con fondo TRANSPARENTE (BG_COLOR = 0)
    text #(
        .TEXT_LEN(TEXT_LEN),
        .MESSAGE({
            "P","R","E","S","I","O","N","E"," ",
            "E","L"," ",
            "B","O","T","O","N"," ",
            "D","E"," ",
            "C","O","N","F","I","R","M","A","C","I","O","N"
        }),
        .X_POS(X_CENTER),
        .Y_POS(Y_CENTER),
        .COLOR(12'hFFF),
        .BG_COLOR(12'h000)       // <<--- transparente
    ) text_inst (
        .clk      (clk),
        .reset    (reset),
        .x        (x),
        .y        (y),
        .video_on (video_on),
        .rgb      (text_rgb)
    );

    // Fondo fijo 47D, y letras blancas encima
    always_comb begin
        rgb = 12'h47D;   // background

        if (video_on) begin
            if (text_rgb != 12'h000)
                rgb = text_rgb; // solo píxeles de letra
        end
    end

endmodule
