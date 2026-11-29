$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit 'RISKS.md' { param($t)
  $t = Rep $t 'If one fails again its message carries the state.' 'If one fails again its message carries the state. (2026-11-22, P2-7: two more mechanisms of the same kind were found and closed. The drawn-versus-picked check of the plane-drag test compared two frames that were identical because a change reaches the screen a rendered frame later; it failed every time after a window resize and is fixed by taking frames until one differs. The harness read a button''s position once and clicked there, with no wait for the window to be exposed and active or for a layout to stop moving: `stableCentre` now waits for both (three unchanged polls, five seconds at most) at the six centre-click sites, and a failing click reports the button''s position, size, enabled state, window activity and status. The stress script takes `-Preset`, and ran all 14 real-event smoke tests six times on the Release build with all 8 CPUs at 100 %: 84 runs, no failure. Total since the first failures: 333 runs without a failure. The original three failures are still not reproduced and not explained.)'
  Rep $t 'If it recurs, suspect the first click arriving before the toolbar binding settled after a cold start.' 'If it recurs, suspect the first click arriving before the toolbar binding settled after a cold start. (P2-7: the Master click now waits for the button''s position to be stable and the window to be active, and its failure message carries the state; 14 Master runs under full CPU load passed. Still not explained.)'
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P2-7 | Unexplained smoke failures R-Smoke-1/2 | open | not reproduced in 217 + 32 runs |' '| P2-7 | Unexplained smoke failures R-Smoke-1/2 | **hardened, not explained (2026-11-22)** | Two further timing mechanisms found and fixed (frame lag in the plane-drag pixel check; clicks on a button whose position or window activity had not settled, now `stableCentre`). 84 more runs under full CPU load on Release, no failure (333 in total since the first failures). The three original failures are not reproduced; if one recurs its message carries the state |'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- P2-7: audited the smoke harness for the pattern that the plane-drag failure showed (state read at one instant, no wait for the screen or layout): six centre-click sites now use stableCentre; the Master click failure message carries the state. smoke-stress.ps1 gained -Preset. Release, all CPUs busy, 6 iterations x 14 smoke tests: 84 runs, no failure (27.8 min). Two mistakes in running it: a backgrounded bash job with & ended at once without running, and a wait loop that matched the start banner and returned early; the run itself was started as a detached PowerShell process and waited on its 'done' line.`n"
}
'ok'
