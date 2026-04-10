; DOS Multi-Game Application
; Includes: Snake, Pong, and Flappy Bird
; Compile with: nasm -f bin games.asm -o games.com
; Run in DOSBox

org 100h                    ; COM file format

section .text

start:
    ; Initialize video mode
    mov ax, 0003h           ; 80x25 color text mode
    int 10h
    
    ; Hide cursor
    mov ah, 01h
    mov cx, 2000h
    int 10h

main_menu:
    ; Clear screen
    call clear_screen
    
    ; Display title
    mov si, title_msg
    mov dh, 5               ; row
    mov dl, 25              ; column
    call print_string_at
    
    ; Display menu options
    mov si, menu_msg1
    mov dh, 10
    mov dl, 30
    call print_string_at
    
    mov si, menu_msg2
    mov dh, 12
    mov dl, 30
    call print_string_at
    
    mov si, menu_msg3
    mov dh, 14
    mov dl, 30
    call print_string_at
    
    mov si, menu_msg4
    mov dh, 16
    mov dl, 30
    call print_string_at

menu_input:
    ; Wait for key press
    mov ah, 00h
    int 16h
    
    cmp al, '1'
    je start_snake
    cmp al, '2'
    je start_pong
    cmp al, '3'
    je start_flappy
    cmp al, '4'
    je exit_program
    jmp menu_input

start_snake:
    ; Show instructions first
    mov si, snake_instructions
    call show_instructions
    call snake_game
    jmp main_menu

start_pong:
    ; Show instructions first
    mov si, pong_instructions
    call show_instructions
    call pong_game
    jmp main_menu

start_flappy:
    ; Show instructions first
    mov si, flappy_instructions
    call show_instructions
    call flappy_game
    jmp main_menu

exit_program:
    ; Show cursor
    mov ah, 01h
    mov cx, 0607h
    int 10h
    
    ; Exit to DOS
    mov ax, 4C00h
    int 21h

; ============================================================================
; UTILITY FUNCTIONS
; ============================================================================

clear_screen:
    mov ax, 0600h           ; scroll up function
    mov bh, 07h             ; normal attribute
    mov cx, 0000h           ; upper left corner
    mov dx, 184Fh           ; lower right corner (24,79)
    int 10h
    ret

print_string_at:
    ; SI = string pointer, DH = row, DL = column
    push ax
    push bx
    push cx
    push dx
    
    ; Set cursor position
    mov ah, 02h
    mov bh, 0
    int 10h
    
print_loop:
    lodsb                   ; load byte from SI into AL
    cmp al, 0
    je print_done
    mov ah, 0Eh             ; teletype output
    mov bh, 0
    mov bl, 07h             ; normal attribute
    int 10h
    jmp print_loop
    
print_done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_char_at:
    ; AL = character, DH = row, DL = column, BL = attribute
    push ax
    push bx
    push cx
    push dx
    
    ; Set cursor position
    mov ah, 02h
    mov bh, 0
    int 10h
    
    ; Print character
    mov ah, 09h
    mov bh, 0
    mov cx, 1
    int 10h
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret

get_random:
    ; Simple random number generator
    ; Returns random number in AX
    push dx
    mov ah, 00h
    int 1Ah                 ; get system time
    mov ax, dx
    pop dx
    ret

delay:
    ; Simple delay loop
    push cx
    mov cx, 0FFFFh
delay_loop:
    nop
    loop delay_loop
    pop cx
    ret

short_delay:
    ; Shorter delay for better responsiveness
    push cx
    mov cx, 8000h
short_delay_loop:
    nop
    loop short_delay_loop
    pop cx
    ret

check_key:
    ; Check if key is pressed without waiting
    ; Returns: ZF=1 if no key, ZF=0 if key pressed, AL=key if pressed, AH=scan code
    mov ah, 01h
    int 16h
    jz no_key_pressed
    mov ah, 00h
    int 16h
    ret
no_key_pressed:
    ret

