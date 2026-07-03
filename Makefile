ASM=wla-65816
LINK=wlalink

all: build/game.sfc

build/main.o: main.asm
	mkdir -p build
	$(ASM) -o build/main.o main.asm

build/game.sfc: build/main.o linkfile
	$(LINK) -v linkfile build/game.sfc

clean:
	rm -rf build