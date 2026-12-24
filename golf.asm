; Shared game core for both Spectrum targets. Build from the target entry file.
        org $8000

        if nex_build
; NEX starts without the BASIC loader's interrupt setup. Install a private
; frame interrupt so HALT-based input and physics can run without the ROM ISR.
; The NEX loader maps RAM bank 0 at $C000 and sets SP to $FFFE.
        di
        ld hl,$fbfb
        ld (hl),$fb           ; EI
        inc hl
        ld (hl),$ed           ; RETI
        inc hl
        ld (hl),$4d
        ld hl,$fc00
        ld de,$fc01
        ld bc,256
        ld (hl),$fb
        ldir                 ; All 257 bytes vector to $FBFB.
        ld a,$fc
        ld i,a
        im 2
        ei
        endif

holes_per_round: equ 9
lie_fairway:    equ 0
lie_rough:      equ 1
lie_bunker:     equ 2
lie_green:      equ 3
lie_water:      equ 4
start:
        if classic_ula=0
        call init_sprites
        endif
        call seed_leaderboards
        xor a
        out ($fe),a
        jp course_menu

new_round:
        xor a
        ld (hole_index),a
        ld (round_par),a
        ld hl,hole_scores
        ld de,hole_scores+1
        ld bc,holes_per_round-1
        ld (hl),a
        ldir
        ld hl,0
        ld (round_strokes),hl
load_hole:
        ld a,(hole_index)
        call find_hole
        ld de,course
        ld bc,course_end-course
        ldir
        jp restart

find_hole:
        ld hl,(course_base)
        or a
        ret z
        ld b,a
        ld de,course_end-course
hole_offset:
        add hl,de
        djnz hole_offset
        ret

course_menu:
        call hide_effect
        call hide_foliage
        ld a,3
        ld (state),a
        call draw_ball
        call hide_flag
        ld a,$47
        call clear_display
        call draw_header
        ld hl,menu_title
        ld bc,49*256+16
        call print_compact
        ld hl,menu_links
        ld bc,73*256+16
        call print_compact
        ld hl,menu_links_detail
        ld bc,81*256+24
        call print_compact
        ld hl,menu_park
        ld bc,105*256+16
        call print_compact
        ld hl,menu_park_detail
        ld bc,113*256+24
        call print_compact
        ld hl,menu_old
        ld bc,137*256+16
        call print_compact
        ld hl,menu_old_detail
        ld bc,145*256+24
        call print_compact
        ld hl,menu_leaderboard
        ld bc,169*256+16
        call print_compact
menu_input:
        halt
        call leaderboard_key
        jp z,show_overall
        ld bc,$f7fe
        in a,(c)
        bit 0,a
        jr z,select_links
        bit 1,a
        jr z,select_park
        bit 2,a
        jr nz,menu_input
        ld a,2
        jr select_course
select_links:
        xor a
        jr select_course
select_park:
        ld a,1
select_course:
        inc a
        ld (round_course_id),a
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
        ld (course_base),de
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (course_title),de
        jp new_round

restart:
        call hide_effect
        ld a,$44
        call clear_display
        xor a
        ld (strokes),a
        ld (state),a
        ld (charge),a
        ld (charging),a
        ld (water_notice),a
        ld (tree_drop),a
        ld (effect_timer),a
        ld (club_key_down),a
        ld (carry_limit),a
        ld (carry_capped),a
        ld (club),a          ; Start each hole with Driver.
        ld a,(tee_x)
        ld (ball_x+1),a
        xor a
        ld (ball_x),a
        call snap_to_ground
        call aim_at_flag
        call draw_course
        call draw_trees
        call draw_bush
        call draw_header
        call draw_play_labels
        call draw_flag
        call draw_ball
        call draw_hud
        call draw_meter
wait_restart_release:
        halt
        call restart_key
        jr z,wait_restart_release
        jr frame

clear_display:
        if classic_ula
        push af
        xor a
        ld (ula_ball_visible),a
        ld (ula_effect_visible),a
        ld (effect_timer),a
        pop af
        endif
        push af
        xor a
        ld hl,$4000
        ld de,$4001
        ld bc,6143
        ld (hl),a
        ldir
        ld hl,$5800
        ld de,$5801
        ld bc,767
        pop af
        ld (hl),a
        ldir
        ret

frame:
        halt
        call tick_effect
        ld a,(state)
        cp 3
        jp z,scorecard_input
        call restart_key
        jp z,restart
        ld a,(state)
        or a
        jr z,ready
        if classic_ula
        call ula_erase_ball
        endif
        call move_ball
        call draw_ball
        jr frame

ready:
        call read_direction ; The last aim before release determines the shot.
        call read_club
        ld bc,$7ffe
        in a,(c)
        bit 0,a              ; SPACE.
        jr nz,space_released
        ld a,1
        ld (charging),a
        call on_green
        ld b,100
        jr nz,charge_tick
        ld b,150
