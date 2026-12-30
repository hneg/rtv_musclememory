# Packs the mod into build\hneg_musclememory.vmz (a zip with a different extension).
# Arma analogy: this is the "pack the PBO" step.
#
#   .\build.ps1            -> build\hneg_musclememory.vmz
#   .\build.ps1 -Install   -> also copy it into the game's mods folder
#
# The game folder is read from the registry, so this works on any PC. Godot is not
# needed: the mod has only scripts, nothing to import.
#
# Comment lines in .gd files that mention Arma are dropped from the packed copy.

param([switch]$Install)

$ErrorActionPreference = "Stop"
$root   = $PSScriptRoot
$modDir = "hneg_musclememory"
$out    = Join-Path $root "build\$modDir.vmz"

# Relative paths with forward slashes (zip entries must use "/").
$files = @("mod.txt")
$files += Get-ChildItem (Join-Path $root $modDir) -Recurse -File |
	Where-Object { $_.Extension -ne ".md" } |
	ForEach-Object { $_.FullName.Substring($root.Length + 1).Replace('\', '/') }

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
New-Item -ItemType Directory -Force (Split-Path $out) | Out-Null
if (Test-Path $out) { Remove-Item $out -Confirm:$false }
$utf8 = New-Object System.Text.UTF8Encoding($false)
$zip = [System.IO.Compression.ZipFile]::Open($out, [System.IO.Compression.ZipArchiveMode]::Create)
try {
	foreach ($rel in $files) {
		$full = Join-Path $root $rel
		if ($rel.EndsWith(".gd")) {
			$lines = [System.IO.File]::ReadAllLines($full, $utf8) |
				Where-Object { $_ -notmatch '^\s*#.*\bArma\b' }
			$entry = $zip.CreateEntry($rel, [System.IO.Compression.CompressionLevel]::Optimal)
			$writer = New-Object System.IO.StreamWriter($entry.Open(), $utf8)
			try { $writer.Write(($lines -join "`n") + "`n") } finally { $writer.Dispose() }
		} else {
			[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
				$zip, $full, $rel, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
		}
		Write-Host "  + $rel"
	}
} finally {
	$zip.Dispose()
}
Write-Host "Built $out"

if ($Install) {
	# Ask Windows where Steam put the game (app id 1963610).
	$game = $null
	foreach ($key in "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 1963610",
			"HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 1963610") {
		if (Test-Path $key) { $game = (Get-ItemProperty $key).InstallLocation; break }
	}
	if (-not $game -or -not (Test-Path $game)) { throw "Road to Vostok install folder not found in the registry." }
	$mods = Join-Path $game "mods"
	New-Item -ItemType Directory -Force $mods | Out-Null
	Copy-Item $out $mods -Force
	Write-Host "Installed to $mods"
}
