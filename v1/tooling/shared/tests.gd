extends SceneTree

# Both launchers supply absolute paths. Each suite runs in a fresh save profile.
const MOTION := "NETWORK frames=[1-9][0-9]* motion=true catches=1"
var windows := OS.get_name() == "Windows"
var repo: String
var project: String
var logs: String
var profiles: String
var engine := OS.get_executable_path()
var running := {}
var failed := false

func _initialize():
    var args := OS.get_cmdline_user_args()
    repo = args[0].replace("\\","/")
    project = args[1].replace("\\","/")
    logs = args[2].replace("\\","/")
    profiles = args[3].replace("\\","/")
    OS.unset_environment("KO_ICE_SERVERS")
    OS.unset_environment("KO_PEER_SERVER")
    for suite in args.slice(4):
        print("Running ", suite)
        profile(suite)
        match suite:
            "movement": movement()
            "network": network()
            "signal": signaling()
            "webrtc": webrtc()
            "team-network": teams()
            "spawn-split":
                for respond in [false,true]:
                    var job := "spawn-split-" + ("counterfire" if respond else "control")
                    profile(job)
                    var split_args := ["--script","res://tests/spawn_split.gd"]
                    if respond: split_args.append_array(["--","--counterfire"])
                    start(job,split_args)
                    finish(job,"SPLIT COMPLETE waves=252 returns=1008 instant=0 exits=1008 survivors=[0-9]+ failures=0",240)
                    if respond: expect(job,"COUNTERFIRE attempts=[1-9][0-9]* attackers_lost=[1-9][0-9]*")
            "roster-traffic":
                for dedicated in [false,true]:
                    var job := "roster-traffic-" + ("dedicated" if dedicated else "host")
                    profile(job)
                    var roster_args := ["--script","res://tests/roster_traffic.gd"]
                    if dedicated: roster_args.append_array(["--","--dedicated-test","--churn"])
                    start(job,roster_args)
                    # The dedicated run adds 30 reconnects. Each roster transition
                    # still has its own 180-physics-frame deadline in the fixture.
                    finish(job,"ROSTER TRAFFIC passed dedicated=%s" % dedicated,180 if dedicated else 45)
                    if dedicated: expect(job,"ROSTER cycle=30 tick=[1-9][0-9]*")
                    expect(job,"TEAM pilots=8 host_us_per_tick=[1-9][0-9]* snapshot_bytes_per_60_ticks=[1-9][0-9]*")
            "acceptance":
                for key in ["match_acceptance","class_clearance","peer_limits","paired_cover","peer_stakes"]:
                    profile(key)
                    test(key,key.to_upper().replace("_"," ") + " [1-9][0-9]* checks, 0 failures")
                for key in ["delayed_kits","glide_kits"]:
                    profile(key)
                    test(key,key.to_upper().replace("_"," ") + " checks=[1-9][0-9]* failures=0")
            "graphics":
                test("graphics","GRAPHICS COMPLETE")
            "arena":
                test("team_rules", "TEAM RULES [1-9][0-9]* checks, 0 failures")
                var cases := {
                    "team_spawn": "TEAM SPAWN shots=20 lanes=160 exits=300 failures=0",
                    "spawn_routes": "SPAWN ROUTES COMPLETE routes=40 waves=40 failures=0",
                    "menu_navigation": "MENU NAVIGATION COMPLETE failures=0",
                    "rematch": "REMATCH COMPLETE [1-9][0-9]* checks, 0 failures",
                    "death_recap": "DEATH RECAP [1-9][0-9]* checks, 0 failures",
                    "bot_identity": "BOT IDENTITY COMPLETE failures=0",
                    "bot_sight": "SIGHT COMPLETE failures=0",
                    "bot_kit": "BOT KIT COMPLETE failures=0",
                    "bot_motion": "BOT MOTION COMPLETE failures=0",
                    "bot_route": "BOT ROUTE COMPLETE failures=0",
                    "bot_aim": "BOT AIM COMPLETE failed=false",
                    "bot_modes": "BOT MODES COMPLETE failed=false",
                    "lobby_stakes": "LOBBY COMPLETE failures=0",
                    "guest_fire": "GUEST FIRE COMPLETE failures=0",
                    "roles": "ROLES COMPLETE failures=0",
                    "series": "SERIES COMPLETE failures=0",
                    "voice_controls": "VOICE COMPLETE failures=0",
                    "voice_rejoin": "VOICE REJOIN checks=[1-9][0-9]* failures=0",
                    "pilot_feedback": "FEEDBACK COMPLETE failures=0",
                    "practice_records": "PRACTICE RECORDS COMPLETE failures=0",
                    "round_results": "ROUND RESULTS COMPLETE [1-9][0-9]* checks, 0 failures",
                    "host_exit": "HOST EXIT COMPLETE [1-9][0-9]* checks, 0 failures",
                    "peer_rematch": "PEER REMATCH COMPLETE [1-9][0-9]* checks, 0 failures",
                    "delayed_kits": "DELAYED KITS checks=[1-9][0-9]* failures=0",
                    "first_flight": "FIRST FLIGHT COMPLETE failures=0",
                    "practice_route": "PRACTICE ROUTE COMPLETE failures=0",
                    "bot_objective": "BOT OBJECTIVE COMPLETE failures=0",
                    "combat_coverage": "COMBAT COVERAGE COMPLETE failures=0",
                    "comfort": "COMFORT COMPLETE",
                    "field_kit": "FIELD KIT COMPLETE",
                    "audio_mix": "AUDIO MIX COMPLETE",
                    "smoke_cost": "SMOKE COST failures=0",
                    "cannon_matrix": "CANNON rows=8640 .* failures=0",
                    "follow_vision": "FOLLOW VISION COMPLETE",
                    "snapshot_views": "SNAPSHOT VIEWS checks=[1-9][0-9]* failures=0",
                    "hud_accessibility": "HUD ACCESSIBILITY COMPLETE failures=0",
                    "flight_readout": "FLIGHT READOUT failures=0",
                    "hit_cues": "HIT CUES COMPLETE",
                    "bot_underpass": "BOT UNDERPASS COMPLETE failures=0",
                }
                for key in cases:
                    profile(key)
                    test(key, cases[key])
                profile("delayed_duels")
                run("delayed_duels", ["--fixed-fps", "60", "--script", "res://tests/delayed_duels.gd"], "DELAYED DUELS checks=[1-9][0-9]* failures=0")
                for fps in [30,60,90,120,144,240]:
                    var key := "minigun-%d" % fps
                    profile(key)
                    run(key, ["--fixed-fps", str(fps), "--script", "res://tests/laser_cadence.gd"], "MINIGUN COMPLETE shots=77 failures=0")
                    profile("peer-" + key)
                    run("peer-" + key, ["--fixed-fps", str(fps), "--script", "res://tests/peer_cadence.gd"], "PEER CADENCE COMPLETE failures=0")
                for fps in [60,120,144]:
                    var key := "camera-%d" % fps
                    profile(key)
                    run(key, ["--fixed-fps", str(fps), "--script", "res://tests/camera_cadence.gd"], "PAN repeats=0 stale=0 .*")
            "offline":
                test("practice", "OFFLINE COMPLETE [1-9][0-9]* checks, 0 failures")
                profile("training-range")
                test("training_range", "TRAINING RANGE failures=0")
                test("training", "TRAINING failures=0")
                profile("trials")
                test("trials", "TRIALS failures=0")
            "controls":
                test("controls-configure", "CONTROLS saved", "controls", ["--configure"])
                test("controls-fly", "CONTROLS flight .*", "controls", ["--fly"])
            "gamepad":
                run("controller-lap", ["--fixed-fps", "60", "--script", repo + "/v1/tooling/shared/controller_lap.gd"], "GAMEPAD LAP gates=8 .* deaths=0 .*")
                test("gamepad", "GAMEPAD remapped jump and turn .*")
            "scene": run("scene", ["--scene","res://main.tscn","--quit-after","120"], "")
            "negative":
                start("negative", ["--script", repo + "/v1/tooling/shared/negative.gd"])
                finish("negative", "SCRIPT ERROR: Assertion failed: deliberate runner failure.*", 15, true)
            "server": packaged_server()
            "packets": packets()
            _: fail("Unknown suite " + suite)
        for job in running.keys(): stop(job)
        if failed:
            quit(1)
            return
    print("SUITES PASSED")
    quit()

