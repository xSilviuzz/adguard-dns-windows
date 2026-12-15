# 🛡️ AdGuard DNS Auto-Configurator (Windows 10 / 11)

Script `.bat` pronto all'uso per configurare **AdGuard DNS** su Windows 10 e Windows 11 in pochi secondi, senza dover modificare manualmente le impostazioni di rete.

## ✨ Cosa fa

- **Compatibile con Windows 10 e Windows 11:** rileva automaticamente la versione del sistema.
- **DNS-over-HTTPS (DoH) automatico su Windows 11:** attiva la crittografia nativa delle richieste DNS.
- **IPv4 + IPv6:** configura entrambi i protocolli (IPv6 solo se attivo sulla scheda di rete).
- **Sicuro per VPN e VM:** esclude automaticamente schede virtuali (WireGuard, OpenVPN, Tailscale, WSL, Hyper-V, VMware, VirtualBox).
- **Menu interattivo:**
  1. **AdGuard DNS Standard** (blocca pubblicità, tracker e phishing)
  2. **AdGuard DNS Protezione Famiglia** (blocca anche contenuti per adulti + Safe Search)
  3. **Ripristina DNS Automatici (DHCP)** per tornare alle impostazioni del router
  4. **Verifica stato DNS attuale**

## 📥 Come usarlo

1. Scarica il file `AdGuard_DNS_Win10_Win11.bat` dalla sezione **Releases** a destra (oppure cliccando sul file e poi sull'icona di download).
2. Fai doppio clic sul file.
   - *Se compare l'avviso blu "PC protetto da Windows" (SmartScreen):* clicca su **Ulteriori informazioni** → **Esegui comunque**.
3. Accetta la richiesta dei permessi di Amministratore cliccando **Sì**.
4. Premi **`1`** per attivare AdGuard DNS Standard (o scegli un'altra opzione dal menu).

## 🌐 Verifica e nota sui browser

Puoi verificare che i DNS siano attivi dalla pagina ufficiale di test: [adguard.com/en/test.html](https://adguard.com/en/test.html).

Se su **Chrome, Edge o Firefox** vedi ancora pubblicità, apri le impostazioni di sicurezza del browser e assicurati che la voce **"Usa DNS sicuro"** sia impostata su **"Usa il provider di servizi attuale"** (altrimenti il browser ignora i DNS configurati su Windows).
