$log = 'D:\CraftNative\logs\package.log'
"START $(Get-Date -Format s)" | Out-File $log -Encoding utf8
$repo = 'D:\CraftNative\worktrees\native-desktop-migration'
$head = (& git -C $repo rev-parse --short HEAD)
"HEAD $head" | Out-File $log -Append -Encoding utf8
try {
  & powershell -NoProfile -ExecutionPolicy Bypass -File "$repo\scripts\native\build-package.ps1" 2>&1 | Out-File $log -Append -Encoding utf8
  "BUILD-PACKAGE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
} catch { "BUILD-PACKAGE threw: $_" | Out-File $log -Append -Encoding utf8 }
