leader_slots:   equ 5
leader_name_len: equ 12
leader_entry_len: equ 5+leader_name_len
leader_table_len: equ leader_slots*leader_entry_len
leader_key_bias: equ 64       ; A positive sort key. Zero marks an empty entry.

seed_leaderboards:
        ld hl,leader_seeds
seed_next:
        ld a,(hl)
        or a
        ret z
        ld (entry_course),a
        inc hl
        ld a,(hl)
        ld (entry_shots),a
        inc hl
        ld de,entry_player
        ld bc,leader_name_len
        ldir
        push hl
        ld a,(entry_course)
        call seed_course_par
        ld hl,(entry_shots)
        call commit_leader_entry
        pop hl
        jr seed_next

; Derive par from the same hole records used by a live round.
seed_course_par:
        dec a
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld hl,course_choices
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        inc hl
        inc hl
        ld de,course_end-course
        ld b,holes_per_round
        xor a
seed_sum_par:
        add a,(hl)
        add hl,de
        djnz seed_sum_par
        ret

leaderboard_key:
        ld bc,$bffe
        in a,(c)
        bit 1,a              ; L.
        ret

enter_score_name:
        xor a
        ld (name_length),a
        ld a,13
        ld (last_name_key),a ; Wait for the Enter that opened this screen to lift.
        ld hl,entry_name
        ld de,entry_name+1
        ld bc,leader_name_len-1
        ld (hl),' '
        ldir
        ld a,$47
        call clear_display
        call draw_header
        ld hl,name_title
        ld bc,57*256+24
        call print_compact
        ld hl,name_help
        ld bc,121*256+24
        call print_compact
        ld hl,name_keys_help
        ld bc,137*256+24
        call print_compact
draw_name:
        ld hl,name_prompt
        ld bc,89*256+24
        call print_compact
name_input:
        halt
        call read_name_key
        ld hl,last_name_key
        cp (hl)
        jr z,name_input
        ld (hl),a
        or a
        jr z,name_input
        cp 13
        jr z,save_score
        cp 8
        jr z,delete_name_char
        ld c,a
        ld a,(name_length)
        cp leader_name_len
        jr nc,name_input
        or a
        jr nz,append_name_char
        ld a,c
        cp ' '
        jr z,name_input
        xor a
append_name_char:
        ld e,a
        ld d,0
        inc a
        ld (name_length),a
        ld hl,entry_name
        add hl,de
        ld (hl),c
        jr draw_name
delete_name_char:
        ld a,(name_length)
        or a
        jr z,name_input
        dec a
        ld (name_length),a
        ld e,a
        ld d,0
        ld hl,entry_name
        add hl,de
        ld (hl),' '
        jr draw_name

save_score:
        ld a,(name_length)
        or a
        jr z,name_input
        ld hl,entry_name
        ld de,entry_player
        ld bc,leader_name_len
        ldir
        ld a,(round_course_id)
        ld (entry_course),a
        ld hl,(round_strokes)
        ld a,(round_par)
        call commit_leader_entry
        ld a,(entry_course)
        jp show_leaderboard

; HL = total strokes, A = par. Use the same ranking for rivals and players.
commit_leader_entry:
        ld (entry_shots),hl
        ld e,a
        ld d,0
        or a
        sbc hl,de
        ld de,leader_key_bias
        add hl,de
        ld (entry_key),hl
        xor a
        call insert_leader
        ld a,(entry_course)
        jp insert_leader

; A = table number (0 = overall, 1..3 = course).
leader_table:
        ld hl,leader_tables
        or a
        ret z
        ld b,a
        ld de,leader_table_len
leader_offset:
        add hl,de
        djnz leader_offset
        ret

insert_leader:
        call leader_table
        ld b,leader_slots
compare_leader:
        ld e,(hl)
        inc hl
        ld d,(hl)
        dec hl
        ld a,d
        or e
        jr z,insert_here
        push hl
        ld hl,(entry_key)
        or a
        sbc hl,de
        pop hl
        jr c,insert_here    ; Equal scores keep their original order.
        ld de,leader_entry_len
        add hl,de
        djnz compare_leader
        ret
insert_here:
        push bc
        push hl
        ld hl,entry_key
        ld de,leader_carry
        ld bc,leader_entry_len
        ldir
        pop hl
        pop bc
shift_leader:
        push bc
        ld de,leader_carry
        ld b,leader_entry_len
swap_leader_byte:
        ld a,(de)
        ld c,(hl)
        ld (hl),a
        ld a,c
        ld (de),a
        inc hl
        inc de
        djnz swap_leader_byte
        pop bc
        djnz shift_leader
        ret

show_overall:
        xor a
show_leaderboard:
        ld (leader_filter),a
        ld a,$47
        call clear_display
        call draw_header
        ld hl,leader_title
        ld bc,49*256+16
        call print_compact
        ld a,(leader_filter)
        add a,a
        ld e,a
        ld d,0
        ld hl,leader_titles
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld bc,65*256+16
        call print_compact
        ld a,(leader_filter)
        call leader_table
        ld a,(hl)
        inc hl
        or (hl)
        dec hl
        jr z,empty_leaderboard
        ld (leader_row_ptr),hl
        ld hl,leader_columns
        ld bc,81*256+16
        call print_compact
        ld a,1
        ld (leader_rank),a
