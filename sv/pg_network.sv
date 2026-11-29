/*
  File Name: pg_network.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module pg_network (
  input logic i_a,
  input logic i_b,
  output logic o_prop,
  output logic o_gen
);
  p_cell u_p (
    .i_a    (i_a),
    .i_b    (i_b),
    .o_prop (o_prop)
  );

  g_cell u_g (
    .i_a    (i_a),
    .i_b    (i_b),
    .o_gen  (o_gen)
  );
endmodule