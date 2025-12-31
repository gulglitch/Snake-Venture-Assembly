[org 0x100]    

jmp start

    
    title_line1   db 219, 219, 219, 219, 219, ' ', 219, ' ', ' ', ' ', 219, ' ', 219, 219, 219, 219, 219, ' ', 219, ' ', ' ', ' ', 219, ' ', 219, 219, 219, 219, 219, 0
    title_line2   db 219, ' ', ' ', ' ', ' ', ' ', 219, 219, ' ', ' ', 219, ' ', 219, ' ', ' ', ' ', 219, ' ', 219, ' ', ' ', 219, ' ', ' ', 219, ' ', ' ', ' ', ' ', 0
    title_line3   db 219, 219, 219, 219, 219, ' ', 219, ' ', 219, ' ', 219, ' ', 219, 219, 219, 219, 219, ' ', 219, 219, 219, ' ', ' ', ' ', 219, 219, 219, 219, 219, 0
    title_line4   db ' ', ' ', ' ', ' ', 219, ' ', 219, ' ', ' ', 219, 219, ' ', 219, ' ', ' ', ' ', 219, ' ', 219, ' ', ' ', 219, ' ', ' ', 219, ' ', ' ', ' ', ' ', 0
    title_line5   db 219, 219, 219, 219, 219, ' ', 219, ' ', ' ', ' ', 219, ' ', 219, ' ', ' ', ' ', 219, ' ', 219, ' ', ' ', ' ', 219, ' ', 219, 219, 219, 219, 219, 0
    
    subtitle      db 'PRESS ANY KEY TO PLAY', 0
    credits       db 'Use Arrow Keys to Control - ESC to Exit', 0
    
    game_over_msg db 'GAME OVER!', 0
    score_msg db 'Final Score: ', 0
    game_over_restart db 'Press any key to restart or ESC to exit', 0
    game_state db 0
    head db 219,10,10  
    body db 219,10,11  
         times 240 db 0  
    segmentcount db 1
    fruitactive db 1
    fruitx db 8
    fruity db 8
    gameover db 0
    quit db 0   
    direction db 0  
    delaytime db 2

; entry point of the program
; sets up data and video segments
start:
    
    mov ax, cs
    mov ds, ax
    
    
    mov ax, 0B800h
    mov es, ax
    
    
    call clrscr
    
    
; main loop that checks the game state
; decides which screen to show
outer_main_loop:
    cmp byte [game_state], 0
    je show_welcome_screen
    
    cmp byte [game_state], 1
    je start_main_game
    
    cmp byte [game_state], 2
    je show_game_over_screen
    
    jmp quit_program

; shows the welcome screen and waits for input
; starts the game if a key is pressed
show_welcome_screen:
    call display_welcome_screen
    call wait_for_key
    cmp al, 1           
    je quit_program
    
    
    mov byte [game_state], 1
    call init_game_screen
    jmp outer_main_loop

; transitions to the main game loop
; just a jump to the gameplay loop
start_main_game:
    
    jmp inner_main_loop

; shows the game over screen and waits for input
; restarts the game if a key is pressed
show_game_over_screen:
    call display_game_over_screen
    call wait_for_key
    cmp al, 1           
    je quit_program
    
    
    mov byte [game_state], 0
    jmp outer_main_loop

; exits the program and returns to dos
; clears the screen before leaving
quit_program:
    
    call clrscr
    mov ax, 4C00h
    int 21h      
    
; the main gameplay loop running the game logic
; handles movement, input, and drawing
inner_main_loop:       
    call delay             
    call shiftsnake
    cmp byte [gameover], 0
    jne set_game_over_state
    
    call keyboardfunctions
    cmp byte [quit], 1
    je set_game_over_state
    call fruitgeneration
    call draw
    
    jmp inner_main_loop
    
; changes the game state to game over
; jumps back to the main state manager
set_game_over_state:
    mov byte [game_state], 2
    jmp outer_main_loop
    



