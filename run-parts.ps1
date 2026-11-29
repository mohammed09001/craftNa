param([string]$Parts = 'gear_s,flower_s,cup_s,gear_m,flower_m,cup_m', [string]$Kinds = 'mold,master', [string]$Tag = 'run1')
. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$out = "D:\CraftNative\logs\parts-$Tag"; New-Item -ItemType Directory -Force $out | Out-Null
foreach ($kind in $Kinds -split ',') {
  foreach ($part in $Parts -split ',') {
    $json = "$out\$part-$kind.json"
    "start $part $kind $(Get-Date -Format T)" | Out-File "$out\progress.txt" -Append -Encoding utf8
    & D:\CraftNative\build\windows-release\Craft.exe --project-bench $json --bench-kind $kind --import "D:\CraftNative\build\parts\$part.stl" --bench-label "$part-$kind" 2>&1 | Out-Null
    "end   $part $kind $(Get-Date -Format T) exit=$LASTEXITCODE" | Out-File "$out\progress.txt" -Append -Encoding utf8
  }
}
"ALL DONE" | Out-File "$out\progress.txt" -Append -Encoding utf8
