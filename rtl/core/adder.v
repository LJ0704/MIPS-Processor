/*
@Description : This module is used for adder circuit. It takes in 2 inputs a and b and gives output y
@Author : Likhita Jonnakuti
@Date : 11/15/2026
@Reference : In class Homework
*/

module adder(input wire [31:0] a, b,
             output wire [31:0] y);
				 
		assign y = a + b;
		
endmodule