draw_leader_row:
        ld hl,(leader_row_ptr)
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,d
        or e
        jr z,leader_controls
        push hl
        ex de,hl
        ld de,leader_key_bias
        or a
        sbc hl,de
        ex de,hl
        ld hl,row_relative
        call format_signed_total
        pop hl
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        push hl
        ld hl,row_shots
        call format_total
        pop hl
        inc hl
        ld a,(hl)
        inc hl
        ld de,row_name
        ld bc,leader_name_len
        ldir
        ld (leader_row_ptr),hl
        dec a
        add a,a
        ld e,a
        ld d,0
        ld hl,leader_short_names
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld de,row_course
        ld bc,10
        ldir
        ld a,(leader_rank)
        add a,'0'
        ld (row_rank),a
        ld a,(leader_rank)
        add a,a
        add a,a
        add a,a
        add a,89
        ld b,a
        ld c,16
        ld hl,leader_row
        call print_compact
        ld hl,leader_rank
        inc (hl)
        ld a,(hl)
        cp leader_slots+1
        jr c,draw_leader_row
        jr leader_controls
empty_leaderboard:
        ld hl,leader_empty
        ld bc,97*256+16
        call print_compact
leader_controls:
        ld hl,leader_filters
        ld bc,153*256+16
        call print_compact
        ld hl,leader_back
        ld bc,169*256+16
        call print_compact
leader_input:
        halt
        call read_name_key
        cp 'M'
        jp z,course_menu
        sub '0'
        cp 4
        jr nc,leader_input
        ld hl,leader_filter
        cp (hl)
        jr z,leader_input
        jp show_leaderboard

; Read a single key from the Spectrum keyboard matrix. Caps Shift+0 is Delete.
read_name_key:
        ld bc,$fefe
        in a,(c)
        bit 0,a
        jr nz,scan_name_rows
        ld b,$ef
        in a,(c)
        bit 0,a
        ld a,8
        ret z
scan_name_rows:
        ld hl,name_key_rows
        ld d,8
name_key_row:
        ld b,(hl)
        inc hl
        in a,(c)
        cpl
        ld e,5
name_key_bit:
        rrca
        jr nc,next_name_key
        ld b,(hl)
        inc b
        dec b
        jr z,next_name_key
        ld a,b
        ret
next_name_key:
        inc hl
        dec e
        jr nz,name_key_bit
        dec d
        jr nz,name_key_row
        xor a
        ret

name_key_rows:
        db $fe,0,"ZXCV"
        db $fd,"ASDFG"
        db $fb,"QWERT"
        db $f7,"12345"
        db $ef,"09876"
        db $df,"POIUY"
        db $bf,13,"LKJH"
        db $7f," ",0,"MNB"
name_title:     db "SAVE COMPLETED ROUND",0
name_help:      db "TYPE YOUR NAME / UP TO 12 CHARACTERS",0
name_keys_help: db "ENTER SAVE   CAPS SHIFT+0 DELETE",0
name_prompt:    db "NAME > "
entry_name:     defs leader_name_len,' '
                db 0
leader_title:   db "LEADERBOARD / THIS SESSION",0
leader_titles:  dw overall_title,links_title,park_title,old_title
overall_title:  db "OVERALL",0
leader_empty:   db "NO SAVED ROUNDS YET",0
leader_filters: db "0 OVERALL   1 LINKS   2 PARKLAND   3 OLD COURSE",0
leader_back:    db "M HOME",0
leader_columns: db "RANK  NAME             SHOTS   +/-    COURSE",0
leader_short_names: dw short_links,short_park,short_old
short_links:    db "LINKS     "
short_park:     db "PARKLAND  "
short_old:      db "OLD COURSE"
leader_row:     db " "
row_rank:       db "1    "
row_name:       defs leader_name_len,' '
                db "     "
row_shots:      db "        "
row_relative:   db "       "
row_course:     db "          ",0

round_course_id: db 0
name_length:    db 0
last_name_key:  db 0
leader_filter:  db 0
leader_rank:    db 0
leader_row_ptr: dw 0
entry_key:      dw 0
entry_shots:    dw 0
entry_course:   db 0
entry_player:   defs leader_name_len,0
leader_carry:   defs leader_entry_len,0
leader_tables:  defs 4*leader_table_len,0

; Course, strokes and twelve display characters. Course zero ends the list.
leader_seeds:
        db 1,33,"JETSETWILLY "
        db 1,36,"MANICMINER  "
        db 1,38,"DIZZY128    "
        db 1,40,"TURBO TOAST "
        db 1,43,"ZX BOT 48   "
        db 2,19,"SKOOLDAZE01 "
        db 2,30,"CHUCKIEBOT  "
        db 2,32,"HORACE48    "
        db 2,34,"PAPERBOY128 "
        db 2,37,"SPECTRUM SAM"
        db 3,34,"JETPAC77    "
        db 3,36,"HEADOVERBOT "
        db 3,38,"KNIGHTLORE  "
        db 3,40,"ATICTACBOT  "
        db 3,42,"R TAPE BOT  "
        db 0
