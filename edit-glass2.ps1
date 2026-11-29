$src = [IO.File]::ReadAllText('D:\CraftNative\edit-glass.ps1')
# keep the helper functions and the last three Edit blocks (header declaration, ViewportView.qml, Inspector.qml) with the corrected declaration anchor
$start = $src.IndexOf('Edit "$root\AppController.h" { param($t)' + "`r`n" + '  Rep $t "  void setMoldOpacity(double v);"')
if ($start -lt 0) { $start = $src.IndexOf('Edit "$root\AppController.h" { param($t)' + "`n" + '  Rep $t "  void setMoldOpacity(double v);"') }
if ($start -lt 0) { throw 'block not found' }
$head = $src.Substring(0, $src.IndexOf('Edit "$root\AppController.h"'))
$tail = $src.Substring($start).Replace('"  void setMoldOpacity(double v);" "  void setMoldOpacity(double v);`n  void setMoldGlass(bool v);"', '"  void setMoldOpacity(double value);" "  void setMoldOpacity(double value);`n  void setMoldGlass(bool value);"')
Set-Content -Path 'D:\CraftNative\edit-glass3.ps1' -Value ($head + $tail) -Encoding utf8
