import pytest
from pathlib import Path
from core.config import Config

class TestConfig:
    def test_defaults_when_no_env(self, monkeypatch):
        monkeypatch.delenv("KOSAIO_DIR", raising=False)
        monkeypatch.delenv("DREAMCAST_SDK", raising=False)
        monkeypatch.delenv("PROJECTS_DIR", raising=False)
        c = Config()
        assert c.kosaio_dir == Path("/opt/kosaio")
        assert c.sdk_root == Path("/opt/toolchains/dc")
        assert c.projects_root == Path("/opt/projects")

    def test_get_tool_dir(self):
        c = Config()
        assert c.get_tool_dir("kos") == Path("/opt/toolchains/dc/kos")
        assert c.get_tool_dir("flycast") == c.kosaio_dir / "data" / "repos" / "flycast"

    def test_kos_ports_dir_property(self):
        c = Config()
        assert c.kos_ports_dir == Path("/opt/toolchains/dc/kos-ports")
