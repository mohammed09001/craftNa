$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$d118 = @'
- D-118 A save hashes the model once, not twice. `embedModel` computes the model's SHA-256 while it prepares the project, and `writeProject` then hashed the same bytes again to verify them before writing (3 s for 512 MiB, at about 170 MB/s). `WriteOptions::modelDigestIsFresh` (off by default) lets a caller that has just computed the digest from those very bytes say so; the save and the autosave do. The size is still checked, and a file whose model does not match its recorded hash is still refused when it is opened, so a wrong hash is caught later rather than not at all. A caller that does not set the flag keeps the verification (`theWriterChecksTheModelsHashUnlessTheCallerHasJustComputedIt`; mutation: skipping the hash by default fails it). Measured with the new development option `craft --project-bench` (10.73M triangles, 511.8 MiB, Release, same machine, same conditions, off then on): first save 15.3 s then 11.5 s, repeat save 20.1 s then 15.6 s (the repeat also copies the previous file to `.bak`), autosave 14.1 s then 11.6 s. The open is unchanged: 13 to 16 s for the first open of a project (it hashes while reading and writes the 512 MiB model to the analysis cache) and 5.8 s once the cache file exists, so the cache write is about 8 to 10 s of it. Deferring that write until the Python analysis first needs the file would remove it from the open; it is not done, because it moves a failure (a full or unwritable cache disk) from the open to the first analysis and needs its own design.
'@
Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-117 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $d118.TrimEnd())
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P2-6 | Save/open at the 512 MiB limit (13-15 s) | measured | candidate optimisation: skip the second SHA-256 |' '| P2-6 | Save/open at the 512 MiB limit | **partly done (2026-11-22); Release tests pass** | D-118. Save and autosave hash the model once: first save 15.3 to 11.5 s, repeat save 20.1 to 15.6 s, autosave 14.1 to 11.6 s at 10.73M triangles. Open is unchanged (13 to 16 s first, 5.8 s with the cache file); deferring the analysis-cache write is the remaining candidate, not done |'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- P2-6 (D-118): new development option --project-bench (ProjectBench.cpp) times import, two saves, an autosave and two opens of a large project. First attempt at the autosave number was wrong twice: the 60 s autosave timer overlapped the run, then (timer off) autosaveNow() returned at once because the dirty flag is set asynchronously after the edit, so the earlier 26 to 41 s were the timer's own autosave and not the one asked for; fixed by stopping the timer and waiting for dirty. Same-conditions comparison with the skip off and on is in D-118. tst_project and tst_app_workflow pass in Release; the new writer test fails when the hash is skipped by default.`n"
}
Edit 'RISKS.md' { param($t)
  Rep $t 'skipping the second hash or deferring the cache write would save about 3 s and 5 s.' 'skipping the second hash (done, D-118: about 3 to 4.5 s per save) or deferring the cache write (not done: the first open spends 8 to 10 s on it) would save the time.'
}
'ok'
