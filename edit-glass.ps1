$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

Edit "$root\AppController.h" { param($t)
  $t = Rep $t "  Q_PROPERTY(double moldOpacity READ moldOpacity WRITE setMoldOpacity NOTIFY viewOptionsChanged)" "  Q_PROPERTY(double moldOpacity READ moldOpacity WRITE setMoldOpacity NOTIFY viewOptionsChanged)`n  /// The glass mold appearance (the reference's MoldAppearanceToggle, mode `"glass`"): every mold body is drawn as translucent glass in the outer`n  /// mold's colour instead of in its role colours. Runtime only, like the reference's store (D-112).`n  Q_PROPERTY(bool moldGlass READ moldGlass WRITE setMoldGlass NOTIFY viewOptionsChanged)"
  $t = Rep $t "  double moldOpacity() const { return moldOpacity_; }" "  double moldOpacity() const { return moldOpacity_; }`n  bool moldGlass() const { return moldGlass_; }"
  $t = Rep $t "  double moldOpacity_ = 0.55;" "  double moldOpacity_ = 0.55;`n  bool moldGlass_ = false;"
  $t
}
Edit "$root\AppController.cpp" { param($t)
  $t = Rep $t "void AppController::setMoldOpacity(double v) {" "void AppController::setMoldGlass(bool v) { if (v != moldGlass_) { moldGlass_ = v; emit viewOptionsChanged(); } }`nvoid AppController::setMoldOpacity(double v) {"
  $t = Rep $t "          {`"metalness`", look.metalness},`n          {`"lights`", lights}," "          {`"metalness`", look.metalness},`n          {`"glass`", QVariantMap{{`"opacity`", look.glass.opacity}, {`"roughness`", look.glass.roughness}, {`"metalness`", look.glass.metalness}}},`n          {`"lights`", lights},"
  $t
}
Edit "$root\AppController.h" { param($t)
  Rep $t "  void setMoldOpacity(double v);" "  void setMoldOpacity(double v);`n  void setMoldGlass(bool v);"
}
Edit "$root\ui\ViewportView.qml" { param($t)
  $old = @'
                    materials: PrincipledMaterial {
                        // A selected part takes the highlight colour and a faint emissive glow, like the reference.
                        baseColor: itemSelected ? root.style.highlightColor : itemColor
                        emissiveFactor: itemSelected ? root.style.highlightEmissive : Qt.vector3d(0, 0, 0)
                        metalness: root.look.metalness
                        roughness: itemSelected ? Math.min(root.look.roughness, root.style.highlightRoughness) : root.look.roughness
                        cullMode: Material.NoCulling
                        // While the Sprue tool is active the mold bodies turn to glass (0.28) so the preview shows through.
                        // A stale Master Mold piece is a ghosted holdover: never more opaque than 0.2, whatever the appearance mode.
                        opacity: itemKind === "mold-body" ? Math.min(app.sprueGlass ? root.sprue.glassOpacity : app.moldOpacity, itemGhost ? root.look.staleMasterOpacity : 1.0) : 1.0
                        alphaMode: itemKind === "mold-body" && (app.sprueGlass || app.moldOpacity < 1 || itemGhost)
                                   ? PrincipledMaterial.Blend : PrincipledMaterial.Opaque
                    }
'@
  $new = @'
                    materials: PrincipledMaterial {
                        // The faces of a cavity, a registration key or a sprue funnel carry their role's colour in the vertices (D-112);
                        // the glass appearance draws every role as the outer mold's glass instead.
                        vertexColorsEnabled: itemRoleColors && !app.moldGlass
                        // A selected part takes the highlight colour and a faint emissive glow, like the reference.
                        baseColor: itemSelected ? root.style.highlightColor : itemColor
                        emissiveFactor: itemSelected ? root.style.highlightEmissive : Qt.vector3d(0, 0, 0)
                        metalness: itemKind === "mold-body" && app.moldGlass ? root.look.glass.metalness : root.look.metalness
                        roughness: itemSelected ? Math.min(root.look.roughness, root.style.highlightRoughness)
                                                : itemKind === "mold-body" && app.moldGlass ? root.look.glass.roughness : root.look.roughness
                        cullMode: Material.NoCulling
                        // While the Sprue tool is active the mold bodies turn to glass (0.28) so the preview shows through; the glass appearance
                        // is the same idea at the reference's 0.3. Otherwise the mold opacity slider decides.
                        // A stale Master Mold piece is a ghosted holdover: never more opaque than 0.2, whatever the appearance mode.
                        opacity: itemKind === "mold-body" ? Math.min(app.sprueGlass ? root.sprue.glassOpacity : app.moldGlass ? root.look.glass.opacity : app.moldOpacity, itemGhost ? root.look.staleMasterOpacity : 1.0) : 1.0
                        alphaMode: itemKind === "mold-body" && (app.sprueGlass || app.moldGlass || app.moldOpacity < 1 || itemGhost)
                                   ? PrincipledMaterial.Blend : PrincipledMaterial.Opaque
                    }
'@
  $t = Rep $t $old $new
  $t = Rep $t "                required property bool itemGhost`n" "                required property bool itemGhost`n                required property bool itemRoleColors`n"
  $t
}
Edit "$root\ui\Inspector.qml" { param($t)
  $old = @'
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: qsTr("Mold opacity") }
                    Slider { Layout.fillWidth: true; from: 0.1; to: 1; value: app.moldOpacity; onMoved: app.moldOpacity = value }
                }
'@
  $new = @'
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: qsTr("Mold opacity") }
                    Slider { Layout.fillWidth: true; from: 0.1; to: 1; value: app.moldOpacity; onMoved: app.moldOpacity = value }
                }
                // The reference's MoldAppearanceToggle: shown once the mold is complete.
                Button {
                    objectName: "moldGlassButton"
                    visible: app.moldPhase === "complete"
                    text: qsTr("Glass appearance")
                    checkable: true
                    checked: app.moldGlass
                    onClicked: app.moldGlass = !app.moldGlass
                    Accessible.name: app.moldGlass ? qsTr("Disable glass mold appearance") : qsTr("Enable glass mold appearance")
                    ToolTip.visible: hovered; ToolTip.text: Accessible.name
                }
'@
  Rep $t $old $new
}
"glass ok"
