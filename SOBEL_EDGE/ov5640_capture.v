 module ov5640_capture (
        input  wire        pclk,
        input  wire        rst_n,
        input  wire        cam_vsync,
        input  wire        cam_href,
        input  wire [7:0]  cam_data,
        
        output reg         bram_we,
        output reg  [16:0] bram_addr,
        output reg  [15:0] bram_din
    );
    
        reg [16:0] next_addr;
        reg byte_phase;
        reg [7:0] high_byte;
    
        always @(posedge pclk or negedge rst_n) begin
            if (!rst_n) begin
                next_addr  <= 17'd0;
                byte_phase <= 1'b0;
                bram_we    <= 1'b0;
                bram_addr  <= 17'd0;
                bram_din   <= 16'd0;
            end else begin
                bram_we <= 1'b0;
    
                // VSYNC holds capture reset; next_addr tags the CURRENT pixel.
                if (cam_vsync) begin
                    next_addr  <= 17'd0;
                    bram_addr  <= 17'd0;
                    byte_phase <= 1'b0;
                end 
                else if (cam_href && next_addr < 17'd76800) begin
                    if (!byte_phase) begin
                        high_byte  <= cam_data;
                        byte_phase <= 1'b1;
                    end else begin
                        bram_din   <= {high_byte, cam_data}; // Pack into RGB565
                        bram_we    <= 1'b1;
                        byte_phase <= 1'b0;
                        bram_addr <= next_addr;
                        next_addr <= next_addr + 1'b1;
                    end
                end else begin
                    byte_phase <= 1'b0;
                end
            end
        end
    endmodule

