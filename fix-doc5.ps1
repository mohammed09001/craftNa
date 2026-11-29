$p = 'D:\CraftNative\doc-edit5.ps1'
$t = [IO.File]::ReadAllText($p)
# turn the double-quoted long strings into literal single-quoted ones: protect intentional `n, then neutralise the rest
$lines = $t -split "`r?`n"
$out = foreach ($ln in $lines) {
  if ($ln -match '^\$d110 = "|^\$new = "- R-PlaneDrag-4|^\$row = "|^\$l = \$l\.TrimEnd\(\) \+ ') {
    $ln = $ln.Replace('`n', '<<NL>>')
    $ln = $ln.Replace('`', "'")
    $ln = $ln.Replace('<<NL>>', '`n')
  }
  $ln
}
[IO.File]::WriteAllText($p, ($out -join "`n"))
