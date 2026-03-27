module stringbit(
    input  wire       clk,
    input  wire       reset,
    input  wire [3:0] btn,
    output reg  [3:0] led
);
    wire rst = ~reset;
    localparam pattern = 4'b0011;

    // ==== Mode encoding ====
    localparam MODE0 = 2'd0;  // reset
    localparam MODE1 = 2'd1;  // shift left
    localparam MODE2 = 2'd2;  // shift right
    localparam MODE3 = 2'd3;  // pause

    reg [1:0] mode;   // current mode register

    // 1-second clock enable (for 100 MHz input)
    reg [26:0] counter; // log2(100_000_000) ? 27 bits
    reg tick_1s;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 0;
            tick_1s <= 0;
        end else if (counter == 100_000_000 - 1) begin
            counter <= 0;
            tick_1s <= 1;
        end else begin
            counter <= counter + 1;
            tick_1s <= 0;
        end
    end

    always @(posedge clk) begin
        if (reset == 1) begin
            mode <= MODE0;
        end else begin
            if      (btn[0]) mode <= MODE0;
            else if (btn[1]) mode <= MODE1;
            else if (btn[2]) mode <= MODE2;
            else if (btn[3]) mode <= MODE3;
        end
    end

    always @(posedge clk) begin
        if (reset) begin
            led <= pattern;
        end else if (tick_1s) begin
            case (mode)
                MODE1: led <= {led[2:0], led[3]};   // Shift left
                MODE2: led <= {led[0], led[3:1]};   // Shift right
                MODE3: led <= led;                  // Pause
                default: led <= pattern;            // Reset pattern
            endcase
        end
    end

endmodule
