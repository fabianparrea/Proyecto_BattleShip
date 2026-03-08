`timescale 1ns / 1ps

// According to what stage of the game we are on, the gui will change
    // There are four stages
    // INIT: Welcome message 
    // CONF: Player sets their pieces
    // GAME: Players take turns to play the game
    // ENDGAME: Player decides if they want to play again

module game_logic(
    input logic clk,
    input logic reset,
    input logic game_stage_change,
    input logic [31:0] data,
    
    output logic [1:0]  game_stage

    );
    
    
        
        
        // FSM in charge of following game state
        typedef enum logic[1:0]{ 
        INIT = 'b00, 
        CONF = 'b01, 
        GAME = 'b10, 
        ENDGAME = 'b11 
        } State;
        State state, next_state;
        
        
        always_comb begin: next_state_logic
            next_state = state; //default
            
            case(state)
                INIT: if(game_stage_change) next_state = CONF;
                CONF: if(game_stage_change) next_state = GAME;
                GAME: if(game_stage_change) next_state = ENDGAME;
                ENDGAME: if(game_stage_change) next_state = INIT;
            endcase
         end
         
         
         //===========================================================
         // State register (synchronous)
         //===========================================================
         always_ff @(posedge clk or posedge reset) begin
             if (reset)
                 state <= INIT;
             else
                 state <= next_state;
         end
     
         //===========================================================
         // Output logic
         //===========================================================
         assign game_stage = state;
endmodule


