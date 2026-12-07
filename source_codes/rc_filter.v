`timescale 1ns/1ps

module rc_filter #(
    parameter real TAU_NS = 10.0,
    parameter real DT_NS  = 1.0
)(
    input  real x,
    output real y
);
    real filtered_value;
    assign y = filtered_value;

    initial begin
        filtered_value = 0.0;
    end

    always begin
        #(DT_NS);
        filtered_value = filtered_value + ((x - filtered_value) * (DT_NS / TAU_NS));
    end
endmodule
