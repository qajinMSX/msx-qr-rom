; QR ROM - MSX extended BASIC statements (CALL QRCNV / CALL QRLIST / CALL QRBSAVE)
; Cartridge ROM at 4000h-7FFFh (16KB)
; QR spec: versions 1-10, EC level L, byte mode, mask 0 (same as QRFILE.BAS)
        OUTPUT "qrrom.rom"
        ORG 0x4000

; ================= equates =================
PROCNM  EQU 0xFD89
TXTTAB  EQU 0xF676
STREND  EQU 0xF6C6
FRETOP  EQU 0xF69B
VALTYP  EQU 0xF663
CGTABL  EQU 0xF924
SCRMOD  EQU 0xFCAF
FORCLR  EQU 0xF3E9
BAKCLR  EQU 0xF3EA
BDRCLR  EQU 0xF3EB
PUTPNT  EQU 0xF3F8
GETPNT  EQU 0xF3FA
EXPTBL  EQU 0xFCC1

CHGMOD  EQU 0x005F
CHGCLR  EQU 0x0062
WRTVRM  EQU 0x004D
FILVRM  EQU 0x0056
LDIRVM  EQU 0x005C
CHGET   EQU 0x009F
CALSLT  EQU 0x001C
FRMEVL  EQU 0x4C64
ERRADR  EQU 0x406F            ; BASIC error handler (E = code); 0x475A is the FCERR stub
ENASLT  EQU 0x0024
CHSNS   EQU 0x009C
BREAKX  EQU 0x00B7
CURLIN  EQU 0xF41C            ; current line number (0xFFFF in direct mode)
SAVSP   EQU 0xF6B1            ; SP saved by the interpreter at statement start
EVTFLG  EQU 0xFC9B            ; INTFLG: KEYINT latch (3 = Ctrl+STOP pressed);
                              ; a fixed system variable on every MSX
                              ; generation. The interpreter checks and
                              ; clears it at every statement boundary and
                              ; performs the Break itself, so no
                              ; BASIC-version-specific break handler
                              ; address is needed (see wait_key).
STPTRP  EQU 0xFC6A            ; ON STOP trap entry in TRPTBL (fixed system
                              ; variable): bit 0 = enabled, bit 2 = occurred
TRPCNT  EQU 0xFBD8            ; pending-trap counter (fixed system variable),
                              ; bumped when a trap entry newly occurs

WS_SIZE EQU 2560
; workspace buffer offsets
O_PAYLOAD EQU 0          ; 271 bytes
O_DCW     EQU 271        ; 274
O_ECBUF   EQU 545        ; 72
O_GEN     EQU 617        ; 31
O_GTMP    EQU 648        ; 31
O_RES     EQU 679        ; 30
O_FINAL   EQU 709        ; 346
O_MAT     EQU 1055       ; 456
O_FIL     EQU 1511       ; 456
O_VARS    EQU 1967
; workspace variable offsets
V_VER     EQU O_VARS+0
V_NN      EQU O_VARS+1
V_ECL     EQU O_VARS+2
V_NB      EQU O_VARS+3
V_MAXBL   EQU O_VARS+4
V_BLN     EQU O_VARS+5   ; 4 bytes
V_BST     EQU O_VARS+9   ; 8 bytes (4 dw)
V_PLEN    EQU O_VARS+17  ; dw
V_TCW     EQU O_VARS+19  ; dw
V_FLEN    EQU O_VARS+21  ; dw
V_SC      EQU O_VARS+23
V_OX      EQU O_VARS+24
V_OY      EQU O_VARS+25
V_BOXW    EQU O_VARS+26
V_SHEET   EQU O_VARS+27  ; dw
V_TOTSH   EQU O_VARS+29  ; dw
V_VINFB   EQU O_VARS+31  ; 3 bytes
V_SVSCR   EQU O_VARS+34
V_SVFOR   EQU O_VARS+35
V_SVBAK   EQU O_VARS+36
V_SVBDR   EQU O_VARS+37
V_LBL     EQU O_VARS+38  ; 24 bytes
V_BBNB    EQU O_VARS+62
V_BBCNT   EQU O_VARS+63
V_BBLEN   EQU O_VARS+64
V_BBMAX   EQU O_VARS+65
V_BBOFF   EQU O_VARS+66  ; dw
V_TMPI    EQU O_VARS+68
V_TMPJ    EQU O_VARS+69
V_TMPC    EQU O_VARS+70
V_TMPR    EQU O_VARS+71
V_TMPL    EQU O_VARS+72
V_FP      EQU O_VARS+73  ; dw
V_RSP     EQU O_VARS+75  ; dw
V_RSD     EQU O_VARS+77  ; dw
V_RSL     EQU O_VARS+79
V_ECST    EQU O_VARS+80  ; dw
V_DX      EQU O_VARS+82
V_DY      EQU O_VARS+83
V_FX      EQU O_VARS+84
V_FY      EQU O_VARS+85
V_AL1     EQU O_VARS+86
V_AL2     EQU O_VARS+87
V_AL3     EQU O_VARS+88
V_ALN     EQU O_VARS+89
V_COL     EQU O_VARS+90
V_ROW     EQU O_VARS+91
V_DIR     EQU O_VARS+92
V_CC      EQU O_VARS+93
V_BP      EQU O_VARS+94  ; dw
V_BM      EQU O_VARS+96
V_CURB    EQU O_VARS+97
V_STEPS   EQU O_VARS+98  ; dw
V_FMT     EQU O_VARS+100 ; dw
V_I3      EQU O_VARS+102
V_IDIV    EQU O_VARS+103
V_REM     EQU O_VARS+104
V_LINE    EQU O_VARS+106 ; 24 bytes
V_LB      EQU O_VARS+130
V_LN      EQU O_VARS+131
V_LP      EQU O_VARS+132
V_RY      EQU O_VARS+133
V_RMY     EQU O_VARS+134
V_RS      EQU O_VARS+135
V_RMX     EQU O_VARS+136
V_RV      EQU O_VARS+137
V_GA      EQU O_VARS+138 ; dw
V_GP      EQU O_VARS+140 ; dw
V_DQ      EQU O_VARS+142 ; dw
V_DN      EQU O_VARS+144
V_DEC     EQU O_VARS+145 ; 5 bytes
V_BPX     EQU O_VARS+150
V_STAGE   EQU O_VARS+151
V_BLK     EQU O_VARS+152
V_BWC     EQU O_VARS+153
V_BWN     EQU O_VARS+154
V_FCB     EQU O_VARS+156 ; 37 bytes
V_FNAME   EQU O_VARS+196 ; 16 bytes
V_FNLEN   EQU O_VARS+212
V_FSIZE   EQU O_VARS+213 ; 4 bytes (file size / total length)
V_FOFF    EQU O_VARS+217 ; 4 bytes (current offset)
V_CNT     EQU O_VARS+221 ; dw (data bytes in the current sheet)
; (offset +223 is unused: V_HDR is a word, defined at +277 below)
V_LSTART  EQU O_VARS+224 ; dw
V_LEND    EQU O_VARS+226 ; dw
V_LMODE   EQU O_VARS+228
V_SRC     EQU O_VARS+229 ; dw (memory source base)
V_LASTL   EQU O_VARS+231 ; dw (last selected line link)
V_DPTR    EQU O_VARS+233 ; dw (detokenizer body pointer)
V_DMODE   EQU O_VARS+235
V_DPOS    EQU O_VARS+236 ; 4 bytes (detok output position)
V_DSKIP   EQU O_VARS+240 ; 4 bytes (detok skip target)
V_DWANT   EQU O_VARS+244 ; dw (detok bytes wanted)
V_DST     EQU O_VARS+246 ; dw (detok store pointer)
V_DEMIT   EQU O_VARS+248 ; dw (detok bytes stored)
V_FDIG    EQU O_VARS+250 ; 16 bytes (float digit buffer)
V_FE      EQU O_VARS+266
V_FND     EQU O_VARS+267
V_FDBL    EQU O_VARS+268
V_DB      EQU O_VARS+269
V_DSCR    EQU O_VARS+270
V_NPLEN   EQU O_VARS+271 ; dw (filename length, NOT incl. any terminator; 0 = no name)
V_CAP     EQU O_VARS+273 ; dw (per-sheet data capacity = 271 - (4 + V_NPLEN))
V_ID      EQU O_VARS+275 ; db (payload identifier: 'F' QRCNV, 'L' QRLIST binary,
                         ;     'A' QRLIST ASCII, 'B' QRBSAVE)
V_HDR     EQU O_VARS+277 ; dw (sheet header size = 4 + V_NPLEN)
; (offsets +279..+302 are unused: they held the old break trampoline,
;  removed when the break transfer switched to the INTFLG mechanism)
V_BDST    EQU O_VARS+303 ; dw (binary-walk store pointer)
V_BSKIP   EQU O_VARS+305 ; dw (binary-walk bytes left to skip)
V_BWANT   EQU O_VARS+307 ; dw (binary-walk bytes left to store)
V_BTMP    EQU O_VARS+309 ; db (bemit byte holder)
; The filename (<= 255 bytes, no terminator) is stored in its own buffer at
; the end of the workspace: every sheet's header copies it, and it must
; survive draw_sheet (build_codewords overwrites O_DCW), so it cannot live
; in O_DCW like the previous name-prefix design did.
O_NBUF    EQU 2304       ; 256 bytes (offsets 2304..2559 of WS_SIZE 2560)
BDOS      EQU 0xF37D            ; Disk BASIC BDOS vector (JP to trampoline)

; ================= cartridge header =================
        DB "AB"
        DW init
        DW statement
        DW 0
        DW 0
        DW 0, 0, 0
init:
        RET

; ================= statement handler =================
statement:
        LD DE, name_qrcnv
        CALL cmp_name
        JP Z, do_qrcnv
        LD DE, name_qrlist
        CALL cmp_name
        JP Z, do_qrlist
        LD DE, name_qrbsave
        CALL cmp_name
        JP Z, do_qrbsave
        IFDEF DEV
        LD DE, name_qrtst
        CALL cmp_name
        JP Z, do_qrtst
        LD DE, name_qrtst2
        CALL cmp_name
        JP Z, do_qrtst2
        LD DE, name_qrtst3
        CALL cmp_name
        JP Z, do_qrtst3
        LD DE, name_qrtst4
        CALL cmp_name
        JP Z, do_qrtst4
        LD DE, name_qrtst7
        CALL cmp_name
        JP Z, do_qrtst7
        LD DE, name_qrtst8
        CALL cmp_name
        JP Z, do_qrtst8
        LD DE, name_qrtst5
        CALL cmp_name
        JP Z, do_qrtst5
        LD DE, name_qrtst6
        CALL cmp_name
        JP Z, do_qrtst6
        LD DE, name_qrtst9
        CALL cmp_name
        JP Z, do_qrtst9
        LD DE, name_qrt10
        CALL cmp_name
        JP Z, do_qrt10
        LD DE, name_qrt11
        CALL cmp_name
        JP Z, do_qrt11
        ENDIF
        SCF
        RET

do_qrcnv:
        ; HL -> '(' : evaluate the filename expression with FRMEVL
        LD IY, (EXPTBL - 1)
        LD IX, FRMEVL
        CALL CALSLT
        PUSH HL                 ; save return text pointer
        LD A, (VALTYP)
        CP 3
        JR Z, .qc_str
        LD E, 13                ; Type mismatch
        JP throw_err
.qc_str:
        CALL claim_ws
        ; the result descriptor is reached through the pointer at DAC+2
        ; (0xF7F8): [len][addr lo][addr hi] - copy the name out now
        LD HL, (0xF7F8)
        LD A, (HL)
        CP 15
        JR C, .qc_lenok
        LD E, 5                 ; too long: Illegal function call
        JP throw_err
.qc_lenok:
        PUSH HL                 ; save descriptor ptr (wr8 clobbers HL)
        LD DE, V_FNLEN
        CALL wr8
        POP HL
        INC HL
        LD E, (HL)
        INC HL
        LD D, (HL)              ; DE = string address
        PUSH DE                 ; save string addr (ws_ptr clobbers HL)
        LD DE, V_FNAME
        CALL ws_ptr             ; HL = &FNAME
        POP DE                  ; DE = string addr
        EX DE, HL               ; HL = src, DE = dst
        PUSH HL                 ; reload the saved length into B
        PUSH DE
        LD DE, V_FNLEN
        CALL rd8
        LD B, A
        POP DE
        POP HL
        OR A
        JR Z, .qc_copied
.qc_copy:
        LD A, (HL)
        INC HL
        LD (DE), A
        INC DE
        DJNZ .qc_copy
.qc_copied:
        CALL parse_fname        ; FNAME -> FCB (throws 5 on bad name)
        ; embedded name: the argument string minus a leading drive spec
        ; (one char + ':'), letter case exactly as given
        LD DE, V_FNLEN
        CALL rd8                ; A = name length
        LD B, A                 ; B = length (helpers preserve B)
        LD DE, V_FNAME
        CALL ws_ptr             ; HL = &FNAME (src)
        LD A, B
        CP 2
        JR C, .qc_nmset
        PUSH HL
        INC HL
        LD A, (HL)              ; FNAME[1]
        POP HL
        CP ':'
        JR NZ, .qc_nmset
        INC HL
        INC HL                  ; src = &FNAME + 2
        LD A, B
        SUB 2
        LD B, A                 ; length -= 2
.qc_nmset:
        LD A, B                 ; A = stripped length, HL = src
        OR A
        JR Z, .qc_nmnone
        CALL set_name           ; copy to O_NBUF, set V_NPLEN
        JR .qc_nmdone
.qc_nmnone:
        LD HL, 0
        LD DE, V_NPLEN
        CALL wr16
.qc_nmdone:
        ; open the file (BDOS 0x0F)
        LD DE, V_FCB
        CALL ws_ptr
        EX DE, HL               ; DE = FCB
        LD C, 0x0F
        CALL BDOS
        OR A
        JR Z, .qc_opened
        LD E, 53                ; File not found (verify message on Disk BASIC)
        JP throw_err
.qc_opened:
        ; file size from FCB+16 (4 bytes) -> V_FSIZE (LDIR: wr8 would clobber HL)
        LD DE, V_FCB
        CALL ws_ptr
        LD DE, 16
        ADD HL, DE
        PUSH HL
        LD DE, V_FSIZE
        CALL ws_ptr
        EX DE, HL
        POP HL
        LD BC, 4
        LDIR
        ; record size = 1 (FCB+14)
        LD DE, V_FCB
        CALL ws_ptr
        LD DE, 14
        ADD HL, DE
        LD (HL), 1
        INC HL
        LD (HL), 0
        ; ---- sheet flow
        LD A, 'F'
        LD DE, V_ID
        CALL wr8                ; identifier 'F' (QRCNV)
        CALL sheet_count        ; -> V_TOTSH (dw), uses V_FSIZE
        CALL screen_save
        CALL screen_qr
        LD HL, 1
        LD DE, V_SHEET
        CALL wr16
        XOR A
        LD DE, V_FOFF
        CALL wr8
        LD DE, V_FOFF + 1
        CALL wr8
        LD DE, V_FOFF + 2
        CALL wr8
        LD DE, V_FOFF + 3
        CALL wr8
.qc_sheet:
        CALL file_fill_sheet    ; reads current sheet into PAYLOAD, sets V_PLEN
        CALL draw_sheet
        JR NC, .qc_adv          ; normal key -> advance
        ; abort requested (A=1: quiet return, Ctrl+STOP - the INTFLG
        ;   latch is left set and BASIC itself breaks / fires the
        ;   ON STOP trap at the next statement boundary;
        ;   A=3: quiet return, ESC)
        PUSH AF
        LD DE, V_FCB
        CALL ws_ptr
        EX DE, HL
        LD C, 0x10
        CALL BDOS               ; close the file, as in .qc_done
        CALL screen_restore
        POP AF
        POP HL                  ; return text pointer
        OR A                    ; claim and return normally (all aborts)
        RET
.qc_adv:
        ; advance: SHEET++, FOFF += V_CAP - done inside next check
        LD DE, V_SHEET
        CALL rd16
        LD DE, V_TOTSH
        PUSH HL
        CALL rd16
        POP DE
        OR A
        SBC HL, DE
        JR Z, .qc_done          ; SHEET == TOTSH -> finished
        LD DE, V_SHEET
        CALL rd16
        INC HL
        LD DE, V_SHEET
        CALL wr16
        ; FOFF += V_CAP
        LD DE, V_FOFF
        CALL rd16
        PUSH HL
        LD DE, V_CAP
        CALL rd16               ; HL = CAP
        POP DE                  ; DE = FOFF low word
        ADD HL, DE
        PUSH AF                 ; save carry (helpers clobber flags)
        LD DE, V_FOFF
        CALL wr16
        LD DE, V_FOFF + 2
        CALL rd16
        POP AF
        JR NC, .qc_noffhi
        INC HL
.qc_noffhi:
        LD DE, V_FOFF + 2
        CALL wr16
        JR .qc_sheet
.qc_done:
        ; close file (BDOS 0x10)
        LD DE, V_FCB
        CALL ws_ptr
        EX DE, HL
        LD C, 0x10
        CALL BDOS
        CALL screen_restore
        POP HL                  ; return text pointer
        OR A                    ; claim the statement
        RET

; ws_ptr_off2: DE = offset -> HL = address (same as ws_ptr; alias for readability)
ws_ptr_off2:
        JP ws_ptr

; parse_fname: V_FNAME/V_FNLEN -> FCB at V_FCB (drive, 11 chars space padded)
parse_fname:
        ; zero FCB (37 bytes)
        LD DE, V_FCB
        CALL ws_ptr
        LD (HL), 0
        PUSH HL
        POP DE
        INC DE
        LD BC, 36
        LDIR
        ; name area = spaces
        LD DE, V_FCB
        CALL ws_ptr
        INC HL
        LD A, ' '
        LD B, 11
.pf_sp:
        LD (HL), A
        INC HL
        DJNZ .pf_sp
        ; source pointer: FNAME addr in a var (use V_GP as scratch ptr)
        LD DE, V_FNAME
        CALL ws_ptr
        LD DE, V_GP
        CALL wr16               ; V_GP = src ptr
        LD DE, V_FNLEN
        CALL rd8
        LD B, A                 ; B = chars remaining
        LD C, 0                 ; C = src index
        ; drive prefix? FNAME[1] == ':' and FNAME[0] alpha
        LD A, B
        CP 2
        JR C, .pf_name
        LD DE, V_GP
        CALL rd16
        INC HL
        LD A, (HL)
        CP ':'
        JR NZ, .pf_name
        LD DE, V_GP
        CALL rd16
        LD A, (HL)
        CALL pf_upper
        SUB 'A'
        INC A                   ; 1 = A:
        LD DE, V_FCB
        PUSH AF
        CALL ws_ptr
        POP AF
        LD (HL), A              ; drive byte
        LD C, 2                 ; src index = 2
        LD A, B
        SUB 2
        LD B, A                 ; remaining -= 2
.pf_name:
        LD A, 8
        LD DE, V_TMPC
        CALL wr8                ; pf_cnt = 8
        ; IX = src + index (helpers never touch IX/IY)
        LD DE, V_GP
        CALL rd16
        LD E, C
        LD D, 0
        ADD HL, DE
        PUSH HL
        POP IX
        ; IY = &FCB+1 (dest)
        LD DE, V_FCB
        CALL ws_ptr
        INC HL
        PUSH HL
        POP IY
.pf_nloop:
        LD A, B
        OR A
        JR Z, .pf_extchk
        LD A, (IX+0)
        CP '.'
        JR Z, .pf_dot
        CALL pf_upper
        LD (IY+0), A
        INC IX
        INC IY
        DEC B
        LD DE, V_TMPC
        CALL rd8
        DEC A
        LD DE, V_TMPC
        CALL wr8
        JR Z, .pf_extchk        ; 8 chars done
        JR .pf_nloop
.pf_dot:
        INC IX
        DEC B
        JR .pf_ext
.pf_extchk:
        LD DE, V_TMPC
        CALL rd8
        OR A
        JR NZ, .pf_done
.pf_scan:
        LD A, B
        OR A
        JR Z, .pf_done
        LD A, (IX+0)
        CP '.'
        JR Z, .pf_dot
        INC IX
        DEC B
        JR .pf_scan
.pf_ext:
        LD A, 3
        LD DE, V_TMPC
        CALL wr8                ; pf_cnt = 3
        LD DE, V_FCB
        CALL ws_ptr
        LD DE, 9
        ADD HL, DE
        PUSH HL
        POP IY                  ; IY = &FCB+9 (ext dest)
.pf_eloop:
        LD A, B
        OR A
        JR Z, .pf_done
        LD A, (IX+0)
        CALL pf_upper
        LD (IY+0), A
        INC IX
        INC IY
        DEC B
        LD DE, V_TMPC
        CALL rd8
        DEC A
        LD DE, V_TMPC
        CALL wr8
        JR NZ, .pf_eloop
.pf_done:
        RET
pf_upper:                       ; A = char -> uppercase if a-z
        CP 'a'
        RET C
        CP 'z' + 1
        RET NC
        AND 0xDF
        RET

; sheet_count: compute V_CAP and V_TOTSH from V_FSIZE (pure data length)
; and V_NPLEN (filename length). Every sheet's payload starts with a header
; of 4 + NPLEN bytes, so one sheet carries CAP = 271 - (4 + NPLEN) =
; 267 - NPLEN data bytes. V_TOTSH = max(1, ceil(FSIZE / CAP)); a total over
; 255 sheets is an Illegal function call error (E=5), because the sheet
; number and sheet total in the header are single bytes.
sheet_count:
        ; V_CAP = 267 - NPLEN
        LD DE, V_NPLEN
        CALL rd16               ; HL = name length (0..255)
        LD A, L
        LD HL, 267
        LD E, A
        LD D, 0
        OR A
        SBC HL, DE
        LD DE, V_CAP
        CALL wr16
        ; nsheets = ceil(FSIZE / CAP): repeated subtraction on a copy in V_DQ
        LD DE, V_FSIZE
        CALL rd16
        LD DE, V_DQ
        CALL wr16
        LD DE, V_FSIZE + 2
        CALL rd16
        LD DE, V_DQ + 2
        CALL wr16
        LD HL, 0
        LD DE, V_TOTSH
        CALL wr16
