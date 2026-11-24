.include "constants.inc"
.include "header.inc"

.segment "ZEROPAGE"
  player_x: .res 1
  player_y: .res 1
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
  
  INC player_x
  JSR draw_player
	
  ; reset scroll position
  LDA #$00
	STA $2005
	STA $2005

  PLA
  TAY
  PLA
  TAX
  PLA
  RTI
.endproc



.export main
.proc main
  LDA #$80
  STA player_x
  LDA #$a0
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

  ; write sprite data
  ; LDX #$00
  ; load_sprites:
  ;     LDA sprites,X
  ;     STA $0200,X
  ;     INX
  ;     CPX #$10
  ;     BNE load_sprites
  JSR draw_background

vblankwait:       ; wait for another vblank before continuing
  BIT PPUSTATUS
  BPL vblankwait

  LDA #%10010000  ; turn on NMIs, sprites use first pattern table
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
.byte $21, $05, $18, $08
.byte $21, $10, $00, $30
.byte $21, $0c, $07, $13
.byte $21, $19, $09, $29

.byte $21, $2d, $10, $15
.byte $21, $19, $09, $29
.byte $21, $19, $09, $29
.byte $21, $19, $09, $29

sprites:
.byte $70, $09, $00, $80
.byte $70, $0a, $00, $88
.byte $78, $0c, $00, $80
.byte $78, $0b, $00, $88

background:
; clouds
.byte $00, $86, $30, $EB
.segment "CHR" 
.incbin "starfield.chr"

