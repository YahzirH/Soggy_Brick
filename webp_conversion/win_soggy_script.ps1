# Define URLs and paths
$imageUrl = "https://example.com"
$webpPath = "$env:USERPROFILE\Pictures\temp_wallpaper.webp"
$jpgPath  = "$env:USERPROFILE\Pictures\downloaded_wallpaper.jpg"

# Download the .webp image
Invoke-WebRequest -Uri $imageUrl -OutFile $webpPath

# Convert .webp to .jpg using built-in Windows imaging APIs
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
Function Await($WinRtTask, $ResultType) {
    $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)
    $netTask = $asTask.Invoke($null, @($WinRtTask))
    $netTask.Wait(-1) | Out-Null
    $netTask.Result
}

[Windows.Storage.StorageFile, Windows.Storage, ContentType=WindowsRuntime] | Out-Null
[Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics, ContentType=WindowsRuntime] | Out-Null
[Windows.Graphics.Imaging.BitmapEncoder, Windows.Graphics, ContentType=WindowsRuntime] | Out-Null

$file    = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($webpPath)) ([Windows.Storage.StorageFile])
$stream  = Await ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
$decoder = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])

$outFile   = Await ((Await ([Windows.Storage.StorageFolder]::GetFolderFromPathAsync("$env:USERPROFILE\Pictures")) ([Windows.Storage.StorageFolder])).CreateFileAsync("downloaded_wallpaper.jpg", [Windows.Storage.CreationCollisionOption]::ReplaceExisting)) ([Windows.Storage.StorageFile])
$outStream = Await ($outFile.OpenAsync([Windows.Storage.FileAccessMode]::ReadWrite)) ([Windows.Storage.Streams.IRandomAccessStream])
$encoder   = Await ([Windows.Graphics.Imaging.BitmapEncoder]::CreateAsync([Windows.Graphics.Imaging.BitmapEncoder]::JpegEncoderId, $outStream)) ([Windows.Graphics.Imaging.BitmapEncoder])

$pixelData = Await ($decoder.GetPixelDataAsync()) ([Windows.Graphics.Imaging.PixelDataProvider])
$encoder.SetPixelData($decoder.BitmapPixelFormat, $decoder.BitmapAlphaMode, $decoder.PixelWidth, $decoder.PixelHeight, $decoder.DpiX, $decoder.DpiY, $pixelData.DetachPixelData())
Await ($encoder.FlushAsync()) ([Windows.Foundation.IAsyncAction])

$stream.Dispose()
$outStream.Dispose()

# Set the converted .jpg as your wallpaper
$code = @"
using System;
using System.Runtime.InteropServices;

public class Wallpaper {
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@

Add-Type -TypeDefinition $code -Language CSharp
[Wallpaper]::SystemParametersInfo(20, 0, $jpgPath, 3)

