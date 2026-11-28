.include "draw_initial_background.inc"


.proc draw_next_letters
  LDX #$00             ; OAM buffer offset: 0, 4, 8, 12
  LDY #$06             ; Tile numbers: $06, $07, $08, $09
  
  next_letter:
      LDA #$0
      STA $0210,X          ; Y coordinate
      
      TYA
      STA $0211,X          ; Tile number
      
      LDA #$02
      STA $0212,X          ; Sprite palette 3
      
      TXA
      ASL A                ; Offset 0,4,8,12 becomes 0,8,16,24
      STA $0213,X          ; X coordinate
      
      INY                  ; Next tile 
      
      INX                  ; Next four-byte sprite entry
      INX
      INX
      INX
      CPX #$10 ; until decimal 16, N E X T
      BNE next_letter
  
  RTS
.endproc

initial_scroll_speed = 2

.proc init
    ; initialize velocity and scroll coordinate to 0
    LDA #$00
    STA velocity
    STA scroll_position
    
    ; set initial player coords
    LDA #$20
    STA player_x
    LDA #196
    STA player_y
    
    LDA #$F3 ; -16 pxs per frame in twos complement
    STA jump_strength
    
    LDA #$01 ; gravity value
    STA gravity
    LDA #initial_scroll_speed
    STA scroll_speed
    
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
    JSR setup_next_operands
    JSR setup_current_operands
    JSR draw_next_letters
    vblankwait:       ; wait for another vblank before continuing
        BIT PPUSTATUS
        BPL vblankwait
    
    LDA #%10001000 ; turn on NMIs, sprites use second pattern table
    STA PPUCTRL
    LDA #%00011110  ; turn on screen
    STA PPUMASK
    RTS
.endproc