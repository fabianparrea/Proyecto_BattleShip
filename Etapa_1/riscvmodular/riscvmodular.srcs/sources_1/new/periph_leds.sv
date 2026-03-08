`timescale 1ns/1ps
module periph_leds (
  input  logic        clk_core,
  input  logic        reset_core,
  input  logic        we,        // escribir LEDs
  input  logic [31:0] wdata,     // dato del core
  output logic [15:0] leds_out   // hacia la Basys3
);

  always_ff @(posedge clk_core or posedge reset_core) begin
    if (reset_core) begin
      leds_out <= 16'h0000;
    end else if (we) begin
      leds_out <= wdata[15:0];   // usamos los 16 bits menos significativos
    end
  end

endmodule
