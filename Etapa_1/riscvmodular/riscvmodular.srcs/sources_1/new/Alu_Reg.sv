module Alu_Reg #(
    parameter ADDR_WIDTH = 5, // Address width for the register file
    parameter DATA_WIDTH = 32 // Define DATA_WIDTH to resolve the binding issue
) (
    input  logic clk,
    input  logic [ADDR_WIDTH-1:0] read_reg1,       // Read register 1
    input  logic [ADDR_WIDTH-1:0] read_reg2,       // Read register 2
    input  logic RegWrite,                         // Write enable signal 
    input  logic [ADDR_WIDTH-1:0] write_reg,       // Write register
    input  logic [DATA_WIDTH-1:0] write_data,      // Write data
    input  logic [3:0] AluCtrl,                    // ALU control signal
    output wire  [DATA_WIDTH-1:0] result,          // ALU result
    output wire  zeroFlag                          // Zero flag output
);

    // Internal signals
    wire [DATA_WIDTH-1:0] read_data1;      // Read data 1
    wire [DATA_WIDTH-1:0] read_data2;      // Read data 2
    
    alu #(.N(DATA_WIDTH)) alu_uut (
        .clk(clk),
        .A(read_data1),
        .B(read_data2),
        .ALUctrl(AluCtrl),
        .f(result),
        .Zero(zeroFlag)
    );

    register #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) reg_uut (
        .clk(clk),
        .addr_a(read_reg1),
        .addr_b(read_reg2),
        .data_out_a(read_data1),
        .data_out_b(read_data2),
        .write_en(RegWrite),
        .write_addr(write_reg),
        .write_data(write_data)
    );
       
endmodule
