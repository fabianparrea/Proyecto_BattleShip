module debouncer #(
    parameter DIVISOR = 160_000 // Ajusta la ventana de tiempo del filtro
)(
    input  logic clk,        // Reloj r?pido (sistema)
    input  logic rst,        // Reset activo en 0
    input  logic btn_in,     // Se?al ruidosa del bot?n
    output logic pulso_salida // Pulso limpio de 1 ciclo en clk
  
);

    
     
    logic q1_slow;
    logic q2_slow;
     //--- Se?al interna: enable lento ---
    logic en_slow;
    clock_divider #(.DIVISOR(DIVISOR)) u_div (
        .clk     (clk),
        .rst     (rst),
        .clk_out_en (en_slow)
    );
    
    
    // --- Flip-flops en clk_slow (filtro) ---
    
 
    always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        q1_slow <= 0;
        q2_slow <= 0;
    end else if (en_slow) begin   // solo actualiza si en_slow == 1
        q1_slow <= btn_in;
        q2_slow <= q1_slow;
    end
    // si en_slow == 0, q1_slow y q2_slow mantienen su valor
end


    // --- Pulso en dominio lento ---
    logic pulso_lento;
    assign pulso_lento = q1_slow & ~q2_slow;

    // --- Sincronizaci?n al clk r?pido ---
    logic sync1, sync2;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            sync1 <= 0;
            sync2 <= 0;
        end else begin
            sync1 <= pulso_lento;
            sync2 <= sync1;
        end
    end

    // Pulso limpio en clk r?pido
    assign pulso_salida = sync1 & ~sync2;
    
endmodule


