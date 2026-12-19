extends SceneTree

const CONTENTS := "Kinetic Overcharge.app/Contents/"
const RTC := "libwebrtc_native.macos.template_release.universal"
const FRAMEWORK := "Frameworks/" + RTC + ".framework/"

# Read only known entries and write the embedded PCK to the staging area.
func _initialize() -> void:
    var args := OS.get_cmdline_user_args()
    var zip := ZIPReader.new()
    if zip.open(args[0]) != OK:
        quit(1)
        return
    for path in ["_CodeSignature/CodeResources", FRAMEWORK + "Resources/Info.plist",
            FRAMEWORK + "_CodeSignature/CodeResources", "Resources/Kinetic Overcharge.pck"]:
        if zip.read_file(CONTENTS + path).is_empty():
            printerr("Missing macOS bundle entry: ", path)
            quit(1)
            return
    for path in ["MacOS/Kinetic Overcharge", FRAMEWORK + RTC + ".dylib"]:
        if not is_universal(zip.read_file(CONTENTS + path)):
            printerr("Expected Intel and Apple silicon in ", path)
            quit(1)
            return
    var plist := zip.read_file(CONTENTS + "Info.plist").get_string_from_utf8()
    if not plist.contains("NSMicrophoneUsageDescription"):
        printerr("Missing voice chat permission description")
        quit(1)
        return
    var pack := FileAccess.open(args[1], FileAccess.WRITE)
    if not pack or not pack.store_buffer(zip.read_file(CONTENTS + "Resources/Kinetic Overcharge.pck")):
        quit(1)
        return
    pack.close()
    print("Verified universal macOS bundle")
    quit()

func is_universal(data: PackedByteArray) -> bool:
    # Big-endian Mach-O fat header followed by two 20-byte architecture records.
    if data.size() < 48 or data.slice(0, 8).hex_encode() != "cafebabe00000002":
        return false
    var cpus := [data.slice(8, 12).hex_encode(), data.slice(28, 32).hex_encode()]
    return "01000007" in cpus and "0100000c" in cpus