play_beep:
    ; Play a beep sound
    push ax
    push bx
    push cx
    push dx
    
    mov al, 182         ; prepare the speaker for the note
    out 43h, al
    mov ax, 1000        ; frequency number (in Hz)
    out 42h, al         ; output low byte
    mov al, ah          ; output high byte
    out 42h, al
    in al, 61h          ; turn on note (get value from port 61h)
    or al, 00000011b    ; set bits 1 and 0
    out 61h, al         ; send new value
    
    ; Short delay for beep duration
    mov cx, 5000
beep_delay:
    nop
    loop beep_delay
    
    in al, 61h          ; turn off note (get value from port 61h)
    and al, 11111100b   ; reset bits 1 and 0
    out 61h, al         ; send new value
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret

better_random:
    ; Better random number generator using multiple sources
    push bx
    push cx
    push dx
    
    ; Get system time
    mov ah, 00h
    int 1Ah
    mov ax, dx
    
    ; Add some entropy from memory location
    add ax, [random_seed]
    
    ; Simple linear congruential generator
    mov bx, 25173
    mul bx
    add ax, 13849
    
    ; Store back as seed for next time
    mov [random_seed], ax
    
    pop dx
    pop cx
    pop bx
    ret

show_instructions:
    ; Show game instructions - SI points to instruction text
    call clear_screen
    
    ; Display instructions title
    mov si, instructions_title
    mov dh, 3
    mov dl, 30
    call print_string_at
    
    ; Display specific game instructions
    mov dh, 6
    mov dl, 10
    call print_string_at
    
    ; Display continue message
    mov si, continue_msg
    mov dh, 20
    mov dl, 25
    call print_string_at
    
    ; Wait for key press
    mov ah, 00h
    int 16h
    ret

; ============================================================================
; SNAKE GAME
; ============================================================================

snake_game:
    ; Initialize snake game variables
    mov word [snake_head_x], 40
    mov word [snake_head_y], 12
    mov word [snake_dir_x], 1
    mov word [snake_dir_y], 0
    mov word [snake_length], 3
    mov word [snake_score], 0
    
    ; Initialize snake body
    mov word [snake_body], 38      ; x1
    mov word [snake_body+2], 12    ; y1
    mov word [snake_body+4], 39    ; x2
    mov word [snake_body+6], 12    ; y2
    mov word [snake_body+8], 40    ; x3
    mov word [snake_body+10], 12   ; y3
    
    ; Place first food
    call place_food

snake_main_loop:
    call clear_screen
    
    ; Draw borders
    call draw_snake_borders
    
    ; Draw snake
    call draw_snake
    
    ; Draw food
    mov al, 15              ; sun/star character (☼)
    mov dh, byte [food_y]
    mov dl, byte [food_x]
    mov bl, 0Eh             ; bright yellow
    call print_char_at
    
    ; Display score
    mov si, score_msg
    mov dh, 0
    mov dl, 2
    call print_string_at
    
    ; Convert score to string and display
    mov ax, [snake_score]
    call print_number
    
    ; Check for input
    call check_key
    jz snake_no_input
    
    ; Check for arrow keys (extended keys)
    cmp ah, 48h             ; Up arrow
    je snake_up
    cmp ah, 50h             ; Down arrow  
    je snake_down
    cmp ah, 4Bh             ; Left arrow
    je snake_left
    cmp ah, 4Dh             ; Right arrow
    je snake_right
    cmp al, 27              ; ESC key
    je snake_exit
    cmp al, 'p'             ; Pause
    je snake_pause
    cmp al, 'P'             ; Pause (uppercase)
    je snake_pause
    jmp snake_no_input

snake_up:
    cmp word [snake_dir_y], 1
    je snake_no_input       ; prevent reverse direction
    mov word [snake_dir_x], 0
    mov word [snake_dir_y], -1
    jmp snake_no_input

snake_down:
    cmp word [snake_dir_y], -1
    je snake_no_input
    mov word [snake_dir_x], 0
    mov word [snake_dir_y], 1
    jmp snake_no_input

snake_left:
    cmp word [snake_dir_x], 1
    je snake_no_input
    mov word [snake_dir_x], -1
    mov word [snake_dir_y], 0
    jmp snake_no_input

