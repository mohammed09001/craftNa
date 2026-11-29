function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t '  parser.addOption({"glass",' "  parser.addOption({`"font-scale`", `"Scale the application font by this factor, as Windows' Text size setting does (development builds; the UI tour and the smoke tests).`", `"factor`"});`n  parser.addOption({`"glass`","
$t = Rep $t '  if (parser.isSet("glass")) controller.setMoldGlass(true);' "  if (parser.isSet(`"glass`")) controller.setMoldGlass(true);`n  if (parser.isSet(`"font-scale`")) {   // a larger system text size without a larger display scale`n    const double factor = parser.value(`"font-scale`").toDouble();`n    if (factor > 0.25 && factor < 8) {`n      QFont font = QGuiApplication::font();`n      if (font.pointSizeF() > 0) font.setPointSizeF(font.pointSizeF() * factor); else font.setPixelSize(static_cast<int>(font.pixelSize() * factor));`n      QGuiApplication::setFont(font);`n    }`n  }"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
