# CE119 Lab04 - TN3: phep chia bang phan mem va doi so sang chuoi thap phan
# Sinh vien: Vo Minh Quan - MSSV 25521513 (d = 3, a = 43, b = 6)
.data
dpairs: .word 43, 6                   # a(d) : b(d) (Buoc 3.1)
        .word 100, 7
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25521513, 10            # N : 10
        .word 12345, 0
ndpair: .word 6
uvals:  .word 0, 7, 10, 4294967295, 25521513, 1000000003
nuval:  .word 6
mvals:  .word 4294967295, 25521513, 9 # Cau 3.3
buf:    .space 16
s_div:  .asciiz "--- Buoc 3.2: divu_sw / divu (thuong so_du) ---\n"
s_utoa: .asciiz "--- Buoc 3.3: utoa / syscall 36 ---\n"
s_mag:  .asciiz "--- Cau 3.3: (x * 0xCCCCCCCD) >> 35 / divu ---\n"
.text
.globl main
main:
    li   $v0, 4
    la   $a0, s_div
    syscall
    la   $s0, dpairs        # $s0 = con tro, $s1 = dem, $s2 = A, $s3 = B
    lw   $s1, ndpair
d_loop:
    beq  $s1, $zero, d_end
    lw   $s2, 0($s0)
    lw   $s3, 4($s0)
    move $a0, $s2           # divu_sw
    move $a1, $s3
    jal  divu_sw
    move $a0, $v0
    move $a1, $v1
    jal  print_pair
    mtlo $zero              # xoa hi, lo truoc divu de thay ro khi chia cho 0
    mthi $zero
    divu $s2, $s3           # divu (phan cung)
    mflo $a0
    mfhi $a1
    jal  print_pair
    addiu $s0, $s0, 8
    addiu $s1, $s1, -1
    j    d_loop
d_end:
    li   $v0, 4
    la   $a0, s_utoa
    syscall
    la   $s0, uvals
    lw   $s1, nuval
u_loop:
    beq  $s1, $zero, u_end
    lw   $s2, 0($s0)
    move $a0, $s2
    la   $a1, buf
    jal  utoa
    li   $v0, 4             # chuoi do utoa tao
    la   $a0, buf
    syscall
    li   $v0, 11
    li   $a0, 47            # '/'
    syscall
    li   $v0, 36            # in lai bang syscall 36
    move $a0, $s2
    syscall
    li   $v0, 11
    li   $a0, 10
    syscall
    addiu $s0, $s0, 4
    addiu $s1, $s1, -1
    j    u_loop
u_end:
    li   $v0, 4
    la   $a0, s_mag
    syscall
    la   $s0, mvals
    li   $s1, 3
g_loop:
    beq  $s1, $zero, g_end
    lw   $s2, 0($s0)
    li   $t0, 0xCCCCCCCD
    multu $s2, $t0
    mfhi $a0
    srl  $a0, $a0, 3        # thuong = hi >> 3
    li   $t0, 10
    divu $s2, $t0
    mflo $a1
    jal  print_pair
    addiu $s0, $s0, 4
    addiu $s1, $s1, -1
    j    g_loop
g_end:
    li   $v0, 10
    syscall

#----------------------------------------------------------------
# divu_sw: chia khong dau theo giai thuat slide (33 buoc)
# vao : $a0 = so bi chia, $a1 = so chia
# ra  : $v0 = thuong, $v1 = so du ; chia cho 0: $v0 = 0xFFFFFFFF, $v1 = so bi chia
# dung: $t0,$t1 = so du 64 bit (thap, cao), $t2,$t3 = so chia 64 bit (thap, cao),
#       $t4 = dem buoc, $t5 tam ; thu tuc la
#----------------------------------------------------------------
divu_sw:
    bne  $a1, $zero, dv_ok  # kiem tra chia cho 0
    li   $v0, -1
    move $v1, $a0
    jr   $ra
dv_ok:
    move $t0, $a0           # so du = so bi chia (nua thap)
    move $t1, $zero
    move $t2, $zero         # so chia o nua cao
    move $t3, $a1
    move $v0, $zero         # thuong = 0
    li   $t4, 33
dv_loop:
    sltu $t5, $t3, $t1      # so chia <= so du ? (so sanh 64 bit)
    bne  $t5, $zero, dv_sub
    bne  $t3, $t1, dv_no
    sltu $t5, $t0, $t2
    bne  $t5, $zero, dv_no
