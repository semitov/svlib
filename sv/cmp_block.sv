/*
  File Name: cmp_block.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module cmp_block #(
  parameter int SLICE_W = 4
) (
  input  logic [SLICE_W-1:0] i_a,
  input  logic [SLICE_W-1:0] i_b,
  output logic               o_gt, // i_a > i_b
  output logic               o_lt, // i_a < i_b
  output logic               o_eq  // i_a == i_b
);

  logic [SLICE_W-1:0] bit_eq;
  logic [SLICE_W-1:0] bit_gt;
  logic [SLICE_W-1:0] bit_lt;

  always_comb begin
    logic eq_mask;
    logic gt_acc;
    logic lt_acc;

    eq_mask = 1'b1;
    gt_acc  = 1'b0;
    lt_acc  = 1'b0;

    for (int i = SLICE_W - 1; i >= 0; i--) begin
      bit_eq[i] = ~(i_a[i] ^ i_b[i]);
      bit_gt[i] = i_a[i] & ~i_b[i];
      bit_lt[i] = ~i_a[i] & i_b[i];

      if (eq_mask) begin
        gt_acc  = gt_acc | bit_gt[i];
        lt_acc  = lt_acc | bit_lt[i];
        eq_mask = eq_mask & bit_eq[i];
      end
    end

    o_gt = gt_acc;
    o_lt = lt_acc;
    o_eq = &bit_eq;
  end

endmodule