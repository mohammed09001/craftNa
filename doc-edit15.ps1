$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

$d115 = @'
- D-115 Paths of MAX_PATH (260) characters or more work, by giving every standard-library file call the extended-length form. Windows ships with long paths off (`LongPathsEnabled = 0`, also on this machine), and then `std::filesystem` and the C++ streams refuse a path of 260 characters or more; Qt's `QFile`, `QSaveFile` and `QDir` already prefix such paths themselves (the project and autosave code was never affected). Measured before the change, with a 300-character folder: the STL import and export, the 3MF export and the Master tooling export all failed, and so did the Python import and moldability analyses (the worker got the path as text and could not open it: "Model file does not exist"). A deep folder is realistic: a OneDrive or customer folder of 150 to 200 characters is under the limit, and the Master export then adds a folder and a descriptive file name to it. Fix: `io/path/ExtendedPath` (`extendedLength(path, reserve)`, `displayPath`): on Windows an absolute path that is, or with `reserve` more characters would be, within the limit is made absolute, normalised and given as `\\?\C:\...` (or `\\?\UNC\server\share\...`); shorter paths are returned exactly as given, so nothing changes for them. It is used at the entry of `stl::readFileBytes`, `stl::writeBinary`, `threemf::write` and `validateFile`, `writeMasterToolingExport` (reserve 230 for the folder and file names it adds; the folder and file paths it returns, and its messages, stay in the ordinary form, so the panel, the log and the manifest never show a `\\?\` prefix), the 3MF cleanup in the controller, and `AppPaths::pathForWorker` for the `sourcePath` handed to the Python worker (its `open()` accepts the prefixed form). The model's own `sourcePath`, shown names and saved project paths are not changed. Tested (tst_long_paths, 11 tests, and one workflow test: import, both analyses, mold, STL and 3MF export, save and reopen through a 300-character folder): the helper's cases, each format and the Master export on a long path, a network path short and long through the machine's own administrative share (`\\localhost\D$`, a real SMB path), a read-only target file (refused, the original kept, no half-written sibling), a folder that denies writing (an access-control entry; the export fails with its own code and leaves nothing); with the helper disabled, 4 of them and the workflow test fail, and with only the worker conversion disabled the analysis assertions fail.
'@
Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-114 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $d115.TrimEnd())
}
Edit 'RISKS.md' { param($t)
  $a = $t.IndexOf('- R-Export-3 ')
  $b = $t.IndexOf("`n", $a)
  $t.Remove($a, $b - $a).Insert($a, '- R-Export-3 The folder dialog, the panel layout and "Show folder" were not exercised on screen, and pieces of several million triangles were not timed. Paths over MAX_PATH, a network path, a read-only file and a folder that denies writing are covered since D-115 (tests, below). Not covered: a removable drive that is pulled out during a write, a network share that drops or is slow, a path with a trailing dot or space or a reserved device name (the exports sanitise file names but the folder the user picks is used as given), and the native file dialogs themselves with a path over 260 characters (the classic dialog limit is the OS''s). A multi-body STL export is not atomic as a set: the files written before a failure stay. macOS is unverified like the rest of the app.')
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P2-3 | Long paths (> MAX_PATH), network/removable drives, read-only folders | not tested | R-Export-3 |' '| P2-3 | Long paths (> MAX_PATH), network/removable drives, read-only folders | **pass in Debug (2026-11-22); defects found and fixed** | Long paths were broken for STL, 3MF and Master export and for the Python analyses (D-115). Network path (loopback SMB share), read-only file and write-denied folder tested; a removable drive could not be (none here). Release re-run pending |'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n`n## Session 55 (2026-11-22): P2 items`n`n- P2-3 (D-115): measured first. With a 300-character folder and Windows' long-path setting off (the default), the STL import and export, the 3MF export, the Master tooling export and both Python analyses failed; projects and autosave (Qt) did not. Added io/path/ExtendedPath and used it at every standard-library file call and for the path given to the Python worker. tst_long_paths (11) and a workflow test pass in Debug; the affected 19 tests pass; mutants for the helper and for the worker conversion are caught. A removable drive could not be tested.`n"
}
'docs ok'