.sc_loop:
        ; if DQ == 0 -> done
        LD DE, V_DQ
        CALL rd16
        LD A, H
        OR L
        JR NZ, .sc_cnt
        LD DE, V_DQ + 2
        CALL rd16
        LD A, H
        OR L
        JR Z, .sc_chk
.sc_cnt:
        ; TOTSH++
        LD DE, V_TOTSH
        CALL rd16
        INC HL
        LD DE, V_TOTSH
        CALL wr16
        ; if DQ <= CAP -> that was the last sheet
        LD DE, V_DQ + 2
        CALL rd16
        LD A, H
        OR L
        JR NZ, .sc_sub          ; high word set -> DQ > CAP for sure
        LD DE, V_DQ
        CALL rd16
        PUSH HL                 ; DQ low word
        LD DE, V_CAP
        CALL rd16               ; HL = CAP
        INC HL                  ; HL = CAP + 1
        POP DE                  ; DE = DQ low word
        EX DE, HL               ; HL = DQ, DE = CAP + 1
        OR A
        SBC HL, DE
        JR C, .sc_chk           ; DQ <= CAP -> done
.sc_sub:
        ; DQ -= CAP (32-bit)
        LD DE, V_DQ
        CALL rd16
        PUSH HL                 ; DQ low word
        LD DE, V_CAP
        CALL rd16               ; HL = CAP
        POP DE                  ; DE = DQ low word
        EX DE, HL               ; HL = DQ, DE = CAP
        OR A
        SBC HL, DE
        PUSH AF                 ; save borrow (helpers clobber flags)
        LD DE, V_DQ
        CALL wr16
        LD DE, V_DQ + 2
        CALL rd16
        POP AF
        JR NC, .sc_loop
        DEC HL
        LD DE, V_DQ + 2
        CALL wr16
        JR .sc_loop
.sc_chk:
        ; TOTSH == 0 (empty data) -> 1 sheet; TOTSH > 255 -> error
        LD DE, V_TOTSH
        CALL rd16
        LD A, H
        OR A
        JR NZ, .sc_toomany
        LD A, L
        OR A
        JR NZ, .sc_ok
        LD HL, 1
        LD DE, V_TOTSH
        CALL wr16
.sc_ok:
        RET
.sc_toomany:
        LD E, 5                 ; Illegal function call
        JP throw_err

; sheet_setup: prepare the current sheet. Computes V_CNT (data bytes in
; this sheet) and V_HDR (header size = 4 + V_NPLEN), and writes the header
; into PAYLOAD: [V_ID][sheet number, 1-based][total sheets][name length]
; [name bytes]. The sheet's data bytes follow at PAYLOAD + V_HDR.
; Inputs: V_FSIZE, V_FOFF (data offset of this sheet), V_CAP, V_SHEET,
; V_TOTSH, V_NPLEN, V_ID. V_DQ is used as scratch.
sheet_setup:
        ; remaining = FSIZE - FOFF (32-bit) -> V_DQ
        LD DE, V_FOFF
        CALL rd16
        PUSH HL                 ; FOFF low word
        LD DE, V_FSIZE
        CALL rd16               ; HL = FSIZE low word
        POP DE
        OR A
        SBC HL, DE              ; HL = remaining low word
        PUSH AF                 ; save borrow (helpers clobber flags)
        LD DE, V_DQ
        CALL wr16
        LD DE, V_FOFF + 2
        CALL rd16
        PUSH HL                 ; FOFF high word
        LD DE, V_FSIZE + 2
        CALL rd16               ; HL = FSIZE high word
        POP DE
        POP AF                  ; restore borrow
        SBC HL, DE              ; HL = remaining high word
        LD DE, V_DQ + 2
        CALL wr16
        ; CNT = min(remaining, CAP)
        LD DE, V_DQ + 2
        CALL rd16
        LD A, H
        OR L
        JR NZ, .ss_full         ; remaining >= 65536 > CAP
        LD DE, V_DQ
        CALL rd16
        PUSH HL                 ; remaining low word
        LD DE, V_CAP
        CALL rd16               ; HL = CAP
        POP DE                  ; DE = remaining
        EX DE, HL               ; HL = remaining, DE = CAP
        OR A
        SBC HL, DE
        JR NC, .ss_full         ; remaining >= CAP -> CNT = CAP
        LD DE, V_DQ
        CALL rd16
        LD DE, V_CNT
        CALL wr16
        JR .ss_hdr
.ss_full:
        LD DE, V_CAP
        CALL rd16
        LD DE, V_CNT
        CALL wr16
.ss_hdr:
        ; V_HDR = 4 + NPLEN
        LD DE, V_NPLEN
        CALL rd16
        INC HL
        INC HL
        INC HL
        INC HL
        LD DE, V_HDR
        CALL wr16
        ; header bytes via an IX cursor (the helpers never touch IX)
        LD DE, O_PAYLOAD
        CALL ws_ptr
        PUSH HL
        POP IX                  ; IX = &PAYLOAD
        LD DE, V_ID
        CALL rd8
        LD (IX+0), A
        INC IX
        LD DE, V_SHEET
        CALL rd16               ; HL = sheet number (1..255)
        LD (IX+0), L
        INC IX
        LD DE, V_TOTSH
        CALL rd16               ; HL = total sheets (1..255)
        LD (IX+0), L
        INC IX
        LD DE, V_NPLEN
        CALL rd16               ; HL = name length
        LD (IX+0), L
        INC IX
        LD A, H
        OR L
        RET Z                   ; no name
        PUSH HL
        POP BC                  ; BC = name length
        LD DE, O_NBUF
        CALL ws_ptr             ; HL = name (src)
        PUSH IX
        POP DE                  ; DE = destination in PAYLOAD
        LDIR
        RET

