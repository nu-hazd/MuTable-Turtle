.proc tick_game
    INC frame_counter
    JSR get_input
    JSR update_player     
    JSR update_enemies
    JSR check_collision
    JSR check_answer
    RTS
.endproc

.proc increase_score
    INC score
    JSR draw_score
    INC difficulty_increase_accumulator
    LDA difficulty_increase_accumulator
    CMP #difficulty_inc_threshold
    BNE return
    INC scroll_speed
    LDA #$00
    STA difficulty_increase_accumulator
    return:
        RTS
.endproc
; score numbers begin at 02E1
.proc draw_score
    LDA score
    CMP #100
    BEQ eq_or_gt_100
    BCS eq_or_gt_100
    LDY #$20 ; less than 100, store 0 at digit 0
    PHA
    TYA
    STA $02F5
    PLA
    JMP draw_digit_1 ; jump to skip branch-specific code
    eq_or_gt_100:
        ; num >= 100 store one in digit 0, deduct 100 from number
        SEC
        SBC #100
        LDY #$21
        PHA
        TYA
        STA $02F5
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
        STA $02F9
        PLA ; restore number
        JMP draw_digit_2
        __:
            LDY #$20     ; is A is less or equal to 9, draw a zero at digit 1
            PHA
            TYA     
            STA $02FD
            PLA
        draw_digit_2:
            CLC
            ADC #$20 ; add tile offset
            STA $02FD
    RTS
.endproc

.proc setup_score
    LDX #$00
    loop:
        LDA score_sprites, X
        STA $02E0, X
        INX
        CPX #$00
        BNE loop
    RTS
.endproc

.proc check_answer
    LDA ignore_input
    ; only proceed if ignore input is 00
    CMP #$00
    BEQ continue
    DEC ignore_input ; decrease input timer
    JMP return
    continue:
        LDA player_y
        CMP #ground_level
        BNE return ; if we are not on ground level, dont accept imput
        LDA input
        ; check if a pressed, by default preffer a
        AND #BTN_A
        BNE a_pressed
        LDA input
        ; check if b pressed
        AND #BTN_B
        BNE b_pressed
        JMP return
    a_pressed:
        LDA correct_answer
        CMP #00
        BNE wrong_answer
        JMP right_answer
    b_pressed:
        LDA correct_answer
        CMP #01
        BNE wrong_answer
        JMP right_answer
    
    wrong_answer:
        LDA #30
        STA ignore_input ; ignore input for half a second
        JMP generate_next
    right_answer:
        LDA jump_strength
        STA velocity
        LDA correct_answer
        CMP #$00 ; if the correct answer is A
        BNE correct_is_b
        LDA #%10001100 ; 
        STA gravity_negation
        JMP generate_next
        correct_is_b:
            LDA #%11001100 ; 
            STA gravity_negation
    generate_next:
        JSR generate_random_next
    return:
        RTS
.endproc




.proc temp_init_enemies
    LDX #$00
    loop:
        LDA enemy_data, X
        STA $0294, X
        INX
        CPX #$18
        BNE loop
    LDA #$58
    STA enemy_pos_x
    LDA #$A8
    LDX #$01
    STA enemy_pos_x, X
    LDA #$f8
    LDX #$02
    STA enemy_pos_x, X
    RTS
.endproc
.proc update_enemies
    ; move all enemies to the left
    LDY #$00
    LDX #$00
    loop:
        LDA enemy_pos_x, Y
        SEC
        SBC scroll_speed
        STA $0297, X ; enemy oam begins at $0294, ehad
        STA $029B, X ; torso
        STA enemy_pos_x, Y
        ; check if the enemy reached the edge of the screen
        CMP #$08
        BEQ cont
        BCS cont
        ; TODO: implement enemy spawn timers, disabling hiding so they loop for now
        ; LDA #$FF 
        ; STA $0294, X
        ; STA $0298, X
        
        cont:
        TXA
        CLC
        ADC #$08
        TAX
        INY
        CPY #$03
        BNE loop
    ; check if the current enemy is to the left of the player, so x <= 32px
    LDA enemy_status
    AND #%00000011
    TAX
    LDA enemy_pos_x, X
    CMP #$20
    BEQ change_current
    BCC change_current
    JMP return
    
    change_current:
        JSR increase_score
        INC enemy_status ; xxxxxx H L: add one to the end
        LDA enemy_status
        AND #%00000011 ; get current enemy status
        CMP #%11 ; if current is 3...
        BNE return
        LDA enemy_status
        AND #%11111100 ; ...reset to current 0
        STA enemy_status
    return:
        RTS
.endproc

; check only the position of the nearest enemy
; this value is held by the bits [1:0] of enemy_status
.proc check_collision
    LDA enemy_status
    AND #%00000011 ; mask current enemy index
    TAX
    ASL A
    ASL A
    ASL A
    TAY
    LDA enemy_pos_x, X
    TAX ; store enemy x coordinate
    
    ; check_horizontal_range:
        ; player is colliding horizontally when $25 <= enemy_pos <= 2f
        CPX #$20
        BCC did_not_collide ; equal to $19
        CPX #$2a
        BCS did_not_collide ; less than $19

    ; check_vertical_range:
        LDA $0299, Y ; get tile number
        LDY #186 ; small guy up-most pixel by defult
        CMP #$76 ; check if A contains tile number 66 
        BNE check
        LDY #180 ; big guy upmost-pixel
        ; the player low-most y coordinate must be less or equal than Y
        ; ldy max_y 176
        check:
        CPY player_y ; if player Y is lower 
        BEQ collided
        BCC collided
    did_not_collide:
        RTS
    collided:
        JSR lose
    RTS
.endproc

.proc lose
    ; TODO: make lose screen instead of reseting game
    RTS
    JMP reset_handler
.endproc