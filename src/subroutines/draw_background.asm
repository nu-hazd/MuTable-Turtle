.include "constants.inc"

.segment "RODATA"
.include "background0.inc"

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
      LDA #$20
      STA PPUADDR
      LDA #$00
      STA PPUADDR
      LDX #$00 
      first_0:
          LDA background0, X
          STA PPUDATA
          INX
          BNE first_0
      second_0:
          LDA background0+$0100, X
          STA PPUDATA
          INX
          BNE second_0
      third_0:
          LDA background0+$0200, X
          STA PPUDATA
          INX
          BNE third_0
      fourth_0:
          LDA background0+$0300, X
          STA PPUDATA
          INX
          BNE fourth_0
      BIT PPUSTATUS
      LDA #$24
      STA PPUADDR
      LDA #$00
      STA PPUADDR
      LDX #$00 ; inner block
      first_1:
          LDA background0, X
          STA PPUDATA
          INX
          BNE first_1
      second_1:
          LDA background0+$0100, X
          STA PPUDATA
          INX
          BNE second_1
      third_1:
          LDA background0+$0200, X
          STA PPUDATA
          INX
          BNE third_1
      fourth_1:
          LDA background0+$0300, X
          STA PPUDATA
          INX
          BNE fourth_1
          PLA
          TAY
          PLA
          TAX
          PLA
          PLP
        RTS
.endproc