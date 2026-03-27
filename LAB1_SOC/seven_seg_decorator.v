`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/29/2025 10:16:04 AM
// Design Name: 
// Module Name: seven_seg_decorator
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module seven_seg_decorator (
    input wire clk,             // System clock (e.g., 100MHz)
    input wire rst_n,           // Active-low asynchronous reset
    input wire effect_select,   // 0 = Scroll, 1 = Bounce
    output reg [15:0] bcd_out   // 4x 4-bit BCD output [D3, D2, D1, D0]
);

    // --- Parameters ---
    
    // Set your FPGA's clock frequency (e.g., 100 MHz for Arty Z7)
    parameter CLK_FREQ = 100_000_000;
    
    // Set how many times the display shifts per second
    parameter SHIFT_SPEED_HZ = 2; // Shift 2 times per second
    
    // Counter limit for the clock divider
    localparam DIV_COUNT = CLK_FREQ / SHIFT_SPEED_HZ;

    // --- BCD Constants ---
    localparam BCD_2     = 4'b0010;
    localparam BCD_5     = 4'b0101;
    localparam BCD_BLANK = 4'hF;    // Use 'F' (or any value > 9) for blank

    // --- Display Position Definitions ---
    // These represent the 16-bit BCD output for each state
    localparam POS_LEFT  = {BCD_2, BCD_5, BCD_BLANK, BCD_BLANK}; // "25__"
    localparam POS_MID   = {BCD_BLANK, BCD_2, BCD_5, BCD_BLANK}; // "_25_"
    localparam POS_RIGHT = {BCD_BLANK, BCD_BLANK, BCD_2, BCD_5}; // "__25"
    localparam POS_ALL_BLANK = 16'hFFFF;

    // --- Internal Signals ---
    reg [$clog2(DIV_COUNT)-1:0] clk_counter = 0;
    wire tick; // Pulse signal, high for one clock cycle at SHIFT_SPEED_HZ
    
    reg [1:0] state = 0;       // 3 states for position: 0=LEFT, 1=MID, 2=RIGHT
    reg direction = 0;     // For bounce effect: 0=Right, 1=Left

    // --- Clock Divider ---
    // Generates a single-cycle 'tick' pulse at the SHIFT_SPEED_HZ rate
    assign tick = (clk_counter == DIV_COUNT - 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            clk_counter <= 0;
        end else if (tick) begin
            clk_counter <= 0;
        end else begin
            clk_counter <= clk_counter + 1;
        end
    end

    // --- State Machine (Animation Logic) ---
    // This block calculates the next state on every 'tick'
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= 0;      // Default to LEFT position
            direction <= 0;  // Default to moving right
        end else if (tick) begin
            if (effect_select == 1'b0) begin
                // Effect 1: Scroll L-to-R, wrap around
                // States: 0 -> 1 -> 2 -> 0 ...
                if (state == 2'b10) begin
                    state <= 2'b00;
                end else begin
                    state <= state + 1;
                end
                
            end else begin
                // Effect 2: Bounce (Ping-Pong)
                if (direction == 1'b0) begin 
                    // Moving Right: 0 -> 1 -> 2
                    if (state == 2'b10) begin  // Hit right edge
                        direction <= 1'b1;     // Change to move left
                        state <= 2'b01;        // Move to MID
                    end else begin
                        state <= state + 1;
                    end
                end else begin 
                    // Moving Left: 2 -> 1 -> 0
                    if (state == 2'b00) begin  // Hit left edge
                        direction <= 1'b0;     // Change to move right
                        state <= 2'b01;        // Move to MID
                    end else begin
                        state <= state - 1;
                    end
                end
            end
        end
    end

    // --- Combinational Output Logic ---
    // Assigns the 16-bit BCD output based on the *current* state
    always @(*) begin
        case (state)
            2'b00:   bcd_out = POS_LEFT;  // "25__"
            2'b01:   bcd_out = POS_MID;   // "_25_"
            2'b10:   bcd_out = POS_RIGHT; // "__25"
            default: bcd_out = POS_ALL_BLANK;
        endcase
    end

endmodule
