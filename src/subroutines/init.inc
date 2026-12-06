.include "draw_initial_background.inc"


.proc init
    ; initialize velocity and scroll coordinate to 0
    LDA #$00
    STA velocity
    STA scroll_position
    STA enemy_status
    STA test_lose
    STA current_nametable
    STA score
    STA frame_counter
    STA difficulty_increase_accumulator
    LDA #initial_scroll_speed
    STA scroll_speed
    ; LDA #difficulty_inc_th
    ; STA difficulty_increase_threshold
    
    ; write palettes
    LDX PPUSTATUS
    LDX #$3f
    STX PPUADDR
    LDX #$00
    STX PPUADDR
    load_palettes:
        LDA palettes,X
        STA PPUDATA
        INX
        CPX #$20
        BNE load_palettes
    JSR draw_initial_background
    JSR initialize_multiplication_game
    JSR setup_score
    JSR init_player
    JSR temp_init_enemies
    vblankwait:       ; wait for another vblank before continuing
        BIT PPUSTATUS
        BPL vblankwait
    
    LDA #%10001000 ; turn on NMIs, sprites use second pattern table
    STA PPUCTRL
    LDA #%00011110  ; turn on screen
    STA PPUMASK
    RTS
.endproc