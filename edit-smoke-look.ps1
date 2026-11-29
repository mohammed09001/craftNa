$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$t = Rep $t '  parser.addOption({"theme", "Start with this theme, dark or light (smoke test).", "name"});' "  parser.addOption({`"theme`", `"Start with this theme, dark or light (smoke test).`", `"name`"});`n  parser.addOption({`"glass`", `"Draw the mold with the glass appearance (smoke test).`"});`n  parser.addOption({`"mold-opacity`", `"Mold opacity, 0.05 to 1 (smoke test).`", `"value`"});"
$t = Rep $t '  if (parser.isSet("theme")) controller.setTheme(parser.value("theme"));' "  if (parser.isSet(`"theme`")) controller.setTheme(parser.value(`"theme`"));`n  if (parser.isSet(`"glass`")) controller.setMoldGlass(true);`n  if (parser.isSet(`"mold-opacity`")) controller.setMoldOpacity(parser.value(`"mold-opacity`").toDouble());"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
