.include "constants.inc"
.include "header.inc"

.segment "RODATA"
sprite_palettes:
  .byte $0f, $00, $10, $30
  .byte $0f, $00, $10, $30
  .byte $0f, $00, $10, $30
  .byte $0f, $0b, $1a, $21
tile_palettes:
  .byte $0f, $00, $10, $30
  .byte $0f, $00, $10, $30
  .byte $0f, $00, $10, $30
  .byte $0f, $00, $10, $30
sprites:
  ; N, E, S
  .byte $70, $09, %00000011, $70
  .byte $70, $0a, $00, $78
  .byte $70, $0b, $00, $80
  ; .byte $80, $0e, $00, $70
  ; .byte $80, $0f, $00, $78
  ; .byte $80, $10, $00, $80
  ; .byte $80, $0c, $00, $88
tiles: 
  ; stars
  .byte $20, $4a, $2F 
  .byte $20, $77, $2f
  .byte $21, $03, $2f
  ; letters
  .byte $22, $4c, $11
  .byte $22, $4d, $08
  .byte $22, $4e, $16
  .byte $22, $50, $0a
  .byte $22, $51, $04
  .byte $22, $52, $10
  .byte $22, $53, $08
  .byte $22, $54, $28
  .byte $22, $54, $28
.segment "CODE"
.proc irq_handler
  RTI
.endproc

.proc nmi_handler
  LDA #$00
  STA OAMADDR
  LDA #$02
  STA OAMDMA
  RTI
.endproc

.import reset_handler



.proc write_palette
  STA PPUSTATUS
  LDA #$3f
  STA PPUADDR
  LDA #$00
  STA PPUADDR
  LDX #$00
  load_tile_palettes:
      LDA tile_palettes, X
      STA PPUDATA
      INX
      CPX #$10
      BNE load_tile_palettes
  LDA #$3f
  STA PPUADDR
  LDA #$10
  STA PPUADDR
  LDX #$00
  load_sprite_palettes:
      LDA sprite_palettes, X
      STA PPUDATA
      INX
      CPX #$10
      BNE load_sprite_palettes
  RTS
.endproc


.proc draw_tiles
  LDX #$00
  loop:
      LDA PPUSTATUS
      LDA tiles, X
      STA PPUADDR
      INX
      LDA tiles, X
      STA PPUADDR
      INX
      LDA tiles, X
      STA PPUDATA
      BIT PPUSTATUS  ; reset the shared write latch
      LDA #$00
      STA $2005      ; horizontal scroll = 0
      STA $2005      ; vertical scroll = 0
      INX    
      CPX #$24
      BNE loop
  RTS
.endproc
.PROC draw_sprites
  LDX #$00
  loop: 
      LDA sprites, X
      STA $0200, X
      INX
      CPX #$0c
      BNE loop
  RTS
.ENDPROC

.proc next_random
    LDA counter ; loads current value in seed to A
    LSR A ; shifts all bits to the right 00000100 -> 00000010
    BCC no_feedback
    EOR #$B8 ; applied bitwise XOR

no_feedback:
    STA counter
    RTS
.endproc

.proc random_1_to_12
retry:
    JSR next_random

    AND #$0F
    CMP #$0C
    BCS retry

    CLC
    ADC #$01
    RTS
.endproc

.proc start
  LDA #$18
  STA seed
  JSR write_palette
  JSR draw_sprites
  JSR draw_tiles
  RTS
.endproc

.export main
.proc main
  JSR start
  loop:
      INC counter
      JSR match_state
      JMP loop
.endproc

.proc match_state
  PHA
  LDA game_state
  CMP #$1 ; Start
  BEQ begin
  CMP #$2 ; Game
  BEQ game
  CMP #$3 ; Lose
  BEQ lose
  
  begin:
      JMP return
  game:
      JMP return
  lose:
       JMP return
  
  return:
      PLA
      RTS
.endproc

.segment "VECTORS"
.addr nmi_handler, reset_handler, irq_handler

.segment "CHR"
.incbin "chrs.chr"
