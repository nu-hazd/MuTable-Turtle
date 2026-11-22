.include "constants.inc"

.segment "CODE"
.export draw_background

.proc draw_background
  PHP
  PHA
  TXA
  PHA
  TYA
  PHA
  ; reset ppuaddrress latch
  ; begin at $2000, store highbyte in Y, low byte in X
  BIT PPUSTATUS
  LDY #$20
  LDX #$00
  ; at $2300, begin writing grass
  ; at $2340, begin writing dirt
  LDA #$00 ; load skye tile name == 0
  draw_sky:
      STY PPUADDR
      STX PPUADDR
      STA PPUDATA
      INX
      BNE draw_sky
      INY
      CPY #$23
      BNE draw_sky
  LDA #$02
  draw_grass:
      STY PPUADDR
      STX PPUADDR
      STA PPUDATA
      INX
      CPX #$40
      BNE draw_grass
  LDA #$01
  draw_dirt:
      STY PPUADDR
      STX PPUADDR
      STA PPUDATA
      INX
      CPX #$C0
      BNE draw_dirt
  PLA
  TAY
  PLA
  TAX
  PLA
  PLP
  RTS
.endproc