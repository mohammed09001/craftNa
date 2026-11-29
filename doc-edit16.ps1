$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

$d116 = @'
- D-116 Keyboard use is examined with real key events and the focus defect R-UI-5 is fixed. `app_smoke_focus` (`--focus-events`) drives the real window: the first Tab from a fresh window lands on the toolbar's Open button; a sprue's slider, a Cut by face check box and slider, a segmentation extension's field (typed and confirmed with Enter) and a Master Mold piece's check box each keep the keyboard focus after they act; Tab goes round the whole window without a trap and every control that takes Tab is reached (47 stops in the audit, written next to the summary as JSON); every Qt Quick Controls stop shows a focus indicator (`visualFocus`) and the section headers draw their own ring; a modal dialog takes the focus, Tab stays inside it, Escape closes it and the control that had the focus gets it back; and every stop has an accessible name (an `Accessible.name`, a button's text, or its parent's). Before the fix, with the real window: Space on a Cut by face check box, an arrow key on a sprue slider, Enter in an extension field and Space on a Master piece all sent the focus to the Inspector's container (each reproduced by putting the old list back and caught by the test). Cause: the Inspector's Repeaters ran on `QVariantList` properties, which QML rebuilds from scratch whenever the property is re-read, so the control that had acted was destroyed. Fix: `VariantListModel` (app/) keeps rows by a key field and emits `dataChanged` for a changed row, insertions and removals for rows that came or went, and a reset only for a reorder or non-unique keys; a nested list (a Master set's pieces) gets a child model of its own, updated in place. The controller exposes `cutFaceModel`, `sprueModel`, `extensionModel` and `masterSetModel`, refreshed from the signals the old properties used; the `QVariantList` properties stay for callers that read the whole list. The delegates are unchanged (the one role is `modelData`). Unlabelled sliders and spin boxes (printer volume, mold clearance, mold opacity, cavity clearance, the cut-face and sprue sliders, the extension field) got `Accessible.name`; the audit fails on one without. Not examined: the menus by keyboard (mnemonics, arrow keys), the combo box's popup, the operating system's file dialogs, and what a screen reader says (the names are checked through Qt's accessibility interface and the control types, not with Narrator).
'@
Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-115 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $d116.TrimEnd())
}
Edit 'RISKS.md' { param($t)
  $a = $t.IndexOf('- R-UI-5 ')
  $b = $t.IndexOf("`n", $a)
  $t = $t.Remove($a, $b - $a).Insert($a, '- R-UI-5 (closed by D-116) A control in a Repeater over a controller list was destroyed and rebuilt by its own action, so a keyboard user lost the focus (and anything holding a pointer to it dangled). The lists the Inspector runs on are models that keep their rows now; the real-key test covers the Cut by face rows, a sprue, an extension field and a Master piece. Other Repeaters over plain lists remain (the moldability report cards, the readiness lists, the registry rows): they hold labels, not controls that act on their own row, so nothing is lost by a rebuild; if a control is added to one, give it a model of this kind.')
  $a = $t.IndexOf('- R-UI-3 ')
  $b = $t.IndexOf("`n", $a)
  Rep $t 'Not examined: HiDPI and Retina scaling in the real window (the comparison runs set the scale factor to 1), keyboard navigation, focus order and visible focus, accessibility names (the cut-face sliders and most controls have none of their own; the reference has live announcements and a skip link), translations' 'Keyboard navigation, focus order, visible focus and the accessible names of the Inspector''s controls are examined since D-116 (the reference''s live announcements and skip link are not ported). Still not examined: HiDPI and Retina scaling in the real window (the comparison runs set the scale factor to 1), menus and the combo box by keyboard, what a screen reader actually says, translations'
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P2-1 | Keyboard navigation, focus retention, popup lifecycle | not tested | R-UI-5: lists rebuild widgets and drop focus |' '| P2-1 | Keyboard navigation, focus retention, popup lifecycle | **pass in Debug (2026-11-22); defect found and fixed** | D-116. R-UI-5 reproduced in the real window for four lists and fixed with a keyed list model; app_smoke_focus (real key events: first Tab, focus retention, no trap, 47 stops, focus rings, modal dialog and Escape, accessible names), tst_variant_list_model (9). Not covered: menus and the combo box by keyboard, OS file dialogs, a real screen reader. Release re-run pending |'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- P2-1 (D-116): reproduced R-UI-5 in the real window for the Cut by face rows, a sprue slider, an extension field and a Master piece (focus went to the Inspector container), added VariantListModel and four models, and a real-key smoke (app_smoke_focus) that also checks the first Tab, a trap-free Tab cycle over 47 stops, focus rings, a modal dialog (focus in, Tab inside, Escape out, focus back) and accessible names. Each list's fix is mutation-checked (the old list back makes the smoke fail with the R-UI-5 message), and so is an unlabelled slider. Debug: tst_variant_list_model 9/9, app_smoke_focus passes (8 s); the list model, workflow and all smoke tests pass (16/16).`n"
}
'docs ok'
