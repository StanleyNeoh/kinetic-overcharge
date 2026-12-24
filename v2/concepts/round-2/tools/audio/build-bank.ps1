# Prepare only the chosen cuts. The private library and review WAVs stay outside the game.
param([string] $FFmpeg, [string] $Library, [string] $Capture)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..\..\..\..").Path
$review = Join-Path $root 'v2\concepts\round-2\audio\private'
if (!$FFmpeg) {
    $tool = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($tool) { $FFmpeg = $tool.Source }
    else { $FFmpeg = (Get-ChildItem "$root\.tools\windows" -Filter ffmpeg.exe -File -Recurse | Select-Object -First 1).FullName }
}
if (!$FFmpeg) { throw 'Pass -FFmpeg with a local FFmpeg executable.' }
& "$root\v2\tooling\sonniss\build.ps1" -Library $Library -RenderAlternatives
$catalog = Get-Content -LiteralPath "$review\catalog.json" -Raw -Encoding utf8 | ConvertFrom-Json
$work = Join-Path $review 'mix'
New-Item -ItemType Directory -Force -Path $work | Out-Null
$clips = [ordered]@{}

function Find-AudioSource([string] $Key) {
    $matches = @($catalog | Where-Object { $_.file.Contains($Key) })
    if ($matches.Count -ne 1) { throw "Check source $Key" }
    return ([uri]$matches[0].url).LocalPath
}

function Add-Cut($Name, $Key, $Start, $End, $Db, $Speed=1, $Fade=0.04) {
    $mix = [SonnissPreview]::new()
    $mix.Layer((Find-AudioSource $Key),$Start,$End,$Speed,1,0,0.002,$Fade,55,16000,0)
    $clips[$Name] = Join-Path $work "$Name.wav"
    $mix.Save($clips[$Name],$Db)
}

function Invoke-Encoder {
    & $FFmpeg -nostdin -y -hide_banner -loglevel error @args
    if ($LASTEXITCODE) { throw "FFmpeg failed for $args" }
}

# Put the join inside a crossfade. The end and start of the file are adjacent source samples.
function Add-Loop($Name,$Key,$Seconds,$Target,$Filter='highpass=f=55',$Start=0) {
    $mid = $Seconds - 1
    $graph = "[0:a]aresample=48000,aformat=channel_layouts=mono,$Filter,asplit=3[a][b][c];" +
        "[a]atrim=end=1[head];[b]atrim=start=1:end=$mid,asetpts=PTS-STARTPTS[middle];" +
        "[c]atrim=start=$mid,asetpts=PTS-STARTPTS[tail];[tail][head]acrossfade=d=1:c1=qsin:c2=qsin[seam];" +
        "[middle][seam]concat=n=2:v=0:a=1[out]"
    $clips[$Name] = Join-Path $work "$Name.wav"
    $raw = Join-Path $work "$Name-raw.wav"
    Invoke-Encoder -ss $Start -t $Seconds -i (Find-AudioSource $Key) -filter_complex $graph -map '[out]' $raw
    # Measure the whole loop so gain stays constant across the splice.
    $ErrorActionPreference = 'Continue'
    $stats = & $FFmpeg -nostdin -hide_banner -i $raw -af volumedetect -f null - 2>&1 | Out-String
    $ErrorActionPreference = 'Stop'
    if ($stats -notmatch 'mean_volume: ([-.0-9]+) dB') { throw "Cannot level $Name" }
    $gain = $Target - [double]$Matches[1]
    if ($stats -notmatch 'max_volume: ([-.0-9]+) dB') { throw "Cannot peak check $Name" }
    $gain = [Math]::Min($gain, -3 - [double]$Matches[1])
    Invoke-Encoder -i $raw -af "volume=$($gain)dB" $clips[$Name]
}

foreach ($id in 'coin-flick','parry-ring','radar-scan','radar-double','exhale','effort','boxer',
                 'melee-hit','breath-release','breath-recover','rogue-slash') {
    $clips[$id] = "$review\previews\$id.wav"
}
Add-Cut 'ready' 'Standing By' 0 2.396 -17
Add-Cut 'backup' 'Need Backup' 0 2.117 -17
Add-Cut 'objective' 'Objective Completed' 0 1.268 -17
Add-Cut 'headshot' 'Headshot' 0 1.153 -17
Add-Cut 'monster' 'Monster Kill' 0 3.703 -18
Add-Cut 'laugh-a' 'Laughing Female' 0 0.709 -19
Add-Cut 'laugh-b' 'Police Officer Laugh' 0 1.73 -19
Add-Cut 'whistle' 'Whistle Male' 0 2.441 -22
Add-Cut 'sigh' 'Idle Annoyed' 0 1.037 -19
Add-Cut 'pant' 'Panting Male' 1.15 3.55 -22
Add-Cut 'yell' 'Active Yell 19' 0 0.443 -20
Add-Cut 'hook' 'Flicking Carabiner' 0 0.435 -17
Add-Cut 'reel' 'Tape Measure Pull' 1.01 1.955 -21 1.18 0.14
Add-Cut 'lock' 'Screwing Lock' 2.1 2.655 -18 1.4
Add-Cut 'swing' 'Swift Melee' 0 0.89 -17
Add-Cut 'draw' 'Sword Slide Cuts' 0.126 0.77 -19
Add-Cut 'hammer' 'Heavy Weapon Swing' 0 0.84 -15
Add-Cut 'hammer-impact' 'Metal Hit Thud' 0 1.62 -16 1 0.49
Add-Cut 'accept' 'Interface Accept Glassy' 0 0.437 -23
Add-Cut 'marker' 'Interface Sci-Fi Ping' 0 0.749 -22
Add-Cut 'alert' 'Glitch_Corrupted_Data' 0.23 0.55 -23 1 0.07

