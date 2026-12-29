# ramcast.mk - ramcast para KOS (Dreamcast)
# Source: kosaio ramcast.tool, installed into the KOS sysroot (or addons on
# pre-2.2.3 KOS). SH4ZAM comes from the sh4zam port.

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
