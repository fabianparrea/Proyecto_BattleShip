module uniciclo #(
  parameter ADDR_WIDTH = 5,
  parameter DATA_WIDTH = 32
)(
  input  logic                   clk_core,     // reloj ya limpio (p.ej. 16 MHz)
  input  logic                   reset_core,   // reset síncrono/async del core
  input  logic                   view,         // modo "visible" del banco

  // ===== Interfaz de INSTRUCCIONES (ROM externa) =====
  output logic [31:0]            imem_addr,    // PC en bytes (alineado a 4)
  input  logic [31:0]            imem_rdata,   // instrucción leída

  // ===== Interfaz de DATOS (RAM externa) =====
  output logic                   dmem_we,      // MemWrite (SW)
  output logic                   dmem_re,      // MemRead  (LW)
  output logic [31:0]            dmem_addr,    // dirección en bytes
  output logic [31:0]            dmem_wdata,   // dato a escribir
  input  logic [31:0]            dmem_rdata,   // dato leído

  // ===== Señales de depuración =====
  output logic [7:0]             debug_pc,
  output logic [31:0]            debug_instr,
  output logic                   active_flag
);

  // ---------------- Señales internas ----------------
  logic [DATA_WIDTH-1:0] pc, pc_plus4, pc_next;
  wire  [DATA_WIDTH-1:0] result, read_AluSrc;
  wire  [DATA_WIDTH-1:0] read_data1, read_data2;
  wire  [DATA_WIDTH-1:0] immediate;
  logic [DATA_WIDTH-1:0] write_data;

  wire [ADDR_WIDTH-1:0] read_reg1, read_reg2, write_reg;
  wire [2:0]  funct3;
  wire [6:0]  funct7;
  wire [31:0] instruction;

  // Control
  wire Branch, Jump, MemRead, MemtoReg, MemWrite, AluSrc, RegWrite;
  wire [1:0] AluOp;
  wire [3:0] AluCtrl;
  logic [1:0] pc_src;

  // -------- "instruction" viene de la ROM externa --------
  assign instruction = imem_rdata;

  // -------- Decode --------
  assign read_reg1 = instruction[19:15];
  assign read_reg2 = instruction[24:20];
  assign write_reg = instruction[11:7];
  assign funct3    = instruction[14:12];
  assign funct7    = instruction[31:25];
  assign pc_plus4  = pc + 32'd4;

  wire is_jal  = (instruction[6:0] == 7'b1101111);
  wire is_jalr = (instruction[6:0] == 7'b1100111);

  // -------- Banco de registros --------
  register #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH)
  ) reg_uut (
    .clk        (clk_core),
    .view       (view),
    .addr_a     (read_reg1),
    .addr_b     (read_reg2),
    .data_out_a (read_data1),
    .data_out_b (read_data2),
    .write_en   (RegWrite),
    .write_addr (write_reg),
    .write_data (write_data)
  );

  // -------- ImmGen --------
  immGen immGen_uut (
    .instruction(instruction),
    .imm        (immediate)
  );

  // -------- Mux ALUSrc --------
  mux21 #(.N(DATA_WIDTH)) mux_AluSrc (
    .sel (AluSrc),
    .a   (read_data2),
    .b   (immediate),
    .f   (read_AluSrc)
  );

  // -------- ALU --------
  alu #(.N(DATA_WIDTH)) alu_uut (
    .clk    (clk_core),
    .A      (read_data1),
    .B      (read_AluSrc),
    .ALUctrl(AluCtrl),
    .f      (result),
    .Zero   ()
  );

  // ===== Branches =====
  logic branch_taken;
  always_comb begin
    branch_taken = 1'b0;
    unique case (funct3)
      3'b000: branch_taken = (read_data1 == read_data2);
      3'b001: branch_taken = (read_data1 != read_data2);
      3'b100: branch_taken = ($signed(read_data1) <  $signed(read_data2));
      3'b101: branch_taken = ($signed(read_data1) >= $signed(read_data2));
      3'b110: branch_taken = (read_data1 <  read_data2);
      3'b111: branch_taken = (read_data1 >= read_data2);
      default: branch_taken = 1'b0;
    endcase
  end

  // -------- Control --------
  control control_uut (
    .instruction(instruction),
    .Jump      (Jump),
    .Branch    (Branch),
    .MemRead   (MemRead),
    .MemtoReg  (MemtoReg),
    .ALUOp     (AluOp),
    .MemWrite  (MemWrite),
    .ALUSrc    (AluSrc),
    .RegWrite  (RegWrite)
  );

  ALUctrl aluCtrl_uut (
    .ALUOp  (AluOp),
    .funct3 (funct3),
    .funct7 (funct7),
    .ALUctrl(AluCtrl)
  );

  // -------- Selección de PC --------
  always_comb begin
    if (is_jalr)                     pc_src = 2'b10;
    else if (is_jal)                 pc_src = 2'b01;
    else if (Branch && branch_taken) pc_src = 2'b01;
    else                             pc_src = 2'b00;
  end

  pc_next pc_next_uut (
    .pc_current(pc),
    .imm       (immediate),
    .reg_value (read_data1),
    .pc_src    (pc_src),
    .pc_next   (pc_next)
  );

  pc #(.N(DATA_WIDTH)) pc_uut (
    .clk   (clk_core),
    .reset (reset_core),
    .pc_in (pc_next),
    .pc_out(pc)
  );

  // -------- Writeback --------
  always_comb begin
    if (is_jal || is_jalr)      write_data = pc_plus4;
    else if (MemtoReg)          write_data = dmem_rdata; // ahora viene de FUERA
    else                        write_data = result;
  end

  // ===== Conexión hacia memorias EXTERNAS =====
  // ROM (instrucciones)
  assign imem_addr = pc;                 // PC en bytes

  // RAM (datos)
  assign dmem_we    = MemWrite;
  assign dmem_re    = MemRead;
  assign dmem_addr  = result;            // dirección calculada en ALU (en bytes)
  assign dmem_wdata = read_data2;        // rs2

  // ======= Señales de depuración =======
  assign debug_pc     = pc[9:2];
  assign debug_instr  = instruction;
  assign active_flag  = RegWrite | MemRead | MemWrite | Jump | Branch;

endmodule

