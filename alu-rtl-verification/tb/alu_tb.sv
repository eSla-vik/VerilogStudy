`timescale 1ns/1ps

module alu_tb;
    import alu_transaction::*;
    import alu_reference_model::*;

    localparam int RANDOM_CASES = 200;

    logic [7:0] operand_a, operand_b, result;
    logic [2:0] opcode;
    logic zero, carry, negative, overflow;

    int checks = 0;
    int operation_hits[8] = '{default: 0};
    bit saw_add_carry, saw_sub_borrow, saw_zero, saw_negative;
    bit saw_add_overflow, saw_sub_overflow;
    bit saw_shift_zero, saw_shift_seven, saw_shift_eight, saw_shift_past_eight;

    alu dut (
        .operand_a (operand_a),
        .operand_b (operand_b),
        .opcode    (opcode),
        .result    (result),
        .zero      (zero),
        .carry     (carry),
        .negative  (negative),
        .overflow  (overflow)
    );

    task automatic check(input opcode_t operation, input bit [7:0] a, b);
        expected_t expected;

        operand_a = a;
        operand_b = b;
        opcode = operation;
        expected = predict(operation, a, b);
        #5;
        checks++;

        assert (zero == (result == 8'h00))
            else $fatal(1, "Check %0d: zero disagrees with the result", checks);

        if ({result, zero, carry, negative, overflow} !== expected) begin
            $fatal(1, "Check %0d: %s A=%02h B=%02h got %02h/%04b expected %02h/%04b (result/ZCNV)",
                   checks, operation.name(), a, b, result, {zero, carry, negative, overflow},
                   expected.result, {expected.zero, expected.carry, expected.negative, expected.overflow});
        end

        operation_hits[operation]++;
        if (zero) saw_zero = 1;
        if (negative) saw_negative = 1;
        if (operation == OP_ADD && carry) saw_add_carry = 1;
        if (operation == OP_SUB && !carry) saw_sub_borrow = 1;
        if (operation == OP_ADD && overflow) saw_add_overflow = 1;
        if (operation == OP_SUB && overflow) saw_sub_overflow = 1;
        if (operation inside {OP_LSL, OP_LSR}) begin
            if (b == 0) saw_shift_zero = 1;
            if (b == 7) saw_shift_seven = 1;
            if (b == 8) saw_shift_eight = 1;
            if (b > 8) saw_shift_past_eight = 1;
        end
    endtask

    initial begin
        transaction random_case;

        if ($test$plusargs("WAVE")) begin
            $dumpfile("build/alu.vcd");
            $dumpvars(1, alu_tb);
        end

        check(OP_ADD, 8'h7f, 8'h01);
        check(OP_ADD, 8'hff, 8'h01);
        check(OP_SUB, 8'h7f, 8'hff);
        check(OP_LSL, 8'h81,   8'd8);
        check(OP_LSR, 8'h80, 8'd255);

        random_case = new();
        repeat (RANDOM_CASES) begin
            if (random_case.randomize() == 0)
                $fatal(1, "Randomization failed before check %0d", checks + 1);
            check(random_case.opcode, random_case.operand_a, random_case.operand_b);
        end

        $display("Operation coverage:");
        foreach (operation_hits[i]) begin
            opcode_t operation;
            operation = opcode_t'(i);
            $display("  %s: %0d", operation.name(), operation_hits[i]);
            if (operation_hits[i] == 0)
                $fatal(1, "Operation %s was not tested", operation.name());
        end

        $display("ADD carry=%0b SUB borrow=%0b zero=%0b negative=%0b",
                 saw_add_carry, saw_sub_borrow, saw_zero, saw_negative);
        $display("Signed overflow: ADD=%0b SUB=%0b", saw_add_overflow, saw_sub_overflow);
        $display("Shift amounts hit (0/7/8/>8): %b/%b/%b/%b",
                 saw_shift_zero, saw_shift_seven, saw_shift_eight, saw_shift_past_eight);

        if (!(saw_add_carry && saw_sub_borrow && saw_zero && saw_negative
              && saw_add_overflow && saw_sub_overflow && saw_shift_zero
              && saw_shift_seven && saw_shift_eight && saw_shift_past_eight))
            $fatal(1, "Corner coverage is incomplete");

        $display("PASS: %0d checks (%0d directed, %0d constrained random)",
                 checks, checks - RANDOM_CASES, RANDOM_CASES);
        $finish;
    end
endmodule