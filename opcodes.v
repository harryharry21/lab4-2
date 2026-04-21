/*
    These constants below are from RISC-V Specification.
    Please DO NOT change the values.
*/

// Opcode
`define ARITHMETIC      7'b0110011 // R-type
`define ARITHMETIC_IMM  7'b0010011 // I-type
`define LOAD            7'b0000011
`define JALR            7'b1100111
`define STORE           7'b0100011 // S-type
`define BRANCH          7'b1100011 // B-type
// `define LUI             7'b0110111 // U-type
// `define AUIPC           7'b0010111
`define JAL             7'b1101111 // J-type
`define ECALL           7'b1110011 // ECALL

// FUNCT3
`define FUNCT3_BEQ      3'b000
`define FUNCT3_BNE      3'b001
`define FUNCT3_BLT      3'b100
`define FUNCT3_BGE      3'b101

`define FUNCT3_LW       3'b010
`define FUNCT3_SW       3'b010

`define FUNCT3_ADD      3'b000
`define FUNCT3_SUB      3'b000
`define FUNCT3_SLL      3'b001
`define FUNCT3_XOR      3'b100
`define FUNCT3_OR       3'b110
`define FUNCT3_AND      3'b111
`define FUNCT3_SRL      3'b101

// FUNCT7
`define FUNCT7_SUB      7'b0100000
`define FUNCT7_OTHERS   7'b0000000
