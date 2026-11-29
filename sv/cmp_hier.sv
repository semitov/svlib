/*
  File Name: cmp_hier.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module cmp_hier #(
  parameter int WIDTH   = 32,
  parameter int SLICE_W = 4
) (
  input  logic [WIDTH-1:0] i_a,
  input  logic [WIDTH-1:0] i_b,
  output logic             o_gt, // i_a > i_b
  output logic             o_lt, // i_a < i_b
  output logic             o_eq  // i_a == i_b
);

  localparam int NUM_BLOCKS = WIDTH / SLICE_W;

  logic [NUM_BLOCKS-1:0] blk_gt;
  logic [NUM_BLOCKS-1:0] blk_lt;
  logic [NUM_BLOCKS-1:0] blk_eq;

  // Prefix chains starting from the most significant block (index NUM_BLOCKS-1)
  logic [NUM_BLOCKS-1:0] gt_chain;
  logic [NUM_BLOCKS-1:0] lt_chain;
  logic [NUM_BLOCKS-1:0] eq_chain;

  genvar b;
  generate
    for (b = 0; b < NUM_BLOCKS; b++) begin : gen_slices
      cmp_block #(.SLICE_W(SLICE_W)) u_slice (
        .i_a  (i_a[(b*SLICE_W) +: SLICE_W]),
        .i_b  (i_b[(b*SLICE_W) +: SLICE_W]),
        .o_gt (blk_gt[b]),
        .o_lt (blk_lt[b]),
        .o_eq (blk_eq[b])
      );
    end
  endgenerate

  always_comb begin
    localparam int MSB_BLK = NUM_BLOCKS - 1;

    gt_chain[MSB_BLK] = blk_gt[MSB_BLK];
    lt_chain[MSB_BLK] = blk_lt[MSB_BLK];
    eq_chain[MSB_BLK] = blk_eq[MSB_BLK];

    for (int k = MSB_BLK - 1; k >= 0; k--) begin
      gt_chain[k] = gt_chain[k+1] | (eq_chain[k+1] & blk_gt[k]);
      lt_chain[k] = lt_chain[k+1] | (eq_chain[k+1] & blk_lt[k]);
      eq_chain[k] = eq_chain[k+1] & blk_eq[k];
    end

    o_gt = gt_chain[0];
    o_lt = lt_chain[0];
    o_eq = eq_chain[0];
  end

endmodule