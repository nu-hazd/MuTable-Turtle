.proc init_player
    ; set player coords
    LDA #initial_player_x
    STA player_x
    LDA #initial_player_y
    STA player_y
    ; -08 pxs per frame in twos complement
    LDA #$FA 
    STA jump_strength
    ; gravity value
    LDA #$01 
    STA gravity
    ; write player tile numbers
    LDA #$04
    STA $0201
    LDA #$05
    STA $0205
    LDA #$14
    STA $0209
    LDA #$15
    STA $020d
    ; write player attribute use palette 0
    LDA #$00
    STA $0202
    STA $0206
    LDA #%00000001
    STA $020a
    STA $020e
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
        BNE decide_frame_gravity
    disable_negation:
        LDA gravity_negation
        EOR #%10000000 ; flip disable_flag
        STA gravity_negation
        JMP apply_gravity
    decide_frame_gravity:
        LDA frame_counter ; every other frame ignore gravity
        AND #%00000111
        CMP #$04
        BNE apply_velocity
    
    apply_gravity:
        LDA velocity
        CLC
        ADC gravity
        STA velocity
    
    apply_velocity:
        LDA player_y
        CLC
        ADC velocity
        STA player_y

    ; snap y-coordinate to ground level
    CMP #ground_level
    BEQ return ; on ground level
    BCC return ; above ground level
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