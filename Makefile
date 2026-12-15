ASSEMBLER ?= z80asm
NODE ?= node

.PHONY: all
all: golfer-next.tap

golfer-next.tap: golf.bin make-tap.mjs
	$(NODE) make-tap.mjs golf.bin $@

golf.bin: golf.asm courses.asm leaderboard.asm trees.asm foliage.asm clubs.asm hazards.asm
	$(ASSEMBLER) -o $@ $<
