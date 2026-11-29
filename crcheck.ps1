$base = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\'
foreach ($f in 'AppController.h','AppController.cpp','ui\Inspector.qml','VariantListModel.cpp','VariantListModel.h') {
  $raw = [IO.File]::ReadAllText($base + $f)
  $n = [regex]::Matches($raw.Replace("`r`n","`n"), "`r").Count
  "$f stray CR: $n"
  if ($n -gt 0) { [IO.File]::WriteAllText($base + $f, ($raw -replace "`r(?!`n)", '')) }
}