charge_tick:
        ld a,(charge)
        cp b
        jr z,frame
        inc a
        ld (charge),a
        call draw_meter
        jr frame
space_released:
        ld a,(charging)
        or a
        jr z,frame
        call strike
        jr frame

restart_key:
        ld bc,$fbfe
        in a,(c)
        bit 3,a              ; R.
        ret

read_direction:
        ld bc,$dffe
        in a,(c)
        bit 1,a              ; O.
        jr z,aim_left
        bit 0,a              ; P.
        ret nz
        xor a
        jr set_direction
aim_left:
        ld a,1
set_direction:
        ld hl,leftward
        cp (hl)
        ret z
        ld (hl),a
        jp draw_hud

aim_at_flag:
        ld a,(ball_x+1)
        ld b,a
        ld a,(cup_x)
        cp b
        ld a,0
        adc a,a              ; Aim left only when the ball is past the flag.
        ld (leftward),a
        ret

; Positions and velocities are 8.8 fixed point. Screen y increases downwards.
; State 0 = ready, 1 = airborne, 2 = rolling, 3 = holed.
strike:
        call add_stroke
        xor a
        ld (water_notice),a
        ld (tree_drop),a
        ld (carry_limit),a
        ld (carry_capped),a
        ld (backspin),a
        ld hl,(ball_x)
        ld (previous_lie_x),hl
        ld a,(charge)
        ld (shot_power),a
        ld l,a
        ld h,0
        add hl,hl
        call on_green
        jp z,putt
        add hl,hl
        ld de,100
        add hl,de
        call launch_club
        ld a,1
        jr start_shot
putt:
        ; Map the charge to 52..315 in 8.8 units. Even a tap rolls at least
        ; one visible pixel on the green, without extending full-power putts.
        ld d,h
        ld e,l
        srl d
        rr e
        srl d
        rr e
        srl d
        rr e
        or a
        sbc hl,de
        ld de,52
        add hl,de
        call aim_velocity
        ld a,2
start_shot:
        ld (state),a
        xor a
        ld (charge),a
        ld (charging),a
        call draw_meter
        jp draw_hud

add_stroke:
        ld hl,strokes
        ld a,(hl)
        cp 99
        ret z
        inc (hl)
        ret

aim_velocity:
        push hl
        ld a,(leftward)
        or a
        call nz,negate_hl
        ld (velocity_x),hl
        pop hl
        ret

negate_hl:
        xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
        ret

move_ball:
        ld a,(state)
        cp 1
        call z,apply_wind
        ld hl,(ball_x)
        ld de,(velocity_x)
        add hl,de
        call cap_carry
        ld a,h
        cp 10
        jp c,hit_edge
        cp 246
        jp nc,hit_edge
        ld (ball_x),hl
        ld a,(state)
        cp 2
        jp z,roll_ball
        ld hl,(velocity_y)
        ld de,11
        add hl,de
        ld (velocity_y),hl
        ld de,(ball_y)
        add hl,de
        ld (ball_y),hl
        push hl
        call check_obstacles
        pop hl
        jp c,drop_from_tree
        push hl
        call ground_for_ball
        pop hl
        cp h
        ret nc
        call snap_to_ground
        call lie_for_ball
        cp lie_water
        jp z,water_drop
        cp lie_green
        jr z,green_landing
        ld b,a
        ld a,(tree_drop)
        or a
        jr nz,normal_landing
        ld a,(club)
        cp 2
        jr nz,normal_landing
        ld a,(shot_power)
        cp 95
        jp nc,stop_ball      ; A near-full Sand Wedge plugs off the green.
normal_landing:
        ld a,b
        cp lie_bunker
        jr z,sand_landing
        ld a,(tree_drop)
        or a
        jr nz,start_roll
        call lie_for_ball
        ld de,230
        cp lie_rough
        jr nz,check_impact
        ld de,350            ; Only hard impacts bounce in rough.
check_impact:
        ld hl,(velocity_y)
        or a
        sbc hl,de
        jr c,start_roll
        ld hl,(velocity_y)
        srl h
        rr l
        srl h
        rr l
        call negate_hl
        ld (velocity_y),hl
        ret
sand_landing:
        ld a,5
        call start_effect
        jr start_roll
green_landing:
        ld a,(tree_drop)
        or a
        jr nz,start_roll
        ld a,(club)
        cp 1
        jr nz,start_roll
        ld a,(shot_power)
        cp 100
        jr nz,start_roll
        ld hl,-104           ; Roll briefly opposite the original aim.
        call aim_velocity
        ld a,1
        ld (backspin),a
        ld hl,(velocity_x)
        jr save_landing_roll
