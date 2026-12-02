# CE119 Lab04 - TN1: phep cong, co nho C va tran V
# Sinh vien: Vo Minh Quan - MSSV 25521513 (d = 3)
.data
pairs: .word 0x7FFFFFFF, 0x00000001
       .word 0xFFFFFFFF, 0x00000001
       .word 0x80000000, 0x80000000
       .word 0x00000001, 0x00000002
       .word 0x40000000, 0x3FFFFFFF     # P(3)
npair: .word 5
.text
.globl main
# main: goi add_flags cho tung cap, in (tong, ma co) bang print_pair
# $s0 = con tro mang, $s1 = so cap con lai
main:
    la   $s0, pairs
    lw   $s1, npair
m_loop:
    beq  $s1, $zero, m_exit
    lw   $a0, 0($s0)
    lw   $a1, 4($s0)
    jal  add_flags
    move $a0, $v0           # tong
    move $a1, $v1           # C + 2V
    jal  print_pair
    addiu $s0, $s0, 8
    addiu $s1, $s1, -1
    j    m_loop
m_exit:
    li   $v0, 10
    syscall

#----------------------------------------------------------------
# add_flags: cong A + B, tinh co nho C (khong dau) va tran V (co dau)
# vao : $a0 = A, $a1 = B
# ra  : $v0 = 32 bit thap cua A + B, $v1 = C + 2V
# dung: $t0, $t1, $t2 ; thu tuc la, khong re nhanh
#----------------------------------------------------------------
add_flags:
    addu $v0, $a0, $a1      # S = A + B (khong bat tran)
    sltu $t0, $v0, $a0      # C = 1 neu S < A (khong dau)
    xor  $t1, $a0, $v0      # bit 31 = dau(A) != dau(S)
    xor  $t2, $a1, $v0      # bit 31 = dau(B) != dau(S)
    and  $t1, $t1, $t2      # bit 31 = A, B cung dau va S khac dau
    srl  $t1, $t1, 31       # V
    sll  $t1, $t1, 1        # 2V
    or   $v1, $t0, $t1      # C + 2V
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
