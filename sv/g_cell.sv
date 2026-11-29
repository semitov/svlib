/*
  File Name: g_cell.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module g_cell (
  input logic i_a,
  input logic i_b,
  output logic o_gen
);
  assign o_gen = i_a & i_b;
endmodule