$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$d119 = @'
- D-119 Shadows are not implemented, after a bounded attempt with Qt Quick 3D 6.8's shadow map; the remaining part-role colours were audited and nothing is open. The reference casts a soft PCF shadow from its key light (2048 x 2048, frustum fitted to the part) from the part and from opaque mold bodies, onto themselves only (there is no ground that receives it). Tried: the key `DirectionalLight` with `castsShadow`, `shadowMapQuality` VeryHigh, every overlay model (grid, ruler, selection, slabs) neither casting nor receiving so the frustum is not stretched, `shadowMapFar` from the camera's clip range, and a View > Shadows option that switched itself off above 1M triangles (the shadow pass draws the part twice). Measured as the pixel difference between a frame with and without shadows, on the 20-triangle bracket (flat faces, where acne shows) and the hollow cup (which should shade its inside), sampled every second pixel of the viewport: with hard shadows, bias 0.001 to 0.005 changed 10 to 13 % of the pixels in both (acne on every flat face, the reference's own moire), 0.02 changed 1.2 % of the bracket and 3.6 % of the cup, 0.03 0.3 % and 0.9 %, 0.04 0.0 % and 0.4 %, 0.05 0.0 % and 0.1 % (all of it darker); with soft shadows (PCF8) 11 to 13 % changed at every bias, because the kernel smears the acne into bands along every edge. Looking at the frames: bias 0.04 leaves clean flat faces but the cup's shadow is dithered, aliased patches (and noise at its base), not a clean shadow; larger values remove the shadow with the acne. There is no setting in these ranges that gives a shadow worth having, so the code was reverted and nothing ships: a toggle that adds visual noise is a regression, and the reference's own shadow is the artefact the viewport comparison found (VIEWPORT_COMPARISON.md). What would be needed is a shadow of the quality of a custom pass (a fitted orthographic map with slope-scaled bias), which Qt Quick 3D 6.8 does not expose; not attempted. Part-role colours: the reference's roles are outer mold, cavity surface, registration key, sprue funnel, imported part, feature edge (all in `ViewportLook`, D-112) and `segmentationEnvelopeColor`, which `viewportVisualTheme.ts` defines and nothing uses; the reference mold block's red (0xb94742, edges 0x7e2f2c) belongs to the parts-ready stage native does not have (D-068); the cutting plane, sprue handle, sprue preview and selection colours are in the `core` headers already.
'@
Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-118 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $d119.TrimEnd())
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P2-8 | Shadows, remaining part-role colours | not started | |' '| P2-8 | Shadows, remaining part-role colours | **colours: nothing open; shadows: evaluated, not shipped (Deferred)** | D-119. Qt Quick 3D 6.8 shadow maps give acne at low bias and almost no shadow at high bias, and the soft kernel smears bands over every edge (measured on a bracket and a cup); no setting is better than none. Colour audit: every colour the reference uses is ported except one it defines and never uses, and the mold block preview colours that belong to the parts-ready stage native does not have (D-068) |'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- P2-8 (D-119): shadows tried with Qt Quick 3D's directional-light shadow map (casting restricted to the part and opaque mold bodies, far distance from the clip range, a View option, automatic off above 1M triangles, bias and softness as smoke options). Edge bands at the first try were taken for bias and were not: changing the bias did nothing visible under the soft kernel, and hard shadows showed the acne it had hidden. Pixel-difference metric over eight bias values and two part shapes in D-119. Reverted entirely (git checkout of the five files); nothing from the attempt is in the tree. Colour audit by grepping the reference's constants against the native sources: one unused reference constant, one colour pair that belongs to a stage D-068 decided not to build.`n"
}
'ok'
