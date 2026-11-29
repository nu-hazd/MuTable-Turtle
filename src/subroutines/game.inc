.proc tick_game

    JSR get_input
    JSR update_player     
    JSR update_enemies
    JSR check_collision
    ; TEMP if btn down pressed get new problem
    LDA input
    AND #BTN_DOWN ; BTN_A is pressed, 
    BEQ cont
    JSR generate_random_next
    cont:
    RTS
.endproc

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



.proc temp_init_enemies
    LDX #$00
    loop:
        LDA enemy_data, X
        STA $0294, X
        INX
        CPX #$18
        BNE loop
    LDA #$98
    STA enemy_pos_x
    LDA #$C8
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
        LDA #$FF
        STA $0294, X
        STA $0298, X
        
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
    LDA #$ff
    STA test_lose
    RTS
.endproc