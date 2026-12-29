# === METADATA ===
KOSAIO_TOOL_ID="ramcast"
KOSAIO_TOOL_NAME="ramcast"
KOSAIO_TOOL_DESC="Memory manager for Dreamcast homebrew (islands, tagged heap, debug companion) with PC 64/32-bit builds"
KOSAIO_TOOL_TAGS=("memory" "allocator" "library" "dreamcast" "sh4zam" "debug" "pc")
KOSAIO_TOOL_TYPE=("lib")
KOSAIO_TOOL_DEPS=("build-essential" "git" "gcc-multilib")

# === SOURCE CONTROL ===
KOSAIO_TOOL_REPO="https://github.com/Shockblast/ramcast.git"
KOSAIO_TOOL_BRANCH=""

# === BUILD OPTIONS ===
KOSAIO_TOOL_BUILD_SYSTEM="make"
KOSAIO_TOOL_BUILD_DIR=""
KOSAIO_TOOL_BUILD_SUBDIR="."
# The hook builds the Dreamcast base, wrap and debug companion libraries
# (make debug_dc) with the KOS toolchain, plus the Linux 64/32-bit host
# libraries (make debug_pc debug_pc32) for PC debugging.
KOSAIO_TOOL_BUILD_TARGET="dc"
KOSAIO_TOOL_TOOLCHAIN=""
KOSAIO_TOOL_ARGS=()

# === INSTALLATION ===
# The hook runs install_dreamcast (KOS sysroot, or ${KOS_BASE}/addons on older
# KOS) and install_linux/install_linux32 into ${KOSAIO_DIR}/data/{lib,include}.
KOSAIO_TOOL_INSTALL_METHOD="none"
KOSAIO_TOOL_BINARIES=()
KOSAIO_TOOL_BINARY_SUBDIR=""
KOSAIO_TOOL_INSTALLATION_FOLDER="${KOS_BASE}/addons"
KOSAIO_TOOL_INSTALLATION_LIBDIR="lib/dreamcast"
KOSAIO_TOOL_INSTALLATION_INCLUDEDIR="include/ramcast"

# === PATCHES ===
KOSAIO_TOOL_PATCHES=()

# === UNINSTALL & HEALTH ===
KOSAIO_TOOL_CAN_MAKE_CLEAN=true
KOSAIO_TOOL_LIBS=(
    "${KOS_BASE}/sysroot/dreamcast/lib/libramcast_dc.a"
    "${KOSAIO_DIR}/data/lib/ramcast/64/libramcast_pc.a"
    "${KOSAIO_DIR}/data/lib/ramcast/32/libramcast_pc32.a"
)
KOSAIO_TOOL_INCLUDE_DIRS=(
    "${KOS_BASE}/sysroot/dreamcast/include/ramcast"
    "${KOSAIO_DIR}/data/include/ramcast"
)

# === RICH MESSAGING ===
KOSAIO_TOOL_INSTALL_CONFIRM=false
KOSAIO_TOOL_POSTINSTALL_MESSAGE=""
KOSAIO_TOOL_BUILD_WARNING=()
KOSAIO_TOOL_INSTALL_WARNING=()
KOSAIO_TOOL_INFO_EXTRA=(
    "${C_YELLOW}Context:${C_RESET} Tagged heap + resettable islands memory manager for Dreamcast homebrew; also builds on Linux (64/32-bit) for PC debugging."
    "${C_YELLOW}Usage:${C_RESET}   ${C_CYAN}#include <ramcast/ramcast.h>${C_RESET} + ${C_CYAN}-lramcast_dc${C_RESET} (plus ${C_CYAN}-lsh4zam${C_RESET} when SH4ZAM is enabled), or ${C_CYAN}-lramcast_pc${C_RESET} / ${C_CYAN}-lramcast_pc32${C_RESET} on Linux."
    "${C_YELLOW}Extra libs:${C_RESET} ${C_CYAN}libramcast_debug_*.a${C_RESET} (canaries/tracking) and ${C_CYAN}libramcast_wrap_*.a${C_RESET} (malloc --wrap)."
    "${C_YELLOW}Flags:${C_RESET}   include ${C_CYAN}\$(KOSAIO_MK)/ramcast.mk${C_RESET} in your project Makefile (DC, PC 64 and PC 32 flags)."
    "${C_YELLOW}Config:${C_RESET}  Edit options with ${C_CYAN}kosaio config ramcast${C_RESET} (USE_SH4ZAM, RAMCAST_INTERNAL_KB, etc.)."
)