apply_wind:
        ld a,(tree_drop)
        or a
        ret nz
        ld hl,(velocity_x)
        ld de,(wind_accel)  ; Signed 8.8 acceleration.
        add hl,de
        ld (velocity_x),hl
        ret
start_roll:
        ld hl,(velocity_x)
        sra h
        rr l
        ; Retain 1/2 of landing speed for Driver, 3/8 for Wedge, 1/4 for Sand Wedge.
        ld a,(club)
        or a
        jr z,save_landing_roll
        cp 2
        jr z,sand_landing_roll
        ld d,h
        ld e,l
        sra d
        rr e
        sra d
        rr e
        or a
        sbc hl,de
        jr save_landing_roll
sand_landing_roll:
        sra h
        rr l
save_landing_roll:
        ld (velocity_x),hl
        ld a,2
        ld (state),a
        ret
hit_edge:
        ld h,245
        bit 7,d
        jr z,save_edge
        ld h,10
save_edge:
        ld l,0
        ld (ball_x),hl
        call snap_to_ground
        jp stop_ball

roll_ball:
        call lie_for_ball
        cp lie_water
        jp z,water_drop
        call snap_to_ground
        call check_bush_roll
        jp c,stop_ball
        ld hl,(velocity_x)
        bit 7,h
        call nz,negate_hl
        ld a,(cup_x)
        dec a
        ld e,a
        ld a,(ball_x+1)
        sub e
        cp 3
        jr nc,apply_friction
        ld a,h
        or a
        jr nz,apply_friction
        ld a,l
        cp 176
        jp c,hole_ball
apply_friction:
        ld a,(carry_capped)
        or a
        jp nz,stop_ball
        call lie_for_ball
        ld hl,roll_drag
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        push de
        ld a,(backspin)
        or a
        ld hl,0
        jr nz,add_roll_velocity ; Backspin uses surface drag without gravity.
        call downhill_accel
add_roll_velocity:
        push hl
        ld de,(velocity_x)
        add hl,de
        pop bc               ; Gravity alone can restart a stalled uphill roll.
        pop de
        call brake_roll
        ld a,h
        or l
        jr nz,save_roll
        ld h,b
        ld l,c
        call brake_roll
        ld a,h
        or l
        jr z,stop_ball
save_roll:
        ld (velocity_x),hl
        ret

; Signed 8.8 acceleration from an eight-pixel sample of the local slope.
; Larger screen y is lower, so ground falling toward the left gives negative ax.
downhill_accel:
        ld a,(ball_x+1)
        sub 4
        call terrain_height
        push af
        ld a,(ball_x+1)
        add a,4
        call terrain_height
        ld e,a
        pop af
        ld l,a
        ld a,e
        sub l
        ld e,a
        add a,a
        add a,a
        add a,e
        ld l,a
        add a,a
        sbc a,a
        ld h,a
        ret

; Apply drag to the magnitude, keeping the sign and capping downhill speed.
; HL is signed velocity and DE is the surface drag.
brake_roll:
        bit 7,h
        push af
        call nz,negate_hl
        or a
        sbc hl,de
        jr c,brake_zero
        ld a,h
        cp 2
        jr c,brake_sign
        ld hl,512
brake_sign:
        pop af
        jp nz,negate_hl
        ret
brake_zero:
        pop af
        ld hl,0
        ret

stop_ball:
        ld a,(water_notice)
        or a
        jr nz,finish_stop
        call lie_for_ball
        cp lie_bunker
        jr nz,finish_stop
        ld a,2               ; Sand Wedge is the default for the next shot.
        ld (club),a
        ld a,5
        call start_effect
finish_stop:
        xor a
        ld (state),a
        call aim_at_flag
        jp draw_hud
water_drop:
        ld a,2
        call start_effect
        ; Replay from the pre-shot lie, including its subpixel position.
        call add_stroke
        ld hl,(previous_lie_x)
        ld (ball_x),hl
        call snap_to_ground
        ld a,1
        ld (water_notice),a
        jr stop_ball
hole_ball:
        ld a,3
        ld (state),a
        jp record_hole

on_green:
        call lie_for_ball
        cp lie_green
        ret

lie_for_ball:
        ld a,(ball_x+1)
lie_for_x:
        push hl
        push bc
        ld d,a
        ld hl,terrain_spans
        ld b,6
check_lie:
        cp (hl)
        inc hl
        jr c,next_lie
        cp (hl)
        jr c,matched_lie
next_lie:
        inc hl
        inc hl
        ld a,d
        djnz check_lie
        xor a
        jr done_lie
matched_lie:
        inc hl
        ld a,(hl)
done_lie:
        pop bc
        pop hl
        ret

snap_to_ground:
        call ground_for_ball
        ld h,a
        ld l,0
        ld (ball_y),hl
        ret
