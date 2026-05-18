module InstMemory #(parameter MEM_DEPTH = 1024) (
    input reset,
    input clk,
    input  [31:0] addr,
    output [31:0] dout
);
    integer i;

    reg  [31:0] mem [0 : MEM_DEPTH-1]; // Instruction Memory
    wire  [9:0] imem_addr;

    assign imem_addr = addr[11:2];
    wire _unused_ok = &{1'b0, addr[31:12], addr[1:0], 1'b0};

    assign dout = mem[imem_addr];

    always @(posedge clk) begin
      if (reset) begin
        for (i = 0; i < MEM_DEPTH; i = i + 1)
          // DO NOT TOUCH COMMENT BELOW
          /* verilator lint_off BLKSEQ */
          mem[i] = 32'b0;
          /* verilator lint_on BLKSEQ */
          // DO NOT TOUCH COMMENT ABOVE
        
        // Provide path of the file including instructions with binary format
        $readmemh("student_tb/non-controlflow_mem.txt", mem);
      end
    end
endmodule
