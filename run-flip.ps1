. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\flip-events.log'
cmake --preset windows-release 2>&1 | Out-File $log -Encoding utf8
cmake --build --preset windows-release 2>&1 | Select-String -Pattern 'error|FAILED|warning C' | Out-File $log -Append -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
ctest --preset windows-release -R "app_smoke"  2>&1 | Out-File $log -Append -Encoding utf8
"DONE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