snake_right:
    cmp word [snake_dir_x], -1
    je snake_no_input
    mov word [snake_dir_x], 1
    mov word [snake_dir_y], 0
    jmp snake_no_input

snake_pause:
    ; Pause game - wait for any key
    mov si, pause_msg
    mov dh, 1
    mov dl, 35
    call print_string_at
    ; Wait for key and clear buffer
    mov ah, 00h
    int 16h
    ; Clear any additional keys in buffer
snake_clear_buffer:
    mov ah, 01h
    int 16h
    jz snake_no_input
    mov ah, 00h
    int 16h
    jmp snake_clear_buffer

snake_no_input:
    ; Move snake
    call move_snake
    
    ; Check collisions
    call check_snake_collision
    cmp al, 1
    je snake_game_over
    
    ; Check food collision
    call check_food_collision
    
    ; Delay based on score (gets faster)
    mov cx, 3
    sub cx, [snake_score]
    cmp cx, 1
    jge snake_delay_loop
    mov cx, 1
snake_delay_loop:
    call short_delay
    loop snake_delay_loop
    
    jmp snake_main_loop

snake_game_over:
    ; Display game over message
    mov si, game_over_msg
    mov dh, 12
    mov dl, 30
    call print_string_at
    
    ; Wait for key press
    mov ah, 00h
    int 16h

snake_exit:
    ret

draw_snake_borders:
    ; Draw top and bottom borders with double lines
    mov dh, 1               ; top border
    mov dl, 1
border_top:
    mov al, 205             ; double horizontal line (═)
    mov bl, 09h             ; bright blue
    call print_char_at
    inc dl
    cmp dl, 78
    jle border_top
    
    mov dh, 23              ; bottom border
    mov dl, 1
border_bottom:
    mov al, 205             ; double horizontal line (═)
    mov bl, 09h             ; bright blue
    call print_char_at
    inc dl
    cmp dl, 78
    jle border_bottom
    
    ; Draw left and right borders
    mov dl, 1               ; left border
    mov dh, 2
border_left:
    mov al, 186             ; double vertical line (║)
    mov bl, 09h             ; bright blue
    call print_char_at
    inc dh
    cmp dh, 22
    jle border_left
    
    mov dl, 78              ; right border
    mov dh, 2
border_right:
    mov al, 186             ; double vertical line (║)
    mov bl, 09h             ; bright blue
    call print_char_at
    inc dh
    cmp dh, 22
    jle border_right
    
    ; Draw corners
    mov al, 201             ; top-left corner (╔)
    mov dh, 1
    mov dl, 1
    mov bl, 09h
    call print_char_at
    
    mov al, 187             ; top-right corner (╗)
    mov dh, 1
    mov dl, 78
    mov bl, 09h
    call print_char_at
    
    mov al, 200             ; bottom-left corner (╚)
    mov dh, 23
    mov dl, 1
    mov bl, 09h
    call print_char_at
    
    mov al, 188             ; bottom-right corner (╝)
    mov dh, 23
    mov dl, 78
    mov bl, 09h
    call print_char_at
    ret

draw_snake:
    ; Draw snake body with different head
    mov cx, [snake_length]
    mov si, snake_body
    
    ; Draw head first (different character)
    mov dx, [si]            ; x coordinate
    mov dh, [si+2]          ; y coordinate
    mov al, 254             ; solid block character (█) for head
    mov bl, 0Ch             ; bright red for head
    call print_char_at
    add si, 4
    dec cx
    
draw_snake_loop:
    cmp cx, 0
    je draw_snake_done
    mov dx, [si]            ; x coordinate
    mov dh, [si+2]          ; y coordinate
    mov al, 219             ; solid block character (█) for body
    mov bl, 02h             ; green for body
    call print_char_at
    add si, 4
    loop draw_snake_loop
    
draw_snake_done:
    ret

