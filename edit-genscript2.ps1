$p = 'D:\CraftNative\worktrees\native-desktop-migration\scripts\native\generate-reference-fixtures.ps1'
$raw = [IO.File]::ReadAllText($p)
$crlf = $raw.Contains("`r`n")
$t = $raw.Replace("`r`n", "`n")
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$t = Rep $t "'segmentation', 'orientation')][string]`$Only" "'segmentation', 'segmentationsource', 'orientation')][string]`$Only"
$t = Rep $t "if (`$Only -in 'all', 'orientation') {`n  Copy-Item" "if (`$Only -in 'all', 'segmentationsource') {`n  Copy-Item (Join-Path `$referenceDir 'craftSegmentationSourceReference.test.ts') `$stage -Force`n}`nif (`$Only -in 'all', 'orientation') {`n  Copy-Item"
$t = Rep $t "`$env:CRAFT_RULER_OUTPUT = Join-Path" "`$env:CRAFT_SEGMENTATION_SOURCE_OUTPUT = Join-Path `$repoRoot 'native\tests\fixtures\reference\segmentation-source-reference.json'`n`$env:CRAFT_RULER_OUTPUT = Join-Path"
$t = Rep $t "'ruler', 'segmentation', 'orientation') { `$samplePython = `$null }" "'ruler', 'segmentation', 'segmentationsource', 'orientation') { `$samplePython = `$null }"
$t = Rep $t "  Remove-Item Env:\CRAFT_RULER_OUTPUT -ErrorAction SilentlyContinue" "  Remove-Item Env:\CRAFT_SEGMENTATION_SOURCE_OUTPUT -ErrorAction SilentlyContinue`n  Remove-Item Env:\CRAFT_RULER_OUTPUT -ErrorAction SilentlyContinue"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
"edited, crlf=$crlf"
