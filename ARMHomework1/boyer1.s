@ File:    boyer1.s
@ Author:  Michael Boyer
@          mab0121@uah.edu
@          CS 309-02 Fall 2026
@ Date:    09/27/2026
@ Purpose: Print an introductory string for my first ARM Assembly program to
@          the screen using a system service call.
@
@ To compile, link and run:
@ gcc -g -c -o boyer1.o boyer1.s
@ gcc -g -o boyer1 boyer1.o
@ ./boyer1


.global main
main:        @ Must use this label where to start executing the code.

@  Save return to OS on stack.
PUSH {lr}

@ Part 1 - Print message using the system call.
@
@ Use system call to write string to the STDIO
@   r0 - Must contain 1 to output to the standard output device (screen).
@   r1 - Must contain the starting address of the string to be printed. The string
@        has to comply with C coding standards. The string must be declared as a
@        .asciz so that it termimates with a \0 (null) character.
@   r2 - Length of the string to be printed.
@   r7 - Must contain a 4 to write.

    MOV   r7, #0x04    @ A 4 is a write command and has to be in r7.
    MOV   r0, #0x01    @ 01 is the STD (standard) output device.
    MOV   r2, #0x0E    @ Length of string to print (in Hex).
    LDR   r1, =string1 @ Put address of the start of the string in r1
    SVC   0            @ Do the system call

@ Part 2 - Print message using the C function printf
@
@ Use the C library call printf to print the second string. Details on
@ how to use this function is given in the .data section.
@
@   r0 - Must contain the starting address of the string to be printed.


    LDR  r0, =string2 @ Put address of string in r0
    BL   printf       @ Make the call to printf

@ Part 3 - Print last message using system call again

    MOV   r7, #0x04
    MOV   r0, #0x01
    MOV   r2, #0x3E
    LDR   r1, =string3
    SVC   0

@ Return to the OS
POP {pc}

@ Declare the string

.data       @ Lets the OS know it is OK to write to this area of memory.
.balign 4   @ Force a word boundary.
string1: .asciz "Michael Boyer\n"  @Length 0x0E

.balign 4   @ Force a word boundary.
string2: .asciz "My UAH email address is: mab0121@uah.edu.\n" @Length 0x2A

.balign 4   @ Force a word boundary.
string3: .asciz "This is my first ARM Assembly program for CS309-02 Fall 2026.\n" @Length 0x3E

.global printf
@  To use printf:
@     r0 - Contains the starting address of the string to be printed. The string
@          must conform to the C coding standards.
@     r1 - If the string contains an output parameter i.e., %d, %c, etc. register
@          r1 must contain the value to be printed.
@ When the call returns registers: r0, r1, r2, r3 and r12 are changed.

@end of code and end of file. Leave a blank line after this.
