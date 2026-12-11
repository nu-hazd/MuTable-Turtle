.include "constants.inc"

.segment "ZEROPAGE"
.importzp score, frame_counter, scroll_speed, difficulty_increase_accumulator, correct_answer
.importzp player_x, player_y, velocity, gravity_negation, gravity, input, ignore_input
.importzp enemy_pos_x, enemy_status, enemy_spawn_rate, next_spawn_time, spawn_timer

.segment "CODE"
.import generate_next ; import math.asm update method

.export tick_game
; public subroutine utilized in nmi_handler, called once per frame
.proc tick_game
    INC frame_counter ; different from counter, increases only every frame
    JSR get_input
    JSR update_player     
    JSR update_enemies
    ; JSR check_collision
    JSR check_answer
    RTS
.endproc

.proc get_input
  ; write a 1 then a 0 to CONTROLLER1 in order to lock it
  LDA #$01
  STA CONTROLLER1
  LDA #$00
  STA CONTROLLER1
  ; initialize input to 00000001
  LDA #%00000001
  STA input

  get_button_states:
      LDA CONTROLLER1 ; get the button state ex A = $00 or $01
      
      LSR A ; carry flag now has button state
     
      ROL input ; %000000010 or %00000011 ; place carry flag in pad1 bit 0

      BCC get_button_states ; initial 1 now in carry, end
  RTS
.endproc

.proc update_player
    LDA gravity_negation
    ; compare bit 7
    AND #%10000000 
    BEQ apply_gravity ; 1 AND 0 will set Z flag to one, apply gravity
    
    ; if we reached this point, we want to 
    ; 1) disable the negate flag if the corresponding BTN is no longer pressed
    ; 2) disable the negate flag if bits 3:0 are zero
    
    LDX input
    ; ask if we want to check BTN A or B
    ; if bit 6 is 0, use BTN A, otherwise used BTN B
    LDA gravity_negation
    AND #%01000000 ; if reg A has a 1 in bit 6, Zero flag WONT be set, so if flag NOT set, ask for B button
    BNE check_b_pressed
    
    ;check_a_pressed
        CPX #BTN_A
        BNE disable_negation
        JMP tick_down_time
    check_b_pressed:
        CPX #BTN_B
        BNE disable_negation

    tick_down_time:
        DEC gravity_negation
        LDA gravity_negation
        AND #%00001111
        BNE decide_frame_gravity ; this path will be taken if the player has influence frames remaining
    disable_negation: ; if we reach this, it means the correct button was released, or that the player ran out of influence frames
        LDA gravity_negation
        EOR #%10000000 ; flip disable_flag
        STA gravity_negation
        JMP apply_gravity
    decide_frame_gravity:
        LDA frame_counter ; every 4 frames ignore gravity
        AND #%00000111 ; mask 3 least significant bits
        CMP #$04
        BNE apply_velocity ; if we aren't in a 'fourth frame', apply velocity without applying gravity
    
    apply_gravity:
        ; decreased velocity by gravity
        LDA velocity
        CLC
        ADC gravity
        STA velocity
    
    apply_velocity:
        ; add velocity to position
        LDA player_y
        CLC
        ADC velocity
        STA player_y

    ; snap y-coordinate to ground level
    CMP #ground_level
    BEQ return ; on ground level
    BCC return ; above ground level
    ; snap to ground level and set velocity to 0
    LDA #ground_level
    STA player_y
    LDA #$00
    STA velocity
    
    return:
        ; store tile locations
        ; top left tile
        LDA player_y
        STA $0200 
        LDA player_x
        STA $0203
        ; top right
        LDA player_y
        STA $0204
        LDA player_x
        CLC
        ADC #$08
        STA $0207
        ; bottom left
        LDA player_y
        CLC
        ADC #$08
        STA $0208
        LDA player_x
        STA $020b
        ; bottom right
        LDA player_y
        CLC
        ADC #$08
        STA $020c
        LDA player_x
        CLC
        ADC #$08
        STA $020f
        RTS
.endproc

