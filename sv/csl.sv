/*
  File Name: csl.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module csl #(
  parameter int WIDTH = 4
)(
  input  logic [WIDTH-1:0] i_a,
  input  logic [WIDTH-1:0] i_b,
  input  logic             i_cin,
  output logic [WIDTH-1:0] o_sum,
  output logic             o_cout
);
  logic [WIDTH-1:0] sum_0, sum_1;
  logic             cout_0, cout_1;

  rca #(.WIDTH(WIDTH)) u_rca_0 (
    .i_a    (i_a),
    .i_b    (i_b),
    .i_cin  (1'b0),
    .o_sum  (sum_0),
    .o_cout (cout_0)
  );

  rca #(.WIDTH(WIDTH)) u_rca_1 (
    .i_a    (i_a),
    .i_b    (i_b),
    .i_cin  (1'b1),
    .o_sum  (sum_1),
    .o_cout (cout_1)
  );

  mux #(.WIDTH(WIDTH)) u_mux_sum (
    .i_a   (sum_0),
    .i_b   (sum_1),
    .i_sel (i_cin),
    .o_y   (o_sum)
  );

  mux #(.WIDTH(1)) u_mux_cout (
    .i_a   (cout_0),
    .i_b   (cout_1),
    .i_sel (i_cin),
    .o_y   (o_cout)
  );
endmodule