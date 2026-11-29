. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\subset.log'
ctest --preset windows-debug -R "tst_variant_list_model|tst_app_workflow|app_smoke" 2>&1 | Out-File $log -Encoding utf8
"DONE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
