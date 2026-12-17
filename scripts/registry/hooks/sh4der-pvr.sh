#!/bin/bash
# scripts/registry/hooks/sh4der-pvr.sh
# Tool hooks for SH4DER-PVR: build with the KOS toolchain and install the
# static library + headers (including KOSMOS Maths) into ${KOS_BASE}/addons.
# Loaded automatically by helper_loader.sh

kosaio_sh4der_require_kos() {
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

kosaio_sh4der_find_path() {
	local path
	for path in "$@"; do
		if [ -f "$path" ]; then
			printf '%s\n' "$path"
			return 0
		fi
	done
	return 1
}

kosaio_sh4der_require_sh4zam() {
	local header lib

	header=$(kosaio_sh4der_find_path \
		"${KOS_BASE}/sysroot/dreamcast/include/sh4zam/shz_sh4zam.h" \
		"${KOS_BASE}/addons/include/sh4zam/shz_sh4zam.h" \
		"${KOS_BASE}/include/sh4zam/shz_sh4zam.h") || true
	lib=$(kosaio_sh4der_find_path \
		"${KOS_BASE}/sysroot/dreamcast/lib/libsh4zam.a" \
		"${KOS_BASE}/addons/lib/dreamcast/libsh4zam.a") || true

	if [ -z "$header" ] || [ -z "$lib" ]; then
		log_error "SH4ZAM is not installed for KallistiOS (needs headers and libsh4zam.a)."
		log_info "Install the port first: ${C_CYAN}kosaio install sh4zam${C_RESET}"
		return 1
	fi

	return 0
}

kosaio_sh4der_ensure_submodules() {
	local tool_dir="$1"

	if [ -f "${tool_dir}/third_party/sh4zam/include/sh4zam/shz_sh4zam.h" ] \
		&& [ -d "${tool_dir}/third_party/kosmaths/include" ]; then
		return 0
	fi

	[ -d "${tool_dir}/.git" ] || {
		log_error "Submodules are missing in ${tool_dir}."
		log_info "Re-clone with: ${C_CYAN}kosaio clone sh4der-pvr${C_RESET}"
		return 1
	}

	log_info "Initializing SH4DER-PVR submodules (SH4ZAM, KOSMOS Maths)..."
	if ! (cd "${tool_dir}" && git submodule update --init --recursive); then
		log_error "Failed to initialize SH4DER-PVR submodules."
		return 1
	fi
}

kosaio_sh4der_make() {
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
	local lib="${KOS_BASE}/addons/lib/dreamcast/libsh4der_core.a"
	local inc_dir="${KOS_BASE}/addons/include/sh4der"
	local kosmaths_dir="${KOS_BASE}/addons/include/kosmaths"

	local status="${C_RED}Not Installed${C_RESET}"
	if [ -f "$lib" ] && [ -d "$inc_dir" ] && [ -d "$kosmaths_dir" ]; then
		status="${C_GREEN}Installed${C_RESET}"
	elif [ -f "${tool_dir}/build/libsh4der_core.a" ]; then
		status="${C_YELLOW}Compiled (not installed)${C_RESET}"
	fi

	log_box --info "SH4DER-PVR: PVR Visual Effects Library" \
		"${C_YELLOW}Context:${C_RESET} Shadow maps, normal maps, reflections and screen effects for the Dreamcast PVR." \
		"${C_YELLOW}Status:${C_RESET}  ${status}" \
		"${C_YELLOW}Source:${C_RESET}  ${tool_dir}" \
		"${C_YELLOW}Addons:${C_RESET}  ${KOS_BASE}/addons" \
		"${C_YELLOW}Usage:${C_RESET}   ${C_CYAN}#include \"sh4der_psm_raster.h\"${C_RESET} + ${C_CYAN}-lsh4der_core -lsh4zam${C_RESET}" \
		"${C_YELLOW}Flags:${C_RESET}   include ${C_CYAN}\$(KOSAIO_MK)/sh4der-pvr.mk${C_RESET}" \
		"${C_YELLOW}Depends:${C_RESET} SH4ZAM port (${C_CYAN}kosaio install sh4zam${C_RESET})" \
		"${C_YELLOW}License:${C_RESET} ${C_YELLOW}Custom, not MIT${C_RESET} (attribution required; no standalone resale)"
}

kosaio_tool_build() {
	local tool_dir
	tool_dir=$(__get_tool_dir)

	[ -d "$tool_dir" ] || { log_error "SH4DER-PVR source missing. Run 'kosaio clone sh4der-pvr' first."; return 1; }

	kosaio_sh4der_require_kos || return 1
	kosaio_sh4der_require_sh4zam || return 1
	kosaio_sh4der_ensure_submodules "$tool_dir" || return 1

	log_info --draw-line "Building SH4DER-PVR..."

	kosaio_sh4der_make dc \
		"SH4ZAM=${tool_dir}/third_party/sh4zam" \
		"KOSMATHS=${tool_dir}/third_party/kosmaths"
}

kosaio_tool_apply() {
	local tool_dir
	tool_dir=$(__get_tool_dir)
	local lib="${tool_dir}/build/libsh4der_core.a"
	local dst_lib="${KOS_BASE}/addons/lib/dreamcast/libsh4der_core.a"
	local inc_dir="${KOS_BASE}/addons/include/sh4der"
	local kosmaths_dir="${KOS_BASE}/addons/include/kosmaths"

	kosaio_sh4der_require_kos || return 1
	kosaio_sh4der_require_sh4zam || return 1

	[ -f "$lib" ] || { log_error "SH4DER-PVR library not found at ${lib}. Run 'kosaio build sh4der-pvr' first."; return 1; }
	[ -d "${tool_dir}/include" ] || { log_error "SH4DER-PVR include directory missing in ${tool_dir}."; return 1; }
	[ -d "${tool_dir}/third_party/kosmaths/include" ] || { log_error "KOSMOS Maths headers missing. Run 'kosaio build sh4der-pvr' first."; return 1; }

	log_info "Installing SH4DER-PVR into KOS addons..."

	mkdir -p "${KOS_BASE}/addons/lib/dreamcast"
	cp -v "$lib" "$dst_lib"

	rm -rf "$inc_dir" "$kosmaths_dir"
	mkdir -p "$inc_dir" "$kosmaths_dir"
	cp -v "${tool_dir}/include/"*.h "${inc_dir}/"
	if [ -f "${tool_dir}/LICENSE" ]; then
		cp -v "${tool_dir}/LICENSE" "${inc_dir}/LICENSE"
	fi
	cp -R "${tool_dir}/third_party/kosmaths/include/." "${kosmaths_dir}/"

	kosaio_state_set container "$ID"

	log_box --success "SH4DER-PVR: INSTALLATION SUCCESSFUL" \
		"Headers:  ${C_CYAN}${inc_dir}${C_RESET}" \
		"Maths:    ${C_CYAN}${kosmaths_dir}${C_RESET}" \
		"Library:  ${C_CYAN}${dst_lib}${C_RESET}" \
		"" \
		"${C_YELLOW}To use SH4DER-PVR in your project:${C_RESET}" \
		"  ${C_YELLOW}1.${C_RESET} Include ${C_CYAN}\$(KOSAIO_MK)/sh4der-pvr.mk${C_RESET} or add both include dirs." \
		"  ${C_YELLOW}2.${C_RESET} Link ${C_CYAN}-lsh4der_core -lsh4zam${C_RESET}." \
		"  ${C_YELLOW}3.${C_RESET} Credit SH4DER-PVR (license is custom, not MIT)."
}

kosaio_tool_check_health() {
	local lib="${KOS_BASE}/addons/lib/dreamcast/libsh4der_core.a"
	local inc_dir="${KOS_BASE}/addons/include/sh4der"
	local kosmaths_dir="${KOS_BASE}/addons/include/kosmaths"
	local found=0
	local missing=0
	local items=()

	if [ -f "$lib" ]; then
		found=1
		items+=("${C_GREEN}✓${C_RESET} $lib")
	else
		items+=("${C_RED}✗${C_RESET} $lib")
		missing=1
	fi

	for dir in "$inc_dir" "$kosmaths_dir"; do
		if [ -d "$dir" ]; then
			items+=("${C_GREEN}✓${C_RESET} $dir")
		else
			items+=("${C_RED}✗${C_RESET} $dir")
			missing=1
		fi
	done

	local sh4zam_header sh4zam_lib
	sh4zam_header=$(kosaio_sh4der_find_path \
		"${KOS_BASE}/sysroot/dreamcast/include/sh4zam/shz_sh4zam.h" \
		"${KOS_BASE}/addons/include/sh4zam/shz_sh4zam.h" \
		"${KOS_BASE}/include/sh4zam/shz_sh4zam.h") || true
	sh4zam_lib=$(kosaio_sh4der_find_path \
		"${KOS_BASE}/sysroot/dreamcast/lib/libsh4zam.a" \
		"${KOS_BASE}/addons/lib/dreamcast/libsh4zam.a") || true

	if [ -n "$sh4zam_header" ] && [ -n "$sh4zam_lib" ]; then
		items+=("${C_GREEN}✓${C_RESET} SH4ZAM port (${sh4zam_header})")
	else
		items+=("${C_RED}✗${C_RESET} SH4ZAM port (run: kosaio install sh4zam)")
		missing=1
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
		rm -f "${KOS_BASE}/addons/lib/dreamcast/libsh4der_core.a"
		rm -rf "${KOS_BASE}/addons/include/sh4der"
		rm -rf "${KOS_BASE}/addons/include/kosmaths"
	fi

	rm -rf "$tool_dir"
	kosaio_state_unset container "$ID"
	log_success "${NAME} removed."
}
