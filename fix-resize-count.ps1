function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "    const QSize startSize = window_->size();`n" "    const QSize startSize = window_->size();`n    int resized = 0;`n"
$t = Rep $t "      if (window_->width() < size.width() - 60) continue;   // the screen cannot hold this size: not a failure of the application`n" "      if (window_->width() < size.width() - 60) continue;   // the screen cannot hold this size: not a failure of the application`n      ++resized;`n"
$t = Rep $t "    window_->resize(startSize);`n    renderNow();" "    window_->resize(startSize);`n    if (resized == 0) return fail(QStringLiteral(`"the window could not be resized to any of the test sizes`"));`n    renderNow();"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
