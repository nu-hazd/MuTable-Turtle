.include "constants.inc"
.include "header.inc"

.segment "ZEROPAGE"
  player_x: .res 1
  player_y: .res 1
  scroll_x: .res 1
.exportzp player_x, player_y

.segment "CODE"
.import reset_handler
.import draw_background
.import draw_player


.proc irq_handler
  RTI
.endproc

.proc nmi_handler
  PHA
  TXA
  PHA
  TYA
  PHA
  
  LDA #$00
  STA OAMADDR
  LDA #$02
  STA OAMDMA
  
  JSR draw_player
	
  ; reset scroll position
  LDA scroll_x
	STA $2005
  LDA #$00
	STA $2005
  INC scroll_x
  INC scroll_x
  PLA
  TAY
  PLA
  TAX
  PLA
  RTI
.endproc



.export main
.proc main
  LDA #$00
  STA scroll_x
  LDA #$20
  STA player_x
  LDA #196
  STA player_y
  ; write a palette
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

  JSR draw_background

vblankwait:       ; wait for another vblank before continuing
  BIT PPUSTATUS
  BPL vblankwait

  LDA #%10001000 ; turn on NMIs, sprites use second pattern table
  STA PPUCTRL
  LDA #%00011110  ; turn on screen
  STA PPUMASK

forever:
  JMP forever
.endproc

.segment "VECTORS"
.addr nmi_handler, reset_handler, irq_handler

.segment "RODATA"
palettes:
; background palette
.byte $31, $2a, $0a, $16
.byte $31, $2a, $0a, $16
.byte $31, $2a, $0a, $16
.byte $31, $2a, $0a, $16
; sprite palettes
.byte $31, $19, $27, $05
.byte $31, $19, $0f, $39
.byte $31, $19, $27, $39
.byte $31, $19, $27, $39


.segment "CHR" 
.incbin "CHR.chr"

