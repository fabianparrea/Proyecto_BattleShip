`timescale 1ns/1ps
module dataMem_ip #(
    parameter int DATA_WIDTH = 32,
    parameter int SIZE       = 1024            // palabras de 32-bit
) (
    input  logic                   clk,
    input  logic                   MemWrite,   // SW
    input  logic                   MemRead,    // LW
    input  logic [DATA_WIDTH-1:0]  addr,       // dirección en BYTES (viene de ALU)
    input  logic [DATA_WIDTH-1:0]  w_data,     // dato a escribir (rs2)
    output logic [DATA_WIDTH-1:0]  r_data      // dato leído (a WB)
);

    localparam int ADDR_BITS = $clog2(SIZE);
    wire [ADDR_BITS-1:0] widx = addr[ADDR_BITS+1 : 2];

    // -------- IP (lectura asíncrona por dpo) --------
    wire [31:0] dpo_raw;

    // Evita warnings cuando no hay lectura
    wire [ADDR_BITS-1:0] dpra_idx = MemRead ? widx : '0;

    dist_mem_gen_1 u_dmem (
        .a    (widx),       // write/read index (sync write)
        .d    (w_data),     // dato a escribir
        .dpra (dpra_idx),   // lectura asíncrona (solo válida si MemRead)
        .clk  (clk),
        .we   (MemWrite),
        .dpo  (dpo_raw)
    );

    // -------- Reenvío store->load del ciclo anterior --------
    logic                  prev_we;
    logic [ADDR_BITS-1:0]  prev_waddr;
    logic [31:0]           prev_wdata;

    always_ff @(posedge clk) begin
        prev_we    <= MemWrite;
        prev_waddr <= widx;
        prev_wdata <= w_data;

        if (MemWrite) begin
            $display("[DMEM] SW:  mem[%0d] <= 0x%08x (addr=0x%08x) @t=%0t",
                     widx, w_data, addr, $time);
        end
        if (MemRead) begin
            $display("[DMEM] LW?: mem[%0d] -> 0x%08x (addr=0x%08x) @t=%0t",
                     widx, dpo_raw, addr, $time);
        end
    end

    always_comb begin
        if (MemRead) begin
            if (prev_we && (widx == prev_waddr))
                r_data = prev_wdata;   // bypass inmediato SW?LW
            else
                r_data = dpo_raw;
        end else begin
            r_data = '0;
        end
    end
endmodule
