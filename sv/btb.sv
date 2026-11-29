/*
  File Name: btb.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module btb #(
  parameter int XLEN       = 32,
  parameter int ENTRIES    = 64,
  localparam int IDX_BITS  = $clog2(ENTRIES),
  localparam int OFF_BITS  = 2,
  localparam int TAG_BITS  = XLEN - IDX_BITS - OFF_BITS
) (
  input  logic              clk,
  input  logic              rst_n,

  // Fetch lookup interface
  input  logic [XLEN-1:0]   i_pc,
  output logic              o_hit,
  output logic [XLEN-1:0]   o_target_pc,

  // Update / resolution interface
  input  logic              i_update_en,
  input  logic [XLEN-1:0]   i_update_pc,
  input  logic [XLEN-1:0]   i_update_target_pc
);

  logic [ENTRIES-1:0]  valid_q;
  logic [TAG_BITS-1:0] tag_q    [0:ENTRIES-1];
  logic [XLEN-1:0]     target_q [0:ENTRIES-1];

  logic [IDX_BITS-1:0] fetch_idx;
  logic [TAG_BITS-1:0] fetch_tag;

  logic [IDX_BITS-1:0] upd_idx;
  logic [TAG_BITS-1:0] upd_tag;

  always_comb begin
    fetch_idx = i_pc[OFF_BITS + IDX_BITS - 1 : OFF_BITS];
    fetch_tag = i_pc[XLEN-1 : OFF_BITS + IDX_BITS];

    upd_idx = i_update_pc[OFF_BITS + IDX_BITS - 1 : OFF_BITS];
    upd_tag = i_update_pc[XLEN-1 : OFF_BITS + IDX_BITS];

    o_hit = valid_q[fetch_idx] && (tag_q[fetch_idx] == fetch_tag);
    o_target_pc = o_hit ? target_q[fetch_idx] : '0;
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      valid_q <= '0;
      for (int i = 0; i < ENTRIES; i++) begin
        tag_q[i] <= '0;
        target_q[i] <= '0;
      end
    end else if (i_update_en) begin
      valid_q[upd_idx] <= 1'b1;
      tag_q[upd_idx] <= upd_tag;
      target_q[upd_idx] <= i_update_target_pc;
    end
  end

endmodule