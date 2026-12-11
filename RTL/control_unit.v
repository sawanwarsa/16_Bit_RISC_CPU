
`timescale 1ns/1ps

module control_unit(
    input  logic clk,
    input  logic reset,
    input  logic [3:0] opcode,
    input  logic equal_flag,

    output logic pc_write,
    output logic [1:0] pc_sel,
    output logic ir_write,
    output logic reg_write,

    output logic write_en_a,
    output logic write_en_b,
    output logic alu_en,
    output logic mdr_en,
    output logic alu_sel_a,
    output logic [1:0] alu_sel_b,

    output logic mem_read,
    output logic mem_write,
    output logic [3:0] alu_ctrl,
    output logic mem_to_reg,
    output logic halt
);

    // FSM states
    logic [3:0] present_state, next_state;

    localparam logic [3:0]
        FETCH     = 4'd0,
        DECODE    = 4'd1,
        EXECUTE   = 4'd2,
        MEM_READ  = 4'd3,
        MEM_WRITE = 4'd4,
        WRITEBACK = 4'd5,
        BRANCH    = 4'd6,
        JUMP      = 4'd7,
        HALT      = 4'd8;

    // Opcodes
    localparam logic [3:0]
        OP_ADD  = 4'b0000,
        OP_SUB  = 4'b0001,
        OP_AND  = 4'b0010,
        OP_OR   = 4'b0011,
        OP_XOR  = 4'b0100,
        OP_NOT  = 4'b0101,
        OP_MUL  = 4'b0110,
        OP_MOV  = 4'b0111,
        OP_ADDI = 4'b1000,
        OP_LD   = 4'b1001,
        OP_ST   = 4'b1010,
        OP_BEQ  = 4'b1011,
        OP_BNE  = 4'b1100,
        OP_JUMP = 4'b1101,
        OP_NOP  = 4'b1110,
        OP_HALT = 4'b1111;

    // PC selection
    localparam logic [1:0]
        PC_NEXT   = 2'b00,
        PC_BRANCH = 2'b01,
        PC_JUMP   = 2'b10;

    // ALU B selection
    localparam logic [1:0]
        B_REG = 2'b00,
        B_IMM = 2'b01,
        B_ONE = 2'b10;

    // Branch condition
    logic take_branch;

    assign take_branch =
        ((opcode == OP_BEQ) && equal_flag) ||
        ((opcode == OP_BNE) && !equal_flag);

    // Sequential FSM
    always_ff @(posedge clk) begin
        if (reset)
            present_state <= FETCH;
        else
            present_state <= next_state;
    end

    // Next-state logic
    always_comb begin

        next_state = FETCH;

        case (present_state)

            FETCH:
                next_state = DECODE;

            DECODE:
                case (opcode)
                    OP_BEQ, OP_BNE:
                        next_state = BRANCH;

                    OP_JUMP:
                        next_state = JUMP;

                    OP_HALT:
                        next_state = HALT;

                    OP_NOP:
                        next_state = FETCH;

                    default:
                        next_state = EXECUTE;
                endcase

            EXECUTE:
                case (opcode)
                    OP_LD:
                        next_state = MEM_READ;

                    OP_ST:
                        next_state = MEM_WRITE;

                    default:
                        next_state = WRITEBACK;
                endcase

            MEM_READ:
                next_state = WRITEBACK;

            MEM_WRITE:
                next_state = FETCH;

            WRITEBACK:
                next_state = FETCH;

            BRANCH:
                next_state = FETCH;

            JUMP:
                next_state = FETCH;

            HALT:
                next_state = HALT;

            default:
                next_state = FETCH;

        endcase
    end

    // Output logic
    always_comb begin

        // Default values
        pc_write    = 1'b0;
        pc_sel      = PC_NEXT;
        ir_write    = 1'b0;
        reg_write   = 1'b0;

        write_en_a  = 1'b0;
        write_en_b  = 1'b0;
        alu_en      = 1'b0;
        mdr_en      = 1'b0;

        alu_sel_a   = 1'b1;
        alu_sel_b   = B_REG;

        mem_read    = 1'b0;
        mem_write   = 1'b0;
        mem_to_reg  = 1'b0;
        halt        = 1'b0;

        alu_ctrl    = 4'b0000;

        case (present_state)

            // Instruction fetch
            FETCH: begin
                ir_write   = 1'b1;
                pc_write   = 1'b1;
                alu_sel_a  = 1'b0;
                alu_sel_b  = B_ONE;
            end

            // Instruction decode
            DECODE: begin
                write_en_a = 1'b1;
                write_en_b = 1'b1;
            end

            // Instruction execution
            EXECUTE: begin
                alu_en = 1'b1;

                case (opcode)

                    OP_ADD: begin
                        alu_ctrl = 4'b0000;
                        alu_sel_b = B_REG;
                    end

                    OP_SUB: begin
                        alu_ctrl = 4'b0001;
                        alu_sel_b = B_REG;
                    end

                    OP_AND: begin
                        alu_ctrl = 4'b0010;
                        alu_sel_b = B_REG;
                    end

                    OP_OR: begin
                        alu_ctrl = 4'b0011;
                        alu_sel_b = B_REG;
                    end

                    OP_XOR: begin
                        alu_ctrl = 4'b0100;
                        alu_sel_b = B_REG;
                    end

                    OP_NOT: begin
                        alu_ctrl = 4'b0101;
                        alu_sel_b = B_REG;
                    end

                    OP_MUL: begin
                        alu_ctrl = 4'b0110;
                        alu_sel_b = B_REG;
                    end

                    OP_MOV: begin
                        alu_ctrl = 4'b0111;
                        alu_sel_b = B_REG;
                    end

                    OP_ADDI: begin
                        alu_ctrl = 4'b0000;
                        alu_sel_b = B_IMM;
                    end

                    OP_LD, OP_ST: begin
                        alu_ctrl = 4'b0000;
                        alu_sel_b = B_IMM;
                    end

                    default: begin
                        alu_ctrl = 4'b0000;
                        alu_sel_b = B_REG;
                    end

                endcase
            end

            // Memory read
            MEM_READ: begin
                mem_read = 1'b1;
                mdr_en   = 1'b1;
            end

            // Memory write
            MEM_WRITE: begin
                mem_write = 1'b1;
            end

            // Register writeback
            WRITEBACK: begin
                case (opcode)

                    OP_LD: begin
                        reg_write  = 1'b1;
                        mem_to_reg = 1'b1;
                    end

                    OP_ADD, OP_SUB, OP_AND, OP_OR,
                    OP_XOR, OP_NOT, OP_MUL, OP_MOV,
                    OP_ADDI: begin
                        reg_write  = 1'b1;
                        mem_to_reg = 1'b0;
                    end

                    default: begin
                        reg_write = 1'b0;
                    end

                endcase
            end

            // Conditional branch
            BRANCH: begin
                alu_ctrl = 4'b0001;
                alu_sel_b = B_REG;
                alu_en    = 1'b1;

                pc_sel   = PC_BRANCH;
                pc_write = take_branch;
            end

            // Unconditional jump
            JUMP: begin
                pc_sel   = PC_JUMP;
                pc_write = 1'b1;
            end

            // Halt
            HALT: begin
                halt = 1'b1;
            end

            default: begin
                // Default controls already assigned
            end

        endcase
    end

endmodule
