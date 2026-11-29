$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

Edit "$root\AppController.h" { param($t)
  $t = Rep $t "  Q_PROPERTY(QVariantList cutFaces READ cutFaces NOTIFY moldInputsChanged)" @'
  Q_PROPERTY(QVariantList cutFaces READ cutFaces NOTIFY moldInputsChanged)
  // The lists the Inspector's Repeaters run on, as models that keep their rows when a row's fields change, so that a control that changes
  // its own row (a check box, a slider, a field) keeps the keyboard focus and a mouse drag in progress (VariantListModel, R-UI-5). The
  // QVariantList properties stay for callers that read the whole list.
  Q_PROPERTY(QObject* cutFaceModel READ cutFaceModel CONSTANT)
  Q_PROPERTY(QObject* sprueModel READ sprueModel CONSTANT)
  Q_PROPERTY(QObject* extensionModel READ extensionModel CONSTANT)
  Q_PROPERTY(QObject* masterSetModel READ masterSetModel CONSTANT)
'@
  $t = Rep $t "  CutPlaneModel* cutPlaneSlabs() { return &cutPlaneSlabs_; }" "  CutPlaneModel* cutPlaneSlabs() { return &cutPlaneSlabs_; }`n  QObject* cutFaceModel() { return &cutFaceModel_; }`n  QObject* sprueModel() { return &sprueModel_; }`n  QObject* extensionModel() { return &extensionModel_; }`n  QObject* masterSetModel() { return &masterSetModel_; }"
  $t = Rep $t "  CutPlaneModel cutPlaneSlabs_;" "  CutPlaneModel cutPlaneSlabs_;`n  VariantListModel cutFaceModel_{QStringLiteral(`"face`")};`n  VariantListModel sprueModel_{QStringLiteral(`"operationId`")};`n  VariantListModel extensionModel_{QStringLiteral(`"axis`")};`n  VariantListModel masterSetModel_{QStringLiteral(`"id`"), {{QStringLiteral(`"pieces`"), QStringLiteral(`"key`")}}};"
  $t = Rep $t '#include "SceneModel.h"' "#include `"SceneModel.h`"`n#include `"VariantListModel.h`""
  $t
}
Edit "$root\AppController.cpp" { param($t)
  Rep $t "  // The Sprue tool's glass look and preview follow the tool and the mold.`n  // Cutting-plane slabs follow the faces, the mold, the tool and the part." @'
  // The list models follow the lists they mirror: the same signals the QVariantList properties notify with.
  connect(this, &AppController::moldInputsChanged, this, [this] { cutFaceModel_.setItems(cutFaces()); });
  connect(this, &AppController::spruesChanged, this, [this] { sprueModel_.setItems(sprues()); });
  connect(this, &AppController::segmentationChanged, this, [this] { extensionModel_.setItems(segmentation().value(QStringLiteral("extensions")).toList()); });
  connect(this, &AppController::masterMoldChanged, this, [this] { masterSetModel_.setItems(masterMold().value(QStringLiteral("sets")).toList()); });
  cutFaceModel_.setItems(cutFaces());

  // The Sprue tool's glass look and preview follow the tool and the mold.
  // Cutting-plane slabs follow the faces, the mold, the tool and the part.
'@
}
Edit "$root\ui\Inspector.qml" { param($t)
  $t = Rep $t "                    model: app.segmentation.extensions || []" "                    model: app.extensionModel"
  $t = Rep $t "                        model: app.masterMold.sets || []`n                        delegate: ColumnLayout {`n                            required property var modelData" "                        model: app.masterSetModel`n                        delegate: ColumnLayout {`n                            required property var modelData`n                            required property var pieces   // this set's pieces, a model of their own that is updated in place"
  $t = Rep $t "                                model: modelData.pieces`n" "                                model: pieces`n"
  $t = Rep $t "                    model: app.cutFaces`n" "                    model: app.cutFaceModel`n"
  $t = Rep $t "                    model: app.sprues`n" "                    model: app.sprueModel`n"
  $t
}
"wired"
