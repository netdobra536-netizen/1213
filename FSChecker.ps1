[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
chcp 65001 > $null
Clear-Host
$OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "SilentlyContinue"

$C1 = [char]27 + "[38;5;129m" 
$C2 = [char]27 + "[38;5;93m"  
$C3 = [char]27 + "[38;5;57m"  
$G  = [char]27 + "[38;5;118m" 
$GL = [char]27 + "[38;5;136m" 
$CYN = [char]27 + "[38;5;51m" 
$R  = [char]27 + "[0m"        
$RED = [char]27 + "[38;5;196m" 
$ORG = [char]27 + "[38;5;208m" 

$f1 = @"
    __                ___          
   / /  ___  ___ ____/ (_)__  ___ _
  / /__/ _ \/ _ `/ _  / / _ \/ _ `/
 /____/\___/\_,_/\_,_/_/_//_/\_, / 
                            /___/  
"@
$f2 = @"
    __                ___            
   / /  ___  ___ ____/ (_)__  ___ _  
  / /__/ _ \/ _ `/ _  / / _ \/ _ `/  
 /____/\___/\_,_/\_,_/_/_//_/\_, (_) 
                            /___/    
"@
$f3 = @"
    __                ___                
   / /  ___  ___ ____/ (_)__  ___ _      
  / /__/ _ \/ _ `/ _  / / _ \/ _ `/ _    
 /____/\___/\_,_/\_,_/_/_//_/\_, (_|_) 
                            /___/        
"@
$f4 = @"
    __                ___                  
   / /  ___  ___ ____/ (_)__  ___ _        
  / /__/ _ \/ _ `/ _  / / _ \/ _ `/ _ _    
 /____/\___/\_,_/\_,_/_/_//_/\_, (_|_|_) 
                            /___/          
"@

Write-Host -NoNewline ([char]27 + "[?25l")
$frames = @($f1, $f2, $f3, $f4)
for ($i = 1; $i -le 2; $i++) {
    foreach ($frame in $frames) {
        Write-Host -NoNewline ([char]27 + "[H")
        $lines = $frame -split "`r?`n"
        Write-Host "`n"
        Write-Host ($C1 + $lines[1])
        Write-Host ($C1 + $lines[2])
        Write-Host ($C2 + $lines[3])
        Write-Host ($C2 + $lines[4])
        Write-Host ($C3 + $lines[5] + $R)
        Start-Sleep -Milliseconds 400
    }
}
Write-Host -NoNewline ([char]27 + "[?25h"); Clear-Host

Write-Host "$C1  ______  _____       _____ _                _              $R"
Write-Host "$C1 |  ____|/ ____|     / ____| |              | |             $R"
Write-Host "$C2 | |__  | (___      | |    | |__   ___  ___| | _____ _ __ $R"
Write-Host "$C2 |  __|  \___ \     | |    | '_ \ / _ \/ __| |/ / _ \ '__|$R"
Write-Host "$C3 | |     ____) |    | |____| | | |  __/ (__|  <  __/ |   $R"
Write-Host "$C3 |_|    |_____/      \_____|_| |_|\___|\___|_|\_\___|_|   $R"
Write-Host "`n               $($GL)Developers: op4ox, net_dobra$R`n"

Write-Host ($C1 + "--- [ СИСТЕМА ] ---" + $R)
$os = Get-CimInstance Win32_OperatingSystem
Write-Host "    Username:     $env:USERNAME" -ForegroundColor White
Write-Host "    OS:           $($os.Caption)" -ForegroundColor White
Write-Host "    Boot Time:    $($os.LastBootUpTime.ToString('yyyy-MM-dd HH:mm:ss'))" -ForegroundColor White
Write-Host "    Current Time: $(Get-Date -Format 'dd.MM.yyyy HH:mm:ss')" -ForegroundColor White

Write-Host "`n" + ($C2 + "--- [ КОРЗИНА ] ---" + $R)
Write-Host "    Показать файлы? (1 - Да / 2 - Нет): " -NoNewline -ForegroundColor White
if ((Read-Host) -eq "1") {
    $sh = New-Object -ComObject Shell.Application
    $bin = $sh.NameSpace(0x0a)
    $items = $bin.Items()
    if ($items.Count -gt 0) {
        Write-Host "`n    " + ("Дата удаления".PadRight(20) + "Имя файла").ToUpper() -ForegroundColor $GL
        foreach ($i in $items) { Write-Host "    $($bin.GetDetailsOf($i, 2).PadRight(20)) $($i.Name)" -ForegroundColor White }
    } else { Write-Host "    Корзина пуста." -ForegroundColor $G }
}

Write-Host "`n" + ($C1 + "--- [ BAM ] ---" + $R)
function Get-Signature {
    param ([string]$FilePath)
    if (Test-Path -PathType "Leaf" -Path $FilePath) {
        $Authenticode = (Get-AuthenticodeSignature -FilePath $FilePath -ErrorAction SilentlyContinue).Status
        return if ($Authenticode -eq "Valid") { "Valid Signature" } else { "Invalid Signature" }
    } else { return "File Not Found" }
}

$Users = foreach($ii in ("bam", "bam\State")) {
    Get-ChildItem -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$($ii)\UserSettings\" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty PSChildName
}

if ($Users) {
    Write-Host ("    " + $CYN + "Time".PadRight(20) + "Application".PadRight(30) + "Signature".PadRight(25) + "Path" + $R)
    Write-Host ("    " + $CYN + "----".PadRight(20) + "-----------".PadRight(30) + "---------".PadRight(25) + "----" + $R)
    $BamList = @()
    foreach ($Sid in $Users) {
        foreach($rp in @("HKLM:\SYSTEM\CurrentControlSet\Services\bam\","HKLM:\SYSTEM\CurrentControlSet\Services\bam\state\")) {
            $path = "$($rp)UserSettings\$Sid"
            if (Test-Path $path) {
                $Props = Get-ItemProperty -Path $path
                foreach ($prop in $Props.PSObject.Properties) {
                    if ($prop.Name -match "\\Device\\HarddiskVolume") {
                        $Val = $prop.Value
                        if ($Val.length -eq 24) {
                            $Hex = [System.BitConverter]::ToString($Val[7..0]) -replace "-",""
                            $dt = [DateTime]::FromFileTimeUtc([Convert]::ToInt64($Hex, 16))
                            $cleanPath = $prop.Name -replace "^\\Device\\HarddiskVolume\d+", "C:"
                            $BamList += [PSCustomObject]@{ 'Time' = $dt.ToString("dd.MM.yy HH:mm"); 'App' = Split-Path $cleanPath -Leaf; 'Sig' = Get-Signature -FilePath $cleanPath; 'Path' = $cleanPath; 'Sort' = $dt }
                        }
                    }
                }
            }
        }
    }
    $FinalBam = $BamList | Where-Object { $_.Sig -ne "Valid Signature" } | Sort-Object Sort -Descending
    $count = 0
    foreach ($entry in $FinalBam) {
        $count++
        $color = if ($entry.Sig -match "Invalid") { $RED } else { $ORG }
        Write-Host "    $($color)$($entry.Time.PadRight(20)) $($entry.App.PadRight(30)) $($entry.Sig.PadRight(25)) $($entry.Path)$R"
        if ($count % 10 -eq 0 -and $count -ne $FinalBam.Count) {
            Write-Host "    $CYN------------------------------------------------------------------------------------------------------------$R"
        }
    }
}

Write-Host "`n" + ($C2 + "--- [ INJGEN ] ---" + $R)
if (-not (Test-Path "InjGen.exe")) { 
    Invoke-WebRequest -Uri "https://raw.githubusercontent.com/koras5880-alt/injgen/refs/heads/main/InjGen.exe" -OutFile "InjGen.exe" 
    Unblock-File "InjGen.exe"
}
& ".\InjGen.exe"

$Utils = @(
    @{ Name = "USBDriveLog"; Path = "USBDriveLog.exe"; URL = "https://raw.githubusercontent.com/netdobra536-netizen/usb/refs/heads/main/USBDriveLog.exe" }
    @{ Name = "JournalTrace"; Path = "JournalTrace.exe"; URL = "https://github.com/ponei/JournalTrace/releases/latest/download/JournalTrace.exe" }
    @{ Name = "ShellBags"; Path = "ShellBagAnalyzerCleaner.exe"; URL = "https://privazer.com/ru/shellbag_analyzer_cleaner.exe" }
    @{ Name = "Everything"; Path = "Everything.exe"; URL = "https://raw.githubusercontent.com/koras5880-alt/everything/refs/heads/main/Everything.exe"; Conf = "https://cdn.discordapp.com/attachments/1489903605136756857/1489903679707283659/Eveything1.5a.txt" }
)

foreach ($u in $Utils) {
    Write-Host "`n" + ($C3 + "--- [ $($u.Name) ] ---" + $R)
    if (Test-Path $u.Path) { if ((Get-Item $u.Path).Length -lt 10kb) { Remove-Item $u.Path -Force } }
    if (-not (Test-Path $u.Path)) { Invoke-WebRequest -Uri $u.URL -OutFile $u.Path -UserAgent "Mozilla/5.0"; Unblock-File $u.Path }
    if ($u.Name -eq "Everything") { Invoke-WebRequest -Uri $u.Conf -OutFile "Everything.ini" }
    try { Start-Process ".\$($u.Path)"; Write-Host "    [+] Okey" -ForegroundColor $G } catch { Write-Host "    [-] Error" -ForegroundColor $RED }
}

Write-Host "`n" + ($C1 + "--- [ ЛОГИ MINECRAFT ] ---" + $R)
$latestLog = "C:\Users\$env:USERNAME\AppData\Roaming\.minecraft\logs\latest.log"
if (Test-Path $latestLog) {
    Start-Process "notepad.exe" $latestLog
    Start-Sleep -Milliseconds 800
    $wshell = New-Object -ComObject WScript.Shell
    if ($wshell.AppActivate("latest.log") -or $wshell.AppActivate("Блокнот")) {
        $wshell.SendKeys("^f"); Start-Sleep -Milliseconds 300
        $wshell.SendKeys("Connecting to"); $wshell.SendKeys("{ENTER}")
    }
}

Write-Host "`n" + ($G + "[!] Bye!." + $R)
while($true) { Start-Sleep 1 }