.include "constants.inc"
.include "header.inc"

.segment "CODE"
.proc irq_handler
  RTI
.endproc

.proc nmi_handler
  RTI
.endproc

.import reset_handler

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
.res 8192
