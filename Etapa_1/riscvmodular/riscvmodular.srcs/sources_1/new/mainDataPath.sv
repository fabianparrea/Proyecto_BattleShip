// ======================= mainDataPath.sv =======================
module mainDataPath #(
    parameter ADDR_WIDTH = 5,
    parameter DATA_WIDTH = 32
) (
    input  logic [DATA_WIDTH-1:0] instruction,
    input  logic                   clk,

    input  logic                   MemRead,
    input  logic                   MemWrite,
    input  logic                   RegWrite,
    input  logic [3:0]             AluCtrl,
    input  logic                   AluSrc,
    input  logic                   MemtoReg,
    input  logic                   view,

    input  logic [ADDR_WIDTH-1:0]  read_reg1,
    input  logic [ADDR_WIDTH-1:0]  read_reg2,
    input  logic [ADDR_WIDTH-1:0]  write_reg,
    output wire                    zeroFlag
);
    wire [DATA_WIDTH-1:0] result;
    wire [DATA_WIDTH-1:0] read_AluSrc;
    wire [DATA_WIDTH-1:0] read_data1;
    wire [DATA_WIDTH-1:0] read_data2;
    wire [DATA_WIDTH-1:0] read_dataMem;
    wire [DATA_WIDTH-1:0] immediate;
    wire [DATA_WIDTH-1:0] write_data;

    assign read_reg1 = instruction[19:15];
    assign read_reg2 = instruction[24:20];
    assign write_reg = instruction[11:7];

    register #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) reg_uut (
        .clk(clk),
        .view(view),
        .addr_a(read_reg1),
        .addr_b(read_reg2),
        .data_out_a(read_data1),
        .data_out_b(read_data2),
        .write_en(RegWrite),
        .write_addr(write_reg),
        .write_data(write_data)
    );

    immGen immGen_uut (
        .instruction(instruction),
        .imm(immediate)
    );

    mux21 #(.N(DATA_WIDTH)) mux_AluSrc (
        .sel(AluSrc),
        .a(read_data2),
        .b(immediate),
        .f(read_AluSrc)
    );

    alu #(.N(DATA_WIDTH)) alu_uut (
        .clk(clk),
        .A(read_data1),
        .B(read_AluSrc),
        .ALUctrl(AluCtrl),
        .f(result),
        .Zero(zeroFlag)
    );

    // ===== RAM por IP =====
    dataMem_ip #(
        .DATA_WIDTH(DATA_WIDTH),
        .SIZE(1024)
    ) mem_uut (
        .clk    (clk),
        .MemWrite(MemWrite),
        .MemRead (MemRead),
        .addr    (result),
        .w_data  (read_data2),
        .r_data  (read_dataMem)
    );

    mux21 #(.N(DATA_WIDTH)) mux_MemtoReg (
        .sel(MemtoReg),
        .a(result),
        .b(read_dataMem),
        .f(write_data)
    );
endmodule
// =============================================================

