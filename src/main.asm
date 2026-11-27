.include "constants.inc"
.include "header.inc"

.segment "ZEROPAGE"
  player_x: .res 1
  player_y: .res 1
  jump_strength: .res 1
  gravity: .res 1
  velocity: .res 1
  input: .res 1
  scroll_x: .res 1
  ignore: .res 1
.exportzp player_x, player_y

.segment "CODE"
.include "draw_player.inc"
.include "draw_initial_background.inc"
.include "multiplication.inc"
.import reset_handler


.proc irq_handler
  RTI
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
.proc nmi_handler
  PHA
  TXA
  PHA
  TYA
  PHA
  
  ; LDA #$00
  ; STA OAMADDR
  ; LDA #$02
  ; STA OAMDMA
  ; JSR draw_player
  JSR get_input
  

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
  BEQ scroll_screen ; on ground level
  BCC scroll_screen ; above ground level
  LDA #ground_level
  STA player_y
  LDA #$00
  STA velocity

  scroll_screen:
      JSR draw_player     ; Update sprite data from player_x/player_y
      
      LDA #$00
      STA OAMADDR
      LDA #$02

      STA OAMDMA          ; Send the updated sprite data to the PPU
      LDA scroll_x
      STA PPUSCROLL
      LDA #$00
      STA PPUSCROLL
      INC scroll_x
      INC scroll_x

  LDA input
  AND #BTN_DOWN
  BEQ continue
  LDA ignore
  CMP #$00
  BNE continue
  JSR generate_random_next
  LDA #$20
  STA ignore

  continue:
  LDA ignore
  CMP #$00
  BEQ continue2
  DEC ignore

  continue2:
  PLA
  TAY
  PLA
  TAX
  PLA
  RTI
.endproc



.export main
.proc main
  LDA #$00
  STA velocity
  STA scroll_x
 
  LDA #%00001010 
  STA seed

  LDA #$20
  STA player_x
  LDA #196
  STA player_y

  LDA #$F3 ; -5 pxs per frame in twos complement
  STA jump_strength
  
  LDA #$01 ; gravity value
  STA gravity

  ; write a palette
  LDX PPUSTATUS
  LDX #$3f
  STX PPUADDR
  LDX #$00
  STX PPUADDR
  load_palettes:
      LDA palettes,X
      STA PPUDATA
      INX
      CPX #$20
      BNE load_palettes

  JSR draw_initial_background

vblankwait:       ; wait for another vblank before continuing
  BIT PPUSTATUS
  BPL vblankwait

  LDA #%10001000 ; turn on NMIs, sprites use second pattern table
  STA PPUCTRL
  LDA #%00011110  ; turn on screen
  STA PPUMASK

forever:
  INC counter
  JMP forever
.endproc

.segment "VECTORS"
.addr nmi_handler, reset_handler, irq_handler

.segment "RODATA"
palettes:
; background palette
.byte $31, $1a, $2a, $16
.byte $31, $1a, $2a, $16
.byte $31, $1a, $2a, $16
.byte $31, $1a, $2a, $16
; sprite palettes
.byte $31, $19, $27, $05
.byte $31, $19, $0f, $39
.byte $31, $19, $27, $39
.byte $31, $19, $27, $39


.segment "CHR" 
.incbin "CHR.chr"
