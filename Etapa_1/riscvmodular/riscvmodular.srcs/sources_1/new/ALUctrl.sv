module ALUctrl(
    input  logic [1:0] ALUOp,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic [3:0] ALUctrl
);
    always_comb begin
        unique case (ALUOp)
            2'b00: ALUctrl = 4'b0000; // loads/stores -> ADD
            2'b01: ALUctrl = 4'b0001; // branches -> SUB (comparaciones)
            2'b10: begin              // R-type
                unique case (funct3)
                    3'b000: ALUctrl = (funct7 == 7'b0100000) ? 4'b0001 : 4'b0000; // SUB : ADD
                    3'b001: ALUctrl = 4'b0101; // SLL
                    3'b010: ALUctrl = 4'b1000; // SLT (signed)
                    3'b011: ALUctrl = 4'b1001; // SLTU (unsigned)
                    3'b100: ALUctrl = 4'b0100; // XOR
                    3'b101: ALUctrl = (funct7 == 7'b0100000) ? 4'b0111 : 4'b0110; // SRA : SRL
                    3'b110: ALUctrl = 4'b0011; // OR
                    3'b111: ALUctrl = 4'b0010; // AND
                    default: ALUctrl = 4'b1111;
                endcase
            end
            default: ALUctrl = 4'b0000; // por defecto ADD
        endcase
    end
endmodule


