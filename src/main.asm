.include "constants.inc"
.include "header.inc"
.include "zero_page.inc"

.segment "CODE"

.include "player.inc"
.include "init.inc"
.include "multiplication.inc"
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
  INC score
  LDA score
  CMP #$40
  BCC n
  LDA #$00
  STA score
  JSR generate_random_next
  JSR draw_next_multiplication
  JSR draw_current_multiplication
  n:
  JSR get_input   ; get user input
  JSR update_player   ; update player
  JSR draw_player    ; draw player
  ; set scroll x position to current scroll_x valuie
  LDA scroll_position
  STA PPUSCROLL
  ; add scroll speed to current scroll position
  CLC
  ADC scroll_speed
  STA scroll_position
  ; set y scroll to 0
  LDA #$00
  STA PPUSCROLL
  
 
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
