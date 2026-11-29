$p = 'D:\CraftNative\worktrees\native-desktop-migration\scripts\native\verify-install.ps1'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "  Check 'STL imported' (`$s.modelPhase -eq 'ready')"
if (-not $t.Contains($old)) { throw 'anchor' }
$new = @'
  # One version: what the executable carries (Explorer's Details tab, what an installer compares to decide an upgrade) is what the application
  # reports and writes into projects and exports. A mismatch would mean the version resource and the code drifted apart.
  $versionInfo = (Get-Item $exe).VersionInfo
  Check 'Craft.exe carries a product version' ($versionInfo.ProductVersion -match '^\d+\.\d+\.\d+$') "ProductVersion=$($versionInfo.ProductVersion)"
  Check 'Craft.exe file version equals its product version' ($versionInfo.FileVersion -eq $versionInfo.ProductVersion) "file=$($versionInfo.FileVersion) product=$($versionInfo.ProductVersion)"
  Check 'the application reports the version the executable carries' ($s.applicationVersion -eq $versionInfo.ProductVersion) "app=$($s.applicationVersion) exe=$($versionInfo.ProductVersion)"
'@
$t = $t.Replace($old, $new.TrimEnd() + "`n" + $old)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
"ok"
