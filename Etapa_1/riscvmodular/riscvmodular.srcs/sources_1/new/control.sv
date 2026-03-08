module control (
    input logic [31:0] instruction,
    output logic Jump,
    output logic Branch,
    output logic MemRead,
    output logic MemtoReg,
    output logic [1:0] ALUOp,
    output logic MemWrite,
    output logic ALUSrc,
    output logic RegWrite
);
    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;


// ALUOp = 00  ADD for loads and stores, 
// ALUOp = 01  SUB and test if zero for branches
// ALUOp = 10  for R-type instructions, look at funct7 and funct3
// ALUOp = 11  ADD for everything else

    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    always_comb begin
        
        Jump = 0;
        Branch = 0;
        MemRead = 0;
        MemtoReg = 0;
        ALUOp = 2'b00;
        MemWrite = 0;
        ALUSrc = 0;
        RegWrite = 0;


        case (opcode)
            7'b0110011: begin // R-type
            // R-type has multiple instructions, so funct7 is needed to determine what operation does the 
            // ALU has to perform
            // sll, srl, sra, add, sub, xor, or, and, slt, sltu
                
                Jump = 0;
                Branch = 0;
                MemRead = 0;
                MemtoReg = 0;
                ALUOp = 2'b10;
                MemWrite = 0;
                ALUSrc = 0;
                RegWrite = 1;
            end
            7'b0010011: begin // I-type NOT MEMORY
                
                // addi, slti, xori, ori, andi, slli, srli, srai
        
                Jump = 0;
                Branch = 0;
                MemRead = 0;
                MemtoReg = 0;
                ALUOp = 2'b10;
                MemWrite = 0;
                ALUSrc = 1;
                RegWrite = 1;

            end
            7'b0000011: begin // I-type MEMORY
                
                // lw
                Jump = 0;
                Branch = 0;
                MemRead = 1;
                MemtoReg = 1;
                ALUOp = 2'b00;
                MemWrite = 0;
                ALUSrc = 1;
                RegWrite = 1;
                
            end
            7'b0100011: begin //S-type 
            
            //sw
                Jump = 0;
                Branch = 0;
                MemRead = 0;
                MemtoReg = 0;
                ALUOp = 2'b00;
                MemWrite = 1;
                ALUSrc = 1;
                RegWrite = 0;

            end

            7'b1100011: begin // B-type 
            
            // beq, bne, blt, bge
                Jump = 0;
                Branch = 1;
                MemRead = 0;
                MemtoReg = 0;
                ALUOp = 2'b01;
                MemWrite = 0;
                ALUSrc = 0;
                RegWrite = 0;
            end
            7'b1101111: begin // J-type 
            
                Jump = 1;
                Branch = 0;
                MemRead = 0;
                MemtoReg = 0;
                ALUOp = 2'b11;
                MemWrite = 0;
                ALUSrc = 1;
                RegWrite = 1;
            end
            7'b1100111: begin // I-type
            
                Jump = 0;
                Branch = 0;
                MemRead = 0;
                MemtoReg = 0;
                ALUOp = 2'b11;
                MemWrite = 0;
                ALUSrc = 1;
                RegWrite = 1;
            end
            default: begin
                Jump = 0;
                Branch = 0;
                MemRead = 0;
                MemtoReg = 0;
                ALUOp = 2'b00;
                MemWrite = 0;
                ALUSrc = 0;
                RegWrite = 0;
            end
        endcase

        
    end

endmodule