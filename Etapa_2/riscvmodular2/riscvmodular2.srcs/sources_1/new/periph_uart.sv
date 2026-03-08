`timescale 1ns/1ps
module periph_uart #(
  parameter int DATA_WIDTH = 32,
  parameter int RAM_WORDS  = 1024           // 1024 palabras de 32 bits = 4 KiB
)(
  input  logic                   clk_core,
  input  logic                   reset_core,

  // Bus de DATOS desde el core
  input  logic                   dmem_we,       // store
  input  logic                   dmem_re,       // load
  input  logic [DATA_WIDTH-1:0]  dmem_addr,     // en BYTES (dirección absoluta)
  input  logic [DATA_WIDTH-1:0]  dmem_wdata,
  output logic [DATA_WIDTH-1:0]  dmem_rdata,

  // I/O UART hacia/desde el mundo exterior
  input  logic                   uart_rx,
  output logic                   uart_tx
);

  // =========================================================
  // Direcciones MMIO UART
  // =========================================================
  localparam logic [31:0] UART_CTRL_ADDR = 32'h0000_0040; // Control/Estado
  localparam logic [31:0] UART_DATA_ADDR = 32'h0000_0044; // Datos (TX/RX)

  wire hit_uart_ctrl = (dmem_addr == UART_CTRL_ADDR);
  wire hit_uart_data = (dmem_addr == UART_DATA_ADDR);
  wire hit_uart      = hit_uart_ctrl | hit_uart_data;

  // =========================================================
  // Mapeo RAM de datos: 0x0000_0000 - 0x0000_0FFF (4 KiB)
  // =========================================================
  localparam logic [31:0] RAM_BASE  = 32'h0000_0000;
  localparam logic [31:0] RAM_LIMIT = RAM_BASE + (RAM_WORDS*4) - 1; // 4 bytes por palabra

  // ¿La dirección cae dentro del rango de RAM?
  wire hit_ram = (dmem_addr >= RAM_BASE) && (dmem_addr <= RAM_LIMIT);

  // Solo accedemos a RAM si es una dirección suya y NO es UART
  wire ram_we = dmem_we & hit_ram & ~hit_uart;
  wire ram_re = dmem_re & hit_ram & ~hit_uart;

  // Dirección relativa a la base de la RAM (para el índice interno)
  wire [31:0] ram_addr_rel = dmem_addr - RAM_BASE;

  // =========================================================
  // Instancia RAM (IP de datos)
  // =========================================================
  logic [DATA_WIDTH-1:0] ram_rdata;

  dataMem_ip #(
    .DATA_WIDTH(DATA_WIDTH),
    .SIZE      (RAM_WORDS)
  ) u_dmem (
    .clk     (clk_core),
    .MemWrite(ram_we),
    .MemRead (ram_re),
    .addr    (ram_addr_rel),   // dirección RELATIVA a RAM_BASE
    .w_data  (dmem_wdata),
    .r_data  (ram_rdata)
  );

  // =========================================================
  // Instancia UART (IP)
  // =========================================================
  logic        uart_wr_i;
  logic        uart_reg_sel_i;
  logic [31:0] uart_entrada_i;
  logic [31:0] uart_salida_o;

  // Pulso de escritura hacia el UART
  assign uart_wr_i      = dmem_we & hit_uart;
  assign uart_reg_sel_i = hit_uart_data;  // 0: CTRL, 1: DATA
  assign uart_entrada_i = dmem_wdata;

  uart_top_integrado u_uart (
    .clk_in    (clk_core),
    .rst       (reset_core),
    .wr_i      (uart_wr_i),
    .reg_sel_i (uart_reg_sel_i),
    .entrada_i (uart_entrada_i),
    .salida_o  (uart_salida_o),
    .rx        (uart_rx),
    .tx        (uart_tx)
  );

  // =========================================================
  // Lectura global del bus de datos
  // =========================================================
  always_comb begin
    if (dmem_re) begin
      if (hit_uart)
        dmem_rdata = uart_salida_o;
      else if (hit_ram)
        dmem_rdata = ram_rdata;
      else
        dmem_rdata = '0;   // lectura fuera de rango -> 0
    end else begin
      dmem_rdata = '0;
    end
  end

endmodule