func profile(name: String):
    var path := profiles.path_join(name)
    if DirAccess.make_dir_recursive_absolute(path) != OK:
        fail("Cannot create " + path)
    var key := "APPDATA" if windows else "XDG_DATA_HOME"
    OS.set_environment("HOME" if OS.get_name() == "macOS" else key, path)

func fail(message: String):
    if not failed: printerr(message)
    failed = true

func log_path(job: String) -> String:
    return logs.path_join(job + ".log")

func output(job: String) -> String:
    var file := FileAccess.open(log_path(job), FileAccess.READ)
    return file.get_as_text().replace("\r","") if file else ""

func start(job: String, args: Array, executable := ""):
    if failed: return
    var log_file := FileAccess.open(log_path(job), FileAccess.WRITE)
    if not log_file:
        fail("Cannot write " + log_path(job))
        return
    log_file.close()
    var options := ["--headless","--log-file",log_path(job)]
    if executable.is_empty():
        executable = engine
        options.append_array(["--path", project])
    var pid := OS.create_process(executable, options + args)
    if pid <= 0:
        fail("Cannot launch " + executable)
        return
    running[job] = pid

func stop(job: String):
    if not running.has(job): return
    var pid: int = running[job]
    if OS.is_process_running(pid): OS.kill(pid)
    running.erase(job)

