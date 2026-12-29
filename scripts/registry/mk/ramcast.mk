# ramcast.mk - ramcast for Dreamcast and Linux PC debugging
# Source: kosaio ramcast.tool. Dreamcast installs into the KOS sysroot (or
# addons on pre-2.2.3 KOS); Linux builds install into
# /opt/kosaio/data/lib/ramcast/{64,32} with headers in
# /opt/kosaio/data/include/ramcast.

# --- Dreamcast (KOS) ---
RAMCAST_DC_USE_SH4ZAM ?= yes

RAMCAST_DC_CFLAGS  := -DPLATFORM_DREAMCAST
RAMCAST_DC_LDFLAGS :=

ifndef KOS_SYSROOT
  RAMCAST_DC_CFLAGS  += -I$(KOS_BASE)/addons/include
  RAMCAST_DC_LDFLAGS += -L$(KOS_BASE)/addons/lib/dreamcast
endif

RAMCAST_DC_LDFLAGS += -lramcast_dc

ifeq ($(RAMCAST_DC_USE_SH4ZAM),yes)
  RAMCAST_DC_CFLAGS  += -DWITH_SH4ZAM
  RAMCAST_DC_LDFLAGS += -lsh4zam
endif

# --- Linux host 64-bit (PC debugging/simulation) ---
RAMCAST_PC_CFLAGS        := -I/opt/kosaio/data/include -DPLATFORM_LINUX
RAMCAST_PC_LDFLAGS       := -L/opt/kosaio/data/lib/ramcast/64 -lramcast_pc -lpthread
RAMCAST_PC_DEBUG_LDFLAGS := -L/opt/kosaio/data/lib/ramcast/64 \
                            -Wl,--whole-archive -lramcast_debug_pc -Wl,--no-whole-archive \
                            -lramcast_pc -lpthread

# --- Linux host 32-bit (PC_SIMULATE_DC debugging/simulation) ---
RAMCAST_PC32_CFLAGS        := -I/opt/kosaio/data/include -DPLATFORM_LINUX -m32
RAMCAST_PC32_LDFLAGS       := -m32 -L/opt/kosaio/data/lib/ramcast/32 -lramcast_pc32 -lpthread
RAMCAST_PC32_DEBUG_LDFLAGS := -m32 -L/opt/kosaio/data/lib/ramcast/32 \
                              -Wl,--whole-archive -lramcast_debug_pc32 -Wl,--no-whole-archive \
                              -lramcast_pc32 -lpthread
