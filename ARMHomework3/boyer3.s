@ Filename: boyer3.s
@ Author:   Michael Boyer
@ Email:    mab0121@uah.edu
@ Course:   CS309-01 Fall 2026
@ Purpose:  Read an integer and a character from the user.
@           Report whether the integer is at least or >= 100 and whether
@           the character is lowercase, uppercase, or special.
@ To run:
@ gcc -g -c -o boyer3.o boyer3.s
@ gcc -g -o boyer3 boyer3.o
@ ./boyer3

.equ READERROR, 0 @ Checking for scanf read error
.global main

main:
    PUSH {lr}

write_name:
    LDR r0, =full_name @ Put address of string to r0 for printf
    BL printf          @ Call printf

ask_for_integer:
    @ Sending input prompt first
    LDR r0, =int_input_prompt @ Address of input prompt
    BL printf             @ Call printf to ask for input

    @ Now read the input
    LDR r0, =int_input_format 
    LDR r1, =int_input_value 
    BL scanf              

    @ Did scanf read it successfully?
    CMP r0, #READERROR
    BEQ int_readerror @ If scanf failed, go to int_readerror

    @ Compare the input values
    LDR r1, =int_input_value
    LDR r1, [r1]          @ Load the input value into r1

    @ Greater than or equal to 100?
    CMP r1, #100          
    BGE int_geq_hundred   @ >= 100, branch to int
    B int_lt_hundred      @ < 100, branch to int_lt_hundred

int_geq_hundred:
    LDR r0, =int_geq_hundred_msg @ message for input >= 100
    BL printf               

    B ask_for_char            @ Go back to ask for integer again

int_lt_hundred:
    LDR r0, =int_lt_hundred_msg @ Address of message for input < 100
    BL printf                   

    B ask_for_char            @ Go back to ask for integer again

ask_for_char:
    @ Sending input prompt first
    LDR r0, =char_input_prompt @ Address of input prompt
    BL printf

    @ Now read the input
    LDR r0, =char_input_format @ Address of input format
    LDR r1, =char_input_value  @ Address of input value
    BL scanf              @ Call scanf to read input

    @ Did scanf read it successfully?
    CMP r0, #READERROR
    BEQ char_readerror @ If scanf failed, go to char_readerror

    @ Load the input value into r1
    LDR r1, =char_input_value
    LDRB r1, [r1]          

    @ Check if it's upper, special or lower
    CMP r1, #'a'
    BLT check_upper @ may be upper or special
    CMP r1, #'z' 
    BLE char_lower @ for sure is lowercase
    B check_upper  @ else just assume it is upper or special


char_lower:
    LDR r0, =char_lower_msg @ Address of message for lowercase
    BL printf 
    B done                  @ all done

check_upper:
    CMP r1, #'A'
    BLT char_special @ If < 'A' it is special 
    CMP r1, #'Z'
    BLE char_upper @ Else if <= 'Z' is uppercase
    B char_special @ else just assume it is special

char_upper:
    LDR r0, =char_upper_msg @ Address of message for uppercase
    BL printf
    B done 

char_special:
    LDR r0, =char_special_msg @ Address of message for special character
    BL printf
    B done

int_readerror:
    LDR r0, =input_clear_format
    LDR r1, =input_clear_buffer
    BL scanf
    
    B ask_for_integer

char_readerror:
    LDR r0, =input_clear_format
    LDR r1, =input_clear_buffer
    BL scanf

    B ask_for_char


done:
    MOV r0, #0
    POP {pc}

.data
    .balign 4
    full_name:      .asciz "Michael Boyer\n\n"
    int_input_prompt:   .asciz "Enter an integer: "
    int_input_format:   .asciz "%d"
    int_input_value:    .word 0

    char_input_prompt:  .asciz "Enter a character: "
    char_input_format:  .asciz " %c"
    char_input_value:   .byte 0

    int_geq_hundred_msg: .asciz "The input is greater than or equal to 100.\n"
    int_lt_hundred_msg:  .asciz "The input is less than 100.\n"

    char_lower_msg:     .asciz "Lowercase letter entered.\n"
    char_upper_msg:     .asciz "Upper case letter entered.\n"
    char_special_msg:   .asciz "Special character entered.\n"

    input_clear_format: .asciz "%[^\n]"
    input_clear_buffer: .skip 400
