module instruction_rom_ip
#(
    // 8 KiB = 2048 palabras de 32 bits -> 11 bits de dirección
    parameter int WORDS = 2048
)
(
    input  logic [31:0] pc_bytes,        // PC en BYTES (alineado a 4)
    output logic [31:0] instruction      // palabra leída (32-bit)
);
    // Número de bits de dirección para WORDS
    localparam int A_BITS = $clog2(WORDS);

    // Índice de palabra: descarta los 2 LSB (alineación a 4 bytes).
    // Para WORDS=2048 -> A_BITS=11 y tomamos pc_bytes[12:2].
    wire [A_BITS-1:0] a_word = pc_bytes[A_BITS+1 : 2];

    // Puertos de la IP
    wire [31:0] spo;

    // ===== Instancia de la IP de Vivado =====
    // Asegúrate de que tu IP se llame exactamente 'dist_mem_gen_0'
    // y esté configurada en: Data Width=32, Depth=2048, Memory Type=ROM,
    // con 'spo' habilitado y cargada con tu .coe.
    dist_mem_gen_0 u_rom (
        .a   (a_word),   // input  wire [10:0] a   (para 2048 palabras)
        .spo (spo)       // output wire [31:0] spo
    );

    // Lectura combinacional (la IP ya es asíncrona por 'spo')
    assign instruction = spo;

endmodule