ground_for_ball:
        ld a,(ball_x+1)
        call terrain_height
        sub 2
        ret

; Interpolate between terrain samples eight pixels apart.
terrain_height:
        call lie_for_x
        cp lie_water
        jr z,pool_surface
        ld a,d
        ld c,a
        and 7
        ld b,a
        ld a,c
        rrca
        rrca
        rrca
        and 31
        ld e,a
        ld d,0
        ld hl,(heights)
        add hl,de
        ld c,(hl)
        ld a,b
        or a
        jr z,terrain_sample
        inc hl
        ld a,(hl)
        sub c
        ld e,a
        xor a
terrain_interpolate:
        add a,e
        djnz terrain_interpolate
        sra a
        sra a
        sra a
        add a,c
        ret
terrain_sample:
        ld a,c
        ret
pool_surface:
        ld a,(water_level)
        ret

draw_course:
        ld c,0
landscape_column:
        push bc
        ld a,c
        call terrain_height
        pop bc
        ld b,a
        ld a,c
        call lie_for_x
        push af
        ld hl,lie_inks
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        ld (course_ink),a
        call plot_course_pixel
        pop af
        cp lie_water
        jr z,water_texture
        cp lie_bunker
        jr z,sand_texture
        ld a,c
        and 3
        jr nz,next_column
        inc b
        inc b
        inc b
        jr plot_course_detail
water_texture:
        inc b
        call plot_course_pixel
        inc b
        inc b
        ld a,c
        and 7
        cp 6
        call c,plot_course_pixel
        inc b
        inc b
        inc b
        ld a,c
        add a,3
        and 7
        cp 5
        jr c,plot_course_detail
        jr next_column
sand_texture:
        ld a,c
        and 1
        add a,2
        add a,b
        ld b,a
        call plot_course_pixel
        inc b
        inc b
        ld a,c
        and 3
        cp 3
        call nz,plot_course_pixel
        inc b
        inc b
        ld a,c
        and 3
        jr nz,next_column
plot_course_detail:
        call plot_course_pixel
next_column:
        inc c
        jr nz,landscape_column
        ret

plot_course_pixel:
        call paint_lie
        jp toggle_pixel

paint_lie:
        ld a,(course_ink)
        ld d,a
        ld a,b
        and $f8
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld a,c
        rrca
        rrca
        rrca
        and 31
        or l
        ld l,a
        ld a,h
        add a,$58
        ld h,a
        ld (hl),d
        ret

        if classic_ula=0
init_sprites:
        ld bc,$303b
        xor a
        out (c),a
        ld hl,ball_pattern
        ld bc,$005b
        otir
        ld hl,flag_pattern
        otir
        ld hl,impact_patterns
        ld a,6
upload_impact_patterns:
        otir
        dec a
        jr nz,upload_impact_patterns
        call upload_foliage
        ld bc,$243b
        ld a,$4b
        out (c),a
        inc b
        ld a,$e3
        out (c),a           ; Transparent sprite pixels.
        dec b
        ld a,$15
        out (c),a
        inc b
        ld a,1
        out (c),a           ; Show sprites within the ULA display.
        ret

draw_flag:
        ld a,(cup_x)
        call terrain_height
        add a,32-16
        ld e,a
        ld bc,$303b
        ld a,1
        out (c),a           ; Flag sprite and pattern 1.
        ld a,(cup_x)
        add a,32
        ld d,0
        rl d
        out ($57),a
        ld a,e
        out ($57),a
        ld a,d
        out ($57),a
        ld a,$81
        out ($57),a
        ret

draw_ball:
        ld bc,$303b
        xor a
        out (c),a
        ld a,(ball_x+1)
        add a,30            ; 32-pixel border offset, less the sprite radius.
        ld d,0
        rl d                ; Ninth x bit for the far side of the screen.
        out ($57),a
        ld a,(ball_y+1)
        add a,29            ; Keep the bottom edge one pixel above the ground.
        out ($57),a
        ld a,d
        out ($57),a
        ld a,(state)
        cp 3
        ld a,$80
        jr nz,show_ball
        xor a
show_ball:
        out ($57),a
        ret
        endif

toggle_pixel:
        call pixel_address
        push hl
        ld a,c
        and 7
        ld e,a
        ld d,0
        ld hl,pixel_masks
        add hl,de
        ld a,(hl)
        pop hl
        xor (hl)
        ld (hl),a
        ret

pixel_address:
        ; B = y, C = x. Preserve both for callers plotting adjacent pixels.
        ld a,b
        and $07
        or $40
        ld h,a
        ld a,b
        and $c0
        rrca
        rrca
        rrca
        or h
        ld h,a
        ld a,b
        and $38
        rlca
        rlca
        ld l,a
        ld a,c
        rrca
        rrca
        rrca
        and $1f
        or l
        ld l,a
        ret

