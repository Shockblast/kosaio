#!/bin/bash

# scripts/common/kos_pivot.sh
# This script handles reloading the KOS environment variables in the current shell.
# It should be SOURCED, not executed.

function kosaio_kos_pivot() {
	# 1. Load current environment rules
	source "${KOSAIO_DIR}/scripts/common/env.sh" > /dev/null

	# Ensure the env-file resolver is available (standalone sourcing contexts)
	if ! declare -F kosaio_kos_source_env > /dev/null 2>&1; then
		source "${KOSAIO_DIR}/scripts/common/kos_env.sh" > /dev/null
	fi

	# 2. Resolve the generated KOS environment file (name varies by KOS branch)
	local target_environ
	if ! target_environ=$(kosaio_kos_find_env_file "${KOS_DIR}"); then
		log_error "KOS Environment file not found (environ.sh missing) at: ${KOS_DIR}"
		log_info "Next step: kosaio clone|install kos"
		return 1
	fi

	# 3. DEEP CLEANUP: Reset all KOS-related variables before reloading
	# Standard KOS variables
	unset KOS_BASE KOS_ARCH KOS_SUBARCH KOS_PORTS KOS_MAKE KOS_LOADER KOS_GENROMFS KOS_STRIP
	unset KOS_CC_BASE KOS_CC_PREFIX KOS_AS KOS_AR KOS_OBJCOPY KOS_LD
	unset KOS_CFLAGS KOS_CPPFLAGS KOS_LDFLAGS KOS_AFLAGS KOS_INC_PATHS
	unset DC_ARM_BASE DC_ARM_PREFIX DC_ARM_LDFLAGS

	# Path Cleanup (Remove previous toolchains from PATH)
	local CLEAN_PATH
	CLEAN_PATH=$(echo "$PATH" | tr ":" "\n" | grep -v "toolchains" | tr "\n" ":" | sed 's/:$//')
	export PATH="${CLEAN_PATH}"

	# 4. Source the environment
	# Standard KOS environ file will populate PATH and variables
	# shellcheck source=/dev/null
	source "${target_environ}" > /dev/null 2>&1
	export KOSAIO_KOS_ENV_FILE="${target_environ}"

	# 4b. PATH PROTECTION: Re-enforce KOSAIO's choice for Ports
	# This prevents the KOS environ file from hijacking the path back to container defaults.
	export KOS_PORTS="${KOS_PORTS}"

	# 5. Re-inject KOSAIO Extras Bin (it might have been wiped by cleanup)
	if [ -d "${KOSAIO_BIN_PATH:-}" ]; then
		export PATH="${PATH}:${KOSAIO_BIN_PATH}"
	fi

	# 6. Success Message
	log_success "KOS Environment loaded."
	log_info "Path: ${KOS_DIR}"
}

# Note: kreload handles the UI-friendly reloading
