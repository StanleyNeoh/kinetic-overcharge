extends SceneTree

const RTC := "libwebrtc_native.macos.template_release.universal"
const FRAMEWORK := "Frameworks/" + RTC + ".framework/"

# Read only known entries and write the embedded PCK to the staging area.
func _initialize() -> void:
    var args := OS.get_cmdline_user_args()
    var app: String = ProjectSettings.get_setting("application/config/name")
    var contents := app + ".app/Contents/"
    var zip := ZIPReader.new()
    if zip.open(args[0]) != OK:
        quit(1)
        return
    for path in ["_CodeSignature/CodeResources", FRAMEWORK + "Resources/Info.plist",
            FRAMEWORK + "_CodeSignature/CodeResources"]:
        if zip.read_file(contents + path).is_empty():
            printerr("Missing macOS bundle entry: ", path)
            quit(1)
            return
    for path in ["MacOS/" + app, FRAMEWORK + RTC + ".dylib"]:
        if not is_universal(zip.read_file(contents + path)):
            printerr("Expected Intel and Apple silicon in ", path)
            quit(1)
            return
    var plist := zip.read_file(contents + "Info.plist").get_string_from_utf8()
    if not plist.contains("NSMicrophoneUsageDescription"):
        printerr("Missing voice chat permission description")
        quit(1)
        return
    var data := zip.read_file(contents + "Resources/" + app + ".pck")
    var pack := FileAccess.open(args[1], FileAccess.WRITE)
    if data.is_empty() or not pack or not pack.store_buffer(data):
        printerr("Cannot extract macOS pack for ", app)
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
