tree_height:    equ 22
tree_radius:    equ 5         ; Canopy plus one pixel for the ball.
tree_rows:      equ 13
bush_height:    equ 7

check_obstacles:
        call check_tree_hit
        ld a,1
        ret c
        call check_bush_hit
        ld a,2
        ret

check_bush_near:
        ld a,(tree_drop)
        or a
        ret nz
        ld a,(bush_position)
        or a
        ret z
        ld c,a
        ld a,(previous_lie_x+1)
        sub c
        add a,5
        cp 11
        jr c,miss_canopy
        ld a,(ball_x+1)
        sub c
        add a,5
        cp 11
        ret

check_bush_hit:
        call check_bush_near
        ret nc
        ld a,c
        call terrain_height
        ld e,a
        ld a,(ball_y+1)
        add a,bush_height-1
        sub e
        cp bush_height
        ret

check_bush_roll:
        call check_bush_near
        ret nc
        ld a,2
        ld (tree_drop),a
        ret

check_tree_hit:
        ld a,(tree_drop)
        or a
        ret nz
        ld a,(tree_positions)
        call check_canopy
        ret c
        ld a,(tree_positions+1)
        jr check_canopy

; A is the tree's x. Return carry only when the ball meets its canopy.
check_canopy:
        or a
        ret z
        ld c,a
        ld a,(previous_lie_x+1)
        sub c
        add a,tree_radius
        cp tree_radius*2+1
        jr c,miss_canopy     ; A shot launched underneath can clear its own tree.
        ld a,(ball_x+1)
        sub c
        add a,tree_radius
        cp tree_radius*2+1
        ret nc
        push bc
        ld a,c
        call terrain_height
        pop bc
        ld e,a
        ld a,(ball_y+1)
        add a,tree_height-1  ; The sprite's centre is one pixel above ball_y.
        sub e
        cp tree_rows
        ret nc
        ld e,a
        ld d,0
        ld hl,tree_shape
        add hl,de
        ld b,(hl)
        inc b
        ld a,(ball_x+1)
        sub c
        add a,b
        ld d,a
        ld a,b
        add a,a
        inc a
        ld b,a
        ld a,d
        cp b
        ret
miss_canopy:
        or a
        ret

drop_from_tree:
        ld (tree_drop),a
        ld hl,0
        ld (velocity_x),hl
        ld l,48
        ld (velocity_y),hl
        ret

        if classic_ula=0
draw_trees:
        call hide_foliage
        ld a,(tree_positions)
        ld d,3
        call draw_tree
        ld a,(tree_positions+1)
        ld d,5
draw_tree:
        or a
        ret z
        ld e,tree_height
        call foliage_position
        ld e,$88
        call foliage_sprite
        inc d
        ld a,c
        add a,16
        ld c,a
        ld e,$89
        jp foliage_sprite
draw_bush:
        ld a,(bush_position)
        or a
        ret z
        ld de,7*256+bush_height
        call foliage_position
        ld e,$8a
        jp foliage_sprite

; A = world x, D = sprite slot, E = obstacle height.
; Return B/C = sprite x/y and H = the ninth x bit.
foliage_position:
        push de
        push af
        call terrain_height
        pop bc
        pop de
        add a,32
        sub e
        ld c,a
        ld a,b
        add a,32-7
        ld b,a
        ld h,0
        rl h
        ret

foliage_sprite:
        push bc
        ld bc,$303b
        ld a,d
        out (c),a
        pop bc
        ld a,b
        out ($57),a
        ld a,c
        out ($57),a
        ld a,h
        out ($57),a
        ld a,e
        out ($57),a
        ret

hide_foliage:
        ld bc,$303b
        ld a,3
        out (c),a
        ld b,20
        xor a
hide_plant_byte:
        out ($57),a
        djnz hide_plant_byte
        ret

; Patterns 8-10 follow the six impact frames in sprite RAM.
upload_foliage:
        ld bc,$303b
        ld a,8
        out (c),a
        ld hl,foliage_pixels
        ld bc,3*256
upload_plant_pixel:
        ld a,(hl)
        inc hl
        sub '0'
        ld e,a
        ld d,0
        push hl
        ld hl,foliage_palette
        add hl,de
        ld a,(hl)
        pop hl
        out ($5b),a
        dec bc
        ld a,b
        or c
        jr nz,upload_plant_pixel
        ret
        endif

tree_shape:
        db 1,1,2,2,3,3,4,4,4,4,3,3,2,0
bush_shape:
        db 1,2,3,4,4,4,3,0
tree_drop:      db 0
