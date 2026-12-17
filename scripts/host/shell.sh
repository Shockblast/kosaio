#!/bin/sh
# KOSAIO host shell integration
# Sourced from the user's shell rc. Requires KOSAIO_HOST_DIR to be set.

kosaio_path_add() {
	case ":${PATH}:" in
		*":${KOSAIO_HOST_DIR}:"*) ;;
		*) PATH="${KOSAIO_HOST_DIR}:${PATH}"; export PATH ;;
	esac
}

kosaio_path_remove() {
	_kosaio_new_path=

	if [ -n "${ZSH_VERSION:-}" ]; then
		# shellcheck disable=SC2154,SC3054
		for _kosaio_entry in "${path[@]}"; do
			if [ "$_kosaio_entry" = "$KOSAIO_HOST_DIR" ]; then
				continue
			fi
			if [ -z "$_kosaio_new_path" ]; then
				_kosaio_new_path="$_kosaio_entry"
			else
				_kosaio_new_path="${_kosaio_new_path}:${_kosaio_entry}"
			fi
		done
	else
		_kosaio_old_ifs=$IFS
		IFS=:
		for _kosaio_entry in $PATH; do
			if [ "$_kosaio_entry" = "$KOSAIO_HOST_DIR" ]; then
				continue
			fi
			if [ -z "$_kosaio_new_path" ]; then
				_kosaio_new_path="$_kosaio_entry"
			else
				_kosaio_new_path="${_kosaio_new_path}:${_kosaio_entry}"
			fi
		done
		IFS=$_kosaio_old_ifs
		unset _kosaio_old_ifs
	fi

	PATH="$_kosaio_new_path"
	export PATH
	unset _kosaio_new_path _kosaio_entry
}

kosaio_path_add
