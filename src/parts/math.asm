.segment "ZEROPAGE"
.importzp counter, current_question_operand_a, current_question_operand_b, next_question_operand_a, next_question_operand_b, answer_a, answer_b, correct_answer

.segment "RODATA"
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

.segment "CODE"

; returns number a number in the interval [2, 9] in accumulator using linear-feeback shift register
.proc get_random_2to9 
    INC counter
    LDA counter ; store the counter, 0->255, the counter is updated semi-randomly
    AND #%00000111 ; mask only the 3 low-most bits, this limits the offset to 0->7
    LSR A ; shift right-most bit, stored in carry flag
    BCC return ; if it was a 0, dont shuffle, return the number
    EOR #%00000101 ; shuffle bits using mask 
    return:
        CLC
        ADC #$02 ; add 2 to the generated number, acumulator now has a number from 2->9
        RTS
.endproc

; this is the interface to the games
.export generate_next
.proc generate_next
    ; move next values to current
    LDA next_question_operand_a
    STA current_question_operand_a
    LDA next_question_operand_b
    STA current_question_operand_b
    JSR draw_current_multiplication
    ; generate and draw two answers
    JSR generate_answers
    JSR draw_answers
    ; generate new next
    JSR get_random_2to9
    STA next_question_operand_a
    JSR get_random_2to9
    STA next_question_operand_b
    JSR draw_next_multiplication
    RTS
.endproc
; generates the correct answer of the current multiplication via a lookup table
; store an offset number
.proc generate_answers
    LDY current_question_operand_a
    DEY ; want to add 12 y - 1 times
    LDX current_question_operand_b
    DEX
    LDA #$00
    get_y:
        CPY #$00
        BEQ get_x    
        CLC
        ADC #$0c
        DEY
        JMP get_y
    get_x:
        CPX #$00
        BEQ decide_answer_location
        CLC
        ADC #$01
        DEX
        JMP get_x
    decide_answer_location:
        TAX
        ; load numerical answer to accumulator
        LDA mult_table, X
        ; transfer acumulator to X temporarily
        TAX 
        JSR get_random_2to9
        AND #%00000010 
        BEQ answer_b_is_correct; if bit 1 is 1, store correct answer into b
        STX answer_a
        TXA
        CLC
        ADC current_question_operand_b ; offset wrong answer by operand b
        STA answer_b
        LDA #$00
        STA correct_answer
        JMP return
        answer_b_is_correct:
        STX answer_b
        TXA
        CLC
        ADC current_question_operand_a ; offset wrong answer by operand b
        STA answer_a
        LDA #$01
        STA correct_answer
    return:
    RTS
.endproc

; answers OAM $0270, with the digits (most significant to least) tiles in $02B1, $02B5, $02B9 fir a,and  $02C1, $02C5, $02C9 for b
.proc draw_answers 
    LDX #$00
outer_loop:
    LDA answer_a
    CPX #00
    BEQ _
    LDA answer_b
    _:
    CMP #100
    BEQ eq_or_gt_100
    BCS eq_or_gt_100
    LDY #$20 ; less than 100, store 0 at digit 0
    PHA
    TYA
    STA $02B1, X
    PLA
    JMP draw_digit_1 ; jump to skip branch-specific code
    eq_or_gt_100:
    ; num >= 100 store one in digit 0, deduct 100 from number
    SEC
    SBC #100
    LDY #$21
    PHA
    TYA
    STA $02B1, X
    PLA
    draw_digit_1:
    CMP #9
    BEQ __ ; A is equal to nine
    BCC __ ;  A is less than 9
    deduct_until_single_digit:
        LDY #$00
        loop:
                ; deduct
                SEC
                SBC #10
                INY
                CMP #9 
                BEQ done
                BCS loop
        ; y now holds the number we need on the 1st digit, we however needs to offset its value
        ; X is being used and A holds the remaining number, so we need to use the stack
        done:
        PHA ; store number A
        TYA ; transfer Y to A
        CLC
        ADC #$20 ; add tile offset
        STA $02B5, X
        PLA ; restore number
        JMP draw_digit_2
    __:
        LDY #$20     ; is A is less or equal to 9, draw a zero at digit 1
        PHA
        TYA     
        STA $02B5, X
        PLA
    draw_digit_2:
        CLC
        ADC #$20 ; add tile offset
        STA $02B9, X
    TXA
    CLC
    ADC #16
    TAX
    CPX #32
    BNE outer_loop
    RTS
.endproc

; operand a OAM in $025C->$026b
; operand b OAM in $0270->$027f
; big numbers are stored in CHR as [n][n+1][n+16][n+17]
.proc draw_current_multiplication
    LDA current_question_operand_a
    ASL A ; digit * 2
    CLC
    ADC #$30 
    STA $024d ; top left
    ADC #$01
    STA $0251 ; top right
    ADC #$1f
    STA $0255
    ADC #$01
    STA $0259    
    
    LDA current_question_operand_b
    ASL A ; digit * 2
    CLC
    ADC #$30 
    STA $0261 ; top left
    ADC #$01
    STA $0265 ; top right
    ADC #$1f
    STA $0269
    ADC #$01
    STA $026d   
    RTS
.endproc

.proc draw_next_multiplication
    ; draw_operand_a:
    ;     ; load operand a, determine if it is smaller or equal to 9
    ;     LDA next_question_operand_a
    ;     CMP #$09
    ;     BEQ op_a_leq_nine ; equal
    ;     BCC op_a_leq_nine ; smaller
        
    ;     ; operand a:  digit 0 $0220->$0223, digit 1 $0224->$0227
    ;     op_a_gt_nine:
    ;         SEC
    ;         SBC #$0a
    ;         CLC
    ;         ; set digit 0 to 1, set digit 1 to reg A
    ;         ADC #$20 ; first number tile begins at $20
    ;         STA $0225
    ;         LDA #$21 ; number 1 in digit 0
    ;         STA $0221
    ;         JMP draw_operand_b
    ;     op_a_leq_nine:
    ;         CLC
    ;         ADC #$20
    ;         STA $0225
    ;         LDA #$20 ; number 0 in digit 0
    ;         STA $0221
    ; draw_operand_b:
    ;     LDA next_question_operand_b
    ;     CMP #$09
    ;     BEQ op_b_leq_nine ; equal
    ;     BCC op_b_leq_nine ; smaller
        
    ;     ; operand b:  digit 0 $0228->$022b, digit 1 $022c->$022f
    ;     op_b_gt_nine:
    ;         SEC
    ;         SBC #$0a
    ;         CLC
    ;         ; set digit 0 to 1, set digit 1 to reg A
    ;         ADC #$20 ; first number tile begins at $20
    ;         STA $022d
    ;         LDA #$21 ; number 1 in digit 0
    ;         STA $0229
    ;         RTS
    ;     op_b_leq_nine:
    ;         CLC
    ;         ADC #$20
    ;         STA $022d
    ;         LDA #$20 ; number 0 in digit 0
    ;         STA $0229
    RTS
    
.endproc