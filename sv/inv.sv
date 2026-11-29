/*
  File Name: inv.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module inv #(
  parameter int WIDTH = 1
)(
  input  logic i_a,
  output logic o_y
);
  assign o_y = ~i_a;
endmodule