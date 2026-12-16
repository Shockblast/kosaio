#!/bin/bash
# scripts/registry/hooks/accucast.sh
# Build hook + health check for accucast emulator.
# Manages a local Rust stable toolchain (>= 1.88) and builds with Cargo.
# Loaded automatically by helper_loader.sh

KOSAIO_RUST_DIR="${KOSAIO_DIR}/data/lib/rust"
KOSAIO_ACCUCAST_MIN_RUST_MAJOR=1
KOSAIO_ACCUCAST_MIN_RUST_MINOR=88

kosaio_tool_build() {
	local tool_dir
	tool_dir=$(__get_tool_dir)
	[ -d "$tool_dir" ] || { log_error "accucast source missing. Run 'kosaio clone accucast' first."; return 1; }

	_accucast_load_cfg

	# Forward explicit cargo args, stripping KOSAIO lifecycle flags from updates.
	local extra_args=()
	local arg
	for arg in "$@"; do
		case "$arg" in
			--build|--force) ;;
			*) extra_args+=("$arg") ;;
		esac
	done

	local build_args=("${KOSAIO_TOOL_ARGS[@]}" "${extra_args[@]}")
	local rustflags="${KOSAIO_ACCUCAST_RUSTFLAGS:-}"

	_accucast_ensure_rust || return 1

	cd "$tool_dir" || return 1

	log_info --draw-line "Building accucast (Cargo release)..."
	log_warn "First build compiles SDL3, Dear ImGui and Rust dependencies; this can take a while."

	if [ -n "$rustflags" ]; then
		export RUSTFLAGS="$rustflags"
		log_info "Using RUSTFLAGS=${C_CYAN}${rustflags}${C_RESET}"
	fi

	cargo build --release --locked -p accucast "${build_args[@]}" || {
		log_error "accucast build failed."
		return 1
	}

	log_success "accucast built: ${tool_dir}/target/release/accucast"
}

kosaio_tool_install() {
	kosaio_reg_clone || return 1
	kosaio_reg_build "$@" || return 1
	kosaio_reg_apply || return 1

	log_box --success "ACCUCAST INSTALLED — PRECISION EMULATOR" \
		"${C_YELLOW}Binary:${C_RESET}  ./data/repos/accucast/target/release/accucast" \
		"${C_YELLOW}Export:${C_RESET}  ./data/exports/accucast/accucast" \
		"${C_YELLOW}BIOS:${C_RESET}    Put dc_boot.bin + dc_flash.bin in bios/ or set DC_BIOS_DIR" \
		"${C_YELLOW}Run:${C_RESET}     accucast boot --disc game.gdi" \
		"${C_YELLOW}CLI:${C_RESET}     accucast boot --disc dcload-ip.cdi --cli --realtime" \
		"${C_YELLOW}dcload:${C_RESET}  dc-tool-ip -t 127.0.0.2 -x program.elf" \
		"${C_YELLOW}Note:${C_RESET}    Requires Vulkan 1.2; experimental and not full speed." \
		"${C_YELLOW}Portable:${C_RESET} Enable RUSTFLAGS in 'kosaio config accucast' (no AVX2)."
	log_success "accucast installation complete."
}

kosaio_tool_apply() {
	local tool_dir
	tool_dir=$(__get_tool_dir)

	if [ ! -f "${tool_dir}/target/release/accucast" ]; then
		log_error "accucast binary not found at ${tool_dir}/target/release/accucast. Build it first."
		return 1
	fi

	kosaio_tool_export || return 1
	kosaio_state_set container "$ID"
	log_success "accucast applied (exported to ${KOSAIO_DIR}/data/exports/accucast/)."
}

kosaio_tool_export() {
	local tool_dir
	tool_dir=$(__get_tool_dir)
	local host_out="${KOSAIO_DIR}/data/exports/accucast"
	local binary="${tool_dir}/target/release/accucast"

	if [ ! -f "$binary" ]; then
		log_error "accucast binary not found at $binary. Run 'kosaio build accucast' first."
		return 1
	fi

	mkdir -p "$host_out"
	cp -v "$binary" "${host_out}/accucast"

	# MIT license and third-party notices must accompany any copy (SDL3, ImGui, etc.).
	local doc
	for doc in LICENSE NOTICE README.md; do
		if [ -f "${tool_dir}/${doc}" ]; then
			cp -v "${tool_dir}/${doc}" "${host_out}/"
		fi
	done

	log_success "Export complete: ${host_out}/accucast"
}

kosaio_tool_info() {
	local tool_dir
	tool_dir=$(__get_tool_dir)
	local binary="${tool_dir}/target/release/accucast"
	local status="${C_RED}Not Compiled${C_RESET}"
	[ -f "$binary" ] && status="${C_GREEN}Compiled${C_RESET}"

	local rust_label="not installed (build installs stable >= 1.88)"
	local rust_ver
	if rust_ver=$(_accucast_rustc_version 2>/dev/null); then
		rust_label="v${rust_ver}"
		_accucast_rust_supported || rust_label="${rust_ver} (needs >= 1.88)"
	fi

	log_box --info "ACCUCAST: PRECISION DREAMCAST EMULATOR" \
		"${C_YELLOW}Status:${C_RESET}  ${status}" \
		"${C_YELLOW}Source:${C_RESET}  ${tool_dir}" \
		"${C_YELLOW}Rust:${C_RESET}    ${rust_label} (local: ${KOSAIO_RUST_DIR})" \
		"${C_YELLOW}BIOS:${C_RESET}    Needs dc_boot.bin + dc_flash.bin" \
		"${C_YELLOW}Export:${C_RESET}  ${KOSAIO_DIR}/data/exports/accucast/accucast"
}

