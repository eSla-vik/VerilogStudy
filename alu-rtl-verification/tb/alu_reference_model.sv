`timescale 1ns/1ps

package alu_reference_model;
    import alu_transaction::*;

    typedef struct packed {
        logic [7:0] result;
        logic       zero;
        logic       carry;
        logic       negative;
        logic       overflow;
    } expected_t;

    function automatic expected_t predict(
        input opcode_t opcode,
        input bit [7:0] operand_a,
        input bit [7:0] operand_b
    );
        expected_t expected;
        int a, b, signed_a, signed_b;
        int full_result, signed_result;

        expected = '0;
        a = int'(operand_a);
        b = int'(operand_b);
        signed_a = int'($signed(operand_a));
        signed_b = int'($signed(operand_b));

        case (opcode)
            OP_ADD: begin
                full_result = a + b;
                signed_result = signed_a + signed_b;
                expected.result = 8'(full_result);
                expected.carry = (full_result > 255);
                expected.overflow = (signed_result < -128) || (signed_result > 127);
            end
            OP_SUB: begin
                full_result = a - b;
                signed_result = signed_a - signed_b;
                expected.result = 8'(full_result);
                expected.carry = (full_result >= 0);
                expected.overflow = (signed_result < -128) || (signed_result > 127);
            end
            OP_AND: expected.result = operand_a & operand_b;
            OP_OR:  expected.result = operand_a | operand_b;
            OP_XOR: expected.result = operand_a ^ operand_b;
            OP_NOT: expected.result = ~operand_a;
            OP_LSL, OP_LSR: begin
                expected.result = operand_a;
                for (int step = 0; step < b; step++) begin
                    if (opcode == OP_LSL) begin
                        expected.carry = expected.result[7];
                        expected.result = {expected.result[6:0], 1'b0};
                    end else begin
                        expected.carry = expected.result[0];
                        expected.result = {1'b0, expected.result[7:1]};
                    end
                end
            end
        endcase

        expected.zero = (expected.result == 0);
        expected.negative = expected.result[7];
        return expected;
    endfunction
endpackage