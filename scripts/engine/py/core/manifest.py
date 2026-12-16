import re
import sys
from pathlib import Path
from typing import Optional, List
from core.config import cfg

class Manifest:
    def __init__(self, item_id: str, name: str, desc: str, tags: str, item_type: str, path: str):
        self.id = item_id
        self.name = name
        self.desc = desc
        self.tags = tags
        self.type = item_type
        self.path = path

    def to_pipe_string(self) -> str:
        return f"{self.id}|{self.name}|{self.desc}|{self.tags}|{self.type}|{self.path}"

class ManifestParser:
    # Regex patterns for Registry (.sh files)
    REGISTRY_PATTERNS = {
        'id': re.compile(r'^[ \t]*ID="([^"]+)"', re.MULTILINE),
        'name': re.compile(r'^[ \t]*NAME="([^"]+)"', re.MULTILINE),
        'desc': re.compile(r'^[ \t]*DESC="([^"]+)"', re.MULTILINE),
        'tags': re.compile(r'^[ \t]*TAGS="([^"]+)"', re.MULTILINE),
        'type': re.compile(r'^[ \t]*TYPE="([^"]+)"', re.MULTILINE),
    }

    # Regex patterns for Config (.conf files)
    CONFIG_PATTERNS = {
        'id': re.compile(r'^[ \t]*KOSAIO_TOOL_ID="([^"]+)"', re.MULTILINE),
        'name': re.compile(r'^[ \t]*KOSAIO_TOOL_NAME="([^"]+)"', re.MULTILINE),
        'desc': re.compile(r'^[ \t]*KOSAIO_TOOL_DESC="([^"]+)"', re.MULTILINE),
        'tags': re.compile(r'^[ \t]*KOSAIO_TOOL_TAGS=\(([^)]*)\)', re.MULTILINE),
        'type': re.compile(r'^[ \t]*KOSAIO_TOOL_TYPE=\(([^)]*)\)', re.MULTILINE),
    }

    @staticmethod
    def parse_config_file(path: Path) -> Optional[Manifest]:
        try:
            content = path.read_text(encoding='utf-8', errors='ignore')
        except Exception:
            return None

        data = {}
        for key, p in ManifestParser.CONFIG_PATTERNS.items():
            match = p.search(content)
            if match:
                raw = match.group(1).strip()
                if key in ('tags', 'type'):
                    parts = [t.strip(' "\'') for t in raw.split()]
                    raw = ','.join(parts)
                data[key] = raw
            else:
                data[key] = ""

        if not data['id']:
            return None

        return Manifest(
            data['id'],
            data['name'],
            data['desc'],
            data['tags'],
            data['type'],
            str(path)
        )

    @staticmethod
    def parse_registry_file(path: Path) -> Optional[Manifest]:
        try:
            content = path.read_text(encoding='utf-8', errors='ignore')
        except Exception:
            return None

        data = {}
        for key, p in ManifestParser.REGISTRY_PATTERNS.items():
            match = p.search(content)
            data[key] = match.group(1) if match else ""

        if not data['id']:
            return None

        desc = data['desc']
        if '|' in desc:
            print(f"Warning: Description for '{data['id']}' contains '|' character (will be replaced)", file=sys.stderr)
            desc = desc.replace('|', ' ')

        return Manifest(
            data['id'],
            data['name'],
            desc,
            data['tags'],
            data['type'],
            str(path)
        )

    @staticmethod
    def parse_port_makefile(path: Path) -> Optional[Manifest]:
        """Parse per-port metadata.

        Supports both layouts:
        - Legacy: ``<port>/Makefile`` with bare vars (``SHORT_DESC``, ``PORTVERSION``...)
        - Current (kos-ports NG, post cb80771): ``<port>/recipe.mk`` with
          prefixed vars (``<port>_SHORT_DESC``, ``<port>_PORTVERSION``,
          ``<port>_DEPENDENCIES``, ``<port>_GIT_REPO``...).
        """
        try:
            if path.name == "recipe.mk":
                return ManifestParser.parse_port_recipe(path)
            content = path.read_text(encoding='utf-8', errors='ignore')
            lib_name = path.parent.name

            # Auto-detect: a legacy-named path whose content is already
            # prefixed (transitional checkouts) -> delegate to recipe parser.
            if re.search(rf'^{re.escape(lib_name)}_SHORT_DESC\s*=', content, re.MULTILINE):
                return ManifestParser.parse_port_recipe(path)

            # Extract info
            short_desc = "No description"
            match_desc = re.search(r'^SHORT_DESC\s*=\s*(.*)$', content, re.MULTILINE)
            if match_desc:
                short_desc = match_desc.group(1).strip()
            short_desc = short_desc.replace('|', ' ')

            # Extract more technical fields for updates
            version = "unknown"
            match_ver = re.search(r'^PORTVERSION\s*=\s*(.*)$', content, re.MULTILINE)
            if match_ver:
                version = match_ver.group(1).strip()

            repo = ""
            match_repo = re.search(r'^GIT_REPOSITORY\s*=\s*(.*)$', content, re.MULTILINE)
            if match_repo:
                repo = match_repo.group(1).strip()

            branch = ""
            match_branch = re.search(r'^GIT_BRANCH\s*=\s*(.*)$', content, re.MULTILINE)
            if match_branch:
                branch = match_branch.group(1).strip()

            m = Manifest(
                lib_name,
                lib_name,
                short_desc,
                "port,library",
                "port",
                str(path)
            )
            # Add extra fields (dynamically attached for now to avoid changing __init__ signature)
            m.version = version
            m.repo = repo
            m.branch = branch

            return m
        except Exception:
            return None

    @staticmethod
    def parse_port_recipe(path: Path) -> Optional[Manifest]:
        """Parse a kos-ports NG ``recipe.mk`` file.

        Variables are prefixed with the port directory name, e.g.
        ``libpng_SHORT_DESC``, ``libpng_PORTVERSION``, ``libpng_DEPENDENCIES``,
        ``libpng_GIT_REPO``. Directory names may contain spaces (``mbedtls``),
        so the prefix is regex-escaped.
        """
        try:
            content = path.read_text(encoding='utf-8', errors='ignore')
            lib_name = path.parent.name
            prefix = re.escape(lib_name)

            def _field(*names: str) -> str:
                for name in names:
                    match = re.search(rf'^{prefix}_{re.escape(name)}\s*=\s*(.*)$', content, re.MULTILINE)
                    if match:
                        # Strip inline comments and continuation backslashes
                        value = match.group(1).split('#')[0].strip().rstrip('\\').strip()
                        return value
                return ""

            short_desc = _field("SHORT_DESC") or "No description"
            short_desc = short_desc.replace('|', ' ')
            version = _field("PORTVERSION") or "unknown"
            # NG uses GIT_REPO; legacy used GIT_REPOSITORY
            repo = _field("GIT_REPO", "GIT_REPOSITORY")
            branch = _field("GIT_BRANCH")
            git_hash = _field("GIT_HASH")
            download_url = _field("DOWNLOAD_URL")
            port_build = _field("PORT_BUILD")

            # Upstream-sanctioned local pin: <ports>/version_override.mk
            # (written by `make update-<port>`, gitignored) may override the
            # pinned hash, e.g. to float a newer upstream than the recipe.
            overridden = False
            override_file = path.parent.parent / "version_override.mk"
            if git_hash and override_file.exists():
                try:
                    override_content = override_file.read_text(encoding='utf-8', errors='ignore')
                    override_match = re.search(
                        rf'^{prefix}_GIT_HASH\s*=\s*(.*)$',
                        override_content, re.MULTILINE)
                    if override_match:
                        override_hash = override_match.group(1).split('#')[0].strip()
                        if override_hash and override_hash != git_hash:
                            git_hash = override_hash
                            overridden = True
                except Exception:
                    pass

            m = Manifest(
                lib_name,
                lib_name,
                short_desc,
                "port,library",
                "port",
                str(path)
            )
            m.version = version
            m.repo = repo
            m.branch = branch
            m.git_hash = git_hash
            m.download_url = download_url
            m.port_build = port_build
            m.hash_overridden = overridden

            return m
        except Exception:
            return None

    @staticmethod
    def get_port_dependencies(lib_name: str) -> List[str]:
        # NG layout first (recipe.mk with <port>_DEPENDENCIES), legacy fallback.
        for fname in ("recipe.mk", "Makefile"):
            makefile = cfg.kos_ports_dir / lib_name / fname
            if not makefile.exists():
                continue

            try:
                content = makefile.read_text(encoding='utf-8', errors='ignore')
                if fname == "recipe.mk":
                    match = re.search(
                        rf'^{re.escape(lib_name)}_DEPENDENCIES\s*=\s*(.*)$',
                        content, re.MULTILINE)
                else:
                    match = re.search(r'^DEPENDENCIES\s*=\s*(.*)$', content, re.MULTILINE)
                if match:
                    return match.group(1).split('#')[0].split()
                return []
            except Exception:
                pass
        return []

