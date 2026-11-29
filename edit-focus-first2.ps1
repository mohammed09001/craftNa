$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "    if (auto* expand = find(QStringLiteral(`"expandAll`"))) click(expand);`n    settle(200);`n`n    // 0."
if (-not $t.Contains($old)) { throw 'anchor' }
$new = "    // Unfold every section without clicking anything (a click would put the focus somewhere before the first Tab is measured).`n    for (QQuickItem* section : window_->findChildren<QQuickItem*>(QRegularExpression(QStringLiteral(`"^section:`")))) section->setProperty(`"collapsed`", false);`n    settle(200);`n`n    // 0."
$t = $t.Replace($old, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
