.proc draw_player
    PHP
    PHA
    TXA
    PHA
    TYA
    PHA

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

    PLA
    TAY
    PLA
    TAX
    PLA
    PLP
    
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
    ; IF the player is on the ground AND BTN_A pressed: set velocity to jump strength
    ; IF the player is in the air: decrease velocity
    ; apply velocity to position, snap to position to #196 if more than
    
    ; apply gravity
    LDA velocity
    CLC
    ADC gravity
    STA velocity
    
    ; player on ground bit 1, button pressed bit 0
    LDA player_y
    CMP #ground_level
    BNE apply_velocity
    LDA input ; load button inputs
    AND #BTN_A ; BTN_A is pressed, 
    BEQ apply_velocity ; if the button isnt pressed apply velocity
    LDA jump_strength ; A = currentVelocity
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
        RTS
.endproc