# === METADATA ===
KOSAIO_TOOL_ID="sh4der-pvr"
KOSAIO_TOOL_NAME="SH4DER-PVR"
KOSAIO_TOOL_DESC="PVR visual effects library for Dreamcast (shadows, glow, water, normal maps)"
KOSAIO_TOOL_TAGS=("graphics" "pvr" "effects" "library" "sh4der" "shadows" "sh4zam")
KOSAIO_TOOL_TYPE=("lib")
KOSAIO_TOOL_DEPS=("build-essential" "git" "python3")

# === SOURCE CONTROL ===
KOSAIO_TOOL_REPO="https://github.com/JiltedValkyrie/SH4DER-PVR.git"
KOSAIO_TOOL_BRANCH=""
KOSAIO_TOOL_CLONE_RECURSIVE=true

# === BUILD OPTIONS ===
KOSAIO_TOOL_BUILD_SYSTEM="make"
KOSAIO_TOOL_BUILD_DIR=""
KOSAIO_TOOL_BUILD_SUBDIR="."
# The hook runs `make dc` with SH4ZAM/KOSMATHS pointing at the submodules.
KOSAIO_TOOL_BUILD_TARGET="dc"
KOSAIO_TOOL_TOOLCHAIN=""
KOSAIO_TOOL_ARGS=()

# === INSTALLATION ===
# The hook copies the static library, headers and KOSMOS Maths headers into
# the KOS addons tree.
KOSAIO_TOOL_INSTALL_METHOD="none"
KOSAIO_TOOL_BINARIES=()
KOSAIO_TOOL_BINARY_SUBDIR=""
KOSAIO_TOOL_INSTALLATION_FOLDER="${KOS_BASE}/addons"
KOSAIO_TOOL_INSTALLATION_LIBDIR="lib/dreamcast"
KOSAIO_TOOL_INSTALLATION_INCLUDEDIR="include/sh4der"

# === PATCHES ===
KOSAIO_TOOL_PATCHES=()

# === UNINSTALL & HEALTH ===
KOSAIO_TOOL_CAN_MAKE_CLEAN=true
KOSAIO_TOOL_LIBS=(
    "${KOS_BASE}/addons/lib/dreamcast/libsh4der_core.a"
)
KOSAIO_TOOL_INCLUDE_DIRS=(
    "${KOS_BASE}/addons/include/sh4der"
    "${KOS_BASE}/addons/include/kosmaths"
)

# === RICH MESSAGING ===
KOSAIO_TOOL_INSTALL_CONFIRM=false
KOSAIO_TOOL_POSTINSTALL_MESSAGE=""
KOSAIO_TOOL_BUILD_WARNING=()
KOSAIO_TOOL_INSTALL_WARNING=()
KOSAIO_TOOL_INFO_EXTRA=(
    "${C_YELLOW}Context:${C_RESET} Shadow maps, normal maps, reflections and screen effects for the Dreamcast PVR."
    "${C_YELLOW}Usage:${C_RESET}   ${C_CYAN}#include \"sh4der_psm_raster.h\"${C_RESET} + ${C_CYAN}-lsh4der_core -lsh4zam${C_RESET}."
    "${C_YELLOW}Flags:${C_RESET}   include ${C_CYAN}\$(KOSAIO_MK)/sh4der-pvr.mk${C_RESET} in your project Makefile."
    "${C_YELLOW}Depends:${C_RESET} SH4ZAM port (${C_CYAN}kosaio install sh4zam${C_RESET})."
    "${C_YELLOW}License:${C_RESET} ${C_YELLOW}Custom, not MIT${C_RESET}: attribution required; no standalone resale."
)
