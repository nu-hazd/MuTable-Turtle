.proc initialize_multiplication_game
    JSR setup_mult_table 
    JSR setup_current_operands
    JSR setup_next_operands
    JSR draw_next_letters
    JSR generate_random_next
    JSR generate_random_next
    RTS
.endproc

.proc setup_mult_table
    LDX #$00
    loop:
        LDA mult_table, X
        STA lookup_table, X
        INX
        CPX #144
        BNE loop 
    RTS
.endproc

.proc draw_next_letters
    LDX #$00             ; OAM buffer offset: 0, 4, 8, 12
    LDY #$06             ; Tile numbers: $06, $07, $08, $09
  
  next_letter:
      LDA #$0
      STA $0210,X          ; Y coordinate
      
      TYA
      STA $0211,X          ; Tile number
      
      LDA #$02
      STA $0212,X          ; Sprite palette 3
      
      TXA
      ASL A                ; Offset 0,4,8,12 becomes 0,8,16,24
      STA $0213,X          ; X coordinate
      
      INY                  ; Next tile 
      
      INX                  ; Next four-byte sprite entry
      INX
      INX
      INX
      CPX #$10 ; until decimal 16, N E X T
      BNE next_letter
  RTS
.endproc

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

; this is the interface to the multiplcation logic
.proc generate_random_next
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
    JSR generate_random_number_8_bit
    STA next_question_operand_a
    JSR generate_random_number_8_bit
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
        LDA lookup_table, X
        ; transfer acumulator to X temporarily
        TAX 
        JSR generate_random_number_8_bit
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

; answers OAM $02B0, with the digits (most significant to least) tiles in $02B1, $02B5, $02B9 fir a,and  $02C1, $02C5, $02C9 for b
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
        BCS deduct_until_single_digit ; A is greater than 9
        LDY #$20     ; is A is less or equal to 9, draw a zero at digit 1
        PHA
        TYA
        STA $02B5, X
        PLA
        JMP draw_digit_2
        deduct_until_single_digit:
            LDY #$00
            loop:
                    ; deduct
                    SEC
                    SBC #10
                    INY
                    CMP #9
                    BCS loop
            ; y now holds the number we need on the 1st digit, we however needs to offset its value
            ; X is being used and A holds the remaining number, so we need to use the stack
            PHA ; store number A
            TYA ; transfer Y to A
            CLC
            ADC #$20 ; add tile offset
            STA $02B5, X
            PLA ; restore number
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

; Each digit uses four sprites. Its top-left tile is $30 + digit * 2.
; The four tiles are [i][i+1][i+$20][i+$21].
; operands oam begins at $0240
.proc setup_current_operands
    LDX #$00
    ; use RODATA values, idk why I didnt do this for the next operands :(
    loop:
        LDA current_multiplication_data, X
        STA $0240, X ; y coord
        INX
        CPX #$54
        BNE loop
    LDX #$00
    loop_2:
        LDA options, X
        STA $02ac, X
        INX
        CPX #$20
        BNE loop_2 
    RTS
.endproc


.proc draw_current_multiplication
draw_operand_a:
        ; load operand a, determine if it is smaller or equal to 9
        LDA current_question_operand_a
        CMP #$09
        BEQ op_a_leq_nine ; equal
        BCC op_a_leq_nine ; smaller
        

        op_a_gt_nine:
            SEC
            SBC #$0a
            CLC
            ; second digit to reg A
            ASL A ; each large digit starts two tiles after the previous one
            CLC
            ADC #$30 ; top-left tile for this digit
            STA $0251 ; top left
            ADC #$01
            STA $0255 ; top right
            ADC #$1f
            STA $0259
            ADC #$01
            STA $025d            
            
            LDA #$32 ; number 1 in first digit
            STA $0241 ; top left
            ADC #$01
            STA $0245 ; top right
            ADC #$1f
            STA $0249
            ADC #$01
            STA $024d      

            JMP draw_operand_b
        
        op_a_leq_nine:
            ; set second digit to A
            ASL A ; digit * 2
            CLC
            ADC #$30 ; top-left tile for this digit
            STA $0251 ; top left
            ADC #$01
            STA $0255 ; top right
            ADC #$1f
            STA $0259
            ADC #$01
            STA $025d            
            CLC
            LDA #$30 ; set first digit  to zero
            STA $0241 ; top left
            ADC #$01
            STA $0245 ; top right
            ADC #$1f
            STA $0249
            ADC #$01
            STA $024d 
    draw_operand_b:
        ; load operand b, determine if it is smaller or equal to 9
        LDA current_question_operand_b
        CMP #$09
        BEQ op_b_leq_nine ; equal
        BCC op_b_leq_nine ; smaller
        op_b_gt_nine:
            SEC
            SBC #$0a
            CLC
            ; set digit 1 to reg A
            ASL A ; each large digit starts two tiles after the previous one
            CLC
            ADC #$30 ; top-left tile for this digit
            STA $0271 ; top left
            ADC #$01
            STA $0275 ; top right
            ADC #$1f
            STA $0279
            ADC #$01
            STA $027d            
            
            LDA #$32 ; number 1 in digit 0
            STA $0261 ; top left
            ADC #$01
            STA $0265 ; top right
            ADC #$1f
            STA $0269
            ADC #$01
            STA $026d      

            RTS
        
        op_b_leq_nine:
            ; set digit 1 to 0
            LDA #$30 ; leading zero
            CLC
            STA $0261 ; top left
            ADC #$01
            STA $0265 ; top right
            ADC #$1f
            STA $0269
            ADC #$01
            STA $026d            
            LDA current_question_operand_b
            ASL A ; digit * 2
            CLC
            ADC #$30 ; units digit
            STA $0271 ; top left
            ADC #$01
            STA $0275 ; top right
            ADC #$1f
            STA $0279
            ADC #$01
            STA $027d 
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