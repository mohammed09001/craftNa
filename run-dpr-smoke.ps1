. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\dpr-smoke.log'
"START" | Out-File $log -Encoding utf8
cmake --build --preset windows-release 2>&1 | Select-String -Pattern "error|FAILED" | Out-File $log -Append -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
foreach ($s in '1','1.5','2') {
  $env:QT_SCALE_FACTOR = $s
  "== QT_SCALE_FACTOR=$s" | Out-File $log -Append -Encoding utf8
  ctest --preset windows-release -R "app_smoke_plane_drag" 2>&1 | Select-String -Pattern 'Test +#|tests passed|tests failed|Failed|\*\*\*' | Out-File $log -Append -Encoding utf8
}
Remove-Item Env:\QT_SCALE_FACTOR -ErrorAction SilentlyContinue
"ALL DONE" | Out-File $log -Append -Encoding utf8
