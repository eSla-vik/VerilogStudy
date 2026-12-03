`timescale 1ns/1ps

package alu_transaction;
    typedef enum bit [2:0] {
        OP_ADD = 3'd0, OP_SUB = 3'd1,
        OP_AND = 3'd2, OP_OR  = 3'd3,
        OP_XOR = 3'd4, OP_NOT = 3'd5,
        OP_LSL = 3'd6, OP_LSR = 3'd7
    } opcode_t;

    class transaction;
        rand opcode_t opcode;
        rand bit [7:0] operand_a;
        rand bit [7:0] operand_b;

        constraint shift_count {
            if (opcode inside {OP_LSL, OP_LSR})
                operand_b inside {[8'd0:8'd9], 8'd255};
        }
    endclass
endpackage