module pc_next(
    input  logic [31:0] pc_current,   // Valor actual de PC
    input  logic [31:0] imm,          // Inmediato (jal, jalr, branch)
    input  logic [31:0] reg_value,    // rs1 para jalr
    input  logic [1:0]  pc_src,       // 00: pc+4, 01: pc+imm (jal/branch), 10: rs1+imm (jalr)
    output logic [31:0] pc_next       // Siguiente PC
);
    always_comb begin
        unique case (pc_src)
            2'b00: pc_next = pc_current + 32'd4;
            2'b01: pc_next = pc_current + imm;                 // jal / branch
            2'b10: pc_next = (reg_value + imm) & ~32'd1;       // jalr (LSB=0)
            default: pc_next = 32'h00000000;
        endcase
    end
endmodule
