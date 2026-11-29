$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\AppControllerHistory.cpp'
$c = [IO.File]::ReadAllText($p)
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$c = Rep $c "  restoreSegmentationExtensions(entry.segmentationExtensions);`n  emit moldChanged();" "  emit moldChanged();"
$c = Rep $c "  spruePhase_ = QStringLiteral(`"idle`");`n`n  // Take down what is shown" "  spruePhase_ = QStringLiteral(`"idle`");`n  restoreSegmentationExtensions(entry.segmentationExtensions);   // before the scene is rebuilt below: what the snapshot shows wins`n`n  // Take down what is shown"
[IO.File]::WriteAllText($p, $c)
