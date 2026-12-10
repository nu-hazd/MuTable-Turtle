.include "constants.inc"
.segment "ZEROPAGE"
.importzp score, frame_counter,current_nametable, scroll_position, scroll_speed
.importzp player_x, player_y, velocity, gravity_negation, gravity, input, ignore_input
.importzp enemy_pos_x, enemy_status, difficulty_increase_accumulator,  enemy_spawn_rate, next_spawn_time, spawn_timer
.segment "RODATA"
palettes:
    ; background palette
    .byte $03, $1a, $2a, $06
    .byte $03, $1a, $2a, $06
    .byte $03, $20, $00, $10
    .byte $03, $1a, $2a, $06
    ; sprite palettes
    .byte $03, $19, $27, $39
    .byte $03, $19, $0f, $39
    .byte $03, $0f, $2d, $18
    .byte $03, $19, $27, $39
ui_sprite_data:
    ; score display data
    .byte score_coord_y*8, $0A, $02, score_coord_x*8 ; letter s
    .byte score_coord_y*8, $18, $02, (score_coord_x+1)*8 ; letter c
    .byte score_coord_y*8, $19, $02,(score_coord_x+2)*8 ; letter o
    .byte score_coord_y*8, $0C, $02, (score_coord_x+3)*8 ; letter r
    .byte score_coord_y*8, $07, $02,(score_coord_x+4)*8 ; letter e
    .byte (score_coord_y+1)*8, $20, $02, score_coord_x*8 ; digit 0
    .byte (score_coord_y+1)*8, $20, $02, (score_coord_x+1)*8 ; digit 1
    .byte (score_coord_y+1)*8, $20, $02, (score_coord_x+2)*8 ; digit 2:
    ; next multiplication display data
    .byte next_coord_y*8, $06, $02, next_coord_x*8 ; letter n
    .byte next_coord_y*8, $07, $02, (next_coord_x+1)*8 ; letter e
    .byte next_coord_y*8, $08, $02, (next_coord_x+2)*8 ; letter x
    .byte next_coord_y*8, $09, $02, (next_coord_x+3)*8 ; letter t
    .byte (next_coord_y+1)*8+2, $20, $02, (next_coord_x+1)*8 ; operand a
    .byte ((next_coord_y+1)*8)+2, $0D, $02, ((next_coord_x+1)*8)+4 ; multiplication sign
    .byte (next_coord_y+1)*8+2, $20, $02, (next_coord_x+2)*8 ; operand b
    ; current multiplication display data
    .byte (current_coord_y+0)*8, $30, $02, (current_coord_x+0)*8 ; operand a, top-left
    .byte (current_coord_y+0)*8, $31, $02, (current_coord_x+1)*8 ; operand a, top-right
    .byte (current_coord_y+1)*8, $50, $02, (current_coord_x+0)*8 ; operand a, bot-left
    .byte (current_coord_y+1)*8, $51, $02, (current_coord_x+1)*8 ; operand a, bot-right
    .byte ((current_coord_y+0)*8)+4, $1d, $02, ((current_coord_x+3)*8)+4 ; multiplication sign
    .byte (current_coord_y+0)*8, $30, $02, (current_coord_x+6)*8 ; operand b, top-left
    .byte (current_coord_y+0)*8, $31, $02, (current_coord_x+7)*8 ; operand b, top-right
    .byte (current_coord_y+1)*8, $50, $02, (current_coord_x+6)*8 ; operand b, bot-left
    .byte (current_coord_y+1)*8, $51, $02, (current_coord_x+7)*8 ; operand b, bot-right
    ; answers display data
    .byte (answers_coord_y+0)*8, $20, $02, (answers_coord_x+0)*8 ; answer a digit 0
    .byte (answers_coord_y+0)*8, $20, $02, (answers_coord_x+1)*8 ; answer a digit 1
    .byte (answers_coord_y+1)*8+4, $16, $02, ((answers_coord_x+0)*8)+4 ; button a
    .byte (answers_coord_y+0)*8, $20, $02, (answers_coord_x+4)*8 ; answer b digit 0
    .byte (answers_coord_y+0)*8, $20, $02, (answers_coord_x+5)*8 ; answer b digit 1
    .byte (answers_coord_y+1)*8+4, $17, $02, ((answers_coord_x+4)*8)+4 ; button b


enemy_data:
    ; 0
    .byte ground_level, $65, $02 ,$FF ; head
    .byte ground_level+8, $75, $02 ,$FF ; body
    ; 1
    .byte ground_level, $65, $02 ,$FF ; head
    .byte ground_level+8, $75, $02 ,$FF ; body
    ; 2
    .byte ground_level, $66, $02 ,$FF ; head
    .byte ground_level+8, $75, $02 ,$FF ; body


