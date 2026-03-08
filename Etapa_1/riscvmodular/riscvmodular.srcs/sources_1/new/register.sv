module register #(
    parameter DATA_WIDTH = 32,  // Width of each register
    parameter ADDR_WIDTH = 5    // 5 bits to address 32 registers (2^5 = 32)
)(
    input  logic                      clk,         // Clock input
    input  logic [ADDR_WIDTH-1:0]     addr_a,      // read register 1
    input  logic [ADDR_WIDTH-1:0]     addr_b,      // read register 2
    output logic [DATA_WIDTH-1:0]     data_out_a,  // read data 1
    output logic [DATA_WIDTH-1:0]     data_out_b,  // read data 2
    
    input  logic                      view,        // For debugging purposes
    input  logic                      write_en,
    input  logic [ADDR_WIDTH-1:0]     write_addr,
    input  logic [DATA_WIDTH-1:0]     write_data
);

    // Array de 32 registros
    logic [DATA_WIDTH-1:0] registers [0:(2**ADDR_WIDTH)-1];

    // Inicialización
    initial begin
        for (int i = 0; i < 2**ADDR_WIDTH; i++) begin
            registers[i] = '0;
        end
        registers[0] = '0; // x0 siempre cero
    end

    // Lecturas combinacionales
    assign data_out_a = registers[addr_a];
    assign data_out_b = registers[addr_b];

    // *** FIX CLAVE: escribir en el flanco NEGATIVO ***
    // Evita que el update de PC/instruction del posedge cambie write_addr
    always_ff @(negedge clk) begin
        if (write_en && write_addr != 5'd0) begin
            registers[write_addr] <= write_data;
        end
    end

endmodule
