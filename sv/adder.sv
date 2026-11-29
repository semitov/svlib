/*
  File Name: adder.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module adder #(
  parameter int NBIT = 32,
  parameter int STEP = 4
) (
  input  logic [NBIT-1:0] i_a,
  input  logic [NBIT-1:0] i_b,
  input  logic            i_cin,
  output logic [NBIT-1:0] o_sum,
  output logic            o_cout
);

  localparam int NUM_BLOCKS = NBIT / STEP;

  logic [NUM_BLOCKS-1:0] cg_carry;

  carry_generator #(
    .NBIT (NBIT),
    .STEP (STEP)
  ) u_carry_gen (
    .i_a     (i_a),
    .i_b     (i_b),
    .i_cin   (i_cin),
    .o_carry (cg_carry)
  );

  genvar b;
  generate
    for (b = 0; b < NUM_BLOCKS; b++) begin : gen_csl_blocks
      logic block_cin;

      if (b == 0) begin : gen_first_block
        assign block_cin = i_cin;
      end else begin : gen_other_blocks
        assign block_cin = cg_carry[b-1];
      end

      csl #(
        .WIDTH (STEP)
      ) u_csl (
        .i_a    (i_a[(b*STEP) +: STEP]),
        .i_b    (i_b[(b*STEP) +: STEP]),
        .i_cin  (block_cin),
        .o_sum  (o_sum[(b*STEP) +: STEP]),
        .o_cout ()
      );
    end
  endgenerate

  assign o_cout = cg_carry[NUM_BLOCKS-1];

endmodule