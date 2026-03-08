`timescale 1ns/1ps
module uart_top_integrado (
  input  logic        clk_in,
  input  logic        rst,           // activo alto
  input  logic        wr_i,
  input  logic        reg_sel_i,     // 0=CONTROL, 1=DATO
  input  logic [31:0] entrada_i,     
  output logic [31:0] salida_o,
  input  logic        rx,
  output logic        tx
);

  // ====================================================
  // RESET INTERNO DEL UART (simple)
  // ====================================================
  logic srst;
  assign srst = rst;

  // --------- FIFO TX ---------
  logic        tx_wr_en, tx_rd_en;
  logic [7:0]  tx_din, tx_dout;
  logic        tx_full, tx_empty;
  logic [8:0]  tx_count;

  fifo_generator_0 u_fifo_tx (
    .clk        (clk_in),
    .srst       (srst),
    .din        (tx_din),
    .wr_en      (tx_wr_en),
    .rd_en      (tx_rd_en),
    .dout       (tx_dout),
    .full       (tx_full),
    .empty      (tx_empty),
    .data_count (tx_count)
  );

  // --------- FIFO RX ---------
  logic        rx_wr_en, rx_rd_en;
  logic [7:0]  rx_din, rx_dout;
  logic        rx_full, rx_empty;
  logic [8:0]  rx_count;

  fifo_generator_0 u_fifo_rx (
    .clk        (clk_in),
    .srst       (srst),
    .din        (rx_din),
    .wr_en      (rx_wr_en),
    .rd_en      (rx_rd_en),
    .dout       (rx_dout),
    .full       (rx_full),
    .empty      (rx_empty),
    .data_count (rx_count)
  );

  // --------- Registros de control/status ---------
  logic [7:0] dato_rd_latch;
  logic       enviar_cmd, leer_cmd;

  uart_ctrl_reg #(
    .ENVIAR_BIT(0), .LEER_BIT(1), .FTXF_BIT(2), .RXAV_BIT(3),
    .RXMSB(17), .RXLSB(9), .TXMSB(29), .TXLSB(21)
  ) u_regs (
    .clk          (clk_in),
    .rst          (srst),
    .wr_i         (wr_i),
    .reg_sel_i    (reg_sel_i),
    .entrada_i    (entrada_i),
    .salida_o     (salida_o),
    .tx_count     (tx_count),
    .rx_count     (rx_count),
    .ftxf         (tx_full),
    .rxav         (~rx_empty),
    .tx_data_wr   (tx_wr_en),
    .tx_data_in   (tx_din),
    .dato_rd_latch(dato_rd_latch),
    .enviar_cmd   (enviar_cmd),
    .leer_cmd     (leer_cmd)
  );

  // --------- UART VHDL ---------
  logic       tx_rdy, rx_data_rdy;
  logic [7:0] uart_rx_data;
  logic [7:0] tx_data_hold;
  logic       tx_start_pulse;

  UART u_uart (
    .clk           (clk_in),
    .reset         (srst),
    .tx_start      (tx_start_pulse),
    .data_in       (tx_data_hold),
    .rx            (rx),
    .tx_rdy        (tx_rdy),
    .rx_data_rdy   (rx_data_rdy),
    .data_out      (uart_rx_data),
    .tx            (tx),
    .pulse_detected()
  );

  // --------- TX: drenar FIFO esperando tx_rdy + GAP ----------

  typedef enum logic [2:0] {T_IDLE, T_POP, T_LATCH, T_START, T_GAPWAIT} txst_t;
  txst_t       txst;
  logic        enviar_latch;
  logic        tx_busy;
  logic [15:0] tx_time_cnt;
  logic [15:0] gap_cnt;

  localparam int BYTE_TIMEOUT_CYCLES = 16'd10000; // ~informativo
  localparam int GAP_CYCLES         = 16'd160;   // ~1 bit @115200 con clk ~16 MHz

  always_ff @(posedge clk_in) begin
    if (srst) begin
      tx_rd_en        <= 1'b0;
      tx_start_pulse  <= 1'b0;
      tx_data_hold    <= 8'h00;
      enviar_latch    <= 1'b0;
      txst            <= T_IDLE;
      tx_busy         <= 1'b0;
      tx_time_cnt     <= '0;
      gap_cnt         <= '0;
    end else begin
      tx_rd_en        <= 1'b0;
      tx_start_pulse  <= 1'b0;

      if (enviar_cmd)               enviar_latch <= 1'b1;
      if (enviar_latch && tx_empty) enviar_latch <= 1'b0;

      if (!tx_busy) tx_time_cnt <= '0;
      else          tx_time_cnt <= tx_time_cnt + 16'd1;

      if (tx_rdy) begin
        tx_busy     <= 1'b0;
        tx_time_cnt <= '0;
        gap_cnt     <= GAP_CYCLES;
      end

      if (gap_cnt != 16'd0) gap_cnt <= gap_cnt - 16'd1;

      // FSM TX
      unique case (txst)
        T_IDLE:  if (enviar_latch && !tx_empty && !tx_busy && (gap_cnt==16'd0)) begin
                   tx_rd_en <= 1'b1;
                   txst     <= T_POP;
                 end
        T_POP:   txst <= T_LATCH;
        T_LATCH: begin
                   tx_data_hold <= tx_dout;
                   txst         <= T_START;
                 end
        T_START: begin
                   tx_start_pulse <= 1'b1;
                   tx_busy        <= 1'b1;
                   txst           <= T_GAPWAIT;
                 end
        T_GAPWAIT: txst <= T_IDLE;
        default:   txst <= T_IDLE;
      endcase
    end
  end

  // --------- RX: push a FIFO ---------
  assign rx_wr_en = rx_data_rdy && !rx_full;
  assign rx_din   = uart_rx_data;

  // --------- Leer: pop RX -> dato_rd_latch ---------
  typedef enum logic [1:0] {L_IDLE, L_POP, L_WAIT, L_LATCH} lstate_t;
  lstate_t lstate;

  always_ff @(posedge clk_in) begin
    if (srst) begin
      rx_rd_en      <= 1'b0;
      dato_rd_latch <= 8'h00;
      lstate        <= L_IDLE;
    end else begin
      rx_rd_en <= 1'b0;
      unique case (lstate)
        L_IDLE: begin
          if (leer_cmd && !rx_empty) begin
            rx_rd_en <= 1'b1;
            lstate   <= L_POP;
          end
        end
        L_POP:   lstate <= L_WAIT;
        L_WAIT: begin
          dato_rd_latch <= rx_dout;
          lstate        <= L_LATCH;
        end
        L_LATCH: lstate <= L_IDLE;
      endcase
    end
  end

endmodule


