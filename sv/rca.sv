/*
  File Name: rca.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module rca #(
  parameter int WIDTH = 8
)(
  input logic [WIDTH-1:0] i_a,
  input logic [WIDTH-1:0] i_b,
  input logic             i_cin,
  output logic [WIDTH-1:0] o_sum,
  output logic             o_cout
);
  logic [WIDTH:0] carry;

  assign carry[0] = i_cin;
  assign o_cout   = carry[WIDTH];

  genvar i;
  generate
    for (i = 0; i < WIDTH; i++) begin : gen_fa
      fa u_fa (
        .i_a (i_a[i]),
        .i_b (i_b[i]),
        .i_cin (carry[i]),
        .o_sum (o_sum[i]),
        .o_cout (carry[i+1])
      );
    end
  endgenerate
endmodule