import os
from pathlib import Path
from typing import Optional

class Config:
    def __init__(self):
        self.kosaio_dir = Path(os.environ.get("KOSAIO_DIR", "/opt/kosaio"))
        self.sdk_root = Path(os.environ.get("DREAMCAST_SDK", "/opt/toolchains/dc"))
        self.projects_root = Path(os.environ.get("PROJECTS_DIR", "/opt/projects"))
        self.state_dir = self.kosaio_dir / "data" / "states"
        self.kos_ports_dir_override = os.environ.get("KOS_PORTS")

    def get_tool_dir(self, tool: str) -> Path:
        if tool == "kos-ports" and self.kos_ports_dir_override:
            return Path(self.kos_ports_dir_override)

        holy_list = {"kos", "kos-ports", "sh-elf", "arm-eabi", "bin"}
        if tool in holy_list:
            return self.sdk_root / tool
        else:
            return self.kosaio_dir / "data" / "repos" / tool

    @property
    def kos_ports_dir(self) -> Path:
        return self.get_tool_dir("kos-ports")

    @property
    def system_kos_ports_dir(self) -> Path:
        sys_path = self.sdk_root / "kos-ports"
        if sys_path.exists():
            return sys_path
        return self.kos_ports_dir

    @property
    def registry_dir(self) -> Path:
        return self.kosaio_dir / "scripts" / "registry"

    @property
    def diagnostics_dir(self) -> Path:
        return self.kosaio_dir / "scripts" / "engine" / "diagnostics"

    @property
    def config_tools_dir(self) -> Path:
        return self.kosaio_dir / "scripts" / "registry" / "tools"

    @property
    def registry_cfg_dir(self) -> Path:
        return self.registry_dir / "cfg"

    @property
    def user_cfg_dir(self) -> Path:
        return self.kosaio_dir / "data" / "cfg"

    @property
    def template_path(self) -> Path:
        return self.registry_dir / "process-standard.sh"

    def get_installed_version(self, lib_name: str) -> Optional[str]:
        ports_dir = self.kos_ports_dir
        version_file = ports_dir / "lib" / ".kos-ports" / lib_name
        if version_file.exists():
            try:
                return version_file.read_text().strip()
            except:
                return None

        # Try canonical name (case-insensitive fs support)
        from services.ports import PortService
        resolved = PortService.resolve_port_name(lib_name)
        if resolved and resolved != lib_name:
            resolved_file = ports_dir / "lib" / ".kos-ports" / resolved
            if resolved_file.exists():
                try:
                    return resolved_file.read_text().strip()
                except:
                    return None
            resolved_hash = ports_dir / "lib" / ".kos-ports" / f"{resolved}.hash"
            if resolved_hash.exists():
                try:
                    return resolved_hash.read_text().strip()
                except:
                    return None

        return None

cfg = Config()
