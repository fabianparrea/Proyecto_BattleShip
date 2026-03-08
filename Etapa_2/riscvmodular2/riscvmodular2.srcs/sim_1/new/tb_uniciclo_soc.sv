`timescale 1ns/1ps

module tb_uniciclo_soc;

  // =========================================================
  // Parámetros de tiempo (en ns, porque timescale = 1ns)
  // =========================================================
  localparam time T_CLK_NS       = 10;          // 100 MHz
  localparam time RESET_LOCK_NS  = 10_000;      // 10 us
  localparam time WARMUP_NS      = 200_000;     // 200 us de calentamiento
  localparam time PULSO_BTN_NS   = 3_750;       // ~60 ciclos a 16 MHz (~3.75 us)

  // =========================
  // Señales del TOP
  // =========================
  logic CLK;
  logic reset_core;
  logic view;

  logic uart_rx;
  wire  uart_tx;

  wire [15:0] led;
  wire [6:0]  seg;
  wire [3:0]  an;

  logic [5:0] mando_btn;

  wire [7:0]  debug_pc;
  wire        active_flag;

  wire        vga_hsync;
  wire        vga_vsync;
  wire [11:0] vga_rgb;

  // =========================
  // Instancia del DUT
  // =========================
  uniciclo_soc #(
    .ADDR_WIDTH(5),
    .DATA_WIDTH(32)
  ) dut (
    .CLK        (CLK),
    .reset_core (reset_core),
    .view       (view),

    .uart_rx    (uart_rx),
    .uart_tx    (uart_tx),

    .led        (led),
    .seg        (seg),
    .an         (an),

    .mando_btn  (mando_btn),

    .debug_pc   (debug_pc),
    .active_flag(active_flag),

    .vga_hsync  (vga_hsync),
    .vga_vsync  (vga_vsync),
    .vga_rgb    (vga_rgb)
  );

  // =========================
  // Clock 100 MHz del board
  // =========================
  initial CLK = 1'b0;
  always  #(T_CLK_NS/2) CLK = ~CLK;  // periodo 10 ns -> 100 MHz

  // =========================
  // Monitores "ligeros"
  // =========================

  // LEDs: solo mostramos cuando son distintos de 0
  always @(led) begin
    if (led != 16'h0000) begin
      $display("[%0t] [LEDS] nuevo valor = 0x%04h",
               $time, led);
    end
  end

  // UART: detectar comienzo de tramas por la línea uart_tx (top-level)
  logic uart_tx_prev;
  initial uart_tx_prev = 1'b1;  // idle alto

  always @(posedge CLK) begin
    uart_tx_prev <= uart_tx;
    // flanco de bajada = start bit típico
    if (uart_tx_prev == 1'b1 && uart_tx == 1'b0) begin
      $display("[%0t] [UART] Comienza una trama en uart_tx (start bit detectado)",
               $time);
    end
  end

  // =========================
  // Tareas auxiliares
  // =========================

  // Espera "simbólica" a que el display muestre 21.
  // En behavioural ya sabes que funciona; en timing sólo damos un margen.
  task automatic wait_for_7seg_21;
    begin
      $display("[%0t] [TB] Esperando (simbólicamente) a que el 7SEG llegue a 21...",
               $time);
      // Tiempo de espera razonable para que la ROM escriba 21 y el 7seg lo muestre.
      #(100_000); // 100 us aprox
      $display("[%0t] [CHECK] Asumimos que el 7SEG ya alcanzó el valor 21 (timing sim, sin chequeo interno).",
               $time);
    end
  endtask

  // Pulsar un botón del mando durante cierto tiempo (en ns)
  task automatic pulsar_boton(input int idx, input time ancho_ns);
    begin
      // Por claridad, aseguramos que solo un botón está activo
      mando_btn = '0;

      // Un pequeño margen antes del pulso
      @(posedge CLK);

      mando_btn[idx] = 1'b1;
      $display("[%0t] [TB] >>> Pulso mando_btn[%0d] = 1 (duración %0t ns)",
               $time, idx, ancho_ns);
      #(ancho_ns);
      mando_btn[idx] = 1'b0;
      $display("[%0t] [TB] <<< Fin pulso mando_btn[%0d]",
               $time, idx);

      // Unos ciclos para que el core alcance a leer el botón y actualizar LEDs/estado
      repeat (20) @(posedge CLK);
    end
  endtask

  // =========================
  // Secuencia principal
  // =========================
  initial begin
    // Valores iniciales
    reset_core = 1'b1;
    view       = 1'b0;
    uart_rx    = 1'b1;   // línea UART en reposo (idle alta)
    mando_btn  = '0;

    $display("[%0t] [TB] Inicio de simulación", $time);

    // Esperar para simular el lock del clocking wizard
    #(RESET_LOCK_NS);
    reset_core = 1'b0;
    $display("[%0t] [TB] Quitando reset_core tras %0t ns (lock clk_wiz simulado)",
             $time, RESET_LOCK_NS);

    // Fase de calentamiento para que el core empiece a ejecutar desde la ROM
    $display("[%0t] [TB] Fase 1: calentando core durante %0t ns...",
             $time, WARMUP_NS);
    #(WARMUP_NS);

    // 1) Ver que en algún momento (simbólicamente) aparece 21 en el 7 segmentos
    wait_for_7seg_21();

    // 2) Probar todos los botones del mando (asumimos entradas ya "debounceadas")
    $display("[%0t] [TB] Fase 2: probando los 6 botones del mando (uno por uno)...",
             $time);

    pulsar_boton(0, PULSO_BTN_NS);
    pulsar_boton(1, PULSO_BTN_NS);
    pulsar_boton(2, PULSO_BTN_NS);
    pulsar_boton(3, PULSO_BTN_NS);
    pulsar_boton(4, PULSO_BTN_NS);
    pulsar_boton(5, PULSO_BTN_NS);

    // 3) Tiempo extra para que el UART termine de sacar "Hola!"
    $display("[%0t] [TB] Fase 3: dejando tiempo extra para que UART termine de transmitir...",
             $time);
    #(50_000); // 50 us

    $display("[%0t] [TB] Fin de la prueba, llamando a $finish.", $time);
    $finish;
  end

endmodule

