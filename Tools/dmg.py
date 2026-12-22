"""Build the Finder layout without loose artwork in the disk root."""
import sys
from pathlib import Path

from dmgbuild import build_dmg
from ds_store import DSStore
from mac_alias import Alias


def package(app, output):
    root = None

    def remember_mount(mount, options):
        nonlocal root
        root = Path(mount)

    def layout(event):
        if (event.get("type"), event.get("operation")) != (
            "operation::finished", "dsstore::create"
        ):
            return
        # Resolve the Finder alias on the mounted image, not the build machine.
        image = root / app.name / "Contents/Resources/Install.tiff"
        with DSStore.open(str(root / ".DS_Store"), "r+") as store:
            view = store["."]["icvp"]
            view["backgroundType"] = 2
            view["backgroundImageAlias"] = Alias.for_file(str(image)).to_bytes()
            store["."]["icvp"] = view

    build_dmg(str(output), "Mac Unlock Alert", settings={
        "files": [str(app.resolve())],
        "symlinks": {"Applications": "/Applications"},
        "icon_locations": {app.name: (166, 186), "Applications": (514, 186)},
        "window_rect": ((160, 140), (680, 428)),
        "icon_size": 108,
        "text_size": 13,
        "default_view": "icon-view",
        "format": "UDZO",
        "size": "32M",
        "create_hook": remember_mount,
    }, callback=layout)


if __name__ == "__main__":
    package(Path(sys.argv[1]), Path(sys.argv[2]))
