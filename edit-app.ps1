$root = 'D:\CraftNative\worktrees\native-desktop-migration\native'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = "$root\app\AppControllerMaster.cpp"
$c = [IO.File]::ReadAllText($p)
$c = Rep $c "  options.generationVersion = masterStore_.generationVersion();`n" "  options.generationVersion = masterStore_.generationVersion();`n  options.write3mf = true;   // one 3MF with every piece beside the per-piece STLs (D-109)`n"
$c = Rep $c "    QString folder;`n    QStringList files;" "    QString folder, threeMf;`n    QStringList files;"
$c = Rep $c "        out.bytes = written.totalBytes;" "        if (!written.threeMf.empty()) out.threeMf = QString::fromStdWString(written.threeMf.wstring());`n        out.bytes = written.totalBytes;"
$c = Rep $c "                                          {`"fileCount`", static_cast<int>(r.files.size())},`n" "                                          {`"fileCount`", static_cast<int>(r.files.size())},   // the per-piece STL files`n                                          {`"threeMf`", r.threeMf},                              // the combined 3MF package; empty when none was written`n"
$c = Rep $c "          const QString message = QStringLiteral(`"Exported %1 Master tooling piece(s) to %2`").arg(r.files.size()).arg(r.folder);" "          const QString message = r.threeMf.isEmpty() ? QStringLiteral(`"Exported %1 Master tooling piece(s) to %2`").arg(r.files.size()).arg(r.folder)`n                                                      : QStringLiteral(`"Exported %1 Master tooling piece(s) as STL files and one 3MF to %2`").arg(r.files.size()).arg(r.folder);"
[IO.File]::WriteAllText($p, $c)

$q = "$root\app\ui\Inspector.qml"
$t = [IO.File]::ReadAllText($q)
$t = Rep $t 'qsTr("Exports %1 STL file(s) and a manifest into a new folder; nothing is overwritten. Stale or blocked parts are skipped.")' 'qsTr("Exports %1 STL file(s), one 3MF with every piece, and a manifest into a new folder; nothing is overwritten. Stale or blocked parts are skipped.")'
$t = Rep $t 'text: qsTr("Exported %1 file(s) to:").arg(app.masterMold.lastExport.fileCount || 0)' 'text: app.masterMold.lastExport.threeMf ? qsTr("Exported %1 STL file(s) and one 3MF to:").arg(app.masterMold.lastExport.fileCount || 0) : qsTr("Exported %1 file(s) to:").arg(app.masterMold.lastExport.fileCount || 0)'
[IO.File]::WriteAllText($q, $t)

$w = "$root\tests\tst_app_workflow.cpp"
$s = [IO.File]::ReadAllText($w)
$s = Rep $s "    QCOMPARE(QDir(folder).entryList(QDir::Files).size(), expected + 1);  // the STLs and manifest.json" @'
    QCOMPARE(QDir(folder).entryList(QDir::Files).size(), expected + 2);  // the STLs, the 3MF and manifest.json

    // The 3MF holds every piece the STLs hold, as one package a reader can open on its own, and the manifest describes it.
    const QString threeMfPath = last.value("threeMf").toString();
    QVERIFY(!threeMfPath.isEmpty());
    QCOMPARE(QFileInfo(threeMfPath).fileName(), QStringLiteral("bracket_master_tooling.3mf"));
    const threemf::Report package = threemf::validateFile(std::filesystem::path(threeMfPath.toStdWString()));
    QVERIFY2(package.ok, package.problem.c_str());
    QCOMPARE(static_cast<int>(package.objects.size()), expected);
    std::multiset<std::size_t> packageTriangles;
    for (const threemf::ObjectReport& object : package.objects) packageTriangles.insert(object.triangles);
    QVERIFY(packageTriangles == storeTriangles);
    QCOMPARE(manifest.value("threeMf").toObject().value("file").toString(), QStringLiteral("bracket_master_tooling.3mf"));
    QCOMPARE(manifest.value("threeMf").toObject().value("objects").toArray().size(), expected);
    QFile packageFile(threeMfPath);
    QVERIFY(packageFile.open(QIODevice::ReadOnly));
    QCOMPARE(QString::fromLatin1(QCryptographicHash::hash(packageFile.readAll(), QCryptographicHash::Sha256).toHex()), manifest.value("threeMf").toObject().value("sha256").toString());
'@
[IO.File]::WriteAllText($w, $s)
