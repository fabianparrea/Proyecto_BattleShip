`timescale 1ns/1ps

module tb_uniciclo_soc;

  // =========================================================
  // Parámetros de reloj
  // =========================================================
  localparam real CLK100MHZ_PERIOD_NS = 10.0;  // 100 MHz -> 10 ns

  // =========================================================
  // Señales hacia/desde el DUT
  // =========================================================
  logic CLK100MHZ;
  logic reset_core;
  logic view;
  logic uart_rx;

  wire uart_tx;
  wire [7:0]  debug_pc;
  wire [31:0] debug_instr;
  wire        active_flag;

  // =========================================================
  // Instancia del DUT (uniciclo_soc)
  // =========================================================
  uniciclo_soc #(
    .ADDR_WIDTH(5),
    .DATA_WIDTH(32)
  ) dut (
    .CLK100MHZ  (CLK100MHZ),
    .reset_core (reset_core),
    .view       (view),
    .uart_rx    (uart_rx),
    .uart_tx    (uart_tx),
    .debug_pc   (debug_pc),
    .debug_instr(debug_instr),
    .active_flag(active_flag)
  );

  // =========================================================
  // Generador de reloj 100 MHz
  // =========================================================
  initial begin
    CLK100MHZ = 1'b0;
    forever #(CLK100MHZ_PERIOD_NS/2.0) CLK100MHZ = ~CLK100MHZ;
  end

  // =========================================================
  // Estímulos: reset, señales fijas, tiempo de simulación
  // =========================================================
  initial begin
    $display("==============================================");
    $display("[TB] Inicio de simulación (POST-IMPLEMENTACIÓN)");
    $display("==============================================");

    view       = 1'b0;   // según como lo uses tú
    uart_rx    = 1'b1;   // línea UART en reposo (idle = '1')
    reset_core = 1'b1;

    // Mantener reset alto 10 us
    #(10_000);  // 10 us
    $display("[%0t] [TB] Reset desactivado tras 10 us", $time);
    reset_core = 1'b0;

    // Dejar correr suficiente para que el programa mande el "Hello..."
    #(100_000);  // 100 us aprox (ajusta si quieres)
    $display("[%0t] [TB] Fin de la simulación", $time);
    $finish;
  end

  // =========================================================
  // Monitor 1: avance del CORE (PC, instrucción, actividad)
  // =========================================================
  logic [7:0] last_pc;

  initial last_pc = 8'hFF;

  // Usamos el reloj de 100 MHz solo para muestrear
  always @(posedge CLK100MHZ) begin
    if (reset_core) begin
      last_pc <= 8'hFF;
    end else begin
      if (debug_pc != last_pc) begin
        $display("[%0t] [CORE] PC_vis=%0d  instr=0x%08x  active_flag=%0d",
                 $time, debug_pc, debug_instr, active_flag);
        last_pc <= debug_pc;
      end
    end
  end

  // =========================================================
  // Monitor 2: cambios en la línea física uart_tx
  //  (solo para ver que hay actividad en la línea)
  // =========================================================
  always @(uart_tx) begin
    $display("[%0t] [UART_LINE] tx=%b", $time, uart_tx);
  end

endmodule
