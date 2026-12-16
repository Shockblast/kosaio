from pathlib import Path
from core.manifest import ManifestParser

SAMPLE_REGISTRY = """
ID="flycast"
NAME="Flycast Emulator"
DESC="A Sega Dreamcast/Naomi emulator with GDB support"
TAGS="emulator,dreamcast,naomi,gdb"
TYPE="emulator"
"""

SAMPLE_REGISTRY_WITH_PIPE = """
ID="testlib"
NAME="Test Library"
DESC="A library for rendering | and other things"
TAGS="lib,test"
TYPE="lib"
"""

class TestManifestParser:
    def test_parse_registry_file(self, tmp_path):
        mf = tmp_path / "flycast.sh"
        mf.write_text(SAMPLE_REGISTRY)
        m = ManifestParser.parse_registry_file(mf)
        assert m is not None
        assert m.id == "flycast"
        assert m.name == "Flycast Emulator"
        assert m.desc == "A Sega Dreamcast/Naomi emulator with GDB support"
        assert m.tags == "emulator,dreamcast,naomi,gdb"
        assert m.type == "emulator"

    def test_parse_registry_pipe_in_desc(self, tmp_path):
        mf = tmp_path / "testlib.sh"
        mf.write_text(SAMPLE_REGISTRY_WITH_PIPE)
        m = ManifestParser.parse_registry_file(mf)
        assert m is not None
        assert "|" not in m.desc, "Pipe should be sanitized from desc"
        assert "and other things" in m.desc

    def test_parse_empty_file(self, tmp_path):
        mf = tmp_path / "empty.sh"
        mf.write_text("")
        m = ManifestParser.parse_registry_file(mf)
        assert m is None

    def test_to_pipe_string_contains_no_extra_pipes(self, tmp_path):
        mf = tmp_path / "flycast.sh"
        mf.write_text(SAMPLE_REGISTRY)
        m = ManifestParser.parse_registry_file(mf)
        assert m is not None
        pipe = m.to_pipe_string()
        # id|name|desc|tags|type|path = 5 delimiters = 6 fields
        assert pipe.count("|") == 5


class TestPortRecipeParser:
    def test_parse_recipe_prefixed_vars(self, tmp_path):
        port_dir = tmp_path / "libpng"
        port_dir.mkdir()
        recipe = port_dir / "recipe.mk"
        recipe.write_text(
            "libpng_PORTVERSION =       1.6.38\n"
            "libpng_SHORT_DESC =        Test desc\n"
            "libpng_DEPENDENCIES =      zlib\n"
            "libpng_GIT_REPO =          https://example.com/libpng\n"
            "libpng_GIT_HASH =          abc123\n"
        )
        m = ManifestParser.parse_port_makefile(recipe)
        assert m is not None
        assert m.id == "libpng"
        assert m.desc == "Test desc"
        assert m.version == "1.6.38"
        assert m.repo == "https://example.com/libpng"
        assert m.git_hash == "abc123"

    def test_parse_recipe_no_deps(self, tmp_path):
        port_dir = tmp_path / "zlib"
        port_dir.mkdir()
        recipe = port_dir / "recipe.mk"
        recipe.write_text(
            "zlib_PORTVERSION = 1.4\n"
            "zlib_SHORT_DESC = Compression lib\n"
        )
        m = ManifestParser.parse_port_makefile(recipe)
        assert m is not None
        assert m.version == "1.4"

    def test_parse_legacy_makefile_still_works(self, tmp_path):
        port_dir = tmp_path / "oldport"
        port_dir.mkdir()
        mk = port_dir / "Makefile"
        mk.write_text("SHORT_DESC=Legacy\nPORTVERSION=0.1\n")
        m = ManifestParser.parse_port_makefile(mk)
        assert m is not None
        assert m.desc == "Legacy"
        assert m.version == "0.1"

    def test_get_port_dependencies_recipe(self, tmp_path, monkeypatch):
        from core.config import cfg
        ports = tmp_path / "kos-ports"
        (ports / "libparallax").mkdir(parents=True)
        (ports / "libparallax" / "recipe.mk").write_text(
            "libparallax_DEPENDENCIES =      libkmg libimageload\n"
            "libparallax_SHORT_DESC = x\n"
        )
        monkeypatch.setattr(cfg, "kos_ports_dir_override", str(ports))
        deps = ManifestParser.get_port_dependencies("libparallax")
        assert deps == ["libkmg", "libimageload"]

    def test_version_override_hash_wins(self, tmp_path):
        port_dir = tmp_path / "kos-ports" / "sh4zam"
        port_dir.mkdir(parents=True)
        (port_dir / "recipe.mk").write_text(
            "sh4zam_PORTVERSION = 1.0.0\n"
            "sh4zam_SHORT_DESC = test\n"
            "sh4zam_GIT_HASH = aaa111\n"
        )
        (tmp_path / "kos-ports" / "version_override.mk").write_text(
            "sh4zam_GIT_HASH = bbb222\n"
        )
        m = ManifestParser.parse_port_recipe(port_dir / "recipe.mk")
        assert m is not None
        assert m.git_hash == "bbb222"
        assert m.hash_overridden is True

    def test_no_override_keeps_recipe_hash(self, tmp_path):
        port_dir = tmp_path / "kos-ports" / "sh4zam"
        port_dir.mkdir(parents=True)
        (port_dir / "recipe.mk").write_text(
            "sh4zam_PORTVERSION = 1.0.0\n"
            "sh4zam_SHORT_DESC = test\n"
            "sh4zam_GIT_HASH = aaa111\n"
        )
        m = ManifestParser.parse_port_recipe(port_dir / "recipe.mk")
        assert m is not None
        assert m.git_hash == "aaa111"
        assert m.hash_overridden is False
