$base = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\'
foreach ($f in 'AppPaths.h','AppPaths.cpp','AppController.cpp','AppControllerReports.cpp') {
  $p = $base + $f
  $raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n","`n")
  $stray = [regex]::Matches($t, "`r").Count
  $t = [regex]::Replace($t, "`r", '')
  if ($f -eq 'AppControllerReports.cpp' -and -not $t.Contains('#include "AppPaths.h"')) {
    $i = $t.IndexOf('#include "AppController.h"')
    if ($i -lt 0) { throw 'no AppController.h include' }
    $t = $t.Insert($i, "#include `"AppPaths.h`"`n")
  }
  if ($crlf) { $t = $t.Replace("`n","`r`n") }
  [IO.File]::WriteAllText($p, $t)
  "$f stray CR removed: $stray"
}
