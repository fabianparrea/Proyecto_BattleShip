module pc#(
    parameter N = 32
)(  input logic clk,
    input logic reset,
    input logic [N-1:0] pc_in,
    output logic [N-1:0] pc_out);

// asynchronous reset
always_ff @(posedge clk, posedge reset)
    if (reset) pc_out <= {N{1'b0}};
    else pc_out <= pc_in;
endmodule
