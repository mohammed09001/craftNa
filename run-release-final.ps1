. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\release-final8.log'
cmake --build --preset windows-release 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
ctest --preset windows-release 2>&1 | Out-File $log -Append -Encoding utf8
"CTEST DONE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
$tour = & powershell -NoProfile -ExecutionPolicy Bypass -File D:\CraftNative\worktrees\native-desktop-migration\scripts\native\ui\native-tour.ps1 2>&1 | Out-String -Width 200
$tour | Out-File $log -Append -Encoding utf8
"TOUR DONE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8

