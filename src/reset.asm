.include "constants.inc"

.segment "CODE"
.import main
.export reset_handler
.proc reset_handler
  LDA #$00
  STA counter
  STA game_state
  ; load default game state flags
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
  LDA #%10010000 ; turn on NMIs, sprite ise first pattern table
  STA PPUCTRL
  LDA #%00011110
  STA PPUMASK
vblankwait2:
  BIT $2002
  BPL vblankwait2
  JMP main
.endproc