move_snake:
    ; Move snake body (shift all segments)
    mov cx, [snake_length]
    dec cx                  ; don't move the head yet
    mov si, snake_body
    add si, cx
    add si, cx
    add si, cx
    add si, cx              ; point to last segment
    
move_body_loop:
    cmp cx, 0
    je move_head
    mov ax, [si-4]          ; get previous segment x
    mov [si], ax            ; move to current segment x
    mov ax, [si-2]          ; get previous segment y
    mov [si+2], ax          ; move to current segment y
    sub si, 4
    dec cx
    jmp move_body_loop

move_head:
    ; Move head
    mov ax, [snake_head_x]
    add ax, [snake_dir_x]
    mov [snake_head_x], ax
    mov [snake_body], ax    ; update first body segment
    
    mov ax, [snake_head_y]
    add ax, [snake_dir_y]
    mov [snake_head_y], ax
    mov [snake_body+2], ax  ; update first body segment
    ret

check_snake_collision:
    ; Check wall collision
    mov ax, [snake_head_x]
    cmp ax, 2
    jl collision_detected
    cmp ax, 77
    jg collision_detected
    
    mov ax, [snake_head_y]
    cmp ax, 2
    jl collision_detected
    cmp ax, 22
    jg collision_detected
    
    ; Check self collision
    mov cx, [snake_length]
    dec cx                  ; don't check head against itself
    mov si, snake_body + 4  ; start from second segment
    
check_self_loop:
    cmp cx, 0
    je no_collision
    mov ax, [snake_head_x]
    cmp ax, [si]
    jne next_segment
    mov ax, [snake_head_y]
    cmp ax, [si+2]
    je collision_detected
    
next_segment:
    add si, 4
    dec cx
    jmp check_self_loop

collision_detected:
    mov al, 1
    ret

no_collision:
    mov al, 0
    ret

check_food_collision:
    mov ax, [snake_head_x]
    cmp ax, [food_x]
    jne no_food_collision
    mov ax, [snake_head_y]
    cmp ax, [food_y]
    jne no_food_collision
    
    ; Food eaten - increase length and score
    inc word [snake_length]
    inc word [snake_score]
    call play_beep          ; Sound effect
    call place_food
    
no_food_collision:
    ret

place_food:
    ; Generate random food position
place_food_loop:
    call better_random
    and ax, 73              ; limit to screen width (more restrictive)
    add ax, 3               ; avoid borders (x: 3-76, safe inside borders)
    mov [food_x], ax
    
    call better_random
    and ax, 17              ; limit to screen height (more restrictive)  
    add ax, 3               ; avoid borders (y: 3-20, safe inside borders)
    mov [food_y], ax
    
    ; Check if food is on snake body
    mov cx, [snake_length]
    mov si, snake_body
    
check_food_on_snake:
    mov ax, [food_x]
    cmp ax, [si]
    jne food_ok_x
    mov ax, [food_y]
    cmp ax, [si+2]
    je place_food_loop      ; food on snake, try again
    
food_ok_x:
    add si, 4
    loop check_food_on_snake
    ret

print_number:
    ; Print number in AX at current cursor position
    push ax
    push bx
    push cx
    push dx
    
    mov bx, 10
    mov cx, 0
    
convert_loop:
    mov dx, 0
    div bx
    add dl, '0'
    push dx
    inc cx
    cmp ax, 0
    jne convert_loop
    
print_digits:
    pop dx
    mov ah, 0Eh
    mov al, dl
    int 10h
    loop print_digits
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; ============================================================================
; PONG GAME
; ============================================================================

pong_game:
    ; Initialize pong variables
    mov word [paddle_y], 10
    mov word [ball_x], 40
    mov word [ball_y], 12
    mov word [ball_dir_x], 1
    mov word [ball_dir_y], 1
    mov word [pong_score], 0
    mov word [ball_speed], 3

pong_main_loop:
    call clear_screen
    
    ; Draw borders
    call draw_pong_borders
    
    ; Draw paddle
    mov cx, 5               ; paddle height
    mov dh, byte [paddle_y]
    mov dl, 2
    