draw_header:
        ld hl,$5820
        ld de,$5840
        ld b,32
header_colours:
        ld a,$47
        ld (hl),a
        ld (de),a
        inc hl
        inc de
        djnz header_colours
        ld hl,$582c
        ld de,$584c
        ld b,4
header_accent:
        ld a,$45
        ld (hl),a
        ld (de),a
        inc hl
        inc de
        djnz header_accent
        ld hl,$5861
        ld de,rail_colours
        ld c,6
rail_section:
        ld a,(de)
        ld b,5
rail_cell:
        ld (hl),a
        inc hl
        djnz rail_cell
        inc de
        dec c
        jr nz,rail_section
        ld hl,$4461         ; y=28, x=8.
        ld b,30
rail_pixels:
        ld (hl),$ff
        inc hl
        djnz rail_pixels
        ld hl,$5880         ; Controls row.
        ld de,$5a80         ; Status row.
        ld b,32
hud_colours:
        ld (hl),$47
        ld a,$45
        ld (de),a
        inc hl
        inc de
        djnz hud_colours
        ld hl,title_text
        ld bc,9*256+8
        call print_large
        ld hl,next_text
        ld bc,9*256+96
        jp print_large

draw_play_labels:
        ld hl,controls_text
        ld bc,33*256+8
        call print_compact
        ld hl,(course_title)
        ld bc,41*256+8
        call print_compact
        ld a,(hole_index)
        add a,'1'
        ld (hole_digit),a
        ld a,(hole_par)
        add a,'0'
        ld (par_digit),a
        ld a,(wind_accel)
        or a
        ld a,'-'
        jr z,wind_arrow_ready
        jp p,tailwind_arrow
        ld a,'<'
        jr wind_arrow_ready
tailwind_arrow:
        ld a,'>'
wind_arrow_ready:
        ld (wind_arrow),a
        ld hl,wind_text
        ld bc,33*256+184
        call print_compact
        ld hl,running_grade
        call format_running
        ld hl,running_text
        ld bc,9*256+184
        jp print_compact

draw_hud:
        call draw_club
        ld a,(strokes)
        ld hl,score_digits
        call write_score_digits
        ld hl,score_text
        ld bc,17*256+184
        call print_compact
        call lie_for_ball
        ld hl,lie_labels
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld bc,161*256+120
        call print_compact
        ld a,(water_notice)
        or a
        ld hl,water_text
        jr nz,print_status
        ld a,(tree_drop)
        or a
        ld hl,tree_text
        jr z,shot_aim_text
        cp 2
        jr nz,print_status
        ld hl,bush_text
        jr print_status
shot_aim_text:
        call on_green
        ld hl,pitch_text
        jr nz,set_aim
        ld hl,putt_text
set_aim:
        ld a,(leftward)
        or a
        ld a,'>'
        jr z,save_aim
        ld a,'<'
save_aim:
        push hl
        ld de,12
        add hl,de
        ld (hl),a
        pop hl
print_status:
        ld bc,161*256+8
        jp print_compact

hole_grade:
        ld a,(hole_par)
        ld b,a
        ld a,(strokes)
        sub b
        ld hl,par_result
        ret z
        jr c,under_par
        dec a
        ld hl,bogey_result
        ret z
        dec a
        ld hl,double_bogey_result
        ret z
        add a,2
        ld hl,over_digits
        call write_score_digits
        ld a,(over_digits)
        cp '0'
        jr nz,over_result_ready
        ld a,(over_digits+1)
        ld (over_digits),a
        ld a,' '
        ld (over_digits+1),a
over_result_ready:
        ld hl,over_par_result
        ret
under_par:
        cp $ff
        ld hl,birdie_result
        ret z
        ld hl,eagle_result
        ret

write_score_digits:
        ld b,'0'-1
score_tens:
        inc b
        sub 10
        jr nc,score_tens
        ld (hl),b
        inc hl
        add a,10+'0'
        ld (hl),a
        ret

record_hole:
        ld a,(hole_index)
        ld e,a
        ld d,0
        ld hl,hole_scores
        add hl,de
        ld a,(strokes)
        ld (hl),a
        ld e,a
        ld d,0
        ld hl,(round_strokes)
        add hl,de
        ld (round_strokes),hl
        ld a,(hole_par)
        ld hl,round_par
        add a,(hl)
        ld (hl),a
        xor a
        ld (next_armed),a
        jp draw_scorecard

scorecard_input:
        call restart_key
        jp z,new_round
        ld a,(hole_index)
        cp holes_per_round-1
        jr nz,scorecard_nav
        ld bc,$bffe
        in a,(c)
        bit 0,a              ; Enter saves a completed round.
        jp z,enter_score_name
