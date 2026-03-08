`timescale 1ns/1ps
module periph_bus #(
  parameter int DATA_WIDTH = 32,
  parameter int RAM_WORDS  = 1024
)(
  input  logic                   clk_core,
  input  logic                   reset_core,

  // Bus de DATOS desde el core
  input  logic                   dmem_we,
  input  logic                   dmem_re,
  input  logic [DATA_WIDTH-1:0]  dmem_addr,
  input  logic [DATA_WIDTH-1:0]  dmem_wdata,
  output logic [DATA_WIDTH-1:0]  dmem_rdata,

  // UART físico
  input  logic                   uart_rx,
  output logic                   uart_tx,

  // LEDs y 7 segmentos hacia la Basys3
  output logic [15:0]            led,
  output logic [6:0]             seg,
  output logic [3:0]             an,

  // Botones del "mando" (6 push buttons)
  input  logic [5:0]             mando_btn
);

  // =========================================================
  // Direcciones MMIO
  // =========================================================

  // Mando (control personalizado)
  localparam logic [31:0] MANDO_CTRL_ADDR  = 32'h0001_0000; // Control (pending / clear)
  localparam logic [31:0] MANDO_STATE_ADDR = 32'h0001_0004; // Estado botones

  // LEDs y 7 segmentos
  localparam logic [31:0] LEDS_ADDR        = 32'h0001_0010; // LEDs
  localparam logic [31:0] SEVENSEG0_ADDR   = 32'h0001_0020; // Dígito 0 (derecha)
  localparam logic [31:0] SEVENSEG1_ADDR   = 32'h0001_0024; // Dígito 1

  // Hits de periféricos
  wire hit_mando_ctrl  = (dmem_addr == MANDO_CTRL_ADDR);
  wire hit_mando_state = (dmem_addr == MANDO_STATE_ADDR);
  wire hit_leds        = (dmem_addr == LEDS_ADDR);
  wire hit_seg0        = (dmem_addr == SEVENSEG0_ADDR);
  wire hit_seg1        = (dmem_addr == SEVENSEG1_ADDR);

  // =========================================================
  // Sub-sistema RAM + UART
  // =========================================================
  logic [DATA_WIDTH-1:0] dmem_rdata_uart;

  // Enmascaramos accesos que sean para LEDs, 7seg o mando
  wire we_bus_uart = dmem_we &
                     ~hit_leds &
                     ~hit_seg0 &
                     ~hit_seg1 &
                     ~hit_mando_ctrl &
                     ~hit_mando_state;

  wire re_bus_uart = dmem_re &
                     ~hit_leds &
                     ~hit_seg0 &
                     ~hit_seg1 &
                     ~hit_mando_ctrl &
                     ~hit_mando_state;

  periph_uart #(
    .DATA_WIDTH(DATA_WIDTH),
    .RAM_WORDS (RAM_WORDS)
  ) u_mem_uart (
    .clk_core   (clk_core),
    .reset_core (reset_core),

    .dmem_we    (we_bus_uart),
    .dmem_re    (re_bus_uart),
    .dmem_addr  (dmem_addr),
    .dmem_wdata (dmem_wdata),
    .dmem_rdata (dmem_rdata_uart),

    .uart_rx    (uart_rx),
    .uart_tx    (uart_tx)
  );

  // =========================================================
  // Periférico de LEDs (write-only)
  // =========================================================
  periph_leds u_leds (
    .clk_core   (clk_core),
    .reset_core (reset_core),
    .we         (dmem_we & hit_leds),
    .wdata      (dmem_wdata),
    .leds_out   (led)
  );

  // =========================================================
  // Periférico de 7 segmentos (2 dígitos, write-only)
  // =========================================================
  periph_7segm u_7seg (
    .clk_core   (clk_core),
    .reset_core (reset_core),
    .we_digit0  (dmem_we & hit_seg0),
    .we_digit1  (dmem_we & hit_seg1),
    .wdata      (dmem_wdata),
    .seg        (seg),
    .an         (an)
  );

  // =========================================================
  // Periférico de mando (6 botones con debounce)
  // =========================================================
  logic [31:0] mando_ctrl_word;
  logic [31:0] mando_state_word;

  periph_mando u_mando (
    .clk_core   (clk_core),
    .reset_core (reset_core),

    .we_ctrl    (dmem_we & hit_mando_ctrl),
    .we_state   (dmem_we & hit_mando_state),
    .wdata      (dmem_wdata),

    .btn_raw    (mando_btn),

    .ctrl_word  (mando_ctrl_word),
    .state_word (mando_state_word)
  );

  // =========================================================
  // Lectura global del bus de datos
  // =========================================================
  always_comb begin
    if (dmem_re) begin
      if (hit_mando_ctrl)
        dmem_rdata = mando_ctrl_word;
      else if (hit_mando_state)
        dmem_rdata = mando_state_word;
      else if (hit_leds || hit_seg0 || hit_seg1)
        dmem_rdata = '0;              // periféricos write-only
      else
        dmem_rdata = dmem_rdata_uart; // RAM / UART
    end else begin
      dmem_rdata = '0;
    end
  end

endmodule

