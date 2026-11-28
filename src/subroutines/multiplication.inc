; how to RNG for noobs, thanks @NesHacker
; linear-feedback shift register method
; initial number is a cycling counter 8-bit memory address, in this case it is counter
; take a seed number, the seed is the masker for the EOR
; right shift RSL
; if the dropped bit is a 0 perform the XOR
; XOR (EOR) with the current number and seed
; check number is != 0 and <= 12


.proc generate_random_number_8_bit ; returns number a number in the interval [1, 12] in accumulator
    INC counter
    LDA counter ; store the counter, 0->255
    AND #%00011111 ; mask only the 5 low-most bits, this limits the number to 0->31
   
    LSR A ; shift right-most bit, stored in carry flag
    BCC check_validity ; if it was a 0, check validity, dont shuffle

    EOR #$07 ; shuffle bits
    
    check_validity:
        CMP #$00 
        BEQ generate_random_number_8_bit ;not zero
        CMP #$0d
        BCS generate_random_number_8_bit ; not greater than 13, corresponding to 12
    
    RTS
.endproc

.proc generate_random_next
    ; move next values to current
    LDA next_question_operand_a
    STA current_question_operand_a
    LDA next_question_operand_b
    STA current_question_operand_b
    ; generate new next
    JSR generate_random_number_8_bit
    STA next_question_operand_a
    JSR generate_random_number_8_bit
    STA next_question_operand_b
    RTS
.endproc

; operand a:  digit 0 $0220->$0223, digit 1 $0224->$0227  [ d12; digit 0 = 1, digit 1 = 2 ]
; operand b:  digit 0 $0228->$022b, digit 1 $022c->022f
; mult sign at $0230-> $0233
; below the NEXT at the tof left of the screen
; A0A1 * B0B1
; 8px8px 4px 8px 4px 8px8px
.proc setup_next_operands
    ; set y coordinate of all digits to 8, set palette number to index 2
    LDX #$00
    set_y_coord_and_palette:
        LDA #$09
        STA $0220, X ; y coord
        LDA #%00000010 ; palette
        STA $0222, X
        INX
        INX
        INX
        INX
        CPX #$10
        BNE set_y_coord_and_palette
    ; set x coords
    LDA #$00
    STA $0223
    ADC #$04
    STA $0227
    ADC #$09
    STA $022b
    ADC #$05
    STA $022f
    ; initialize to number 0, tile $20
    LDX #$00
    LDA #$20
    set_to_zero:
        STA $0221, X
        INX
        INX
        INX
        INX
        CPX #$10
        BNE set_to_zero
    ; draw multiplication line
    LDA #$0a ;y 
    STA $0230
    LDA #$0D ; Tile
    STA $0231
    LDA #$00000010 ; palette
    STA $0232
    LDA #$0a ; x
    STA $0233
    RTS
.endproc


.proc draw_next_multiplication
    draw_operand_a:
        ; load operand a, determine if it is smaller or equal to 9
        LDA next_question_operand_a
        CMP #$09
        BEQ op_a_leq_nine ; equal
        BCC op_a_leq_nine ; smaller
        
        ; operand a:  digit 0 $0220->$0223, digit 1 $0224->$0227
        op_a_gt_nine:
            SEC
            SBC #$0a
            CLC
            ; set digit 0 to 1, set digit 1 to reg A
            ADC #$20 ; first number tile begins at $20
            STA $0225
            LDA #$21 ; number 1 in digit 0
            STA $0221
            JMP draw_operand_b
        op_a_leq_nine:
            CLC
            ADC #$20
            STA $0225
            LDA #$20 ; number 0 in digit 0
            STA $0221
    draw_operand_b:
        LDA next_question_operand_b
        CMP #$09
        BEQ op_b_leq_nine ; equal
        BCC op_b_leq_nine ; smaller
        
        ; operand b:  digit 0 $0228->$022b, digit 1 $022c->$022f
        op_b_gt_nine:
            SEC
            SBC #$0a
            CLC
            ; set digit 0 to 1, set digit 1 to reg A
            ADC #$20 ; first number tile begins at $20
            STA $022d
            LDA #$21 ; number 1 in digit 0
            STA $0229
            RTS
        op_b_leq_nine:
            CLC
            ADC #$20
            STA $022d
            LDA #$20 ; number 0 in digit 0
            STA $0229
    RTS
    
.endproc