$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit 'DECISIONS.md' { param($t)
  Rep $t 'The SHA-256 was recorded at first download (trust on first use) and must be compared with python.org before a public release.' 'The SHA-256 was recorded at first download and was verified against python.org on 2026-11-22 (PK-6): a fresh download of the pinned URL has the pinned hash, and python.org''s detached OpenPGP signature for it is good and made by key 7ED1 0B65 31D7 C8E1 BC29 6021 FC62 4643 4870 34E5 (Steve Dower, the Windows-binaries key on https://www.python.org/downloads/metadata/pgp/, whose key is taken from the Keybase link that page gives and whose fingerprint is pinned in `pins.json`). python.org publishes no MD5 or SHA-256 for the embeddable zip on its release page (only the `.asc`, `.sigstore` and SPDX files), so the signature is the check; `scripts/native/verify-python-pin.ps1` repeats all three facts, fails closed (a wrong fingerprint fails check 3, a wrong hash check 1) and is a release-checklist step. Sigstore verification is not done. The signature proves the file is what the release signer signed, not that the signer, or the python.org page that names the key, is honest; there is no web of trust behind the key.'
}
Edit 'RISKS.md' { param($t)
  Rep $t 'The Python runtime hash is trust-on-first-use (D-051).' 'The Python runtime hash was trust-on-first-use and has been verified against python.org (D-051, PK-6, 2026-11-22: fresh download matches, OpenPGP signature good, signer key as listed by python.org); it rests on python.org and its key list being honest, and is repeated by `verify-python-pin.ps1` before every release.'
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| PK-6 | Python runtime SHA-256 pin compared with python.org | not tested | R-Packaging-2 |' '| PK-6 | Python runtime SHA-256 pin compared with python.org | **pass (2026-11-22)** | D-051. `verify-python-pin.ps1`: a fresh download has the pinned SHA-256 (9e35319b...ddb38), python.org''s `.asc` is a good signature, the signing key is the Windows-binaries key python.org lists (7ED10B6531D7C8E1BC296021FC624643487034E5); a wrong fingerprint and a wrong hash each fail the script. No MD5/SHA-256 is published for the embeddable zip, so the signature is the evidence; Sigstore not checked |'
}
Edit 'UPDATE_STRATEGY.md' { param($t)
  Rep $t '4. SHA-256 of every artefact recorded; the bundled Python checksum compared with the one python.org publishes (PACKAGING.md says this is still to do before a public release).' '4. SHA-256 of every artefact recorded; `scripts/native/verify-python-pin.ps1` run and passing (the bundled Python against python.org''s hash and signature; done once on 2026-11-22, D-051).'
}
Edit 'PACKAGING.md' { param($t)
  Rep $t 'pinned by URL **and SHA-256** in `native/packaging/pins.json`.' 'pinned by URL **and SHA-256** in `native/packaging/pins.json` (verified against python.org''s signature by `scripts/native/verify-python-pin.ps1`, D-051).'
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- PK-6 (D-051): python.org's release page has no checksum for the embeddable zip (the MD5 column is empty; it offers .asc, .sigstore and SPDX), so the check is the detached OpenPGP signature. The signing key id (FC624643487034E5) is the one python.org's key list gives for the Windows binaries; the key came from the Keybase link on that page (keys.openpgp.org strips user ids, and gpg skipped its copy); a fresh download matches the pin, the signature is good, and the fingerprint is pinned. Written as verify-python-pin.ps1, which failed twice for my reasons before it passed (Git's MSYS gpg wants /d/... paths, stderr output is not an error, `$home` is read-only in PowerShell, and a here-string replacement glued two lines); mutation-checked with a wrong fingerprint and a wrong hash. My first gpg call created ~/.gnupg in the user's profile; it held only common.conf and I removed it, and the script uses a throwaway home folder.`n"
}
'ok'