func wait_ready(job: String, marker: String):
    if failed: return
    var deadline := Time.get_ticks_msec() + 8000
    while not output(job).contains(marker):
        if not OS.is_process_running(running[job]) or Time.get_ticks_msec() > deadline:
            fail("Missing %s in %s" % [marker,log_path(job)])
            return
        OS.delay_msec(40)

func expect(job: String, pattern: String):
    if failed or pattern.is_empty(): return
    var result := RegEx.create_from_string("(?m)^" + pattern + "$").search(output(job))
    if not result:
        fail("Missing %s in %s" % [pattern, log_path(job)])
    else:
        print(result.get_string())

func log_error(job: String) -> RegExMatch:
    return RegEx.create_from_string("(?m)(?:^|\\s)ERROR:.*").search(output(job))

func check_errors(job: String):
    var error := log_error(job)
    if error: fail("%s in %s" % [error.get_string(),log_path(job)])

func finish(job: String, marker: String, seconds := 45, negative := false):
    if failed: return
    var pid: int = running[job]
    var deadline := Time.get_ticks_msec() + seconds * 1000
    while OS.is_process_running(pid):
        if Time.get_ticks_msec() > deadline:
            fail("Timeout in " + log_path(job))
            return
        OS.delay_msec(40)
    running.erase(job)
    var status := OS.get_process_exit_code(pid)
    if negative:
        if not log_error(job): fail("Runner accepted a deliberate script error")
    else:
        check_errors(job)
        if status != 0: fail("Exit %d in %s" % [status,log_path(job)])
    expect(job, marker)

func run(job: String, args: Array, marker: String):
    start(job, args)
    finish(job, marker)

func test(job: String, marker: String, script := "", args := []):
    var path := job if script.is_empty() else script
    # The delayed minigun volley needs one network poll per simulated tick.
    # Keep the separate peer cadence matrix at all six frame rates.
    var clock := ["--fixed-fps","60"] if job == "delayed_kits" else []
    run(job, clock + ["--script","res://tests/" + path + ".gd","--"] + args, marker)