# A short puff of air with a rounded attack. Avoid pitched sweeps on repeated boosts.
$boost = [SonnissPreview]::new()
$boost.Layer((Find-AudioSource 'Wind, Rush, Whoosh, Long'),0.055,0.608,1.12,0.70,0,0.028,0.32,95,1450,4.3)
$boost.Layer((Find-AudioSource 'Eye Of The Storm'),7.5,8.12,1.11,1,0,0.03,0.36,60,450,4.5)
$clips['boost'] = Join-Path $work 'boost.wav'
$boost.Save($clips['boost'],-24)

# Edited mono effects are independent of the private recording collection.
$dir = Join-Path $root 'v2\concepts\round-2\audio'
$clips['Revolver'] = Join-Path $dir 'sidearm.wav'
$clips['explosion'] = Join-Path $dir 'explosion.wav'

# Give each weapon a distinct transient and tail. Keep automatic fire short.
foreach ($spec in @(
    @('Shotgun',2.637,3.52,0.79,0.69,-14),
    @('Sniper',5.47,7.35,0.93,1.27,-14),
    @('fire',2.637,2.91,1.49,1.48,-19)
)) {
    $name,$start,$end,$speed,$crack,$db = $spec
    $shot = [SonnissPreview]::new()
    $shot.Layer((Find-AudioSource 'CrackerPull_WithBang'),0.048,0.31,$crack,0.68,0,0.001,0.1,150,15500,8)
    $shot.Layer((Find-AudioSource 'powerful explosions_multiples'),$start,$end,$speed,1,0,0.001,0.16,48,12000,2)
    if ($name -eq 'Shotgun') {
        $shot.Layer((Find-AudioSource 'Case_Closed06'),0.17,0.49,0.75,0.33,0.32,0.005,0.09,260,13200,2)
    }
    $clips[$name] = Join-Path $work "$name.wav"
    $shot.Save($clips[$name],$db)
}
$landing = [SonnissPreview]::new()
$landing.Layer((Find-AudioSource 'FFW003'),18.191,18.53,0.74,1,0,0.003,0.2,45,2200,4)
$landing.Layer((Find-AudioSource 'Action Inventory Open Flip Cloth'),0,0.53,1.1,0.34,0.03,0.01,0.18,140,6350,3)
$landing.Layer((Find-AudioSource 'Case_Closed06'),0,0.19,0.7,0.55,0,0.002,0.13,45,900,3)
$clips['landing'] = Join-Path $work 'landing.wav'
$landing.Save($clips['landing'],-19)
# Keep just the sole contact, with a muted tap in place of the scuff.
foreach ($spec in @(@('sole-a',9.288,0.049),@('sole-b',18.725,0.655),@('sole-c',19.187,1.323))) {
    $name,$heel,$tap = $spec
    $step = [SonnissPreview]::new()
    $step.Layer((Find-AudioSource 'FFW003'),$heel,($heel+0.153),1.03,1,0,0.006,0.09,125,1900,10)
    $step.Layer((Find-AudioSource 'Spear And Stick Impact, Wooden'),$tap,($tap+0.112),0.74,0.35,0.005,0.003,0.08,220,2400,13)
    $clips[$name] = Join-Path $work "$name.wav"
    $step.Save($clips[$name],-26)
}
Add-Cut 'invalid' 'UI Button Analog Vintage Double' 0 0.166 -25

