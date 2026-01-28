// Description: Program counter for 8-Bit processor, modified from NayanaBannur/8-bit-RISC-Processor to support parameterized width

module ctrl_ProgCtr #(parameter PROG_CTR_WID=10) (
    input clk,
    input reset,
    input branch_taken_EX,
    input [PROG_CTR_WID-1:0] nxt_prog_ctr_EX,
    input stall_pc,                          // Stall signal from hazard detection unit

    output reg [PROG_CTR_WID-1:0] prog_ctr
);
    always @(posedge clk)
	begin
	    if (reset == 1'b1)
		begin
	        prog_ctr <= 10'b0;
		end 
		else begin
			if (stall_pc == 1'b1)
			begin
				// Hold PC when stall signal is asserted
				prog_ctr <= prog_ctr;
			end
			else if (branch_taken_EX == 1) //update in store res stage
			begin                             
					prog_ctr <= nxt_prog_ctr_EX;
			end else
			begin
					prog_ctr <= prog_ctr + 1'b1;
			end
		end
	end
endmodule