function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = 'D:\CraftNative\worktrees\native-desktop-migration\scripts\native\verify-python-pin.ps1'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "  `$env:GNUPGHOME = `$gnupg`n  & `$gpg --batch --quiet --import `$key 2>&1 | Out-Null`n  `$status = & `$gpg --batch --status-fd 1 --verify `$sig `$zip 2>&1 | Out-String`n" @'
  # Git's gpg is an MSYS program: it needs the home folder as /d/... and writes progress to stderr, which is not an error here.
  $msys = { param($path) '/' + $path.Substring(0, 1).ToLowerInvariant() + $path.Substring(2).Replace('\', '/') }
  $home = & $msys $gnupg
  $ErrorActionPreference = 'Continue'
  & $gpg --homedir $home --batch --quiet --import $key 2>&1 | Out-Null
  $status = & $gpg --homedir $home --batch --status-fd 1 --verify $sig $zip 2>&1 | Out-String
  $ErrorActionPreference = 'Stop'
'@
$t = Rep $t "  Remove-Item Env:GNUPGHOME -ErrorAction SilentlyContinue`n" ""
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
