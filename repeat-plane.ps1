. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = $args[0]
"" | Out-File $log -Encoding utf8
$fail = 0
for ($i = 1; $i -le 25; $i++) {
  $o = ctest --preset windows-release -R app_smoke_plane_drag -V 2>&1 | Out-String
  $msg = ($o -split "`r?`n" | Where-Object { $_ -match 'CRAFT_SMOKE_(OK|FAIL)' } | Select-Object -First 1)
  if ($msg -notmatch 'SMOKE_OK') { $fail++ }
  "run $i : $msg" | Out-File $log -Append -Encoding utf8
}
"FAILURES $fail / 25" | Out-File $log -Append -Encoding utf8
