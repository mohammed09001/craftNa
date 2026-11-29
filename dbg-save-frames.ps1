function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "      if (best < 12) return fail(" "      if (best < 12 && !summary_.isEmpty()) { hovered.save(summary_ + QStringLiteral(`".hover.png`")); idle.save(summary_ + QStringLiteral(`".idle.png`")); }`n      if (best < 12) return fail("
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
