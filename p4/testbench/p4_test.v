module p4_test;

	// Inputs
	reg clk;
	reg reset;

	// Instantiate the Unit Under Test (UUT)
	mips uut (
		.clk(clk), 
		.reset(reset)
	);

	initial begin
		// Initialize Inputs
		clk = 0;
		reset = 1;

		#20;
		reset = 0;

		#2000;
		$finish;
	end

	always #5 clk = ~clk;
      
endmodule