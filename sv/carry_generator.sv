/*
  File Name: carry_generator.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module carry_generator #(
  parameter int NBIT = 32,
  parameter int STEP = 4
) (
  input  logic [NBIT-1:0]          i_a,
  input  logic [NBIT-1:0]          i_b,
  input  logic                     i_cin,
  output logic [(NBIT/STEP)-1:0]   o_carry
);

  localparam int NUM_STAGES = $clog2(NBIT);
  localparam int NUM_BLOCKS = NBIT / STEP;

  // Bit-level initial propagate and generate
  logic [NBIT-1:0] p_bit;
  logic [NBIT-1:0] g_bit;

  // Prefix tree levels: stage 0 holds initial bit P/G,
  // stage s holds group P/G over span 2**s ending at bit i
  /* verilator lint_off UNOPTFLAT */
  logic [NBIT-1:0] p_tree [0:NUM_STAGES];
  logic [NBIT-1:0] g_tree [0:NUM_STAGES];
  /* verilator lint_on UNOPTFLAT */

  genvar i, s;
  generate
    // Step 0: bit-level P and G generation
    for (i = 0; i < NBIT; i++) begin : gen_pg_init
      pg_network u_pg_init (
        .i_a    (i_a[i]),
        .i_b    (i_b[i]),
        .o_prop (p_bit[i]),
        .o_gen  (g_bit[i])
      );
    end

    // Incorporate initial carry-in into bit 0 generate:
    // G_0 = g_0 + p_0 * cin
    g_general u_g_cin (
      .i_g_ik      (g_bit[0]),
      .i_p_ik      (p_bit[0]),
      .i_g_km1_j   (i_cin),
      .o_g_ij      (g_tree[0][0])
    );
    assign p_tree[0][0] = p_bit[0];

    for (i = 1; i < NBIT; i++) begin : gen_stage0_copy
      assign p_tree[0][i] = p_bit[i];
      assign g_tree[0][i] = g_bit[i];
    end

    // Parallel prefix tree (Kogge-Stone style prefix update)
    for (s = 1; s <= NUM_STAGES; s++) begin : gen_prefix_stage
      localparam int SPAN = 1 << (s - 1);

      for (i = 0; i < NBIT; i++) begin : gen_prefix_node
        if (i >= SPAN) begin : gen_combine
          pg_general u_pg_node (
            .i_p_ik    (p_tree[s-1][i]),
            .i_g_ik    (g_tree[s-1][i]),
            .i_p_km1_j (p_tree[s-1][i-SPAN]),
            .i_g_km1_j (g_tree[s-1][i-SPAN]),
            .o_p_ij    (p_tree[s][i]),
            .o_g_ij    (g_tree[s][i])
          );
        end else begin : gen_pass
          assign p_tree[s][i] = p_tree[s-1][i];
          assign g_tree[s][i] = g_tree[s-1][i];
        end
      end
    end

    // Extract carries at multiples of STEP for CSL blocks 1 .. (NUM_BLOCKS-1)
    // o_carry[0] -> carry into block 1 (bit STEP-1)
    // ...
    // o_carry[NUM_BLOCKS-2] -> carry into last CSL block
    // o_carry[NUM_BLOCKS-1] -> overall carry out (bit NBIT-1)
    for (i = 0; i < NUM_BLOCKS; i++) begin : gen_carry_out
      localparam int BIT_IDX = ((i + 1) * STEP) - 1;
      assign o_carry[i] = g_tree[NUM_STAGES][BIT_IDX];
    end
  endgenerate

endmodule