func movement():
    test("crouch", "CROUCH failures=0")
    test("movement", "COMPLETE [1-9][0-9]* checks, 0 failures", "run")
    for key in ["course","boost","hop","loss"]:
        test(key, key.to_upper() + " failures=0")
    for preset in ["baseline","quick"]:
        test("route-" + preset, "ROUTE " + preset + " .*pass=true", "route", ["--tuning=" + preset])
    test("arena","ARENA pass=true","arena_routes")

func room() -> String:
    return "--room=" + Crypto.new().generate_random_bytes(6).hex_encode().to_upper()

func loopback(dedicated: bool, rtc: bool):
    var host := "dedicated" if dedicated else ("rtc-host" if rtc else "host")
    var guest := "rtc-guest" if rtc else "guest"
    var args := ["--script","res://tests/network.gd","--", room()]
    if rtc: args.append("--rtc")
    start(host, args + (["--server"] if dedicated else ["--host","--no-impact","--tuning=quick"]))
    wait_ready(host, "WebRTC room ready" if rtc else "Hosting on UDP 39125")
    args.append("--join=127.0.0.1")
    var pilots := ["pilot1","pilot2"] if dedicated else [guest]
    for pilot in pilots:
        start(pilot, args + (["--dedicated-test","--no-impact"] if dedicated else ["--expect-quick"]))
    finish(host, "SERVER catches=1" if dedicated else MOTION, 25)
    for pilot in pilots: finish(pilot, MOTION, 25)

func network():
    loopback(false,false)
    loopback(true,false)
    for mode in ["direct","dedicated"]:
        var job: String = "recovery-" + mode
        test(job,"RECOVERY passed","recovery",["--" + mode + "-test"])
        if output(job).contains("test-code"): fail("Room code leaked in " + log_path(job))

func webrtc():
    loopback(false,true)
    test("public-room","PASS public RTC room","public_room")
    test("room-recovery","ROOM RECOVERY OK","room_recovery")
    test("room-session","RTC SESSION PASS live=false elapsed_ms=[1-9][0-9]*","room_session",["--interrupt-signaling"])
    test("room-chat","COMMUNICATIONS OK","communications",["--webrtc-test"])

func signaling():
    var port := OS.get_environment("KO_SIGNAL_TEST_PORT")
    if port.is_empty(): port = "39080"
    if not port.is_valid_int() or int(port) < 1 or int(port) > 65535:
        fail("Invalid signaling test port")
        return
    start("signal",["--script",repo + "/v1/tooling/shared/signal.gd","--","--port=" + port],engine)
    wait_ready("signal","RTC_SIGNAL_READY")
    run("signal-client",["--script",repo + "/v1/tooling/shared/signal_test.gd","--",port],"RTC_SIGNAL_TEST_PASS")
    stop("signal")
    check_errors("signal")
    if output("signal").contains("ABC123") or output("signal").contains("private-"):
        fail("Sensitive signaling data logged")

func teams():
    for transport in ["enet","webrtc"]:
        for mode in ["host","dedicated"]:
            var job := "team-%s-%s" % [transport,mode]
            var args := []
            if transport == "webrtc": args.append("--webrtc-test")
            if mode == "dedicated": args.append_array(["--dedicated-test","--rounds"])
            test(job,"TEAM_NETWORK eight pilots passed dedicated=%s webrtc=%s" % [mode == "dedicated",transport == "webrtc"],"team_network", args)
            expect(job,"TEAM_PLAY moving=8 loadouts=6")
            expect(job,"TEAM pilots=8 host_us_per_tick=[1-9][0-9]* snapshot_bytes_per_60_ticks=[1-9][0-9]*")
            if RegEx.create_from_string("(?i)MTU|packet.*too (big|large)|fragmentation").search(output(job)):
                fail("Oversized packet in " + log_path(job))

