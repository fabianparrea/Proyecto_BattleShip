module periph_timer #(
    parameter int unsigned CLK_FREQ_HZ   = 16_000_000,
    parameter int unsigned TIMEOUT_SECS  = 30
) (
    input  logic        clk,
    input  logic        rst,          // reset síncrono activo en alto

    // Interfaz simple tipo MMIO
    input  logic        bus_we,       // write enable (sw)
    input  logic        bus_re,       // read enable (lw)
    input  logic [1:0]  bus_addr,     // 0 = CTRL/STATUS, 1 = COUNTER
    input  logic [31:0] bus_wdata,
    output logic [31:0] bus_rdata,

    // Opcional: pulso de un ciclo cuando termina
    output logic        timeout_pulse
);

    // ============================================
    // Estados internos
    // ============================================
    logic running;
    logic done;

    // prescaler a 1 Hz
    localparam int unsigned PRESC_WIDTH =
        (CLK_FREQ_HZ <= 1) ? 1 : $clog2(CLK_FREQ_HZ);

    logic [PRESC_WIDTH-1:0] prescaler;

    // contador de segundos
    localparam int unsigned SEC_WIDTH =
        (TIMEOUT_SECS+1 <= 1) ? 1 : $clog2(TIMEOUT_SECS+1);

    logic [SEC_WIDTH-1:0] sec_count;

    // Señal de inicio (strobe)
    logic start_strobe;

    // Detectar escritura al registro de control con bit0 = 1
    assign start_strobe = (bus_we && (bus_addr == 2'b00) && bus_wdata[0]);
    // start_strobe: se pone en 1 SOLO cuando el core hace un write al registro CTRL (addr=0)
//               con el bit 0 del dato en 1 ? arranca el timer.
    // ============================================
    // Lógica secuencial
    // ============================================
    always_ff @(posedge clk) begin
        if (rst) begin
            running        <= 1'b0;
            done           <= 1'b0;
            prescaler      <= '0;
            sec_count      <= '0;
            timeout_pulse  <= 1'b0;
        end else begin
            timeout_pulse <= 1'b0; // por defecto

            // Arranque del timer
            if (start_strobe) begin
                running   <= 1'b1;
                done      <= 1'b0;
                prescaler <= '0;
                sec_count <= '0;
            end

            if (running) begin
                if (prescaler == CLK_FREQ_HZ-1) begin
                    prescaler <= '0;

                    if (sec_count == TIMEOUT_SECS-1) begin
                        sec_count     <= TIMEOUT_SECS; // queda en 30
                        running       <= 1'b0;
                        done          <= 1'b1;
                        timeout_pulse <= 1'b1; // pulso de fin
                    end else begin
                        sec_count <= sec_count + 1'b1;
                    end
                end else begin
                    prescaler <= prescaler + 1'b1;
                end
            end
        end
    end

    // ============================================
    // Lectura de registros (STATUS / COUNTER)
    // ============================================
    always_comb begin
        bus_rdata = 32'h0000_0000;

        if (bus_re) begin
            unique case (bus_addr)
                // CONTROL / STATUS @ 0x0001_0050
                2'b00: begin
                    // bit 0 = DONE, bit 1 = RUNNING
                    bus_rdata[0] = done;
                    bus_rdata[1] = running;
                end

                // COUNTER @ 0x0001_0054 (segundos transcurridos)
                2'b01: begin
                    bus_rdata[SEC_WIDTH-1:0] = sec_count;
                end

                default: bus_rdata = 32'h0000_0000;
            endcase
        end
    end

endmodule
