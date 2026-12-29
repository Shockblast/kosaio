#!/bin/bash
# scripts/registry/hooks/ramcast.sh
# Tool hooks for ramcast: build the Dreamcast base/wrap/debug libraries with
# the KOS toolchain and install them into the KOS sysroot (or addons on older
# KOS) via the upstream install_dreamcast target.
# Loaded automatically by helper_loader.sh

kosaio_ramcast_require_kos() {
	if [ -z "${KOS_BASE:-}" ] || [ ! -d "${KOS_BASE}" ]; then
		log_error "KOS_BASE is not set. Install the SDK core first: kosaio install kos"
		return 1
	fi

	if ! kosaio_kos_find_env_file "${KOS_BASE}" > /dev/null; then
		log_error "KOS environment file not found in ${KOS_BASE}. Run 'kosaio install kos' first."
		return 1
	fi

	return 0
}

kosaio_ramcast_find_path() {
	local path
	for path in "$@"; do
		if [ -e "$path" ]; then
			printf '%s\n' "$path"
			return 0
		fi
	done
	return 1
}

kosaio_ramcast_require_sh4zam() {
	local header lib

	header=$(kosaio_ramcast_find_path \
		"${KOS_BASE}/sysroot/dreamcast/include/sh4zam/shz_sh4zam.h" \
		"${KOS_BASE}/addons/include/sh4zam/shz_sh4zam.h" \
		"${KOS_BASE}/include/sh4zam/shz_sh4zam.h") || true
	lib=$(kosaio_ramcast_find_path \
		"${KOS_BASE}/sysroot/dreamcast/lib/libsh4zam.a" \
		"${KOS_BASE}/addons/lib/dreamcast/libsh4zam.a") || true

	if [ -z "$header" ] || [ -z "$lib" ]; then
		log_error "SH4ZAM is not installed for KallistiOS (needs headers and libsh4zam.a)."
		log_info "Install the port first: ${C_CYAN}kosaio install sh4zam${C_RESET}"
		log_info "Or disable it in ${C_CYAN}kosaio config ramcast${C_RESET} (KOSAIO_RAMCAST_USE_SH4ZAM=\"no\")."
		return 1
	fi

	return 0
}

kosaio_ramcast_load_cfg() {
	KOSAIO_TOOL_ARGS=()
	KOSAIO_RAMCAST_USE_SH4ZAM="yes"

	local cfg_path="${KOSAIO_DIR}/data/cfg/ramcast.cfg"
	local cfg_default="${KOSAIO_DIR}/scripts/registry/cfg/ramcast.cfg.default"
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

	case "${KOSAIO_RAMCAST_USE_SH4ZAM:-yes}" in
		yes|YES|true|1) KOSAIO_RAMCAST_USE_SH4ZAM="yes" ;;
		no|NO|false|0) KOSAIO_RAMCAST_USE_SH4ZAM="no" ;;
		*)
			log_error "Invalid KOSAIO_RAMCAST_USE_SH4ZAM='${KOSAIO_RAMCAST_USE_SH4ZAM}' (use yes or no)."
			return 1
			;;
	esac
}

kosaio_ramcast_make() {
	local tool_dir
	tool_dir=$(__get_tool_dir)

	(
		cd "$tool_dir" || exit 1
		# shellcheck source=/dev/null
		kosaio_kos_source_env "${KOS_BASE}" || exit 1
		make "$@"
	)
}

kosaio_tool_info() {
	local tool_dir
	tool_dir=$(__get_tool_dir)
	local lib inc_dir

	lib=$(kosaio_ramcast_find_path \
		"${KOS_BASE}/sysroot/dreamcast/lib/libramcast_dc.a" \
		"${KOS_BASE}/addons/lib/dreamcast/libramcast_dc.a") || true
	inc_dir=$(kosaio_ramcast_find_path \
		"${KOS_BASE}/sysroot/dreamcast/include/ramcast" \
		"${KOS_BASE}/addons/include/ramcast") || true

	local status="${C_RED}Not Installed${C_RESET}"
	if [ -n "$lib" ] && [ -n "$inc_dir" ]; then
		status="${C_GREEN}Installed${C_RESET}"
	elif [ -f "${tool_dir}/lib/libramcast_dc.a" ]; then
		status="${C_YELLOW}Compiled (not installed)${C_RESET}"
	fi

	local location="${KOS_BASE}/sysroot/dreamcast"
	[ -d "${KOS_BASE}/sysroot/dreamcast" ] || location="${KOS_BASE}/addons"

	log_box --info "ramcast: Memory Manager for Dreamcast" \
		"${C_YELLOW}Context:${C_RESET} Tagged heap + resettable islands memory manager for Dreamcast homebrew." \
		"${C_YELLOW}Status:${C_RESET}  ${status}" \
		"${C_YELLOW}Source:${C_RESET}  ${tool_dir}" \
		"${C_YELLOW}Install:${C_RESET} ${location}" \
		"${C_YELLOW}Usage:${C_RESET}   ${C_CYAN}#include <ramcast/ramcast.h>${C_RESET} + ${C_CYAN}-lramcast_dc${C_RESET}" \
		"${C_YELLOW}Flags:${C_RESET}   include ${C_CYAN}\$(KOSAIO_MK)/ramcast.mk${C_RESET}"
}

