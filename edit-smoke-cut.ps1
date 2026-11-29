$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$t = Rep $t "        if (mold_) app_.generateMold(); else afterMold();" "        for (const QString& face : cutFaces_) app_.setCutFaceEnabled(face, true);   // --cut-face: planes before the mold is generated`n        if (mold_) app_.generateMold(); else afterMold();"
$t = Rep $t "  void setSelectPart(bool value) { selectPart_ = value; }" "  void setSelectPart(bool value) { selectPart_ = value; }`n  void setCutFaces(const QStringList& faces) { cutFaces_ = faces; }"
$t = Rep $t "  QString importPath_, summary_, screenshot_;" "  QString importPath_, summary_, screenshot_;`n  QStringList cutFaces_;"
$t = Rep $t '  parser.addOption({"glass",' "  parser.addOption({`"cut-face`", `"Choose a Cut by Face plane before the mold is generated; repeatable (smoke test).`", `"face`"});`n  parser.addOption({`"glass`","
$t = Rep $t '    smoke->setSelectPart(parser.isSet("select-part"));' "    smoke->setSelectPart(parser.isSet(`"select-part`"));`n    smoke->setCutFaces(parser.values(`"cut-face`"));"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
