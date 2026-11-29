/*
  File Name: logicals.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module logicals #(
  parameter int WIDTH = 32
) (
  input  logic             i_s0,
  input  logic             i_s1,
  input  logic             i_s2,
  input  logic             i_s3,
  input  logic [WIDTH-1:0] i_a,
  input  logic [WIDTH-1:0] i_b,
  output logic [WIDTH-1:0] o_y
);

  logic [WIDTH-1:0] s0_vec, s1_vec, s2_vec, s3_vec;
  logic [WIDTH-1:0] not_a, not_b;
  logic [WIDTH-1:0] term0, term1, term2, term3;
  logic [WIDTH-1:0] nand0, nand1, nand2, nand3;
  logic [WIDTH-1:0] nand_all;

  assign s0_vec = {WIDTH{i_s0}};
  assign s1_vec = {WIDTH{i_s1}};
  assign s2_vec = {WIDTH{i_s2}};
  assign s3_vec = {WIDTH{i_s3}};

  assign not_a = ~i_a;
  assign not_b = ~i_b;

  assign term0 = s0_vec & not_a & not_b;
  assign term1 = s1_vec & not_a & i_b;
  assign term2 = s2_vec & i_a & not_b;
  assign term3 = s3_vec & i_a & i_b;

  assign nand0 = ~term0;
  assign nand1 = ~term1;
  assign nand2 = ~term2;
  assign nand3 = ~term3;

  assign nand_all = nand0 & nand1 & nand2 & nand3;
  assign o_y = ~nand_all;
endmodule