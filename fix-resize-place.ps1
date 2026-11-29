$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$startMark = "    // The window is resized (down to its minimum, then up)"
$s = $t.IndexOf($startMark)
$endMark = "    window_->resize(startSize);`n    renderNow();`n#endif`n  }`n  void eraserEventsSequence()"
$e = $t.IndexOf($endMark)
if ($s -lt 0 -or $e -lt $s) { throw 'resize block markers' }
$block = $t.Substring($s, $e - $s) + "    window_->resize(startSize);`n"
$t = $t.Remove($s, $e - $s + "    window_->resize(startSize);`n".Length)   # leaves: renderNow(); #endif } void eraserEventsSequence()
# the focus body is back to its own ending; put the block at the end of planeDragEventsBody
$p = $t.IndexOf("  void planeDragEventsBody() {")
if ($p -lt 0) { throw 'planeDragEventsBody' }
$tail = "    renderNow();`n#endif`n  }`n"
$q = $t.IndexOf($tail, $p)
if ($q -lt 0) { throw 'tail of planeDragEventsBody' }
$t = $t.Insert($q, $block)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"placed"
