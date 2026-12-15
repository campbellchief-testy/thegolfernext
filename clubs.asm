; Off-green selection: Driver, Wedge, Sand Wedge. The green always uses Putter.
read_club:
        ld bc,$fefe
        in a,(c)
        bit 3,a
        jr nz,club_released
        ld a,(club_key_down)
        or a
        ret nz
        inc a
        ld (club_key_down),a
        call on_green
        ret z
        ld a,(club)
        inc a
        cp 3
        jr c,club_ready
        xor a
club_ready:
        ld (club),a
        jp draw_club
club_released:
        xor a
        ld (club_key_down),a
        ret

draw_club:
        call on_green
        ld a,3
        jr z,club_label
        ld a,(club)
club_label:
        add a,a
        ld e,a
        ld d,0
        ld hl,club_labels
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld bc,49*256+8
        jp print_compact

; HL = baseline launch power. Width is scaled on longer holes as before.
launch_club:
        push hl
        call lie_for_ball
        ld (shot_lie),a
        ld a,(club)
        or a
        jr nz,not_driver
        add hl,hl
        ld a,(shot_lie)
        cp lie_bunker
        call z,half_speed
        jr adjust_lie
not_driver:
        cp 2
        jr nz,adjust_lie
        call half_speed
        ld a,(shot_lie)
        cp lie_bunker
        jr nz,sand_grass
        call half_speed
        ld a,60              ; Two course units per nominal yard.
        jr sand_range
sand_grass:
        call three_quarters
        ld a,100
sand_range:
        ld (carry_limit),a
        ; Give the sand wedge one eighth more forward speed at the same loft.
        ld d,h
        ld e,l
        srl d
        rr e
        srl d
        rr e
        srl d
        rr e
        add hl,de
        ld e,a
        ld a,(ball_x+1)
        ld d,a
        ld a,(leftward)
        or a
        ld a,d
        jr nz,sand_left
        add a,e
        jr nc,sand_target
        ld a,255
        jr sand_target
sand_left:
        sub e
        jr nc,sand_target
        xor a
sand_target:
        ld (carry_target),a
        jr course_scale
adjust_lie:
        ld a,(shot_lie)
        cp lie_rough
        call z,three_quarters
        ld a,(shot_lie)
        cp lie_bunker
        call z,half_speed
course_scale:
        ld a,(hole_par)
        cp 4
        call nc,half_speed
        ld a,(hole_par)
        cp 5
        call nc,three_quarters
        ld a,(club)
        cp 2
        call z,boost_sand_speed
        call aim_velocity
        pop hl
        ld a,(club)
        cp 2
        jr z,high_arc
        or a
        jr nz,wedge_arc
        call three_quarters
        ld a,(shot_lie)
        cp lie_bunker
        call z,half_speed
        jr save_arc
wedge_arc:
        ld a,(shot_lie)
        cp lie_bunker
        call z,three_quarters
        jr save_arc
high_arc:
        ld de,130
        add hl,de
save_arc:
        ld de,-10
        add hl,de
        call negate_hl
        ld (velocity_y),hl
        ret

; Add one tenth of the scaled horizontal speed, rounded down.
boost_sand_speed:
        push hl
        ld de,10
        ld bc,0
boost_sand_divide:
        or a
        sbc hl,de
        jr c,boost_sand_add
        inc bc
        jr boost_sand_divide
boost_sand_add:
        pop hl
        add hl,bc
        ret

half_speed:
        srl h
        rr l
        ret
three_quarters:
        ld d,h
        ld e,l
        srl d
        rr e
        srl d
        rr e
        or a
        sbc hl,de
        ret

; Limit the total forward travel of a sand wedge, even on a downhill lie.
cap_carry:
        ld a,(carry_limit)
        or a
        ret z
        ld a,(leftward)
        or a
        ld a,(carry_target)
        jr nz,cap_left
        cp h
        ret nc
        jr cap_at_target
cap_left:
        cp h
        ret c
        ret z
cap_at_target:
        ld h,a
        ld l,0
        ld a,1
        ld (carry_capped),a
        push hl
        ld hl,0
        ld (velocity_x),hl
        pop hl
        ret

club_labels: dw driver_label,wedge_label,sand_label,putter_label
driver_label: db "CLUB DRIVER       ",0
wedge_label:  db "CLUB WEDGE        ",0
sand_label:   db "CLUB SAND WEDGE   ",0
putter_label: db "CLUB PUTTER       ",0
club:          db 0
club_key_down: db 0
shot_lie:      db 0
carry_limit:   db 0
carry_target:  db 0
carry_capped:  db 0
