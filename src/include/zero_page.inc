.segment "ZEROPAGE"
    ; player movement variables
    player_x: .res 1
    player_y: .res 1
    gravity: .res 1
    gravity_negation: .res 1  ; [7] holds whether negation is active, [6] holds the last correct choice button [3-0] hold the frames where the player can negate gravity
    velocity: .res 1; player's vertical velocity
    input: .res 1 ; player frame-wise input, masked by BTN constants
    ignore_input: .res 1 ; used to add one second of delay between between input reads
    frame_counter: .res 1
    ; scrolling variables
    scroll_position: .res 1
    scroll_speed: .res 1
    current_nametable: .res 1
    ; multiplication game variables
    counter: .res 1 ; used as the initial number for rnging
    current_question_operand_a: .res 1 ; current question A
    current_question_operand_b: .res 1 ; current question B
    next_question_operand_a: .res 1 ; next question A
    next_question_operand_b: .res 1 ; next question B
    answer_a: .res 1 ; 
    answer_b: .res 1 ; one of the answers will be correct
    correct_answer: .res 1 ; store which answer is the correct one
    score: .res 1 ; score
    difficulty_increase_accumulator: .res 1 ; when it reaches a threshold, the enemy spawn rate increases
    ; enemy variables
    enemy_status: .res 1  ; 7:5 on-screen flags 0 means off-screen, 1 means on screen, 4:2 enemy type flags, 1:0 active enemy index, 
    enemy_pos_x: .res 3; store enemy horizontal positions in zero page to avoid reading OAM
    enemy_spawn_rate: .res 1 ; current spawn rate in frames
    next_spawn_time: .res 1 ; calculated by spawn_rate +- offset
    spawn_timer: .res 1 ; accumulates frames, when == next_spawn_time, try spawn enemy

.exportzp score, frame_counter,current_nametable, scroll_position, scroll_speed, counter
.exportzp player_x, player_y, velocity, gravity_negation, gravity, input, ignore_input
.exportzp enemy_pos_x, enemy_status, difficulty_increase_accumulator, enemy_spawn_rate, next_spawn_time, spawn_timer
.exportzp current_question_operand_a, current_question_operand_b, next_question_operand_a, next_question_operand_b, answer_a, answer_b, correct_answer