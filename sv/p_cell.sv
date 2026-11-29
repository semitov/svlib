/*
  File Name: p_cell.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module p_cell (
  input logic i_a,
  input logic i_b,
  output logic o_prop
);
  assign o_prop = i_a ^ i_b;
endmodule