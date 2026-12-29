LDI R0, 5
LDI R1, 1

loop:
    SUB R0, R1
    JZ done
    JMP loop

done:
    ST R0, 0x80
    HALT