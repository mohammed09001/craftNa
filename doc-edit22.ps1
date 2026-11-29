$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$risk = @'
- R-LargeStl-2 Orbit rate and graphics memory on large parts (P2-4; Release, 2026-11-22, `craft --viewport-bench` with a 960 x 640 viewport, 300 orbit frames after 30 warm-up, Intel UHD 620 integrated adapter, a 74 Hz display, one machine, UV spheres of `makeLargeModel.mjs`; memory from `process-memory.ps1` inside the hold after the orbit; one run per cell). **Cadence the user sees (vsync):** 20,000 triangles 74.7 fps (a full refresh); 640,000 37.9 fps (p50 26.7 ms); 2.6M 37.4 fps (26.7 ms); 5.2M 25.0 fps (40.0 ms); 10.73M 18.2 fps (p50 53.4 ms, p99 67.4 ms, every frame over 33 ms). The cadence comes in whole refresh intervals (13.3 ms): 2, 2, 3 and 4, so the true frame cost is at most 26.7, 26.7, 40 and 53 ms. **Uncapped (what the renderer submits; `--bench-no-vsync`):** 188, 78, 42 and 21 fps (5.3, 12.9, 23.7 and 46.9 ms), growing with the triangle count. **Memory (Windows' counters for the process):** graphics memory 110, 252, 429 and 809 MiB (the same figure as shared, as on an integrated adapter, so it is system memory); working set 316 MiB, 731 MiB, 1.23 GiB and 2.34 GiB; the 10.73M import takes 2.7 s to ready and 5.3 s to the first frame, peak working set 3.85 GiB. So the 512 MiB file limit admits a part that orbits at about 18 fps on this adapter, and one at 5.2M triangles at 25 fps: usable, not smooth. About 75 bytes of graphics memory per triangle. Nothing in the application reduces the detail while orbiting; that (a level of detail, or decimating the display copy during a drag) is a possible improvement, not done and not a defect against the reference, whose browser renderer was not measured at this size (the Three.js comparison stopped at 1.3M triangles). Not measured: a discrete GPU (this machine has a Radeon 530 beside the Intel adapter; the application used the Intel one), a smaller or larger viewport, shadows or the cavity and mold bodies in the scene (a mold multiplies the triangles drawn), the Python worker running at the same time.
'@
Edit 'RISKS.md' { param($t)
  $i = $t.IndexOf('- R-LargeStl-1 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $risk.TrimEnd())
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P2-4 | Orbit rate and GPU memory at 10.7M triangles | not tested | Load time (2.5 s) was measured |' '| P2-4 | Orbit rate and GPU memory at 10.7M triangles | **measured (2026-11-22)** | R-LargeStl-2. 10.73M triangles: 18.2 fps with vsync (21 uncapped), graphics memory 809 MiB, working set 2.34 GiB on an Intel UHD 620; 5.2M 25 fps, 2.6M 37 fps. Usable, not smooth; no level of detail while orbiting (possible improvement). Discrete GPU, mold bodies in the scene and shadows not measured |'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- P2-4 (R-LargeStl-2): the existing --viewport-bench on spheres of 640k, 2.6M, 5.2M and 10.73M triangles, vsync and uncapped, with process-memory.ps1 for graphics memory. The vsync figures sit at whole refresh intervals; before trusting them I checked the display (74 Hz), the launch context (a hidden detached start and a direct start read the same) and a 20k part (74.7 fps), which showed the cadence is the part's frame cost and not the machine. No code changed.`n"
}
'ok'
