param([string]$Tag = 'orbit1', [string]$Models = 'sphere_640k,sphere_2_6m,sphere_5_2m,sphere_10_7m', [string]$Modes = 'vsync,novsync', [int]$Frames = 300)
. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$out = "D:\CraftNative\logs\$Tag"; New-Item -ItemType Directory -Force $out | Out-Null
foreach ($m in $Models -split ',') {
  foreach ($mode in $Modes -split ',') {
    $json = "$out\$m-$mode.json"; Remove-Item $json -ErrorAction SilentlyContinue
    $args = @('--viewport-bench', $json, '--import', "D:\CraftNative\build\large-stl\$m.stl", '--viewport-size', '960x640', '--bench-frames', $Frames, '--bench-hold-ms', '12000', '--bench-label', "$m-$mode")
    if ($mode -eq 'novsync') { $args += '--bench-no-vsync' }
    $p = Start-Process D:\CraftNative\build\windows-release\Craft.exe -ArgumentList $args -PassThru -WindowStyle Normal
    $t = 0; while (-not (Test-Path $json) -and -not $p.HasExited -and $t -lt 600) { Start-Sleep 2; $t += 2 }
    if (Test-Path $json) {
      Start-Sleep 3   # inside the hold: the process is still alive, sample its memory and the GPU memory Windows attributes to it
      if (-not $p.HasExited) { & D:\CraftNative\worktrees\native-desktop-migration\scripts\native\viewport\process-memory.ps1 -RootPid $p.Id | Out-File "$out\$m-$mode.mem.json" -Encoding utf8 }
    }
    if (-not $p.HasExited) { $p.WaitForExit(30000) | Out-Null }
    if (-not $p.HasExited) { $p.Kill() }
    "done $m $mode exit=$($p.ExitCode) json=$(Test-Path $json)" | Out-File "$out\progress.txt" -Append -Encoding utf8
  }
}
"ALL DONE" | Out-File "$out\progress.txt" -Append -Encoding utf8
