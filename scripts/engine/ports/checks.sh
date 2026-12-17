#!/bin/bash
set -Eeuo pipefail
# scripts/engine/ports/checks.sh

function _ports_check_exists() {
	if [ ! -d "${KOS_PORTS}" ]; then
		log_error "kos-ports not found at: ${KOS_PORTS}"
		log_info "Tip: Run 'kosaio clone kos-ports' first."
		return 1
	fi
}

function _ports_check_requirements() {
	local soft="${1:-false}"
	if ! kosaio_kos_find_env_file "${KOS_DIR}" > /dev/null; then
		if [ "$soft" == "true" ]; then
			log_warn "KOS environment file not found (environ.sh missing) at: ${KOS_DIR}"
			log_info "Note: Operations depending on KOS rules might fail until 'kosaio apply kos' is run."
			return 0
		fi
		log_error "KOS environment file not found (environ.sh missing)."
		log_info "Path checked: ${KOS_DIR}"
		log_info "Tip: Run 'kosaio apply kos' to generate the environment file."
		return 1
	fi
}
