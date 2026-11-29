$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

$d117 = @'
- D-117 The window is examined at other display scales, other text sizes and other window sizes, and what broke is fixed. Method: the UI tour and its layout lint run under `QT_SCALE_FACTOR` 1.25, 1.5 and 2 (clean), and under a new development option `--font-scale` that scales the application font the way Windows' Text size setting does (`QT_FONT_DPI` does not do that: it changes the display scale, the captures come out at the same size as scale 2). Found at 1.25 / 1.5 / 2.0 times the text: the toolbar went past the window (Undo, Redo and Master cut off at 125 %), the Cut by face check boxes were squeezed (a fixed 96 px) and cut their labels, the report labels that did not wrap widened the Inspector past its panel (35 px at 150 %), and at 200 % the Inspector was too narrow, check box labels were elided and the sprue sliders left the window. Fixes: the toolbar is a `Flow` (one line at the normal size, a second line when the buttons do not fit), the check box wraps its label and has a minimum width, the report labels wrap, the sprue and cut-face sliders have a minimum width, and the Inspector's preferred and minimum widths (and with them the window's minimum width) follow the text size (`FontMetrics.averageCharacterWidth`, 340 and 260 px at the normal size). The tour is clean at 1.0, 1.25, 1.5 and 2.0 times the text. The real-input smoke tests were found to be valid only at 100 % scale: they gave the platform device-independent positions where it takes native pixels (QTest's helpers convert), so every mouse test failed at any other scale; the harness now scales by the window's device pixel ratio (`injectMouse`, the wheel and drag-and-drop helpers), and all 14 pass at 100, 125, 150 and 200 %. A pixel-level check was added to the plane-drag test: the pixels that differ between a hovered and an idle frame (the plane as drawn) must be picked as a plane (95 % of the samples), at three display scales and after the window is resized to its minimum and up; the picking is not offset or stale at any of them. The pick ignores what is in front of a slab, as the reference's raycast does, so the picked area may be larger than the drawn one. Not covered: moving the window between monitors of different scale, a fractional scale on a real display (Qt's pass-through rounding is the default), the viewport's own overlay text (the grid numbers, the hint badge, the status line, which keep their pixel size when the system text grows), and Windows' high-contrast mode.
'@
Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-116 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $d117.TrimEnd())
}
Edit 'RISKS.md' { param($t)
  Rep $t 'Still not examined: HiDPI and Retina scaling in the real window (the comparison runs set the scale factor to 1), menus and the combo box by keyboard,' 'Display scale, text size and window resizing are examined since D-117 (not moving between monitors, high contrast, or the viewport overlay text). Still not examined: menus and the combo box by keyboard,'
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P2-2 | HiDPI / scaling / resize | not tested | |' '| P2-2 | HiDPI / scaling / resize | **pass in Release (2026-11-22); defects found and fixed** | D-117. Tour clean at display scale 1.25/1.5/2 and at 1.0/1.25/1.5/2.0 times the text after fixing the toolbar, check boxes, report labels, sliders and the Inspector width; the real-input smoke harness was only valid at 100 % and now passes (14/14) at 100/125/150/200 %; a pixel check shows the drawn planes and the picking agree at three scales and after resizing the window. Not covered: monitor changes, high contrast, overlay text size |'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- P2-2 (D-117): the tour under QT_SCALE_FACTOR 1.25/1.5/2 was clean, but the new --font-scale option (QT_FONT_DPI changes the scale, not the text) found 230 / 737 / thousands of lint findings at 1.25 / 1.5 / 2.0 times the text: fixed (toolbar Flow, wrapping check boxes and labels, slider minimum widths, Inspector and window minimum width from the text size), tour clean at all four. The 9 real-input smoke tests that failed at any scale other than 100 % were a harness bug (device-independent positions given to a native-pixel interface); fixed, 14/14 pass at 100/125/150/200 %. Plane-drag test now also checks drawn versus picked pixels (mutation: device pixels taken for logical ones fails at 200 %) and the same after resizing the window. Mistakes made on the way: a replacement string with a literal backtick-n commented out a declaration, and the resize block went into the wrong function; the compiler caught both.`n"
}
'docs ok'
