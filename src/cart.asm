.segment "HEADER"
    .byte "NES"     ; identification string
    .byte $1A
    .byte $02       ; amount of PRG ROM in 16k units
    .byte $01       ; amount of CHR ROM in 8k units
    .byte $00       ; mapper and mirroring
    .byte $00, $00, $00, $00
    .byte $00, $00, $00, $00, $00
.segment "ZEROPAGE"
    VAR:    .RES 1 ; reserved 1 byte of memory
.segment "STARTUP"
RESET:
    SEI             ; disable interrupts
    CLD             ; turn off decimal mode
           
    LDX #%1000000     ; disable sound IRQ
    STX $4017
    LDX #$00
    STX $4010       ; disable PCM
    LDX #$FF        ; initializet the stack register
    TXS             ; transfer X to the stack
:
    ; Clear PPU registers
    LDX #$00
    STX $2000
    STX $2001
:
    ; WAIT FOR VBLANK
    BIT $2002
    BPL :-
    
    ; Clearing 2k memory
    TXA 
CLEARMEMORY: ; $0000 - $07FF
    STA $0000, X
    STA $0100, X
    STA $0300, X
    STA $0400, X
    STA $0500, X
    STA $0600, X
    STA $0700, X
        LDA #$ff
        STA $0200, X
        LDA #$00
    INX
    CMPX #$00
    BNE CLEARMEMORY

:
    ; WAIT FOR VBLANK
    BIT $2002
    BPL :-
    
    ; SETTING SPRITE RANGE
    LDA #$02
    STA $4014
    NOP

    INFLOPP:
        JMP INFLOPP
NMI:
    RTI

.segment  "VECTORS"
    .word NMI
    .word RESET
    ;specialized interrupts
.segment  "CHARS"
    .incbin "rom.chr"