draw_paddle_loop:
    mov al, 219             ; solid block (█)
    mov bl, 0Bh             ; bright cyan
    call print_char_at
    inc dh
    loop draw_paddle_loop
    
    ; Draw ball
    mov al, 7               ; bullet character (•)
    mov dh, byte [ball_y]
    mov dl, byte [ball_x]
    mov bl, 0Fh             ; bright white
    call print_char_at
    
    ; Display score
    mov si, score_msg
    mov dh, 0
    mov dl, 2
    call print_string_at
    mov ax, [pong_score]
    call print_number
    
    ; Check for input
    call check_key
    jz pong_no_input
    
    ; Check for arrow keys
    cmp ah, 48h             ; Up arrow
    je pong_up
    cmp ah, 50h             ; Down arrow
    je pong_down
    cmp al, 27              ; ESC
    je pong_exit
    cmp al, 'p'             ; Pause
    je pong_pause
    cmp al, 'P'             ; Pause (uppercase)
    je pong_pause
    jmp pong_no_input

pong_up:
    cmp word [paddle_y], 2
    jle pong_no_input
    dec word [paddle_y]
    dec word [paddle_y]     ; Move 2 positions for faster movement
    cmp word [paddle_y], 2  ; Check bounds again
    jge pong_up_done
    mov word [paddle_y], 2  ; Clamp to minimum
pong_up_done:
    jmp pong_no_input

pong_down:
    cmp word [paddle_y], 17
    jge pong_no_input
    inc word [paddle_y]
    inc word [paddle_y]     ; Move 2 positions for faster movement
    cmp word [paddle_y], 17 ; Check bounds again
    jle pong_down_done
    mov word [paddle_y], 17 ; Clamp to maximum
pong_down_done:
    jmp pong_no_input

pong_pause:
    ; Pause game
    mov si, pause_msg
    mov dh, 1
    mov dl, 35
    call print_string_at
    ; Wait for key and clear buffer
    mov ah, 00h
    int 16h
    ; Clear any additional keys in buffer
pong_clear_buffer:
    mov ah, 01h
    int 16h
    jz pong_no_input
    mov ah, 00h
    int 16h
    jmp pong_clear_buffer

pong_no_input:
    ; Move ball (simplified to avoid jump range issues)
    ; Update ball position
    mov ax, [ball_x]
    add ax, [ball_dir_x]
    mov [ball_x], ax
    
    mov ax, [ball_y]
    add ax, [ball_dir_y]
    mov [ball_y], ax
    
    ; Check wall collisions (top/bottom)
    cmp word [ball_y], 2
    jle pong_bounce_y
    cmp word [ball_y], 22
    jge pong_bounce_y
    jmp pong_check_paddle

pong_bounce_y:
    neg word [ball_dir_y]

pong_check_paddle:
    ; Check paddle collision (only when ball is moving left)
    cmp word [ball_dir_x], -1
    jne pong_check_walls
    cmp word [ball_x], 3
    jne pong_check_walls
    
    mov ax, [ball_y]
    cmp ax, [paddle_y]
    jl pong_check_walls
    mov bx, [paddle_y]
    add bx, 4
    cmp ax, bx
    jg pong_check_walls
    
    ; Ball hit paddle - bounce back
    neg word [ball_dir_x]
    inc word [pong_score]
    call play_beep          ; Sound effect
    
    ; Increase ball speed slightly every 5 points
    mov ax, [pong_score]
    mov bx, 5
    mov dx, 0
    div bx
    cmp dx, 0               ; check if divisible by 5
    jne pong_check_walls
    cmp word [ball_speed], 1
    jle pong_check_walls
    dec word [ball_speed]

pong_check_walls:
    ; Check right wall (bounce off)
    cmp word [ball_x], 77
    jl pong_check_left_wall
    ; Ball hits right wall - bounce back
    neg word [ball_dir_x]
    jmp pong_continue_game

pong_check_left_wall:
    ; Check left wall (ball missed paddle - game over)
    cmp word [ball_x], 1
    jg pong_continue_game
    jmp pong_game_over

