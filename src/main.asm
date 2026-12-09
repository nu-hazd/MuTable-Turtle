.include "header.inc"
.include "constants.inc"
.include "zero_page.inc"

.segment "CODE"

.proc reset_handler
  SEI
  CLD
  LDX #$40
  STX $4017
  LDX #$FF
  TXS
  INX
  STX $2000
  STX $2001
  STX $4010
  BIT $2002
  vblankwait:
      BIT $2002
      BPL vblankwait
  LDX #$00
  LDA #$FF
  clear_oam:
      STA $0200,X ; set sprite y-positions off the screen
      INX
      INX
      INX
      INX
      BNE clear_oam
  vblankwait2:
      BIT $2002
      BPL vblankwait2
  JMP main
.endproc


.proc irq_handler
  RTI
.endproc

.import tick_game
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


.import init

.export main
.proc main
  JSR init
  forever:
      INC counter
      JMP forever
.endproc

.segment "VECTORS"
.addr nmi_handler, reset_handler, irq_handler


.segment "CHR" 
.incbin "CHR.chr"
