; Sprite 2 carries one of three cyan splash or yellow sand frames.
; A = first pattern (2 water, 5 sand).
start_effect:
        ld (effect_pattern),a
        ld a,(ball_x+1)
        ld (effect_x),a
        call terrain_height
        add a,20
        ld (effect_y),a
        ld a,16
        ld (effect_timer),a
        ret

tick_effect:
        ld a,(effect_timer)
        or a
        ret z
        dec a
        ld (effect_timer),a
        jr z,hide_effect
        ld e,0
        cp 11
        jr nc,draw_effect
        inc e
        cp 6
        jr nc,draw_effect
        inc e
draw_effect:
        ld bc,$303b
        ld a,2
        out (c),a
        ld a,(effect_x)
        add a,24
        ld d,0
        rl d
        out ($57),a
        ld a,(effect_y)
        out ($57),a
        ld a,d
        out ($57),a
        ld a,(effect_pattern)
        add a,e
        or $80
        out ($57),a
        ret

hide_effect:
        ld bc,$303b
        ld a,2
        out (c),a
        xor a
        out ($57),a
        out ($57),a
        out ($57),a
        out ($57),a
        ret

effect_timer:   db 0
effect_pattern: db 0
effect_x:       db 0
effect_y:       db 0
impact_patterns:
        defs 135,$e3
        db $1f
        db $1f
        defs 13,$e3
        db $1f
        defs 2,$e3
        db $1f
        defs 11,$e3
        db $1f
        defs 4,$e3
        db $1f
        defs 28,$e3
        db $1f
        db $1f
        defs 55,$e3
        defs 86,$e3
        db $1f
        defs 2,$e3
        db $1f
        defs 13,$e3
        db $1f
        db $1f
        defs 11,$e3
        db $1f
        defs 6,$e3
        db $1f
        defs 7,$e3
        db $1f
        defs 8,$e3
        db $1f
        defs 58,$e3
        db $1f
        db $1f
        defs 55,$e3
        defs 117,$e3
        db $1f
        defs 4,$e3
        db $1f
        defs 25,$e3
        db $1f
        defs 1,$e3
        db $1f
        defs 2,$e3
        db $1f
        defs 1,$e3
        db $1f
        defs 22,$e3
        db $1f
        defs 10,$e3
        db $1f
        defs 9,$e3
        db $1f
        db $1f
        defs 55,$e3
        defs 168,$e3
        db $fc
        defs 13,$e3
        db $fc
        defs 3,$e3
        db $fc
        defs 10,$e3
        db $fc
        defs 1,$e3
        db $fc
        defs 1,$e3
        db $fc
        defs 1,$e3
        db $fc
        defs 52,$e3
        defs 120,$e3
        db $fc
        defs 13,$e3
        db $fc
        defs 3,$e3
        db $fc
        defs 9,$e3
        db $fc
        defs 18,$e3
        db $fc
        defs 3,$e3
        db $fc
        defs 7,$e3
        db $fc
        defs 8,$e3
        db $fc
        defs 67,$e3
        defs 165,$e3
        db $fc
        defs 5,$e3
        db $fc
        defs 7,$e3
        db $fc
        defs 5,$e3
        db $fc
        defs 3,$e3
        db $fc
        defs 3,$e3
        db $fc
        defs 5,$e3
        db $fc
        defs 6,$e3
        db $fc
        defs 49,$e3
