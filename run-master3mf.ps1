. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\master3mf.log'
ctest --preset windows-debug -R "tst_master_export|tst_app_workflow|tst_threemf" 2>&1 | Out-File $log -Encoding utf8
"CTEST exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
