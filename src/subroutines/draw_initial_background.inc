.proc draw_initial_background
    ; save registers
    PHP
    PHA
    TXA
    PHA
    TYA
    PHA
    ; reset ppuaddrress latch
    BIT PPUSTATUS
    ; begin at $2340
    LDA #$23
    STA PPUADDR
    LDA #$40
    STA PPUADDR
    LDA #$01 ; name for grass is 1
    LDX #$00
    ; draw grass for nametable 1 $2340-
    d_nt_one_grass:
          STA PPUDATA
          INX
          CPX #$20
          BNE d_nt_one_grass
    LDA #$03 ; name for dirt is 3
    d_nt_one_dirt:
          STA PPUDATA
          INX
          CPX #$80
          BNE d_nt_one_dirt
    ; reset ppuaddrress latch
    BIT PPUSTATUS
    ; begin at $2400 + $0340 = $2740
    LDA #$27
    STA PPUADDR
    LDA #$40
    STA PPUADDR
    LDA #$01 ; name for grass is 1
    LDX #$00
    ; draw grass for nametable 1 
    d_nt_two_grass:
          STA PPUDATA
          INX
          CPX #$20
          BNE d_nt_two_grass
    LDA #$03 ; name for dirt is 3
    ; draw dirt for nametable 1 
    d_nt_two_dirt:
          STA PPUDATA
          INX
          CPX #$80
          BNE d_nt_two_dirt
    ; draw different grass to we can tell its scrolling
    BIT PPUSTATUS
    LDA #$23
    STA PPUADDR
    LDA #$44
    STA PPUADDR
    LDA #$05 ; name for grass
    STA PPUDATA
    ; draw cloud and bush
    ; cloud
    BIT PPUSTATUS
    LDA #$20
    STA PPUADDR
    LDA #$86
    STA PPUADDR
    LDA #$07
    STA PPUDATA
    BIT PPUSTATUS
    LDA #$23
    STA PPUADDR
    LDA #$C9
    STA PPUADDR
    LDA #%10101010
    STA PPUDATA
    ; bush
    BIT PPUSTATUS
    LDA #$27
    STA PPUADDR
    LDA #$22
    STA PPUADDR
    LDA #$08
    STA PPUDATA
    ; burd
    BIT PPUSTATUS
    LDA #$26
    STA PPUADDR
    LDA #08
    STA PPUADDR
    LDA #$09
    STA PPUDATA
    LDA #$27
    STA PPUADDR
    LDA #$E2
    STA PPUADDR
    LDA #%10101010
    STA PPUDATA
    ; restore registers
    PLA
    TAY
    PLA
    TAX
    PLA
    PLP

    RTS
.endproc