scorecard_nav:
        ld bc,$7ffe
        in a,(c)
        bit 2,a              ; M.
        jp z,course_menu
        bit 3,a              ; N. Arm on release so a held key can't skip the card.
        jr z,next_pressed
        ld a,1
        ld (next_armed),a
        jp frame
next_pressed:
        ld a,(next_armed)
        or a
        jp z,frame
        ld a,(hole_index)
        cp holes_per_round-1
        jp z,frame
        inc a
        ld (hole_index),a
        jp load_hole

        if classic_ula=0
hide_flag:
        ld bc,$303b
        ld a,1
        out (c),a
        xor a
        out ($57),a
        out ($57),a
        out ($57),a
        out ($57),a          ; Hide the flag sprite.
        ret
        endif

draw_scorecard:
        call hide_flag
        call hide_foliage
        ld a,$47
        call clear_display
        call draw_header
        ld hl,(course_title)
        ld bc,33*256+24
        call print_compact
        ld hl,card_title
        ld bc,49*256+24
        call print_compact
        call hole_grade
        ld bc,49*256+120
        call print_compact
        ld hl,card_columns
        ld bc,57*256+24
        call print_compact
        ld bc,65*256
card_rows:
        push bc
        ld a,c
        call find_hole
        inc hl
        inc hl
        ld e,(hl)
        pop bc
        push bc
        ld d,c
        inc d
        ld hl,hole_scores
        ld b,0
        add hl,bc
        ld a,(hl)
        pop bc
        push bc
        call draw_card_row
        pop bc
        ld a,b
        add a,8
        ld b,a
        inc c
        ld a,c
        cp holes_per_round
        jr nz,card_rows
        ld a,(round_par)
        ld hl,card_total_par
        call format_unsigned
        ld de,(round_strokes)
        ld hl,card_total_shots
        call format_total
        ld hl,card_total_grade
        call format_running
        ld hl,card_total
        ld bc,145*256+24
        call print_compact
        ld a,(hole_index)
        cp holes_per_round-1
        ld hl,card_next
        jr nz,card_prompt
        ld hl,card_complete
card_prompt:
        ld bc,161*256+24
        jp print_compact

; A = strokes (zero means unplayed), D = hole number, E = par, B = scanline.
draw_card_row:
        push bc
        push af
        ld a,d
        add a,'0'
        ld (card_hole),a
        ld a,e
        add a,'0'
        ld (card_par),a
        ld b,e
        pop af
        or a
        jr z,unplayed_row
        push bc
        push af
        ld hl,card_shots
        call format_unsigned
        pop af
        pop bc
        ld hl,card_grade
        call format_relative
        jr print_card_row
unplayed_row:
        ld hl,card_shots
        call blank_card_field
        ld hl,card_grade
        call blank_card_field
        inc hl
        ld (hl),' '
print_card_row:
        pop bc
        ld c,24
        ld hl,card_row
        jp print_compact
blank_card_field:
        ld (hl),'-'
        inc hl
        ld (hl),' '
        inc hl
        ld (hl),' '
        ret

; A = strokes, B = par, HL = four-character field.
format_relative:
        sub b
        jr z,even_par
        ld (hl),'+'
        jr nc,relative_magnitude
        ld (hl),'-'
        neg
relative_magnitude:
        inc hl
        jp format_unsigned

; HL = four-character round-to-par field.
format_running:
        push hl
        ld a,(round_par)
        ld c,a
        ld b,0
        ld hl,(round_strokes)
        or a
        sbc hl,bc
        ex de,hl
        pop hl
format_signed_total:
        ld a,d
        or e
        jr z,even_par
        bit 7,d
        ld (hl),'+'
        jr z,running_sign_ready
        ld (hl),'-'
        xor a
        sub e
        ld e,a
        sbc a,a
        sub d
        ld d,a
running_sign_ready:
        inc hl
        jp format_total

even_par:
        ld (hl),'E'
        inc hl
        ld (hl),' '
        inc hl
        ld (hl),' '
        inc hl
        ld (hl),' '
        ret

; DE = 0..891, HL = three-character left aligned field.
format_total:
        push hl
        ex de,hl
        ld bc,100
        ld a,'0'-1
total_hundreds:
        inc a
        or a
        sbc hl,bc
        jr nc,total_hundreds
        add hl,bc
        ld e,l
        pop hl
        cp '0'
        jr z,small_total
        ld (hl),a
        inc hl
        ld a,e
        jp write_score_digits
small_total:
        ld a,e
format_unsigned:
        cp 10
        jr nc,format_tens
        add a,'0'
        ld (hl),a
        inc hl
        ld (hl),' '
        jr pad_score
format_tens:
        call write_score_digits
pad_score:
        inc hl
        ld (hl),' '
        ret

