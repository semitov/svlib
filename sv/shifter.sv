/*
  File Name: shifter.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/


`timescale 1ns / 1ps

// i_conf:
// 2'b00 -> sll (shift left logical)
// 2'b01 -> srl (shift right logical)
// 2'b10 -> sra (shift right arithmetic)
module shifter #(
  parameter int WIDTH = 32
) (
  input  logic [WIDTH-1:0] i_r1,
  input  logic [WIDTH-1:0] i_r2,
  input  logic [1:0]       i_conf,
  output logic [WIDTH-1:0] o_shift
);

  localparam int SHAMT_W = $clog2(WIDTH);

  logic             rev;
  logic             fill;
  logic [SHAMT_W-1:0] shamt;

  logic [WIDTH-1:0] din;
  logic [WIDTH-1:0] st16;
  logic [WIDTH-1:0] st8;
  logic [WIDTH-1:0] st4;
  logic [WIDTH-1:0] st2;
  logic [WIDTH-1:0] st1;

  // Input side: shamt, rev, fill and (possibly reversed) input
  always_comb begin
    shamt = i_r2[SHAMT_W-1:0];

    // Reverse bit order for left shift so all stages shift right uniformly
    rev   = (i_conf == 2'b00);

    // Fill with sign bit only for SRA (i_conf == 2'b10); 0 for SRL and SLL
    fill  = i_conf[1] & i_r1[WIDTH-1];

    for (int i = 0; i < WIDTH; i++) begin
      din[i] = rev ? i_r1[WIDTH-1-i] : i_r1[i];
    end
  end

  // Output side: undo the reversal after the last stage
  always_comb begin
    for (int i = 0; i < WIDTH; i++) begin
      o_shift[i] = rev ? st1[WIDTH-1-i] : st1[i];
    end
  end

  genvar i;
  generate
    // Stage 16
    for (i = 0; i < WIDTH; i++) begin : gen_s16
      if (i + 16 < WIDTH) begin : gen_lo16
        assign st16[i] = shamt[4] ? din[i+16] : din[i];
      end else begin : gen_hi16
        assign st16[i] = shamt[4] ? fill      : din[i];
      end
    end

    // Stage 8
    for (i = 0; i < WIDTH; i++) begin : gen_s8
      if (i + 8 < WIDTH) begin : gen_lo8
        assign st8[i] = shamt[3] ? st16[i+8] : st16[i];
      end else begin : gen_hi8
        assign st8[i] = shamt[3] ? fill      : st16[i];
      end
    end

    // Stage 4
    for (i = 0; i < WIDTH; i++) begin : gen_s4
      if (i + 4 < WIDTH) begin : gen_lo4
        assign st4[i] = shamt[2] ? st8[i+4] : st8[i];
      end else begin : gen_hi4
        assign st4[i] = shamt[2] ? fill     : st8[i];
      end
    end

    // Stage 2
    for (i = 0; i < WIDTH; i++) begin : gen_s2
      if (i + 2 < WIDTH) begin : gen_lo2
        assign st2[i] = shamt[1] ? st4[i+2] : st4[i];
      end else begin : gen_hi2
        assign st2[i] = shamt[1] ? fill     : st4[i];
      end
    end

    // Stage 1
    for (i = 0; i < WIDTH; i++) begin : gen_s1
      if (i + 1 < WIDTH) begin : gen_lo1
        assign st1[i] = shamt[0] ? st2[i+1] : st2[i];
      end else begin : gen_hi1
        assign st1[i] = shamt[0] ? fill     : st2[i];
      end
    end
  endgenerate

endmodule