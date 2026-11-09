.include "constants.inc"
.include "header.inc"

.segment "RODATA"
palettes:
  .byte $0f, $00, $10, $30
sprites:
  .byte $70, $0b, $00, $70
  .byte $70, $0c, $00, $78
  .byte $70, $0d, $00, $80
  .byte $80, $0e, $00, $70
  .byte $80, $0f, $00, $78
  .byte $80, $10, $00, $80
  .byte $80, $0c, $00, $88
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
  LDA #$10
  STA PPUADDR
  LDX #$00
  load_palettes:
      LDA palettes, X
      STA PPUDATA
      INX
      CPX #$04
      BNE load_palettes
  RTS
.endproc


.PROC draw_sprites
  LDX #$00
  loop: 
      LDA sprites, X
      STA $0200, X
      INX
      CMP #$1c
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
