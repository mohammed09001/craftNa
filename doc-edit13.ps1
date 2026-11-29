$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  $t = Rep $t '| PK-1 | Portable Windows x64 ZIP builds and passes `verify-install.ps1` | pass (checkpoint) | 133.1 MB layout, 71.2 MB ZIP; to be rebuilt after this session''s changes |' '| PK-1 | Portable Windows x64 ZIP builds and passes `verify-install.ps1` | **pass (2026-11-22, rebuilt on d7dfbcf)** | 133.2 MB layout (1589 files), 71.2 MB ZIP, SHA-256 DEDC080FEC07822155106470554BB39A0B8C7650A7790F2B4042AC18104CA494, D:\CraftNative\build\windows-package\packages\Craft-0.1.0-windows-x64.zip. verify-install passes on the installed layout and on the ZIP extracted into a fresh folder (34 checks each: layout, 131-binary dependency closure, hostile-environment run with the bundled Python, install folder untouched); the extracted file list equals the installed one. The packaged app also starts normally in that environment (window "Craft", responsive, closes with exit 0, empty stderr) |'
  $t
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| partial | Hostile-environment run passes; no clean VM available here | blocked on a clean Windows image for the final row |' '| partial | Hostile-environment run passes on the rebuilt package (2026-11-22, layout and extracted ZIP); no clean VM available here | blocked on a clean Windows image for the final row |'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n`n## Session 54 (2026-11-22): package rebuild and install check`n`n- build-package.ps1 on d7dfbcf: exit 0 (Python runtime, windows-package configure and build, install, CPack). Layout 133.2 MB, ZIP 71.2 MB.`n- verify-install.ps1: all checks pass on the installed layout (D:\CraftNative\staging\Craft-install) and on the ZIP extracted into a fresh folder; the two file lists are identical. The packaged Craft.exe, started normally from a PATH with only the Windows directories and private LOCALAPPDATA/APPDATA, showed its window, stayed responsive and closed with exit 0 and empty stderr; the only files it wrote outside the install folder were the GPU driver's shader cache.`n- Installer tools (WiX, NSIS, Inno Setup): none on this machine and none on PATH, so PK-2 stays blocked on the owner's permission to download WiX. Not done: a clean Windows image (P0-6's last row), code signing (owner decision).`n"
}
'ok'
