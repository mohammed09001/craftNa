. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\roles.log'
cmake --build --preset windows-debug 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
foreach ($t in 'tst_viewport_look','tst_viewport') {
  & "D:\CraftNative\build\windows-debug\$t.exe" -o "D:\CraftNative\logs\roles-$t.txt,txt" | Out-Null
  "$t exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
}
& D:\CraftNative\build\windows-debug\tst_app_workflow.exe moldBodiesCarryTheirRoleColoursAndThePartDoesNot theGlassAppearanceIsAViewOptionThatStartsOff -o 'D:\CraftNative\logs\roles-app.txt,txt' | Out-Null
"app exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
