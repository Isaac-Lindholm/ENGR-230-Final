Final project code

// I made pacman but for pacman I used my face and for the ball I used a imported image of a burger

`timescale 1ns / 1ps


module Clk_divider(
    input clk,
    input reset,
    output pixel_clk,
    input move_pulse
    );
    reg [20:0] move_counter;
    reg [1:0] pixel_counter;
    
   always@(posedge clk) begin
    if(reset == 1) begin
    move_counter <=0;
    end
    else if ( move_counter == 1666666) begin
    move_counter <= 0;
    end
    else begin
    move_counter <= move_counter +1;
    end
    end
    
    always@(posedge clk) begin
    if(reset ==1) begin
    pixel_counter <= 0;
    end
    else if ( pixel_counter == 3) begin
    pixel_counter <= 0;
    end
    else begin
    pixel_counter <= pixel_counter +1;
    end
    end 
    
    assign pixel_clk = pixel_counter[1];
    assign move_pulse = (move_counter == 1666666);
    
endmodule

`timescale 1ns / 1ps

module Clock_Divider_TestB;

    reg clk;
    reg reset;

    wire pixel_clk;
    wire move_pulse;

    Clk_divider CUT(
        .clk(clk),
        .reset(reset),
        .pixel_clk(pixel_clk),
        .move_pulse(move_pulse)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        #20;
        reset = 0;

        #200;

        $finish;
    end

endmodule`timescale 1ns / 1ps



module backround(
    input clk,
    input reset,
    input color_pulse,
    output reg [11:0] bg_color
    );
   
    reg [1:0] color_count;
    always @(posedge clk) begin
        if (reset == 1) begin
            color_count <= 0;
        end
        else if (color_pulse == 1) begin
            color_count <= color_count + 1;
        end
    end
   
    always @(*) begin
    case (color_count)
    2'b00: bg_color = 12'b000; /// black
    2'b01: bg_color = 12'hF00; // red
    2'b10: bg_color = 12'h0F0; // green
    2'b11: bg_color = 12'h00F; // blue
    default: bg_color = 12'h000; // defualt black
    endcase
    end
   
   
endmodule

`timescale 1ns / 1ps
////


module Backround_TestB();

 reg clk;
    reg reset;
    reg color_pulse;

    wire [11:0] bg_color;

    backround CUT(
        .clk(clk),
        .reset(reset),
        .color_pulse(color_pulse),
        .bg_color(bg_color)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        color_pulse = 0;

        #20;
        reset = 0;

        #20;
        color_pulse = 1;
        #10;
        color_pulse = 0;

        #20;
        color_pulse = 1;
        #10;
        color_pulse = 0;

        #20;
        color_pulse = 1;
        #10;
        color_pulse = 0;

        #20;
        color_pulse = 1;
        #10;
        color_pulse = 0;

        #20;
        $finish;
    end

endmodule
 `timescale 1ns / 1ps

module Graphic(
    input [9:0] pixel_x,
    input [9:0] pixel_y,
    input [9:0] pac_x,
    input [9:0] pac_y,
    input [9:0] burger_x,
    input [9:0] burger_y,
    input [1:0] direction,
    input [11:0] bg_color,
    input initials_on,
    input video_on,

    output reg [3:0] vgaRed,
    output reg [3:0] vgaGreen,
    output reg [3:0] vgaBlue
    );

    // Face wires
    wire inside_face;
    wire [9:0] face_x;
    wire [9:0] face_y;
    wire [11:0] face_address;
    wire [12:0] face_pixel;

    // Burger wires
    wire inside_burger;
    wire [9:0] burger_local_x;
    wire [9:0] burger_local_y;
    wire [9:0] burger_address;
    wire [12:0] burger_pixel;

    // Face location
    assign inside_face =
        (pixel_x >= pac_x) &&
        (pixel_x < pac_x + 64) &&
        (pixel_y >= pac_y) &&
        (pixel_y < pac_y + 64);

    assign face_x = pixel_x - pac_x;
    assign face_y = pixel_y - pac_y;

    assign face_address = {face_y[5:0], face_x[5:0]};

    // Face image
    Face_ROM U1(
        .address(face_address),
        .face_pixel(face_pixel)
    );

    // Burger location
    assign inside_burger =
        (pixel_x >= burger_x) &&
        (pixel_x < burger_x + 32) &&
        (pixel_y >= burger_y) &&
        (pixel_y < burger_y + 32);

    assign burger_local_x = pixel_x - burger_x;
    assign burger_local_y = pixel_y - burger_y;

    assign burger_address =
        {burger_local_y[4:0], burger_local_x[4:0]};

    // Burger image
    Burger_ROM U2(
        .address(burger_address),
        .burger_pixel(burger_pixel)
    );

    // Display graphics
    always @(*) begin

        // Outside visible screen
        if (video_on == 0) begin
            vgaRed = 0;
            vgaGreen = 0;
            vgaBlue = 0;
        end

        // Display face
        else if (inside_face && face_pixel[12]) begin
            vgaRed = face_pixel[11:8];
            vgaGreen = face_pixel[7:4];
            vgaBlue = face_pixel[3:0];
        end

        // Display burger
        else if (inside_burger && burger_pixel[12]) begin
            vgaRed = burger_pixel[11:8];
            vgaGreen = burger_pixel[7:4];
            vgaBlue = burger_pixel[3:0];
        end

        // Display background
        else begin
            vgaRed = bg_color[11:8];
            vgaGreen = bg_color[7:4];
            vgaBlue = bg_color[3:0];
        end

    end

endmodule
`timescale 1ns / 1ps

module Graphics_TestB();

    reg [11:0] bg_color;
    reg video_on;

    wire [3:0] vgaRed;
    wire [3:0] vgaGreen;
    wire [3:0] vgaBlue;

    Graphic CUT(
        .pixel_x(10'd0),
        .pixel_y(10'd0),
        .pac_x(10'd0),
        .pac_y(10'd0),
        .direction(2'b00),
        .initials_on(1'b0),
        .bg_color(bg_color),
        .video_on(video_on),
        .vgaRed(vgaRed),
        .vgaGreen(vgaGreen),
        .vgaBlue(vgaBlue)
    );

    initial begin
        video_on = 1;
        bg_color = 12'h000; // Black

        #20;
        bg_color = 12'hF00; // Red

        #20;
        bg_color = 12'h0F0; // Green

        #20;
        bg_color = 12'h00F; // Blue

        #20;
        video_on = 0;

        #20;
        video_on = 1;

        #20;
        $finish;
    end

endmodule

`timescale 1ns / 1ps

module vga_controller(
    input pixel_clk,
    input reset,
    output reg [9:0] pixel_x,
    output reg [9:0] pixel_y,
    output HS,
    output VS,
    output video_on
    );
   
    always@ (posedge pixel_clk or posedge reset) begin
    if ( reset == 1) begin
    pixel_x <= 0;
    end
    else if (pixel_x == 799) begin
    pixel_x <= 0;
    end
    else begin
    pixel_x <= pixel_x +1;
    end
    end
   
    always@ ( posedge pixel_clk or posedge reset) begin
    if (reset ==1) begin
    pixel_y <= 0;
    end
    else if ( pixel_x == 799) begin
    if ( pixel_y == 524) begin
    pixel_y <= 0;
    end
    else begin
    pixel_y <= pixel_y +1;
    end
    end
    end
   
    assign HS = !((pixel_x >= 656) && ( pixel_x < 752));
   
    assign VS = !(( pixel_y >= 490) && ( pixel_y < 492));  
   
    assign video_on = ((pixel_x < 640) && ( pixel_y < 480));

endmodule

`timescale 1ns / 1ps



module vga_controller_TestB();

 reg pixel_clk;
    reg reset;

    wire [9:0] pixel_x;
    wire [9:0] pixel_y;
    wire HS;
    wire VS;
    wire video_on;

    vga_controller CUT(
        .pixel_clk(pixel_clk),
        .reset(reset),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),
        .HS(HS),
        .VS(VS),
        .video_on(video_on)
    );

    always #0.002 pixel_clk = ~pixel_clk;

    initial begin
        pixel_clk = 0;
        reset = 1;

        #80;
        reset = 0;

        #1920;

        $finish;
    end


endmodule

`timescale 1ns / 1ps



module Button_debouncer(
    input clk,
    input reset,
    input btnC,
    output color_pulse
    );
    
    reg[19:0] debounce_counter;
    reg btn_sync1;
    reg btn_sync2;
    reg stable_button;
    reg previous_button;
    
    always @(posedge clk) begin
    if ( reset ==1) begin
    btn_sync1 <= 0;
    btn_sync2 <= 0;
    end
    else begin
    btn_sync1 <= btnC;
    btn_sync2 <= btn_sync1;
    end
    end
    
    always @(posedge clk) begin
    if ( reset == 1) begin
    debounce_counter <= 0;
    stable_button <= 0;
    end
    else if ( btn_sync2 == stable_button ) begin
    debounce_counter <= 0;
    end
    else if ( debounce_counter == 999999) begin
    stable_button<= btn_sync2;
    debounce_counter <= 0;
    end
    else begin
    debounce_counter <= debounce_counter +1;
    end
    end
    
    always @(posedge clk) begin
    if ( reset ==1) begin
    previous_button <= 0;
    end
    else begin
    previous_button <= stable_button;
    end
    end
    
    assign color_pulse = stable_button && !previous_button;
    
    
    
endmodule

`timescale 1ns / 1ps


module Button_debouncer_TestB();

    reg clk;
    reg reset;
    reg btnC;
    wire color_pulse;
    
    Button_debouncer CUT(
    .clk(clk),
    .reset(reset),
    .btnC(btnC),
    .color_pulse(color_pulse)
    );
    
    always #5 clk = ~clk;
    
    initial begin
    
    clk =0;
    reset =1;
    btnC =0;
    
    #20;
    reset =0;
    
    #20;
    btnC =1;
    #10;
    btnC =0;
    #10;
    btnC = 1;
    
    #120;
    btnC =0;
    
    #100;
    btnC = 1;
    
    #100;
    btnC = 0;
    
    #100;
    $finish;
    end



endmodule

`timescale 1ns / 1ps



module Main_Pacman(
    input clk,
    input reset,
    input btnC,
    input btnU,
    input btnD,
    input btnL,
    input btnR,
    output HS,
    output VS,
    output [3:0]vgaRed,
    output [3:0] vgaGreen,
    output [3:0] vgaBlue
    );
    wire [9:0] pac_x;
    wire [9:0] pac_y;
    wire [1:0] direction;
    wire moving;
    wire pixel_clk;
    wire move_pulse;
    wire [9:0] pixel_x;
    wire [9:0] pixel_y;
    wire video_on;
    wire color_pulse;
    wire [11:0] bg_color;
    wire [9:0] burger_x;
    wire [9:0] burger_y;
    
    Clk_divider U1(
    .clk(clk),
    .reset(reset),
    .pixel_clk(pixel_clk),
    .move_pulse(move_pulse)
    );
    
    backround U2 (
    .clk(clk),
    .reset(reset),
    .color_pulse(color_pulse),
    .bg_color(bg_color)
    );
    
    Graphic U3(
    
    .pixel_x(pixel_x),
    .pixel_y(pixel_y),
    .pac_x(pac_x),
    .pac_y(pac_y),
    .direction(direction),
    .bg_color(bg_color),
    .initials_on(1'b0),
    .video_on(video_on),
    .vgaRed(vgaRed),
    .vgaBlue(vgaBlue),
    .burger_x(burger_x),
    .burger_y(burger_y),
    .vgaGreen(vgaGreen)
    );
    
    vga_controller U4 (
    .pixel_clk(pixel_clk),
    .reset(reset),
    .pixel_x(pixel_x),
    .pixel_y(pixel_y),
    .HS(HS),
    .VS(VS),
    .video_on(video_on)
    );
    
    Button_debouncer U5 (
    .clk(clk),
    .reset(reset),
    .btnC(btnC),
    .color_pulse(color_pulse)
    );
    
    Direction U6(
        .clk(clk),
        .reset(reset),
        .btnU(btnU),
        .btnD(btnD),
        .btnL(btnL),
        .btnR(btnR),
        .direction(direction),
        .moving(moving)
    );
    
    Position U7(
        .clk(clk),
        .reset(reset),
        .move_pulse(move_pulse),
        .moving(moving),
        .direction(direction),
        .pac_x(pac_x),
        .pac_y(pac_y)
    );
    Burger_Position U8(
        .clk(clk),
        .reset(reset),
        .pac_x(pac_x),
        .pac_y(pac_y),
        .burger_x(burger_x),
        .burger_y(burger_y)
    );
    
endmodule

`timescale 1ns / 1ps

module Main_Pacman_TestB();

    reg clk;
    reg reset;
    reg btnC;

    wire HS;
    wire VS;
    wire [3:0] vgaRed;
    wire [3:0] vgaGreen;
    wire [3:0] vgaBlue;

    Main_Pacman CUT(
        .clk(clk),
        .reset(reset),
        .btnC(btnC),
        .HS(HS),
        .VS(VS),
        .vgaRed(vgaRed),
        .vgaGreen(vgaGreen),
        .vgaBlue(vgaBlue)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        btnC = 0;

        #20;
        reset = 0;

        // First press - Red
        #100;
        btnC = 1;
        #100;
        btnC = 0;

        // Second press - Green
        #100;
        btnC = 1;
        #100;
        btnC = 0;

        // Third press - Blue
        #100;
        btnC = 1;
        #100;
        btnC = 0;

        // Fourth press - Black
        #100;
        btnC = 1;
        #100;
        btnC = 0;

        // Test reset
        #100;
        reset = 1;

        #100;
        $finish;
    end

endmodule

`timescale 1ns / 1ps

module Face_ROM(
    input [11:0] address,
    output [12:0] face_pixel
    );

    reg [12:0] memory [0:4095];

    initial begin
        $readmemh("face_sprite.mem", memory);
    end

    assign face_pixel = memory[address];

endmodule

`timescale 1ns / 1ps

module Direction(
    input clk,
    input reset,
    input btnU,
    input btnD,
    input btnL,
    input btnR,
    output reg [1:0] direction,
    output reg moving
    );

    reg [3:0] btn_sync1;
    reg [3:0] btn_sync2;

    always @(posedge clk) begin
        if (reset == 1) begin
            btn_sync1 <= 0;
            btn_sync2 <= 0;
        end
        else begin
            btn_sync1 <= {btnU, btnD, btnL, btnR};
            btn_sync2 <= btn_sync1;
        end
    end

    always @(*) begin
        moving = 1;
        direction = 2'b00;

        if (btn_sync2[3] == 1) begin
            direction = 2'b10;
        end
        else if (btn_sync2[2] == 1) begin
            direction = 2'b11;
        end
        else if (btn_sync2[1] == 1) begin
            direction = 2'b01;
        end
        else if (btn_sync2[0] == 1) begin
            direction = 2'b00;
        end
        else begin
            moving = 0;
        end
    end

endmodule


`timescale 1ns / 1ps

module Position(
    input clk,
    input reset,
    input move_pulse,
    input moving,
    input [1:0] direction,
    output reg [9:0] pac_x,
    output reg [9:0] pac_y
    );

    always @(posedge clk) begin
        if (reset == 1) begin
            pac_x <= 288;
            pac_y <= 208;
        end
        else if (move_pulse && moving) begin

            case (direction)

                
                2'b00: begin
                    if (pac_x <= 573)
                        pac_x <= pac_x + 3;
                    else
                        pac_x <= 576;
                end                /// Should move to the right

               
                2'b01: begin
                    if (pac_x >= 3)
                        pac_x <= pac_x - 3;
                    else
                        pac_x <= 0;
                end    ///Should move to the left

              
                2'b10: begin
                    if (pac_y >= 3)
                        pac_y <= pac_y - 3;
                    else
                        pac_y <= 0;
                end   ///Should move to the up

               
                2'b11: begin
                    if (pac_y <= 413)
                        pac_y <= pac_y + 3;
                    else
                        pac_y <= 416;
                end   ///Should move to the down

            endcase
        end
    end

endmodule

`timescale 1ns / 1ps

module Burger_ROM(
    input [9:0] address,
    output [12:0] burger_pixel
    );

    reg [12:0] memory [0:1023];

    initial begin
        $readmemh("burger_sprite.mem", memory);
    end

    assign burger_pixel = memory[address];

endmodule

`timescale 1ns / 1ps

module Burger_Position(
    input clk,
    input reset,
    input [9:0] pac_x,
    input [9:0] pac_y,

    output reg [9:0] burger_x,
    output reg [9:0] burger_y
    );

    reg [15:0] random_value;

    wire collision;
    wire [9:0] next_x;
    wire [9:0] next_y;
    wire spawn_overlap;

    // Pseudorandom number generator
    always @(posedge clk) begin
        if (reset == 1) begin
            random_value <= 16'hACE1;
        end
        else begin
            random_value <= {random_value[14:0],
                random_value[15] ^
                random_value[13] ^
                random_value[12] ^
                random_value[10]};
        end
    end

    // Generate new burger coordinates
    assign next_x = random_value[8:0] + 48;
    assign next_y = random_value[15:8] + 80;

    // Detect collision with face
    assign collision =
        (pac_x < burger_x + 32) &&
        (pac_x + 64 > burger_x) &&
        (pac_y < burger_y + 32) &&
        (pac_y + 64 > burger_y);

    // Prevent burger from spawning on face
    assign spawn_overlap =
        (pac_x < next_x + 32) &&
        (pac_x + 64 > next_x) &&
        (pac_y < next_y + 32) &&
        (pac_y + 64 > next_y);

    // Update burger position
    always @(posedge clk) begin
        if (reset == 1) begin
            burger_x <= 500;
            burger_y <= 224;
        end
        else if (collision == 1) begin
            if (spawn_overlap == 1) begin
                if (pac_x < 288)
                    burger_x <= 500;
                else
                    burger_x <= 80;

                burger_y <= next_y;
            end
            else begin
                burger_x <= next_x;
                burger_y <= next_y;
            end
        end
    end

endmodule