; displays the entire welcome screen
; calls other functions to draw parts
display_welcome_screen:
    
    call clrscr
    
    
    call draw_snake_title
    
    
    call draw_welcome_text
    
    
    call draw_welcome_border
    
    ret


; draws the big ascii art title
; prints each line one by one
draw_snake_title:
    
    mov dh, 6           
    mov dl, 25          
    mov cl, 0x0A        
    
    
    mov bx, title_line1
    call writestringat
    
    mov dh, 7
    mov bx, title_line2
    call writestringat
    
    mov dh, 8
    mov bx, title_line3
    call writestringat
    
    mov dh, 9
    mov bx, title_line4
    call writestringat
    
    mov dh, 10
    mov bx, title_line5
    call writestringat
    
    ret


; draws the subtitle and credits text
; also draws the small snake visual
draw_welcome_text:
    
    mov dh, 15          
    mov dl, 30          
    mov bx, subtitle
    mov cl, 0x0F        
    call writestringat
    
    
    mov dh, 17          
    mov dl, 21          
    mov bx, credits
    mov cl, 0x0E        
    call writestringat
    
    
    call draw_snake_visual
    
    ret


; draws the border around the welcome screen
; uses direct memory access for speed
draw_welcome_border:
    mov ax, 0xB800
    mov es, ax
    
    
    xor di, di
    mov ah, 0x02         
    mov al, 219          
    mov cx, 80
    rep stosw
    
    
    mov di, (24 * 80) * 2
    mov cx, 80
    rep stosw
    
    
    mov cx, 1
; loop to draw the side borders
; calculates position for left and right
welcome_border_sides:
    cmp cx, 24
    je welcome_border_done
    
    
    mov di, cx
    mov ax, 80
    mul di
    shl ax, 1
    mov di, ax
    mov ax, 0x02DB       
    mov [es:di], ax
    
    
    add di, (79 * 2)
    mov [es:di], ax
    
    inc cx
    jmp welcome_border_sides
    
; finished drawing the border
; returns to caller
welcome_border_done:
    ret



; writes a string at a specific location
; calculates memory address from row and col
writestringat:
    push dx
    xor ax, ax
    mov al, dh
    push bx
    mov bl, 160
    mul bl
    pop bx
    xor dh, dh
    shl dx, 1
    add ax, dx
    mov di, ax
    push es
    mov ax, 0xb800
    mov es, ax
; loop through each character in the string
; writes char and color to video memory
loop_writestringat:
    mov al, [bx]
    test al, al
    jz exit_writestringat
    mov [es:di], al
    mov byte [es:di+1], cl
    inc di
    inc di
    inc bx
    jmp loop_writestringat
; end of string reached
; restores registers and returns
exit_writestringat:
    pop es
    pop dx
    ret


; draws a small snake for the welcome screen
; purely decorative
draw_snake_visual:
    mov ax, 0xB800
    mov es, ax
    
    
    mov di, (19 * 80 + 35) * 2
    
    
    mov cx, 7
    mov ah, 0x02            
    mov al, 219             
; loop to draw the body segments
; just writes green blocks
draw_snake_body_visual:
    stosw
    loop draw_snake_body_visual
    
    
    mov cx, 1
    mov ah, 0x0E            
    mov al, 219             
    stosw
    
    ret


; waits for the user to press a key
; exits if esc is pressed
wait_for_key:
    
; loop checking for key press
; uses bios interrupt 16h
wait_key_loop:
    mov ah, 0x01        
    int 0x16
    jz wait_key_loop   
    
    
    mov ah, 0x00
    int 0x16
    
    cmp al, 27
    je exit_from_wait_key

    mov al, 0
    ret

exit_from_wait_key:
    mov ax, 0x4c00
    int 0x21


; displays the game over screen
; clears screen and shows score
display_game_over_screen:
    
    call clrscr
    
    call draw_game_over_message
    ret


; clears the screen using bios
; sets video mode to text mode
clrscr:
    push ax
    mov ax, 0x0003      
    int 0x10
    pop ax
    ret


