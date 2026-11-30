.include "constants.inc"
.include "header.inc"
.include "zero_page.inc"

.segment "CODE"

.include "player.inc"
.include "init.inc"
.include "multiplication.inc"
.include "game.inc"
.import reset_handler


.proc irq_handler
  RTI
.endproc

.proc nmi_handler
  ; save registers
  PHA
  TXA
  PHA
  TYA
  PHA
  ; update sprite data at the begining of NMI just in case
  LDA #$00
  STA OAMADDR
  LDA #$02
  STA OAMDMA

  ; add scroll speed to current scroll position
  LDA scroll_position
  CLC
  ADC scroll_speed
  BCC cont ; check if we reached the end of the current nametable
  TAX
  LDA current_nametable
  EOR #%00000001 ; flip nametable bit
  STA current_nametable
  ORA #%10001000 ; keep existing bits
  STA PPUCTRL
  TXA
  
  cont:
  STA scroll_position
  STA PPUSCROLL
  ; set y scroll to 0
  LDA #$00
  STA PPUSCROLL
  
  JSR tick_game
  
  ; restore registers
  PLA
  TAY
  PLA
  TAX
  PLA
  RTI
.endproc



.export main
.proc main
  JSR init
  forever:
      INC counter
      JMP forever
.endproc

.segment "VECTORS"
.addr nmi_handler, reset_handler, irq_handler

.include "read_only.inc"

.segment "CHR" 
.incbin "CHR.chr"
