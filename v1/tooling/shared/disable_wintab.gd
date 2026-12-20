extends SceneTree

# Godot 4.8 x86_64 probes WinTab before selecting the tablet driver.
# Clear only the optional UTF-16 filename in the unsigned staging copy.
# An empty name makes LoadLibraryW fail, taking Godot's no-WinTab path.
const TEMPLATE_SHA256 := "582330ed96d4981bc408e6db5cf2c46033c5e46c43254f229a6ab1ee1711f9eb"
const NAME_OFFSET := 81994824

func _initialize() -> void:
    var args := OS.get_cmdline_user_args()
    if args.size() != 2 or FileAccess.get_sha256(args[0]) != TEMPLATE_SHA256 \
            or args[1].get_file() != "KineticOvercharge.exe":
        push_error("Expected the pinned Godot 4.8 Windows template and staged game.")
        quit(1)
        return
    var file := FileAccess.open(args[1], FileAccess.READ_WRITE)
    if not file or not disable_probe(file):
        push_error("Unexpected Windows export layout or signed executable. Review WinTab support.")
        quit(1)
        return
    file.close()
    quit()

func disable_probe(file: FileAccess) -> bool:
    file.seek(0x3c)
    var pe := file.get_32()
    file.seek(pe)
    if file.get_32() != 0x4550 or file.get_16() != 0x8664:
        return false
    # PE32+ certificate directory. Never change an already signed game.
    file.seek(pe + 168)
    if file.get_64() != 0:
        return false
    var name_bytes := "wintab32.dll".to_utf16_buffer()
    file.seek(NAME_OFFSET)
    if file.get_buffer(name_bytes.size()) != name_bytes or file.get_16() != 0 \
            or file.get_buffer(6) != "WTOpen".to_ascii_buffer():
        return false
    name_bytes.fill(0)
    file.seek(NAME_OFFSET)
    if not file.store_buffer(name_bytes):
        return false
    file.flush()
    file.seek(NAME_OFFSET)
    return file.get_buffer(name_bytes.size()) == name_bytes
