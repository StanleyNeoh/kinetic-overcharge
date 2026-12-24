# The review builder supplies the private file catalog and the ignored preview directory.
param([object[]] $Catalog, [string] $Directory)
$ErrorActionPreference = 'Stop'
if (!('SonnissPreview' -as [type])) {
    Add-Type -Path (Join-Path $PSScriptRoot 'SonnissPreview.cs')
}
$null = New-Item -ItemType Directory -Path $Directory -Force

function Find-Recording([string] $Key) {
    $found = @($Catalog | Where-Object { $_.file.Contains($Key) })
    if ($found.Count -ne 1) { throw "Expected a single recording matching $Key" }
    return $found[0]
}

# Times in seconds, level relative to the layer peak, filter cutoffs in Hz, decay per second.
function Add-Layer([string] $Key, $Start, $End, $Speed, $Level, $Offset=0, $FadeIn=0.002,
                   $FadeOut=0.024, $HighPass=65, $LowPass=16000, $Decay=0) {
    $clip = Find-Recording $Key
    $mix.Layer(([uri]$clip.url).LocalPath, $Start, $End, $Speed, $Level, $Offset, $FadeIn,
               $FadeOut, $HighPass, $LowPass, $Decay)
    "$($clip.folder)/$($clip.file)"
}

function New-Proposal($Id, $ForClip, $Title, $Note, $Db, [scriptblock] $Layers) {
    $original = Find-Recording $ForClip
    $mix = [SonnissPreview]::new()
    $sources = @(& $Layers | Select-Object -Unique)
    $mix.Save((Join-Path $Directory "$Id.wav"), $Db)
    [pscustomobject]@{
        file = "$Id.wav"
        title = $Title.Replace('|', [char]183)
        note = $Note
        replaces = "$($original.folder)/$($original.file)"
        sources = $sources
    }
}

