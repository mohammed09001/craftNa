. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\debug-full4.log'
ctest --preset windows-debug 2>&1 | Out-File $log -Encoding utf8
"CTEST DONE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
