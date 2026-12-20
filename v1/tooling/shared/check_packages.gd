extends SceneTree

# Read entries directly. Never extract paths supplied by a ZIP.
func _initialize():
    var args := OS.get_cmdline_user_args()
    var repo := args[0].replace("\\","/")
    var config := ConfigFile.new()
    if config.load(repo + "/v1/game/project.godot") != OK:
        quit(1)
        return
    var version: String = config.get_value("application","config/version","")
    var pack := ""
    for platform in ["windows","linux"]:
        var digest := check_package(repo,platform,version,args[1])
        if digest.is_empty() or (not pack.is_empty() and digest != pack):
            printerr("Invalid %s release or mismatched PCK. Rebuild both targets." % platform)
            quit(1)
            return
        pack = digest
    print("Both releases verified. PCK SHA-256 ",pack)
    quit()

func digest(bytes: PackedByteArray) -> String:
    var hash := HashingContext.new()
    hash.start(HashingContext.HASH_SHA256)
    hash.update(bytes)
    return hash.finish().hex_encode()

func check_package(repo: String, platform: String, version: String, revision: String) -> String:
    var name := "KineticOvercharge-v%s-%s-x86_64.zip" % [version,platform]
    var path := repo + "/build/releases/" + name
    if not FileAccess.file_exists(path) or not FileAccess.file_exists(path + ".sha256"):
        printerr("Missing ZIP or checksum for ",name)
        return ""
    if FileAccess.get_file_as_string(path + ".sha256").strip_edges() != FileAccess.get_sha256(path) + "  " + name:
        printerr("Checksum mismatch for ",name)
        return ""
    var zip := ZIPReader.new()
    if zip.open(path) != OK: return ""
    var build := repo + "/build/" + platform + "/"
    var addon := repo + "/v1/game/addons/webrtc_native/"
    var exe := "KineticOvercharge." + ("exe" if platform == "windows" else "x86_64")
    var runtime := "libwebrtc_native.%s.template_release.x86_64.%s" % [platform,"dll" if platform == "windows" else "so"]
    var pack := "KineticOvercharge.pck"
    var files := {exe:build + exe, pack:build + pack, runtime:addon + "lib/" + runtime}
    for file in DirAccess.get_files_at(addon):
        if file.begins_with("LICENSE."): files[file] = addon + file
    for file in files:
        if not zip.file_exists(file) or digest(zip.read_file(file)) != FileAccess.get_sha256(files[file]):
            printerr("Missing or changed ",file)
            return ""
    for file in ["BUILD.txt","PLAY.md","trial.md","Godot-Licenses.txt"]:
        if not zip.file_exists(file) or zip.read_file(file).is_empty(): return ""
    if not zip.read_file("PLAY.md").get_string_from_utf8().contains("(trial.md)"): return ""
    var info := zip.read_file("BUILD.txt").get_string_from_utf8().strip_edges().split("\n")
    if info.size() != 4 or info[0] != "Kinetic Overcharge v" + version or info[1] != platform + " x86-64": return ""
    if not info[2].begins_with("Godot 4.8.stable.official."): return ""
    if revision != "unknown" and info[3] != "Revision " + revision: return ""
    zip.close()
    print("Verified ",name)
    return FileAccess.get_sha256(build + pack)
