# Run ./assemble.sh here after editing. Code starts at byte address 0.
.section .text
.globl _start
_start:
    addi x1, x0, 3
    addi x2, x0, 0
    addi x3, x0, 260
loop:
    add  x2, x2, x1
    addi x1, x1, -1
    beq  x1, x0, done
    jal  x0, loop
done:
    sw   x2, -4(x3)
    lw   x4, -4(x3)
    sub  x5, x0, x4       # -6
    slt  x6, x5, x0       # 1
    slti x7, x5, -6       # 0
    lui  x8, 0x12345
    ori  x8, x8, 0x0a5
    andi x9, x5, 0xff     # 0xfa
    or   x10, x8, x9      # 0x123450ff
    and  x11, x8, x9      # 0xa0
    jal  x12, save
    sw   x0, -4(x3)       # must be skipped
save:
    sw   x10, 0(x3)
    sw   x11, 4(x3)
halt:
    jal  x0, halt