; draws the game over text and score
; positions everything in the center
draw_game_over_message:
    push es
    push ax
    push bx
    push si
    push dx
    push cx
    push di
    
    
    mov dh, 10          
    mov dl, 35          
    mov cl, 0x4F        
    mov bx, game_over_msg
    call writestringat
    
    
    mov dh, 12          
    mov dl, 31          
    mov cl, 0x0E        
    mov bx, score_msg
    call writestringat
    
    
    mov dh, 12          
    mov dl, 44          
    mov bl, 0x0F        
    mov al, [segmentcount]
    dec al              
    xor ah, ah
    call print_score_number
    
    
    mov dh, 14          
    mov dl, 20          
    mov cl, 0x0F        
    mov bx, game_over_restart
    call writestringat
    
    pop di
    pop cx
    pop dx
    pop si
    pop bx
    pop ax
    pop es
    ret


; initializes the game variables and screen
; resets snake position and score
init_game_screen:
    
    call draw_green_background
    
    
    call draw_brown_borders
    
    
    mov byte [gameover], 0
    mov byte [quit], 0
    mov byte [segmentcount], 1
    mov byte [direction], 0  
    mov byte [fruitactive], 0
    
    
    mov byte [head], 219    
    mov byte [head+1], 20   
    mov byte [head+2], 12   
    
    ; Reset first body segment
    mov byte [body], 219
    mov byte [body+1], 19
    mov byte [body+2], 12
    
    ; Clear remaining body segments
    push es
    mov ax, ds
    mov es, ax
    mov di, body
    add di, 3
    mov cx, 120
    xor ax, ax
    rep stosw
    pop es
    
    ret


; fills the screen with green spaces
; uses rep stosw for speed
draw_green_background:
    mov ax, 0xB800
    mov es, ax
    xor di, di
    
    mov ah, 0x20            
    mov al, ' '             
    
    mov cx, 80 * 25         
    rep stosw
    
    ret


; draws the brown border around the game area
; draws top bottom left and right
draw_brown_borders:
    mov ax, 0xB800
    mov es, ax
    
    
    xor di, di
    mov ah, 0x66                
    mov al, 219                 
    mov cx, 80
    rep stosw
    
    
    mov di, (24 * 80) * 2
    mov cx, 80
    rep stosw
    
    
    mov cx, 1                   
; loop to draw the side borders
; calculates memory offset for sides
border_sides_loop:
    cmp cx, 24
    je border_sides_done
    
    
    mov di, cx
    mov ax, 80
    mul di
    shl ax, 1
    mov di, ax
    mov ax, 0x66DB              
    mov [es:di], ax
    
    
    add di, (79 * 2)
    mov [es:di], ax
    
    inc cx
    jmp border_sides_loop
    
; finished drawing borders
; returns to caller
border_sides_done:
    ret
; pauses the game for a short time
; uses the system timer
delay:
    mov ah, 00h
    int 1Ah
    mov bx, dx
    
; loop waiting for time to pass
; checks if enough ticks have passed
jmp_delay:
    mov ah, 00h
    int 1Ah
    sub dx, bx

    cmp dl, [delaytime]                                                      
    jl jmp_delay    
    ret
    
; generates a new fruit position
; uses random numbers from timer
fruitgeneration:
    mov ch, [fruity]
    mov cl, [fruitx]
; tries to find a valid spot for fruit
; loops if the spot is taken
regenerate:
    
    cmp byte [fruitactive], 1
    je ret_fruitactive
    mov ah, 00h
    int 1Ah

    push dx
    mov ax, dx
    xor dx, dx
    xor bh, bh
    mov bl, 20     
    div bx
    mov [fruity], dl
    add byte [fruity], 3  
    
    pop ax
    mov bl, 75     
    xor bh, bh
    xor dx, dx
    div bx
    mov [fruitx], dl
    add byte [fruitx], 3  
    
    cmp [fruitx], cl
    jne check_new_pos
    cmp [fruity], ch
    jne check_new_pos
    jmp regenerate             
