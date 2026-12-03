`timescale 1ns/1ps

module alu (
    input  logic [7:0] operand_a,
    input  logic [7:0] operand_b,
    input  logic [2:0] opcode,
    output logic [7:0] result,
    output logic       zero,
    output logic       carry,
    output logic       negative,
    output logic       overflow
);
    localparam logic [2:0] OP_ADD = 3'd0, OP_SUB = 3'd1,
                           OP_AND = 3'd2, OP_OR  = 3'd3,
                           OP_XOR = 3'd4, OP_NOT = 3'd5,
                           OP_LSL = 3'd6, OP_LSR = 3'd7;

    always_comb begin
        result   = 8'h00;
        carry    = 1'b0;
        overflow = 1'b0;

        case (opcode)
            OP_ADD: begin
                {carry, result} = {1'b0, operand_a} + {1'b0, operand_b};
                overflow = (operand_a[7] == operand_b[7])
                         && (result[7] != operand_a[7]);
            end
            OP_SUB: begin
                result = operand_a - operand_b;
                carry = (operand_a >= operand_b);
                overflow = (operand_a[7] != operand_b[7])
                         && (result[7] != operand_a[7]);
            end
            OP_AND: result = operand_a & operand_b;
            OP_OR:  result = operand_a | operand_b;
            OP_XOR: result = operand_a ^ operand_b;
            OP_NOT: result = ~operand_a;

            OP_LSL: {carry, result} = {1'b0, operand_a} << operand_b;
            OP_LSR: {result, carry} = {operand_a, 1'b0} >> operand_b;
            default: ;
        endcase

        zero = (result == 8'h00);
        negative = result[7];
    end
endmodule