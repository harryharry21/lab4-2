module cpu(input reset,
           input clk,
           output is_halted,
           output [31:0] print_reg[0:31]
           );

  reg [31:0] pc;

  reg [31:0] IF_ID_inst, IF_ID_pc;

  reg [31:0] ID_EX_pc;
  reg [31:0] ID_EX_rs1, ID_EX_rs2, ID_EX_imm_i, ID_EX_imm_s, ID_EX_imm_b;
  reg [4:0] ID_EX_rs1_idx, ID_EX_rs2_idx, ID_EX_rd;
  reg [6:0] ID_EX_opcode, ID_EX_funct7;
  reg [2:0] ID_EX_funct3;
  reg ID_EX_reg_write;
  reg ID_EX_mem_read, ID_EX_mem_write, ID_EX_mem_to_reg;
  reg ID_EX_branch;
  reg ID_EX_halt;

  reg [31:0] EX_MEM_alu, EX_MEM_rs2, EX_MEM_pc_branch;
  reg [4:0] EX_MEM_rd;
  reg EX_MEM_reg_write;
  reg EX_MEM_mem_read, EX_MEM_mem_write, EX_MEM_mem_to_reg;
  reg EX_MEM_branch_taken;
  reg EX_MEM_halt;

  reg [31:0] MEM_WB_data;
  reg [4:0] MEM_WB_rd;
  reg MEM_WB_reg_write;
  reg MEM_WB_halt;

  reg halt_d1, halt_d2, halt_d3, halt_d4;

  wire [31:0] inst;

  InstMemory imem(
    .reset(reset),
    .clk(clk),
    .addr(pc),
    .dout(inst)
  );

  wire [31:0] mem_dout;

  Memory dmem(
    .reset(reset),
    .clk(clk),
    .addr(EX_MEM_alu),
    .din(EX_MEM_rs2),
    .mem_read(EX_MEM_mem_read),
    .mem_write(EX_MEM_mem_write),
    .dout(mem_dout)
  );

  wire [31:0] rs1_dout, rs2_dout;

  RegisterFile rf_inst(
    .reset(reset),
    .clk(clk),
    .rs1(IF_ID_inst[19:15]),
    .rs2(IF_ID_inst[24:20]),
    .rd(MEM_WB_rd),
    .rd_din(MEM_WB_data),
    .write_enable(MEM_WB_reg_write),
    .rs1_dout(rs1_dout),
    .rs2_dout(rs2_dout),
    .print_reg(print_reg)
  );

  wire [6:0] opcode = IF_ID_inst[6:0];
  wire [2:0] funct3 = IF_ID_inst[14:12];
  wire [6:0] funct7 = IF_ID_inst[31:25];

  wire [31:0] imm_i = {{20{IF_ID_inst[31]}}, IF_ID_inst[31:20]};
  wire [31:0] imm_s = {{20{IF_ID_inst[31]}}, IF_ID_inst[31:25], IF_ID_inst[11:7]};
  wire [31:0] imm_b = {{19{IF_ID_inst[31]}},
                       IF_ID_inst[31],
                       IF_ID_inst[7],
                       IF_ID_inst[30:25],
                       IF_ID_inst[11:8],
                       1'b0};

  wire [4:0] if_rs1 = IF_ID_inst[19:15];
  wire [4:0] if_rs2 = IF_ID_inst[24:20];

  wire [31:0] id_rs1 =
    (MEM_WB_reg_write && MEM_WB_rd != 0 && MEM_WB_rd == if_rs1) ? MEM_WB_data : rs1_dout;

  wire [31:0] id_rs2 =
    (MEM_WB_reg_write && MEM_WB_rd != 0 && MEM_WB_rd == if_rs2) ? MEM_WB_data : rs2_dout;

  wire stall;
  assign stall =
    ID_EX_mem_read &&
    (ID_EX_rd != 0) &&
    ((ID_EX_rd == IF_ID_inst[19:15]) ||
     (ID_EX_rd == IF_ID_inst[24:20]));

  always @(posedge clk) begin
    if (reset)
      pc <= 0;
    else if (EX_MEM_branch_taken)
      pc <= EX_MEM_pc_branch;
    else if (!stall)
      pc <= pc + 4;
  end

  always @(posedge clk) begin
    if (reset) begin
      IF_ID_inst <= 0;
      IF_ID_pc <= 0;
    end else if (EX_MEM_branch_taken) begin
      IF_ID_inst <= 0;
      IF_ID_pc <= 0;
    end else if (!stall) begin
      IF_ID_inst <= inst;
      IF_ID_pc <= pc;
    end
  end

  wire [31:0] fwd_rs1 =
    (EX_MEM_reg_write && EX_MEM_rd != 0 && EX_MEM_rd == ID_EX_rs1_idx) ? EX_MEM_alu :
    (MEM_WB_reg_write && MEM_WB_rd != 0 && MEM_WB_rd == ID_EX_rs1_idx) ? MEM_WB_data :
    ID_EX_rs1;

  wire [31:0] fwd_rs2 =
    (EX_MEM_reg_write && EX_MEM_rd != 0 && EX_MEM_rd == ID_EX_rs2_idx) ? EX_MEM_alu :
    (MEM_WB_reg_write && MEM_WB_rd != 0 && MEM_WB_rd == ID_EX_rs2_idx) ? MEM_WB_data :
    ID_EX_rs2;

  reg [31:0] alu_out_reg;

  always @(*) begin
    alu_out_reg = 0;

    case (ID_EX_opcode)
      7'b0110011: begin
        case (ID_EX_funct3)
          3'b000: alu_out_reg = (ID_EX_funct7 == 7'b0100000) ? (fwd_rs1 - fwd_rs2) : (fwd_rs1 + fwd_rs2);
          3'b001: alu_out_reg = fwd_rs1 << fwd_rs2[4:0];
          3'b010: alu_out_reg = ($signed(fwd_rs1) < $signed(fwd_rs2)) ? 32'd1 : 32'd0;
          3'b011: alu_out_reg = (fwd_rs1 < fwd_rs2) ? 32'd1 : 32'd0;
          3'b100: alu_out_reg = fwd_rs1 ^ fwd_rs2;
          3'b101: alu_out_reg = (ID_EX_funct7 == 7'b0100000) ? ($signed(fwd_rs1) >>> fwd_rs2[4:0]) : (fwd_rs1 >> fwd_rs2[4:0]);
          3'b110: alu_out_reg = fwd_rs1 | fwd_rs2;
          3'b111: alu_out_reg = fwd_rs1 & fwd_rs2;
        endcase
      end

      7'b0010011: begin
        case (ID_EX_funct3)
          3'b000: alu_out_reg = fwd_rs1 + ID_EX_imm_i;
          3'b001: alu_out_reg = fwd_rs1 << ID_EX_imm_i[4:0];
          3'b010: alu_out_reg = ($signed(fwd_rs1) < $signed(ID_EX_imm_i)) ? 32'd1 : 32'd0;
          3'b011: alu_out_reg = (fwd_rs1 < ID_EX_imm_i) ? 32'd1 : 32'd0;
          3'b100: alu_out_reg = fwd_rs1 ^ ID_EX_imm_i;
          3'b101: alu_out_reg = (ID_EX_funct7 == 7'b0100000) ? ($signed(fwd_rs1) >>> ID_EX_imm_i[4:0]) : (fwd_rs1 >> ID_EX_imm_i[4:0]);
          3'b110: alu_out_reg = fwd_rs1 | ID_EX_imm_i;
          3'b111: alu_out_reg = fwd_rs1 & ID_EX_imm_i;
        endcase
      end

      7'b0000011: alu_out_reg = fwd_rs1 + ID_EX_imm_i;
      7'b0100011: alu_out_reg = fwd_rs1 + ID_EX_imm_s;

      default: alu_out_reg = 0;
    endcase
  end

  wire [31:0] x17_value =
    (ID_EX_reg_write && ID_EX_rd == 5'd17) ? alu_out_reg :
    (EX_MEM_reg_write && EX_MEM_rd == 5'd17) ? EX_MEM_alu :
    (MEM_WB_reg_write && MEM_WB_rd == 5'd17) ? MEM_WB_data :
    print_reg[17];

  always @(posedge clk) begin
    if (reset || stall || EX_MEM_branch_taken) begin
      ID_EX_pc <= 0;
      ID_EX_rs1 <= 0;
      ID_EX_rs2 <= 0;
      ID_EX_imm_i <= 0;
      ID_EX_imm_s <= 0;
      ID_EX_imm_b <= 0;
      ID_EX_rs1_idx <= 0;
      ID_EX_rs2_idx <= 0;
      ID_EX_rd <= 0;
      ID_EX_opcode <= 0;
      ID_EX_funct3 <= 0;
      ID_EX_funct7 <= 0;
      ID_EX_reg_write <= 0;
      ID_EX_mem_read <= 0;
      ID_EX_mem_write <= 0;
      ID_EX_mem_to_reg <= 0;
      ID_EX_branch <= 0;
      ID_EX_halt <= 0;
    end else begin
      ID_EX_pc <= IF_ID_pc;
      ID_EX_rs1 <= id_rs1;
      ID_EX_rs2 <= id_rs2;
      ID_EX_imm_i <= imm_i;
      ID_EX_imm_s <= imm_s;
      ID_EX_imm_b <= imm_b;
      ID_EX_rs1_idx <= IF_ID_inst[19:15];
      ID_EX_rs2_idx <= IF_ID_inst[24:20];
      ID_EX_rd <= IF_ID_inst[11:7];
      ID_EX_opcode <= opcode;
      ID_EX_funct3 <= funct3;
      ID_EX_funct7 <= funct7;

      ID_EX_reg_write <= (opcode == 7'b0110011) ||
                         (opcode == 7'b0010011) ||
                         (opcode == 7'b0000011);
      ID_EX_mem_read <= (opcode == 7'b0000011);
      ID_EX_mem_write <= (opcode == 7'b0100011);
      ID_EX_mem_to_reg <= (opcode == 7'b0000011);
      ID_EX_branch <= (opcode == 7'b1100011);
      ID_EX_halt <= (IF_ID_inst == 32'h00000073) && (x17_value == 32'd10);
    end
  end

  reg branch_cond;

  always @(*) begin
    branch_cond = 0;

    case (ID_EX_funct3)
      3'b000: branch_cond = (fwd_rs1 == fwd_rs2);
      3'b001: branch_cond = (fwd_rs1 != fwd_rs2);
      3'b100: branch_cond = ($signed(fwd_rs1) < $signed(fwd_rs2));
      3'b101: branch_cond = ($signed(fwd_rs1) >= $signed(fwd_rs2));
      3'b110: branch_cond = (fwd_rs1 < fwd_rs2);
      3'b111: branch_cond = (fwd_rs1 >= fwd_rs2);
      default: branch_cond = 0;
    endcase
  end

  wire branch_taken = ID_EX_branch && branch_cond;

  always @(posedge clk) begin
    if (reset) begin
      EX_MEM_alu <= 0;
      EX_MEM_rs2 <= 0;
      EX_MEM_pc_branch <= 0;
      EX_MEM_rd <= 0;
      EX_MEM_reg_write <= 0;
      EX_MEM_mem_read <= 0;
      EX_MEM_mem_write <= 0;
      EX_MEM_mem_to_reg <= 0;
      EX_MEM_branch_taken <= 0;
      EX_MEM_halt <= 0;
    end else begin
      EX_MEM_alu <= alu_out_reg;
      EX_MEM_rs2 <= fwd_rs2;
      EX_MEM_rd <= ID_EX_rd;

      EX_MEM_pc_branch <= ID_EX_pc + ID_EX_imm_b;
      EX_MEM_branch_taken <= branch_taken;

      EX_MEM_reg_write <= ID_EX_reg_write;
      EX_MEM_mem_read <= ID_EX_mem_read;
      EX_MEM_mem_write <= ID_EX_mem_write;
      EX_MEM_mem_to_reg <= ID_EX_mem_to_reg;
      EX_MEM_halt <= ID_EX_halt;
    end
  end

  always @(posedge clk) begin
    if (reset) begin
      MEM_WB_data <= 0;
      MEM_WB_rd <= 0;
      MEM_WB_reg_write <= 0;
      MEM_WB_halt <= 0;
    end else begin
      MEM_WB_data <= (EX_MEM_mem_to_reg) ? mem_dout : EX_MEM_alu;
      MEM_WB_rd <= EX_MEM_rd;
      MEM_WB_reg_write <= EX_MEM_reg_write;
      MEM_WB_halt <= EX_MEM_halt;
    end
  end

  always @(posedge clk) begin
    if (reset) begin
      halt_d1 <= 0;
      halt_d2 <= 0;
      halt_d3 <= 0;
      halt_d4 <= 0;
    end else begin
      halt_d1 <= MEM_WB_halt;
      halt_d2 <= halt_d1;
      halt_d3 <= halt_d2;
      halt_d4 <= halt_d3;
    end
  end

  assign is_halted = halt_d4;

endmodule
