function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$a = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
Edit "$a\AppController.h" { param($t)
  $t = Rep $t "  Q_PROPERTY(bool moldGlass READ moldGlass WRITE setMoldGlass NOTIFY viewOptionsChanged)" "  Q_PROPERTY(bool moldGlass READ moldGlass WRITE setMoldGlass NOTIFY viewOptionsChanged)`n  /// Shadows from the key light (the reference's soft shadow map). A session option, not saved with the project. `shadowsAvailable` is false for a part`n  /// too large to draw twice (kShadowTriangleLimit): the option then has no effect.`n  Q_PROPERTY(bool shadows READ shadows WRITE setShadows NOTIFY viewOptionsChanged)`n  Q_PROPERTY(bool shadowsAvailable READ shadowsAvailable NOTIFY modelChanged)"
  $t = Rep $t "  bool moldGlass() const { return moldGlass_; }" "  bool moldGlass() const { return moldGlass_; }`n  bool shadows() const { return shadows_; }`n  void setShadows(bool value);`n  bool shadowsAvailable() const;`n  /// Above this many triangles the shadow pass (which draws the part a second time) is not used: at 10.7M triangles the orbit is already 18 fps.`n  static constexpr std::size_t kShadowTriangleLimit = 1'000'000;"
  $t = Rep $t "  bool moldGlass_ = false;" "  bool moldGlass_ = false;`n  bool shadows_ = true;"
  $t
}
Edit "$a\AppController.cpp" { param($t)
  Rep $t "void AppController::setMoldGlass(bool v) { if (v != moldGlass_) { moldGlass_ = v; emit viewOptionsChanged(); } }" "void AppController::setMoldGlass(bool v) { if (v != moldGlass_) { moldGlass_ = v; emit viewOptionsChanged(); } }`nvoid AppController::setShadows(bool v) { if (v != shadows_) { shadows_ = v; emit viewOptionsChanged(); } }`nbool AppController::shadowsAvailable() const { return model_ && model_->groundedSoup && model_->groundedSoup->triangleCount() <= kShadowTriangleLimit; }"
}
Edit "$a\ui\Main.qml" { param($t)
  Rep $t "            MenuItem { text: qsTr(`"Edges`"); checkable: true; checked: app.showEdges; onToggled: app.showEdges = checked }" "            MenuItem { text: qsTr(`"Edges`"); checkable: true; checked: app.showEdges; onToggled: app.showEdges = checked }`n            MenuItem {`n                objectName: `"shadowsMenuItem`"`n                text: app.shadowsAvailable || !app.modelInfo.hasModel ? qsTr(`"Shadows`") : qsTr(`"Shadows (off: part over 1M triangles)`")`n                checkable: true; checked: app.shadows; enabled: app.shadowsAvailable || !app.modelInfo.hasModel`n                onToggled: app.shadows = checked`n            }"
}
Edit "$a\ui\ViewportView.qml" { param($t)
  $t = Rep $t "                ambientColor: index === 0 ? root.look.ambientColor : `"black`"" "                ambientColor: index === 0 ? root.look.ambientColor : `"black`"`n                // The key light (the first) casts the shadows, as the reference's does: a soft shadow map, its frustum fitted to what casts.`n                castsShadow: index === 0 && root.shadowsOn`n                shadowMapQuality: Light.ShadowMapQualityVeryHigh`n                softShadowQuality: Light.PCF8`n                shadowFactor: 100`n                shadowBias: root.shadowBias"
  # every Model except the scene rows' surface models neither casts nor receives a shadow
  $lines = $t -split "`n"; $out = New-Object System.Collections.Generic.List[string]
  for ($i = 0; $i -lt $lines.Length; $i++) {
    $out.Add($lines[$i])
    if ($lines[$i] -match '^(\s*)Model \{\s*$') {
      $indent = $Matches[1] + '    '
      $ahead = ($lines[($i + 1)..([Math]::Min($i + 3, $lines.Length - 1))] -join "`n")
      if ($ahead -notmatch 'geometry: itemGeometry') { $out.Add($indent + 'castsShadows: false; receivesShadows: false') }
    }
  }
  $t = $out -join "`n"
  $t = Rep $t "                Model {`n                    geometry: itemGeometry`n                    pickable: false`n" "                Model {`n                    geometry: itemGeometry`n                    pickable: false`n                    // The reference's mold bodies cast and receive only while opaque (moldBodyMesh3d.ts).`n                    castsShadows: itemKind !== `"mold-body`" || (!app.moldGlass && !app.sprueGlass && app.moldOpacity >= 1 && !itemGhost)`n                    receivesShadows: castsShadows`n"
  $t
}
'ok'
