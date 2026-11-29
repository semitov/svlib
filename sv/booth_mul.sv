/*
  File Name: booth_mul.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module booth_mul #(
  parameter int NBIT = 16,
  parameter int STEP = 4
) (
  input  logic                clk,
  input  logic                rst_n,
  input  logic [NBIT-1:0]     i_a,
  input  logic [NBIT-1:0]     i_b,
  output logic [(2*NBIT)-1:0] o_p
);

  localparam int PROD_WIDTH = 2 * NBIT;

  // Combinational Booth partial products
  logic [PROD_WIDTH-1:0] pp0_c, pp1_c, pp2_c, pp3_c;
  logic [PROD_WIDTH-1:0] pp4_c, pp5_c, pp6_c, pp7_c;

  // Pipeline stage 1 registers (Booth -> Wallace tree)
  logic [PROD_WIDTH-1:0] pp0_r, pp1_r, pp2_r, pp3_r;
  logic [PROD_WIDTH-1:0] pp4_r, pp5_r, pp6_r, pp7_r;

  // Combinational Wallace tree outputs
  logic [PROD_WIDTH-1:0] wallace_sum_c;
  logic [PROD_WIDTH-1:0] wallace_carry_c;

  // Pipeline stage 2 registers (Wallace tree -> Adder)
  logic [PROD_WIDTH-1:0] wallace_sum_r;
  logic [PROD_WIDTH-1:0] wallace_carry_r;

  logic cout_dummy;

  // Stage 1: Booth partial product generation
  booth #(.NBIT(NBIT)) u_booth (
    .i_a   (i_a),
    .i_b   (i_b),
    .o_pp0 (pp0_c),
    .o_pp1 (pp1_c),
    .o_pp2 (pp2_c),
    .o_pp3 (pp3_c),
    .o_pp4 (pp4_c),
    .o_pp5 (pp5_c),
    .o_pp6 (pp6_c),
    .o_pp7 (pp7_c)
  );

  // Pipeline registers 1: between Booth and Wallace tree
  register #(.WIDTH(PROD_WIDTH)) u_reg_pp0 (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(pp0_c), .o_data(pp0_r));
  register #(.WIDTH(PROD_WIDTH)) u_reg_pp1 (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(pp1_c), .o_data(pp1_r));
  register #(.WIDTH(PROD_WIDTH)) u_reg_pp2 (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(pp2_c), .o_data(pp2_r));
  register #(.WIDTH(PROD_WIDTH)) u_reg_pp3 (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(pp3_c), .o_data(pp3_r));
  register #(.WIDTH(PROD_WIDTH)) u_reg_pp4 (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(pp4_c), .o_data(pp4_r));
  register #(.WIDTH(PROD_WIDTH)) u_reg_pp5 (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(pp5_c), .o_data(pp5_r));
  register #(.WIDTH(PROD_WIDTH)) u_reg_pp6 (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(pp6_c), .o_data(pp6_r));
  register #(.WIDTH(PROD_WIDTH)) u_reg_pp7 (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(pp7_c), .o_data(pp7_r));

  // Stage 2: Wallace tree reduction
  wallace_tree #(.WIDTH(PROD_WIDTH)) u_wallace (
    .i_pp0   (pp0_r),
    .i_pp1   (pp1_r),
    .i_pp2   (pp2_r),
    .i_pp3   (pp3_r),
    .i_pp4   (pp4_r),
    .i_pp5   (pp5_r),
    .i_pp6   (pp6_r),
    .i_pp7   (pp7_r),
    .o_sum   (wallace_sum_c),
    .o_carry (wallace_carry_c)
  );

  // Pipeline registers 2: between Wallace tree and Adder
  register #(.WIDTH(PROD_WIDTH)) u_reg_sum   (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(wallace_sum_c),   .o_data(wallace_sum_r));
  register #(.WIDTH(PROD_WIDTH)) u_reg_carry (.clk(clk), .rst_n(rst_n), .i_en(1'b1), .i_data(wallace_carry_c), .o_data(wallace_carry_r));

  // Stage 3: Final carry-propagate addition via P4 adder
  adder #(
    .NBIT (PROD_WIDTH),
    .STEP (STEP)
  ) u_adder (
    .i_a    (wallace_sum_r),
    .i_b    (wallace_carry_r),
    .i_cin  (1'b0),
    .o_sum  (o_p),
    .o_cout (cout_dummy)
  );

endmodule