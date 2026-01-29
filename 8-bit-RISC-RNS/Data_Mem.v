//Description: Data memory with 16-bit address space, byte addressable. 
//              Output is registered for pipelining (adds 1 cycle latency)

module Data_Mem (
    input clk, reset,
	input [15:0] data_op_addr,
    input [7:0] datamem_wr_data, // { [7:0] Domain1, [7:0] Domain2, ... }
	input read_from_mem,
	input store_to_mem,
                                    
	output reg [7:0] dmem_dout   // { [7:0] Domain1, [7:0] Domain2 } - NOW REGISTERED
);
	// Memory array for synthesizable RTL (removed Xilinx IP dependency)
    reg [7:0] memory_file [0:65535]; // 64Kbyte memory

    // Registered memory output - adds 1 cycle latency but allows faster clock
    always @(posedge clk)
    begin
        if (read_from_mem)
            dmem_dout <= memory_file[data_op_addr];
        // Otherwise, hold previous value (registered output)
    end
    
    // Synchronous writes
    always @(posedge clk)
    begin
        if (store_to_mem)
            memory_file[data_op_addr] <= datamem_wr_data;
    end

endmodule