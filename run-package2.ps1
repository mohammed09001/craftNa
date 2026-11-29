$log = 'D:\CraftNative\logs\package2.log'
$repo = 'D:\CraftNative\worktrees\native-desktop-migration'
"START $(Get-Date -Format s)" | Out-File $log -Encoding utf8
$ErrorActionPreference = 'Continue'
& powershell -NoProfile -ExecutionPolicy Bypass -File "$repo\scripts\native\build-package.ps1" 2>&1 | Out-File $log -Append -Encoding utf8
"BUILD-PACKAGE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
& powershell -NoProfile -ExecutionPolicy Bypass -File "$repo\scripts\native\verify-install.ps1" -InstallDir 'D:\CraftNative\staging\Craft-install' 2>&1 | Out-File $log -Append -Encoding utf8
"VERIFY-LAYOUT exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
$zip = Get-ChildItem 'D:\CraftNative\build\windows-package\packages' -Filter 'Craft-*.zip' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
"ZIP $($zip.FullName) $($zip.Length) sha256=$((Get-FileHash $zip.FullName -Algorithm SHA256).Hash)" | Out-File $log -Append -Encoding utf8
$dest = 'D:\CraftNative\temp\zip-verify2'
if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
New-Item -ItemType Directory -Force $dest | Out-Null
Expand-Archive -Path $zip.FullName -DestinationPath $dest
$exe = Get-ChildItem $dest -Recurse -Filter Craft.exe | Select-Object -First 1
"EXE VERSIONINFO: file=$($exe.VersionInfo.FileVersion) product=$($exe.VersionInfo.ProductVersion) name=$($exe.VersionInfo.ProductName) desc=$($exe.VersionInfo.FileDescription)" | Out-File $log -Append -Encoding utf8
& powershell -NoProfile -ExecutionPolicy Bypass -File "$repo\scripts\native\verify-install.ps1" -InstallDir $exe.DirectoryName 2>&1 | Out-File $log -Append -Encoding utf8
"VERIFY-ZIP exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
Remove-Item $dest -Recurse -Force -ErrorAction SilentlyContinue
"ALL DONE" | Out-File $log -Append -Encoding utf8
