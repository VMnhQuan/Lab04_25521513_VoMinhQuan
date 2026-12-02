# CE119 Lab04 - TN2: phep nhan dich-cong 32 x 32 -> 64 bit
# Sinh vien: Vo Minh Quan - MSSV 25521513 (d = 3, x = 9, y = 10)
# Moi cap in 4 dong (cao thap): multu_sw, multu, mult_sw, mult
.data
pairs: .word 9, 10                       # x(d) x y(d) (Buoc 2.2)
       .word 0xFFFFFFFF, 0xFFFFFFFF
       .word 0x80000000, 0x80000000
       .word 0x7FFFFFFF, 0x80000000
       .word 25521513, 25521513          # N x N
       .word -25521513, 25521513         # (-N) x N
npair: .word 6
.text
.globl main
# $s0 = con tro mang, $s1 = so cap con lai, $s2 = A, $s3 = B
main:
    la   $s0, pairs
    lw   $s1, npair
m_loop:
    beq  $s1, $zero, m_exit
    lw   $s2, 0($s0)
    lw   $s3, 4($s0)
    move $a0, $s2           # 1) multu_sw
    move $a1, $s3
    jal  multu_sw
    move $a0, $v1
    move $a1, $v0
    jal  print_pair
    multu $s2, $s3          # 2) multu (doi chieu)
    mfhi $a0
    mflo $a1
    jal  print_pair
    move $a0, $s2           # 3) mult_sw
    move $a1, $s3
    jal  mult_sw
    move $a0, $v1
    move $a1, $v0
    jal  print_pair
    mult $s2, $s3           # 4) mult (doi chieu)
    mfhi $a0
    mflo $a1
    jal  print_pair
    li   $a0, 10            # dong trong giua cac cap
    li   $v0, 11
    syscall
    addiu $s0, $s0, 8
    addiu $s1, $s1, -1
    j    m_loop
m_exit:
    li   $v0, 10
    syscall

#----------------------------------------------------------------
# multu_sw: nhan khong dau 32 x 32 -> 64 bit bang dich-cong (32 vong)
# vao : $a0 = so bi nhan, $a1 = so nhan
# ra  : $v0 = 32 bit thap, $v1 = 32 bit cao cua tich
# dung: $t0,$t1 = so bi nhan 64 bit (thap, cao), $t2 = so nhan,
#       $t3 = dem vong, $t4, $t5 tam ; thu tuc la
#----------------------------------------------------------------
multu_sw:
    move $t0, $a0           # so bi nhan (thap)
    move $t1, $zero         # so bi nhan (cao) = 0
    move $t2, $a1           # so nhan
    move $v0, $zero         # tich = 0
    move $v1, $zero
    li   $t3, 32
mu_loop:
    andi $t4, $t2, 1        # bit 0 cua so nhan
    beq  $t4, $zero, mu_shift
    addu $v0, $v0, $t0      # tich += so bi nhan (64 bit)
    sltu $t5, $v0, $t0      # nho tu nua thap
    addu $v1, $v1, $t1
    addu $v1, $v1, $t5
mu_shift:
    srl  $t5, $t0, 31       # dich trai so bi nhan 64 bit
    sll  $t1, $t1, 1
    or   $t1, $t1, $t5
    sll  $t0, $t0, 1
    srl  $t2, $t2, 1        # dich phai so nhan
    addiu $t3, $t3, -1
    bne  $t3, $zero, mu_loop
    jr   $ra

#----------------------------------------------------------------
# mult_sw: nhan co dau (bu 2) 32 x 32 -> 64 bit
# vao : $a0, $a1 (co dau)
# ra  : $v0 = 32 bit thap, $v1 = 32 bit cao cua tich co dau
# dung: $s0 = dau cua tich (bit 31), $ra (cat vao khung 8 byte), $t0
# goi : multu_sw voi hai tri tuyet doi
#----------------------------------------------------------------
mult_sw:
    addi $sp, $sp, -8
    sw   $ra, 4($sp)
    sw   $s0, 0($sp)
    xor  $s0, $a0, $a1      # bit 31 = dau cua tich
    sra  $t0, $a0, 31       # |a0| = (a0 xor m) - m, m = 0 hoac -1
    xor  $a0, $a0, $t0
    subu $a0, $a0, $t0
    sra  $t0, $a1, 31       # |a1|
    xor  $a1, $a1, $t0
    subu $a1, $a1, $t0
    jal  multu_sw
    bgez $s0, ms_done       # tich duong: giu nguyen
    sltu $t0, $zero, $v0    # doi dau 64 bit: muon = (thap != 0)
    subu $v0, $zero, $v0
    subu $v1, $zero, $v1
    subu $v1, $v1, $t0
ms_done:
    lw   $s0, 0($sp)
    lw   $ra, 4($sp)
    addi $sp, $sp, 8
    jr   $ra

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
# vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
    move $t9, $a1
    li   $v0, 34            # in so nguyen dang hex
    syscall
    li   $a0, 32            # dau cach
    li   $v0, 11
    syscall
    move $a0, $t9
    li   $v0, 34
    syscall
    li   $a0, 10            # xuong dong
    li   $v0, 11
    syscall
    jr   $ra
