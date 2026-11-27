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
    AND #%00001111 ; mask only the 4 low-most bits, this limits the number to 0->15
   
    LSR A ; shift right-most bit, stored in carry flag
    BCC check_validity ; if it was a 0, check validity, dont shuffle

    EOR #$05 ; shuffle bits
    
    check_validity:
        CMP #$00 
        BEQ generate_random_number_8_bit ;not zero
        CMP #$0d 
        BCS generate_random_number_8_bit ; not greater than 13, corresponding to 12
    
    RTS
.endproc

.proc generate_random_next
    ; move next values to current
    LDA next_question_a
    STA current_question_a
    LDA next_question_b
    STA current_question_b
    ; generate new next
    JSR generate_random_number_8_bit
    STA next_question_a
    JSR generate_random_number_8_bit
    STA next_question_b
    RTS
.endproc


.proc buffer_next_multiplication
    ; store in OAM
.endproc