; Draw a 3x5 glyph in a 4x8 cell, keeping its neighbouring nibble.
; HL = string, B = top glyph scanline, C = pixel x.
print_compact:
        ld a,(hl)
        or a
        ret z
        inc hl
        push hl
        push bc
        call glyph_address
        pop bc
        push bc
        call pixel_address
        ld b,5
        bit 2,c
        jr nz,compact_right
compact_left_row:
        ld a,(de)
        rrca
        rrca
        rrca
        ld c,a
        ld a,(hl)
        and $0f
        or c
        ld (hl),a
        inc de
        inc h
        djnz compact_left_row
        jr compact_next
compact_right:
        ld a,(de)
        add a,a
        ld c,a
        ld a,(hl)
        and $f0
        or c
        ld (hl),a
        inc de
        inc h
        djnz compact_right
compact_next:
        pop bc
        pop hl
        ld a,c
        add a,4
        ld c,a
        jr print_compact

; The title uses the same glyphs doubled in both dimensions.
print_large:
        ld a,(hl)
        or a
        ret z
        inc hl
        push hl
        push bc
        call glyph_address
        pop bc
        push bc
        ld a,5
large_row:
        push af
        push de
        ld a,(de)
        ld hl,double_pixels
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        push af
        call pixel_address
        pop af
        ld (hl),a
        inc b
        push af
        call pixel_address
        pop af
        ld (hl),a
        inc b
        pop de
        inc de
        pop af
        dec a
        jr nz,large_row
        pop bc
        pop hl
        ld a,c
        add a,8
        ld c,a
        jr print_large

glyph_address:
        cp 'A'
        jr c,digit_glyph
        cp 'Z'+1
        jr nc,special_glyph
        sub 'A'
        jr glyph_index
digit_glyph:
        cp '0'
        jr c,special_glyph
        cp '9'+1
        jr nc,special_glyph
        sub '0'-26
        jr glyph_index
special_glyph:
        ld hl,special_chars
        ld bc,7
        cpir
        ld a,36            ; Fall back to a space.
        jr nz,glyph_index
        ld a,42
        sub c
glyph_index:
        ld l,a
        ld h,0
        ld e,a
        ld d,0
        add hl,hl
        add hl,hl
        add hl,de
        ld de,compact_font
        add hl,de
        ex de,hl
        ret

draw_meter:
        call on_green
        ld b,4
        jr nz,meter_scale
        ld b,6
meter_scale:
        ld a,(charge)
        ld c,0
meter_divide:
        sub b
        jr c,meter_pixels
        inc c
        jr meter_divide
meter_pixels:
        ld hl,$50c3          ; y=176, x=24.
        ld b,25
meter_cell:
        ld a,c
        or a
        ld a,$81
        jr z,paint_meter
        dec c
        ld a,$ff
paint_meter:
        ld (hl),$ff
        inc h
        ld (hl),a
        inc h
        ld (hl),a
        inc h
        ld (hl),$ff
        dec h
        dec h
        dec h
        inc l
        djnz meter_cell
        ret

        include "clubs.asm"
        if classic_ula
        include "zxspectrum/ula.asm"
        else
        include "hazards.asm"
        endif
        include "trees.asm"
        include "foliage.asm"
        include "leaderboard.asm"
        include "courses.asm"
course_choices:
        dw course_links,links_title,course_park,park_title,course_old,old_title
links_title:    db "AYRSHIRE AND THE LINKS",0
park_title:     db "PARKLAND",0
old_title:      db "ST ANDREWS LINKS",0
menu_title:     db "CHOOSE A 9-HOLE COURSE",0
menu_links:     db "1  AYRSHIRE AND THE LINKS",0
menu_links_detail: db "LONG PAR 4S AND 5S / WATER AND BUNKERS",0
menu_park:      db "2  PARKLAND",0
menu_park_detail: db "PAR 3S AND 4S / HILLS AND VALLEYS",0
menu_old:       db "3  ST ANDREWS LINKS",0
menu_old_detail: db "WIDE GREENS / BUNKERS AND WATER",0
menu_leaderboard: db "L  LEADERBOARD",0
pixel_masks:
        db $80,$40,$20,$10,8,4,2,1
double_pixels:  db $00,$0c,$30,$3c,$c0,$cc,$f0,$fc
rail_colours:   db $42,$46,$44,$45,$41,$43
lie_inks:       db $44,$04,$46,$45,$41
roll_drag:      db 18,32,44,5
lie_labels:     dw fairway_label,rough_label,bunker_label,green_label
fairway_label:  db "LIE FAIRWAY",0
rough_label:    db "LIE ROUGH  ",0
bunker_label:   db "LIE BUNKER ",0
green_label:    db "LIE GREEN  ",0
title_text:     db "THE GOLFER",0
next_text:      db "NEXT",0
score_text:     db "PAR "
par_digit:      db "3  SHOTS "
score_digits:   db "00",0
controls_text:  db "O/P AIM   SPACE SHOOT   C CLUB   R RESET",0
wind_text:      db "WIND "
wind_arrow:     db ">"
                db "   HOLE "
