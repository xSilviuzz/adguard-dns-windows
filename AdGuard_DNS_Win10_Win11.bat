@echo off
chcp 65001 >nul
title Configuratore AdGuard DNS - Windows 10 / 11
color 0A

:: ============================================================================
:: Configuratore automatico AdGuard DNS per Windows 10 e Windows 11
:: - Richiede automaticamente i permessi di Amministratore
:: - Configura IPv4 e IPv6 (solo se IPv6 risulta attivo sulla scheda)
:: - Attiva automaticamente DNS-over-HTTPS (DoH) su Windows 11
:: - Esclude schede virtuali/VPN (WSL, Hyper-V, WireGuard, OpenVPN, ecc.)
:: ============================================================================

:: Controllo privilegi di Amministratore
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo Richiesta permessi di Amministratore in corso...
    set "SCRIPT_PATH=%~f0"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Start-Process -FilePath $env:SCRIPT_PATH -Verb RunAs } catch { exit 1 }"
    exit /b
)

:MENU
cls
echo ====================================================================
echo            CONFIGURATORE ADGUARD DNS (Windows 10 e 11)
echo ====================================================================
echo.
echo   [1] Attiva AdGuard DNS Standard (Consigliato)
echo       Blocca annunci pubblicitari, tracker e siti di phishing
echo.
echo   [2] Attiva AdGuard DNS Protezione Famiglia
echo       Blocca annunci, tracker e contenuti per adulti (Safe Search)
echo.
echo   [3] Ripristina DNS Automatici (DHCP)
echo       Torna alle impostazioni predefinite del router/operatore
echo.
echo   [4] Verifica stato DNS attuale
echo.
echo   [0] Esci
echo.
echo ====================================================================
echo.
choice /c 12340 /n /m "Premi un tasto [1, 2, 3, 4 oppure 0 per uscire]: "

if errorlevel 5 exit /b 0
if errorlevel 4 goto :CHECK_DNS
if errorlevel 3 goto :RESET_DNS
if errorlevel 2 goto :SET_FAMILY
if errorlevel 1 goto :SET_STANDARD
goto :MENU

:SET_STANDARD
set "MODE_NAME=AdGuard DNS Standard"
set "DNS_V4_1=94.140.14.14"
set "DNS_V4_2=94.140.15.15"
set "DNS_V6_1=2a10:50c0::ad1:ff"
set "DNS_V6_2=2a10:50c0::ad2:ff"
set "DOH_URL=https://dns.adguard-dns.com/dns-query"
goto :APPLY_DNS

:SET_FAMILY
set "MODE_NAME=AdGuard DNS Protezione Famiglia"
set "DNS_V4_1=94.140.14.15"
set "DNS_V4_2=94.140.15.16"
set "DNS_V6_1=2a10:50c0::bad1:ff"
set "DNS_V6_2=2a10:50c0::bad2:ff"
set "DOH_URL=https://family.adguard-dns.com/dns-query"
goto :APPLY_DNS

:APPLY_DNS
cls
echo ====================================================================
echo   Applicazione in corso: %MODE_NAME%
echo ====================================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='SilentlyContinue'; $v4=@($env:DNS_V4_1,$env:DNS_V4_2); $v4v6=@($env:DNS_V4_1,$env:DNS_V4_2,$env:DNS_V6_1,$env:DNS_V6_2); if (Get-Command Add-DnsClientDohServerAddress -ErrorAction SilentlyContinue) { Write-Host '[Windows 11] Configurazione DNS crittografato (DoH)...' -ForegroundColor Cyan; foreach ($ip in $v4v6) { try { if (Get-DnsClientDohServerAddress -ServerAddress $ip -ErrorAction SilentlyContinue) { Set-DnsClientDohServerAddress -ServerAddress $ip -DohTemplate $env:DOH_URL -AllowFallbackToUdp $true -AutoUpgrade $true -ErrorAction Stop } else { Add-DnsClientDohServerAddress -ServerAddress $ip -DohTemplate $env:DOH_URL -AllowFallbackToUdp $true -AutoUpgrade $true -ErrorAction Stop } } catch {} }; Write-Host '  [OK] Crittografia DNS-over-HTTPS (DoH) attivata.' -ForegroundColor Green } else { Write-Host '[Windows 10] Configurazione compatibile attiva (IPv4/IPv6 standard).' -ForegroundColor Yellow }; Write-Host ''; Write-Host 'Ricerca schede di rete...' -ForegroundColor Cyan; $exclude='Virtual|VPN|WireGuard|OpenVPN|TAP-|Tailscale|ZeroTier|WSL|Hyper-V|VMware|VirtualBox|Loopback|Bluetooth|Npcap|Wintun'; $adapters=Get-NetAdapter | Where-Object { $_.Status -ne 'Disabled' -and ($_.HardwareInterface -eq $true -or $_.Status -eq 'Up') -and $_.InterfaceDescription -notmatch $exclude }; if (-not $adapters) { $adapters=Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notmatch 'Loopback|Bluetooth' } }; if (-not $adapters) { Write-Host '  [!] Nessuna scheda di rete compatibile trovata.' -ForegroundColor Red; exit 1 }; foreach ($a in $adapters) { $b=Get-NetAdapterBinding -Name $a.Name -ComponentID 'ms_tcpip6' -ErrorAction SilentlyContinue; $v6On=($b -and $b.Enabled); try { if ($v6On) { Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $v4v6 -ErrorAction Stop; Write-Host ('  [OK] ' + $a.Name + ' (' + $a.Status + ') -> IPv4 + IPv6 configurati') -ForegroundColor Green } else { Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $v4 -ErrorAction Stop; Write-Host ('  [OK] ' + $a.Name + ' (' + $a.Status + ') -> IPv4 configurato') -ForegroundColor Green } } catch { try { Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $v4 -ErrorAction Stop; Write-Host ('  [OK] ' + $a.Name + ' (' + $a.Status + ') -> IPv4 configurato') -ForegroundColor Green } catch { Write-Host ('  [!] Impossibile configurare ' + $a.Name) -ForegroundColor Red } } }"

