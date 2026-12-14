@ Filename: lab4.s
@ Author:   Michael Boyer
@ Email:    mab0121@uah.edu
@ Course:   CS309-01 Fall 2026
@ Date:     October 29, 2026
@ Purpose:  This program accepts an integer from 2 through 100 or exits 
@ on any invalid input and prints the even and odd numbers through it 
@ and their sums.
@
@ To link, assemble, run and debug:
@
@ gcc -g -c -o lab4.o lab4.s
@ gcc -g -o lab4 lab4.o
@ ./lab4
@ gdb ./lab4

.equ READERROR, 0 @ alias for read failure
.global main

main:
    PUSH {r4, r5, r6, r8, r10, lr} @ Keep registers until program is done

ask_input:
    @ Prompt the user for an integer
    LDR r0, =input_prompt
    BL printf

    @ Collect input from the user
    LDR r0, =input_line     @ Address to the text buffer
    MOV r1, #100            @ Buffer size
    LDR r2, =stdin          @ Reading from STDIN
    LDR r2, [r2]
    BL fgets

check_input:
    @ Check for read failure
    CMP r0, #READERROR
    BEQ done                    @ Read failure or EOF
    MOV r4, #0                  @ Character position
    MOV r3, #0                  @ Number being built

check_loop:
    LDRB r6, [r0, r4]           @ fgets returned the buffer address in r0
    CMP r6, #10                 @ Checking if the byte is a newline
    BEQ check_finished
    CMP r6, #0                  @ Checking if byte is EOL
    BEQ check_text_end

    SUB r6, r6, #'0'            @ Convert character to digit
    CMP r6, #9
    BHI done                    @ Reject anything outside 0-9

    ADD r3, r3, r3, LSL #2
    ADD r3, r6, r3, LSL #1      @ number = number * 10 + digit
    CMP r3, #100
    BHI done
    ADD r4, r4, #1
    B check_loop

check_text_end:
    CMP r4, #99
    BEQ done                    @ Reject potentially truncated line

check_finished:
    CMP r3, #2
    BLO done                    @ Also rejects empty input
    LDR r0, =input_buffer
    STR r3, [r0]
    MOV r1, r3
    LDR r0, =response1
    BL printf

print_even_nums:
    LDR r5, =input_buffer   @ Store our number in r5 for later
    LDR r5, [r5]            

    LDR r0, =response2      @ The even numbers from 1 to ... are: 
    MOV r1, r5
    BL printf               @ Print that

    MOV r8, #0              @ Start a fresh even sum
    MOV r4, #2              @ Start counting at 2
    MOV r6, #0              @ Looping in even mode    
    B num_loop
    

print_odd_nums:
    LDR r5, =input_buffer @ Store our number in r5 for later
    LDR r5, [r5]          @ ''
    
    LDR r0, =response4    @ The odd numbers from 1 to ... are:
    MOV r1, r5
    BL printf             @ Print that

    MOV r8, #0            @ Start a fresh odd sum
    MOV r4, #1            @ Start counting at 1
    MOV r6, #1            @ Now we're looping in odd mode
    B num_loop

num_loop:
    @ r4 = counter, r5 = limit, r8 = running sum
    CMP r4, r5              @ Compare counter to number
    BGT nums_finished       @ Branch to loop finish handling
    LDR r0, =num_format
    MOV r1, r4              @ Give printf the counter
    BL printf

    ADD r8, r8, r4          @ Add number to sum
    ADD r4, r4, #2          @ Count up by 2
    B num_loop 

nums_finished:
    @ r6 = flag for even or odd
    CMP r6, #0
    LDREQ r0, =response3    @ Print even sum string if in even mode
    LDRNE r0, =response5    @ Print the odd sum string if odd
    MOV r1, r8
    BL printf

    CMP r6, #0              @ Are we in even mode?
    BEQ print_odd_nums      @ Move onto odd if so
    B done                  @ Otherwise we're done here

done:
    MOV r0, #0
    POP {r4, r5, r6, r8, r10, pc} @ Restore registers and return

.data
    input_prompt: .asciz "Enter an integer between 2 and 100: "
    .balign 4
    input_buffer:    .word 0
    response1: .asciz "You entered %d.\n"
    response2: .asciz "The even numbers from 1 to %d are:\n"
    response3: .asciz "The even sum is: %d\n\n"
    response4: .asciz "The odd numbers from 1 to %d are:\n"
    response5: .asciz "The odd sum is: %d\n"
    num_format: .asciz "%d\n"

.bss
    input_line: .skip 100 