pong_continue_game:
    
    ; Delay
    call delay
    
    jmp pong_main_loop

pong_game_over:
    ; Display game over message
    mov si, game_over_msg
    mov dh, 12
    mov dl, 30
    call print_string_at
    
    ; Wait for key press
    mov ah, 00h
    int 16h

pong_exit:
    ret

draw_pong_borders:
    ; Draw top and bottom borders with dashed lines
    mov dh, 1
    mov dl, 0
pong_border_top:
    mov al, 196             ; single horizontal line (─)
    mov bl, 06h             ; brown/orange
    call print_char_at
    inc dl
    cmp dl, 79
    jle pong_border_top
    
    mov dh, 23
    mov dl, 0
pong_border_bottom:
    mov al, 196             ; single horizontal line (─)
    mov bl, 06h             ; brown/orange
    call print_char_at
    inc dl
    cmp dl, 79
    jle pong_border_bottom
    
    ; Draw right border with dashed line
    mov dl, 78
    mov dh, 2
pong_border_right:
    mov al, 179             ; single vertical line (│)
    mov bl, 06h             ; brown/orange
    call print_char_at
    inc dh
    cmp dh, 22
    jle pong_border_right
    ret

; ============================================================================
; FLAPPY BIRD GAME
; ============================================================================

flappy_game:
    ; Initialize flappy bird variables
    mov word [bird_y], 12
    mov word [bird_velocity], 0
    mov word [pipe_x], 70
    mov word [pipe_gap_y], 10
    mov word [flappy_score], 0
    mov word [pipe_gap_size], 6

flappy_main_loop:
    call clear_screen
    
    ; Draw bird
    mov al, 3               ; heart character (♥) - looks like a bird
    mov dh, byte [bird_y]
    mov dl, 10
    mov bl, 0Ch             ; bright red
    call print_char_at
    
    ; Draw pipes
    call draw_pipes
    
    ; Display score
    mov si, score_msg
    mov dh, 0
    mov dl, 2
    call print_string_at
    mov ax, [flappy_score]
    call print_number
    
    ; Check for input (any key makes bird fly up)
    call check_key
    jz flappy_no_input
    
    cmp al, 27              ; ESC
    je flappy_exit
    cmp al, 'p'             ; Pause
    je flappy_pause
    cmp al, 'P'             ; Pause (uppercase)
    je flappy_pause
    
    ; Any other key makes bird fly up
    mov word [bird_velocity], -3
    call play_beep          ; Wing flap sound
    jmp flappy_no_input

flappy_pause:
    ; Pause game
    mov si, pause_msg
    mov dh, 1
    mov dl, 35
    call print_string_at
    ; Wait for key and clear buffer
    mov ah, 00h
    int 16h
    ; Clear any additional keys in buffer
flappy_clear_buffer:
    mov ah, 01h
    int 16h
    jz flappy_no_input
    mov ah, 00h
    int 16h
    jmp flappy_clear_buffer

flappy_no_input:
    ; Apply gravity
    inc word [bird_velocity]
    
    ; Update bird position
    mov ax, [bird_y]
    add ax, [bird_velocity]
    mov [bird_y], ax
    
    ; Check ground/ceiling collision
    cmp word [bird_y], 1
    jle flappy_game_over
    cmp word [bird_y], 23
    jge flappy_game_over
    
    ; Move pipes
    dec word [pipe_x]
    cmp word [pipe_x], 0
    jg flappy_check_collision
    
    ; Reset pipe and increase score
    mov word [pipe_x], 75
    inc word [flappy_score]
    
    ; Generate new pipe gap position
    call better_random
    and ax, 15              ; limit range
    add ax, 3               ; minimum gap position
    mov [pipe_gap_y], ax
    call play_beep          ; Score sound
    
    ; Decrease gap size gradually
    cmp word [pipe_gap_size], 3
    jle flappy_check_collision
    mov ax, [flappy_score]
    and ax, 3               ; every 4 points
    cmp ax, 0
    jne flappy_check_collision
    dec word [pipe_gap_size]

