. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\fontscale-tours.log'
"START" | Out-File $log -Encoding utf8
cmake --build --preset windows-release --target craft 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Append -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
$tour = 'D:\CraftNative\worktrees\native-desktop-migration\scripts\native\ui\native-tour.ps1'
foreach ($f in 1.0, 1.25, 1.5, 2.0) {
  "== font-scale $f" | Out-File $log -Append -Encoding utf8
  $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $tour -FontScale $f 2>&1 | Out-String -Width 250
  $o | Out-File $log -Append -Encoding utf8
  "exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
}
"ALL DONE" | Out-File $log -Append -Encoding utf8
