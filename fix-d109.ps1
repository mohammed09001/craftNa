$p = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration\DECISIONS.md'
$t = [IO.File]::ReadAllText($p)
$tab = [string][char]9; $ff = [string][char]12
$n = 0
foreach ($pair in @(@(($tab + 'hreeMf'), '`threeMf`'), @(($ff + 'ormatVersion'), '`formatVersion`'))) {
  if ($t.Contains($pair[0])) { $t = $t.Replace($pair[0], $pair[1]); $n++ }
}
[IO.File]::WriteAllText($p, $t)
"fixed $n"
