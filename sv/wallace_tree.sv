/*
  File Name: wallace_tree.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module wallace_tree #(
  parameter int WIDTH = 32
)(
  input  logic [WIDTH-1:0] i_pp0,
  input  logic [WIDTH-1:0] i_pp1,
  input  logic [WIDTH-1:0] i_pp2,
  input  logic [WIDTH-1:0] i_pp3,
  input  logic [WIDTH-1:0] i_pp4,
  input  logic [WIDTH-1:0] i_pp5,
  input  logic [WIDTH-1:0] i_pp6,
  input  logic [WIDTH-1:0] i_pp7,
  output logic [WIDTH-1:0] o_sum,
  output logic [WIDTH-1:0] o_carry
);

  // Level 1 intermediate signals
  logic [WIDTH-1:0] s1_1, c1_1_raw, c1_1_shift;
  logic [WIDTH-1:0] s1_2, c1_2_raw, c1_2_shift;

  // Level 2 intermediate signals
  logic [WIDTH-1:0] s2_1, c2_1_raw, c2_1_shift;
  logic [WIDTH-1:0] s2_2, c2_2_raw, c2_2_shift;

  // Level 3 intermediate signals
  logic [WIDTH-1:0] s3_1, c3_1_raw, c3_1_shift;

  // Level 4 intermediate signals
  logic [WIDTH-1:0] c4_raw;

  // Stage 1: CSA(i_pp0, i_pp1, i_pp2) and CSA(i_pp3, i_pp4, i_pp5)
  csa #(.WIDTH(WIDTH)) u_csa1_1 (
    .i_a     (i_pp0),
    .i_b     (i_pp1),
    .i_c     (i_pp2),
    .o_sum   (s1_1),
    .o_carry (c1_1_raw)
  );

  csa #(.WIDTH(WIDTH)) u_csa1_2 (
    .i_a     (i_pp3),
    .i_b     (i_pp4),
    .i_c     (i_pp5),
    .o_sum   (s1_2),
    .o_carry (c1_2_raw)
  );

  // Align carry weights for next level
  assign c1_1_shift = {c1_1_raw[WIDTH-2:0], 1'b0};
  assign c1_2_shift = {c1_2_raw[WIDTH-2:0], 1'b0};

  // Stage 2: CSA(s1_1, c1_1_shift, i_pp6) and CSA(s1_2, c1_2_shift, i_pp7)
  csa #(.WIDTH(WIDTH)) u_csa2_1 (
    .i_a     (s1_1),
    .i_b     (c1_1_shift),
    .i_c     (i_pp6),
    .o_sum   (s2_1),
    .o_carry (c2_1_raw)
  );

  csa #(.WIDTH(WIDTH)) u_csa2_2 (
    .i_a     (s1_2),
    .i_b     (c1_2_shift),
    .i_c     (i_pp7),
    .o_sum   (s2_2),
    .o_carry (c2_2_raw)
  );

  assign c2_1_shift = {c2_1_raw[WIDTH-2:0], 1'b0};
  assign c2_2_shift = {c2_2_raw[WIDTH-2:0], 1'b0};

  // Stage 3: CSA(s2_1, c2_1_shift, s2_2)
  csa #(.WIDTH(WIDTH)) u_csa3_1 (
    .i_a     (s2_1),
    .i_b     (c2_1_shift),
    .i_c     (s2_2),
    .o_sum   (s3_1),
    .o_carry (c3_1_raw)
  );

  assign c3_1_shift = {c3_1_raw[WIDTH-2:0], 1'b0};

  // Stage 4: CSA(s3_1, c3_1_shift, c2_2_shift)
  csa #(.WIDTH(WIDTH)) u_csa4_1 (
    .i_a     (s3_1),
    .i_b     (c3_1_shift),
    .i_c     (c2_2_shift),
    .o_sum   (o_sum),
    .o_carry (c4_raw)
  );

  assign o_carry = {c4_raw[WIDTH-2:0], 1'b0};

endmodule