$proposals = @(
    New-Proposal 'breath-release' 'Adult Warrior Breaths' 'Warrior breath | Controlled release' `
        'One exhale from the running take, isolated before the next inhale. Try this on a brief effort.' -20 {
        Add-Layer 'Panting Male' 6.80 7.27 1.1 1 0 0.014 0.08 135 10300
    }
    New-Proposal 'breath-recover' 'Adult Warrior Breaths' 'Warrior breath | Recovery' `
        'A quieter, airy breath in after exertion. It uses the gap between two louder pants.' -21 {
        Add-Layer 'Panting Male' 4.57 5.04 0.965 1 0 0.033 0.09 200 8900
    }
    New-Proposal 'rogue-slash' 'Aggressive Yell' 'Rogue | Dash slash' `
        'The approved attack yell starts just before the blade. Reserve the voice for a committed Dash slash so normal swings stay quiet.' -17 {
        Add-Layer 'Active Yell' 0.012 0.4 1 0.72 0 0.003 0.048 100 13500
        Add-Layer 'Swift Melee' 0 0.87 1.05 1 0.103 0.002 0.19 110 14000
    }
    New-Proposal 'coin-flick' 'Foley Coin Flip Single' 'Coin toss | Thumb flick' `
        'A brief coin tap and a metal ring, with a series of quieter ticks to suggest the coin spinning.' -19 {
        Add-Layer 'CoinTapScratch' 0.032 0.14 1.55 0.24
        Add-Layer 'Metal Old File' 0.122 0.4 0.96 1 0.022 0.001 0.066 1500 12100 3
        Add-Layer 'Ting Coins' 0.1 0.82 1.71 0.36 0.038 0.015 0.15 2050 8900
        Add-Layer 'Antique Blowtorch' 0.301 0.37 1.07 0.25 0.107
        Add-Layer 'Antique Blowtorch' 0.301 0.37 1.08 0.16 0.174
        Add-Layer 'Antique Blowtorch' 0.301 0.37 1.09 0.105 0.231
        Add-Layer 'Antique Blowtorch' 0.301 0.37 1.1 0.058 0.279
    }
    New-Proposal 'coin-chime' 'Foley Coin Flip Single' 'Coin toss | Bright chime' `
        'A card flick gives the throw a quick release. A pitched coin chime carries farther in combat.' -19.5 {
        Add-Layer 'Cards Dry Show Flip' 0 0.118 1.36 0.31 0 0.002 0.02 700 11900
        Add-Layer 'Ting Coins' 0.08 0.77 1.31 1 0.028 0.003 0.09 720 11500
        Add-Layer 'Antique Blowtorch' 0.295 0.465 1.16 0.29 0.069
    }
    New-Proposal 'parry-slide' 'Metallic Body Impact' 'Parry | Blade glance' `
        'A brief scrape slides across a small metal click. The short tail leaves room for the next swing.' -19 {
        Add-Layer 'Concrete_MetalPipe02' 0.025 0.369 1.21 0.58 0 0.005 0.055 1350 9500
        Add-Layer 'Antique Blowtorch' 0.202 0.49 0.78 0.76 0.036 0.002 0.055 1300 8900 3
        Add-Layer 'Metal Old File' 0.122 0.28 0.7 0.4 0.026 0.003 0.06 2000 8600
    }
    New-Proposal 'parry-ring' 'Metallic Body Impact' 'Parry | Light deflection' `
        'A narrow metallic ping with a wisp of air. The low impact and long clang are gone.' -19.5 {
        Add-Layer 'Woosh Sweep Slide' 0.005 0.34 1.52 0.2 0 0.003 0.08 950 8800
        Add-Layer 'Metal Old File' 0.122 0.4 0.65 1 0.038 0.002 0.075 1300 10200 5
        Add-Layer 'Metal Old File' 0.13 0.28 0.82 0.27 0.082 0.002 0.07 2200 9200 5
    }
    New-Proposal 'radar-pulse' 'ArcPowerUp' 'Beacon online | Sonar pulse' `
        'One rounded pulse followed by two quieter returns. The source is a slowed electronic beep.' -23 {
        Add-Layer 'Thermometer_Beep11' 0.007 0.164 0.223 1 0 0.006 0.245 130 3500 7
        Add-Layer 'Thermometer_Beep11' 0.007 0.12 0.223 0.425 0.31 0.014 0.21 120 3200 8
        Add-Layer 'Thermometer_Beep11' 0.007 0.109 0.223 0.18 0.62 0.01 0.223 180 2600 9
        Add-Layer 'Xylophone Ringtone' 0.994 1.31 0.67 0.19 0 0.003 0.125 330 3000 8
    }
    New-Proposal 'radar-scan' 'ArcPowerUp' 'Beacon online | Sweep' `
        'An air sweep opens into a low scan tone. Try this if you want to hear the sensor unfold.' -22.5 {
        Add-Layer 'Woosh Sweep Slide' 0 0.443 1.15 0.36 0 0.012 0.089 650 5300
        Add-Layer 'Syncing, Calibrate' 0.19 0.49 0.292 1 0.083 0.008 0.55 200 1750 7
        Add-Layer 'Syncing, Calibrate' 0.19 0.34 0.292 0.33 0.397 0.014 0.25 200 1750 8
    }
    New-Proposal 'radar-double' 'Impact Electric Tonal' 'Beacon hit | Double return' `
        'Two quick pings rise in pitch to distinguish a registered hit from the slower startup pulse.' -23 {
        Add-Layer 'Thermometer_Beep11' 0.012 0.059 0.278 1 0 0.003 0.075 200 4000 16
        Add-Layer 'Thermometer_Beep11' 0.012 0.122 0.372 0.91 0.143 0.003 0.156 200 4000 14
        Add-Layer 'Thermometer_Beep11' 0.012 0.063 0.372 0.285 0.319 0.004 0.085 200 3000 15
        Add-Layer 'Interface Percussion Snap' 0.015 0.113 1.3 0.36
    }
    New-Proposal 'radar-contact' 'Impact Electric Tonal' 'Beacon hit | Single contact' `
        'A short mallet note and a lowered quadcopter beep land together for a less insistent radar blip.' -22 {
        Add-Layer 'Xylophone Ringtone' 0.995 1.58 0.9 1 0 0.001 0.2 410 7000 6
        Add-Layer 'Syncing, Calibrate' 0.185 0.293 0.413 0.5 0.005 0.003 0.136 200 2500 13
        Add-Layer 'Syncing, Calibrate' 0.185 0.26 0.413 0.19 0.123 0.008 0.123 200 2500 16
    }
    New-Proposal 'rocket-burst' 'Explosion Small Blast' 'Rocket impact | Close blast' `
        'A slowed firework provides the crack, a trailer boom adds weight and a fire rush fills the decay.' -13.5 {
        Add-Layer 'powerful explosions_multiples' 2.577 4.102 0.63 1.06 0 0.002 0.41 55 15500 1.4
        Add-Layer 'Booms_Vol2_075' 0.232 2.06 1.43 0.87 0.024 0.003 0.61 25 5400
        Add-Layer 'Whoosh Fire Deep' 0.482 2.13 1.3 0.78 0.024 0.026 0.49 90 11400 1.8
        Add-Layer 'SBfa_Fireworks 001' 1.772 2.663 0.73 0.64 0.023 0.001 0.42 240 11000 1.45
    }
    New-Proposal 'rocket-roll' 'Explosion Small Blast' 'Rocket impact | Rolling explosion' `
        'A burst of nearby fireworks over a lower boom and a short thunder tail. The extra echoes give it more scale.' -13 {
        Add-Layer 'powerful explosions_multiples' 18.238 19.82 0.77 1 0 0.002 0.63 60 12200 1.3
        Add-Layer 'Booms_Vol2_214' 0.24 2.81 1.37 0.82 0.02 0.002 1.32 27 4900 1.6
        Add-Layer 'Texas Rain Thunder' 3.27 5.95 1.31 0.83 0.018 0.027 0.93 52 9000 0.95
        Add-Layer 'Whoosh Fire Deep' 0.568 1.73 0.94 0.42 0.022 0.04 0.54 210 8100 1.65
    }
    New-Proposal 'breath' 'Adult Warrior Breaths' 'Warrior breath | Quick intake' `
        'A short human gasp from the police officer set. Try it on sudden exertion or a hard recovery.' -17.5 {
        Add-Layer 'Police Officer Gasp' 0 0.356 0.97 1 0 0.003 0.055 100 14800
    }
    New-Proposal 'exhale' 'Schoolgirl Fight Exhale' 'Quick exhale | Operator' `
        'A low, forceful exhale from the humanoid effects set. It has a rough edge that suits Operator''s heavier movements.' -18 {
        Add-Layer 'Humanoid Creature Exhale' 0 0.42 1.12 1 0 0.005 0.065 132 8600
    }
    New-Proposal 'effort' 'Aggressive Yell' 'Warrior yell | Hacker' `
        'Hacker hurt reaction. Use the opening grunt when Hacker takes damage and leave the attack to Rogue.' -17.5 {
        Add-Layer 'British Detective Pain' 0.002 0.49 0.98 1 0 0.003 0.076 110 14900
    }
    New-Proposal 'boxer' 'Boxer Level Up' 'Boxer | Body hit' `
        'A close body punch takes the place of the sustained shout. Keep the effort in the contact itself.' -16 {
        Add-Layer '4 x Punch, Body' 0.148 0.495 1.01 1 0 0.003 0.042 57 14500
        Add-Layer 'Flip Cloth Canvas' 0.032 0.36 1.3 0.27 0 0.01 0.08 450 11000
    }
    New-Proposal 'melee-air' 'Ai yah' 'Melee strike | Sleeve snap' `
        'A fast cloth movement and a short air rush keep repeated melee attacks quieter. Use on the swing, even on a miss.' -17.5 {
        Add-Layer 'Flip Cloth Canvas' 0.026 0.495 1.16 1 0 0.009 0.06 170 11500
        Add-Layer 'Wind, Rush, Whoosh' 0.019 0.304 1.21 0.48 0.012 0.01 0.09 325 11300
    }
    New-Proposal 'melee-hit' 'Ai yah' 'Melee strike | Contact' `
        'A short punch with a little extra snap on top. Reserve this version for a confirmed hit.' -16 {
        Add-Layer '4 x Punch, Body' 2.154 2.551 1.06 1 0 0.002 0.063 68 13000
        Add-Layer 'Combat Punch Impact' 0.016 0.285 1.15 0.28 0.02 0.003 0.123 750 11700
    }
)
$proposals | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $Directory 'index.json') -Encoding UTF8