; enemy OAM in $0288->$029F
; each enemy uses two sprites
.proc update_enemies
    LDX #00
    move_enemy:
        ; TXA
        ; TAY ; save index position in Y reg
        ; update zero page, logical, values
        LDA enemy_pos_x, X
        SEC
        SBC scroll_speed 
        STA enemy_pos_x, X 
        ; check if current X is active enemy index, if so, check collision
        ;       %00000000   A
        ; xor   %11110000   enemy status
        ;       %11110000   A
        ; and   %00000011   
        ;       %00000000   zero carry will be clear if not current enemy
        TXA
        EOR enemy_status
        AND #%00000011       ; inspect only the two index bits
        BNE check_hide_enemy ; different indexes: skip collision
        TXA 
        TAY

        ; xxxABC YZ ; we cant to check A, B or C based on numerical YZ value, at this point, A contains 0, 1 or 2
        ; xxxxx1 xx we want to start the mask at index 2, shift it left YZ times
        LDA #%00010000
        find_current_enemy_type:
            CPX #00
            BEQ found
            LSR A
            DEX 
            JMP find_current_enemy_type
        found:
            AND enemy_status
            BNE tall_enemy
            TYA
            TAX ; restore loop index
            LDY #s_enemy_hitbox_y
            JMP check_collision
        tall_enemy: 
            TYA
            TAX ; restore loop index
            LDY #t_enemy_hitbox_y
        check_collision:
            LDA enemy_pos_x, X 
            ; check_horizontal collisions
            CMP #(initial_player_x-2)
            BCC did_not_collide ; less than $20, behind the player, did not collide
            CMP #(initial_player_x+10)
            BCS did_not_collide ; more than $2a, infront of the player, did not collide
            CPY player_y ; if player Y is below reg Y, which contains the enemy height
            BEQ collided ; we collided because we are on the enemy vertical coordinate
            BCC collided ; we collided because we are below the enemy vertical coordinate
        did_not_collide: ; do nothing if we didnt collide
            JMP check_hide_enemy
        collided: ; lose the game if we collided
            JSR lose
        check_hide_enemy:
            LDA enemy_pos_x, X
            CMP #00 ; check if the current enemy's position is at the edge of the screen
            BCS horizontal_movement ; if it is still more than 2, continue with movement
            JSR hide_enemy
        ; check if we want to spawn an enemy
    horizontal_movement:
        PHA ; save current enemy position
        TXA ; transfer index to accumulator for multiplication
        TAY ; save loop index in Y
        ASL A ; multiply index by 8
        ASL A
        ASL A 
        TAX 
        PLA ; restore enemy position 
        ; save positions to OAM
        STA $028b, X ; move head horizontally
        STA $028f, X ; move body horizontally
        TYA
        TAX ; restore loop index
        INX
        CPX #03
        BNE move_enemy
    LDA next_spawn_time
    CMP spawn_timer
    BEQ try_spawn_enemy
    INC spawn_timer
    RTS
.endproc

.import get_random_2to9
; 
; set x coord in zero page to FF done
; change y coord of sprite to ground level
; change oam head tile based on rng
; change enemy status corresponding bit to tall or small
; flip on-screen bit done
.proc try_spawn_enemy
    LDA enemy_status
    LDX #$00
    find_available_slot: ; look for the first 0 in the first 3 bits
        ROL
        BCC found
        INX
        CPX #$03 ; if we reach three, zero flag will be set, no slots were found
        BNE find_available_slot
    JMP not_found
    found:
        TXA
        PHA ; store enemy found number, 0, 1 or 2
        ; change enemy status on-screen bit to true
        LDA #%10000000
        align_active_bit:
            CPX #$00
            BEQ flip_active_bit
            LSR
            DEX
            JMP align_active_bit 
        flip_active_bit: ; A will be %10000000, %01000000 or %00100000
            EOR enemy_status ; flip aligned_bit
            STA enemy_status
        PLA
        TAX
        LDA #$FF
        STA enemy_pos_x, X ; update logical positional value
        TXA
        PHA ; save enemy number in stack
        ASL
        ASL
        ASL ; get OAM offset by multypling by 8
        TAX ; X is now OAM offset
        LDA #$FF
        STA $028b, X ; update oam position for head
        STA $028f, X ; updatr oam position for body
        LDA #ground_level
        STA $0288, X ; store head position
        LDA #ground_level+8
        STA $028c, X ; store body position
        LDA #$75 ; name of the shared body tile
        STA $028d, X
        LDY #$65 ; y contains tile number for the head of an enemy, small by default
        JSR get_random_2to9
        CMP #08 ; 2/9 chance of being big 
        BCC small_enemy 
        LDY #$66 ; big head
        big_enemy:
            PLA ; get index position from stack
            TAX ; store in x
            PHA ; return index position to stack
            LDA #%00010000 ; initialize
            loop_big:
                CPX #$00
                BEQ mask_status_big
                LSR 
                DEX
                JMP loop_big
            mask_status_big:
                ORA enemy_status
                STA enemy_status
                JMP update_tiles
        small_enemy:
            PLA ; get index position from stack
            TAX ; store in x
            PHA ; return index position to stack
            LDA #%11101111
            loop_small:
                CPX #$00
                BEQ mask_status_small
                SEC
                ROR
                DEX
                JMP loop_small
            mask_status_small:
                AND enemy_status
                STA enemy_status
        update_tiles:
            PLA ; get index position from stack
            TAX ; store in x
            ASL
            ASL
            ASL ; multiply by 8 to get OAM offset
            TAX ; transfer to X
            TYA
            STA $0289, X ; store previously decided head tile name into OAM
        LDA #$00
        STA spawn_timer
        JSR get_random_2to9
        CLC
        ADC enemy_spawn_rate
        STA next_spawn_time
        JMP return
    not_found:
        DEC spawn_timer ; make it so the game checks for available slot next frame
    return:
        RTS