.segment "CODE"
.export init
; init also works as a 'reset' subroutine
.proc init
    
    ; Revert all values to 0
    LDA #$00
    STA velocity
    STA scroll_position 
    STA current_nametable
    STA score
    STA frame_counter
    STA difficulty_increase_accumulator
    STA gravity_negation
    STA ignore_input
    STA input
    
    ; initialize the scroll_speed used in nmi_handler
    LDA #initial_scroll_speed
    STA scroll_speed
    

    JSR setup_palettes
    JSR setup_player
    JSR setup_ui
    JSR setup_enemies
    JSR setup_initial_background
    
    vblankwait:       ; wait for another vblank before continuing
        BIT PPUSTATUS
        BPL vblankwait
    
    LDA #%10001000 ; turn on NMIs, sprites use second pattern table
    STA PPUCTRL
    LDA #%00011110  ; turn on screen
    STA PPUMASK
    RTS
.endproc

.proc setup_palettes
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
    RTS
.endproc

.proc setup_player
    ; set player coords
    LDA #initial_player_x
    STA player_x
    LDA #initial_player_y
    STA player_y
    ; gravity value
    LDA #player_gravity 
    STA gravity
    ; write player tile numbers
    LDA #$04
    STA $0201
    LDA #$05
    STA $0205
    LDA #$14
    STA $0209
    LDA #$15
    STA $020d
    ; write player attribute use palette 0
    LDA #$00
    STA $0202
    STA $0206
    LDA #%00000001
    STA $020a
    STA $020e
    RTS
.endproc
; UI OAM mapping:
; Score letters and score digits, 8 sprites
; $0210->$022F
; Next letters, operands and multiplication sign, 7 sprites
; $0230->$024B
; Current operands and multiplication sign, 9 sprites
; $024C->$026F
; Answers digits and button sprites, 6 sprites
; $0270->$0287
; initialize using read-only values
; 30 sprites in total
.proc setup_ui
    LDX #$00
    loop:
        LDA ui_sprite_data, X
        STA $0210, X
        INX
        CPX #120
        BNE loop
    RTS
.endproc


.proc setup_enemies
    LDA #initial_spawn_rate
    STA enemy_spawn_rate
    STA next_spawn_time ; initialize first spawn time without offset
    SEC
    SBC #$01 
    STA spawn_timer ; make it so an enemy spawns the next frame
    LDX #00
    loop: ; initialize palette and tile to enemy type 0
        LDA enemy_data, X
        STA $0288, X
        INX
        CPX #$18
        BNE loop
    temp:
        LDA #$50
        STA enemy_pos_x
        LDA #$90
        STA enemy_pos_x+1
        LDA #$c0
        STA enemy_pos_x+2
    LDA #%11110000 
    STA enemy_status
    RTS
.endproc

.proc setup_initial_background
    ; reset ppuaddrress latch
    BIT PPUSTATUS
    ; begin at $2340
    LDA #$23
    STA PPUADDR
    LDA #$40
    STA PPUADDR
    LDA #$01 ; name for grass is 1
    LDX #$00
    ; draw grass for nametable 1 $2340-
    d_nt_one_grass:
          STA PPUDATA
          INX
          CPX #$20
          BNE d_nt_one_grass
    LDA #$03 ; name for dirt is 3
    d_nt_one_dirt:
          STA PPUDATA
          INX
          CPX #$80
          BNE d_nt_one_dirt
    ; reset ppuaddrress latch
    BIT PPUSTATUS
    ; begin at $2400 + $0340 = $2740
    LDA #$27
    STA PPUADDR
    LDA #$40
    STA PPUADDR
    LDA #$01 ; name for grass is 1
    LDX #$00
    ; draw grass for nametable 1 
    d_nt_two_grass:
          STA PPUDATA
          INX
          CPX #$20
          BNE d_nt_two_grass
    LDA #$03 ; name for dirt is 3
    ; draw dirt for nametable 1 
    d_nt_two_dirt:
          STA PPUDATA
          INX
          CPX #$80
          BNE d_nt_two_dirt
    ; draw different grass to we can tell its scrolling
    BIT PPUSTATUS
    LDA #$23
    STA PPUADDR
    LDA #$44
    STA PPUADDR
    LDA #$05 ; name for grass
    STA PPUDATA
    ; draw cloud and bush
    ; cloud
    BIT PPUSTATUS
    LDA #$20
    STA PPUADDR
    LDA #$86
    STA PPUADDR
    LDA #$07
    STA PPUDATA
    BIT PPUSTATUS
    LDA #$23
    STA PPUADDR
    LDA #$C9
    STA PPUADDR
    LDA #%10101010
    STA PPUDATA
    ; bush
    BIT PPUSTATUS
    LDA #$27
    STA PPUADDR
    LDA #$22
    STA PPUADDR
    LDA #$08
    STA PPUDATA
    ; burd
    BIT PPUSTATUS
    LDA #$26
    STA PPUADDR
    LDA #08
    STA PPUADDR
    LDA #$09
    STA PPUDATA
    LDA #$27
    STA PPUADDR
    LDA #$E2
    STA PPUADDR
    LDA #%10101010
    STA PPUDATA
    RTS
.endproc


