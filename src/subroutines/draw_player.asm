.include "constants.inc"

.segment "ZEROPAGE"
.importzp player_x, player_y

.segment "CODE"
.export draw_player
.proc draw_player
    PHP
    PHA
    TXA
    PHA
    TYA
    PHA

    ; write player tile numbers
    LDA #$04
    STA $0201
    LDA #$05
    STA $0205
    LDA #$14
    STA $0209
    LDA #$15
    STA $020d
    ; write player attribute use palette 0
    LDA #$00
    STA $0202
    STA $0206
    LDA #%00000001
    STA $020a
    STA $020e
    ; store tile locations
    ; top left tile
    LDA player_y
    STA $0200 
    LDA player_x
    STA $0203
    ; top right
    LDA player_y
    STA $0204
    LDA player_x
    CLC
    ADC #$08
    STA $0207
    ; bottom left
    LDA player_y
    CLC
    ADC #$08
    STA $0208
    LDA player_x
    STA $020b
    ; bottom right
    LDA player_y
    CLC
    ADC #$08
    STA $020c
    LDA player_x
    CLC
    ADC #$08
    STA $020f

    PLA
    TAY
    PLA
    TAX
    PLA
    PLP
    
    RTS
.endproc