`timescale 1ns / 1ps

module ship #(
    parameter CELL_SIZE = 26,      // pixels per grid cell
    parameter GRID_X0 = 60,        // top-left corner of grid
    parameter GRID_Y0 = 80
)(
    input  logic [9:0] x, y,
    input  logic video_on,

    // Grid-based positioning
    input  logic [3:0] head_row,   // 0-9
    input  logic [3:0] head_col,   // 0-9
    input  logic [2:0] ship_size,  // 2-5
    input  logic direction,        // 0 = horizontal, 1 = vertical

    output logic [11:0] rgb
);

    // Default: transparent
    always_comb begin
        rgb = 12'h000;

        if (video_on) begin
            // Compute pixel coordinates of the head cell
            static int head_x = GRID_X0 + head_col * CELL_SIZE;
            static int head_y = GRID_Y0 + head_row * CELL_SIZE;

            // Iterate over each ship segment
            for (int i = 0; i < ship_size; i++) begin
                int seg_x_start, seg_y_start;

                if (direction == 1'b0) begin
                    // horizontal ship
                    seg_x_start = head_x + i * CELL_SIZE;
                    seg_y_start = head_y;
                end else begin
                    // vertical ship
                    seg_x_start = head_x;
                    seg_y_start = head_y + i * CELL_SIZE;
                end

                // Check if current pixel is inside this segment
                if (x >= seg_x_start && x < seg_x_start + CELL_SIZE &&
                    y >= seg_y_start && y < seg_y_start + CELL_SIZE) begin
                    if(ship_size == 'b00)begin
                        rgb = 12'h986;  
                    end
                    if(ship_size == 'b01)begin
                        rgb = 12'hA34;  
                    end
                    if(ship_size == 'b10)begin
                        rgb = 12'h6B7;  
                    end
                    if(ship_size == 'b11)begin
                        rgb = 12'hDE8;  
                    end 
                end
            end
        end
    end

endmodule
