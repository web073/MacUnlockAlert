import os

app = os.path.abspath(defines["app"])
files = [app]
symlinks = {"Applications": "/Applications"}
icon_locations = {"Mac Unlock Alert.app": (166, 186), "Applications": (514, 186)}
background = os.path.abspath("build/Install.png")
icon = os.path.join(app, "Contents", "Resources", "Alert.icns")
window_rect = ((160, 140), (680, 428))
icon_size = 108
text_size = 13
default_view = "icon-view"
format = "UDZO"
size = "32M"
