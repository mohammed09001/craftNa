$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

Edit "$root\reference\craftUndoReference.test.ts" { param($t)
  $t = Rep $t '  | { op: "remove"; face: PartBoundingBoxFaceId }' "  | { op: `"remove`"; face: PartBoundingBoxFaceId }`n  | { op: `"visibility`"; id: string; visible: boolean }"
  $t = Rep $t "    redoDepth: s.redoStack.length,`n  };" "    redoDepth: s.redoStack.length,`n    // The mold bodies the user hid (bodyVisibility is part of every snapshot and a toggle is a history entry).`n    hidden: Object.entries(s.bodyVisibility).filter(([, visible]) => visible === false).map(([id]) => id).sort(),`n  };"
  $t = Rep $t '      case "remove": S().removeSplitFace(op.face); break;' "      case `"remove`": S().removeSplitFace(op.face); break;`n      case `"visibility`": S().setBodyVisibility(op.id, op.visible); break;"
  $t = Rep $t "  // The 50-entry cap: 55 edits, then undo until nothing is left." @'
  // Hiding and showing a mold body is recorded like any other edit and restored with undo/redo; an unchanged value is no edit.
  sequences.push({
    name: "body-visibility-is-recorded",
    steps: run([
      { op: "toggle", face: "front" },
      { op: "visibility", id: "body-a", visible: false },
      { op: "visibility", id: "body-a", visible: false },   // already hidden: no entry
      { op: "visibility", id: "body-b", visible: false },
      { op: "visibility", id: "body-a", visible: true },
      { op: "undo" }, { op: "undo" },
      { op: "redo" },
      { op: "toggle", face: "right" },                       // a new edit clears the redo history and keeps what is hidden
      { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" },
      { op: "undo" },                                        // past the start
    ]),
  });

  // The 50-entry cap: 55 edits, then undo until nothing is left.
'@
  $t = Rep $t "  expect(sequences.length).toBe(5);" "  expect(sequences.length).toBe(6);"
  $t
}

Edit "$root\tst_app_workflow.cpp" { param($t)
  $t = Rep $t '        } else if (kind == "remove") app->removeCutFace(op.value("face").toString());' "        } else if (kind == `"remove`") app->removeCutFace(op.value(`"face`").toString());`n        else if (kind == `"visibility`") app->setBodyVisible(op.value(`"id`").toString(), op.value(`"visible`").toBool());"
  $t = Rep $t '        QVERIFY2(std::fabs(app->moldClearanceMm() - expected.value("clearanceMm").toDouble()) < 1e-9, qPrintable(where + ": clearance"));' @'
        QVERIFY2(std::fabs(app->moldClearanceMm() - expected.value("clearanceMm").toDouble()) < 1e-9, qPrintable(where + ": clearance"));
        QStringList hidden = QStringList(app->scene()->hiddenBodyIds().begin(), app->scene()->hiddenBodyIds().end());
        hidden.sort();
        QStringList expectedHidden;
        for (const QJsonValue& id : expected.value("hidden").toArray()) expectedHidden << id.toString();
        QVERIFY2(hidden == expectedHidden, qPrintable(where + QStringLiteral(": hidden bodies %1, reference %2").arg(hidden.join(','), expectedHidden.join(','))));
'@
  $t = Rep $t "    QCOMPARE(sequences, 5);`n    QVERIFY(steps > 150);" "    QCOMPARE(sequences, 6);`n    QVERIFY(steps > 150);"
  $t
}
"fixture edits ok"
