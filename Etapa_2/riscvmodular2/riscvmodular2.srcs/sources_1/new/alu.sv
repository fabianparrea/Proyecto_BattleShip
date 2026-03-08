module alu #(
    parameter N = 32
) (
    input  logic clk,
    input  logic [3:0] ALUctrl,
    input  logic [N-1:0] A,
    input  logic [N-1:0] B,
    output logic [N-1:0] f,
    output logic Zero
);
    // RV32: desplazamiento usa 5 bits
    logic [4:0] shamt;
    assign shamt = B[4:0];

    always_comb begin
        unique case (ALUctrl)
            4'b0000: f = A + B;                      // ADD / ADDI
            4'b0001: f = A - B;                      // SUB
            4'b0010: f = A & B;                      // AND / ANDI
            4'b0011: f = A | B;                      // OR / ORI
            4'b0100: f = A ^ B;                      // XOR / XORI
            4'b0101: f = A << shamt;                 // SLL / SLLI
            4'b0110: f = A >> shamt;                 // SRL / SRLI (lógico)
            4'b0111: f = $signed(A) >>> shamt;       // SRA / SRAI (aritmético)
            4'b1000: f = ($signed(A) < $signed(B)) ? {{N-1{1'b0}},1'b1} : '0; // SLT (signed)
            4'b1001: f = (A < B) ? {{N-1{1'b0}},1'b1} : '0;                   // SLTU (unsigned)
            default: f = '0;
        endcase
        Zero = (f == '0);
    end
endmodule