hole_digit:     db "1",0
running_text:   db "ROUND "
running_grade:  db "E   ",0
pitch_text:     db "PITCH   AIM >           ",0
putt_text:      db "PUTT    AIM >           ",0
water_text:     db "WATER! +1  BALL DROPPED ",0
tree_text:      db "TREE HIT / BALL DROPPED ",0
bush_text:      db "BUSH HIT / BALL STOPPED ",0
par_result:     db "PAR EVEN   ",0
birdie_result:  db "BIRDIE -1  ",0
eagle_result:   db "EAGLE -2   ",0
bogey_result:   db "BOGEY +1   ",0
double_bogey_result: db "DOUBLE BOGEY +2",0
over_par_result: db "OVER PAR +"
over_digits:    db "00",0
card_title:     db "SCORECARD",0
card_columns:   db "HOLE     PAR    SHOTS   +/-",0
card_row:       db "  "
card_hole:      db "1      "
card_par:       db "3      "
card_shots:     db "       "
                db " "
card_grade:     db "    ",0
card_total:     db "TOTAL    "
card_total_par: db "       "
card_total_shots: db "        "
card_total_grade: db "    ",0
card_next:      db "N NEXT HOLE   R RESTART ROUND   M COURSES",0
card_complete:  db "ENTER SAVE SCORE   R NEW ROUND   M COURSES",0

; The Gaffer Next dashboard glyphs (tools/dashboard.py), in A-Z and 0-9 order.
special_chars:  db " /!<>+-"
compact_font:
        db 2,5,7,5,5, 6,5,6,5,6, 3,4,4,4,3, 6,5,5,5,6
        db 7,4,6,4,7, 7,4,6,4,4, 3,4,5,5,3, 5,5,7,5,5
        db 7,2,2,2,7, 1,1,1,5,2, 5,5,6,5,5, 4,4,4,4,7
        db 5,7,7,5,5, 5,7,7,7,5, 2,5,5,5,2, 6,5,6,4,4
        db 2,5,5,7,3, 6,5,6,5,5, 3,4,2,1,6, 7,2,2,2,2
        db 5,5,5,5,7, 5,5,5,5,2, 5,5,7,7,5, 5,5,2,5,5
        db 5,5,2,2,2, 7,1,2,4,7
        db 7,5,5,5,7, 2,6,2,2,7, 7,1,7,4,7, 7,1,7,1,7
        db 5,5,7,1,1, 7,4,7,1,7, 7,4,7,5,7, 7,1,2,2,2
        db 7,5,7,5,7, 7,5,7,1,7
        db 0,0,0,0,0, 1,1,2,4,4, 2,2,2,0,2, 1,2,4,2,1, 4,2,1,2,4
        db 0,2,7,2,0, 0,0,7,0,0

clear_px:       equ $e3
white_px:       equ $ff
red_px:         equ $e0
        if classic_ula=0
ball_pattern:
        db clear_px,white_px,white_px,white_px
        defs 12,clear_px
        db white_px,white_px,white_px,white_px,white_px
        defs 11,clear_px
        db white_px,white_px,white_px,white_px,white_px
        defs 11,clear_px
        db white_px,white_px,white_px,white_px,white_px
        defs 11,clear_px
        db clear_px,white_px,white_px,white_px
        defs 12+11*16,clear_px
flag_pattern:
        db white_px
        defs 8,red_px
        defs 7,clear_px
        db white_px
        defs 6,red_px
        defs 9,clear_px
        db white_px
        defs 4,red_px
        defs 11,clear_px
        db white_px
        defs 2,red_px
        defs 13,clear_px
        db white_px,red_px
        defs 14,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        db white_px
        defs 15,clear_px
        endif

ball_x:         dw 0
ball_y:         dw 0
velocity_x:     dw 0
velocity_y:     dw 0
state:          db 0
charge:         db 0
shot_power:     db 0
backspin:       db 0
charging:       db 0
leftward:       db 0
strokes:        db 0
previous_lie_x: dw 0
water_notice:   db 0
hole_index:     db 0
hole_scores:    defs holes_per_round,0
round_strokes:  dw 0
round_par:      db 0
course_ink:     db 0
next_armed:     db 0
course_base:    dw 0
course_title:   dw 0
course:
tee_x:          db 0
cup_x:          db 0
hole_par:       db 0
water_level:    db 0
wind_accel:     dw 0
terrain_spans:  defs 18,0
heights:        dw 0
tree_positions: defs 2,0
bush_position:  db 0
course_end:
