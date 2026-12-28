# Define URL and path
$imageUrl = "https://soggy.cat/img/soggycat.jpg"
$jpgPath  = "$env:USERPROFILE\Pictures\downloaded_wallpaper.jpg"

# Download the .jpg image
Invoke-WebRequest -Uri $imageUrl -OutFile $jpgPath

# Set the .jpg as your wallpaper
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