; checks if the random number is good
; rotates bits to get more randomness
check_new_pos:
    mov al, [fruitx]
    ror al, 1
    jc regenerate
    
    
    
    mov dh, [fruity]
    mov dl, [fruitx]
    call readcharat
    cmp bl, 219  
    je regenerate
    
; returns if fruit is already active
; or after placing new fruit
ret_fruitactive:
    ret

; draws the snake and the fruit
; loops through body segments
draw:
    
    mov si, head
; loop to draw each snake segment
; stops when it hits a 0 byte
draw_loop:
    mov bl, [si]
    test bl, bl
    jz out_draw
    mov dx, [si+1]
    call writecharat
    add si, 3   
    jmp draw_loop 

; draws the fruit after snake is done
; sets fruit as active
out_draw:
    mov bl, 'F'  
    mov dh, [fruity]
    mov dl, [fruitx]
    call writecharat
    mov byte [fruitactive], 1
    
    ret

; reads a character from keyboard
; returns 0 if no key pressed
readchar:
    mov ah, 01h
    int 16h
    jnz keybdpressed
    xor dl, dl
    ret
; handles the key press event
; gets the scan code
keybdpressed:
    mov ah, 00h
    int 16h
    mov dl, al
    
    cmp al, 0
    jne not_extended_key
    
    mov dl, ah
; returns the key code
; handles normal keys
not_extended_key:
    ret

; processes keyboard input
; updates direction based on arrows
keyboardfunctions:
    call readchar
    cmp dl, 0
    je next_14
    
    
    cmp dl, 72
    jne next_11
    cmp byte [direction], 3  
    je next_14
    mov byte [direction], 1  
    ret
; checks for down arrow
; prevents reversing direction
next_11:
    
    cmp dl, 80
    jne next_12
    cmp byte [direction], 1  
    je next_14
    mov byte [direction], 3  
    ret
; checks for left arrow
; prevents reversing direction
next_12:
    
    cmp dl, 75
    jne next_13
    cmp byte [direction], 0  
    je next_14
    mov byte [direction], 2  
    ret
; checks for right arrow
; prevents reversing direction
next_13:
    
    cmp dl, 77
    jne next_14
    cmp byte [direction], 2  
    je next_14
    mov byte [direction], 0  
; checks for quit key
; sets quit flag if q is pressed
next_14:    
    cmp dl, 'q'
    je quit_keyboardfunctions
    ret    
; handles the quit command
; increments quit flag
quit_keyboardfunctions:   
    inc byte [quit]
    ret
    
; moves the snake body and head
; handles collisions and eating
shiftsnake:     
    mov bx, head
    
    xor ax, ax
    mov al, [bx]  
    push ax
    inc bx
    mov ax, [bx]  
    inc bx    
    inc bx
    xor cx, cx
; loop to shift body segments
; moves each segment to the next position
l:      
    cmp byte [bx], 0
    jz outside
    inc cx     
    inc bx
    mov dx, [bx]
    mov [bx], ax
    mov ax, dx
    inc bx
    inc bx
    jmp l
    
; finished shifting body
; now updates the head position
outside:    
    pop ax
    
    push dx
    
    mov bx, head
    inc bx
    mov dx, [bx]  
    
    
    cmp byte [direction], 2  
    jne next_1
    dec dl
    jmp done_checking_the_head
; checks if moving right
; updates x coordinate
next_1:
    cmp byte [direction], 0  
    jne next_2                
    inc dl 
    jmp done_checking_the_head
    
; checks if moving up
; updates y coordinate
next_2:
    cmp byte [direction], 1  
    jne next_3 
    dec dh               
    jmp done_checking_the_head
    
; checks if moving down
; updates y coordinate
next_3:  
    inc dh
    