dv_sub:
    sltu $t5, $t0, $t2      # muon tu nua thap
    subu $t0, $t0, $t2      # so du -= so chia (64 bit)
    subu $t1, $t1, $t3
    subu $t1, $t1, $t5
    sll  $v0, $v0, 1        # thuong = thuong << 1 | 1
    ori  $v0, $v0, 1
    j    dv_shift
dv_no:
    sll  $v0, $v0, 1        # thuong = thuong << 1
dv_shift:
    sll  $t5, $t3, 31       # dich phai so chia 64 bit
    srl  $t2, $t2, 1
    or   $t2, $t2, $t5
    srl  $t3, $t3, 1
    addiu $t4, $t4, -1
    bne  $t4, $zero, dv_loop
    move $v1, $t0           # so du (nua cao luon = 0)
    jr   $ra

#----------------------------------------------------------------
# rev_range: dao tai cho doan buf[l..r] (sua tu LAB 03 theo giao dien LAB 04)
# vao : $a0 = dia chi vung dem, $a1 = l, $a2 = r ; khong tra gia tri
# dung: $a1, $a2, $t0, $t1, $t2 ; thu tuc la
#----------------------------------------------------------------
rev_range:
    addu $a1, $a0, $a1      # dia chi buf[l]
    addu $a2, $a0, $a2      # dia chi buf[r]
    sltu $t2, $a1, $a2
    beq  $t2, $zero, rr_done
rr_loop:
    lbu  $t0, 0($a1)
    lbu  $t1, 0($a2)
    sb   $t1, 0($a1)
    sb   $t0, 0($a2)
    addiu $a1, $a1, 1
    addiu $a2, $a2, -1
    sltu $t2, $a1, $a2
    bne  $t2, $zero, rr_loop
rr_done:
    jr   $ra

#----------------------------------------------------------------
# utoa: doi so khong dau sang chuoi thap phan
# vao : $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
# ra  : $v0 = so chu so ; chuoi ket thuc bang byte 0
# dung: $s0 = gia tri con lai, $s1 = dau vung dem, $s2 = con tro ghi,
#       $ra (khung 16 byte), $t0 ; goi divu_sw, rev_range
#----------------------------------------------------------------
utoa:
    addi $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s0, 8($sp)
    sw   $s1, 4($sp)
    sw   $s2, 0($sp)
    move $s0, $a0
    move $s1, $a1
    move $s2, $a1
ut_loop:                    # lay chu so thap nhat (do-while: 0 -> "0")
    move $a0, $s0
    li   $a1, 10
    jal  divu_sw            # v0 = s0 / 10, v1 = s0 % 10
    addiu $t0, $v1, 48      # '0' + chu so
    sb   $t0, 0($s2)
    addiu $s2, $s2, 1
    move $s0, $v0
    bne  $s0, $zero, ut_loop
    sb   $zero, 0($s2)      # ket thuc chuoi
    subu $s0, $s2, $s1      # so chu so
    move $a0, $s1           # dao chuoi buf[0 .. n-1]
    move $a1, $zero
    addiu $a2, $s0, -1
    jal  rev_range
    move $v0, $s0
    lw   $s2, 0($sp)
    lw   $s1, 4($sp)
    lw   $s0, 8($sp)
    lw   $ra, 12($sp)
    addi $sp, $sp, 16
    jr   $ra

#----------------------------------------------------------------
# utoa_hw: nhu utoa nhung dung lenh divu phan cung (de do)
# vao : $a0 = gia tri, $a1 = dia chi vung dem ; ra: $v0 = so chu so
# dung: $s0, $s1, $s2, $ra (khung 16 byte), $t0 ; goi rev_range
#----------------------------------------------------------------
utoa_hw:
    addi $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s0, 8($sp)
    sw   $s1, 4($sp)
    sw   $s2, 0($sp)
    move $s0, $a0
    move $s1, $a1
    move $s2, $a1
uh_loop:
    li   $t0, 10
    divu $s0, $t0
    mflo $v0
    mfhi $v1
    addiu $t0, $v1, 48
    sb   $t0, 0($s2)
    addiu $s2, $s2, 1
    move $s0, $v0
    bne  $s0, $zero, uh_loop
    sb   $zero, 0($s2)
    subu $s0, $s2, $s1
    move $a0, $s1
    move $a1, $zero
    addiu $a2, $s0, -1
    jal  rev_range
    move $v0, $s0
    lw   $s2, 0($sp)
    lw   $s1, 4($sp)
    lw   $s0, 8($sp)
    lw   $ra, 12($sp)
    addi $sp, $sp, 16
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
