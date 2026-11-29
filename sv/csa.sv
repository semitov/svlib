/*
  File Name: csa.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module csa #(
  parameter int WIDTH = 8
) (
  input logic [WIDTH-1:0] i_a,
  input logic [WIDTH-1:0] i_b,
  input logic [WIDTH-1:0] i_c,
  output logic [WIDTH-1:0] o_sum,
  output logic [WIDTH-1:0] o_carry
);
  genvar i;
  generate
    for (i = 0; i < WIDTH; i++) begin : gen_csa
      fa u_fa (
        .i_a (i_a[i]),
        .i_b (i_b[i]),
        .i_cin (i_c[i]),
        .o_sum (o_sum[i]),
        .o_cout (o_carry[i])
      );
    end
  endgenerate
endmodule