; Standard Spectrum bitmap renderer at $4000. Moving graphics use XOR
; so erasing them restores the terrain and any pixels they crossed.
draw_ball:
        call ula_erase_ball
        ld a,(state)
        cp 3
        ret z
        ld a,(ball_y+1)
        cp 192
        ret nc
        sub 3
        ld b,a
        ld a,(ball_x+1)
        sub 2
        ld c,a
        ld (ula_ball_position),bc
        ld a,1
        ld (ula_ball_visible),a
        jr ula_stamp_ball

ula_erase_ball:
        ld a,(ula_ball_visible)
        or a
        ret z
        xor a
        ld (ula_ball_visible),a
        ld bc,(ula_ball_position)
ula_stamp_ball:
        ld hl,ula_ball_bitmap
        ld d,5
        jr ula_stamp

draw_flag:
        ld a,(cup_x)
        push af
        call terrain_height
        sub 16
        ld b,a
        pop af
        ld c,a
        ld hl,ula_flag_bitmap
        ld d,16
        jr ula_stamp

; The shared screen clear removes these stationary graphics.
hide_flag:
hide_foliage:
        ret

; A = 2 for water or 5 for sand, as on the Next target.
start_effect:
        push af
        call hide_effect
        ld a,(ball_x+1)
        push af
        call terrain_height
        sub 7
        ld b,a
        pop af
        sub 4
        ld c,a
        ld (ula_effect_position),bc
        pop af
        ld hl,ula_splash_bitmap
        cp 2
        jr z,ula_save_effect
        ld hl,ula_sand_bitmap
ula_save_effect:
        ld (ula_effect_bitmap),hl
        ld a,16
        ld (effect_timer),a
        ld a,1
        ld (ula_effect_visible),a
        jr ula_stamp_effect

tick_effect:
        ld hl,effect_timer
        ld a,(hl)
        or a
        ret z
        dec (hl)
        ret nz
hide_effect:
        xor a
        ld (effect_timer),a
        ld hl,ula_effect_visible
        cp (hl)
        ret z
        ld (hl),a
ula_stamp_effect:
        ld bc,(ula_effect_position)
        ld hl,(ula_effect_bitmap)
        ld d,6

; B/C = top/left, HL = eight-pixel rows, D = height. Clip vertically
; so a ball above the screen never writes outside the ULA bitmap.
ula_stamp:
        ld a,b
        cp 192
        jr nc,ula_stamp_next_row
        push bc
        ld e,(hl)
        ld a,8
ula_stamp_pixel:
        sla e
        jr nc,ula_stamp_skip_pixel
        push af
        push de
        push hl
        call toggle_pixel
        pop hl
        pop de
        pop af
ula_stamp_skip_pixel:
        inc c
        dec a
        jr nz,ula_stamp_pixel
        pop bc
ula_stamp_next_row:
        inc hl
        inc b
        dec d
        jr nz,ula_stamp
        ret

draw_trees:
        ld a,(tree_positions)
        call ula_draw_tree
        ld a,(tree_positions+1)
ula_draw_tree:
        ld d,tree_height
        ld hl,foliage_crown
        jr ula_draw_plant

draw_bush:
        ld a,(bush_position)
        ld d,bush_height
        ld hl,foliage_bush
ula_draw_plant:
        or a
        ret z
        push af
        push de
        push hl
        call terrain_height
        pop hl
        pop de
        sub d
        ld b,a
        pop af
        sub 7
        ld c,a
ula_plant_row:
        push bc
        ld e,16
ula_plant_pixel:
        ld a,(hl)
        cp '0'
        call nz,ula_set_pixel
        inc hl
        inc c
        dec e
        jr nz,ula_plant_pixel
        pop bc
        inc b
        dec d
        jr nz,ula_plant_row
        ret

ula_set_pixel:
        push de
        push hl
        call pixel_address
        ld a,c
        and 7
        ld e,a
        ld d,0
        push hl
        ld hl,pixel_masks
        add hl,de
        ld a,(hl)
        pop hl
        or (hl)
        ld (hl),a
        pop hl
        pop de
        ret

ula_ball_bitmap:
        db $70,$f8,$f8,$f8,$70
ula_flag_bitmap:
        db $ff,$fe,$f8,$e0,$c0
        defs 11,$80
ula_splash_bitmap:
        db $24,$00,$42,$24,$18,$81
ula_sand_bitmap:
        db $10,$42,$08,$24,$42,$18

ula_ball_visible:    db 0
ula_ball_position:   dw 0
ula_effect_visible:  db 0
ula_effect_position: dw 0
ula_effect_bitmap:   dw 0
effect_timer:        db 0
