/*
  File Name: booth_mux.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module booth_mux #(
  parameter int WIDTH = 32
) (
  input  logic [WIDTH-1:0] i_x0,
  input  logic [WIDTH-1:0] i_x1,
  input  logic [WIDTH-1:0] i_x2,
  input  logic [WIDTH-1:0] i_x3,
  input  logic             i_zero,
  input  logic [1:0]       i_sel,
  output logic [WIDTH-1:0] o_y
);

  logic [WIDTH-1:0] sel_01, sel_23, mux_val;

  mux #(.WIDTH(WIDTH)) u_mux_01 (
    .i_a   (i_x0),
    .i_b   (i_x1),
    .i_sel (i_sel[0]),
    .o_y   (sel_01)
  );

  mux #(.WIDTH(WIDTH)) u_mux_23 (
    .i_a   (i_x2),
    .i_b   (i_x3),
    .i_sel (i_sel[0]),
    .o_y   (sel_23)
  );

  mux #(.WIDTH(WIDTH)) u_mux_sel (
    .i_a   (sel_01),
    .i_b   (sel_23),
    .i_sel (i_sel[1]),
    .o_y   (mux_val)
  );

  mux #(.WIDTH(WIDTH)) u_mux_zero (
    .i_a   (mux_val),
    .i_b   ('0),
    .i_sel (i_zero),
    .o_y   (o_y)
  );

endmodule