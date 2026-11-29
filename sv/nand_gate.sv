/*
  File Name: nand_gate.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module nand_gate #(
  parameter int WIDTH = 1
)(
  input logic i_a,
  input logic i_b,
  output logic o_y
);
  assign o_y = ~(i_a & i_b);
endmodule