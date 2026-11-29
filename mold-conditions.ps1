function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ProjectBench.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "      for (const QString quality : {QStringLiteral(`"high`"), QStringLiteral(`"standard`")}) {" "      // The conditions of R-Cavity-1: 1 mm cavity clearance and one split (the top face at its default position).`n      app.setCavityClearanceMm(1.0);`n      app.setCutFaceEnabled(QStringLiteral(`"top`"), true);`n      for (const QString quality : {QStringLiteral(`"high`"), QStringLiteral(`"standard`")}) {"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
