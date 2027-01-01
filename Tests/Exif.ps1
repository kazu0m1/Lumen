$ErrorActionPreference = 'Stop'
[Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::InvariantCulture
Add-Type -AssemblyName PresentationCore,System.Drawing
$assembly = [Reflection.Assembly]::LoadFile((Resolve-Path Portable/Lumen.exe).Path)
$read = $assembly.GetType('LumenApp.Imaging').GetMethod('ReadExif')
$path = Join-Path $env:TEMP 'Lumen-test.jpg'
$bitmap = New-Object Drawing.Bitmap 32,32
$stream = New-Object IO.MemoryStream
$bitmap.Save($stream,[Drawing.Imaging.ImageFormat]::Jpeg)
$jpeg = $stream.ToArray()
$bitmap.Dispose()
$stream.Dispose()
function Check-Exif($data, $expected) {
    $app = [Convert]::FromBase64String($data)
    [IO.File]::WriteAllBytes($path, [byte[]]($jpeg[0..1] + $app + $jpeg[2..($jpeg.Length-1)]))
    $fields = @{}
    foreach ($item in $read.Invoke($null, @($path))) {
        $fields[$item.Key] = $item.Value
        Write-Host $item.Key $item.Value
    }
    foreach ($key in $expected.Keys) {
        if ($fields[$key] -ne $expected[$key]) { throw "Expected $key = $($expected[$key]), got $($fields[$key])" }
    }
}
Check-Exif '/+EArkV4aWYAAElJKgAIAAAAAQBphwQAAQAAABoAAAAAAAAABQCaggUAAQAAAFwAAACdggUAAQAAAGQAAAAEkgoAAQAAAGwAAAAKkgUAAQAAAHQAAAB8kgcAKgAAAHwAAAAAAAAAAQAAAPoAAAAcAAAACgAAAP7///8DAAAAXgEAAAoAAABGVUpJRklMTQwAAAACAEAQCQABAAAAEAAAAEEQCQABAAAA6P///wAAAAA=' @{FNumber='f/2.8';ExposureTime='1/250 s';ExposureBias='-0.7 EV';FocalLength='35 mm';HighlightTone='+1.5';ShadowTone='-1'}
Check-Exif '/+EArkV4aWYAAElJKgAIAAAAAQBphwQAAQAAABoAAAAAAAAABQCaggUAAQAAAFwAAACdggUAAQAAAGQAAAAEkgoAAQAAAGwAAAAKkgUAAQAAAHQAAAB8kgcAKgAAAHwAAAAAAAAAAQAAAPoAAAAcAAAACgAAAP7///8DAAAAXgEAAAoAAABGVUpJRklMTQwAAAACAEAQCQABAAAAwP///0EQCQABAAAAAAAAAAAAAAA=' @{FNumber='f/2.8';ExposureTime='1/250 s';ExposureBias='-0.7 EV';FocalLength='35 mm';HighlightTone=([char]177+'0');ShadowTone='+4'}
Check-Exif '/+EAeEV4aWYAAElJKgAIAAAAAQBphwQAAQAAABoAAAAAAAAABACaggUAAQAAAFAAAACdggUAAQAAAFgAAAAEkgoAAQAAAGAAAAAKkgUAAQAAAGgAAAAAAAAAAQAAAPoAAAAcAAAACgAAAP7///8DAAAAXgEAAAoAAAA=' @{FNumber='f/2.8';ExposureTime='1/250 s';ExposureBias='-0.7 EV';FocalLength='35 mm';HighlightTone=$null;ShadowTone=$null}
