from pathlib import Path
from typing import Dict, Union
from core.config import cfg


class StatusService:
    @staticmethod
    def get_status_data(item_id: str, item_type: str) -> Dict[str, str]:
        inst: Union[bool, str] = cfg.get_installed_version(item_id) is not None

        if item_type != "port":
            base = StatusService._resolve_base(item_id)
            inst = base.exists()

            inst = StatusService._apply_fallback(item_id, inst)
            inst = StatusService._run_specialized_check(item_id, base, inst)

            # Generic tools (not in _SPECIAL_CASES): check data/states/container/<tool> marker
            if item_id not in StatusService._SPECIAL_CASES:
                path = base
                if not path.exists():
                    alt = cfg.sdk_root / "kos-ports" / item_id
                    if alt.exists():
                        path = alt

                if (cfg.state_dir / "container" / item_id).exists():
                    inst = True
                elif path.exists():
                    inst = "c"
                else:
                    inst = False

        inst = StatusService._detect_broken(item_id, inst)
        has_source, inst = StatusService._detect_port_source(item_id, item_type, inst)

        if inst == "!":
            status = "!"
        elif inst is True:
            status = "o"
        elif inst == "c" or (has_source and item_type == "port"):
            status = "c"
        else:
            status = "x"

        return {"inst": status}

    # --- Internal helpers ---

    _HOLY_LIST = {"kos", "kos-ports", "sh-elf", "arm-eabi", "bin", "toolchain"}

    @staticmethod
    def _resolve_base(item_id: str) -> Path:
        if item_id in StatusService._HOLY_LIST:
            return cfg.sdk_root / item_id
        return cfg.kosaio_dir / "data" / "repos" / item_id

    @staticmethod
    def _apply_fallback(item_id: str, inst):
        if not inst:
            alt = cfg.sdk_root / "kos-ports" / item_id
            if alt.exists():
                inst = True
        return inst

    @staticmethod
    def _run_specialized_check(item_id: str, base: Path, inst):
        handler = StatusService._SPECIAL_CASES.get(item_id)
        if handler:
            return handler(base, inst)
        return inst

    @staticmethod
    def _check_toolchain(base: Path, inst):
        sh = cfg.sdk_root / "sh-elf"
        arm = cfg.sdk_root / "arm-eabi"

        if (sh / "bin" / "sh-elf-gcc").exists():
            inst = True  # SH4 is sufficient; ARM is optional
        elif (arm / "bin" / "arm-eabi-gcc").exists():
            inst = "c"
        else:
            inst = False

        return inst

    @staticmethod
    def _check_kos(base: Path, inst):
        lib = base / "lib" / "dreamcast" / "libkallisti.a"
        if lib.exists():
            inst = True
        elif base.exists():
            inst = "c"
        else:
            inst = False

        return inst

    _SPECIAL_CASES = {
        "toolchain": _check_toolchain,
        "kos": _check_kos,
    }

    @staticmethod
    def get_config_status(item_id: str) -> str:
        user_cfg = cfg.user_cfg_dir / f"{item_id}.cfg"
        if user_cfg.exists():
            return "override"
        default_cfg = cfg.registry_cfg_dir / f"{item_id}.cfg.default"
        if default_cfg.exists():
            return "default"
        return "none"

    @staticmethod
    def _detect_broken(item_id: str, inst):
        broken_marker = cfg.state_dir / "broken" / item_id
        if broken_marker.exists():
            inst = "!"
        return inst

    @staticmethod
    def _detect_port_source(item_id: str, item_type: str, inst):
        has_source = False
        if item_type == "port":
            ports_dir = cfg.get_tool_dir("kos-ports")
            port_dir = ports_dir / item_id
            if port_dir.exists():
                # Legacy layout (pre-NG): dist/ + inst/
                legacy_source = (port_dir / "dist").exists()
                legacy_inst = (port_dir / "inst").exists()
                # NG layout (post cb80771): build-<arch>/<version>/.stamp_*
                ng_source = next(port_dir.glob("build-*"), None) is not None
                ng_fetched = next(port_dir.rglob(".stamp_fetched"), None) is not None
                has_source = legacy_source or ng_source or ng_fetched
                if legacy_inst:
                    inst = True
        return has_source, inst
