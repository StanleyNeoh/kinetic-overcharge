# Godot WebRTC native 1.2.2-stable

From the [official GDExtension archive](https://github.com/godotengine/webrtc-native/releases/download/1.2.2-stable/godot-extension-webrtc_native.zip).
Verified against the [GitHub release digest](https://api.github.com/repos/godotengine/webrtc-native/releases/tags/1.2.2-stable).
Archive SHA-256 is `98e9446921740d995bd9ca1be48798dc3c2ceed51e044a25ce18b3cff11f56e5`.

The manifest covers Windows and Linux x86-64 and universal macOS.
On macOS, keep the complete framework including its Resources directory.
The editor loads the debug library. Ship the matching release library beside
each executable with the accompanying LICENSE.* files. The archive includes
the licenses for the extension and its dependencies.

## SHA-256

```
f01b7f8271b01fb9ca3a626ba20495fbc140eada35ca3a2550d252a21c0079c7  lib/libwebrtc_native.macos.template_debug.universal.framework/libwebrtc_native.macos.template_debug.universal.dylib
6b0b7f281834e661881c4a8cb6dff0fd204d021252e0a1009a7eb7bf55900c27  lib/libwebrtc_native.macos.template_release.universal.framework/libwebrtc_native.macos.template_release.universal.dylib
d99224f5411c5083f1d0932f2ed30b0b68f5f697be025671ff0083015f06a033  lib/libwebrtc_native.linux.template_debug.x86_64.so
88c927c551592f526fdb13fab28536629fae026f8d738d7d83ce2cf2493db9e3  lib/libwebrtc_native.linux.template_release.x86_64.so
0faff9c71966de25c09b6959d2b436c62452c661498de8f0bf85f5ece0cb32cd  lib/libwebrtc_native.windows.template_debug.x86_64.dll
3a8053d325a874493f596630b0f165f3a83e265c61d9fd87d82da6cb4c2a81fd  lib/libwebrtc_native.windows.template_release.x86_64.dll
```
