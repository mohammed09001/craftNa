function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ProjectBench.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "    const QString lastBefore = app.project().value(`"lastAutosaveAt`").toString();`n" "    if (!waitFor([&] { return app.project().value(`"dirty`").toBool(); }, 60 * 1000)) return finish(false, QStringLiteral(`"the edit did not make the project dirty`"));`n    const QString lastBefore = app.project().value(`"lastAutosaveAt`").toString();`n"
$t = Rep $t "    app.autosaveNow();`n" "    app.autosaveNow();`n    if (!app.project().value(`"dirty`").toBool()) return finish(false, QStringLiteral(`"autosaveNow did nothing`"));`n"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
