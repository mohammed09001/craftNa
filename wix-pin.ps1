$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\packaging\pins.json'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "    `"license`": `"Python Software Foundation License (shipped as python/LICENSE.txt)`"`n  }`n}"
if (-not $t.Contains($old)) { throw 'anchor' }
$new = "    `"license`": `"Python Software Foundation License (shipped as python/LICENSE.txt)`"`n  },`n  `"wix-toolset-binaries`": {`n    `"_comment`": `"BUILD TOOL ONLY: it makes the MSI and is not part of the package. Downloaded with the owner's approval on 2026-11-22 (PK-2). The zip is unsigned and GitHub publishes no digest for it, so the SHA-256 is trust on first use plus an exact size match with the release API (41,297,555 bytes); a compromised toolchain could alter an MSI, which is one more reason the owner signs the final MSI and the release checklist rebuilds it from a fresh download.`",`n    `"version`": `"3.14.1`",`n    `"url`": `"https://github.com/wixtoolset/wix3/releases/download/wix3141rtm/wix314-binaries.zip`",`n    `"sha256`": `"6ac824e1642d6f7277d0ed7ea09411a508f6116ba6fae0aa5f2c7daa2ff43d31`",`n    `"sizeBytes`": 41297555,`n    `"license`": `"Microsoft Reciprocal License (MS-RL); a build tool, nothing of it is distributed`"`n  }`n}"
$t = $t.Replace($old, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