func package() -> String:
    if OS.get_name() == "macOS":
        return profiles.path_join("Kinetic Overcharge.app/Contents/MacOS/Kinetic Overcharge")
    return repo + ("/build/windows/KineticOvercharge.exe" if windows else "/build/linux/KineticOvercharge.x86_64")

func start_server(job: String, code: String, seconds: int, options := []):
    # Release builds buffer log output. Check the port before and after launch,
    # then let the server exit normally so its log is flushed and checked.
    var probe := PacketPeerUDP.new()
    if probe.bind(39125) != OK:
        fail("Free UDP port 39125 before testing.")
        return
    probe.close()
    # The game applies its own FPS setting at startup, overriding --max-fps.
    start(job, ["--frame-delay","16","--quit-after",str(seconds * 60),"--","--server",code] + options, package())
    if failed: return
    var deadline := Time.get_ticks_msec() + 8000
    while probe.bind(39125) == OK:
        probe.close()
        if not OS.is_process_running(running[job]) or Time.get_ticks_msec() > deadline:
            fail("Server did not bind UDP 39125. See " + log_path(job))
            return
        OS.delay_msec(50)

func packaged_server():
    var code := room()
    start_server("server",code,7)
    for client in ["client1","client2"]:
        start(client,["--quit-after","150","--","--join=127.0.0.1",code],package())
    for client in ["client1","client2"]: finish(client,"Connected",15)
    finish("server","Hosting on UDP 39125",15)
    if output("server").count("Pilot joined") != 2: fail("Expected two joins in " + log_path("server"))

func matching_lines(job: String, prefix: String) -> Array:
    var result := []
    for line in output(job).split("\n"):
        if line.begins_with(prefix): result.append(line)
    if result.is_empty(): fail("Missing " + prefix + " in " + log_path(job))
    return result

func packets():
    var pack := repo + "/build/windows/KineticOvercharge.pck"
    if not FileAccess.file_exists(pack) or FileAccess.get_sha256(pack) != FileAccess.get_sha256(repo + "/build/linux/KineticOvercharge.pck"):
        fail("Build both targets from the same revision before testing packets.")
        return
    # The editor loads the debug WebRTC library next to its executable for a PCK.
    var client := profiles.path_join(engine.get_file())
    var lib := "libwebrtc_native." + ("windows.template_debug.x86_64.dll" if windows else "linux.template_debug.x86_64.so")
    if OS.get_name() == "macOS":
        client = profiles.path_join("MacOS/Godot")
    elif DirAccess.copy_absolute(engine,client,493) != OK or DirAccess.copy_absolute(project + "/addons/webrtc_native/lib/" + lib,profiles.path_join(lib)) != OK:
        fail("Cannot stage the packet test editor")
        return
    for safe in [false,true]:
        var clean := trial(client,pack,false,safe)
        if failed: return
        var impaired := trial(client,pack,true,safe)
        if failed: return
        if clean != impaired: fail("Clean and impaired landings differ")

func trial(client: String, pack: String, impaired: bool, safe: bool) -> Array:
    var mode := "impaired" if impaired else "clean"
    var prefix := mode + ("-safe" if safe else "")
    var server := prefix + "-host"
    var observer := prefix + "-observer"
    var pilot := prefix + "-pilot"
    var code := room()
    var args := ["--main-pack",pack,"--script",repo + "/v1/tooling/shared/packet_trial.gd","--",code]
    if safe: args.append("--expect-safe")
    start_server(server,code,15,["--no-impact"] if safe else [])
    start(observer,args + ["--observer","--join=127.0.0.1"],client)
    wait_ready(observer,"Connected")
    start(pilot,args + ["--" + mode],client)
    finish(pilot,"TRIAL .*",25)
    finish(observer,"TRIAL .*",25)
    finish(server,"Hosting on UDP 39125",25)
    if failed: return []
    var events := matching_lines(server,"CHASE ")
    for job in [observer,pilot]:
        if matching_lines(job,"CHASE ") != events: fail("Chase events differ for " + job)
    return matching_lines(pilot,"LAND ")