kosaio_tool_build() {
	local tool_dir
	tool_dir=$(__get_tool_dir)

	[ -d "$tool_dir" ] || { log_error "ramcast source missing. Run 'kosaio clone ramcast' first."; return 1; }

	kosaio_ramcast_require_kos || return 1
	kosaio_ramcast_load_cfg || return 1

	if [ "$KOSAIO_RAMCAST_USE_SH4ZAM" = "yes" ]; then
		kosaio_ramcast_require_sh4zam || return 1
	fi

	local make_args=("USE_SH4ZAM=${KOSAIO_RAMCAST_USE_SH4ZAM}")
	make_args+=("${KOSAIO_TOOL_ARGS[@]}")

	log_info --draw-line "Building ramcast (Dreamcast base + wrap + debug)..."

	kosaio_ramcast_make debug_dc "${make_args[@]}"
}

kosaio_tool_apply() {
	local tool_dir
	tool_dir=$(__get_tool_dir)
	local lib="${tool_dir}/lib/libramcast_dc.a"

	kosaio_ramcast_require_kos || return 1

	[ -f "$lib" ] || { log_error "ramcast library not found at ${lib}. Run 'kosaio build ramcast' first."; return 1; }

	log_info "Installing ramcast into KallistiOS..."

	kosaio_ramcast_make install_dreamcast

	kosaio_state_set container "$ID"

	local location="${KOS_BASE}/sysroot/dreamcast"
	[ -d "${KOS_BASE}/sysroot/dreamcast" ] || location="${KOS_BASE}/addons"

	log_box --success "RAMCAST: INSTALLATION SUCCESSFUL" \
		"Headers: ${C_CYAN}${location}/include/ramcast/${C_RESET}" \
		"Library: ${C_CYAN}${location}/lib/libramcast_dc.a${C_RESET}" \
		"Extras:  ${C_CYAN}libramcast_debug_dc.a${C_RESET} + ${C_CYAN}libramcast_wrap_dc.a${C_RESET}" \
		"" \
		"${C_YELLOW}To use ramcast in your project:${C_RESET}" \
		"  ${C_YELLOW}1.${C_RESET} Include ${C_CYAN}\$(KOSAIO_MK)/ramcast.mk${C_RESET} or add ramcast headers." \
		"  ${C_YELLOW}2.${C_RESET} Link ${C_CYAN}-lramcast_dc${C_RESET} (and ${C_CYAN}-lsh4zam${C_RESET} when SH4ZAM is enabled)."
}

