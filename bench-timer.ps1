function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ProjectBench.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "    QDir().mkpath(options.workDirectory);`n" "    app.setAutosaveIntervalMs(24 * 60 * 60 * 1000);  // only the autosave this run asks for: a timer's own would overlap the measurements`n    QDir().mkpath(options.workDirectory);`n"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
