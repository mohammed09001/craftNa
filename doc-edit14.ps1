$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

$d114 = @'
- D-114 The update strategy for the Windows release is written down as a proposal for the owner (`UPDATE_STRATEGY.md`): manual updates through a signed installer the user downloads, no in-app updater and no network access from the application (none exists today: no Qt Network module, no URL in the sources). It is not a decision taken for the owner: approval, the release host, the signing certificate, the licences, the installer toolchain and the support window are listed as owner decisions. What engineering did without them: the product version now has one source (the CMake project version; the application reports it through `CRAFT_APP_VERSION`, `Craft.exe` carries it as its file and product version through a version resource, and the package name has it), the smoke summary reports `applicationVersion`, and `verify-install.ps1` checks that the executable's two versions and the reported one agree. The format versions (`.craft`, export manifests) stay independent of the product version.
'@
Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-113 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $d114.TrimEnd())
}
Edit 'PACKAGING.md' { param($t)
  $t = Rep $t '4. **No update mechanism** exists or is designed.' '4. **Updates:** no update mechanism exists, by design for v1; the proposed strategy (manual signed installer, no updater, no network access) is in `UPDATE_STRATEGY.md` and waits for the owner''s approval.'
  $t
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  $t = Rep $t '| PK-3 | Update strategy defined | not started | Documentation task; recommended default: manual download of a signed installer for v1, no in-app updater |' '| PK-3 | Update strategy defined | **written, awaiting owner approval (2026-11-22)** | UPDATE_STRATEGY.md and D-114: manual signed installer, no updater, no network access; versioning, upgrade/rollback and data-compatibility rules, release checklist. Engineering part done: one version source, a version resource in Craft.exe, verify-install checks that the versions agree. Owner decisions listed in the document (approval, release host, certificate, licences, installer toolchain, support window) |'
  $t = Rep $t 'SHA-256 DEDC080FEC07822155106470554BB39A0B8C7650A7790F2B4042AC18104CA494, D:\CraftNative\build\windows-package\packages\Craft-0.1.0-windows-x64.zip.' 'SHA-256 764A05FBE685608DB9A3F1B962343B3EB6A9119711879395947B56DFCDC69CEF after the version resource was added (it was DEDC080F...CA494 before), D:\CraftNative\build\windows-package\packages\Craft-0.1.0-windows-x64.zip.'
  $t = Rep $t 'verify-install passes on the installed layout and on the ZIP extracted into a fresh folder (34 checks each:' 'verify-install passes on the installed layout and on the ZIP extracted into a fresh folder (37 checks each, three of them new: the executable''s file and product version agree with each other and with the version the application reports;'
  $t
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- Update strategy (D-114): UPDATE_STRATEGY.md written as a proposal. Single version source (CMake project version -> CRAFT_APP_VERSION, version resource in Craft.exe via app/craft.rc.in, applicationVersion in the smoke summary) and three new verify-install checks. Package rebuilt (ZIP SHA-256 764A05FB...69CEF): verify-install 37/37 on the layout and on the extracted ZIP; Craft.exe VersionInfo file=product=0.1.0. Debug and Release rebuilt; tst_project, tst_app_workflow and the smoke tests pass in both (15/15). The full Release ctest was not repeated for this commit (no test or behaviour changed beyond the version string). The new verify check was not seen failing (no way to change the resource without a rebuild); it compares three strings.`n"
}
'docs ok'
