// Description: Memory (MEM) Pipeline stage - reads data from memory, no writeback yet
//              Writeback to registers moved to separate WB stage for pipelined memory

module PL_MEMWB #(parameter NUM_DOMAINS = 1, PROG_CTR_WID = 10) (
    input clk, reset,
    //Pipeline registers from EX
    input [NUM_DOMAINS*8 - 1:0] operation_result, // { [7:0] Domain1, [7:0] Domain2, ... }
    input [7:0] IO_read_data,
    input [0:9] EX_reg,
    input [0:4] branch_conds_EX,
    input valid_EX,                                 //Validity of instruction in EX stage

    input [7:0] dmem_dout, //data read from data memory (NOW REGISTERED from Data_Mem)

    //Outputs to WB stage
    output reg [0:3] branch_conds_MEMWB,
    output invalidate_instr,              //invalidate instruction currently in IFID
    output mem_wr_en,             
    output mem_rd_en,        
    // NOTE: reg_wr_en, wr_data, IO strobes now in outputs to WB stage
    output [NUM_DOMAINS*8 - 1:0] dmem_dout_MEMWB,  // Pass registered memory data to WB
    output [NUM_DOMAINS*8 - 1:0] operation_result_MEMWB, // Pass ALU result to WB
    output [2:0] rd_MEMWB,                         // Destination register for WB stage
    output reg_wr_en_MEMWB,                        // Register write enable for WB stage
    output [7:0] IO_read_data_MEMWB,               // I/O data to WB stage
    output inp_op_MEMWB                            // I/O input flag for WB stage
);
/*
    EX_reg signals:                 Len. | Index
    {
        store_to_mem,               (1)    [0]
        reg_wr_en,                  (1)    [1]
        save_cout,                  (1)    [2]
        invalidate_execute_instr,   (1)    [3]
        load_true,                  (1)    [4]
        invalidate_fetch_instr,     (1)    [5]
        invalidate_decode_instr,    (1)    [6]
        destination_RNS,            (1)    [7]
        outp_op,                    (1)    [8]
        inp_op                      (1)    [9]
    }
*/
    
    // Memory access control - reads happen in MEM stage
    assign invalidate_instr =   (EX_reg[3] || EX_reg[5] || EX_reg[6]);
    assign mem_wr_en =          (EX_reg[0] && !invalidate_instr && valid_EX);
    assign mem_rd_en =          (EX_reg[4] && !invalidate_instr && valid_EX);
    
    // Pass data and control to WB stage
    assign dmem_dout_MEMWB =    dmem_dout;  // Registered output from Data_Mem
    assign operation_result_MEMWB = operation_result;
    assign rd_MEMWB =           EX_reg[7:9]; // Assuming rd is in bits 7:9 of EX_reg
    assign reg_wr_en_MEMWB =    (EX_reg[1] && !invalidate_instr && valid_EX);
    assign IO_read_data_MEMWB = IO_read_data;
    assign inp_op_MEMWB =       EX_reg[9];

    always @(posedge clk)
	begin                                
        if (reset == 1'b1)                     
        begin
            branch_conds_MEMWB <=  4'b0;
        end
        else begin
            branch_conds_MEMWB <=  4'b0; //reset branch conditions
            if ((EX_reg[2] && !invalidate_instr) == 1'b1)
                branch_conds_MEMWB[3] <=  branch_conds_EX[3];

            if ((branch_conds_EX[4] && !invalidate_instr) == 1'b1) //if compare_true && not invalidate_instr
            begin
                branch_conds_MEMWB[0] <=  branch_conds_EX[0];
                branch_conds_MEMWB[1] <=  branch_conds_EX[1];
                branch_conds_MEMWB[2] <=  branch_conds_EX[2];
            end
        end
	end
endmodule