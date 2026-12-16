# === METADATA ===
KOSAIO_TOOL_ID="accucast"
KOSAIO_TOOL_NAME="accucast"
KOSAIO_TOOL_DESC="Experimental cycle-accurate LLE Dreamcast emulator (Rust, Vulkan, dcload-ip, GDB)"
KOSAIO_TOOL_TAGS=("emulator" "testing" "precision" "experimental" "vulkan" "rust" "gdb" "dcload")
KOSAIO_TOOL_TYPE=("emulator")
KOSAIO_TOOL_DEPS=("glslc" "cmake" "ninja-build" "build-essential" "pkg-config" "git" "curl" "ca-certificates" "libvulkan-dev" "libx11-dev" "libxext-dev" "libxrandr-dev" "libxcursor-dev" "libxfixes-dev" "libxi-dev" "libxss-dev" "libxtst-dev" "libxkbcommon-dev" "libwayland-dev" "wayland-protocols" "libdecor-0-dev" "libegl1-mesa-dev" "libasound2-dev" "libpulse-dev" "libpipewire-0.3-dev" "libdbus-1-dev" "libudev-dev" "mesa-vulkan-drivers")

# === SOURCE CONTROL ===
KOSAIO_TOOL_REPO="https://github.com/beigeceleron/accucast.git"
KOSAIO_TOOL_BRANCH="main"
KOSAIO_TOOL_CLONE_RECURSIVE=false

# === BUILD OPTIONS ===
KOSAIO_TOOL_BUILD_SYSTEM="cargo"
KOSAIO_TOOL_BUILD_DIR="target"
KOSAIO_TOOL_BUILD_SUBDIR="target/release"
KOSAIO_TOOL_TOOLCHAIN=""
KOSAIO_TOOL_ARGS=()

# === INSTALLATION ===
KOSAIO_TOOL_INSTALL_METHOD="none"
KOSAIO_TOOL_BINARIES=("accucast")
KOSAIO_TOOL_BINARY_SUBDIR="target/release"
KOSAIO_TOOL_INSTALLATION_FOLDER="${KOSAIO_DIR}/data/exports/accucast"
KOSAIO_TOOL_INSTALLATION_LIBDIR=""
KOSAIO_TOOL_INSTALLATION_INCLUDEDIR=""

# === PATCHES ===
KOSAIO_TOOL_PATCHES=()

# === UNINSTALL & HEALTH ===
KOSAIO_TOOL_LIBS=(
    "${KOSAIO_DIR}/data/repos/accucast/target/release/accucast"
)
KOSAIO_TOOL_INCLUDE_DIRS=()

# === RICH MESSAGING ===
KOSAIO_TOOL_INSTALL_CONFIRM=false
KOSAIO_TOOL_POSTINSTALL_MESSAGE=""
KOSAIO_TOOL_BUILD_WARNING=()
KOSAIO_TOOL_INSTALL_WARNING=()
KOSAIO_TOOL_INFO_EXTRA=(
    "${C_YELLOW}Context:${C_RESET} Cycle-accurate LLE Dreamcast emulator for homebrew testing."
    "${C_YELLOW}Build:${C_RESET}   Cargo release (Rust >= 1.88, SDL3/ImGui built from source)"
    "${C_YELLOW}Runtime:${C_RESET} Needs Vulkan 1.2 and x86-64-v3 (AVX2) by default"
    "${C_YELLOW}BIOS:${C_RESET}    Needs dc_boot.bin + dc_flash.bin (bios/ or DC_BIOS_DIR)"
    "${C_YELLOW}Headless:${C_RESET} ${C_CYAN}accucast boot --disc dcload-ip.cdi --cli --realtime${C_RESET}"
    "${C_YELLOW}Config:${C_RESET}  Edit with ${C_CYAN}kosaio config accucast${C_RESET}"
)
