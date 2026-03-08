module uart_ctrl_reg #(
  parameter int ENVIAR_BIT = 0,
  parameter int LEER_BIT   = 1,
  parameter int FTXF_BIT   = 2,
  parameter int RXAV_BIT   = 3,
  parameter int RXMSB      = 17,
  parameter int RXLSB      = 9,
  parameter int TXMSB      = 29,
  parameter int TXLSB      = 21
)(
  input  logic        clk,
  input  logic        rst,

  input  logic        wr_i,       //Push button
  input  logic        reg_sel_i,      // 0=control, 1=dato
  input  logic [31:0] entrada_i,
  output logic [31:0] salida_o,

  // Estado RO desde FIFOs
  input  logic [8:0]  tx_count,
  input  logic [8:0]  rx_count,
  input  logic        ftxf,           // TX full
  input  logic        rxav,           // RX available (!empty)

  // Camino de datos TX (escritura)
  output logic        tx_data_wr,
  output logic [7:0]  tx_data_in,

  // Latch de dato leído desde RX
  input  logic [7:0]  dato_rd_latch,

  // Comandos WC hacia HW
  output logic        enviar_cmd,
  output logic        leer_cmd
);
  // ---------------------
  // WC bits: write-1-to-pulse (autolimpia)
  // ---------------------
  logic enviar_w1, leer_w1;

  always_ff @(posedge clk) begin
    if (rst) begin
      enviar_w1 <= 1'b0;
      leer_w1   <= 1'b0;
    end else begin
      // Disparo 1 ciclo si se escribe 1 en el bit WC con reg_sel=0
      enviar_w1 <= (wr_i && (reg_sel_i==1'b0) && entrada_i[ENVIAR_BIT]);
      leer_w1   <= (wr_i && (reg_sel_i==1'b0) && entrada_i[LEER_BIT]);
    end
  end

  assign enviar_cmd = enviar_w1;
  assign leer_cmd   = leer_w1;

  // ---------------------
  // Registro de datos (RW)
  // ---------------------
  // Escritura a FIFO TX (solo byte 7:0)
  assign tx_data_in = entrada_i[7:0];
  assign tx_data_wr = (wr_i && (reg_sel_i==1'b1) && !ftxf);

  // Lectura del registro de datos devuelve el 'dato_rd_latch'
  logic [31:0] data_read_mux;
  always_comb begin
    data_read_mux = 32'h0;
    data_read_mux[7:0] = dato_rd_latch;
  end

  // ---------------------
  // Mux de lectura de registros
  // ---------------------
  logic [31:0] ctrl_read_mux;
  always_comb begin
    ctrl_read_mux           = 32'h0;
    ctrl_read_mux[ENVIAR_BIT]            = 1'b0;       // WC leído como 0
    ctrl_read_mux[LEER_BIT]              = 1'b0;       // WC leído como 0
    ctrl_read_mux[FTXF_BIT]              = ftxf;       // RO
    ctrl_read_mux[RXAV_BIT]              = rxav;       // RO
    ctrl_read_mux[RXMSB:RXLSB]           = { { (RXMSB-RXLSB+1-9){1'b0} }, rx_count };
    ctrl_read_mux[TXMSB:TXLSB]           = { { (TXMSB-TXLSB+1-9){1'b0} }, tx_count };
  end

  // Lectura global
  always_comb begin
    salida_o = (reg_sel_i==1'b0) ? ctrl_read_mux : data_read_mux;
  end

endmodule