kosaio_tool_check_health() {
	local tool_dir
	tool_dir=$(__get_tool_dir)
	local binary="${tool_dir}/target/release/accucast"

	if [ ! -d "$tool_dir" ]; then
		log_box --info "accucast — Health Check" \
			"${C_YELLOW}Status:${C_RESET} ${C_RED}Not Installed${C_RESET}" \
			"" \
			"${C_RED}✗${C_RESET} Source missing at ${tool_dir}"
		return 1
	fi

	if [ ! -f "$binary" ]; then
		log_box --info "accucast — Health Check" \
			"${C_YELLOW}Status:${C_RESET} ${C_YELLOW}Not Compiled${C_RESET}" \
			"" \
			"${C_GREEN}✓${C_RESET} Source: ${tool_dir}" \
			"${C_RED}✗${C_RESET} Binary: ${binary}"
		return 2
	fi

	log_box --info "accucast — Health Check" \
		"${C_YELLOW}Status:${C_RESET} ${C_GREEN}Healthy${C_RESET}" \
		"" \
		"${C_GREEN}✓${C_RESET} Source: ${tool_dir}" \
		"${C_GREEN}✓${C_RESET} Binary: ${binary}"
	return 0
}

# ── helpers ──────────────────────────────────────────

_accucast_load_cfg() {
	KOSAIO_TOOL_ARGS=()
	KOSAIO_ACCUCAST_RUSTFLAGS=""

	local cfg_path="${KOSAIO_DIR}/data/cfg/accucast.cfg"
	local cfg_default="${KOSAIO_DIR}/scripts/registry/cfg/accucast.cfg.default"
	local cfg_file=""

	if [ -f "$cfg_path" ]; then
		cfg_file="$cfg_path"
	elif [ -f "$cfg_default" ]; then
		cfg_file="$cfg_default"
	fi

	if [ -n "$cfg_file" ]; then
		# shellcheck disable=SC1090
		source "$cfg_file"
	fi
}

_accucast_rustc_version() {
	local version
	version=$(rustc --version 2>/dev/null) || return 1
	version=${version#rustc }
	printf '%s\n' "${version%% *}"
}

_accucast_rust_supported() {
	local version major minor
	version=$(_accucast_rustc_version) || return 1
	IFS=. read -r major minor _ <<< "$version"

	case "${major}${minor}" in
		''|*[!0-9]*) return 1 ;;
	esac

	if [ "$major" -gt "$KOSAIO_ACCUCAST_MIN_RUST_MAJOR" ] || \
		{ [ "$major" -eq "$KOSAIO_ACCUCAST_MIN_RUST_MAJOR" ] && \
		  [ "$minor" -ge "$KOSAIO_ACCUCAST_MIN_RUST_MINOR" ]; }; then
		return 0
	fi
	return 1
}

_accucast_ensure_rust() {
	export CARGO_HOME="${KOSAIO_RUST_DIR}/cargo"
	export RUSTUP_HOME="${KOSAIO_RUST_DIR}/rustup"

	local cargo_bin="${CARGO_HOME}/bin"
	case ":${PATH}:" in
		*":${cargo_bin}:"*) ;;
		*) export PATH="${cargo_bin}:${PATH}" ;;
	esac

	if command -v cargo >/dev/null 2>&1 && _accucast_rust_supported; then
		log_info "Using Rust $(_accucast_rustc_version) at $(command -v rustc)"
		return 0
	fi

	log_info "Rust stable >= ${KOSAIO_ACCUCAST_MIN_RUST_MAJOR}.${KOSAIO_ACCUCAST_MIN_RUST_MINOR} required; installing local toolchain into ${KOSAIO_RUST_DIR}..."
	mkdir -p "$KOSAIO_RUST_DIR"

	if [ ! -x "${cargo_bin}/cargo" ]; then
		local rustup_init="/tmp/kosaio-rustup-init-$$.sh"
		if ! curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs -o "$rustup_init"; then
			log_error "Failed to download rustup-init."
			return 1
		fi

		if ! sh "$rustup_init" -y --no-modify-path --profile minimal --default-toolchain stable; then
			rm -f "$rustup_init"
			log_error "Failed to install Rust toolchain with rustup."
			return 1
		fi
		rm -f "$rustup_init"
	else
		"${cargo_bin}/rustup" toolchain install stable --profile minimal || return 1
		"${cargo_bin}/rustup" default stable || return 1
	fi

	hash -r

	if ! command -v cargo >/dev/null 2>&1 || ! _accucast_rust_supported; then
		log_error "Rust installation failed or version is older than required."
		log_info "Check network access to https://sh.rustup.rs / static.rust-lang.org."
		return 1
	fi

	log_success "Rust $(_accucast_rustc_version) ready at ${cargo_bin}"
}
