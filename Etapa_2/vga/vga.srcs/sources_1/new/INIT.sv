`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// INIT Screen - Shows welcome message centered
//////////////////////////////////////////////////////////////////////////////////

module INIT(
    input  logic        clk,
    input  logic        reset,
    input  logic [9:0]  x,
    input  logic [9:0]  y,
    input  logic        video_on,
    output logic [11:0] rgb
);

    //===========================================================
    // MAIN TEXT: "PRESIONE EL BOTON DE CONFIRMACION"
    //===========================================================

    localparam int TEXT_LEN = 33;

    // Centered X and Y
    localparam int TEXT_WIDTH  = TEXT_LEN * 8;     // 8px per character
    localparam int X_CENTER    = (640 - TEXT_WIDTH) / 2; 
    localparam int Y_CENTER    = (480 - 8) / 2;

    logic [11:0] text_rgb;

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
        .BG_COLOR(12'h47D)          // <-- White text
    ) text_inst (
        .clk(clk),
        .reset(reset),
        .x(x),
        .y(y),
        .video_on(video_on),
        .rgb(text_rgb)
    );

    //===========================================================
    // RGB MERGING
    //===========================================================
    always_comb begin
        rgb = 12'h47D;   // background color

        if (video_on) begin
            if (text_rgb != 12'h000)  // text module outputs 000 when inactive
                rgb = text_rgb;
        end
    end

endmodule