kosaio_tool_check_health() {
	local lib wrap_lib debug_lib inc_dir
	local found=0
	local missing=0
	local items=()

	kosaio_ramcast_load_cfg >/dev/null 2>&1 || true

	lib=$(kosaio_ramcast_find_path \
		"${KOS_BASE}/sysroot/dreamcast/lib/libramcast_dc.a" \
		"${KOS_BASE}/addons/lib/dreamcast/libramcast_dc.a") || true
	wrap_lib=$(kosaio_ramcast_find_path \
		"${KOS_BASE}/sysroot/dreamcast/lib/libramcast_wrap_dc.a" \
		"${KOS_BASE}/addons/lib/dreamcast/libramcast_wrap_dc.a") || true
	debug_lib=$(kosaio_ramcast_find_path \
		"${KOS_BASE}/sysroot/dreamcast/lib/libramcast_debug_dc.a" \
		"${KOS_BASE}/addons/lib/dreamcast/libramcast_debug_dc.a") || true
	inc_dir=$(kosaio_ramcast_find_path \
		"${KOS_BASE}/sysroot/dreamcast/include/ramcast" \
		"${KOS_BASE}/addons/include/ramcast") || true

	if [ -n "$lib" ]; then
		found=1
		items+=("${C_GREEN}✓${C_RESET} $lib")
	else
		items+=("${C_RED}✗${C_RESET} ${KOS_BASE}/sysroot/dreamcast/lib/libramcast_dc.a")
		missing=1
	fi

	if [ -n "$wrap_lib" ]; then
		items+=("${C_GREEN}✓${C_RESET} $wrap_lib")
	else
		items+=("${C_RED}✗${C_RESET} libramcast_wrap_dc.a")
		missing=1
	fi

	if [ -n "$debug_lib" ]; then
		items+=("${C_GREEN}✓${C_RESET} $debug_lib")
	else
		items+=("${C_RED}✗${C_RESET} libramcast_debug_dc.a")
		missing=1
	fi

	if [ -n "$inc_dir" ]; then
		items+=("${C_GREEN}✓${C_RESET} $inc_dir")
	else
		items+=("${C_RED}✗${C_RESET} ramcast headers missing")
		missing=1
	fi

	if [ "$KOSAIO_RAMCAST_USE_SH4ZAM" = "yes" ]; then
		local sh4zam_header sh4zam_lib
		sh4zam_header=$(kosaio_ramcast_find_path \
			"${KOS_BASE}/sysroot/dreamcast/include/sh4zam/shz_sh4zam.h" \
			"${KOS_BASE}/addons/include/sh4zam/shz_sh4zam.h" \
			"${KOS_BASE}/include/sh4zam/shz_sh4zam.h") || true
		sh4zam_lib=$(kosaio_ramcast_find_path \
			"${KOS_BASE}/sysroot/dreamcast/lib/libsh4zam.a" \
			"${KOS_BASE}/addons/lib/dreamcast/libsh4zam.a") || true

		if [ -n "$sh4zam_header" ] && [ -n "$sh4zam_lib" ]; then
			items+=("${C_GREEN}✓${C_RESET} SH4ZAM port (${sh4zam_header})")
		else
			items+=("${C_RED}✗${C_RESET} SH4ZAM port (run: kosaio install sh4zam)")
			missing=1
		fi
	fi

	if [ "$found" -eq 0 ]; then
		log_box --info "${NAME} — Health Check" \
			"${C_YELLOW}Status:${C_RESET} ${C_RED}Not Installed${C_RESET}" \
			"" \
			"${items[@]}"
		return 1
	fi

	if [ "$missing" -eq 0 ]; then
		kosaio_state_set container "$ID"
		log_box --info "${NAME} — Health Check" \
			"${C_YELLOW}Status:${C_RESET} ${C_GREEN}Healthy${C_RESET}" \
			"" \
			"${items[@]}"
		return 0
	fi

	kosaio_state_unset container "$ID"
	log_box --type=warn "${NAME} — Health Check" \
		"${C_YELLOW}Status:${C_RESET} ${C_RED}Incomplete${C_RESET}" \
		"" \
		"${items[@]}"
	return 2
}

kosaio_tool_uninstall() {
	local tool_dir
	tool_dir=$(__get_tool_dir)

	log_info "Removing ${NAME}..."

	if [ -n "${KOS_BASE:-}" ]; then
		rm -f \
			"${KOS_BASE}/sysroot/dreamcast/lib/libramcast_dc.a" \
			"${KOS_BASE}/sysroot/dreamcast/lib/libramcast_wrap_dc.a" \
			"${KOS_BASE}/sysroot/dreamcast/lib/libramcast_debug_dc.a" \
			"${KOS_BASE}/addons/lib/dreamcast/libramcast_dc.a" \
			"${KOS_BASE}/addons/lib/dreamcast/libramcast_wrap_dc.a" \
			"${KOS_BASE}/addons/lib/dreamcast/libramcast_debug_dc.a"
		rm -rf \
			"${KOS_BASE}/sysroot/dreamcast/include/ramcast" \
			"${KOS_BASE}/addons/include/ramcast"
	fi

	rm -rf "$tool_dir"
	kosaio_state_unset container "$ID"
	log_success "${NAME} removed."
}
