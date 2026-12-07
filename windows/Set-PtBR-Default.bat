@echo off
REM Define pt-BR (ABNT2) como idioma de entrada PADRAO, mantendo en-US
REM como idioma secundario e o idioma de EXIBICAO do Windows em ingles.
REM Atalho Ctrl+Shift continua configurado para alternar entre eles.
REM
REM IMPORTANTE: depois de rodar, faca logoff/login ou reinicie o PC.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$usKeyboard = '0409:00000409';" ^
    "$abnt2Keyboard = '0416:00010416';" ^
    "$list = Get-WinUserLanguageList;" ^
    "$enUS = $list | Where-Object LanguageTag -eq 'en-US';" ^
    "if (-not $enUS) { $enUS = (New-WinUserLanguageList -Language 'en-US')[0]; $list.Add($enUS); $enUS = $list | Where-Object LanguageTag -eq 'en-US' };" ^
    "$enUS.InputMethodTips.Clear(); $enUS.InputMethodTips.Add($usKeyboard);" ^
    "$ptBR = $list | Where-Object LanguageTag -eq 'pt-BR';" ^
    "if (-not $ptBR) { $ptBR = (New-WinUserLanguageList -Language 'pt-BR')[0]; $list.Add($ptBR); $ptBR = $list | Where-Object LanguageTag -eq 'pt-BR' };" ^
    "$ptBR.InputMethodTips.Clear(); $ptBR.InputMethodTips.Add($abnt2Keyboard);" ^
    "$ordered = @($ptBR) + @($enUS);" ^
    "Set-WinUserLanguageList -LanguageList $ordered -Force;" ^
    "Set-WinUILanguageOverride -Language en-US;" ^
    "$togglePath = 'HKCU:\Keyboard Layout\Toggle';" ^
    "if (-not (Test-Path $togglePath)) { New-Item -Path $togglePath -Force | Out-Null };" ^
    "New-ItemProperty -Path $togglePath -Name 'Language Hotkey' -Value '2' -PropertyType String -Force | Out-Null;" ^
    "New-ItemProperty -Path $togglePath -Name 'Layout Hotkey' -Value '2' -PropertyType String -Force | Out-Null;" ^
    "Write-Host '';" ^
    "Write-Host 'Configuracao aplicada. pt-BR (ABNT2) agora e o idioma de entrada padrao.' -ForegroundColor Green;" ^
    "foreach ($l in (Get-WinUserLanguageList)) { Write-Host ('  Idioma: ' + $l.LanguageTag); foreach ($ime in $l.InputMethodTips) { Write-Host ('    Teclado: ' + $ime) } };" ^
    "Write-Host '';" ^
    "Write-Host 'IMPORTANTE: faca logoff/login ou reinicie o PC para valer.' -ForegroundColor Yellow"

pause
