# CE119 Lab04 - Mo rong: chia co dau div_sw va doi so co dau itoa
# Sinh vien: Vo Minh Quan - MSSV 25521513
.data
dpairs: .word 7, 2
        .word -7, 2
        .word 7, -2
        .word -7, -2
        .word 0x80000000, -1
ndpair: .word 5
ivals:  .word -2147483648, -7, 0, 25521513, 2147483647
nival:  .word 5
buf:    .space 16
s_sw:   .asciiz "div_sw: "
s_hw:   .asciiz "   div: "
s_it:   .asciiz "--- itoa / syscall 1 ---\n"
.text
.globl main
main:
    la   $s0, dpairs
    lw   $s1, ndpair
d_loop:
    beq  $s1, $zero, d_end
    lw   $s2, 0($s0)
    lw   $s3, 4($s0)
    move $a0, $s2
    move $a1, $s3
    jal  div_sw
    move $s4, $v0
    move $s5, $v1
    li   $v0, 4
    la   $a0, s_sw
    syscall
    move $a0, $s4
    move $a1, $s5
    jal  print_dec2
    li   $v0, 4
    la   $a0, s_hw
    syscall
    div  $s2, $s3           # lenh div cua MARS de doi chieu
    mflo $a0
    mfhi $a1
    jal  print_dec2
    li   $v0, 11
    li   $a0, 10
    syscall
    addiu $s0, $s0, 8
    addiu $s1, $s1, -1
    j    d_loop
d_end:
    li   $v0, 4
    la   $a0, s_it
    syscall
    la   $s0, ivals
    lw   $s1, nival
i_loop:
    beq  $s1, $zero, i_end
    lw   $s2, 0($s0)
    move $a0, $s2
    la   $a1, buf
    jal  itoa
    li   $v0, 4
    la   $a0, buf
    syscall
    li   $v0, 11
    li   $a0, 47            # '/'
    syscall
    li   $v0, 1
    move $a0, $s2
    syscall
    li   $v0, 11
    li   $a0, 10
    syscall
    addiu $s0, $s0, 4
    addiu $s1, $s1, -1
    j    i_loop
i_end:
    li   $v0, 10
    syscall

# print_dec2: in $a0, $a1 dang thap phan co dau, cach nhau dau phay
# vao: $a0, $a1 ; dung: $t9, $v0 ; thu tuc la
print_dec2:
    move $t9, $a1
    li   $v0, 1
    syscall
    li   $a0, 44            # ','
    li   $v0, 11
    syscall
    move $a0, $t9
    li   $v0, 1
    syscall
    jr   $ra

#----------------------------------------------------------------
# div_sw: chia co dau theo slide: chia hai tri tuyet doi bang divu_sw,
#         doi dau thuong neu trai dau, so du = so bi chia - thuong * so chia
# vao : $a0 = so bi chia, $a1 = so chia (co dau)
# ra  : $v0 = thuong, $v1 = so du
# dung: $s0 = A, $s1 = B, $s2 = thuong, $ra (khung 16 byte), $t0
# goi : divu_sw, multu_sw (lay 32 bit thap cua thuong * so chia)
#----------------------------------------------------------------
div_sw:
    addi $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s0, 8($sp)
    sw   $s1, 4($sp)
    sw   $s2, 0($sp)
    move $s0, $a0
    move $s1, $a1
    sra  $t0, $a0, 31       # |A|
    xor  $a0, $a0, $t0
    subu $a0, $a0, $t0
    sra  $t0, $a1, 31       # |B|
    xor  $a1, $a1, $t0
    subu $a1, $a1, $t0
    jal  divu_sw            # v0 = |A| / |B|
    xor  $t0, $s0, $s1
    bgez $t0, dvs_pos
    subu $v0, $zero, $v0    # trai dau: doi dau thuong
dvs_pos:
    move $s2, $v0
    move $a0, $v0           # thuong * so chia (32 bit thap)
    move $a1, $s1
    jal  multu_sw
    subu $v1, $s0, $v0      # so du = A - thuong * B
    move $v0, $s2
    lw   $s2, 0($sp)
    lw   $s1, 4($sp)
    lw   $s0, 8($sp)
    lw   $ra, 12($sp)
    addi $sp, $sp, 16
    jr   $ra

#----------------------------------------------------------------
# itoa: doi so co dau sang chuoi thap phan (in '-' roi goi utoa)
# vao : $a0 = gia tri co dau, $a1 = vung dem (>= 12 byte)
# ra  : $v0 = so ky tu (ke ca dau '-')
# dung: $s0 = 1 neu am, $ra (khung 8 byte), $t0 ; goi utoa
#----------------------------------------------------------------
itoa:
    addi $sp, $sp, -8
    sw   $ra, 4($sp)
    sw   $s0, 0($sp)
    slt  $s0, $a0, $zero    # s0 = 1 neu am
    beq  $s0, $zero, it_call
    li   $t0, 45            # '-'
    sb   $t0, 0($a1)
    addiu $a1, $a1, 1
    subu $a0, $zero, $a0    # |gia tri| (khong dau, 0x80000000 -> 2147483648)
it_call:
    jal  utoa
    addu $v0, $v0, $s0
    lw   $s0, 0($sp)
    lw   $ra, 4($sp)
    addi $sp, $sp, 8
    jr   $ra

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
