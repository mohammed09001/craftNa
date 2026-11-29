$p = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration\UPDATE_STRATEGY.md'
$t = [IO.File]::ReadAllText($p)
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$t = Rep $t '(R-Sign: unsigned binaries trigger SmartScreen)' '(unsigned binaries trigger SmartScreen: PACKAGING.md, open decision 3)'
$t = Rep $t 'Autosave protects the user''s unsaved work in any case (D-103, crash drill 26/26).' 'Autosave protects the user''s unsaved work in any case (P0-4: autosave and recovery, crash drill 26/26 real kills).'
$t = Rep $t 'Two copies running at once share the user''s autosave location, so the user should not run two at the same time.' 'Two copies running at once share the same user-data folder; running two versions at the same time has not been tested, so do not rely on it.'
[IO.File]::WriteAllText($p, $t)
"ok"
