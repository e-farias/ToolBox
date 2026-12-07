@echo off
setlocal
:: ============================================================
::  Reparar-Bluetooth.bat  -  scr1pt
::  Corrige "Bluetooth sumiu" quando o radio aparece como
::  "Unknown USB Device (Device Descriptor Request Failed)".
:: ============================================================

:: --- Auto-elevacao para Administrador ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Solicitando privilegios de administrador...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo ============================================
echo    REPARO DE BLUETOOTH
echo ============================================
echo.

echo [1/5] Reescaneando dispositivos de hardware...
pnputil /scan-devices
echo.

echo [2/5] Configurando o servico Bluetooth Support Service...
sc config bthserv start= demand
net start bthserv
echo.

echo [3/5] Desativando a suspensao seletiva de USB...
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /S SCHEME_CURRENT
echo.

echo [4/5] Removendo dispositivos USB com falha para reinstalar...
powershell -NoProfile -Command "$d = Get-PnpDevice | Where-Object { $_.FriendlyName -like '*Device Descriptor Request Failed*' -or $_.FriendlyName -like '*Unknown USB Device*' }; if ($d) { foreach ($x in $d) { Write-Host ('  Removendo: ' + $x.FriendlyName); pnputil /remove-device \"$($x.InstanceId)\" } } else { Write-Host '  Nenhum dispositivo com falha encontrado agora.' }"
echo.

echo [5/5] Reescaneando novamente para reinstalar...
pnputil /scan-devices
echo.

echo ============================================
echo    Concluido.
echo.
echo    Abra Configuracoes ^> Bluetooth e dispositivos
echo    e veja se o botao de Bluetooth voltou.
echo.
echo    Se NAO voltar: desligue o PC completamente
echo    (Desligar, nao Reiniciar), tire da tomada
echo    por 30 segundos, religue e teste de novo.
echo ============================================
echo.
pause
