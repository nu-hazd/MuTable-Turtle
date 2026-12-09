.include "constants.inc"

.segment "ZEROPAGE"
.importzp score, frame_counter, scroll_speed, difficulty_increase_accumulator, correct_answer
.importzp player_x, player_y, velocity, gravity_negation, gravity, input, ignore_input
.importzp enemy_pos_x, enemy_status

.segment "CODE"
.import generate_next ; import math.asm update method

.export tick_game
; public subroutine utilized in nmi_handler, called once per frame
.proc tick_game
    INC frame_counter ; different from counter, increases only every frame
    JSR get_input
    JSR update_player     
    JSR update_enemies
    JSR check_collision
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

; TODO: change to match new OAM mapping
.proc update_enemies
    ; move all enemies to the left
    LDY #$00
    LDX #$00
    loop:
        LDA enemy_pos_x, X
        SEC
        SBC scroll_speed
        STA $0297, Y ; enemy oam begins at $0294, head
        STA $029B, Y ; torso
        STA enemy_pos_x, X

        ; check if the enemy reached the edge of the screen
        CMP #$08
        BEQ cont
        BCS cont
        ; TODO: implement enemy spawn timers, disabling hiding so they loop for now
        ; LDA #$FF 
        ; STA $0294, X
        ; STA $0298, X
        
        cont:
        TYA
        CLC
        ADC #$08
        TAY
        INX
        CPX #$03
        BNE loop
    ; check if the current enemy is to the left of the player, so x <= 32px
    LDA enemy_status
    AND #%00000011 ; mask what enemy number we want to check
    TAX
    LDA enemy_pos_x, X
    CMP #initial_player_x
    BEQ change_current ; equal to player_x
    BCC change_current ; less than player_x
    JMP return ; still infront, do nothing
    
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
.proc check_collision
    LDA enemy_status
    AND #%00000011 ; mask current enemy index
    TAX ; save index in X
    ; every enemy is two sprites, so we need to multiply each index by 8 to get the correct OAM position
    ASL A
    ASL A
    ASL A
    TAY ; save OAM offset in Y
    LDA enemy_pos_x, X 
    
    ; check_horizontal_range:
        ; player is colliding horizontally when $20 <= enemy_pos <= 2a
        CMP #$20
        BCC did_not_collide ; less than $20, behind the player, did not collide
        CMP #$2a
        BCS did_not_collide ; more than $2a, infront of the player, did not collide

    ; check_vertical_range, this means the player is colliding (in the x axis) with the current enemy
        LDA $0299, Y ; get tile number
        LDY #186 ; small guy up-most pixel by defult
        CMP #$76 ; check if A contains tile number 76, corresponding to the taller enemy sprite
        BNE check ; it isn't the tall enemy, use shorter hitbox
        LDY #180 ; use taller hitbox
        check:
            CPY player_y ; if player Y is below reg Y, which contains the enemy height
            BEQ collided ; we collided because we are on the enemy vertical coordinate
            BCC collided ; we collided because we are below the enemy vertical coordinate
    did_not_collide: ; do nothing if we collided
        RTS
    collided: ; lose the game if we collided
        JSR lose
    RTS ; this rts is kinda sus but i will leave it here just in case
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
    INC scroll_speed
    LDA #$00
    STA difficulty_increase_accumulator
    return:
        RTS
.endproc
; TODO: update to match new OAM mapping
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
    ; TODO: make lose screen instead of reseting game
    RTS
.endproc

