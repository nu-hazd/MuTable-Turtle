.segment "ZEROPAGE"
    ; player movement variables
    player_x: .res 1
    player_y: .res 1
    jump_strength: .res 1
    gravity: .res 1
    velocity: .res 1
    input: .res 1
    scroll_position: .res 1
    scroll_speed: .res 1
    ; multiplication game variables
    counter: .res 1 ; used as the initial number for rnging
    current_question_operand_a: .res 1 ; current question A
    current_question_operand_b: .res 1 ; current question B
    next_question_operand_a: .res 1 ; next question A
    next_question_operand_b: .res 1 ; next question B
    score: .res 1 ; score
    answer_a: .res 1 ; 
    answer_b: .res 1 ; one of the answers will be correct
    correct_answer: .res 1 ; store which answer is the correct one
.exportzp player_x, player_y