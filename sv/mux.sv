/*
  File Name: mux.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module mux #(
  parameter int WIDTH = 8
)(
  input logic [WIDTH-1:0] i_a, i_b,
  input logic i_sel,
  output logic [WIDTH-1:0] o_y
);

  assign o_y = i_sel ? i_b : i_a;

endmodule
