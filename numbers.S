/* Fully safe GAS/AT&T x86-64 assembly example
* Prints numbers 1 to 5, each on a new line, using Linux syscalls
* 100% safe: counter uses %rcx (not overwritten by syscalls)
* Buffer in .data section
*/

    .section .text
    .globl _start
_start:
    /* counter = 1 (use %r8 because syscall clobbers %rcx) */
    movq $1, %r8

loop_start:
    /* if counter >= 6 -> exit loop */
    cmpq $6, %r8
    jae loop_end          # unsigned >= 6

    /* prepare buffer: [ digit , newline ] */
    lea buffer(%rip), %rsi   # %rsi -> buffer address

    /* convert counter low byte to ASCII and store into buffer[0] */
    movb %r8b, %al           # copy low byte of r8 to al
    addb $'0', %al           # ascii digit
    movb %al, (%rsi)         # buffer[0] = ascii digit

    /* buffer[1] is already newline (10) — we wrote it in data */

    /* syscall: write(1, buffer, 2) */
    movq $1, %rax            # SYS_write = 1
    movq $1, %rdi            # fd = 1 (stdout)
    # %rsi already points to buffer
    movq $2, %rdx            # count = 2 (digit + newline)
    syscall

    /* counter++ */
    incq %r8
    jmp loop_start

loop_end:
    /* exit(0) */
    movq $60, %rax           # SYS_exit = 60
    xorq %rdi, %rdi          # status = 0
    syscall

    .section .data
buffer:
    .byte 0      # will hold digit ascii
    .byte 10     # newline '\n'

    .section .note.GNU-stack,"",@progbits

# This is for fun to practice assembly for X86-64.

/* 
* I am using -nostdlib in command:
* Don't link any standard libraries or startup code; 
* I'll handle entry and exit myself.”
* because we haven't any entry point, here.
* here's the command, I am using: clang -nostdlib -o numbers numbers.S
*/
