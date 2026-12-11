; Memory mapped I/O constants

PPUCTRL   = $2000
PPUMASK   = $2001
PPUSTATUS = $2002
PPUSCROLL = $2005
PPUADDR   = $2006
PPUDATA   = $2007
OAMADDR   = $2003
OAMDMA    = $4014
CONTROLLER1 = $4016

; Button bitmask constants

BTN_RIGHT = %00000001
BTN_LEFT = %00000010
BTN_DOWN = %00000100
BTN_UP = %00001000
BTN_START = %00010000
BTN_SELECT = %00100000
BTN_B= %01000000
BTN_A = %10000000

; Initialization constants

; How fast the screen moves. Translates directly into difficulty.
initial_scroll_speed = 1

; player initilization constants
ground_level = 192
initial_player_x = 16
initial_player_y = ground_level

; player movement constants
jump_strength = 250 
player_gravity = 1 
failed_answer_delay = 60
natural_answer_delay = 30 
; HUD sprite location constants
score_coord_x = 0
score_coord_y = 0
next_coord_x = 14
next_coord_y = 8
current_coord_x = 12
current_coord_y = 10
answers_coord_x = 13
answers_coord_y = 13

; difficulty
difficulty_inc_threshold = 20  ; how many points are needed between each difficulty-up
initial_spawn_rate = %10000000 ; 128 frames base 
spawn_rate_offset = $05 ; each time a new spawn
s_enemy_hitbox_y = 186
t_enemy_hitbox_y = 180