flappy_check_collision:
    ; Check pipe collision
    mov ax, [pipe_x]
    cmp ax, 8
    jl flappy_no_collision
    cmp ax, 12
    jg flappy_no_collision
    
    ; Bird is at pipe x position, check y collision
    mov ax, [bird_y]
    cmp ax, [pipe_gap_y]
    jl flappy_game_over     ; hit top pipe
    
    mov bx, [pipe_gap_y]
    add bx, [pipe_gap_size]
    cmp ax, bx
    jg flappy_game_over     ; hit bottom pipe

flappy_no_collision:
    ; Delay
    call delay
    call delay
    call delay
    
    jmp flappy_main_loop

flappy_game_over:
    ; Display game over message
    mov si, game_over_msg
    mov dh, 12
    mov dl, 30
    call print_string_at
    
    ; Wait for key press
    mov ah, 00h
    int 16h

flappy_exit:
    ret

draw_pipes:
    ; Draw top pipe with solid blocks
    mov cx, [pipe_gap_y]
    mov dh, 1
    
draw_top_pipe:
    cmp cx, 0
    je draw_bottom_pipe_start
    mov dl, byte [pipe_x]
    mov al, 219             ; solid block (█)
    mov bl, 0Ah             ; bright green
    call print_char_at
    inc dh
    dec cx
    jmp draw_top_pipe

draw_bottom_pipe_start:
    ; Draw bottom pipe with solid blocks
    mov ax, [pipe_gap_y]
    add ax, [pipe_gap_size]
    mov dh, al
    
draw_bottom_pipe:
    cmp dh, 23
    jg draw_pipes_done
    mov dl, byte [pipe_x]
    mov al, 219             ; solid block (█)
    mov bl, 0Ah             ; bright green
    call print_char_at
    inc dh
    jmp draw_bottom_pipe

draw_pipes_done:
    ret

; ============================================================================
; DATA SECTION
; ============================================================================

section .data

; Menu messages
title_msg db '*** DOS MULTI-GAME COLLECTION ***', 0
menu_msg1 db '1. ', 15, ' Snake Game', 0
menu_msg2 db '2. ', 7, ' Pong Game', 0
menu_msg3 db '3. ', 3, ' Flappy Bird', 0
menu_msg4 db '4. ', 254, ' Exit', 0

; Game messages
score_msg db 'Score: ', 0
game_over_msg db 'GAME OVER! Press any key...', 0
pause_msg db 'PAUSED - Press any key', 0
instructions_title db 'GAME INSTRUCTIONS', 0
continue_msg db 'Press any key to start...', 0

; Instruction messages
snake_instructions db 'Use ARROW KEYS to move snake', 13, 10
                  db 'Eat * to grow and score', 13, 10
                  db 'Avoid walls and yourself', 13, 10
                  db 'Press P to pause, ESC to quit', 0

pong_instructions db 'Use UP/DOWN ARROWS to move paddle', 13, 10
                 db 'Keep the ball in play', 13, 10
                 db 'Ball speeds up as you score', 13, 10
                 db 'Press P to pause, ESC to quit', 0

flappy_instructions db 'Press ANY KEY to flap wings', 13, 10
                   db 'Avoid the green pipes', 13, 10
                   db 'Pipes get closer together', 13, 10
                   db 'Press P to pause, ESC to quit', 0

; Snake game variables
snake_head_x dw 40
snake_head_y dw 12
snake_dir_x dw 1
snake_dir_y dw 0
snake_length dw 3
snake_score dw 0
snake_body times 200 dw 0   ; max 100 segments (x,y pairs)
food_x dw 50
food_y dw 15

; Pong game variables
paddle_y dw 10
ball_x dw 40
ball_y dw 12
ball_dir_x dw 1
ball_dir_y dw 1
pong_score dw 0
ball_speed dw 3

; Flappy bird variables
bird_y dw 12
bird_velocity dw 0
pipe_x dw 70
pipe_gap_y dw 10
pipe_gap_size dw 6
flappy_score dw 0

; Random seed for better random numbers
random_seed dw 12345