.segment "RODATA"
palettes:
; background palette
.byte $03, $1a, $2a, $06
.byte $03, $1a, $2a, $06
.byte $03, $20, $00, $10
.byte $03, $1a, $2a, $06
; sprite palettes
.byte $03, $19, $27, $39
.byte $03, $19, $0f, $39
.byte $03, $0f, $2d, $18
.byte $03, $19, $27, $39
; current operants, operator and division line
current_multiplication_data:
; initialize all operands to 0
; operand a, left digit
.byte $50, $30, $02, $50
.byte $50, $31, $02, $58
.byte $58, $50, $02, $50
.byte $58, $51, $02, $58
; operand a, right digit
.byte $50, $30, $02, $60
.byte $50, $31, $02, $68
.byte $58, $50, $02, $60
.byte $58, $51, $02, $68
; operand b, left digit
.byte $60, $30, $02, $50
.byte $60, $31, $02, $58
.byte $68, $50, $02, $50
.byte $68, $51, $02, $58
; operand b, right digit
.byte $60, $30, $02, $60
.byte $60, $31, $02, $68
.byte $68, $50, $02, $60
.byte $68, $51, $02, $68
; multiplication sign
.byte $68, $1d, $02, $48
; line
.byte $70, $64, $02, $50
.byte $70, $64, $02, $58
.byte $70, $64, $02, $60
.byte $70, $64, $02, $68
options:
; option A digits
.byte $78, $16, $02, $38            ; a button
.byte $78, $20, $02, $40            ; initialize all digits to 0
.byte $78, $20, $02, $48            ; 
.byte $78, $20, $02, $50            ; 
; option B digits
.byte $78, $17, $02, $68            ; b button
.byte $78, $20, $02, $70            ; initialize all digits to 0
.byte $78, $20, $02, $78            ; 
.byte $78, $20, $02, $80            ; 
; Products for operands 1 through 12.
mult_table:
    .byte 001,002,003,004,005,006,007,008,009,010,011,012
    .byte 002,004,006,008,010,012,014,016,018,020,022,024
    .byte 003,006,009,012,015,018,021,024,027,030,033,036
    .byte 004,008,012,016,020,024,028,032,036,040,044,048
    .byte 005,010,015,020,025,030,035,040,045,050,055,060
    .byte 006,012,018,024,030,036,042,048,054,060,066,072
    .byte 007,014,021,028,035,042,049,056,063,070,077,084
    .byte 008,016,024,032,040,048,056,064,072,080,088,096
    .byte 009,018,027,036,045,054,063,072,081,090,099,108
    .byte 010,020,030,040,050,060,070,080,090,100,110,120
    .byte 011,022,033,044,055,066,077,088,099,110,121,132
    .byte 012,024,036,048,060,072,084,096,108,120,132,144
enemy_data:
    ; 0
    .byte $C0, $65, $02 ,$98 ; head
    .byte $C8, $75, $02 ,$98 ; body
    ; 1
    .byte $C0, $66, $02 ,$C8 ; head
    .byte $C8, $76, $02 ,$C8 ; body
    ; 2
    .byte $C0, $65, $02 ,$f8 ; head
    .byte $C8, $75, $02 ,$f8 ; body
score_sprites:
    .byte $18, $0A, $02, $00 ; letter s
    .byte $18, $18, $02, $08 ; letter c
    .byte $18, $19, $02, $10 ; letter o
    .byte $18, $0C, $02, $18 ; letter r
    .byte $18, $07, $02, $20 ; letter e
    .byte $20, $20, $02, $00 ; digit 0
    .byte $20, $20, $02, $08 ; digit 1
    .byte $20, $20, $02, $10 ; digit 2
