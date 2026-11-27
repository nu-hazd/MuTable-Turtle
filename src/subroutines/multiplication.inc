n_of_x = 8
n_of_y = 8


.segment "ZEROPAGE"

counter: .res 1 ; used as the initial number for rnging
seed: .res 1 ; used for the EOR
current_question_a: .res 1 ; current question A
current_question_b: .res 1 ; current question B
next_question_a: .res 1 ; next question A
next_question_b: .res 1 ; next question B
answer_a: .res 1 ; 
answer_b: .res 1 ; one of the answers will be correct
correct_answer: .res 1 ; store which answer is the correct one


; need to generate a random number between 1 and 12 inclusive
; need to store said number in a memory address
; need to make a routine that moved the 

; how to RNG for noobs, thanks @NesHacker

; linear-feedback shift register method

; initial number is a cycling counter 8-bit memory address, in this case its counter
; take a seed number, the seed is the masker for the EOR
; right shift RSL
; if the dropped bit is a 0 perform the XOR
; XOR (EOR) with the current number and seed
; check number is != 0 and <= 12

.segment "CODE"

; two random numbers in A
; 0000 -> number one in high byte
; 0000 -> number two in low byte

.proc generate_random_number_8_bit
    INC counter
    LDA counter ; store the counter, 0->255
    AND #%00001111 ; mask only the low-most bits, this limits the number to 0->31
   
    LSR A ; shift right-most bit, stored in carry flag
    BCC check_validity ; if it was a 0, check validity

    EOR seed ; shuffle bits
    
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

; letter attribute data begins at $0210
.proc buffer_next_letters
    LDX #$00             ; OAM buffer offset: 0, 4, 8, 12
    LDY #$06             ; Tile numbers: $06, $07, $08, $09

next_letter:
    LDA #n_of_y
    STA $0210,X          ; Y coordinate

    TYA
    STA $0211,X          ; Tile number

    LDA #$02
    STA $0212,X          ; Sprite palette 3

    TXA
    ASL A                ; Offset 0,4,8,12 becomes 0,8,16,24
    CLC
    ADC #n_of_x          ; Add starting screen X coordinate
    STA $0213,X          ; X coordinate

    INY                  ; Next tile

    INX                  ; Next four-byte sprite entry
    INX
    INX
    INX
    CPX #$10
    BNE next_letter

    RTS
.endproc
.proc buffer_next_multiplication
    ; store in OAM
.endproc