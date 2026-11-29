$log = 'D:\CraftNative\logs\hidpi-tours.log'
"START $(Get-Date -Format s)" | Out-File $log -Encoding utf8
$tour = 'D:\CraftNative\worktrees\native-desktop-migration\scripts\native\ui\native-tour.ps1'
$configs = @(
  @{ name = 'baseline';        env = @{} },
  @{ name = 'scale-1.25';      env = @{ QT_SCALE_FACTOR = '1.25' } },
  @{ name = 'scale-1.5';       env = @{ QT_SCALE_FACTOR = '1.5' } },
  @{ name = 'scale-2';         env = @{ QT_SCALE_FACTOR = '2' } },
  @{ name = 'fontdpi-120';     env = @{ QT_FONT_DPI = '120' } },
  @{ name = 'fontdpi-144';     env = @{ QT_FONT_DPI = '144' } },
  @{ name = 'fontdpi-192';     env = @{ QT_FONT_DPI = '192' } }
)
foreach ($c in $configs) {
  foreach ($k in 'QT_SCALE_FACTOR','QT_FONT_DPI') { Remove-Item "Env:\$k" -ErrorAction SilentlyContinue }
  foreach ($k in $c.env.Keys) { Set-Item "Env:\$k" $c.env[$k] }
  "== $($c.name)" | Out-File $log -Append -Encoding utf8
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $tour 2>&1 | Out-String -Width 220
  $out | Out-File $log -Append -Encoding utf8
  "exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
}
foreach ($k in 'QT_SCALE_FACTOR','QT_FONT_DPI') { Remove-Item "Env:\$k" -ErrorAction SilentlyContinue }
"ALL DONE" | Out-File $log -Append -Encoding utf8
