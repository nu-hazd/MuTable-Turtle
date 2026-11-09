PPUCTRL   = $2000
PPUMASK   = $2001
PPUSTATUS = $2002
PPUADDR   = $2006
PPUDATA   = $2007
OAMADDR   = $2003
OAMDMA    = $4014
;stores an integer representing the current game state
; planned: 1 (start), 2 (playing), 3 (lose)
game_state = $0000 
; flags used by the start state
start_data = $0001
; flags used by the playing state
playing_data = $0002 
; flags used by the lose state
lose_data = $0003

seed = $0004 ; stores the current seed
operand1 = $0005 ; number a
operand2 = $0006 ; number b
correct_answer = $0007 ; a * b
wrong_answer = $0008 ; a * b += 12

counter = $00f0 ; use for random number generation


