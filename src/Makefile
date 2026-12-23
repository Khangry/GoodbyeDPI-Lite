ifndef MSYSTEM
	CPREFIX = x86_64-w64-mingw32-
endif

WINDIVERTHEADERS = ../../../include
WINDIVERTLIBS = ../../binary
MINGWLIB = /usr/x86_64-w64-mingw32/lib/

TARGET = goodbyedpi.exe
# Linking SSP does not work for some reason, the executable doesn't start.
#LIBS = -L$(WINDIVERTLIBS) -Wl,-Bstatic -lssp -Wl,-Bdynamic -lWinDivert -lws2_32
LIBS = -L$(WINDIVERTLIBS) -lWinDivert -lws2_32 -l:libssp.a
CC = $(CPREFIX)gcc

CCWINDRES = $(CPREFIX)windres
ifeq (, $(shell which $(CPREFIX)windres))
	CCWINDRES = windres
endif

OPT ?= -Os
CFLAGS = -std=c99 -pie -fPIE -pipe -isystem $(WINDIVERTHEADERS) -L$(WINDIVERTLIBS) \
         $(OPT) -D_FORTIFY_SOURCE=2 -fstack-protector \
         -Werror=format -Wall -Wextra -Wpedantic -Wformat=2 -Wformat-overflow=2 -Wformat-truncation=2 \
         -Wformat-security -Wno-format-nonliteral -Wshadow -Wstrict-aliasing=1 \
         -Wnull-dereference -Warray-bounds=2 -Wimplicit-fallthrough=3 \
         -Wstringop-overflow=4 \
         -Wformat-signedness -Wstrict-overflow=2 -Wcast-align=strict \
         -Wfloat-equal -Wcast-align -Wsign-conversion \
         #-fstack-protector-strong
LDFLAGS = $(OPT) -Wl,--gc-sections -fstack-protector -Wl,-O1,-pie,--dynamicbase,--nxcompat,--sort-common,--as-needed \
-Wl,--disable-auto-image-base

ifeq ($(CC),clang)
    # lld uses --pic-executable and --dynamicbase on PE targets.
    comma := ,
    LDFLAGS := $(subst $(comma)-pie$(comma),$(comma),$(LDFLAGS))
    CFLAGS += -Wno-unknown-warning-option -Wno-unused-command-line-argument
endif

ifdef BIT64
	LDFLAGS += -Wl,--high-entropy-va -Wl,--pic-executable,-e,mainCRTStartup
else
	CFLAGS += -m32
	LDFLAGS += -Wl,--pic-executable,-e,_mainCRTStartup -m32
endif

.PHONY: default all clean

default: $(TARGET)
all: default

OBJECTS = $(patsubst %.c, %.o, $(wildcard *.c utils/*.c)) goodbyedpi-rc.o
HEADERS = $(wildcard *.h utils/*.h)

%.o: %.c $(HEADERS)
	$(CC) $(CFLAGS) -c $< -o $@

goodbyedpi-rc.o: goodbyedpi-rc.rc goodbyedpi.exe.manifest icon.ico
	$(CCWINDRES) goodbyedpi-rc.rc goodbyedpi-rc.o

.PRECIOUS: $(TARGET) $(OBJECTS)

$(TARGET): $(OBJECTS)
	$(CC) $(OBJECTS) $(LDFLAGS) $(LIBS) -s -o $@

clean:
	-rm -f *.o utils/*.o
	-rm -f $(TARGET)

.PHONY: test
test: $(filter-out goodbyedpi.o goodbyedpi-rc.o,$(OBJECTS))
	cp $(WINDIVERTLIBS)/WinDivert.dll ../work/
	$(CC) $(CFLAGS) ../tests/unit.c $^ $(LDFLAGS) $(LIBS) -o ../work/unit.exe
	../work/unit.exe
	$(CC) $(CFLAGS) ../tests/cli.c $^ $(LDFLAGS) $(LIBS) -o ../work/cli.exe
	bash ../tests/cli.sh