echo.
echo Pulizia cache DNS di Windows...
ipconfig /flushdns >nul 2>&1
echo   [OK] Cache DNS svuotata.
echo.
echo Verifica connessione tramite i nuovi DNS...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { $r = Resolve-DnsName -Name 'adguard.com' -Type A -QuickTimeout -ErrorAction Stop; Write-Host '  [OK] Risoluzione DNS funzionante!' -ForegroundColor Green } catch { Write-Host '  [!] Test non riuscito (verifica la connessione Internet o attendi qualche secondo).' -ForegroundColor Yellow }"

echo.
echo ====================================================================
echo   Configurazione completata!
echo   Nota: se usi Chrome/Edge/Firefox, verifica che il "DNS sicuro"
echo   del browser sia impostato su "Usa provider attuale del sistema".
echo ====================================================================
echo.
pause
goto :MENU

:RESET_DNS
cls
echo ====================================================================
echo   Ripristino DNS Automatici (DHCP) in corso...
echo ====================================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$exclude='Virtual|VPN|WireGuard|OpenVPN|TAP-|Tailscale|ZeroTier|WSL|Hyper-V|VMware|VirtualBox|Loopback|Bluetooth|Npcap|Wintun'; $adapters=Get-NetAdapter | Where-Object { $_.Status -ne 'Disabled' -and ($_.HardwareInterface -eq $true -or $_.Status -eq 'Up') -and $_.InterfaceDescription -notmatch $exclude }; if (-not $adapters) { $adapters=Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notmatch 'Loopback|Bluetooth' } }; foreach ($a in $adapters) { try { Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ResetServerAddresses -ErrorAction Stop; Write-Host ('  [OK] ' + $a.Name + ' -> Ripristinato su Automatico (DHCP)') -ForegroundColor Green } catch { Write-Host ('  [!] Impossibile ripristinare ' + $a.Name) -ForegroundColor Red } }"

echo.
echo Pulizia cache DNS di Windows...
ipconfig /flushdns >nul 2>&1
echo   [OK] Cache DNS svuotata.
echo.
echo ====================================================================
echo   Ripristino completato!
echo ====================================================================
echo.
pause
goto :MENU

:CHECK_DNS
cls
echo ====================================================================
echo   Stato attuale dei DNS sulle schede di rete
echo ====================================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$exclude='Virtual|VPN|WireGuard|OpenVPN|TAP-|Tailscale|ZeroTier|WSL|Hyper-V|VMware|VirtualBox|Loopback|Bluetooth|Npcap|Wintun'; $adapters=Get-NetAdapter | Where-Object { $_.Status -ne 'Disabled' -and ($_.HardwareInterface -eq $true -or $_.Status -eq 'Up') -and $_.InterfaceDescription -notmatch $exclude }; foreach ($a in $adapters) { Write-Host ('Scheda: ' + $a.Name + ' [' + $a.Status + ']') -ForegroundColor Cyan; $v4=(Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses; $v6=(Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv6 -ErrorAction SilentlyContinue).ServerAddresses; Write-Host ('  IPv4: ' + $(if ($v4) { $v4 -join ', ' } else { 'Nessuno / Automatico' })); Write-Host ('  IPv6: ' + $(if ($v6) { $v6 -join ', ' } else { 'Nessuno / Automatico' })); Write-Host '' }; if (Get-Command Get-DnsClientDohServerAddress -ErrorAction SilentlyContinue) { $doh=Get-DnsClientDohServerAddress | Where-Object { $_.DohTemplate -like '*adguard*' }; if ($doh) { Write-Host 'DNS-over-HTTPS (DoH) Windows 11: ATTIVO per AdGuard' -ForegroundColor Green } else { Write-Host 'DNS-over-HTTPS (DoH) Windows 11: Non configurato per AdGuard' -ForegroundColor Yellow } }"

echo.
pause
goto :MENU