Add-Loop 'wind' 'Eye Of The Storm' 19 -23 'highpass=f=95,lowpass=f=2850'
Add-Loop 'glide' 'Whipping Constricted' 7 -26 'highpass=f=80,lowpass=f=1500'
Add-Loop 'flats' 'Meadow Pipits calling' 37 -26 'highpass=f=95,lowpass=f=2400' 16
Add-Loop 'factory' 'Factory Loop Heavy' 19 -24
Add-Loop 'cliffs' 'ChimneyWind05' 32 -25
Add-Loop 'bells' '25 Church Bells' 43 -30 'highpass=f=135,lowpass=f=2200' 10
Add-Loop 'forest' 'Ambience Jungle Night' 23 -32 'highpass=f=70,lowpass=f=4600'
Add-Loop 'mill' 'Medium Waves at Pebble Beach' 35 -25
Add-Loop 'rail' 'TrainInterior09' 36 -27 'highpass=f=50,lowpass=f=720' 12
Add-Loop 'pass' 'Electric Train Passby 02' 44 -25
Add-Loop 'river' 'Summer Tennessee Lake' 39 -25
Add-Loop 'arch' 'ChimneyWind05' 29 -26 'highpass=f=80,lowpass=f=850' 63
Add-Loop 'power' 'Deep Fridge Hum' 29 -31 'highpass=f=80,lowpass=f=930' 18
Add-Loop 'reactor' 'Ship Reactor Synth' 21 -28 'highpass=f=45,lowpass=f=280'
Add-Loop 'coast' 'Soft Waves Cliffs' 24 -25
Add-Loop 'squall' 'StormAmbience11' 47 -26 'highpass=f=48,lowpass=f=1700' 40
Add-Loop 'snow' 'Wind Strong Metal Rattle' 41 -26 'highpass=f=90,lowpass=f=2650' 6
Add-Loop 'ice' 'ice, movement, ice drift' 38 -24
Add-Loop 'interior' 'Roomtone Space' 21 -26
Add-Loop 'airlock' 'Small Plane Cruise Altitude' 32 -27 'highpass=f=60,lowpass=f=410' 8
Add-Loop 'rain' 'Rain Medium Exterior Splatter' 38 -26
Add-Loop 'street' 'City Nightlife Ext Street' 44 -29 'highpass=f=110,lowpass=f=760,lowpass=f=900' 54

# Little-endian count followed by Pascal strings and length-prefixed Vorbis streams.
$stage = Join-Path $work 'reviewed.bank'
$writer = [IO.BinaryWriter]::new([IO.File]::Create($stage))
try {
    $writer.Write([int]$clips.Count)
    foreach ($name in $clips.Keys) {
        $file = Join-Path $work "$name.ogg"
        Invoke-Encoder -i $clips[$name] -map_metadata -1 '-c:a' libvorbis '-q:a' 6 -fflags +bitexact $file
        $key = [Text.Encoding]::UTF8.GetBytes($name)
        $bytes = [IO.File]::ReadAllBytes($file)
        $writer.Write($key.Length)
        $writer.Write($key)
        $writer.Write($bytes.Length)
        $writer.Write($bytes)
    }
} finally { $writer.Dispose() }
Copy-Item -LiteralPath $stage -Destination "$dir\reviewed.bank" -Force
Write-Host "Prepared $($clips.Count) game sounds."

# Auditions use the encoded game assets. Fade in the nearby source after
# four seconds to separate the background from what a pilot hears close up.
$samples = Join-Path $review 'game'
New-Item -ItemType Directory -Force -Path $samples | Out-Null
if ($Capture) { Copy-Item -LiteralPath $Capture -Destination "$samples\flight-test.wav" -Force }
foreach ($pair in @(
    @('overcharge','flats','factory'), @('vertigo','cliffs','bells'),
    @('freefall','forest','mill'), @('velocity','rail','pass'),
    @('rift','river','arch'), @('reactor','power','reactor'),
    @('undertow','coast','squall'), @('avalanche','snow','ice'),
    @('orbit','interior','airlock'), @('neon','rain','street')
)) {
    $arena,$bed,$detail = $pair
    $graph = '[0:a]volume=0.175[a];[1:a]afade=t=in:st=4:d=3,volume=0.175[b];' +
        '[a][b]amix=inputs=2:normalize=0:duration=shortest,afade=t=out:st=16:d=1[out]'
    Invoke-Encoder -i "$work\$bed.ogg" -i "$work\$detail.ogg" -filter_complex $graph -map '[out]' -t 17 "$samples\$arena.wav"
}
Invoke-Encoder -i "$dir\flight.ogg" -af 'volume=0.4' "$samples\music.wav"
foreach ($name in 'Shotgun','Sniper','Revolver','landing','invalid','boost') {
    Invoke-Encoder -i "$work\$name.ogg" -af 'volume=0.8' "$samples\$name.wav"
}
Invoke-Encoder -i "$work\fire.ogg" -af 'volume=0.544' "$samples\fire.wav"
Invoke-Encoder -i "$work\explosion.ogg" -af 'volume=0.432' "$samples\explosion.wav"
$graph = '[0:a]apad=whole_dur=0.21[a];[1:a]apad=whole_dur=0.21[b];' +
    '[a][b][2:a]concat=n=3:v=0:a=1,volume=0.128[out]'
Invoke-Encoder -i "$work\sole-a.ogg" -i "$work\sole-b.ogg" -i "$work\sole-c.ogg" -filter_complex $graph -map '[out]' "$samples\sole.wav"
& "$root\v2\tooling\sonniss\build.ps1"
