. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\subset.log'
cmake --build --preset windows-debug 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
ctest --preset windows-debug -R "tst_variant_list_model|tst_app_workflow|app_smoke|tst_long_paths" 2>&1 | Out-File $log -Append -Encoding utf8
"DONE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
