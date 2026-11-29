/*
  File Name: bht.sv 
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module bht #(
  parameter int XLEN      = 32,
  parameter int ENTRIES   = 64,
  parameter logic [1:0] INIT_VAL  = 2'b01, // Weakly not-taken at reset
  localparam int IDX_BITS = $clog2(ENTRIES),
  localparam int OFF_BITS = 2
) (
  input  logic            clk,
  input  logic            rst_n,

  // Fetch prediction lookup
  input  logic [XLEN-1:0] i_pc,
  output logic            o_pred_taken,
  output logic [1:0]      o_state,

  // Branch resolution update
  input  logic            i_update_en,
  input  logic [XLEN-1:0] i_update_pc,
  input  logic            i_taken
);

  logic [1:0]          pht_q [0:ENTRIES-1];
  logic [IDX_BITS-1:0] fetch_idx;
  logic [IDX_BITS-1:0] upd_idx;
  logic [1:0]          cur_state;
  logic [1:0]          next_state;

  always_comb begin
    fetch_idx = i_pc[OFF_BITS + IDX_BITS - 1 : OFF_BITS];
    upd_idx = i_update_pc[OFF_BITS + IDX_BITS - 1 : OFF_BITS];

    cur_state = pht_q[fetch_idx];
    o_state = cur_state;
    o_pred_taken = cur_state[1]; // MSB: 1 -> taken (10, 11), 0 -> not taken (00, 01)
  end

  always_comb begin
    unique case (pht_q[upd_idx])
      2'b00:   next_state = i_taken ? 2'b01 : 2'b00;
      2'b01:   next_state = i_taken ? 2'b10 : 2'b00;
      2'b10:   next_state = i_taken ? 2'b11 : 2'b01;
      2'b11:   next_state = i_taken ? 2'b11 : 2'b10;
      default: next_state = INIT_VAL;
    endcase
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      for (int i = 0; i < ENTRIES; i++) begin
        pht_q[i] <= INIT_VAL;
      end
    end else if (i_update_en) begin
      pht_q[upd_idx] <= next_state;
    end
  end

endmodule