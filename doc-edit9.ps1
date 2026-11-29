$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

$d112 = @'
- D-112 Mold bodies are drawn by the faces' roles, with the reference's glass appearance as a toggle. The reference builds each mold body with one material per face run (`moldBodyMesh3d.ts`): the outer mold's red (`#ba4a44`), the cavity's inner surface a deeper red (`#9b3934`), registration keys yellow (`#d4a338`) and sprue funnels yellow (`#dfad3c`), each with its own roughness and metalness; in the glass appearance (`MoldAppearanceToggle`, shown once the mold is complete) every role is one `MeshPhysicalMaterial` in the outer mold's colour (opacity 0.3, roughness 0.18, metalness 0.02, transmission 0.68, thickness 0.8, ior 1.45, no depth write). All of it is pinned to the real code (`look-reference.json`, `materials.roles` and `materials.glass`, `tst_viewport_look`). Native: a body that has a face run of another role than the outer mold is uploaded with a float colour per vertex, the linear-light factor that turns the outer mold's colour into the role's (`roleTint`, it exceeds 1 for the yellow keys), multiplying the one material's base colour (`PrincipledMaterial.vertexColorsEnabled`); bodies without such runs keep the plain 24-byte vertex. The glass appearance is the view option `moldGlass` (runtime only, like the reference's store; the Inspector shows a "Glass appearance" button while the mold is complete): opacity 0.3 blended, the glass roughness and metalness, role colours off. The Sprue tool's own glass (0.28) takes precedence, a stale Master piece stays at most 0.2, and the "Mold opacity" slider (a native addition: the reference has none and draws the solid mold opaque; native's default is 0.55) applies otherwise. Wireframe: the reference has no wireframe mode, so none is added (the Edges menu entry, feature edges on mold bodies, was already native). Known differences: glass is drawn without transmission (refraction needs a screen-texture pass; the Sprue glass makes the same choice), the per-role roughness and metalness differences are not applied (one material per body, 0.06 and 0.03 apart at most from the outer mold's), and a body with face runs is flat shaded where the reference computes smooth vertex normals on its indexed mesh.
'@

Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-111 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $d112.TrimEnd())
}

$r = @'
- R-Viewport-9 Role colours and the glass appearance (D-112) are checked in three ways: the reference's materials are pinned by a fixture, the per-triangle role colours and the tint arithmetic by unit tests, and the pipeline end to end on screen: with the cavity's colour temporarily set to green the cavity's inner surface rendered green in a real frame, and in the glass appearance the same frame had no green (the value was restored). Not seen on screen: registration keys and sprue funnels in their yellow (the bracket's split has no keys, and the sprue gizmo hides the bodies it cuts), the glass button in a person's hands, and the shading of the deeper red against the reference's frame. The default mold opacity of 0.55 is a native choice that the reference does not share (it draws the solid mold opaque); it is left as it is.
'@
Edit 'RISKS.md' { param($t)
  $a = $t.IndexOf('- R-Viewport-8 ')
  $b = $t.IndexOf("`n", $a)
  $t = $t.Insert($b, "`n" + $r.TrimEnd())
  Rep $t 'With several bodies the only cue is now the geometry and the edge lines. If this is missed it is a native addition to bring back deliberately, not a parity fix.' 'With several bodies the only cue is now the geometry and the edge lines (the faces of a cavity, key or funnel have their own colours since D-112). If the per-body palette is missed it is a native addition to bring back deliberately, not a parity fix.'
}

Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P1-6 | Edge/wireframe visibility, role/body colour cues | viewport | tst_viewport_look | partial | Feature edges on mold bodies exist; wireframe toggle and per-body cue missing |' '| P1-6 | Edge/wireframe visibility, role/body colour cues | viewport (ViewportLook, MeshGeometryAdapter, SceneModel, ViewportView), Inspector | tst_viewport_look (real-reference roles and glass), tst_viewport (role buffers), 2 workflow tests, three real frames | **pass in Debug (2026-11-21)**; Release re-run pending | D-112. Role colours and the glass toggle ported; the reference has no wireframe mode and no per-body colour, so there is nothing more to port (feature edges and the Edges entry were already there). Key and funnel yellows not seen on screen (R-Viewport-9) |'
}

$row = '| Mold face-role colours and the glass mold appearance: cavity surface, registration key and sprue funnel faces in their own colours, a Glass appearance toggle once the mold is complete | viewport/runtime/moldBodyMesh3d.ts, cadMaterialFactory.ts, moldAppearance.material.ts; MoldAppearanceToggle.tsx | - | core/view/ViewportLook (roles, glass, roleTint), viewport/MeshGeometryAdapter (role buffers), SceneModel, ViewportView.qml, Inspector (D-112) | tst_viewport_look (materials.roles and materials.glass from the real code), tst_viewport, 2 tests in tst_app_workflow | PORTED, approximately (Windows, Debug-verified; vertex colours on one material, glass without transmission, flat shading; the default mold opacity 0.55 is native) |'
Edit 'PARITY_MATRIX.md' { param($t)
  $k = $t.IndexOf('| Viewport look: part and mold colours')
  $e = $t.IndexOf("`n", $k)
  $t.Insert($e, "`n" + $row)
}

Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- Edge and role colour cues (D-112): look-reference.json now records every role material and the glass material from the real createCadMaterial; native ViewportLook, role-coloured vertex buffers, the moldGlass option and an Inspector button. Debug: tst_viewport_look 10/10, tst_viewport 14/14, two workflow tests pass. Checked on screen by making the cavity colour green for one build (the cavity surface rendered green, none in glass) and restoring it. Mistake fixed: a PowerShell here-string ate the newline after a replaced comment in ViewportLook.cpp, which zeroed the edge colour and failed gridAndEdgeStyle; the test caught it.`n"
}
"docs ok"
