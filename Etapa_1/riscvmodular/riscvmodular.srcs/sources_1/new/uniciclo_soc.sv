// uniciclo_soc.sv  (TOP con BUS, UART, LEDs, 7 segmentos y mando)
module uniciclo_soc #(
  parameter ADDR_WIDTH = 5,
  parameter DATA_WIDTH = 32
)(
  // Reloj base del board (100 MHz típico en Basys3)
  input  logic CLK,

  // Reset del core (activo alto, btnC)
  input  logic reset_core,

  // Para el banco de registros (switch view)
  input  logic view,

  // UART físico (hacia la placa / USB)
  input  logic uart_rx,
  output logic uart_tx,

  // LEDs físicos de la Basys3
  output logic [15:0] led,

  // Display de 7 segmentos (Basys3)
  output logic [6:0]  seg,
  output logic [3:0]  an,

  // Botones del mando (6 push buttons externos o internos)
  input  logic [5:0]  mando_btn,

  // ======== Debug ORIGINAL del core ========
  output logic [7:0]  debug_pc,
  output logic        active_flag
);

  // ===== Clocking Wizard: 100 MHz -> clk_core (ej. 16 MHz) =====
  logic clk_core;
  clk_wiz_0 u_clk (
    .clk_out1 (clk_core),
    .reset    (reset_core),
    .clk_in1  (CLK)
  );

  // ===== Bus INSTRUCCIONES (ROM) =====
  logic [31:0] imem_addr;
  logic [31:0] imem_rdata;

  // ===== Bus DATOS (entre core y periph_bus) =====
  logic        dmem_we, dmem_re;
  logic [31:0] dmem_addr, dmem_wdata, dmem_rdata;

  logic [31:0] debug_instr;  // sólo interno

  // ===== Core (sin memorias) =====
  uniciclo #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) core (
    .clk_core   (clk_core),
    .reset_core (reset_core),
    .view       (view),

    .imem_addr  (imem_addr),
    .imem_rdata (imem_rdata),

    .dmem_we    (dmem_we),
    .dmem_re    (dmem_re),
    .dmem_addr  (dmem_addr),
    .dmem_wdata (dmem_wdata),
    .dmem_rdata (dmem_rdata),

    .debug_pc   (debug_pc),
    .debug_instr(debug_instr),
    .active_flag(active_flag)
  );

  // ===== ROM de instrucciones (IP externa) =====
  instruction_rom_ip #(
    .WORDS(2048)
  ) u_irom (
    .pc_bytes   (imem_addr),
    .instruction(imem_rdata)
  );

  // ===== BUS de datos: RAM + UART + LEDs + 7seg + mando =====
  periph_bus #(
    .DATA_WIDTH(DATA_WIDTH),
    .RAM_WORDS (1024)
  ) u_dbus (
    .clk_core   (clk_core),
    .reset_core (reset_core),

    .dmem_we    (dmem_we),
    .dmem_re    (dmem_re),
    .dmem_addr  (dmem_addr),
    .dmem_wdata (dmem_wdata),
    .dmem_rdata (dmem_rdata),

    .uart_rx    (uart_rx),
    .uart_tx    (uart_tx),

    .led        (led),
    .seg        (seg),
    .an         (an),

    .mando_btn  (mando_btn)
  );

endmodule