; head position updated
; now checks for collisions
done_checking_the_head:    
    mov [bx], dx
    
    
    cmp dh, 0      
    jle boundary_collision
    cmp dh, 24     
    jge boundary_collision
    cmp dl, 0      
    jle boundary_collision
    cmp dl, 79     
    jge boundary_collision
    
    
    cmp dh, [fruity]
    jne not_fruit
    cmp dl, [fruitx]
    jne not_fruit
    jmp i_ate_fruit

; head is not on fruit
; checks for body collision
not_fruit:
    
    call readcharat 
    
    
    cmp bl, 219   
    je collision_detected
    
    
    mov cx, dx    
    pop dx        
    push cx       
    mov bl, 0     
    call writecharat
    pop dx        
    
    ret
    
; handles hitting the wall
; jumps to game over
boundary_collision:
; handles hitting self
; jumps to game over
collision_detected:
    pop dx        
    jmp game_over
    
; sets the game over flag
; returns to main loop
game_over:
    inc byte [gameover]
    ret
    
; handles eating fruit
; adds a new segment to the snake
i_ate_fruit:    
    mov al, [segmentcount]
    xor ah, ah
    
    mov bx, body
    mov cx, 3
    mul cx
    
    pop dx  
    add bx, ax
    mov byte [bx], 219  
    mov [bx+1], dx      
    inc byte [segmentcount] 
    
    
    mov dh, [fruity]
    mov dl, [fruitx]
    mov bl, 0
    call writecharat
    mov byte [fruitactive], 0   
    ret 
              

; writes a character to video memory
; handles different colors for objects
writecharat:
    push dx
    xor ax, ax
    mov al, dh
    push bx
    mov bl, 160
    mul bl
    pop bx
    xor dh, dh
    shl dx, 1
    add ax, dx
    mov di, ax
    mov ax, 0xb800
    mov es, ax
    
    cmp bl, 219
    je write_snake_block
    cmp bl, 'F'
    je write_food_block
    cmp bl, 0
    je write_background
    
    mov [es:di], bl
    mov byte [es:di+1], 0x0F
    jmp write_char_done
    
; sets color for snake body
; uses green color
write_snake_block:
    mov [es:di], bl
    mov byte [es:di+1], 0x2E
    jmp write_char_done
    
; sets color for food
; uses red color
write_food_block:
    mov byte [es:di], 219
    mov byte [es:di+1], 0x24
    jmp write_char_done
    
; clears the cell
; sets background color
write_background:
    mov byte [es:di], ' '
    mov byte [es:di+1], 0x20
    
; finished writing character
; restores registers
write_char_done:
    pop dx
    ret    
            
; reads a character from video memory
; returns the ascii code
readcharat:
    push dx
    xor ax, ax
    mov al, dh
    push bx
    mov bl, 160
    mul bl
    pop bx
    xor dh, dh
    shl dx, 1
    add ax, dx
    mov di, ax
    mov bl, [es:di]
    pop dx
    ret        



; prints a number to the screen
; converts integer to ascii digits
print_score_number:
    push es
    push ax
    push bx
    push cx
    push dx
    push di
    
    mov cl, al          
    
    mov ax, 0xB800
    mov es, ax
    
    mov al, 80
    mul dh              
    mov dh, 0
    add ax, dx          
    shl ax, 1           
    mov di, ax
    
    mov al, cl          
    mov ah, 0           
    
    mov cx, 0           
    mov bl, 10          
    
    cmp al, 0
    jne .divide_loop
    
    mov al, '0'
    mov [es:di], al
    mov byte [es:di+1], 0x0F
    jmp .print_done

; loop to divide number by 10
; pushes digits to stack
.divide_loop:
    div bl              
    push ax             
    inc cx
    mov ah, 0           
    cmp al, 0
    jne .divide_loop
    
; loop to pop digits and print
; converts to ascii and writes
.print_loop:
    pop ax              
    mov al, ah          
    add al, '0'         
    mov [es:di], al
    mov byte [es:di+1], 0x0F 
    add di, 2
    loop .print_loop
    
; finished printing number
; restores registers
.print_done:
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    pop es
    ret

   
