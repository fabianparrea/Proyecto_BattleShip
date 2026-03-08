module clock_divider #(
    parameter DIVISOR = 160_000 // Factor de divisi?n (debe ser par para duty 50%)
    // con 10 MHz de clock -----------DIVISOR = 2 -----------clk out = 5 MHz
    // con divisor 20 ---------------------------------------clk out = 10khz
    // con 10 MHz de clock -----------DIVISOR = 10 -----------clk out = 1 MHz
    // con 10 MHz de clock -----------DIVISOR = 100 -----------clk out = 100 kHz
    // con 10 MHz de clock -----------DIVISOR = 1_000_000 -----------clk out ? 5 Hz
)(
    input  logic clk,    // Reloj de entrada
    input  logic rst,    // Reset s?ncrono
    output logic clk_out_en // Reloj dividido
);
    
    logic clk_out;
    
    
    
    
    logic [$clog2(DIVISOR)-1:0] counter;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 0;
            clk_out_en <= 0;
        end else begin
            if (counter == (DIVISOR/2 - 1)) begin
                clk_out_en <= ~clk_out_en; // Invierte salida cada mitad del divisor
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end
    end

endmodule


