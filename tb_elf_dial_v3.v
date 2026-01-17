// tb_dial_lock_core.sv
`timescale 1ns/1ps

module tb_elf_dial;

  // Match parameters (override here if you want)
  localparam int DIAL_MAX  = 99;
  localparam int START_POS = 50;
  localparam int TARGET    = 0;
  localparam int COUNT_W   = 10;
  localparam int MOD       = DIAL_MAX + 1; // 100

  // DUT inputs
  logic       left_right;   // 0=left, 1=right
  logic [9:0] distance;
  logic       enter;
  logic       done;
  logic       reset;

  // DUT outputs
  wire [6:0] dial_pos;
  wire [COUNT_W-1:0] password;
  wire [9:0] display_value;

  // Instantiate DUT
  elf_dial #(
    .DIAL_MAX (DIAL_MAX),
    .START_POS(START_POS),
    .TARGET   (TARGET),
    .COUNT_W  (COUNT_W)
  ) dut (
    .left_right(left_right),
    .distance(distance),
    .enter(enter),
    .done(done),
    .reset(reset),
    .dial_pos(dial_pos),
    .password(password),
    .display_value(display_value)
  );

  // ----------------------------
  // Reference model state
  // ----------------------------
  int exp_pos = 0;
  int exp_pwd = 3;

  function automatic int imod(input int a);
    int r;
    begin
      r = a % MOD;
      if (r < 0) r = r + MOD;
      return r;
    end
  endfunction

  // ----------------------------
  // Helpers: pulses & checks
  // ----------------------------
  task automatic pulse_reset();
    begin
      reset = 0;
      #1 reset = 1;
      #1 reset = 0;
      #1; // allow outputs to settle

    end
  endtask

  task automatic pulse_enter(input bit dir_right, input int disp);
    int dist_mod;
    begin
      left_right = dir_right;
      distance   = disp[9:0];

      // Apply pulse
      enter = 0;
      #1 enter = 1;
      #1 enter = 0;
      #1; // allow outputs to settle
    end
  endtask

  task automatic pulse_done();
    begin
      done = 0;
      #1 done = 1;
      #1 done = 0;
      #1;

      // After done, display_value should show password[9:0]
      if (display_value !== exp_pwd[9:0]) begin
        $error("DONE display mismatch: got display=%0d exp=%0d",
               display_value, exp_pwd[9:0]);
        $fatal;
      end
    end
  endtask

 task automatic check_pwd();
    begin

      // After done, display_value should show password[9:0]
	  if (display_value !== exp_pwd[9:0]) begin
        $error("DONE display mismatch: got display=%0d exp=%0d",
               display_value, exp_pwd[9:0]);
        $fatal;
	  end else begin
		$display("Password matches expected value");
      end
    end
  endtask


  // ----------------------------
  // Test sequence
  // ----------------------------
  initial begin
    // To Open EPWave
    // ** ADD THESE TWO LINES **
    $dumpfile("dump.vcd");            // Specifies the name of the output file
    $dumpvars(0, tb_elf_dial);          // Dumps all variables in the 'testbench' scope (0 means all levels)
    
    // init
    left_right = 0;
    distance   = 0;
    enter      = 0;
    done       = 0;
    reset      = 0;

    // exp_pos = START_POS;
    exp_pwd = 0;

    $display("=== Round 1 - Starting tb_elf_dial ===");

    // 1) Reset behavior
    pulse_reset();
    

    // 2) Basic moves + wrap-around checks
    // From 50, left 10 -> 40
    pulse_enter(0, 10);
    // From 40, right 70 -> 10
    pulse_enter(1, 70);
    // Wrap: from 10, left 15 -> 95
    pulse_enter(0, 15);
    pulse_done();   
    pulse_reset();


    // 3) Explicit wrap example: left from 5 by 10 -> 95
    // Move to 5 first: from 95, right 10 -> 5
    pulse_enter(1, 10);
    // Now left 10 -> 95
    pulse_enter(0, 10);
    pulse_done();
    pulse_reset();

    // 4) Distance modulo 100 behavior: 130 behaves like 30
    // From 95, right 130 -> right 30 -> 25
    pulse_enter(1, 130);

    // 5) Hit TARGET=0 and confirm password increments
    // From 25, left 25 -> 0 (should increment)
    pulse_enter(0, 25);
    pulse_done();
    pulse_reset();

    // 6) Hitting 0 multiple times increments multiple times
    // From 0, right 0 -> 0 again (still a hit)
    pulse_enter(1, 0);
    pulse_done();
    pulse_reset();

    // 7) Done displays password
    pulse_done();

    $display("=== Round 1 - PASS: all checks succeeded. Final pos=%0d pwd=%0d display=%0d ===",
             dial_pos, password, display_value);

    #10;
    
    $display("=== Round 2 - Starting tb_elf_dial ===");
    
    pulse_reset();
    // exp_pwd = 3; 
    // Uncommenting the code above Sets exp_pwd to 3: The password to the secret entrance in Advent of Code - Day 1
    
    // Please Modify the code here as needed
    // The follwoing inputs of the dial turns are from 
    // Day 1 Advent of Code challenge
	// For example, suppose the attached document contained the following rotations:
	pulse_enter(0, 68);	// L68
	pulse_enter(0, 30);	// L30
    pulse_enter(1, 48);	// R48
    pulse_enter(0, 5);	// L5
    pulse_enter(1, 60);	// R60
    pulse_enter(0, 55);	// L55
	pulse_enter(0, 1);	// L1
    pulse_enter(0, 99);	// L99
    pulse_enter(1, 14);	// R14
    pulse_enter(0, 82);	// L82
    pulse_done();
    $display("=== Round 2: PASS: all checks succeeded. Final pos=%0d pwd=%0d display=%0d ===",
             dial_pos, password, display_value);
    
    #10;
    $finish;
  end

endmodule
