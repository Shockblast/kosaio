# sh4der-pvr.mk - SH4DER-PVR for KOS (Dreamcast)
# Source: kosaio sh4der-pvr.tool, installed to $(KOS_BASE)/addons
# Headers: sh4der + KOSMOS Maths (ksma_*) ; SH4ZAM comes from the sh4zam port.

SH4DER_PVR_DC_CFLAGS  := -I$(KOS_BASE)/addons/include/sh4der -I$(KOS_BASE)/addons/include/kosmaths
SH4DER_PVR_DC_LDFLAGS := -L$(KOS_BASE)/addons/lib/dreamcast -lsh4der_core -lsh4zam
