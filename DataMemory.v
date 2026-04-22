module DataMemory #(parameter MEM_DEPTH = 16384) (
    input reset,
    input clk,
    input mem_read,
    input mem_write,
    input  [31:0] addr,
    input  [31:0] din,
    output [31:0] dout
);
    integer i;

    reg  [31:0] mem [0 : MEM_DEPTH-1]; // Data Memory
    wire [13:0] dmem_addr;

    assign dmem_addr = addr[15:2];
    wire _unused_ok = &{1'b0, addr[31:16], addr[1:0], 1'b0};

    assign dout = (mem_read) ? mem[dmem_addr] : 32'b0;

    always @(posedge clk) begin
      if (reset) begin
        for (i = 0; i < MEM_DEPTH; i = i + 1)
          // DO NOT TOUCH COMMENT BELOW
          /* verilator lint_off BLKSEQ */
          mem[i] = 32'b0;
          /* verilator lint_on BLKSEQ */
          // DO NOT TOUCH COMMENT ABOVE
      end
      else begin
        if (mem_write)
          mem[dmem_addr] <= din;
      end
    end
endmodule