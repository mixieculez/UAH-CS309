/* Lab 5 - Furniture Factory Saw
 *
 * Filename: boyer5.s
 * Author: Michael Boyer
 * Email: mab0121@uah.edu
 * Course: CS 309-01 Fall 2026
 * Purpose: This program simulates a furniture factory saw that cuts boards to
 *           user-specified lengths. It tracks the number and total length of
 *           pieces cut, displays the remaining length of each board, and
 *           reports the total waste when all boards are shorter than 6 inches.
 *
 * To assemble, link, and run:
 * gcc -g -o boyer5 boyer5.s
 * ./boyer5
 *
 * To debug in gdb:
 * gdb ./boyer5
 */

.global main

main:
    PUSH {r4, r5, r6, lr}      @ Save the return address and registers

    @ Display saw and inventory
    LDR r0, =saw_name_msg
    BL printf
    B print_inventory

get_input:
    @ Print the input prompt
    LDR r0, =get_input_msg
    BL printf

    @ Get input from user
    LDR r0, =get_input_buffer @ Address to the text buffer
    MOV r1, #100              @ Buffer size
    LDR r2, =stdin            @ Reading from STDIN
    LDR r2, [r2]
    BL fgets

    @ Stop on EOF or read failure instead of repeatedly prompting
    CMP r0, #0
    BEQ input_closed

    @ Check for a full buffer before parsing
    MOV r4, #0

check_line_length:
    LDRB r5, [r0, r4]
    CMP r5, #10         @ Checking for newline
    BEQ start_parsing
    CMP r5, #0          @ Checking for null terminator
    BEQ check_line_end
    ADD r4, r4, #1      @ Increment counter and continue checking
    B check_line_length

check_line_end:
    CMP r4, #99         @ Check if user filled up the buffer
    BEQ discard_line

start_parsing:
    @ Parse the line as decimal digits only
    MOV r3, #0                  @ Number being built
    MOV r4, #0                  @ Number of digits parsed

check_loop:
    @ Load requested byte from input buffer
    LDRB r5, [r0, r4]

    @ Check for newline or null terminator to end parsing
    CMP r5, #10
    BEQ input_parsed
    CMP r5, #0
    BEQ input_parsed

    @ Check if the character is a digit
    CMP r5, #'0'
    BLO invalid_input
    CMP r5, #'9'
    BHI invalid_input

    @ Convert it to a digit
    SUB r5, r5, #'0'

    @ Update the number being built
    @ number = number * 10 + digit
    ADD r3, r3, r3, LSL #2
    ADD r3, r5, r3, LSL #1
    CMP r3, #144                 @ Reject before a later digit can overflow
    BHI invalid_input

    @ Increment counter and continue parsing
    ADD r4, r4, #1
    B check_loop

input_parsed:
    @ Reject an empty line
    CMP r4, #0
    BEQ invalid_input

    @ Reject lengths below 6
    CMP r3, #6
    BLO invalid_input

    @ If finished, branch to rest of program
    B check_board_one

discard_line:
    @ Discard the rest of an overlong line, including its newline
    BL getchar
    CMP r0, #10
    BEQ invalid_input
    CMN r0, #1                  @ getchar returns EOF as -1
    BNE discard_line
    B input_closed

input_closed:
    MOV r0, #0
    B done

invalid_input:
    @ Print statement for invalid input and branch back to get_input
    LDR r0, =invalid_input_msg
    BL printf
    B get_input


check_board_one:
    LDR r0, =board_one
    LDR r1, [r0]              @ r1 = remaining length of board one
    CMP r1, r3                @ Compare remaining length to requested cut
    BHS make_cut              @ Branch if remaining >= requested

check_board_two:
    LDR r0, =board_two
    LDR r1, [r0]
    CMP r1, r3
    BHS make_cut

check_board_three:
    LDR r0, =board_three
    LDR r1, [r0]
    CMP r1, r3
    BHS make_cut

    B no_board_fits


make_cut:
    @ The board check leaves its address in r0 and its length in r1
    SUB r1, r1, r3
    STR r1, [r0]
    B update_totals

no_board_fits:
    LDR r0, =no_board_fits_msg
    BL printf
    B get_input

update_totals:
    @ Update both totals before calling printf
    LDR r0, =pieces_cut
    LDR r1, [r0]
    ADD r1, r1, #1
    STR r1, [r0]

    LDR r0, =total_cut
    LDR r1, [r0]
    ADD r1, r1, r3
    STR r1, [r0]

print_inventory:
    LDR r0, =pieces_cut
    LDR r1, [r0]
    LDR r0, =total_cut
    LDR r2, [r0]
    LDR r0, =update_totals_msg
    BL printf

    @ Display the current inventory
    @ board 1
    LDR r0, =board_one_msg
    LDR r1, =board_one
    LDR r1, [r1]
    BL printf

    @ board 2
    LDR r0, =board_two_msg
    LDR r1, =board_two
    LDR r1, [r1]
    BL printf

    LDR r0, =board_three_msg
    LDR r1, =board_three
    LDR r1, [r1]
    BL printf

check_finished:
    LDR r0, =board_one
    LDR r1, [r0]
    CMP r1, #6
    BHS get_input

    LDR r0, =board_two
    LDR r1, [r0]
    CMP r1, #6
    BHS get_input

    LDR r0, =board_three
    LDR r1, [r0]
    CMP r1, #6
    BHS get_input

finish:
    @ Add the remaining board lengths and display the waste
    LDR r0, =board_one
    LDR r1, [r0]

    LDR r0, =board_two
    LDR r2, [r0]
    ADD r1, r1, r2

    LDR r0, =board_three
    LDR r2, [r0]
    ADD r1, r1, r2

    LDR r0, =waste_msg
    BL printf

done:
    MOV r0, #0
    POP {r4, r5, r6, pc}       @ Return from main


.data
.balign 4

saw_name_msg: .asciz "Cut-It-Up Saw\n"
get_input_msg: .asciz "Enter a cut length (6-144in): "
get_input_buffer: .space 100
invalid_input_msg: .asciz "Invalid input. Enter a whole number from 6 to 144.\n"
no_board_fits_msg: .asciz "No board is long enough for that cut.\n"
update_totals_msg: .asciz "Boards cut so far: %d\nLinear length of boards cut so far: %d inches\n"
board_one_msg: .asciz "Board 1: %d inches\n"
board_two_msg: .asciz "Board 2: %d inches\n"
board_three_msg: .asciz "Board 3: %d inches\n"
waste_msg: .asciz "Inventory levels have dropped below minimum levels and will now terminate. Waste is %d inches.\n"

.balign 4
pieces_cut:  .word 0
total_cut:   .word 0
board_one:   .word 144
board_two:   .word 144
board_three: .word 144
