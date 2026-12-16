ASSEMBLER ?= z80asm
NODE ?= node

.PHONY: all spectrum
all: golfer-next.tap

spectrum: zxspectrum/golfer-48k-128k.tap

zxspectrum/golfer-48k-128k.tap: zxspectrum/golfer-48k-128k.bin make-tap.mjs
	$(NODE) make-tap.mjs $< $@

zxspectrum/golfer-48k-128k.bin: zxspectrum/golf.asm zxspectrum/ula.asm golf.asm courses.asm leaderboard.asm trees.asm foliage.asm clubs.asm
	$(ASSEMBLER) -o $@ $<

golfer-next.tap: golf.bin make-tap.mjs
	$(NODE) make-tap.mjs golf.bin $@

golf.bin: next.asm golf.asm courses.asm leaderboard.asm trees.asm foliage.asm clubs.asm hazards.asm
	$(ASSEMBLER) -o $@ $<
