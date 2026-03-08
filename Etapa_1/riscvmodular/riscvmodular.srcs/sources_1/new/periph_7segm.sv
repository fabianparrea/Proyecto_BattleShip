`timescale 1ns/1ps
module periph_7segm (
  input  logic        clk_core,
  input  logic        reset_core,

  // Escrituras desde el bus
  input  logic        we_digit0,  // write dígito 0 (derecha)
  input  logic        we_digit1,  // write dígito 1
  input  logic [31:0] wdata,      // dato del core (usamos [3:0])

  // Hacia el display físico
  output logic [6:0]  seg,        // segmentos a..g (activos en bajo)
  output logic [3:0]  an          // anodos (activos en bajo)
);

  // Registros que guardan el valor hexadecimal de cada dígito
  logic [3:0] digit0;
  logic [3:0] digit1;

  // Escritura desde el bus
  always_ff @(posedge clk_core or posedge reset_core) begin
    if (reset_core) begin
      digit0 <= 4'h0;
      digit1 <= 4'h0;
    end else begin
      if (we_digit0) digit0 <= wdata[3:0];
      if (we_digit1) digit1 <= wdata[3:0];
    end
  end

  // Divisor de frecuencia para el multiplexado
  logic [15:0] refresh_cnt;

  always_ff @(posedge clk_core or posedge reset_core) begin
    if (reset_core)
      refresh_cnt <= 16'd0;
    else
      refresh_cnt <= refresh_cnt + 16'd1;
  end

  // Usamos un bit del contador para seleccionar el dígito
  wire sel_digit = refresh_cnt[15];  // ~244 Hz si clk_core ~16 MHz

  // Conversor HEX -> 7 segmentos (activos en bajo)
  function automatic logic [6:0] hex_to_segs (input logic [3:0] nib);
    unique case (nib)
      4'h0: hex_to_segs = 7'b1000000; // 0
      4'h1: hex_to_segs = 7'b1111001; // 1
      4'h2: hex_to_segs = 7'b0100100; // 2
      4'h3: hex_to_segs = 7'b0110000; // 3
      4'h4: hex_to_segs = 7'b0011001; // 4
      4'h5: hex_to_segs = 7'b0010010; // 5
      4'h6: hex_to_segs = 7'b0000010; // 6
      4'h7: hex_to_segs = 7'b1111000; // 7
      4'h8: hex_to_segs = 7'b0000000; // 8
      4'h9: hex_to_segs = 7'b0010000; // 9
      4'hA: hex_to_segs = 7'b0001000; // A
      4'hB: hex_to_segs = 7'b0000011; // b
      4'hC: hex_to_segs = 7'b1000110; // C
      4'hD: hex_to_segs = 7'b0100001; // d
      4'hE: hex_to_segs = 7'b0000110; // E
      4'hF: hex_to_segs = 7'b0001110; // F
      default: hex_to_segs = 7'b1111111; // todo apagado
    endcase
  endfunction

  // Multiplexado de los dos dígitos (sólo AN0 y AN1, AN2 y AN3 apagados)
  always_comb begin
    // Por defecto, todos apagados (activos en bajo)
    an  = 4'b1111;
    seg = 7'b1111111;

    if (!sel_digit) begin
      // DÍGITO 0 (derecha) -> AN0
      an[0] = 1'b0;             // encender AN0
      seg   = hex_to_segs(digit0);
    end else begin
      // DÍGITO 1 -> AN1
      an[1] = 1'b0;             // encender AN1
      seg   = hex_to_segs(digit1);
    end
  end

endmodule
