$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\reference\craftUndoReference.test.ts'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$s = $t.IndexOf('  // Hiding and showing a mold body is recorded like any other edit')
$e = $t.IndexOf('  // The 50-entry cap: 55 edits')
if ($s -lt 0 -or $e -lt $s) { throw 'anchors' }
$new = @'
  // Hiding and showing a mold body is recorded like any other edit and restored with undo/redo; an unchanged value is no edit. Every edit that
  // replaces the committed topology (a plane chosen, moved or removed, the clearance) shows all bodies again, and undo brings the hidden set back.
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
      { op: "toggle", face: "right" },                       // a new edit clears the redo history
      { op: "visibility", id: "body-a", visible: false },
      { op: "drag", face: "right", position: 0.4 },
      { op: "visibility", id: "body-b", visible: false },
      { op: "clearance", mm: 14 },
      { op: "visibility", id: "body-a", visible: false },
      { op: "remove", face: "front" },
      { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" },
      { op: "redo" }, { op: "redo" },
      { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" }, { op: "undo" },
      { op: "undo" },                                        // past the start
    ]),
  });

'@
$t = $t.Remove($s, $e - $s).Insert($s, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
