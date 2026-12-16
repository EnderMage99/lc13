# GMS final sprites

`GMS-Temp` holds every placeholder sprite the game uses now. When a final sprite file is ready, put it here in the
same subfolder under the same file name, and point the code at it.

Files in `GMS-Temp` are what is still to do, apart from the ones that also exist here. To list what is left, from the
`icons` folder in PowerShell:

    Get-ChildItem GMS-Temp -Recurse -Filter *.dmi | ForEach-Object { $_.FullName.Substring((Resolve-Path GMS-Temp).Path.Length + 1) } | Where-Object { -not (Test-Path "GMS-Final\$_") }

This compares whole files. Several mobs share one `.dmi` (`mobs/gms_32x32.dmi` above all), so a file counts as done
only when every icon state in it is.