.endproc


.proc hide_enemy
    ; enemy to-hide index in X register
    ; need to disable active bit and set OAM y positions to FF
    PHA ; save accumulator value in stack
    TXA
    TAY ; save enemy index in Y reg
    LDA #%01111111 ; try to hide enemy 0 by default
    loop:   
        CPX #00
        BEQ done
        SEC
        ROR A ; move disable bit to the right
        DEX
        JMP loop
    done:
        AND enemy_status 
        STA enemy_status ; disable enemy at index X active flag
        TYA ; restore index in accumulator
        ASL A
        ASL A
        ASL A
        TAX
        LDA #$ff
        STA $0288, X ; hide head 
        LDA #$ff
        STA $028c, X ; hide body 
    TYA
    TAX ; restore enemy index
    INX ; add one to the index
    CPX #$03
    BNE update_status
    LDX #$00 ; loop back to zero if index is three
    update_status:
        TXA                 ; next index: 0, 1, or 2
        PHA
        LDA enemy_status
        AND #%11111100      ; preserve flags, clear old index
        STA enemy_status
        PLA
        ORA enemy_status    ; combine next index with preserved flags
        STA enemy_status
    TYA
    TAX
    PLA
    RTS
.endproc

.proc check_answer
    LDA ignore_input
    ; only proceed if ignore input is 00
    CMP #$00
    BEQ continue
    DEC ignore_input ; decrease input ignore timer
    JMP return
    continue:
        LDA player_y
        CMP #ground_level
        BNE return ; if we are not on ground level, dont accept input
        LDA input
        TAX
        ; check if a pressed, by default preffer a
        AND #BTN_A
        BNE a_pressed
        ; check if b pressed
        TXA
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
        LDA #failed_answer_delay
        STA ignore_input 
        JMP next
    right_answer:
        JSR increase_score
        LDA #natural_answer_delay
        STA ignore_input
        LDA #jump_strength
        STA velocity
        LDA correct_answer
        CMP #$00 ; if the correct answer is A
        BNE correct_is_b
        LDA #%10001100 ; bit 6 is zero
        STA gravity_negation
        JMP next
        correct_is_b:
            LDA #%11001100 ; bit 6 is one
            STA gravity_negation
    next:
        JSR generate_next
    return:
        RTS
.endproc

.proc increase_score
    INC score
    JSR draw_score
    INC difficulty_increase_accumulator
    LDA difficulty_increase_accumulator
    CMP #difficulty_inc_threshold
    BNE return
    DEC enemy_spawn_rate
    LDA #00
    STA difficulty_increase_accumulator
    return:
    RTS
.endproc


.proc draw_score
    LDA score
    CMP #100
    BEQ eq_or_gt_100
    BCS eq_or_gt_100
    LDY #$20 ; less than 100, store 0 at digit 0
    PHA
    TYA
    STA $0225
    PLA
    JMP draw_digit_1 ; jump to skip branch-specific code
    eq_or_gt_100:
        ; num >= 100 store one in digit 0, deduct 100 from number
        SEC
        SBC #100
        LDY #$21
        PHA
        TYA
        STA $0225 ; store 1 in digit 0
        PLA
    draw_digit_1:
        CMP #9
        BEQ __ ; A is equal to nine
        BCC __ ;  A is less than 9
    ; deduct_until_single_digit:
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
        STA $0229
        PLA ; restore number
        JMP draw_digit_2
        __:
            LDY #$20     ; is A is less or equal to 9, draw a zero at digit 1
            PHA
            TYA     
            STA $0229
            PLA
        draw_digit_2:
            CLC
            ADC #$20 ; add tile offset
            STA $022d
    RTS
.endproc

.proc lose
    JSR increase_score
    RTS
.endproc

