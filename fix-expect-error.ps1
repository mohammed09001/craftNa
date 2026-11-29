function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "                     [this](const QString& title, const QString& message, const QString& code) {`n                       fail(QStringLiteral(`"%1: %2 (%3)`").arg(title, message, code));`n                     });" "                     [this](const QString& title, const QString& message, const QString& code) {`n                       if (expectError_) return;   // a test that raises an error on purpose (the dialog's focus)`n                       fail(QStringLiteral(`"%1: %2 (%3)`").arg(title, message, code));`n                     });"
$t = Rep $t "      app_.importStlFile(QStringLiteral(`"C:/this/folder/does/not/exist.stl`"));   // an error: the dialog opens" "      expectError_ = true;`n      app_.importStlFile(QStringLiteral(`"C:/this/folder/does/not/exist.stl`"));   // an error: the dialog opens"
$t = Rep $t "  QStringList cutFaces_;" "  QStringList cutFaces_;`n  bool expectError_ = false;"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
