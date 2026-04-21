
/*
    Pipelined CPU

    ※ Please NEVER modify the port declaration of the module CPU.
    ※ We highly recommend you to sketch the entire CPU circuit diagram
       before you start writing down the verilog codes.
*/

module cpu(input reset,
           input clk,
           output is_halted,
           output [31:0] print_reg [0:31]);

/*** Wire Declarations ***/
  // Declare every wire you need HERE.

/*** Register Declarations ***/
  // You'll need to declare a plenty of pipeline registers
  // to transfer the instruction context each stage requires.

  // In case, we provide templates for expected registers
  // possibly required in your implementation of pipelined CPU
  // in order to establish a consistent naming convention.

  // You need to change the width of each register.

  // Also, you probably require more pipeline registers
  // in your implementation, it is totally free to
  // add more registers or remove pre-defined registers
  // to build your own pipelined CPU.

  //== IF -> ID Pipeline Registers =======================//
    reg IF_ID_inst;

  //== ID -> EX Pipeline Registers =======================//
    reg ID_EX_ALUOp;
    reg ID_EX_ALUSrc;
    reg ID_EX_MemRead;
    reg ID_EX_MemWrite;
    reg ID_EX_MemToReg;
    reg ID_EX_RegWrite;
    reg ID_EX_rs1;
    reg ID_EX_rs2;
    reg ID_EX_rd;
    reg ID_EX_rs1Data;
    reg ID_EX_rs2Data;
    reg ID_EX_imm;

  //== EX -> MEM Pipeline Registers ======================//
    reg EX_MEM_MemRead;
    reg EX_MEM_MemWrite;
    reg EX_MEM_MemToReg;
    reg EX_MEM_RegWrite;
    reg EX_MEM_rd;
    reg EX_MEM_ALUOut;
    reg EX_MEM_bcond;
    reg EX_MEM_dmemIn;

  //== MEM -> WB Pipeline Registers ======================//
    reg MEM_WB_MemToReg;
    reg MEM_WB_RegWrite;
    reg MEM_WB_rd;
    reg MEM_WB_WBSrc1;
    reg MEM_WB_WBSrc2;

/*** CPU Body ***/
  // Declare and connect inner modules of your own CPU
  // & Implement pipeline context transfer logic here.

  // We recommend you to write your module declarations
  // in the pipeline stage where they are primarily used.

  // Below skeleton codes for the modules are provided
  // only for reference. You can reformulate entire modules
  // on your own, as long as your implementation is correct.

  //====== IF ============================================//

    PC pc(
      .reset(),
      .clk(),
      .next_pc(),
      .current_pc()
    );

    InstMemory imem(
      .reset(),
      .clk(),
      .addr(),
      .dout()
    );

    //== IF -> ID Transfer ===========//
    always @(posedge clk) begin
      if (reset) begin
        // Reset Pipeline Registers
      end
      else begin
        // Update Pipeline Registers
      end
    end

  //====== ID ============================================//

    RegisterFile rf(
      .reset(),
      .clk(),
      .rs1(),
      .rs2(),
      .rd(),
      .rd_din(),
      .write_enable(),
      .rs1_dout(),
      .rs2_dout(),
      .print_reg(print_reg) // Please do not modify this.
    );

    ControlUnit ctrl_unit(
      .part_of_inst(),
      .alu_op(),
      .alu_src(),
      .mem_read(),
      .mem_write(),
      .mem_to_reg(),
      .write_enable(),
      .pc_to_reg(),
      .is_ecall()
    );

    ImmediateGenerator imm_gen(
      .inst(),
      .imm_gen_out()
    );

    //== ID -> EX Transfer ===========//
    always @(posedge clk) begin
      if (reset) begin
        // Reset Pipeline Registers
      end
      else begin
        // Update Pipeline Registers
      end
    end

  //====== EX ============================================//

    ALUControlUnit alu_ctrl(
      .part_of_inst(),
      .alu_op()
    );

    ALU alu(
      .alu_op(),
      .alu_in1(),
      .alu_in2(),
      .alu_result(),
      .alu_bcond()
    );

    //== EX -> MEM Transfer ==========//
    always @(posedge clk) begin
      if (reset) begin
        // Reset Pipeline Registers
      end
      else begin
        // Update Pipeline Registers
      end
    end

  //====== MEM ===========================================//

    DataMemory dmem(
      .reset(),
      .clk(),
      .addr(),
      .din(),
      .mem_read(),
      .mem_write(),
      .dout()
    );

    //== MEM -> WB Transfer ==========//
    always @(posedge clk) begin
      if (reset) begin
        // Reset Pipeline Registers
      end
      else begin
        // Update Pipeline Registers
      end
    end

  //====== WB ============================================//

    assign is_halt = 0; // Modify this

endmodule