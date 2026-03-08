`timescale 1ns/1ps
module periph_mando (
  input  logic        clk_core,
  input  logic        reset_core,

  // Accesos desde el bus
  input  logic        we_ctrl,     // write a 0x0001_0000 (control)
  input  logic        we_state,    // write a 0x0001_0004 (normalmente no se usa)
  input  logic [31:0] wdata,

  // Botones físicos (6 botones en la Basys3)
  input  logic [5:0]  btn_raw,

  // Lecturas hacia el core
  output logic [31:0] ctrl_word,   // 0x0001_0000 (bit 0 = pending) ve si se presionó un boton
  output logic [31:0] state_word   // 0x0001_0004 (bits [5:0] = botones) prende los botones en 1 y 0
);

  // ==========================
  //  Debouncers para 6 botones
  // ==========================
  logic [5:0] btn_pulse;   // pulsos limpios (1 ciclo) por botón

  debouncer #(.DIVISOR(160_000)) u_db0 (
    .clk          (clk_core),
    .rst          (reset_core),
    .btn_in       (btn_raw[0]),
    .pulso_salida (btn_pulse[0])
  );

  debouncer #(.DIVISOR(160_000)) u_db1 (
    .clk          (clk_core),
    .rst          (reset_core),
    .btn_in       (btn_raw[1]),
    .pulso_salida (btn_pulse[1])
  );

  debouncer #(.DIVISOR(160_000)) u_db2 (
    .clk          (clk_core),
    .rst          (reset_core),
    .btn_in       (btn_raw[2]),
    .pulso_salida (btn_pulse[2])
  );

  debouncer #(.DIVISOR(160_000)) u_db3 (
    .clk          (clk_core),
    .rst          (reset_core),
    .btn_in       (btn_raw[3]),
    .pulso_salida (btn_pulse[3])
  );

  debouncer #(.DIVISOR(160_000)) u_db4 (
    .clk          (clk_core),
    .rst          (reset_core),
    .btn_in       (btn_raw[4]),
    .pulso_salida (btn_pulse[4])
  );

  debouncer #(.DIVISOR(160_000)) u_db5 (
    .clk          (clk_core),
    .rst          (reset_core),
    .btn_in       (btn_raw[5]),
    .pulso_salida (btn_pulse[5])
  );

  // ==========================
  //  Latch de eventos y pending
  // ==========================
  logic [5:0] btn_latched;  // qué botones se han presionado desde el último clear
  logic       pending;      // al menos un botón se ha presionado

  always_ff @(posedge clk_core or posedge reset_core) begin
    if (reset_core) begin
      btn_latched <= 6'b0;
      pending     <= 1'b0;
    end else begin
      // OR de nuevos eventos
      btn_latched <= btn_latched | btn_pulse;
      pending     <= pending | (|btn_pulse);

      // Escritura en el registro de control: si wdata[0]==1, limpias todo
      if (we_ctrl && wdata[0]) begin
        btn_latched <= 6'b0;
        pending     <= 1'b0;
      end
      // (we_state no se usa; lo ignoramos)
    end
  end

  // ==========================
  //  Palabras leídas por el core
  // ==========================
  always_comb begin
    ctrl_word  = {31'd0, pending};      // bit 0 = pending, resto 0
    state_word = {26'd0, btn_latched};  // bits [5:0] = botones latcheados
  end

endmodule