; set_name: HL = source address, A = length (1..255). Copies the name into
; O_NBUF and sets V_NPLEN = length. (No terminator: the length travels in
; every sheet's header.)
set_name:
        PUSH HL                 ; save src (wr16 clobbers HL)
        LD L, A
        LD H, 0
        LD DE, V_NPLEN
        CALL wr16
        POP HL                  ; HL = src
        PUSH HL
        LD DE, O_NBUF
        CALL ws_ptr             ; HL = &NBUF
        EX DE, HL               ; DE = dst
        POP HL                  ; HL = src
        LD C, A
        LD B, 0                 ; BC = len
        LDIR
        RET

; file_fill_sheet: write the sheet header (sheet_setup), then read the
; current sheet's data bytes from the open file into PAYLOAD + V_HDR.
; Ends via sheet_plen (V_PLEN = V_HDR + V_CNT, version selection).
; Uses V_FOFF, V_FSIZE, V_SHEET, V_TOTSH, V_CAP.
file_fill_sheet:
        CALL sheet_setup        ; header + V_CNT / V_HDR for this sheet
        ; set DMA = &PAYLOAD + HDR
        LD DE, O_PAYLOAD
        CALL ws_ptr
        PUSH HL                 ; &PAYLOAD
        LD DE, V_HDR
        CALL rd16               ; HL = HDR
        POP DE                  ; DE = &PAYLOAD
        ADD HL, DE
        EX DE, HL               ; DE = DMA addr
        LD C, 0x1A
        CALL BDOS
        ; random record = FOFF (FCB+33, 4 bytes)
        LD DE, V_FCB
        CALL ws_ptr
        LD DE, 33
        ADD HL, DE
        PUSH HL
        LD DE, V_FOFF
        CALL rd16
        POP DE
        EX DE, HL
        LD (HL), E
        INC HL
        LD (HL), D
        INC HL
        PUSH HL
        LD DE, V_FOFF + 2
        CALL rd16
        POP DE
        EX DE, HL
        LD (HL), E
        INC HL
        LD (HL), D
        ; random block read: HL = CNT records of 1 byte
        LD DE, V_CNT
        CALL rd16
        LD A, H
        OR L
        JR Z, .ff_noread        ; count 0: skip read
        LD DE, V_FCB
        PUSH HL
        CALL ws_ptr
        EX DE, HL
        POP HL
        LD C, 0x27
        CALL BDOS
.ff_noread:
        JP sheet_plen
do_qrlist:
        PUSH HL                 ; entry text ptr (claim_ws clobbers HL)
        CALL claim_ws
        POP HL
        CALL arg_parse          ; HL -> terminator on return
        PUSH HL                 ; save return text pointer
        ; dispatch on mode (and set the payload identifier)
        LD DE, V_LMODE
        CALL rd8
        CP 'A'
        JR Z, .ql_ascii
        LD A, 'L'
        LD DE, V_ID
        CALL wr8                ; identifier 'L' (QRLIST binary)
        CALL qrlist_span        ; binary: sets V_SRC, V_FSIZE from range
        JR .ql_sheets
.ql_ascii:
        LD A, 'A'
        LD DE, V_ID
        CALL wr8                ; identifier 'A' (QRLIST ASCII)
        CALL qrlist_text_size   ; ASCII: total text length -> V_FSIZE
.ql_sheets:
        CALL sheet_count
        CALL screen_save
        CALL screen_qr
        LD HL, 1
        LD DE, V_SHEET
        CALL wr16
        XOR A
        LD DE, V_FOFF
        CALL wr8
        LD DE, V_FOFF + 1
        CALL wr8
        LD DE, V_FOFF + 2
        CALL wr8
        LD DE, V_FOFF + 3
        CALL wr8
.ql_sheet:
        LD DE, V_LMODE
        CALL rd8
        CP 'A'
        JR Z, .ql_txt
        CALL bin_fill_sheet
        JR .ql_draw
.ql_txt:
        CALL txt_fill_sheet
.ql_draw:
        CALL draw_sheet
        JR NC, .ql_adv          ; normal key -> advance
        ; abort requested (A=1: quiet return, Ctrl+STOP - the INTFLG
        ;   latch is left set and BASIC itself breaks / fires the
        ;   ON STOP trap at the next statement boundary;
        ;   A=3: quiet return, ESC)
        PUSH AF
        CALL screen_restore
        POP AF
        POP HL                  ; return text pointer
        OR A                    ; claim and return normally (all aborts)
        RET
.ql_adv:
        LD DE, V_SHEET
        CALL rd16
        LD DE, V_TOTSH
        PUSH HL
        CALL rd16
        POP DE
        OR A
        SBC HL, DE
        JR Z, .ql_done
        LD DE, V_SHEET
        CALL rd16
        INC HL
        LD DE, V_SHEET
        CALL wr16
        ; FOFF += V_CAP
        LD DE, V_FOFF
        CALL rd16
        PUSH HL
        LD DE, V_CAP
        CALL rd16               ; HL = CAP
        POP DE                  ; DE = FOFF low word
        ADD HL, DE
        PUSH AF
        LD DE, V_FOFF
        CALL wr16
        LD DE, V_FOFF + 2
        CALL rd16
        POP AF
        JR NC, .ql_noffhi
        INC HL
.ql_noffhi:
        LD DE, V_FOFF + 2
        CALL wr16
        JR .ql_sheet
.ql_done:
        CALL screen_restore
        POP HL                  ; return text pointer
        OR A                    ; claim the statement
        RET

; ================= QRBSAVE =================
; CALL QRBSAVE(start, end [, filename]): display the memory bytes from
; start to end (end inclusive, BSAVE style) as QR sheets, reading memory
; exactly as the CPU sees it (PEEK equivalent). Identifier 'B'.
; The data stream starts with the same 7-byte header as a BSAVE file:
; [0xFE][start LE][end LE][exec LE], where exec = start (what BSAVE
; stores when no entry address is given), followed by the memory bytes.
; V_FSIZE is the whole stream length (memory length + 7).
do_qrbsave:
        PUSH HL                 ; entry text ptr (claim_ws clobbers HL)
        CALL claim_ws
        POP HL
        CALL bsave_parse        ; HL -> terminator on return
        PUSH HL                 ; save return text pointer
        ; stream length = (end - start + 1) + 7 (start > end is an error)
        LD DE, V_LSTART
        CALL rd16
        PUSH HL                 ; start
        LD DE, V_LEND
        CALL rd16               ; HL = end
        POP DE                  ; DE = start
        OR A
        SBC HL, DE              ; HL = end - start
        JR NC, .qb_len          ; start <= end -> continue
        LD E, 5                 ; start > end: Illegal function call
        JP throw_err
.qb_len:
        INC HL                  ; HL = memory length low word (0 iff the
                                ; length is 65536; INC HL keeps the flags)
        LD A, H
        OR L
        JR Z, .qb_len64k        ; length 65536 -> stream length 65543
        LD DE, 7
        ADD HL, DE              ; HL = stream length low word
        PUSH AF                 ; save carry (helpers clobber HL/flags)
        LD DE, V_FSIZE
        CALL wr16
        POP AF                  ; restore carry
        LD HL, 0
        JR NC, .qb_lenhi
        INC HL                  ; carry -> stream length high word 1
.qb_lenhi:
        LD DE, V_FSIZE + 2
        CALL wr16
        JR .qb_src
.qb_len64k:
        LD HL, 7                ; 65543 = 0x10007: low word 7, high word 1
        LD DE, V_FSIZE
        CALL wr16
        LD HL, 1
        LD DE, V_FSIZE + 2
        CALL wr16
.qb_src:
        ; V_SRC = start address
        LD DE, V_LSTART
        CALL rd16
        LD DE, V_SRC
        CALL wr16
        LD A, 'B'
        LD DE, V_ID
        CALL wr8                ; identifier 'B' (QRBSAVE)
        CALL sheet_count
        CALL screen_save
        CALL screen_qr
        LD HL, 1
        LD DE, V_SHEET
        CALL wr16
        XOR A
        LD DE, V_FOFF
        CALL wr8
        LD DE, V_FOFF + 1
        CALL wr8
        LD DE, V_FOFF + 2
        CALL wr8
        LD DE, V_FOFF + 3
        CALL wr8
.qb_sheet:
        CALL bsave_fill_sheet
        CALL draw_sheet
        JR NC, .qb_adv          ; normal key -> advance
        ; abort requested (A=1: quiet return, Ctrl+STOP - the INTFLG
        ;   latch is left set and BASIC itself breaks / fires the
        ;   ON STOP trap at the next statement boundary;
        ;   A=3: quiet return, ESC)
        PUSH AF
        CALL screen_restore
        POP AF
        POP HL                  ; return text pointer
        OR A                    ; claim and return normally (all aborts)
        RET
.qb_adv:
        LD DE, V_SHEET
        CALL rd16
        LD DE, V_TOTSH
        PUSH HL
        CALL rd16
        POP DE
        OR A
        SBC HL, DE
        JR Z, .qb_done
        LD DE, V_SHEET
        CALL rd16
        INC HL
        LD DE, V_SHEET
        CALL wr16
        ; FOFF += V_CAP
        LD DE, V_FOFF
        CALL rd16
        PUSH HL
        LD DE, V_CAP
        CALL rd16               ; HL = CAP
        POP DE                  ; DE = FOFF low word
        ADD HL, DE
        PUSH AF
        LD DE, V_FOFF
        CALL wr16
        LD DE, V_FOFF + 2
        CALL rd16
        POP AF
        JR NC, .qb_noffhi
        INC HL
.qb_noffhi:
        LD DE, V_FOFF + 2
        CALL wr16
        JR .qb_sheet
.qb_done:
        CALL screen_restore
        POP HL                  ; return text pointer
        OR A                    ; claim the statement
        RET

; bsave_parse: parse QRBSAVE arguments from text at HL. Both addresses are
; numeric expressions (required); the filename is an optional string
; expression (omitted or "" = no name).
; Sets V_LSTART, V_LEND, V_NPLEN (+ name bytes at O_NBUF).
; Returns HL just past ')'. Throws E=2 syntax, E=13 type mismatch.
bsave_parse:
        PUSH HL
        LD HL, 0
        LD DE, V_NPLEN
        CALL wr16
        POP HL
        LD A, (HL)
        CP '('
        JR NZ, .bp_syntax       ; the parentheses are required
        INC HL
        ; ---- item 1: start address (required)
        CALL qp_peek
        CP ')'
        JR Z, .bp_syntax
        CP ','
        JR Z, .bp_syntax
        CALL eval_num           ; -> BC = value, HL at the delimiter
        PUSH HL
        LD H, B
        LD L, C
        LD DE, V_LSTART
        CALL wr16
        POP HL
        CALL qp_delim           ; Z: ')' consumed; NZ: ',' consumed
        JR Z, .bp_syntax        ; ')' after item 1: end address missing
        ; ---- item 2: end address (required)
        CALL qp_peek
        CP ')'
        JR Z, .bp_syntax
        CP ','
        JR Z, .bp_syntax
        CALL eval_num
        PUSH HL
        LD H, B
        LD L, C
        LD DE, V_LEND
        CALL wr16
        POP HL
        CALL qp_delim
        RET Z                   ; ')' consumed: no filename
        ; ---- item 3: filename (optional)
        CALL qp_peek
        CP ')'
        JR Z, .bp_close
        CP ','
        JR Z, .bp_syntax        ; a 4th item would follow
        CALL eval_str           ; -> V_TMPC = length, V_GP = address
        PUSH HL                 ; save text pointer
        LD DE, V_TMPC
        CALL rd8
        OR A
        JR Z, .bp_i3done        ; empty string: no name
        PUSH AF                 ; save length (rd16 clobbers A)
        LD DE, V_GP
        CALL rd16               ; HL = string address
        POP AF                  ; A = length
        CALL set_name           ; copy name to O_NBUF, set V_NPLEN
.bp_i3done:
        POP HL
        CALL qp_delim
        RET Z                   ; ')' consumed: done
.bp_syntax:
        LD E, 2                 ; Syntax error
        JP throw_err
.bp_close:
        INC HL                  ; consume ')'
        RET

; arg_parse: parse QRLIST arguments from text at HL.
; Every argument is an expression evaluated with FRMEVL (variables,
; operators and functions are all allowed):
;   1: start line (numeric; default 0)
;   2: end line   (numeric; default 65529)
;   3: mode       (string "B"/"A"; default "B"; "" keeps the default)
;   4: filename   (string; carried in every sheet's header.
;                  Omitted or "" means no name)
; Any item may be omitted (bare comma, or ')' ends the list early).
; Sets V_LSTART, V_LEND, V_LMODE, V_NPLEN (+ name bytes at O_NBUF).
; Returns HL just past ')'. Throws E=2 syntax, E=5 bad mode,
; E=13 type mismatch (string where a number belongs or vice versa).
arg_parse:
        PUSH HL
        LD HL, 0
        LD DE, V_LSTART
        CALL wr16
        LD HL, 65529
        LD DE, V_LEND
        CALL wr16
        LD A, 'B'
        LD DE, V_LMODE
        CALL wr8
        LD HL, 0
        LD DE, V_NPLEN
        CALL wr16
        POP HL
        LD A, (HL)
        CP '('
        RET NZ                  ; no arguments
        INC HL
        ; ---- item 1: start line (numeric expression or omitted)
        CALL qp_peek
        CP ')'
        JP Z, .qp_close
        CP ','
        JR NZ, .qp_i1eval
        INC HL                  ; consume ','
        JR .qp_i2
.qp_i1eval:
        CALL eval_num           ; -> BC = value, HL at the delimiter
        PUSH HL
        LD H, B
        LD L, C
        LD DE, V_LSTART
        CALL wr16
        POP HL
        CALL qp_delim           ; Z: ')' consumed (done); NZ: ',' consumed
        RET Z
        ; ---- item 2: end line (numeric expression or omitted)
.qp_i2:
        CALL qp_peek
        CP ')'
        JP Z, .qp_close
        CP ','
        JR NZ, .qp_i2eval
        INC HL                  ; consume ','
        JR .qp_i3
.qp_i2eval:
        CALL eval_num
        PUSH HL
        LD H, B
        LD L, C
        LD DE, V_LEND
        CALL wr16
        POP HL
        CALL qp_delim
        RET Z
        ; ---- item 3: mode (string expression or omitted)
.qp_i3:
        CALL qp_peek
        CP ')'
        JP Z, .qp_close
        CP ','
        JR NZ, .qp_i3eval
        INC HL                  ; consume ','
        JR .qp_i4
.qp_i3eval:
        CALL eval_str           ; -> V_TMPC = length, V_GP = address
        PUSH HL                 ; save text pointer (helpers clobber HL)
        LD DE, V_TMPC
        CALL rd8
        OR A
        JR Z, .qp_i3done        ; empty string: keep the default mode
        LD DE, V_GP
        CALL rd16               ; HL = string address
        LD A, (HL)              ; first character decides
        CALL pf_upper
        CP 'B'
        JR Z, .qp_i3set
        CP 'A'
        JR NZ, .qp_badmode
.qp_i3set:
        LD DE, V_LMODE
        CALL wr8
.qp_i3done:
        POP HL
        CALL qp_delim
        RET Z
        ; ---- item 4: filename (string expression or omitted)
.qp_i4:
        CALL qp_peek
        CP ')'
        JP Z, .qp_close
        CP ','
        JR Z, .qp_syntax        ; a 5th item would follow
        CALL eval_str           ; -> V_TMPC = length, V_GP = address
        PUSH HL                 ; save text pointer
        LD DE, V_TMPC
        CALL rd8
        OR A
        JR Z, .qp_i4done        ; empty string: no embedded name
        PUSH AF                 ; save length (rd16 clobbers A)
        LD DE, V_GP
        CALL rd16               ; HL = string address
        POP AF                  ; A = length
        CALL set_name           ; copy name to O_NBUF, set V_NPLEN
.qp_i4done:
        POP HL
        CALL qp_delim
        RET Z                   ; ')' consumed: done
        JP .qp_syntax           ; ',' after item 4: too many arguments
.qp_close:
        INC HL                  ; consume ')'
        RET
.qp_syntax:
        LD E, 2                 ; Syntax error
        JP throw_err
.qp_badmode:
        LD E, 5                 ; Illegal function call
        JP throw_err

; qp_peek: skip spaces; A = current char, HL points at it.
qp_peek:
        CALL qp_skipsp
        LD A, (HL)
        RET

; qp_delim: after an item, HL is at (or before) the delimiter.
; ')' -> consume it, return Z (list finished).
; ',' -> consume it, return NZ (more items follow).
; Anything else -> Syntax error.
qp_delim:
        CALL qp_skipsp
        LD A, (HL)
        CP ')'
        JR Z, .qd_done
        CP ','
        JR Z, .qd_next
        LD E, 2
        JP throw_err
.qd_next:
        INC HL
        OR A                    ; A = ',' <> 0 -> NZ
        RET
.qd_done:
        INC HL
        CP A                    ; Z
        RET

qp_skipsp:
        LD A, (HL)
        CP ' '
        RET NZ
        INC HL
        JR qp_skipsp

; eval_str: evaluate a string expression at HL with FRMEVL.
; -> V_TMPC = string length, V_GP = string address; HL at the delimiter.
; Throws E=13 if the result is not a string.
; The result descriptor is reached through the pointer at DAC+2 (0xF7F8):
; for a simple variable it points at the variable's own descriptor in the
; variable table, for computed results at a temp descriptor. (Reading a
; fixed descriptor address instead returns a stale descriptor left by an
; unrelated string operation - verified with dac_probe5.py.)
; The values are copied out immediately (the next FRMEVL may reuse them).
eval_str:
        LD IY, (EXPTBL - 1)
        LD IX, FRMEVL
        CALL CALSLT
        LD A, (VALTYP)
        CP 3
        JR NZ, .es_type
        PUSH HL                 ; save text pointer (helpers clobber HL)
        LD HL, (0xF7F8)         ; HL = descriptor address
        LD A, (HL)              ; length
        INC HL
        LD E, (HL)
        INC HL
        LD D, (HL)              ; DE = string address
        PUSH DE                 ; save string address (wr8 clobbers DE)
        LD DE, V_TMPC
        CALL wr8                ; save length
        POP HL                  ; HL = string address
        LD DE, V_GP
        CALL wr16               ; save address
        POP HL                  ; restore text pointer
        RET
.es_type:
        LD E, 13                ; Type mismatch
        JP throw_err

; eval_num: evaluate a numeric expression at HL with FRMEVL.
; -> BC = value; HL at the delimiter. Integer results are taken raw
; (DAC+2, unsigned 16-bit). Float results are truncated to their integer
; part with the same clamping as the old token parser: < 1 -> 0,
; >= 100000 -> 0xFFFF. Negative floats give 0 (their exponent byte has
; bit 7 set; layout verified with dac_probe.py). Integer results keep
; their raw two's-complement bits (e.g. -5 -> 0xFFFB). Throws E=13 if
; the result is a string.
eval_num:
        LD IY, (EXPTBL - 1)
        LD IX, FRMEVL
        CALL CALSLT
        LD A, (VALTYP)
        CP 3
        JR Z, .en_type
        CP 2
        JR Z, .en_int
        ; float: DAC holds [exponent][BCD digits...] at 0xF7F6, the same
        ; layout as a tokenized constant payload
        PUSH HL                 ; save text pointer
        LD IX, 0xF7F5           ; (IX+1) = exponent, BCD from IX+2
        LD A, (IX+1)            ; exponent byte (bit 7 = sign, verified
                                ; against the real ROM with dac_probe.py)
        BIT 7, A
        JR NZ, .en_fzero        ; negative -> 0
        SUB 0x41                ; e
        JR C, .en_fzero         ; e < 0 -> value < 1 -> 0
        CP 5
        JR NC, .en_fclamp       ; e >= 5 -> value >= 100000 -> clamp
        INC A
        LD E, A                 ; E = integer digit count (1..5)
        LD BC, 0
        LD D, 0                 ; nibble parity: 0 = high next
        PUSH IX
        POP HL
        INC HL
        INC HL                  ; HL = first BCD byte
.en_floop:
        LD A, E
        OR A
        JR Z, .en_fdone
        DEC E
        LD A, D
        OR A
        JR NZ, .en_flow
        LD A, (HL)              ; high nibble
        SRL A
        SRL A
        SRL A
        SRL A
        LD D, 1
        JR .en_facc
.en_flow:
        LD A, (HL)              ; low nibble
        AND 0x0F
        INC HL
        LD D, 0
.en_facc:
        PUSH HL
        PUSH DE
        LD H, B
        LD L, C
        ADD HL, HL
        LD E, L
        LD D, H
        ADD HL, HL
        ADD HL, HL
        ADD HL, DE              ; HL = BC*10
        LD E, A
        LD D, 0
        ADD HL, DE
        LD B, H
        LD C, L
        POP DE
        POP HL
        JR .en_floop
.en_fzero:
        LD BC, 0
        JR .en_fdone
.en_fclamp:
        LD BC, 0xFFFF
.en_fdone:
        POP HL                  ; restore text pointer
        RET
.en_int:
        LD BC, (0xF7F8)         ; DAC+2
        RET
.en_type:
        LD E, 13                ; Type mismatch
        JP throw_err

; qrlist_span: binary mode - compute V_SRC and V_FSIZE (32-bit) for the
; selected line range [V_LSTART, V_LEND] of the program at (TXTTAB).
qrlist_span:
        XOR A
        LD DE, V_SRC
        CALL wr8
        LD DE, V_SRC + 1
        CALL wr8                ; V_SRC = 0 (none yet)
        LD DE, V_LASTL
        CALL wr8
        LD DE, V_LASTL + 1
        CALL wr8
        LD IX, (TXTTAB)
.qs_loop:
        LD E, (IX+0)
        LD D, (IX+1)            ; DE = link
        LD A, D
        OR E
        JR Z, .qs_done          ; link == 0: end marker reached
        LD C, (IX+2)
        LD B, (IX+3)            ; BC = line number
        ; if num < LSTART -> next
        PUSH BC
        PUSH DE
        LD DE, V_LSTART
        CALL rd16               ; HL = start
        POP DE
        POP BC
        OR A
        SBC HL, BC              ; start - num
        JR Z, .qs_sel
        JR C, .qs_sel           ; start <= num
        JR .qs_next
.qs_sel:
        ; if num > LEND -> finished
        PUSH BC
        LD DE, V_LEND
        CALL rd16               ; HL = end
        POP BC
        OR A
        SBC HL, BC              ; end - num
        JR C, .qs_done
        ; select: first selected line sets V_SRC
        LD DE, V_SRC
        CALL rd16
        LD A, H
        OR L
        JR NZ, .qs_have
        PUSH IX
        POP HL
        LD DE, V_SRC
        CALL wr16
.qs_have:
        LD E, (IX+0)
        LD D, (IX+1)
        EX DE, HL
        LD DE, V_LASTL
        CALL wr16               ; V_LASTL = this line's link
.qs_next:
        LD E, (IX+0)
        LD D, (IX+1)
        PUSH DE
        POP IX                  ; IX = next line
        JR .qs_loop
.qs_done:
        LD DE, V_SRC
        CALL rd16
        LD A, H
        OR L
        JR NZ, .qs_span
        XOR A
        LD DE, V_FSIZE
        CALL wr8
        LD DE, V_FSIZE + 1
        CALL wr8
        LD DE, V_FSIZE + 2
        CALL wr8
        LD DE, V_FSIZE + 3
        CALL wr8
        RET
.qs_span:
        LD DE, V_LASTL
        CALL rd16               ; HL = end candidate (last link)
        PUSH HL
        LD A, (HL)
        INC HL
        LD H, (HL)
        LD L, A                 ; HL = word at end candidate
        LD A, H
        OR L
        POP HL                  ; HL = end candidate
        JR NZ, .qs_len
        INC HL                  ; final line: include the 0000 end marker
        INC HL
.qs_len:
        PUSH HL                 ; save end
        LD DE, V_SRC
        CALL rd16               ; HL = src
        POP DE                  ; DE = end
        EX DE, HL               ; HL = end, DE = src
        OR A
        SBC HL, DE              ; HL = length
        LD DE, V_FSIZE
        CALL wr16
        XOR A
        LD DE, V_FSIZE + 2
        CALL wr8
        LD DE, V_FSIZE + 3
        CALL wr8
        RET

; bin_fill_sheet: QRLIST binary filler. Writes the sheet header
; (sheet_setup), then regenerates the span bytes with bin_pass: it walks
; the selected lines from V_SRC, skipping V_FOFF bytes and storing
; V_CNT bytes at PAYLOAD + V_HDR. A token-aware walk (rather than a raw
; LDIR) is required because after a program has been executed, its
; line-number constants may be stored in the 0x0D pointer form;
; bin_body converts them back to the 0x0E line-number form so the
; output matches the SAVE image. The conversion preserves length, so
; V_FSIZE and the sheet offsets need no adjustment. (QRBSAVE has its
; own filler, bsave_fill_sheet below, because its stream starts with a
; BSAVE header.)
bin_fill_sheet:
        CALL sheet_setup
        LD DE, O_PAYLOAD
        CALL ws_ptr
        PUSH HL                 ; &PAYLOAD
        LD DE, V_HDR
        CALL rd16               ; HL = HDR
        POP DE                  ; DE = &PAYLOAD
        ADD HL, DE
        LD DE, V_BDST
        CALL wr16               ; BDST = &PAYLOAD + HDR
        LD DE, V_FOFF
        CALL rd16               ; FOFF low word (binary span < 64K)
        LD DE, V_BSKIP
        CALL wr16
        LD DE, V_CNT
        CALL rd16
        LD DE, V_BWANT
        CALL wr16
        CALL bin_pass
        JP sheet_plen

; bin_pass: walk the span's lines from V_SRC. Each line's 4-byte header
; (link + number) is copied verbatim; the body goes through bin_body.
; If the span's last line is the program's final line, the 0000 end
; marker is copied too (qrlist_span counted it into V_FSIZE then).
bin_pass:
        LD DE, V_SRC
        CALL rd16
        LD A, H
        OR L
        RET Z                   ; empty selection: nothing to walk
        PUSH HL
        POP IX                  ; IX = current line start
.bp_line:
        LD B, 4
.bp_hdr:
        LD A, (IX+0)
        INC IX
        CALL bemit
        DJNZ .bp_hdr
        PUSH IX
        POP HL                  ; HL = body start
        LD DE, V_DPTR
        CALL wr16
        XOR A
        LD DE, V_DMODE
        CALL wr8                ; mode = normal
        CALL bin_body
        ; was this the last selected line? (its link value == V_LASTL)
        PUSH IX
        POP HL
        DEC HL
        DEC HL
        DEC HL
        DEC HL                  ; HL = this line's start
        LD A, (HL)
        INC HL
        LD H, (HL)
        LD L, A                 ; HL = link value
        PUSH HL
        LD DE, V_LASTL
        CALL rd16               ; HL = V_LASTL
        POP DE                  ; DE = link value
        OR A
        SBC HL, DE
        JR Z, .bp_last
        EX DE, HL               ; HL = next line start
        PUSH HL
        POP IX
        JR .bp_line
.bp_last:
        EX DE, HL               ; HL = address just past the last line
        LD A, (HL)
        INC HL
        OR (HL)
        RET NZ                  ; an unselected line follows: span ends
        XOR A                   ; final line: copy the 0000 end marker
        CALL bemit
        XOR A
        JP bemit

; bemit: emit byte A into the binary walk's output stream. While
; V_BSKIP > 0 the byte is dropped (skip--); while V_BWANT > 0 it is
; stored at (V_BDST)++ (want--). Clobbers AF, DE, HL.
bemit:
        LD DE, V_BTMP
        CALL wr8                ; V_BTMP = byte (wr8 preserves A)
        LD DE, V_BSKIP
        CALL rd16
        LD A, H
        OR L
        JR Z, .be_want
        DEC HL
        LD DE, V_BSKIP
        CALL wr16
        RET
.be_want:
        LD DE, V_BWANT
        CALL rd16
        LD A, H
        OR L
        RET Z                   ; nothing more wanted
        DEC HL
        LD DE, V_BWANT
        CALL wr16
        LD DE, V_BDST
        CALL rd16               ; HL = destination
        PUSH HL
        LD DE, V_BTMP
        CALL rd8                ; A = byte
        POP HL
        LD (HL), A
        INC HL
        LD DE, V_BDST
        CALL wr16
        RET

; bb_copy: copy A bytes starting at V_DPTR via bemit, advancing V_DPTR.
; Clobbers AF, DE, HL.
bb_copy:
        LD DE, V_TMPI
        CALL wr8                ; count (wr8 preserves A)
.bc_loop:
        LD DE, V_DPTR
        CALL rd16
        LD A, (HL)
        CALL bemit
        LD A, 1
        CALL db_adv
        LD DE, V_TMPI
        CALL rd8
        DEC A
        LD DE, V_TMPI
        CALL wr8
        JR NZ, .bc_loop
        RET

; bin_body: copy one line body (V_DPTR -> body start) via bemit,
; mirroring detok_body's token walk (same mode state machine) so that
; 0x0D bytes inside strings, REM/DATA text and other constants'
; payloads are never mistaken for pointer constants. A real 0x0D
; pointer constant is converted to 0x0E + line number via resolve_ptr
; (raw 3 bytes if unresolvable). Ends after copying the terminating
; 0x00.
bin_body:
.bb_loop:
        LD DE, V_DPTR
        CALL rd16
        LD A, (HL)
        OR A
        JP NZ, .bb_go
        JP bemit                ; copy the terminator, then return
.bb_go:
        LD DE, V_DB
        CALL wr8                ; V_DB = b
        LD DE, V_DMODE
        CALL rd8
        CP 4
        JP Z, .bb_raw           ; REM text
        CP 1
        JP Z, .bb_str           ; string literal
        CP 3
        JP Z, .bb_dstr          ; DATA string
        CP 2
        JP Z, .bb_data          ; DATA
        ; ---- normal mode
        LD DE, V_DB
        CALL rd8
        CP '"'
        JP Z, .bbn_quote
        CP ':'
        JP Z, .bbn_colon
        CP 0x8F
        JP Z, .bbn_rem
        CP 0x84
        JP Z, .bbn_data
        CP 0x0D
        JP Z, .bbn_ptr
        CP 0x0B
        JP Z, .bbn_c3
        CP 0x0C
        JP Z, .bbn_c3
        CP 0x0E
        JP Z, .bbn_c3
        CP 0x0F
        JP Z, .bbn_c2
        CP 0x1C
        JP Z, .bbn_c3
        CP 0x1D
        JP Z, .bbn_c5
        CP 0x1F
        JP Z, .bbn_c9
        CP 0xFF
        JP Z, .bbn_c2
.bbn_c1:
        LD A, 1
        JR .bbn_copy
.bbn_c2:
        LD A, 2
        JR .bbn_copy
.bbn_c3:
        LD A, 3
        JR .bbn_copy
.bbn_c5:
        LD A, 5
        JR .bbn_copy
.bbn_c9:
        LD A, 9
.bbn_copy:
        CALL bb_copy
        JP .bb_loop
.bb_raw:
        LD A, 1
        CALL bb_copy
        JP .bb_loop
.bb_str:
        LD A, 1
        CALL bb_copy
        LD DE, V_DB
        CALL rd8
        CP '"'
        JP NZ, .bb_loop
        XOR A
        CALL db_setmode         ; -> normal
        JP .bb_loop
.bb_dstr:
        LD A, 1
        CALL bb_copy
        LD DE, V_DB
        CALL rd8
        CP '"'
        JP NZ, .bb_loop
        LD A, 2
        CALL db_setmode         ; -> data
        JP .bb_loop
.bb_data:
        LD DE, V_DB
        CALL rd8
        CP '"'
        JP Z, .bb_dataq
        CP ':'
        JP Z, .bb_datac
        LD A, 1
        CALL bb_copy
        JP .bb_loop
.bb_dataq:
        LD A, 1
        CALL bb_copy
        LD A, 3
        CALL db_setmode         ; -> data_string
        JP .bb_loop
.bb_datac:
        LD A, 1
        CALL bb_copy
        XOR A
        CALL db_setmode         ; -> normal
        JP .bb_loop
.bbn_quote:
        LD A, 1
        CALL bb_copy
        LD A, 1
        CALL db_setmode         ; -> string
        JP .bb_loop
.bbn_colon:
        LD C, 1
        CALL db_peek            ; A = next byte
        CP 0xA1
        JP Z, .bbn_else
        CP 0x8F
        JP NZ, .bbn_colon1
        LD C, 2
        CALL db_peek
        CP 0xE6
        JP NZ, .bbn_colon1
        LD A, 3                 ; ':' REM ' sequence: copy verbatim
        CALL bb_copy
        LD A, 4
        CALL db_setmode         ; -> rem
        JP .bb_loop
.bbn_else:
        LD A, 2                 ; ':' + ELSE token: copy verbatim
        CALL bb_copy
        JP .bb_loop
.bbn_colon1:
        LD A, 1
        CALL bb_copy
        JP .bb_loop
.bbn_rem:
        LD A, 1
        CALL bb_copy
        LD A, 4
        CALL db_setmode         ; -> rem
        JP .bb_loop
.bbn_data:
        LD A, 1
        CALL bb_copy
        LD A, 2
        CALL db_setmode         ; -> data
        JP .bb_loop
.bbn_ptr:
        LD C, 1
        CALL db_word            ; HL = pointer constant
        PUSH HL                 ; save it for the fallback
        CALL resolve_ptr        ; -> carry + HL = line number if resolved
        JR NC, .bbn_ptr_fb
        POP DE                  ; resolved: discard the saved pointer
        PUSH HL                 ; save the line number
        LD A, 0x0E
        CALL bemit
        POP HL
        PUSH HL
        LD A, L
        CALL bemit
        POP HL
        LD A, H
        CALL bemit
        JR .bbn_ptr_done
.bbn_ptr_fb:
        ; unresolvable pointer: copy the three raw bytes unchanged
        POP HL
        PUSH HL
        LD A, 0x0D
        CALL bemit
        POP HL
        PUSH HL
        LD A, L
        CALL bemit
        POP HL
        LD A, H
        CALL bemit
.bbn_ptr_done:
        LD A, 3
        CALL db_adv
        JP .bb_loop

; bsave_fill_sheet: QRBSAVE filler. Like bin_fill_sheet, but the data
; stream is [7-byte BSAVE header][memory bytes]: stream offsets 0..6 are
; the header [0xFE][start LE][end LE][exec=start LE] and offsets >= 7 are
; the memory bytes from V_SRC on. The header is 7 bytes and V_CAP >= 12
; always (267 - 255), so it lies entirely in sheet 1 (V_FOFF = 0); later
; sheets copy from V_SRC + V_FOFF - 7. V_FOFF's high word is 0 on every
; sheet here (stream length <= 65543, and a sheet boundary at or past
; 65536 would need a total beyond the 255-sheet limit), so - like
; bin_fill_sheet - only its low word is used.
bsave_fill_sheet:
        CALL sheet_setup
        ; fetch: count CNT
        LD DE, V_CNT
        CALL rd16
        LD B, H
        LD C, L                 ; BC = count
        LD A, B
        OR C
        JP Z, .bf_nofetch
        ; sheet 1 (V_FOFF == 0, both words)?
        LD DE, V_FOFF
        CALL rd16
        LD A, H
        OR L
        JR NZ, .bf_mem
        LD DE, V_FOFF + 2
        CALL rd16
        LD A, H
        OR L
        JR NZ, .bf_mem
        ; ---- sheet 1: write the 7-byte BSAVE header at PAYLOAD + V_HDR
        LD DE, O_PAYLOAD
        CALL ws_ptr
        PUSH HL                 ; &PAYLOAD
        LD DE, V_HDR
        CALL rd16               ; HL = HDR
        POP DE                  ; DE = &PAYLOAD
        ADD HL, DE              ; HL = &PAYLOAD + HDR (data destination)
        PUSH HL
        POP IX                  ; IX = data destination
        LD (IX+0), 0xFE
        LD DE, V_LSTART
        CALL rd16               ; HL = start
        LD (IX+1), L
        LD (IX+2), H
        PUSH HL                 ; save start (rd16 clobbers HL)
        LD DE, V_LEND
        CALL rd16               ; HL = end
        LD (IX+3), L
        LD (IX+4), H
        POP HL                  ; HL = start again (exec address)
        LD (IX+5), L
        LD (IX+6), H
        ; copy CNT - 7 memory bytes from V_SRC to PAYLOAD + V_HDR + 7
        ; (CNT >= 8 on sheet 1: stream length >= 8 and V_CAP >= 12)
        LD DE, V_CNT
        CALL rd16
        LD DE, -7
        ADD HL, DE
        PUSH HL                 ; save CNT - 7
        LD DE, V_SRC
        CALL rd16               ; HL = src (= start address)
        PUSH HL                 ; save src
        PUSH IX
        POP HL                  ; HL = data destination
        LD DE, 7
        ADD HL, DE              ; HL = destination + 7
        EX DE, HL               ; DE = destination
        POP HL                  ; HL = src
        POP BC                  ; BC = CNT - 7
        LDIR
        JP sheet_plen
.bf_mem:
        ; later sheets: LDIR from (V_SRC + FOFF - 7) to &PAYLOAD+HDR,
        ; count CNT (BC still holds it: the helpers preserve BC)
        LD DE, V_SRC
        CALL rd16
        PUSH HL                 ; src base
        LD DE, V_FOFF
        CALL rd16               ; HL = offset (low word)
        LD DE, -7
        ADD HL, DE              ; HL = offset - 7
        POP DE                  ; DE = src base
        ADD HL, DE              ; HL = src
        PUSH HL
        LD DE, O_PAYLOAD
        CALL ws_ptr
        PUSH HL                 ; &PAYLOAD
        LD DE, V_HDR
        CALL rd16               ; HL = HDR
        POP DE                  ; DE = &PAYLOAD
        ADD HL, DE              ; HL = &PAYLOAD + HDR (dst)
        EX DE, HL               ; DE = dst
        POP HL                  ; HL = src
        LDIR
.bf_nofetch:
        JP sheet_plen


; sheet_plen: V_PLEN = V_CNT + V_HDR; choose the version for this sheet
sheet_plen:
        LD DE, V_CNT
        CALL rd16
        PUSH HL
        LD DE, V_HDR
        CALL rd16
        POP DE
        ADD HL, DE
        LD DE, V_PLEN
        CALL wr16
        LD DE, V_PLEN
        CALL rd16
        JP choose_version

; txt_fill_sheet: ASCII filler - write the sheet header (sheet_setup),
; then regenerate the detokenized text, skipping V_FOFF bytes and storing
; V_CNT bytes into PAYLOAD + V_HDR
txt_fill_sheet:
        CALL sheet_setup
        LD DE, O_PAYLOAD
        CALL ws_ptr
        PUSH HL                 ; &PAYLOAD
        LD DE, V_HDR
        CALL rd16               ; HL = HDR
        POP DE                  ; DE = &PAYLOAD
        ADD HL, DE
        LD DE, V_DST
        CALL wr16               ; DST = &PAYLOAD + HDR
        LD DE, V_FOFF
        CALL rd16
        LD DE, V_DSKIP
        CALL wr16
        LD DE, V_FOFF + 2
        CALL rd16
        LD DE, V_DSKIP + 2
        CALL wr16               ; DSKIP = FOFF (32-bit)
        LD DE, V_CNT
        CALL rd16
        LD DE, V_DWANT
        CALL wr16               ; DWANT = CNT
        CALL detok_pass
        JP sheet_plen

; qrlist_text_size: total detokenized text length -> V_FSIZE (32-bit)
qrlist_text_size:
        LD HL, 0
        LD DE, V_DSKIP
        CALL wr16
        LD DE, V_DSKIP + 2
        CALL wr16
        LD DE, V_DWANT
        CALL wr16               ; skip 0, want 0 (count only)
        CALL detok_pass
        LD DE, V_DPOS
        CALL rd16
        LD DE, V_FSIZE
        CALL wr16
        LD DE, V_DPOS + 2
        CALL rd16
        LD DE, V_FSIZE + 2
        CALL wr16
        RET

; ================= ASCII detokenizer =================
        INCLUDE "tokens.inc"

; temit: emit one byte (A) of detokenized text.
; Stores it iff V_DPOS >= V_DSKIP and V_DEMIT < V_DWANT; always advances V_DPOS.
temit:
        LD DE, V_TMPC
        CALL wr8                ; V_TMPC = byte (temit's own holder)
        XOR A
        LD DE, V_TMPR
        CALL wr8                ; store flag = 0
        ; if pos < skip -> no store
        LD DE, V_DPOS + 2
        CALL rd16
        PUSH HL                 ; pos hi
        LD DE, V_DSKIP + 2
        CALL rd16               ; HL = skip hi
        POP DE                  ; DE = pos hi
        OR A
        SBC HL, DE              ; skiphi - poshi
        JR C, .tm_ge            ; skiphi < poshi -> pos > skip
        JR NZ, .tm_act          ; skiphi > poshi -> pos < skip
        LD DE, V_DPOS
        CALL rd16
        PUSH HL                 ; pos lo
        LD DE, V_DSKIP
        CALL rd16               ; HL = skip lo
        POP DE
        OR A
        SBC HL, DE              ; skiplo - poslo
        JR C, .tm_ge            ; skiplo < poslo -> pos > skip
        JR Z, .tm_ge            ; equal -> store zone
        JR .tm_act
.tm_ge:
        ; if emitted >= want -> no store
        LD DE, V_DEMIT
        CALL rd16
        PUSH HL
        LD DE, V_DWANT
        CALL rd16
        POP DE                  ; DE = emitted
        OR A
        SBC HL, DE              ; want - emitted
        JR Z, .tm_act
        JR C, .tm_act
        LD A, 1
        LD DE, V_TMPR
        CALL wr8                ; store flag = 1
.tm_act:
        LD DE, V_TMPR
        CALL rd8
        OR A
        JR Z, .tm_inc
        LD DE, V_TMPC
        CALL rd8                ; A = byte
        LD DE, V_DST
        PUSH AF
        CALL rd16               ; HL = DST
        POP AF
        LD (HL), A
        INC HL
        LD DE, V_DST
        CALL wr16
        LD DE, V_DEMIT
        CALL rd16
        INC HL
        LD DE, V_DEMIT
        CALL wr16
.tm_inc:
        ; DPOS++ (32-bit)
        LD DE, V_DPOS
        CALL rd16
        INC HL
        LD A, H
        OR L
        PUSH AF
        LD DE, V_DPOS
        CALL wr16
        POP AF
        JR NZ, .tm_done
        LD DE, V_DPOS + 2
        CALL rd16
        INC HL
        LD DE, V_DPOS + 2
        CALL wr16
.tm_done:
        RET

; temit_str: emit a NUL-terminated ROM string at HL via temit
temit_str:
        LD A, (HL)
        OR A
        RET Z
        PUSH HL
        CALL temit
        POP HL
        INC HL
        JR temit_str

; tdec: emit HL as an unsigned decimal via temit
tdec:
        LD DE, V_DQ
        CALL wr16
        XOR A
        LD DE, V_DN
        CALL wr8
.td_next:
        LD DE, V_DQ
        CALL rd16               ; HL = cur
        LD BC, 0
.td_div:
        LD A, H
        OR A
        JR NZ, .td_sub
        LD A, L
        CP 10
        JR C, .td_rem
.td_sub:
        LD A, L
        SUB 10
        LD L, A
        JR NC, .td_nc
        DEC H
.td_nc:
        INC BC
        JR .td_div
.td_rem:                        ; L = remainder, BC = quotient
        LD A, L
        PUSH AF                 ; save remainder (rd8 would clobber A)
        PUSH BC
        LD DE, V_DN
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_DEC
        ADD HL, DE
        EX DE, HL
        POP BC
        POP AF
        PUSH BC
        CALL wr8                ; V_DEC[DN] = digit
        LD H, B
        LD L, C
        LD DE, V_DQ
        CALL wr16               ; V_DQ = quotient
        LD DE, V_DN
        CALL rd8
        INC A
        LD DE, V_DN
        CALL wr8
        POP BC
        LD A, B
        OR C
        JR NZ, .td_next
        ; emit digits reversed
        LD DE, V_DN
        CALL rd8
        LD B, A
.td_cp:
        DEC B
        LD E, B
        LD D, 0
        LD HL, V_DEC
        ADD HL, DE
        EX DE, HL
        PUSH BC
        CALL rd8
        ADD A, '0'
        CALL temit
        POP BC
        LD A, B
        OR A
        JR NZ, .td_cp
        RET


; tradix: emit HL in octal (A=3) or hex (A=4: bits per digit) via temit
tradix:
        LD DE, V_DQ
        CALL wr16               ; V_DQ = value
        LD DE, V_DSCR
        CALL wr8                ; V_DSCR = bits per digit
        LD C, A
        LD A, 1
.tr_mk:
        ADD A, A
        DEC C
        JR NZ, .tr_mk
        DEC A
        LD DE, V_FE
        CALL wr8                ; V_FE = digit mask
        XOR A
        LD DE, V_DN
        CALL wr8                ; digit count = 0
.tr_digit:
        LD DE, V_DQ
        CALL rd16               ; HL = value
        LD DE, V_FE
        PUSH HL
        CALL rd8                ; A = mask
        POP HL
        AND L                   ; A = digit (mask < 16: low byte only)
        PUSH AF
        LD DE, V_DN
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_DEC
        ADD HL, DE
        EX DE, HL
        POP AF
        CALL wr8                ; V_DEC[DN] = digit
        LD DE, V_DN
        CALL rd8
        INC A
        LD DE, V_DN
        CALL wr8
        ; shift value right by bits
        LD DE, V_DSCR
        CALL rd8
        LD C, A
        LD DE, V_DQ
        CALL rd16
.tr_sh:
        SRL H
        RR L
        DEC C
        JR NZ, .tr_sh
        LD DE, V_DQ
        CALL wr16
        LD DE, V_DQ
        CALL rd16
        LD A, H
        OR L
        JR NZ, .tr_digit
        ; emit digits reversed
        LD DE, V_DN
        CALL rd8
        LD B, A                 ; B = count (survives temit)
.tr_em:
        DEC B
        LD E, B
        LD D, 0
        LD HL, V_DEC
        ADD HL, DE
        EX DE, HL
        PUSH BC
        CALL rd8                ; A = digit value
        CP 10
        JR C, .tr_num
        ADD A, 'A' - 10
        JR .tr_out
.tr_num:
        ADD A, '0'
.tr_out:
        CALL temit
        POP BC
        LD A, B
        OR A
        JR NZ, .tr_em
        RET

; kw_prim: emit primary keyword string for token A (0x81..0xFC)
kw_prim:
        SUB 0x81
        LD L, A
        LD H, 0
        ADD HL, HL
        LD DE, PRIM_PTR
        ADD HL, DE
        LD A, (HL)
        INC HL
        LD H, (HL)
        LD L, A
        LD A, H
        OR L
        RET Z                   ; unknown token: emit nothing (cannot occur)
        JP temit_str

; kw_ff: emit FF-prefixed keyword string for token A (0x81..0xA5)
kw_ff:
        SUB 0x81
        CP 0x25
        RET NC                  ; out of table range: emit nothing
        LD L, A
        LD H, 0
        ADD HL, HL
        LD DE, FF_PTR
        ADD HL, DE
        LD A, (HL)
        INC HL
        LD H, (HL)
        LD L, A
        LD A, H
        OR L
        RET Z
        JP temit_str

; temit_float: emit a BASIC float constant's LIST text via temit.
; HL = payload ptr (exponent byte first), A = 0 single / 1 double.
temit_float:
        PUSH HL
        LD DE, V_FDBL
        CALL wr8                ; save dbl flag
        POP HL
        LD A, (HL)              ; exponent byte
        PUSH HL
        SUB 0x41
        LD DE, V_FE
        CALL wr8                ; V_FE = e (signed)
        POP HL
        INC HL                  ; first BCD byte
        CALL tf_getdigits       ; fills V_FDIG, strips zeros -> A = nd
.tf_nd0:

        LD DE, V_FND
        CALL wr8
        OR A
        JP NZ, tf_branches
        ; zero: emit '0' + suffix
        LD A, '0'
        CALL temit
        JP tf_suf_always

; tf_digits: emit V_FDIG[B .. B+C-1] via temit
tf_digits:
        LD A, C
        OR A
        RET Z
.tfd_l:
        LD E, B
        LD D, 0
        LD HL, V_FDIG
        ADD HL, DE
        EX DE, HL
        PUSH BC
        CALL rd8
        CALL temit
        POP BC
        INC B
        DEC C
        JR NZ, .tfd_l
        RET

; tf_zeros: emit '0' B times via temit
tf_zeros:
        LD A, B
        OR A
        RET Z
.tfz_l:
        PUSH BC
        LD A, '0'
        CALL temit
        POP BC
        DJNZ .tfz_l
        RET

tf_suf_always:
        LD DE, V_FDBL
        CALL rd8
        OR A
        LD A, '!'
        JR Z, .tf_sa1
        LD A, '#'
.tf_sa1:
        CALL temit
        RET
tf_suf_dbl:
        LD DE, V_FDBL
        CALL rd8
        OR A
        RET Z
        LD A, '#'
        CALL temit
        RET

; (continuation of temit_float: nd > 0)
tf_branches:
        LD DE, V_FE
        CALL rd8
        LD C, A                 ; C = e (survives helpers/temit)
        OR A
        JP M, .tf_neg
        CP 14
        JR NC, .tf_sci
        ; plain, e in 0..13
        LD A, C
        INC A                   ; A = e+1
        PUSH AF
        LD DE, V_FND
        CALL rd8                ; A = nd
        LD B, A                 ; B = nd
        POP AF                  ; A = e+1
        CP B
        JR C, .tf_phd           ; e+1 < nd -> dotted form
        SUB B                   ; A = zeros to append
        PUSH AF
        LD B, 0
        LD DE, V_FND
        CALL rd8
        LD C, A
        CALL tf_digits          ; digits(0, nd)
        POP AF
        LD B, A
        CALL tf_zeros
        JP tf_suf_always
.tf_phd:
        LD B, 0
        LD A, C
        INC A
        LD C, A
        CALL tf_digits          ; digits(0, e+1)
        LD A, '.'
        CALL temit
        LD DE, V_FE
        CALL rd8
        INC A
        LD B, A                 ; from = e+1
        LD DE, V_FND
        PUSH BC
        CALL rd8                ; A = nd
        POP BC
        SUB B
        LD C, A                 ; count = nd - (e+1)
        CALL tf_digits
        JP tf_suf_dbl
.tf_neg:
        LD A, C
        CP -2
        JR C, .tf_sci           ; e < -2 -> scientific
        LD A, '.'
        CALL temit
        LD A, C
        NEG
        DEC A
        LD B, A
        CALL tf_zeros           ; (-e-1) zeros
        LD B, 0
        LD DE, V_FND
        CALL rd8
        LD C, A
        CALL tf_digits
        JP tf_suf_dbl
.tf_sci:
        LD B, 0
        LD C, 1
        CALL tf_digits          ; first digit
        LD DE, V_FND
        CALL rd8
        CP 2
        JR C, .tf_e
        LD A, '.'
        CALL temit
        LD B, 1
        LD DE, V_FND
        CALL rd8
        DEC A
        LD C, A
        CALL tf_digits          ; remaining digits
.tf_e:
        LD A, 'E'
        CALL temit
        LD DE, V_FE
        CALL rd8
        LD C, A                 ; C = e
        OR A
        JP M, .tf_emin
        LD A, '+'
        JR .tf_esgn
.tf_emin:
        LD A, '-'
.tf_esgn:
        CALL temit
        LD A, C
        OR A
        JP P, .tf_eabs
        NEG
.tf_eabs:                       ; A = |e|, emit as 2 digits
        LD B, '0'
.tf_et:
        SUB 10
        JR C, .tf_eo
        INC B
        JR .tf_et
.tf_eo:
        ADD A, 10
        PUSH AF
        LD A, B
        CALL temit
        POP AF
        ADD A, '0'
        CALL temit
        RET


; tf_getdigits: extract BCD digit chars into V_FDIG and strip trailing zeros
; -> V_FND. HL = first BCD byte on entry. Preserves IX (detok_pass uses it).
tf_getdigits:
        PUSH IX
        ; digit chars -> V_FDIG; byte count = dbl ? 7 : 3
        PUSH HL                 ; BCD ptr (rd8 clobbers HL)
        LD DE, V_FDBL
        CALL rd8
        POP HL
        OR A
        LD A, 3
        JR Z, .tf_nb
        LD A, 7
.tf_nb:
        LD B, A                 ; B = BCD byte count
        PUSH HL
        LD DE, V_FDIG
        CALL ws_ptr
        PUSH HL
        POP IX                  ; IX = digit buffer
        POP HL
        LD C, 0                 ; digit count
.tf_dl:
        LD A, (HL)
        INC HL
        PUSH AF
        SRL A
        SRL A
        SRL A
        SRL A
        ADD A, '0'
        LD (IX+0), A
        INC IX
        INC C
        POP AF
        AND 0x0F
        ADD A, '0'
        LD (IX+0), A
        INC IX
        INC C
        DJNZ .tf_dl
        ; strip trailing '0's -> A = nd (B = working count; rd8 returns the
        ; char in A, so the count must not live in A across the read)
        LD A, C
        LD B, A
.tf_strip:
        LD A, B
        OR A
        JR Z, .tg_done
        LD E, B
        LD D, 0
        LD HL, V_FDIG - 1
        ADD HL, DE
        EX DE, HL
        CALL rd8                ; A = FDIG[nd-1]
        CP '0'
        JR NZ, .tg_done
        DEC B
        JR .tf_strip
.tg_done:
        LD A, B                 ; A = stripped nd
        POP IX
        RET

; db_adv: advance V_DPTR by A bytes
db_adv:
        LD DE, V_DPTR
        PUSH AF
        CALL rd16
        POP AF
        LD E, A
        LD D, 0
        ADD HL, DE
        LD DE, V_DPTR
        CALL wr16
        RET

; db_setmode: V_DMODE = A
db_setmode:
        LD DE, V_DMODE
        CALL wr8
        RET

; db_peek: A = byte at V_DPTR + C (C = 1 or 2)
db_peek:
        LD DE, V_DPTR
        CALL rd16
        LD E, C
        LD D, 0
        ADD HL, DE
        LD A, (HL)
        RET

; detok_body: detokenize one line body (V_DPTR -> body start) via temit.
; Ends at the terminating 0x00 (not consumed).
detok_body:
.db_loop:
        LD DE, V_DPTR
        CALL rd16
        LD A, (HL)
        OR A
        RET Z                   ; terminator -> done
        LD DE, V_DB
        CALL wr8                ; V_DB = b
        LD DE, V_DMODE
        CALL rd8
        CP 4
        JP Z, .db_rem
        CP 1
        JP Z, .db_str
        CP 3
        JP Z, .db_dstr
        CP 2
        JP Z, .db_data
        ; ---- normal mode
        LD DE, V_DB
        CALL rd8
        CP '"'
        JP Z, .dbn_quote
        CP ':'
        JP Z, .dbn_colon
        CP 0x8F
        JP Z, .dbn_rem
        CP 0x84
        JP Z, .dbn_data
        CP 0x0B
        JP Z, .dbn_oct
        CP 0x0C
        JP Z, .dbn_hex
        CP 0x0D
        JP Z, .dbn_ptr
        CP 0x0E
        JP Z, .dbn_line
        CP 0x0F
        JP Z, .dbn_byte
        CP 0x1C
        JP Z, .dbn_int
        CP 0x1D
        JP Z, .dbn_sng
        CP 0x1F
        JP Z, .dbn_dbl
        CP 0xFF
        JP Z, .dbn_ff
        CP 0x11
        JR C, .dbn_char
        CP 0x1B
        JR C, .dbn_digit
        CP 0x81
        JR NC, .dbn_kw
.dbn_char:
        LD DE, V_DB
        CALL rd8
        CALL temit
        LD A, 1
        CALL db_adv
        JP .db_loop
.dbn_digit:
        LD DE, V_DB
        CALL rd8
        SUB 0x11
        ADD A, '0'
        CALL temit
        LD A, 1
        CALL db_adv
        JP .db_loop
.dbn_kw:
        LD DE, V_DB
        CALL rd8
        CALL kw_prim
        LD A, 1
        CALL db_adv
        JP .db_loop
.db_rem:
        LD DE, V_DB
        CALL rd8
        CALL temit
        LD A, 1
        CALL db_adv
        JP .db_loop
.db_str:
        LD DE, V_DB
        CALL rd8
        PUSH AF
        CALL temit
        LD A, 1
        CALL db_adv
        POP AF
        CP '"'
        JP NZ, .db_loop
        XOR A
        CALL db_setmode         ; -> normal
        JP .db_loop
.db_dstr:
        LD DE, V_DB
        CALL rd8
        PUSH AF
        CALL temit
        LD A, 1
        CALL db_adv
        POP AF
        CP '"'
        JP NZ, .db_loop
        LD A, 2
        CALL db_setmode         ; -> data
        JP .db_loop
.db_data:
        LD DE, V_DB
        CALL rd8
        CP '"'
        JR Z, .db_dataq
        CP ':'
        JR Z, .db_datac
        CALL temit
        LD A, 1
        CALL db_adv
        JP .db_loop
.db_dataq:
        CALL temit
        LD A, 1
        CALL db_adv
        LD A, 3
        CALL db_setmode         ; -> data_string
        JP .db_loop
.db_datac:
        CALL temit
        LD A, 1
        CALL db_adv
        XOR A
        CALL db_setmode         ; -> normal
        JP .db_loop
.dbn_quote:
        LD A, '"'
        CALL temit
        LD A, 1
        CALL db_adv
        LD A, 1
        CALL db_setmode         ; -> string
        JP .db_loop
.dbn_colon:
        LD C, 1
        CALL db_peek            ; A = next byte
        CP 0xA1
        JP Z, .dbn_else
        CP 0x8F
        JR NZ, .dbn_colon1
        LD C, 2
        CALL db_peek
        CP 0xE6
        JR NZ, .dbn_colon1
        ; ':' REM ' sequence -> apostrophe comment
        LD A, "'"
        CALL temit
        LD A, 3
        CALL db_adv
        LD A, 4
        CALL db_setmode         ; -> rem
        JP .db_loop
.dbn_else:
        LD A, 0xA1
        CALL kw_prim            ; "ELSE"
        LD A, 2
        CALL db_adv
        JP .db_loop
.dbn_colon1:
        LD A, ':'
        CALL temit
        LD A, 1
        CALL db_adv
        JP .db_loop
.dbn_rem:
        LD A, 0x8F
        CALL kw_prim            ; "REM"
        LD A, 1
        CALL db_adv
        LD A, 4
        CALL db_setmode         ; -> rem
        JP .db_loop
.dbn_data:
        LD A, 0x84
        CALL kw_prim            ; "DATA"
        LD A, 1
        CALL db_adv
        LD A, 2
        CALL db_setmode         ; -> data
        JP .db_loop
.dbn_oct:
        LD A, '&'
        CALL temit
        LD A, 'O'
        CALL temit
        LD C, 1
        CALL db_word            ; HL = word at DPTR+1
        LD A, 3
        CALL tradix
        LD A, 3
        CALL db_adv
        JP .db_loop
.dbn_hex:
        LD A, '&'
        CALL temit
        LD A, 'H'
        CALL temit
        LD C, 1
        CALL db_word
        LD A, 4
        CALL tradix
        LD A, 3
        CALL db_adv
        JP .db_loop
.dbn_line:
        LD C, 1
        CALL db_word
        CALL tdec
        LD A, 3
        CALL db_adv
        JP .db_loop
.dbn_ptr:
        ; 0x0D pointer constant (written by the interpreter when a line
        ; reference was executed): resolve it back to the line number
        ; so the text matches LIST. Unresolvable pointers fall back to
        ; the three raw bytes.
        LD C, 1
        CALL db_word            ; HL = pointer constant
        PUSH HL                 ; save it for the fallback
        CALL resolve_ptr        ; -> carry + HL = line number if resolved
        JR NC, .dbn_ptr_fb
        POP DE                  ; resolved: discard the saved pointer
        CALL tdec
        LD A, 3
        CALL db_adv
        JP .db_loop
.dbn_ptr_fb:
        POP HL                  ; HL = pointer value
        PUSH HL
        LD A, 0x0D
        CALL temit
        POP HL
        PUSH HL
        LD A, L
        CALL temit
        POP HL
        LD A, H
        CALL temit
        LD A, 3
        CALL db_adv
        JP .db_loop
.dbn_byte:
        LD C, 1
        CALL db_peek            ; A = byte value
        LD L, A
        LD H, 0
        CALL tdec
        LD A, 2
        CALL db_adv
        JP .db_loop
.dbn_int:
        LD C, 1
        CALL db_word            ; HL = signed word
        LD A, H
        OR A
        JP P, .dbn_intp
        LD A, '-'
        CALL temit
        LD A, L
        CPL
        LD L, A
        LD A, H
        CPL
        LD H, A
        INC HL                  ; HL = -value
.dbn_intp:
        CALL tdec
        LD A, 3
        CALL db_adv
        JP .db_loop
.dbn_sng:
        LD DE, V_DPTR
        CALL rd16
        INC HL                  ; payload ptr
        XOR A
        CALL temit_float
        LD A, 5
        CALL db_adv
        JP .db_loop
.dbn_dbl:
        LD DE, V_DPTR
        CALL rd16
        INC HL
        LD A, 1
        CALL temit_float
        LD A, 9
        CALL db_adv
        JP .db_loop
.dbn_ff:
        LD C, 1
        CALL db_peek            ; A = FF token
        CALL kw_ff
        LD A, 2
        CALL db_adv
        JP .db_loop

; db_word: HL = word at V_DPTR + C (C = offset, usually 1)
db_word:
        LD DE, V_DPTR
        CALL rd16
        LD E, C
        LD D, 0
        ADD HL, DE
        LD A, (HL)
        INC HL
        LD H, (HL)
        LD L, A
        RET

; resolve_ptr: HL = a 0x0D pointer constant (the interpreter stores
; "target line start - 1"). Walks the program from TXTTAB following
; the line links; if HL+1 is the start of a real line, returns with
; carry set and HL = that line's number. Carry clear if the pointer
; cannot be resolved (e.g. it dangles after an edit). Preserves IX.
; Clobbers AF, DE, HL.
resolve_ptr:
        INC HL                  ; HL = candidate line start
        PUSH HL                 ; save target
        LD HL, (TXTTAB)
.rp_loop:
        LD A, (HL)
        INC HL
        OR (HL)                 ; Z iff the word here is 0 (end marker)
        DEC HL
        JR Z, .rp_fail
        POP DE                  ; DE = target
        PUSH DE
        LD A, L
        CP E
        JR NZ, .rp_next
        LD A, H
        CP D
        JR Z, .rp_found
.rp_next:
        LD E, (HL)
        INC HL
        LD D, (HL)              ; DE = link (nonzero: checked above)
        EX DE, HL               ; HL = next line start
        JR .rp_loop
.rp_found:
        POP DE                  ; discard the saved target
        INC HL
        INC HL                  ; HL -> line number field
        LD A, (HL)
        INC HL
        LD H, (HL)
        LD L, A                 ; HL = line number
        SCF
        RET
.rp_fail:
        POP DE
        OR A                    ; carry clear (A is already 0)
        RET

; detok_pass: generate the LIST text for the selected range via temit.
; V_DPOS/V_DEMIT are reset here; V_DSKIP/V_DWANT/V_DST are preset by caller.
detok_pass:
        XOR A
        LD DE, V_DPOS
        CALL wr8
        LD DE, V_DPOS + 1
        CALL wr8
        LD DE, V_DPOS + 2
        CALL wr8
        LD DE, V_DPOS + 3
        CALL wr8
        LD DE, V_DEMIT
        CALL wr8
        LD DE, V_DEMIT + 1
        CALL wr8
        LD IX, (TXTTAB)
.dp_line:
        LD E, (IX+0)
        LD D, (IX+1)
        LD A, D
        OR E
        RET Z                   ; end of program
        LD C, (IX+2)
        LD B, (IX+3)            ; BC = line number
        ; range check: num < LSTART -> skip; num > LEND -> skip
        PUSH BC
        PUSH DE
        LD DE, V_LSTART
        CALL rd16
        POP DE
        POP BC
        OR A
        SBC HL, BC              ; start - num
        JR Z, .dp_sel
        JR C, .dp_sel
        JR .dp_next
.dp_sel:
        PUSH BC
        LD DE, V_LEND
        CALL rd16
        POP BC
        OR A
        SBC HL, BC              ; end - num
        JR C, .dp_next
        ; emit: number, space, body, CRLF
        LD H, B
        LD L, C
        CALL tdec
        LD A, ' '
        CALL temit
        PUSH IX
        POP HL
        LD DE, 4
        ADD HL, DE
        LD DE, V_DPTR
        CALL wr16               ; DPTR = body start
        XOR A
        LD DE, V_DMODE
        CALL wr8                ; mode = normal
        CALL detok_body
        LD A, 13
        CALL temit
        LD A, 10
        CALL temit
.dp_next:
        LD E, (IX+0)
        LD D, (IX+1)
        PUSH DE
        POP IX
        JR .dp_line


; ================= statement name matching =================
; Compare the CALL name in PROCNM with the zero-terminated uppercase
; string at DE. Z on exact match (case-insensitive). HL preserved.
cmp_name:
        PUSH HL
        LD HL, PROCNM
.cmp_loop:
        LD A, (DE)
        LD C, A
        LD A, (HL)
        CP 'a'
        JR C, .cmp_nl
        CP 'z' + 1
        JR NC, .cmp_nl
        AND 0xDF
.cmp_nl:
        CP C
        JR NZ, .cmp_no
        OR A
        JR Z, .cmp_yes
        INC HL
        INC DE
        JR .cmp_loop
.cmp_yes:
        POP HL
        XOR A
        RET
.cmp_no:
        POP HL
        OR 0xFF
        RET

name_qrcnv:     DB "QRCNV", 0
name_qrlist:    DB "QRLIST", 0
name_qrbsave:   DB "QRBSAVE", 0
        IFDEF DEV
name_qrtst:     DB "QRTST", 0
name_qrtst2:    DB "QRT2", 0
name_qrtst3:    DB "QRT3", 0
name_qrtst4:    DB "QRT4", 0
name_qrtst7:    DB "QRT7", 0
name_qrtst8:    DB "QRT8", 0
name_qrtst5:    DB "QRT5", 0
name_qrtst6:    DB "QRT6", 0
name_qrtst9:    DB "QRT9", 0
name_qrt10:     DB "QRT10", 0
name_qrt11:     DB "QRT11", 0
        ENDIF

; ================= workspace =================
; ws_ptr: DE = offset -> HL = workspace address. Clobbers DE.
ws_ptr:
        LD HL, (STREND)
        ADD HL, DE
        RET

; claim_ws: throws Out of memory (7) if the free gap is too small.
claim_ws:
        LD HL, (FRETOP)
        LD DE, (STREND)
        OR A
        SBC HL, DE
        LD DE, WS_SIZE
        OR A
        SBC HL, DE
        RET NC
        LD E, 7
        JP throw_err

; throw_err: E = BASIC error code. Never returns.
throw_err:
        LD IX, ERRADR
        LD IY, (EXPTBL - 1)
        JP CALSLT

; ================= WS access helpers =================
;   rd8 : DE = offset -> A = byte            (clobbers HL)
;   wr8 : DE = offset, A = byte -> stored    (clobbers HL)
;   rd16: DE = offset -> HL = word           (clobbers DE via ws_ptr only)
;   wr16: DE = offset, HL = word -> stored   (clobbers DE, HL)
rd8:
        CALL ws_ptr
        LD A, (HL)
        RET
wr8:
        PUSH AF
        CALL ws_ptr
        POP AF
        LD (HL), A
        RET
rd16:
        CALL ws_ptr
        LD A, (HL)
        INC HL
        LD H, (HL)
        LD L, A
        RET
wr16:
        PUSH HL
        CALL ws_ptr
        POP DE
        LD (HL), E
        INC HL
        LD (HL), D
        RET

; ================= GF(256) =================
; gf_mul: A = a, B = b -> A = a*b in GF(256) (poly 0x11D)
gf_mul:
        OR A
        RET Z
        LD C, A
        LD A, B
        OR A
        RET Z
        LD HL, GFLOG
        LD E, C
        LD D, 0
        ADD HL, DE
        LD C, (HL)              ; C = LOG[a]
        LD HL, GFLOG
        LD E, B
        ADD HL, DE              ; D still 0
        LD A, (HL)              ; A = LOG[b]
        ADD A, C
        JR C, .gm_c1            ; sum >= 256: reduced = A+1
        CP 255
        JR NZ, .gm_idx
        XOR A                   ; sum == 255 -> 0
        JR .gm_idx
.gm_c1:
        INC A
.gm_idx:
        LD HL, GFEXP
        LD E, A
        LD D, 0
        ADD HL, DE
        LD A, (HL)
        RET

        INCLUDE "gf.inc"

; ================= version table =================
; record (16 bytes): total_cw(dw), ec_len, g1len, g1cnt, g2len, g2cnt,
;                    al1, al2, al3, rem_bits, capacity(dw), verinfo(3 bytes LE)
VTAB:
        ; V1
        DW 19
        DB 7, 19, 1, 0, 0, 0, 0, 0, 0
        DW 17
        DB 0, 0, 0
        ; V2
        DW 34
        DB 10, 34, 1, 0, 0, 6, 18, 0, 7
        DW 32
        DB 0, 0, 0
        ; V3
        DW 55
        DB 15, 55, 1, 0, 0, 6, 22, 0, 7
        DW 53
        DB 0, 0, 0
        ; V4
        DW 80
        DB 20, 80, 1, 0, 0, 6, 26, 0, 7
        DW 78
        DB 0, 0, 0
        ; V5
        DW 108
        DB 26, 108, 1, 0, 0, 6, 30, 0, 7
        DW 106
        DB 0, 0, 0
        ; V6
        DW 136
        DB 18, 68, 2, 0, 0, 6, 34, 0, 7
        DW 134
        DB 0, 0, 0
        ; V7
        DW 156
        DB 20, 78, 2, 0, 0, 6, 22, 38, 0
        DW 154
        DB 0x94, 0x7C, 0x00
        ; V8
        DW 194
        DB 24, 97, 2, 0, 0, 6, 24, 42, 0
        DW 192
        DB 0xBC, 0x85, 0x00
        ; V9
        DW 232
        DB 30, 116, 2, 0, 0, 6, 26, 46, 0
        DW 230
        DB 0x99, 0x9A, 0x00
        ; V10
        DW 274
        DB 18, 68, 2, 69, 2, 6, 28, 50, 0
        DW 271
        DB 0xD3, 0xA4, 0x00

; vrec_ptr: A = version (1-10) -> HL = VTAB record
vrec_ptr:
        DEC A
        LD L, A
        LD H, 0
        ADD HL, HL
        ADD HL, HL
        ADD HL, HL
        ADD HL, HL              ; *16
        LD DE, VTAB
        ADD HL, DE
        RET

choose_version:
        PUSH HL                 ; save length
        LD B, 1
.cv_loop:
        LD A, B
        CALL vrec_ptr           ; HL = record
        LD DE, 11
        ADD HL, DE
        LD E, (HL)
        INC HL
        LD D, (HL)              ; DE = capacity
        POP HL                  ; HL = length
        PUSH HL
        EX DE, HL               ; HL = capacity, DE = length
        OR A
        SBC HL, DE
        JR NC, .cv_found
        INC B
        LD A, B
        CP 11
        JR NZ, .cv_loop
        LD E, 5                 ; too long
        JP throw_err
.cv_found:
        POP HL                  ; discard saved length
        LD DE, V_VER
        CALL ws_ptr
        LD (HL), B
        LD DE, V_TCW
        CALL ws_ptr
        PUSH HL                 ; -> &V_TCW
        LD A, B
        CALL vrec_ptr
        LD A, (HL)
        INC HL
        LD H, (HL)
        LD L, A                 ; HL = total_cw
        EX DE, HL
        POP HL                  ; HL = &V_TCW
        LD (HL), E
        INC HL
        LD (HL), D
        LD A, B                 ; NN = 17 + 4*V
        ADD A, A
        ADD A, A
        ADD A, 17
        LD DE, V_NN
        CALL ws_ptr
        LD (HL), A
        RET

; ================= QR codeword construction =================
; build_block_table: fill V_ECL, V_NB, V_BLN, V_BST, V_MAXBL from V_VER record
build_block_table:
        LD DE, V_VER
        CALL rd8
        CALL vrec_ptr           ; HL = record
        PUSH HL
        INC HL
        INC HL                  ; +2 ec_len
        LD A, (HL)
        LD DE, V_ECL
        CALL wr8
        POP HL
        INC HL
        INC HL
        INC HL                  ; +3 g1len
        LD B, (HL)
        INC HL
        LD C, (HL)              ; g1cnt
        INC HL
        LD D, (HL)              ; g2len
        INC HL
        LD E, (HL)              ; g2cnt
        PUSH DE
        PUSH BC
        XOR A
        LD DE, V_BBNB
        CALL wr8
        LD DE, V_BBMAX
        CALL wr8
        LD HL, 0
        LD DE, V_BBOFF
        CALL wr16
        POP BC                  ; B=g1len C=g1cnt
        CALL bb_group
        POP DE                  ; D=g2len E=g2cnt
        LD B, D
        LD C, E
        CALL bb_group
        LD DE, V_BBNB
        CALL rd8
        LD DE, V_NB
        CALL wr8
        LD DE, V_BBMAX
        CALL rd8
        LD DE, V_MAXBL
        CALL wr8
        RET

; bb_group: B = block length, C = block count; uses V_BBNB/V_BBMAX/V_BBOFF
bb_group:
        LD A, C
        OR A
        RET Z
.bbg_loop:
        PUSH BC
        ; BLN[nb] = len
        LD DE, V_BBNB
        CALL rd8                ; A = nb
        LD E, A
        LD D, 0
        LD HL, V_BLN
        ADD HL, DE
        EX DE, HL               ; DE = V_BLN + nb
        LD A, B
        CALL wr8
        ; BST[nb] = off
        LD DE, V_BBNB
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_BST
        ADD HL, DE
        ADD HL, DE
        EX DE, HL               ; DE = V_BST + 2*nb
        PUSH DE
        LD DE, V_BBOFF
        CALL rd16               ; HL = off
        POP DE
        CALL wr16
        ; max = max(max, len)
        LD DE, V_BBMAX
        CALL rd8
        CP B
        JR NC, .bbg_nomax
        LD A, B
        LD DE, V_BBMAX
        CALL wr8
.bbg_nomax:
        ; off += len
        LD DE, V_BBOFF
        CALL rd16
        LD E, B
        LD D, 0
        ADD HL, DE
        LD DE, V_BBOFF
        CALL wr16
        ; nb++
        LD DE, V_BBNB
        CALL rd8
        INC A
        LD DE, V_BBNB
        CALL wr8
        POP BC
        DEC C
        JR NZ, .bbg_loop
        RET

; ---- bit writer: IX = DCW write ptr; state (partial byte/count) in V_BWC/V_BWN
; bw_bits: HL = value, B = bit count (1..16), MSB first
bw_bits:
        PUSH HL
        PUSH BC
        LD DE, V_BWC
        CALL rd8
        PUSH AF                 ; partial byte via stack (LD DE would kill D)
        LD DE, V_BWN
        CALL rd8
        LD E, A                 ; E = bits in partial
        POP AF
        LD D, A                 ; D = partial byte
        POP BC
        POP HL
        LD A, 16
        SUB B
        JR Z, .bwb_loop
        LD C, A
.bwb_pre:
        ADD HL, HL
        DEC C
        JR NZ, .bwb_pre
.bwb_loop:
        ADD HL, HL              ; carry = next bit
        RL D
        INC E
        BIT 3, E
        JR Z, .bwb_next
        LD (IX+0), D
        INC IX
        LD D, 0
        LD E, 0
.bwb_next:
        DJNZ .bwb_loop
        PUSH DE                 ; save state (LD DE,offset would kill it)
        LD A, D
        LD DE, V_BWC
        CALL wr8
        POP DE
        LD A, E
        LD DE, V_BWN
        CALL wr8
        RET

bw_flush:
        LD DE, V_BWC
        CALL rd8
        PUSH AF
        LD DE, V_BWN
        CALL rd8
        LD E, A
        POP AF
        LD D, A
        LD A, E                 ; A = bit count
        OR A
        JR Z, .bwf_done
        LD B, A
        LD A, 8
        SUB B
        LD B, A
.bwf_l:
        SLA D
        DJNZ .bwf_l
        LD (IX+0), D
        INC IX
        LD D, 0
        LD E, 0
.bwf_done:
        PUSH DE
        LD A, D
        LD DE, V_BWC
        CALL wr8
        POP DE
        LD A, E
        LD DE, V_BWN
        CALL wr8
        RET

; build_codewords: payload (O_PAYLOAD, V_PLEN) -> data codewords at O_DCW
build_codewords:
        LD DE, O_DCW
        CALL ws_ptr
        PUSH HL
        POP IX
        XOR A
        LD DE, V_BWC
        CALL wr8
        LD DE, V_BWN
        CALL wr8
        LD HL, 4                ; byte mode indicator 0100
        LD B, 4
        CALL bw_bits
        LD DE, V_VER
        CALL rd8
        CP 10
        LD B, 8
        JR NZ, .bc_lenok
        LD B, 16
.bc_lenok:
        LD DE, V_PLEN
        CALL rd16               ; HL = length
        CALL bw_bits
        ; data bytes
        LD DE, O_PAYLOAD
        CALL ws_ptr
        PUSH HL                 ; src ptr
        LD DE, V_PLEN
        CALL rd16
        LD B, H
        LD C, L                 ; BC = count
.bc_data:
        LD A, B
        OR C
        JR Z, .bc_datadone
        DEC BC
        POP HL                  ; src
        LD A, (HL)
        INC HL
        PUSH HL                 ; next src
        PUSH BC
        LD L, A
        LD H, 0
        LD B, 8
        CALL bw_bits
        POP BC
        JR .bc_data
.bc_datadone:
        POP HL                  ; discard src
        ; terminator: bits written = (IX - &DCW)*8 + partial bits
        LD DE, O_DCW
        CALL ws_ptr             ; HL = &DCW
        PUSH IX
        POP BC
        LD A, C
        SUB L
        LD L, A
        LD A, B
        SBC A, H
        LD H, A                 ; HL = bytes written
        ADD HL, HL
        ADD HL, HL
        ADD HL, HL              ; *8
        PUSH HL
        LD DE, V_BWN
        CALL rd8                ; A = partial bits
        POP HL
        ADD A, L
        LD L, A
        JR NC, .bc_bok
        INC H
.bc_bok:
        PUSH HL                 ; bits written
        LD DE, V_TCW
        CALL rd16
        ADD HL, HL
        ADD HL, HL
        ADD HL, HL              ; capacity bits
        POP DE
        OR A
        SBC HL, DE              ; HL = remaining
        LD B, 4
        LD A, H
        OR A
        JR NZ, .bc_term
        LD A, L
        CP 4
        JR NC, .bc_term
        LD B, A
.bc_term:
        LD A, B
        OR A
        JR Z, .bc_aligned
        LD HL, 0
        CALL bw_bits
.bc_aligned:
        CALL bw_flush
        ; pad bytes EC 11 EC 11 ... until IX = &DCW + TCW
        LD DE, O_DCW
        CALL ws_ptr
        PUSH HL
        LD DE, V_TCW
        CALL rd16
        POP DE
        ADD HL, DE              ; HL = end ptr
        LD C, 0                 ; pad parity: 0 -> EC
.bc_pad:
        PUSH HL
        PUSH IX
        POP DE
        OR A
        SBC HL, DE
        POP HL
        JR Z, .bc_padsdone
        PUSH HL
        PUSH BC
        LD A, C
        OR A
        LD HL, 0xEC
        JR Z, .bc_padv
        LD HL, 0x11
.bc_padv:
        LD B, 8
        CALL bw_bits
        POP BC
        POP HL
        LD A, C
        XOR 1
        LD C, A
        JR .bc_pad
.bc_padsdone:
        RET

; gen_poly: build generator polynomial (V_ECL degree) at O_GEN
gen_poly:
        LD DE, O_GEN
        CALL ws_ptr
        LD (HL), 1
        LD A, 1
        LD DE, V_TMPL
        CALL wr8                ; curlen = 1
        XOR A
        LD DE, V_TMPI
        CALL wr8                ; i = 0
.gp_outer:
        LD DE, V_TMPI
        CALL rd8
        LD B, A
        LD DE, V_ECL
        CALL rd8
        CP B
        RET Z                   ; i == deg -> done
        ; root = GFEXP[i]
        LD HL, GFEXP
        LD E, B
        LD D, 0
        ADD HL, DE
        LD A, (HL)
        LD DE, V_TMPR
        CALL wr8
        ; zero GTMP[0..curlen]
        LD DE, V_TMPL
        CALL rd8
        LD B, A                 ; curlen
        LD DE, O_GTMP
        CALL ws_ptr
        LD C, B
        INC C
.gp_zero:
        LD (HL), 0
        INC HL
        DEC C
        JR NZ, .gp_zero
        ; inner loop j = 0..curlen-1
        XOR A
        LD DE, V_TMPJ
        CALL wr8
.gp_inner:
        LD DE, V_TMPJ
        CALL rd8
        LD B, A                 ; j
        LD DE, V_TMPL
        CALL rd8                ; curlen
        CP B
        JR Z, .gp_inner_done
        ; c = GEN[j] -> C
        LD DE, O_GEN
        CALL ws_ptr
        LD E, B
        LD D, 0
        ADD HL, DE
        LD C, (HL)              ; C = c
        ; GTMP[j] ^= c
        LD DE, O_GTMP
        CALL ws_ptr
        LD E, B
        LD D, 0
        ADD HL, DE
        LD A, (HL)
        XOR C
        LD (HL), A
        ; t = gf_mul(c, root)
        LD DE, V_TMPR
        CALL ws_ptr
        LD B, (HL)              ; B = root
        LD A, C
        CALL gf_mul             ; A = t (clobbers B, C)
        LD C, A                 ; C = t
        ; GTMP[j+1] ^= t (j re-read; gf_mul clobbered B)
        LD DE, V_TMPJ
        CALL rd8                ; A = j
        PUSH AF
        LD DE, O_GTMP
        CALL ws_ptr
        POP AF
        LD E, A
        LD D, 0
        INC E                   ; j+1
        ADD HL, DE
        LD A, (HL)
        XOR C
        LD (HL), A
        ; j++
        LD DE, V_TMPJ
        CALL rd8
        INC A
        LD DE, V_TMPJ
        CALL wr8
        JP .gp_inner
.gp_inner_done:
        ; copy GTMP[0..curlen] -> GEN (curlen+1 bytes)
        LD DE, V_TMPL
        CALL rd8                ; A = curlen
        LD B, 0
        LD C, A
        INC BC
        LD DE, O_GTMP
        CALL ws_ptr
        PUSH HL
        LD DE, O_GEN
        CALL ws_ptr
        EX DE, HL
        POP HL
        LDIR
        ; curlen++
        LD DE, V_TMPL
        CALL rd8
        INC A
        LD DE, V_TMPL
        CALL wr8
        ; i++
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JP .gp_outer

; rs_ec: HL = block data ptr, DE = ec dest ptr, A = block length
rs_ec:                          ; HL = src, DE = dst, A = len
        PUSH DE                 ; save dst
        LD DE, V_RSP
        CALL wr16               ; V_RSP = src
        POP HL                  ; HL = dst
        LD DE, V_RSD
        CALL wr16               ; V_RSD = dst
        LD DE, V_RSL
        CALL wr8                ; V_RSL = len
        ; zero RES[0..deg-1]
        LD DE, V_ECL
        CALL rd8
        LD B, A
        LD DE, O_RES
        CALL ws_ptr
.rs_zero:
        LD (HL), 0
        INC HL
        DJNZ .rs_zero
        ; main loop over data bytes, index in V_TMPI
        XOR A
        LD DE, V_TMPI
        CALL wr8
.rs_loop:
        LD DE, V_TMPI
        CALL rd8
        LD B, A                 ; idx
        LD DE, V_RSL
        CALL rd8                ; len
        CP B
        JP Z, .rs_copy          ; idx == len -> done
        ; factor = src[idx] XOR RES[0]
        LD DE, V_RSP
        CALL rd16               ; HL = src
        LD E, B
        LD D, 0
        ADD HL, DE
        LD A, (HL)              ; data byte
        LD DE, O_RES
        PUSH AF
        CALL ws_ptr
        LD A, (HL)              ; RES[0]
        LD B, A
        POP AF
        XOR B                   ; factor
        LD DE, V_TMPC
        CALL wr8                ; save factor
        ; shift RES left by 1 (deg-1 bytes), RES[deg-1] = 0
        LD DE, V_ECL
        CALL rd8
        DEC A
        JR Z, .rs_shifted       ; deg == 1: nothing to move
        LD B, 0
        LD C, A
        PUSH BC
        LD DE, O_RES
        CALL ws_ptr             ; HL = &RES
        PUSH HL
        INC HL                  ; src = &RES+1
        POP DE                  ; DE = &RES
        POP BC
        LDIR
.rs_shifted:
        LD DE, V_ECL
        CALL rd8                ; A = deg
        PUSH AF
        LD DE, O_RES
        CALL ws_ptr             ; HL = &RES
        POP AF
        DEC A
        LD E, A
        LD D, 0
        ADD HL, DE
        LD (HL), 0
        ; if factor == 0 skip mul-add
        LD DE, V_TMPC
        CALL rd8
        OR A
        JR Z, .rs_next
        ; for j in 0..deg-1: RES[j] ^= gf_mul(GEN[j+1], factor)
        XOR A
        LD DE, V_TMPJ
        CALL wr8
.rs_jloop:
        LD DE, V_TMPJ
        CALL rd8
        LD B, A                 ; j
        LD DE, V_ECL
        CALL rd8                ; deg
        CP B
        JR Z, .rs_next
        ; g = GEN[j+1]
        LD DE, O_GEN
        CALL ws_ptr
        LD E, B
        LD D, 0
        INC E
        ADD HL, DE
        LD A, (HL)
        PUSH AF                 ; save g
        LD DE, V_TMPC
        CALL ws_ptr
        LD B, (HL)              ; B = factor
        POP AF                  ; A = g
        CALL gf_mul             ; A = g*factor
        LD C, A                 ; C = product
        ; RES[j] ^= product (j re-read)
        LD DE, V_TMPJ
        CALL rd8
        PUSH AF
        LD DE, O_RES
        CALL ws_ptr
        POP AF
        LD E, A
        LD D, 0
        ADD HL, DE
        LD A, (HL)
        XOR C
        LD (HL), A
        ; j++
        LD DE, V_TMPJ
        CALL rd8
        INC A
        LD DE, V_TMPJ
        CALL wr8
        JR .rs_jloop
.rs_next:
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JP .rs_loop
.rs_copy:
        ; copy RES (deg bytes) -> dst
        LD DE, V_ECL
        CALL rd8
        LD B, 0
        LD C, A                 ; BC = deg
        LD DE, O_RES
        CALL ws_ptr
        PUSH HL                 ; src = &RES
        LD DE, V_RSD
        CALL rd16               ; HL = dst address
        EX DE, HL               ; DE = dst
        POP HL                  ; HL = src
        LDIR
        RET

; emit_byte: A = byte -> store at (V_FP), V_FP++
emit_byte:
        PUSH AF
        LD DE, V_FP
        CALL rd16               ; HL = FP
        POP AF
        LD (HL), A
        INC HL
        LD DE, V_FP
        CALL wr16
        RET

; build_final: interleave data codewords + EC into O_FINAL, set V_FLEN
build_final:
        LD DE, O_FINAL
        CALL ws_ptr
        LD DE, V_FP
        CALL wr16               ; FP = &FINAL
        ; ---- data part: for i<MAXBL, for b<NB: if i<BLN[b] emit DCW[BST[b]+i]
        XOR A
        LD DE, V_TMPI
        CALL wr8                ; i = 0
.bf_di:
        LD DE, V_TMPI
        CALL rd8
        LD B, A
        LD DE, V_MAXBL
        CALL rd8
        CP B
        JR Z, .bf_ec
        XOR A
        LD DE, V_TMPJ
        CALL wr8                ; b = 0
.bf_db:
        LD DE, V_TMPJ
        CALL rd8
        LD B, A                 ; b
        LD DE, V_NB
        CALL rd8
        CP B
        JR Z, .bf_dnext
        ; BLN[b] -> C
        LD E, B
        LD D, 0
        LD HL, V_BLN
        ADD HL, DE
        EX DE, HL
        CALL rd8                ; A = BLN[b]
        LD C, A
        LD DE, V_TMPI
        CALL rd8                ; A = i
        CP C
        JR NC, .bf_dskip
        ; offset = O_DCW + BST[b] + i
        LD DE, V_TMPJ
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_BST
        ADD HL, DE
        ADD HL, DE
        EX DE, HL
        CALL rd16               ; HL = BST[b]
        LD DE, V_TMPI
        PUSH HL
        CALL rd8
        POP HL
        LD E, A
        LD D, 0
        ADD HL, DE
        LD DE, O_DCW
        ADD HL, DE
        EX DE, HL
        CALL rd8                ; A = DCW[BST[b]+i]
        CALL emit_byte
.bf_dskip:
        LD DE, V_TMPJ
        CALL rd8
        INC A
        LD DE, V_TMPJ
        CALL wr8
        JR .bf_db
.bf_dnext:
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JP .bf_di
        ; ---- EC part: for i<ECL, for b<NB: emit ECBUF[b*ECL + i]
.bf_ec:
        XOR A
        LD DE, V_TMPI
        CALL wr8                ; i = 0
.bf_ei:
        LD DE, V_TMPI
        CALL rd8
        LD B, A
        LD DE, V_ECL
        CALL rd8
        CP B
        JR Z, .bf_flen
        XOR A
        LD DE, V_TMPJ
        CALL wr8                ; b = 0
.bf_eb:
        LD DE, V_TMPJ
        CALL rd8
        LD B, A
        LD DE, V_NB
        CALL rd8
        CP B
        JR Z, .bf_enext
        ; offset = O_ECBUF + b*ECL + i
        LD DE, V_TMPJ
        CALL rd8
        LD B, A                 ; b (loop count for multiply)
        LD DE, V_ECL
        CALL rd8
        LD C, A                 ; ECL
        LD HL, 0                ; accumulator (rd8 clobbers HL: set it last)
        LD A, B
        OR A
        JR Z, .bf_mul_done
.bf_mul:
        LD E, C
        LD D, 0
        ADD HL, DE
        DJNZ .bf_mul
.bf_mul_done:
        LD DE, V_TMPI
        PUSH HL
        CALL rd8                ; A = i
        POP HL
        LD E, A
        LD D, 0
        ADD HL, DE
        LD DE, O_ECBUF
        ADD HL, DE
        EX DE, HL
        CALL rd8                ; A = ECBUF[b*ECL+i]
        CALL emit_byte
        LD DE, V_TMPJ
        CALL rd8
        INC A
        LD DE, V_TMPJ
        CALL wr8
        JR .bf_eb
.bf_enext:
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JR .bf_ei
.bf_flen:
        LD DE, V_FP
        CALL rd16               ; HL = FP
        PUSH HL
        LD DE, O_FINAL
        CALL ws_ptr             ; HL = &FINAL
        POP DE                  ; DE = FP
        LD A, E
        SUB L
        LD L, A
        LD A, D
        SBC A, H
        LD H, A                 ; HL = FLEN
        LD DE, V_FLEN
        CALL wr16
        RET

; qr_encode: payload (O_PAYLOAD, V_PLEN, version chosen) -> matrix at O_MAT
qr_encode:
        CALL build_block_table
        CALL build_codewords
        CALL gen_poly
        XOR A
        LD DE, V_BLK
        CALL wr8                ; b = 0
        LD HL, 0
        LD DE, V_ECST
        CALL wr16               ; ECST = 0
.qe_loop:
        LD DE, V_BLK
        CALL rd8
        LD B, A
        LD DE, V_NB
        CALL rd8
        CP B
        JR Z, .qe_done
        ; src = ws + O_DCW + BST[b]
        LD DE, V_BLK
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_BST
        ADD HL, DE
        ADD HL, DE
        EX DE, HL
        CALL rd16               ; HL = BST[b]
        LD DE, O_DCW
        ADD HL, DE
        EX DE, HL
        CALL ws_ptr             ; HL = src
        PUSH HL
        ; dst = ws + O_ECBUF + ECST
        LD DE, V_ECST
        CALL rd16
        LD DE, O_ECBUF
        ADD HL, DE
        EX DE, HL
        CALL ws_ptr             ; HL = dst
        EX DE, HL               ; DE = dst
        POP HL                  ; HL = src
        ; len = BLN[b]
        PUSH DE
        PUSH HL
        LD DE, V_BLK
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_BLN
        ADD HL, DE
        EX DE, HL
        CALL rd8                ; A = BLN[b]
        POP HL
        POP DE
        CALL rs_ec
        ; ECST += ECL
        LD DE, V_ECST
        CALL rd16
        LD DE, V_ECL
        PUSH HL
        CALL rd8
        POP HL
        LD E, A
        LD D, 0
        ADD HL, DE
        LD DE, V_ECST
        CALL wr16
        ; b++
        LD DE, V_BLK
        CALL rd8
        INC A
        LD DE, V_BLK
        CALL wr8
        JR .qe_loop
.qe_done:
        CALL build_final
        CALL build_matrix
        RET

; ================= matrix construction =================
; Map access: B = x, C = y, DE = WS offset of map (O_MAT / O_FIL).
; cell_addr -> HL = byte addr, A = bit mask. Preserves B, C.
cell_addr:
        CALL ws_ptr             ; HL = map base
        PUSH HL
        LD H, 0
        LD L, C
        ADD HL, HL
        ADD HL, HL
        ADD HL, HL              ; y*8
        LD A, B
        SRL A
        SRL A
        SRL A                   ; x>>3
        LD E, A
        LD D, 0
        ADD HL, DE
        POP DE
        ADD HL, DE              ; HL = addr
        LD A, B
        AND 7
        LD D, A                 ; D = x&7
        LD A, 0x80
        LD E, A
        LD A, D
        OR A
        LD A, E
        RET Z
.ca_ml:
        SRL A
        DEC D
        JR NZ, .ca_ml
        RET

map_set:
        CALL cell_addr
        OR (HL)
        LD (HL), A
        RET
map_res:
        CALL cell_addr
        CPL
        AND (HL)
        LD (HL), A
        RET
map_get:                        ; -> A = 0 or 1
        CALL cell_addr
        AND (HL)
        RET Z
        LD A, 1
        RET

; set_module: B = x, C = y, A = value(0/1): MAT bit = value, FIL bit = 1
set_module:
        OR A
        JR Z, .sm_r
        PUSH BC
        LD DE, O_MAT
        CALL map_set
        POP BC
        LD DE, O_FIL
        JP map_set
.sm_r:
        PUSH BC
        LD DE, O_MAT
        CALL map_res
        POP BC
        LD DE, O_FIL
        JP map_set

; fil_set: B = x, C = y: FIL bit = 1 only
fil_set:
        LD DE, O_FIL
        JP map_set

clear_maps:
        LD DE, O_MAT
        CALL ws_ptr
        LD (HL), 0
        PUSH HL
        POP DE
        INC DE
        LD BC, 455
        LDIR
        LD DE, O_FIL
        CALL ws_ptr
        LD (HL), 0
        PUSH HL
        POP DE
        INC DE
        LD BC, 455
        LDIR
        RET

; finder: origin in V_FX, V_FY
finder:
        LD A, -1
        LD DE, V_DY
        CALL wr8
.f_dy:
        LD DE, V_DY
        CALL rd8
        CP 8
        RET Z                   ; dy == 8 -> done
        LD A, -1
        LD DE, V_DX
        CALL wr8
.f_dx:
        LD DE, V_DX
        CALL rd8
        CP 8
        JP Z, .f_dy_next
        ; x = FX + DX, skip if x == -1 or x == NN
        LD DE, V_FX
        CALL rd8
        LD B, A
        LD DE, V_DX
        CALL rd8
        ADD A, B
        CP -1
        JR Z, .f_dx_next
        LD B, A
        LD DE, V_NN
        CALL rd8
        CP B
        JR Z, .f_dx_next        ; x == NN -> skip
        ; y = FY + DY, skip if y == -1 or y == NN
        LD DE, V_FY
        CALL rd8
        LD C, A
        LD DE, V_DY
        CALL rd8
        ADD A, C
        CP -1
        JR Z, .f_dx_next
        LD C, A
        LD DE, V_NN
        CALL rd8
        CP C
        JR Z, .f_dx_next
        ; black condition: DX in D, DY in E (signed bytes)
        LD DE, V_DX
        CALL rd8
        PUSH AF                 ; dx via stack (LD DE would kill D)
        LD DE, V_DY
        CALL rd8
        LD E, A
        POP AF
        LD D, A
        XOR A                   ; black = 0
        ; (0<=dx<=6) and (dy==0 or dy==6)
        LD A, D
        CP 7
        JR NC, .f_c2            ; dx out of 0..6 (incl. -1)
        LD A, E
        OR A
        JR Z, .f_black
        CP 6
        JR Z, .f_black
.f_c2:
        LD A, E
        CP 7
        JR NC, .f_c3
        LD A, D
        OR A
        JR Z, .f_black
        CP 6
        JR Z, .f_black
.f_c3:
        LD A, D
        CP 2
        JR C, .f_white
        CP 5
        JR NC, .f_white
        LD A, E
        CP 2
        JR C, .f_white
        CP 5
        JR NC, .f_white
.f_black:
        LD A, 1
        JR .f_set
.f_white:
        XOR A
.f_set:
        CALL set_module         ; B = x, C = y already
.f_dx_next:
        LD DE, V_DX
        CALL rd8
        INC A
        LD DE, V_DX
        CALL wr8
        JP .f_dx
.f_dy_next:
        LD DE, V_DY
        CALL rd8
        INC A
        LD DE, V_DY
        CALL wr8
        JP .f_dy

; alignment: center in V_FX, V_FY; dx, dy in -2..2
alignment:
        LD A, -2
        LD DE, V_DY
        CALL wr8
.a_dy:
        LD DE, V_DY
        CALL rd8
        CP 3
        RET Z                   ; dy == 3 -> done
        LD A, -2
        LD DE, V_DX
        CALL wr8
.a_dx:
        LD DE, V_DX
        CALL rd8
        CP 3
        JR Z, .a_dy_next
        ; x = FX + DX -> B, y = FY + DY -> C
        LD DE, V_FX
        CALL rd8
        LD B, A
        LD DE, V_DX
        CALL rd8
        ADD A, B
        LD B, A
        LD DE, V_FY
        CALL rd8
        LD C, A
        LD DE, V_DY
        CALL rd8
        ADD A, C
        LD C, A
        ; black = (max(|dx|,|dy|) != 1)
        LD DE, V_DX
        CALL rd8
        CALL abs8
        LD DE, V_TMPC
        CALL wr8                ; stash |dx| (LD DE would kill a D-held copy)
        LD DE, V_DY
        CALL rd8
        CALL abs8               ; A = |dy|
        PUSH AF
        LD DE, V_TMPC
        CALL rd8                ; A = |dx|
        LD D, A
        POP AF                  ; A = |dy|
        CP D
        JR NC, .a_max
        LD A, D
.a_max:                         ; A = max(|dx|,|dy|)
        CP 1
        JR Z, .a_white
        LD A, 1
        JR .a_set
.a_white:
        XOR A
.a_set:
        CALL set_module
        LD DE, V_DX
        CALL rd8
        INC A
        LD DE, V_DX
        CALL wr8
        JP .a_dx
.a_dy_next:
        LD DE, V_DY
        CALL rd8
        INC A
        LD DE, V_DY
        CALL wr8
        JP .a_dy

abs8:                           ; A = signed byte -> A = |A|
        OR A
        RET P
        NEG
        RET

; reserve_format: mark FIL cells occupied by format information
reserve_format:
        XOR A
        LD DE, V_TMPI
        CALL wr8
.rf_1:                          ; i in 0..5: FIL(8,i), FIL(i,8)
        LD DE, V_TMPI
        CALL rd8
        CP 6
        JR Z, .rf_2
        LD C, A
        LD B, 8
        PUSH BC
        CALL fil_set
        POP BC
        LD B, C
        LD C, 8
        CALL fil_set
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JR .rf_1
.rf_2:                          ; (8,7), (8,8), (7,8)
        LD B, 8
        LD C, 7
        CALL fil_set
        LD B, 8
        LD C, 8
        CALL fil_set
        LD B, 7
        LD C, 8
        CALL fil_set
        XOR A
        LD DE, V_TMPI
        CALL wr8
.rf_3:                          ; i in 0..7: FIL(NN-8+i, 8)
        LD DE, V_TMPI
        CALL rd8
        CP 8
        JR Z, .rf_4
        LD B, A
        LD DE, V_NN
        CALL rd8
        SUB 8
        ADD A, B
        LD B, A
        LD C, 8
        CALL fil_set
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JR .rf_3
.rf_4:
        XOR A
        LD DE, V_TMPI
        CALL wr8
.rf_5:                          ; i in 0..6: FIL(8, NN-7+i)
        LD DE, V_TMPI
        CALL rd8
        CP 7
        RET Z
        LD C, A
        LD DE, V_NN
        CALL rd8
        SUB 7
        ADD A, C
        LD C, A
        LD B, 8
        CALL fil_set
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JR .rf_5

; version_info: place 18 version bits (VER >= 7), VINFB = 3 bytes LE
version_info:
        XOR A
        LD DE, V_I3
        CALL wr8
        LD DE, V_IDIV
        CALL wr8
        LD DE, V_TMPI
        CALL wr8                ; i = 0
.vi_loop:
        LD DE, V_TMPI
        CALL rd8
        CP 18
        RET Z
        ; bit = VINFB[0] & 1 -> V_TMPC
        LD DE, V_VINFB
        CALL rd8
        AND 1
        LD DE, V_TMPC
        CALL wr8
        ; shift VINFB 24-bit right by 1
        LD DE, V_VINFB
        CALL ws_ptr
        INC HL
        INC HL                  ; &VINFB+2
        LD A, (HL)
        SRL A
        LD (HL), A
        DEC HL
        LD A, (HL)
        RR A
        LD (HL), A
        DEC HL
        LD A, (HL)
        RR A
        LD (HL), A
        ; pos1: x = NN-11+i3, y = idiv
        LD DE, V_NN
        CALL rd8
        SUB 11
        LD B, A
        LD DE, V_I3
        CALL rd8
        ADD A, B
        LD B, A
        LD DE, V_IDIV
        CALL rd8
        LD C, A
        LD DE, V_TMPC
        CALL rd8
        CALL set_module
        ; pos2: x = idiv, y = NN-11+i3
        LD DE, V_IDIV
        CALL rd8
        LD B, A
        LD DE, V_NN
        CALL rd8
        SUB 11
        LD C, A
        LD DE, V_I3
        CALL rd8
        ADD A, C
        LD C, A
        LD DE, V_TMPC
        CALL rd8
        CALL set_module
        ; i3++ (wrap -> idiv++)
        LD DE, V_I3
        CALL rd8
        INC A
        CP 3
        JR NZ, .vi_nw
        XOR A
        PUSH AF
        LD DE, V_IDIV
        CALL rd8
        INC A
        LD DE, V_IDIV
        CALL wr8
        POP AF
.vi_nw:
        LD DE, V_I3
        CALL wr8
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JP .vi_loop

; format_bits: place 0x77C4 (L, mask 0), LSB first, both copies
format_bits:
        LD HL, 0x77C4
        LD DE, V_FMT
        CALL wr16
        XOR A
        LD DE, V_TMPI
        CALL wr8                ; i = 0
.fb_loop:
        LD DE, V_TMPI
        CALL rd8
        CP 15
        RET Z
        ; bit = FMT & 1 -> V_TMPC ; FMT >>= 1
        LD DE, V_FMT
        CALL rd16
        LD A, L
        AND 1
        LD DE, V_TMPC
        CALL wr8
        LD DE, V_FMT
        CALL rd16
        SRL H
        RR L
        LD DE, V_FMT
        CALL wr16
        ; copy 1 position
        LD DE, V_TMPI
        CALL rd8                ; A = i
        CP 6
        JR C, .fb_c1
        JR Z, .fb_c2            ; i == 6 -> (8, 7)
        CP 7
        JR Z, .fb_c3            ; i == 7 -> (8, 8)
        CP 8
        JR Z, .fb_c4            ; i == 8 -> (7, 8)
        ; i >= 9: (14-i, 8)
        LD B, A
        LD A, 14
        SUB B
        LD B, A
        LD C, 8
        JR .fb_set1
.fb_c1:                         ; (8, i)
        LD C, A
        LD B, 8
        JR .fb_set1
.fb_c2:                         ; (8, 7)
        LD B, 8
        LD C, 7
        JR .fb_set1
.fb_c3:                         ; (8, 8)
        LD B, 8
        LD C, 8
        JR .fb_set1
.fb_c4:                         ; (7, 8)
        LD B, 7
        LD C, 8
.fb_set1:
        LD DE, V_TMPC
        CALL rd8
        CALL set_module
        ; copy 2 position
        LD DE, V_TMPI
        CALL rd8                ; A = i
        CP 8
        JR NC, .fb_c2b
        ; i <= 7: (NN-1-i, 8)
        LD B, A
        LD DE, V_NN
        CALL rd8
        DEC A
        SUB B
        LD B, A
        LD C, 8
        JR .fb_set2
.fb_c2b:                        ; i >= 8: (8, NN-15+i)
        LD C, A
        LD DE, V_NN
        CALL rd8
        SUB 15
        ADD A, C
        LD C, A
        LD B, 8
.fb_set2:
        LD DE, V_TMPC
        CALL rd8
        CALL set_module
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JP .fb_loop

; place_data: zigzag placement of FINAL bit stream with mask 0
place_data:
        LD DE, O_FINAL
        CALL ws_ptr
        LD DE, V_BP
        CALL wr16               ; BP = &FINAL
        LD DE, O_FINAL
        CALL rd8
        LD DE, V_CURB
        CALL wr8                ; CURB = FINAL[0]
        LD A, 0x80
        LD DE, V_BM
        CALL wr8
        LD DE, V_NN
        CALL rd8
        DEC A
        LD DE, V_COL
        CALL wr8                ; COL = NN-1
        LD A, 1
        LD DE, V_DIR
        CALL wr8                ; DIR = 1 (up)
.pd_col:
        LD DE, V_COL
        CALL rd8
        CP 6
        JR NZ, .pd_c1
        DEC A
        LD DE, V_COL
        CALL wr8                ; COL 6 -> 5
.pd_c1:
        LD DE, V_DIR
        CALL rd8
        OR A
        JR Z, .pd_down
        LD DE, V_NN
        CALL rd8
        DEC A
        JR .pd_rowset
.pd_down:
        XOR A
.pd_rowset:
        LD DE, V_ROW
        CALL wr8
.pd_row:
        LD DE, V_COL
        CALL rd8
        LD DE, V_CC
        CALL wr8                ; CC = COL
.pd_cc:
        LD DE, V_CC
        CALL rd8
        LD B, A
        LD DE, V_ROW
        CALL rd8
        LD C, A
        LD DE, O_FIL
        CALL map_get
        OR A
        JP NZ, .pd_ccnext       ; already filled -> skip
        ; bit = (CURB & BM) != 0 -> V_TMPC
        LD DE, V_CURB
        CALL rd8
        LD B, A
        LD DE, V_BM
        CALL rd8
        AND B
        LD A, 0
        JR Z, .pd_b0
        LD A, 1
.pd_b0:
        LD DE, V_TMPC
        CALL wr8
        ; mask 0: flip if (ROW + CC) even
        LD DE, V_ROW
        CALL rd8
        LD B, A
        LD DE, V_CC
        CALL rd8
        ADD A, B
        AND 1
        JR NZ, .pd_noflip
        LD DE, V_TMPC
        CALL rd8
        XOR 1
        LD DE, V_TMPC
        CALL wr8
.pd_noflip:
        LD DE, V_CC
        CALL rd8
        LD B, A
        LD DE, V_ROW
        CALL rd8
        LD C, A
        LD DE, V_TMPC
        CALL rd8
        CALL set_module
        ; advance stream: BM >>= 1; on wrap load next byte
        LD DE, V_BM
        CALL rd8
        SRL A
        LD DE, V_BM
        CALL wr8
        OR A
        JR NZ, .pd_ccnext
        LD A, 0x80
        LD DE, V_BM
        CALL wr8
        LD DE, V_BP
        CALL rd16
        INC HL
        LD DE, V_BP
        CALL wr16               ; BP++
        ; CURB = *BP if BP < &FINAL + FLEN else 0
        LD DE, V_BP
        CALL rd16
        PUSH HL                 ; BP
        LD DE, O_FINAL
        CALL ws_ptr
        PUSH HL                 ; &FINAL
        LD DE, V_FLEN
        CALL rd16               ; HL = FLEN
        POP DE                  ; &FINAL
        ADD HL, DE              ; HL = end
        POP DE                  ; DE = BP
        OR A
        SBC HL, DE
        JR Z, .pd_curb0
        LD H, D
        LD L, E
        LD A, (HL)
        JR .pd_curbset
.pd_curb0:
        XOR A
.pd_curbset:
        LD DE, V_CURB
        CALL wr8
.pd_ccnext:
        ; CC: COL -> COL-1 -> row done
        LD DE, V_CC
        CALL rd8
        LD B, A
        LD DE, V_COL
        CALL rd8
        DEC A
        CP B
        JR Z, .pd_rownext       ; CC == COL-1 -> done
        LD A, B
        DEC A
        LD DE, V_CC
        CALL wr8
        JP .pd_cc
.pd_rownext:
        LD DE, V_DIR
        CALL rd8
        OR A
        JR Z, .pd_rdown
        LD DE, V_ROW
        CALL rd8
        DEC A
        LD DE, V_ROW
        CALL wr8
        CP -1
        JP NZ, .pd_row
        JR .pd_colnext
.pd_rdown:
        LD DE, V_ROW
        CALL rd8
        INC A
        LD DE, V_ROW
        CALL wr8
        LD B, A
        LD DE, V_NN
        CALL rd8
        CP B
        JP NZ, .pd_row
.pd_colnext:
        LD DE, V_COL
        CALL rd8
        DEC A
        DEC A
        LD DE, V_COL
        CALL wr8
        OR A
        RET Z                   ; COL == 0 -> all done
        CP -1
        RET Z                   ; COL == -1 -> all done
        LD DE, V_DIR
        CALL rd8
        XOR 1
        LD DE, V_DIR
        CALL wr8
        JP .pd_col

; build_matrix: assemble the full module matrix at O_MAT
build_matrix:
        ; load alignment centers, remainder bits, version info from record
        ; record layout: +0 total(2) +2 ec +3 g1len +4 g1cnt +5 g2len +6 g2cnt
        ;                +7 al1 +8 al2 +9 al3 +10 rem +11 capacity(2) +13 verinfo(3)
        LD DE, V_VER
        CALL rd8
        CALL vrec_ptr           ; HL = record
        PUSH HL
        LD DE, 7
        ADD HL, DE
        LD A, (HL)
        LD DE, V_AL1
        CALL wr8
        POP HL
        PUSH HL
        LD DE, 8
        ADD HL, DE
        LD A, (HL)
        LD DE, V_AL2
        CALL wr8
        POP HL
        PUSH HL
        LD DE, 9
        ADD HL, DE
        LD A, (HL)
        LD DE, V_AL3
        CALL wr8
        POP HL
        PUSH HL
        LD DE, 10
        ADD HL, DE
        LD A, (HL)
        LD DE, V_REM
        CALL wr8
        POP HL
        LD DE, 13
        ADD HL, DE              ; &verinfo[0]
        LD A, (HL)
        LD DE, V_VINFB
        PUSH HL
        CALL wr8                ; (wr8 clobbers HL: keep record ptr stacked)
        POP HL
        INC HL
        LD A, (HL)
        LD DE, V_VINFB + 1
        PUSH HL
        CALL wr8
        POP HL
        INC HL
        LD A, (HL)
        LD DE, V_VINFB + 2
        CALL wr8
        ; ALN = number of nonzero centers
        XOR A
        LD DE, V_ALN
        CALL wr8
        LD DE, V_AL1
        CALL rd8
        OR A
        JR Z, .bm_al2
        LD DE, V_ALN
        CALL rd8
        INC A
        LD DE, V_ALN
        CALL wr8
.bm_al2:
        LD DE, V_AL2
        CALL rd8
        OR A
        JR Z, .bm_al3
        LD DE, V_ALN
        CALL rd8
        INC A
        LD DE, V_ALN
        CALL wr8
.bm_al3:
        LD DE, V_AL3
        CALL rd8
        OR A
        JR Z, .bm_maps
        LD DE, V_ALN
        CALL rd8
        INC A
        LD DE, V_ALN
        CALL wr8
.bm_maps:
        CALL clear_maps
        ; timing: i in 8..NN-9
        LD A, 8
        LD DE, V_TMPI
        CALL wr8
.bm_tim:
        LD DE, V_NN
        CALL rd8
        SUB 8
        LD B, A                 ; NN-8
        LD DE, V_TMPI
        CALL rd8
        CP B
        JR NC, .bm_find         ; i >= NN-8 -> done
        LD B, A                 ; i
        LD C, 6
        AND 1
        XOR 1
        CALL set_module         ; (i, 6)
        LD A, B
        LD C, A
        LD B, 6
        AND 1
        XOR 1
        CALL set_module         ; (6, i)
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JR .bm_tim
.bm_find:
        XOR A
        LD DE, V_FX
        CALL wr8
        LD DE, V_FY
        CALL wr8
        CALL finder             ; (0, 0)
        LD DE, V_NN
        CALL rd8
        SUB 7
        LD DE, V_FX
        CALL wr8
        XOR A
        LD DE, V_FY
        CALL wr8
        CALL finder             ; (NN-7, 0)
        XOR A
        LD DE, V_FX
        CALL wr8
        LD DE, V_NN
        CALL rd8
        SUB 7
        LD DE, V_FY
        CALL wr8
        CALL finder             ; (0, NN-7)
        ; alignment patterns
        LD DE, V_ALN
        CALL rd8
        OR A
        JP Z, .bm_dark
        XOR A
        LD DE, V_TMPI
        CALL wr8                ; i = 0
.bm_ai:
        LD DE, V_TMPI
        CALL rd8
        LD B, A
        LD DE, V_ALN
        CALL rd8
        CP B
        JP Z, .bm_dark          ; i == ALN -> done
        XOR A
        LD DE, V_BLK
        CALL wr8                ; j = 0
.bm_aj:
        LD DE, V_BLK
        CALL rd8
        LD B, A
        LD DE, V_ALN
        CALL rd8
        CP B
        JP Z, .bm_anext         ; j == ALN -> next i
        ; skip corner pairs: (i==0&&j==0), (i==ALN-1&&j==0), (i==0&&j==ALN-1)
        LD DE, V_TMPI
        CALL rd8
        OR A
        JR NZ, .bm_sk2
        LD DE, V_BLK
        CALL rd8
        OR A
        JR Z, .bm_askip         ; (0,0)
.bm_sk2:
        LD DE, V_BLK
        CALL rd8
        OR A
        JR NZ, .bm_sk3
        LD DE, V_TMPI
        CALL rd8
        LD B, A
        LD DE, V_ALN
        CALL rd8
        DEC A
        CP B
        JR Z, .bm_askip         ; (last, 0)
.bm_sk3:
        LD DE, V_TMPI
        CALL rd8
        OR A
        JR NZ, .bm_arun
        LD DE, V_BLK
        CALL rd8
        LD B, A
        LD DE, V_ALN
        CALL rd8
        DEC A
        CP B
        JR Z, .bm_askip         ; (0, last)
.bm_arun:
        ; FX = center(i), FY = center(j)
        LD DE, V_TMPI
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_AL1
        ADD HL, DE
        EX DE, HL
        CALL rd8
        LD DE, V_FX
        CALL wr8
        LD DE, V_BLK
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_AL1
        ADD HL, DE
        EX DE, HL
        CALL rd8
        LD DE, V_FY
        CALL wr8
        CALL alignment
.bm_askip:
        LD DE, V_BLK
        CALL rd8
        INC A
        LD DE, V_BLK
        CALL wr8
        JP .bm_aj
.bm_anext:
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JP .bm_ai
.bm_dark:
        ; dark module (8, NN-8) = 1
        LD DE, V_NN
        CALL rd8
        SUB 8
        LD C, A
        LD B, 8
        LD A, 1
        CALL set_module
        CALL reserve_format
        LD DE, V_VER
        CALL rd8
        CP 7
        JR C, .bm_nov
        CALL version_info
.bm_nov:
        CALL place_data
        CALL format_bits
        RET

; ================= SCREEN 2 rendering =================
; pat_off: A = y (0..191) -> HL = (y>>3)*256 + (y&7)
pat_off:
        PUSH AF
        AND 7
        LD L, A
        POP AF
        SRL A
        SRL A
        SRL A
        LD H, A
        RET

screen_save:
        LD A, (SCRMOD)
        LD DE, V_SVSCR
        CALL wr8
        LD A, (FORCLR)
        LD DE, V_SVFOR
        CALL wr8
        LD A, (BAKCLR)
        LD DE, V_SVBAK
        CALL wr8
        LD A, (BDRCLR)
        LD DE, V_SVBDR
        CALL wr8
        RET

screen_qr:
        LD A, 15
        LD (FORCLR), A
        LD A, 1
        LD (BAKCLR), A
        LD (BDRCLR), A
        CALL CHGCLR
        LD A, 2
        CALL CHGMOD
        RET

screen_restore:
        LD DE, V_SVFOR
        CALL rd8
        LD (FORCLR), A
        LD DE, V_SVBAK
        CALL rd8
        LD (BAKCLR), A
        LD DE, V_SVBDR
        CALL rd8
        LD (BDRCLR), A
        CALL CHGCLR
        LD DE, V_SVSCR
        CALL rd8
        CALL CHGMOD
        RET

; wait_key: wait for a key while a sheet is displayed.
; Returns: carry clear, A=0 -> a normal key was pressed (advance)
;          carry set,   A=1 -> abort quietly: Ctrl+STOP, no ON STOP
;                              trap. The INTFLG latch is left set (see
;                              .wk_stop), so when the CALL statement
;                              returns, BASIC itself performs the
;                              Break at the next statement boundary,
;                              exactly as for Ctrl+STOP during any
;                              native statement (cleanup as on
;                              completion)
;          carry set,   A=2 -> abort quietly: Ctrl+STOP with the ON
;                              STOP trap enabled; the trap entry has
;                              been marked as occurred and BASIC
;                              performs the GOSUB when the CALL
;                              statement returns (native behaviour)
;          carry set,   A=3 -> abort quietly: ESC key; the display ends
;                              and the CALL statement returns normally
;                              (cleanup as on completion, no Break)
wait_key:
        LD HL, (GETPNT)
        LD (PUTPNT), HL         ; flush keyboard buffer
.wk_loop:
        CALL BREAKX             ; Ctrl+STOP held right now? (BIOS entry,
                                ;   the same on every MSX generation)
        JR C, .wk_stop
        LD A, (EVTFLG)          ; latched Ctrl+STOP event (e.g. pressed
        CP 3                    ;   during QR generation, since released)
        JR Z, .wk_stop
        CALL CHSNS
        JR Z, .wk_loop          ; no key yet
        CALL CHGET
        CP 0x1B                 ; ESC?
        JR Z, .wk_esc
        XOR A                   ; normal key: A=0, carry clear
        RET
.wk_esc:
        LD A, 3                 ; ESC: end the display, return normally
        SCF
        RET
.wk_stop:
        ; ON STOP trap enabled? (bit 0 of the trap entry, the same
        ; test the interpreter itself makes)
        LD A, (STPTRP)
        RRCA
        JR C, .wk_trap          ; enabled -> mark the trap (A=2)
        ; No trap: (re)arm the INTFLG latch and return quietly. The
        ; interpreter checks INTFLG at every statement boundary; when
        ; this CALL statement returns, it sees the latch and performs
        ; the break itself - printing "Break in <line>" (just "Break"
        ; in direct mode) - and clears the latch. Detection (BIOS
        ; BREAKX and the INTFLG latch) and handling (the interpreter's
        ; own check) are both generation-independent MSX mechanisms,
        ; so no BASIC-version-specific ROM address is involved.
        ; Writing 3 here also covers the case where BREAKX saw the
        ; keys held before the keyboard interrupt latched the event.
        LD A, 3
        LD (EVTFLG), A
        LD A, 1
        SCF
        RET
.wk_trap:
        ; Trap enabled: mark the STOP trap entry as occurred, exactly
        ; as the interpreter's own trap-mark code does (it is part of
        ; the shared interpreter core and works on the same fixed
        ; system variables on every generation): set bit 2 of the
        ; entry, and if the entry thereby becomes "enabled + occurred,
        ; not held" (value 5), bump the pending-trap counter. Then
        ; consume the INTFLG latch, so the interpreter's own latch
        ; check cannot also break the program (BASIC 1.0 does not
        ; convert a latched Ctrl+STOP into the trap on the extended-
        ; statement return path - it breaks instead). On return, the
        ; interpreter's trap scan sees the pending trap and performs
        ; the ON STOP GOSUB.
        DI
        LD A, (STPTRP)
        AND 1
        JR Z, .wk_trap_done     ; (paranoia: bit 0 re-tested)
        LD A, (STPTRP)
        OR 4                    ; occurred
        LD HL, STPTRP
        CP (HL)
        JR Z, .wk_trap_done     ; already marked
        LD (HL), A
        XOR 5
        JR NZ, .wk_trap_done
        LD A, (TRPCNT)
        INC A
        LD (TRPCNT), A
.wk_trap_done:
        XOR A
        LD (EVTFLG), A          ; consume the latch
        EI
        LD A, 2
        SCF
        RET

; dec16: HL = value, IX = dest -> append decimal (no leading zeros), IX advanced
dec16:
        LD DE, V_DQ
        CALL wr16
        XOR A
        LD DE, V_DN
        CALL wr8
.d16_next:
        LD DE, V_DQ
        CALL rd16               ; HL = cur
        LD A, H
        OR A
        JR NZ, .d16_nl
        LD A, L
        CP 10
        JR NC, .d16_nl
        LD A, 1
        JR .d16_sf
.d16_nl:
        XOR A
.d16_sf:
        LD DE, V_TMPC
        CALL wr8                ; last-digit flag (clobbers HL!)
        LD DE, V_DQ
        CALL rd16               ; HL = cur (reload after wr8)
        LD BC, 0
.d16_div:
        LD A, H
        OR A
        JR NZ, .d16_sub
        LD A, L
        CP 10
        JR C, .d16_rem
.d16_sub:
        LD A, L
        SUB 10
        LD L, A
        JR NC, .d16_nc
        DEC H
.d16_nc:
        INC BC
        JR .d16_div
.d16_rem:                       ; L = remainder, BC = quotient
        LD A, L
        PUSH AF
        PUSH BC
        LD DE, V_DN
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_DEC
        ADD HL, DE
        EX DE, HL
        POP BC
        POP AF
        CALL wr8                ; V_DEC[DN] = digit
        LD H, B
        LD L, C
        LD DE, V_DQ
        CALL wr16               ; V_DQ = quotient
        LD DE, V_DN
        CALL rd8
        INC A
        LD DE, V_DN
        CALL wr8
        LD DE, V_TMPC
        CALL rd8
        OR A
        JR Z, .d16_next
        ; emit digits reversed
        LD DE, V_DN
        CALL rd8
        LD B, A                 ; count
.d16_cp:
        DEC B
        LD E, B
        LD D, 0
        LD HL, V_DEC
        ADD HL, DE
        EX DE, HL
        PUSH BC
        CALL rd8
        ADD A, '0'
        LD (IX+0), A
        INC IX
        POP BC
        LD A, B
        OR A
        JR NZ, .d16_cp
        RET

str_sheet:      DB "SHEET ", 0
str_slash:      DB "/", 0
str_v:          DB " V", 0

; Built-in mini font for the sheet label (MSX glyphs; CGTABL is 0 on MSX2J boot)
FONT_CODES:
        DB 32,47,48,49,50,51,52,53,54,55,56,57,69,72,83,84,86
FONT_DATA:
        DB 0,0,0,0,0,0,0,0   ; ' '
        DB 0,0,8,16,32,64,128,0   ; '/'
        DB 112,136,152,168,200,136,112,0   ; '0'
        DB 32,96,160,32,32,32,248,0   ; '1'
        DB 112,136,8,16,96,128,248,0   ; '2'
        DB 112,136,8,48,8,136,112,0   ; '3'
        DB 16,48,80,144,248,16,16,0   ; '4'
        DB 248,128,224,16,8,16,224,0   ; '5'
        DB 48,64,128,240,136,136,112,0   ; '6'
        DB 248,136,16,32,32,32,32,0   ; '7'
        DB 112,136,136,112,136,136,112,0   ; '8'
        DB 112,136,136,120,8,16,96,0   ; '9'
        DB 248,128,128,240,128,128,248,0   ; 'E'
        DB 136,136,136,248,136,136,136,0   ; 'H'
        DB 112,136,128,112,8,136,112,0   ; 'S'
        DB 248,32,32,32,32,32,32,0   ; 'T'
        DB 136,136,136,136,80,80,32,0   ; 'V'

; lbl_str: HL = ROM string -> copy to (IX), IX advanced
lbl_str:
        LD A, (HL)
        OR A
        RET Z
        LD (IX+0), A
        INC HL
        INC IX
        JR lbl_str

; build_label: "SHEET k/n Vv" into V_LBL; length -> V_LN
build_label:
        LD DE, V_LBL
        CALL ws_ptr
        PUSH HL
        POP IX
        LD HL, str_sheet
        CALL lbl_str
        LD DE, V_SHEET
        CALL rd16
        CALL dec16
        LD HL, str_slash
        CALL lbl_str
        LD DE, V_TOTSH
        CALL rd16
        CALL dec16
        LD HL, str_v
        CALL lbl_str
        LD DE, V_VER
        CALL rd8
        LD L, A
        LD H, 0
        CALL dec16
        ; length = IX - &LBL
        LD DE, V_LBL
        CALL ws_ptr             ; HL = &LBL
        EX DE, HL               ; DE = &LBL
        PUSH IX
        POP HL                  ; HL = end
        OR A
        SBC HL, DE
        LD A, L
        LD DE, V_LN
        CALL wr8
        RET

; render_label: draw V_LBL text under the box using the built-in font
render_label:
        CALL build_label
        ; gy = OY + BPX + 6, clamped to 184
        LD DE, V_OY
        CALL rd8
        LD B, A
        LD DE, V_BPX
        CALL rd8
        ADD A, B
        ADD A, 6
        CP 185
        JR C, .rl_gy
        LD A, 184
.rl_gy:
        LD DE, V_RY
        CALL wr8                 ; V_RY = gy
        ; for k in 0..len-1
        XOR A
        LD DE, V_TMPI
        CALL wr8
.rl_k:
        LD DE, V_TMPI
        CALL rd8
        LD B, A                 ; k
        LD DE, V_LN
        CALL rd8
        CP B
        RET Z                   ; k == len -> done
        ; char = LBL[k]
        LD E, B
        LD D, 0
        LD HL, V_LBL
        ADD HL, DE
        EX DE, HL
        CALL rd8                ; A = char code
        ; glyph ptr from built-in mini font
        LD C, A                 ; C = char code
        LD HL, FONT_CODES
        LD B, 0
.rl_fs:
        LD A, (HL)
        CP C
        JR Z, .rl_found
        INC HL
        INC B
        LD A, B
        CP 17
        JR NZ, .rl_fs
        LD B, 0                 ; unknown -> space
.rl_found:
        LD L, B
        LD H, 0
        ADD HL, HL
        ADD HL, HL
        ADD HL, HL
        LD DE, FONT_DATA
        ADD HL, DE
        LD DE, V_GP
        CALL wr16               ; V_GP = glyph ptr
        ; for r in 0..7: WRTVRM(pat_off(gy+r) + (OX/8 + k)*8, glyph[r])
        XOR A
        LD DE, V_RS
        CALL wr8
.rl_r:
        LD DE, V_RS
        CALL rd8
        CP 8
        JR Z, .rl_knext
        LD B, A                 ; r
        LD DE, V_RY
        CALL rd8
        ADD A, B                ; gy + r
        CALL pat_off            ; HL = pattern offset
        PUSH HL
        LD DE, V_OX
        CALL rd8
        SRL A
        SRL A
        SRL A                   ; OX/8
        LD B, A
        LD DE, V_TMPI
        CALL rd8                ; k
        ADD A, B
        ADD A, A
        ADD A, A
        ADD A, A                ; (OX/8 + k)*8
        LD E, A
        LD D, 0
        POP HL
        ADD HL, DE              ; HL = VRAM addr
        PUSH HL
        LD DE, V_GP
        CALL rd16               ; HL = glyph ptr
        LD DE, V_RS
        PUSH HL
        CALL rd8                ; A = r
        POP HL
        LD E, A
        LD D, 0
        ADD HL, DE
        LD A, (HL)              ; glyph byte
        POP HL                  ; VRAM addr
        CALL WRTVRM
        LD DE, V_RS
        CALL rd8
        INC A
        LD DE, V_RS
        CALL wr8
        JR .rl_r
.rl_knext:
        LD DE, V_TMPI
        CALL rd8
        INC A
        LD DE, V_TMPI
        CALL wr8
        JP .rl_k

; line_flush_byte: store V_LB at V_LINE[V_LP]; LP++; LB=0; LN=0
line_flush_byte:
        LD DE, V_LB
        CALL rd8
        PUSH AF
        LD DE, V_LP
        CALL rd8
        LD E, A
        LD D, 0
        LD HL, V_LINE
        ADD HL, DE
        EX DE, HL
        POP AF
        CALL wr8
        LD DE, V_LP
        CALL rd8
        INC A
        LD DE, V_LP
        CALL wr8
        XOR A
        LD DE, V_LB
        CALL wr8
        LD DE, V_LN
        CALL wr8
        RET

; render: draw the QR matrix (O_MAT, V_NN) centered on SCREEN 2 + label
render:
        ; SC = 192 / (NN+8)
        LD DE, V_NN
        CALL rd8
        ADD A, 8
        LD B, A
        LD A, 192
        LD C, 0
.r_sc:
        SUB B
        JR C, .r_scd
        INC C
        JR .r_sc
.r_scd:
        LD A, C
        LD DE, V_SC
        CALL wr8
        ; BPX = SC * (NN+8)
        LD DE, V_NN
        CALL rd8
        ADD A, 8
        LD B, A
        LD DE, V_SC
        CALL rd8
        LD C, A
        XOR A
.r_bp:
        ADD A, C
        DJNZ .r_bp
        LD DE, V_BPX
        CALL wr8
        ; BOXW = ((BPX+7)>>3)<<3
        ADD A, 7
        SRL A
        SRL A
        SRL A
        SLA A
        SLA A
        SLA A
        LD DE, V_BOXW
        CALL wr8
        ; OX = (256 - BOXW)/2
        NEG
        SRL A
        LD DE, V_OX
        CALL wr8
        ; OY = (192 - BPX)/2
        LD DE, V_BPX
        CALL rd8
        LD B, A
        LD A, 192
        SUB B
        SRL A
        LD DE, V_OY
        CALL wr8
        ; clear pattern (0) and color (0xF1)
        LD BC, 6144
        LD HL, 0
        XOR A
        CALL FILVRM
        LD BC, 6144
        LD HL, 0x2000
        LD A, 0xF1
        CALL FILVRM
        ; ---- box color tiles
        LD DE, V_OY
        CALL rd8
        LD DE, V_RY
        CALL wr8
.r_cy:
        LD DE, V_RY
        CALL rd8
        LD B, A
        LD DE, V_OY
        CALL rd8
        LD C, A
        LD DE, V_BPX
        CALL rd8
        ADD A, C                ; OY + BPX
        CP B
        JR Z, .r_pat
        LD A, B
        CALL pat_off
        LD DE, 0x2000
        ADD HL, DE
        PUSH HL
        LD DE, V_OX
        CALL rd8
        SRL A
        SRL A
        SRL A
        ADD A, A
        ADD A, A
        ADD A, A                ; (OX/8)*8
        LD E, A
        LD D, 0
        POP HL
        ADD HL, DE
        LD DE, V_GA
        CALL wr16               ; V_GA = color line base
        XOR A
        LD DE, V_TMPJ
        CALL wr8
.r_ctx:
        LD DE, V_TMPJ
        CALL rd8
        LD B, A
        LD DE, V_BOXW
        CALL rd8
        SRL A
        SRL A
        SRL A                   ; BOXW/8
        CP B
        JR Z, .r_cynext
        LD A, B
        ADD A, A
        ADD A, A
        ADD A, A                ; txrel*8
        LD E, A
        LD D, 0
        PUSH DE
        LD DE, V_GA
        CALL rd16
        POP DE
        ADD HL, DE
        LD A, 0x1F
        CALL WRTVRM
        LD DE, V_TMPJ
        CALL rd8
        INC A
        LD DE, V_TMPJ
        CALL wr8
        JR .r_ctx
.r_cynext:
        LD DE, V_RY
        CALL rd8
        INC A
        LD DE, V_RY
        CALL wr8
        JP .r_cy
        ; ---- box pattern
.r_pat:
        XOR A
        LD DE, V_RMY
        CALL wr8
.r_my:
        LD DE, V_RMY
        CALL rd8
        LD B, A
        LD DE, V_NN
        CALL rd8
        ADD A, 8
        CP B
        JP Z, .r_lab            ; my8 == NN+8 -> done
        XOR A
        LD DE, V_RS
        CALL wr8
.r_s:
        LD DE, V_RS
        CALL rd8
        LD B, A
        LD DE, V_SC
        CALL rd8
        CP B
        JP Z, .r_mynext
        ; y = OY + my8*SC + s
        LD DE, V_RMY
        CALL rd8
        LD B, A
        LD DE, V_SC
        CALL rd8
        LD C, A
        LD A, B
        OR A
        JR Z, .r_yp             ; my8 == 0 -> product 0 (A already 0)
        XOR A                   ; accumulator (was polluted by the test load)
.r_yl:
        ADD A, C
        DJNZ .r_yl
.r_yp:
        LD DE, V_OY
        PUSH AF
        CALL rd8
        LD B, A
        POP AF
        ADD A, B
        LD DE, V_RS
        PUSH AF
        CALL rd8
        LD B, A
        POP AF
        ADD A, B
        LD DE, V_RY
        CALL wr8                ; V_RY = y
        ; build one pattern line
        XOR A
        LD DE, V_LP
        CALL wr8
        LD DE, V_LB
        CALL wr8
        LD DE, V_LN
        CALL wr8
        XOR A
        LD DE, V_RMX
        CALL wr8
.r_mx:
        LD DE, V_RMX
        CALL rd8
        LD B, A
        LD DE, V_NN
        CALL rd8
        ADD A, 8
        CP B
        JP Z, .r_lflush
        ; v = MAT(mx-4, my8-4) if inside, else 0
        XOR A
        LD DE, V_RV
        CALL wr8
        LD DE, V_RMX
        CALL rd8
        SUB 4
        JR C, .r_vdone
        LD B, A                 ; qx
        LD DE, V_NN
        CALL rd8
        CP B
        JR Z, .r_vdone
        JR C, .r_vdone
        LD DE, V_RMY
        CALL rd8
        SUB 4
        JR C, .r_vdone
        LD C, A                 ; qy
        LD DE, V_NN
        CALL rd8
        CP C
        JR Z, .r_vdone
        JR C, .r_vdone
        LD DE, O_MAT
        CALL map_get
        LD DE, V_RV
        CALL wr8
.r_vdone:
        ; append v, SC times (counter in V_TMPC)
        LD DE, V_SC
        CALL rd8
        LD DE, V_TMPC
        CALL wr8
.r_app:
        LD DE, V_LB
        CALL rd8
        SLA A
        LD B, A
        LD DE, V_RV
        CALL rd8
        OR B
        LD DE, V_LB
        CALL wr8
        LD DE, V_LN
        CALL rd8
        INC A
        LD DE, V_LN
        CALL wr8
        CP 8
        JR NZ, .r_appn
        CALL line_flush_byte
.r_appn:
        LD DE, V_TMPC
        CALL rd8
        DEC A
        LD DE, V_TMPC
        CALL wr8
        OR A
        JP NZ, .r_app
        LD DE, V_RMX
        CALL rd8
        INC A
        LD DE, V_RMX
        CALL wr8
        JP .r_mx
.r_lflush:
        LD DE, V_LN
        CALL rd8
        OR A
        JR Z, .r_write
        LD B, A
        LD A, 8
        SUB B
        LD B, A
        LD DE, V_LB
        CALL rd8
.r_sh:
        ADD A, A
        DJNZ .r_sh
        LD DE, V_LB
        CALL wr8
        CALL line_flush_byte
.r_write:
        LD DE, V_RY
        CALL rd8
        CALL pat_off            ; HL = off(y)
        PUSH HL
        LD DE, V_OX
        CALL rd8
        SRL A
        SRL A
        SRL A
        ADD A, A
        ADD A, A
        ADD A, A
        LD E, A
        LD D, 0
        POP HL
        ADD HL, DE
        LD DE, V_GA
        CALL wr16               ; V_GA = pattern line base
        XOR A
        LD DE, V_TMPJ
        CALL wr8
.r_wl:
        LD DE, V_TMPJ
        CALL rd8
        LD B, A
        LD DE, V_LP
        CALL rd8
        CP B
        JR Z, .r_snext
        LD E, B
        LD D, 0
        LD HL, V_LINE
        ADD HL, DE
        EX DE, HL
        CALL rd8                ; A = LINE[idx]
        PUSH AF
        LD DE, V_TMPJ
        CALL rd8
        ADD A, A
        ADD A, A
        ADD A, A                ; idx*8
        LD E, A
        LD D, 0
        PUSH DE
        LD DE, V_GA
        CALL rd16
        POP DE
        ADD HL, DE
        POP AF
        CALL WRTVRM
        LD DE, V_TMPJ
        CALL rd8
        INC A
        LD DE, V_TMPJ
        CALL wr8
        JR .r_wl
.r_snext:
        LD DE, V_RS
        CALL rd8
        INC A
        LD DE, V_RS
        CALL wr8
        JP .r_s
.r_mynext:
        LD DE, V_RMY
        CALL rd8
        INC A
        LD DE, V_RMY
        CALL wr8
        JP .r_my
.r_lab:
        CALL render_label
        RET

; draw_sheet: encode current payload (V_PLEN at O_PAYLOAD, version chosen)
; and display it, waiting for a key (see wait_key for the return codes:
; carry clear = advance, carry set + A=1/2/3 = abort).
draw_sheet:
        CALL qr_encode
        CALL render
        CALL wait_key
        RET

        IFDEF DEV
; ================= development test handlers =================
do_qrtst:
        LD HL, 100
        JR qrt_common
do_qrtst7:
        LD HL, 271
        JR qrt_common
do_qrtst8:
        LD HL, 154
        JR qrt_common
; qrt_common: HL = payload length; fill pattern (i*37+11)&0xFF, show one sheet
qrt_common:
        PUSH HL
        CALL claim_ws
        POP HL
        PUSH HL
        LD DE, V_PLEN
        CALL wr16
        POP HL
        LD B, H
        LD C, L                 ; BC = length
        LD DE, O_PAYLOAD
        CALL ws_ptr             ; HL = dest
        LD E, 11                ; running value in E (A is the loop-test scratch)
.t_fill:
        LD A, E
        LD (HL), A
        INC HL
        ADD A, 37
        LD E, A
        DEC BC
        LD A, B
        OR C
        JR NZ, .t_fill
        LD HL, 1
        LD DE, V_SHEET
        CALL wr16
        LD HL, 1
        LD DE, V_TOTSH
        CALL wr16
        LD DE, V_PLEN
        CALL rd16
        CALL choose_version
        CALL screen_save
        CALL screen_qr
        CALL draw_sheet
        CALL screen_restore
        OR A                    ; claim the statement
        RET

; do_qrtst2: isolated bit-writer test. Expected DCW = 46 4A B0, then freeze.
do_qrtst2:
        CALL claim_ws
        LD DE, O_DCW
        CALL ws_ptr
        PUSH HL
        POP IX
        PUSH IX
        POP HL
        LD DE, V_GP
        CALL wr16
        XOR A
        LD DE, V_BWC
        CALL wr8
        LD DE, V_BWN
        CALL wr8
        LD HL, 4
        LD B, 4
        CALL bw_bits
        LD DE, V_BWC
        CALL rd8
        LD DE, V_SVSCR
        CALL wr8
        LD DE, V_BWN
        CALL rd8
        LD DE, V_SVFOR
        CALL wr8
        LD HL, 100
        LD B, 8
        CALL bw_bits
        LD DE, V_BWC
        CALL rd8
        LD DE, V_SVBAK
        CALL wr8
        LD DE, V_BWN
        CALL rd8
        LD DE, V_SVBDR
        CALL wr8
        LD HL, 0xAB
        LD B, 8
        CALL bw_bits
        LD DE, V_BWC
        CALL rd8
        LD DE, V_AL1
        CALL wr8
        LD DE, V_BWN
        CALL rd8
        LD DE, V_AL2
        CALL wr8
        CALL bw_flush
        LD DE, V_BWC
        CALL rd8
        LD DE, V_AL3
        CALL wr8
        LD DE, V_BWN
        CALL rd8
        LD DE, V_ALN
        CALL wr8
        PUSH IX
        POP HL
        LD DE, V_GA
        CALL wr16
        LD A, 0x77
        LD DE, V_STAGE
        CALL wr8
.t2freeze:
        JR .t2freeze

; do_qrtst3: same as do_qrtst2 but with interrupts disabled
do_qrtst3:
        DI
        CALL claim_ws
        LD DE, O_DCW
        CALL ws_ptr
        PUSH HL
        POP IX
        XOR A
        LD DE, V_BWC
        CALL wr8
        LD DE, V_BWN
        CALL wr8
        LD HL, 4
        LD B, 4
        CALL bw_bits
        LD HL, 100
        LD B, 8
        CALL bw_bits
        LD HL, 0xAB
        LD B, 8
        CALL bw_bits
        CALL bw_flush
        LD A, 0x78
        LD DE, V_STAGE
        CALL wr8
.t3freeze:
        JR .t3freeze

; do_qrtst4: clear maps + three finders only (NN=37), then freeze
do_qrtst4:
        CALL claim_ws
        LD A, 37
        LD DE, V_NN
        CALL wr8
        CALL clear_maps
        XOR A
        LD DE, V_FX
        CALL wr8
        LD DE, V_FY
        CALL wr8
        CALL finder
        LD A, 30
        LD DE, V_FX
        CALL wr8
        XOR A
        LD DE, V_FY
        CALL wr8
        CALL finder
        XOR A
        LD DE, V_FX
        CALL wr8
        LD A, 30
        LD DE, V_FY
        CALL wr8
        CALL finder
        LD A, 0x79
        LD DE, V_STAGE
        CALL wr8
.t4freeze:
        JR .t4freeze

; do_qrtst5: FRMEVL diagnostic - capture ALL registers at return; freeze
do_qrtst5:
        LD IY, (EXPTBL - 1)
        LD IX, FRMEVL
        CALL CALSLT             ; evaluate argument
        PUSH AF
        PUSH BC
        PUSH DE
        PUSH HL
        CALL claim_ws
        POP HL
        LD DE, O_VARS + 206
        CALL wr16               ; +206 = HL (text ptr)
        POP DE
        LD HL, 0
        EX DE, HL
        LD DE, O_VARS + 208
        CALL wr16               ; +208 = DE
        POP HL                  ; BC value in HL now
        LD DE, O_VARS + 210
        CALL wr16               ; +210 = BC
        POP AF
        PUSH AF
        LD A, A                 ; noop
        POP AF
        LD DE, O_VARS + 212
        CALL wr8                ; +212 = A
        LD A, (VALTYP)
        LD DE, O_VARS + 202
        CALL wr8                ; +202 = VALTYP
        LD HL, (0xF678)
        LD DE, O_VARS + 214
        CALL wr16               ; +214 = TEMPPT
        LD A, 0x7A
        LD DE, V_STAGE
        CALL wr8
.t5freeze:
        JR .t5freeze

; do_qrtst6: BDOS open diagnostic - open SMALL.BIN, dump FCB
do_qrtst6:
        CALL claim_ws
        LD DE, V_FCB
        CALL ws_ptr
        LD (HL), 0
        PUSH HL
        POP DE
        INC DE
        LD BC, 36
        LDIR
        LD DE, V_FCB
        CALL ws_ptr
        INC HL
        LD A, ' '
        LD B, 11
.t6sp:
        LD (HL), A
        INC HL
        DJNZ .t6sp
        LD DE, V_FCB
        CALL ws_ptr
        INC HL
        LD DE, t6_name
        EX DE, HL
        LD BC, 11
        LDIR
        LD DE, V_FCB
        CALL ws_ptr
        EX DE, HL
        LD C, 0x0F
        CALL BDOS
        LD DE, O_VARS + 220
        CALL wr8                ; +220 = open result A
        LD DE, V_FCB
        CALL ws_ptr
        LD DE, 14
        ADD HL, DE
        LD (HL), 1
        INC HL
        LD (HL), 0
        LD DE, V_FCB
        CALL ws_ptr
        EX DE, HL
        LD C, 0x23
        CALL BDOS
        LD DE, O_VARS + 221
        CALL wr8                ; +221 = fn23 result A
        LD A, 0x7B
        LD DE, V_STAGE
        CALL wr8
.t6freeze:
        JR .t6freeze
t6_name: DB "SMALL   BIN"

; do_qrtst9: throw error with code from WS var V_TMPC (poked by debugger)
do_qrtst9:
        CALL claim_ws
        LD DE, V_TMPC
        CALL rd8
        LD E, A
        JP throw_err

; do_qrt10: FRMEVL diagnostic for a BARE item expression (the arg_parse
; situation): consume '(' ourselves, evaluate one item, capture registers
; plus copies of DAC (0xF7F6, 8 bytes -> WS+230) and of the descriptor
; candidate at 0xF698 (3 bytes -> WS+240); freeze.
do_qrt10:
        INC HL                  ; consume '('
        LD IY, (EXPTBL - 1)
        LD IX, FRMEVL
        CALL CALSLT
        PUSH BC
        PUSH DE
        PUSH HL
        CALL claim_ws
        POP HL
        LD DE, O_VARS + 206
        CALL wr16               ; +206 = HL (text ptr)
        POP DE
        LD HL, 0
        EX DE, HL
        LD DE, O_VARS + 208
        CALL wr16               ; +208 = DE
        POP HL
        LD DE, O_VARS + 210
        CALL wr16               ; +210 = BC
        LD A, (VALTYP)
        LD DE, O_VARS + 202
        CALL wr8                ; +202 = VALTYP
        LD DE, O_VARS + 230
        CALL ws_ptr             ; HL = dest (ws_ptr clobbers HL)
        EX DE, HL               ; DE = dest
        LD HL, 0xF7F6           ; src
        LD BC, 8
        LDIR                    ; WS+230..237 = DAC copy
        LD DE, O_VARS + 240
        CALL ws_ptr
        EX DE, HL
        LD HL, 0xF698           ; src
        LD BC, 3
        LDIR                    ; WS+240..242 = [0xF698] copy
        LD A, 0x7C
        LD DE, V_STAGE
        CALL wr8
.t10freeze:
        JR .t10freeze

; do_qrt11: like QRT10 but evaluates TWO bare string items separated by a
; comma (the arg_parse items 3+4 situation). Stores VALTYP1 -> +202,
; VALTYP2 -> +203, descriptor copies -> +240..242 and +243..245, the
; delimiter char after item 1 -> +211, HL after item 2 -> +206; freeze.
do_qrt11:
        INC HL                  ; consume '('
        LD IY, (EXPTBL - 1)
        LD IX, FRMEVL
        CALL CALSLT             ; evaluate item 1
        PUSH HL                 ; save text pointer
        CALL claim_ws
        LD A, (VALTYP)
        LD DE, O_VARS + 202
        CALL wr8
        LD DE, O_VARS + 240
        CALL ws_ptr
        EX DE, HL
        LD HL, 0xF698
        LD BC, 3
        LDIR                    ; descriptor copy 1 -> +240
        POP HL                  ; text pointer (at delimiter)
        LD A, (HL)
        PUSH HL
        LD DE, O_VARS + 211
        CALL wr8                ; delimiter char after item 1
        POP HL
        INC HL                  ; consume ','
        LD IY, (EXPTBL - 1)
        LD IX, FRMEVL
        CALL CALSLT             ; evaluate item 2
        PUSH HL
        LD A, (VALTYP)
        LD DE, O_VARS + 203
        CALL wr8
        LD DE, O_VARS + 243
        CALL ws_ptr
        EX DE, HL
        LD HL, 0xF698
        LD BC, 3
        LDIR                    ; descriptor copy 2 -> +243
        POP HL
        LD DE, O_VARS + 206
        CALL wr16               ; HL after item 2
        LD A, 0x7D
        LD DE, V_STAGE
        CALL wr8
.t11freeze:
        JR .t11freeze
        ENDIF
