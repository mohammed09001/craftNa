function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = 'D:\CraftNative\worktrees\native-desktop-migration\scripts\native\verify-installer.ps1'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t '$upgradeVersion = ($msiVersion -replace ''\.(\d+)$'', { ''.'' + ([int]$args[0].Groups[1].Value + 1) })' '$vp = $msiVersion.Split(''.''); $upgradeVersion = "$($vp[0]).$($vp[1]).$([int]$vp[2] + 1)"'
$t = Rep $t '    $before = @(Get-Process Craft -ErrorAction SilentlyContinue | ForEach-Object Id)' '    $existingIds = @(Get-Process Craft -ErrorAction SilentlyContinue | ForEach-Object Id)'
$t = Rep $t '$before -notcontains $_.Id -and' '$existingIds -notcontains $_.Id -and'
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
