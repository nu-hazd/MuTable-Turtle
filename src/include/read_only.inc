.segment "RODATA"
palettes:
; background palette
.byte $31, $1a, $2a, $16
.byte $31, $1a, $2a, $16
.byte $31, $1a, $2a, $16
.byte $31, $1a, $2a, $16
; sprite palettes
.byte $31, $19, $27, $39
.byte $31, $19, $0f, $39
.byte $31, $0f, $0f, $0f
.byte $31, $19, $27, $39
; current operants, operator and division line
current_multiplication_data:
; initialize all operands to 0
; operand a, left digit
.byte $40, $30, $02, $60
.byte $40, $31, $02, $68
.byte $48, $50, $02, $60
.byte $48, $51, $02, $68
; operand a, right digit
.byte $40, $30, $02, $70
.byte $40, $31, $02, $78
.byte $48, $50, $02, $70
.byte $48, $51, $02, $78
; operand b, left digit
.byte $50, $30, $02, $60
.byte $50, $31, $02, $68
.byte $58, $50, $02, $60
.byte $58, $51, $02, $68
; operand b, right digit
.byte $50, $30, $02, $70
.byte $50, $31, $02, $78
.byte $58, $50, $02, $70
.byte $58, $51, $02, $78
; multiplication sign
.byte $50, $1d, $02, $58
; line
.byte $60, $64, $02, $60
.byte $60, $64, $02, $68
.byte $60, $64, $02, $70
.byte $60, $64, $02, $78