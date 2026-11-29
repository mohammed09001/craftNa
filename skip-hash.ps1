function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$n = 'D:\CraftNative\worktrees\native-desktop-migration\native'
Edit "$n\io\project\ProjectFile.h" { param($t)
  Rep $t "struct WriteOptions {`n  bool keepBackup = true;" "struct WriteOptions {`n  bool keepBackup = true;`n  /// The caller has just computed document.model->sha256 from these very bytes (the application does, while encoding the model), so the`n  /// writer does not hash them a second time (3 s for a 512 MiB model). The size is still checked, and a file whose model does not match`n  /// its recorded hash is refused when it is opened. Off by default: a caller that took the hash from somewhere else gets the check.`n  bool modelDigestIsFresh = false;"
}
Edit "$n\io\project\ProjectFile.cpp" { param($t)
  Rep $t "    if (sha256Chunked(modelBytes, options.control, 0.0, 0.2).toHex().toStdString() != document.model->sha256 ||`n        static_cast<std::uint64_t>(modelBytes.size()) != document.model->sizeBytes)" "    const bool digestMatches = options.modelDigestIsFresh || sha256Chunked(modelBytes, options.control, 0.0, 0.2).toHex().toStdString() == document.model->sha256;`n    if (!digestMatches || static_cast<std::uint64_t>(modelBytes.size()) != document.model->sizeBytes)"
}
Edit "$n\app\AppControllerProject.cpp" { param($t)
  $t = Rep $t "        project::WriteOptions options;`n        options.control.cancelled = [&cancel]" "        project::WriteOptions options;`n        options.modelDigestIsFresh = true;  // embedModel has just hashed these bytes`n        options.control.cancelled = [&cancel]"
  Rep $t "          options.keepBackup = false;  // an autosave is itself the safety net" "          options.keepBackup = false;  // an autosave is itself the safety net`n          options.modelDigestIsFresh = true;"
}
Edit "$n\tests\tst_project.cpp" { param($t)
  Rep $t "  void aSaveToAnUnwritableLocationFailsCleanly() {" @'
  void theWriterChecksTheModelsHashUnlessTheCallerHasJustComputedIt() {
    QTemporaryDir dir;
    const QByteArray stl = fakeStl();
    Document d = fullDocument(stl);
    QByteArray other = stl;
    other[other.size() - 1] = static_cast<char>(other[other.size() - 1] ^ 0x5a);  // same size, different content: the recorded hash is wrong
    const QString path = dir.filePath("p.craft");
    // Default: the hash is computed and compared, so the substitution is refused and nothing is written.
    QCOMPARE(errorCodeOf([&] { writeProject(path, d, other); }), std::string("project_invalid"));
    QVERIFY(!QFileInfo::exists(path));
    // With a fresh digest the writer takes the caller's word (this is what the application does, to hash 512 MiB once instead of twice) ...
    WriteOptions fresh;
    fresh.modelDigestIsFresh = true;
    writeProject(path, d, other, fresh);
    // ... and a file whose model does not match its hash is still caught when it is read.
    QCOMPARE(errorCodeOf([&] { readProject(path); }), std::string("project_asset_corrupt"));
    // The size is checked either way.
    QCOMPARE(errorCodeOf([&] { writeProject(dir.filePath("q.craft"), d, fakeStl(5), fresh); }), std::string("project_invalid"));
    // And a correct digest passes in both modes.
    writeProject(dir.filePath("r.craft"), d, stl, fresh);
    QCOMPARE(readProject(dir.filePath("r.craft")).document.mold.moldClearanceMm, d.mold.moldClearanceMm);
  }

  void aSaveToAnUnwritableLocationFailsCleanly() {
'@
}
"ok"
