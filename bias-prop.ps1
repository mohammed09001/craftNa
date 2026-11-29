function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$a = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
Edit "$a\AppController.h" { param($t)
  $t = Rep $t "  Q_PROPERTY(bool shadowsAvailable READ shadowsAvailable NOTIFY modelChanged)" "  Q_PROPERTY(bool shadowsAvailable READ shadowsAvailable NOTIFY modelChanged)`n  Q_PROPERTY(double shadowBias READ shadowBias WRITE setShadowBias NOTIFY viewOptionsChanged)   // Qt's depth bias; tuned, only the smoke tests change it`n  Q_PROPERTY(int shadowSoftness READ shadowSoftness WRITE setShadowSoftness NOTIFY viewOptionsChanged)   // Light.SoftShadowQuality: 0 hard, 1 PCF4, 2 PCF8 ..."
  $t = Rep $t "  bool shadows() const { return shadows_; }" "  bool shadows() const { return shadows_; }`n  double shadowBias() const { return shadowBias_; }`n  void setShadowBias(double v) { if (v != shadowBias_) { shadowBias_ = v; emit viewOptionsChanged(); } }`n  int shadowSoftness() const { return shadowSoftness_; }`n  void setShadowSoftness(int v) { if (v != shadowSoftness_) { shadowSoftness_ = v; emit viewOptionsChanged(); } }"
  Rep $t "  bool shadows_ = true;" "  bool shadows_ = true;`n  double shadowBias_ = 0.02;`n  int shadowSoftness_ = 2;"
}
Edit "$a\ui\ViewportView.qml" { param($t)
  $t = Rep $t "    property real shadowBias: 0.5  " "    property real shadowBias: app.shadowBias  "
  Rep $t "softShadowQuality: Light.Hard" "softShadowQuality: root.shadowSoftness"
}
Edit "$a\main.cpp" { param($t)
  $t = Rep $t '  parser.addOption({"no-shadows", "Turn the shadows off (smoke test)."});' "  parser.addOption({`"no-shadows`", `"Turn the shadows off (smoke test).`"});`n  parser.addOption({`"shadow-bias`", `"Set the shadow depth bias (smoke test).`", `"value`"});`n  parser.addOption({`"shadow-softness`", `"Set the shadow softness, 0 hard to 5 (smoke test).`", `"n`"});"
  Rep $t '  if (parser.isSet("no-shadows")) controller.setShadows(false);' "  if (parser.isSet(`"no-shadows`")) controller.setShadows(false);`n  if (parser.isSet(`"shadow-bias`")) controller.setShadowBias(parser.value(`"shadow-bias`").toDouble());`n  if (parser.isSet(`"shadow-softness`")) controller.setShadowSoftness(parser.value(`"shadow-softness`").toInt());"
}
'ok'
