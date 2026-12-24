ASSEMBLER ?= z80asm
NODE ?= node

# The original z80asm and z88dk use different output flag syntax.
ifneq ($(findstring z88dk-z80asm,$(notdir $(ASSEMBLER))),)
assemble = $(ASSEMBLER) -b -o=$@ $<
else
assemble = $(ASSEMBLER) -o $@ $<
endif

next_sources = golf.asm courses.asm leaderboard.asm trees.asm foliage.asm clubs.asm hazards.asm

.PHONY: all nex spectrum
all: golfer-next.tap golfer-next.nex

nex: golfer-next.nex

spectrum: zxspectrum/golfer-48k-128k.tap

zxspectrum/golfer-48k-128k.tap: zxspectrum/golfer-48k-128k.bin make-tap.mjs
	$(NODE) make-tap.mjs $< $@

zxspectrum/golfer-48k-128k.bin: zxspectrum/golf.asm zxspectrum/ula.asm golf.asm courses.asm leaderboard.asm trees.asm foliage.asm clubs.asm
	$(assemble)

golfer-next.tap: golf.bin make-tap.mjs
	$(NODE) make-tap.mjs golf.bin $@

golf.bin: next.asm $(next_sources)
	$(assemble)

golfer-next.nex: golf-nex.bin make-nex.mjs
	$(NODE) make-nex.mjs $< $@

golf-nex.bin: next-nex.asm $(next_sources)
	$(assemble)
