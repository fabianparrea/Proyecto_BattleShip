`timescale 1ns / 1ps
module vga_sync (
    input  logic clk,       // 25 MHz pixel clock
    input  logic reset,
    output logic hsync,
    output logic vsync,
    output logic video_on,
    output logic [9:0] x,
    output logic [9:0] y
);

    // VGA 640x480 @ 60Hz timing parameters
    localparam HD = 640;  // horizontal display area
    localparam HF = 16;   // horizontal front porch
    localparam HS = 96;   // horizontal sync pulse
    localparam HB = 48;   // horizontal back porch
    localparam HMAX = HD + HF + HS + HB - 1;

    localparam VD = 480;  // vertical display area
    localparam VF = 10;   // vertical front porch
    localparam VS = 2;    // vertical sync pulse
    localparam VB = 33;   // vertical back porch
    localparam VMAX = VD + VF + VS + VB - 1;

    logic [9:0] h_count, v_count;

    // Horizontal counter
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            h_count <= 0;
        else if (h_count == HMAX)
            h_count <= 0;
        else
            h_count <= h_count + 1;
    end

    // Vertical counter
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            v_count <= 0;
        else if (h_count == HMAX) begin
            if (v_count == VMAX)
                v_count <= 0;
            else
                v_count <= v_count + 1;
        end
    end

    // Sync signals (active low)
    assign hsync = ~(h_count >= (HD + HF) && h_count < (HD + HF + HS));
    assign vsync = ~(v_count >= (VD + VF) && v_count < (VD + VF + VS));

    // Video on during visible area
    assign video_on = (h_count < HD) && (v_count < VD);

    // Current pixel coordinates
    assign x = h_count;
    assign y = v_count;

endmodule

