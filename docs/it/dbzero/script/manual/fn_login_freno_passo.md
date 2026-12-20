## 📘 Documentazione Concettuale – Funzione `script.fn_login_freno_passo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali_provenienze](/dbzero/config/tabelle/credenziali_provenienze) — il freno della coppia credenziale e macchina
> * [config.nomi_tentati_provenienze](/dbzero/config/tabelle/nomi_tentati_provenienze) — il freno della coppia nome tentato e macchina
>
> Approfondimento funzioni:
>
> * [script.fn_registra_tentativo_login](/dbzero/script/funzioni/fn_registra_tentativo_login) — la usa per le due coppie del login
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — la usa per il freno delle domande d'iscrizione
> * [script.fn_login_attesa_secondi](/dbzero/script/funzioni/fn_login_attesa_secondi) — la gemella per l'attesa

---

### 🎯 Scopo Principale

Dice come cambia il freno su una provenienza dopo un evento che conta: un accesso sbagliato da una macchina, o una domanda d'iscrizione accettata da un indirizzo IP.

---

### Il passo

* se il freno di prima era già finito, il conto **riparte da uno**;
* altrimenti il conto cresce di uno (una riga nuova parte da zero);
* alla soglia la provenienza è frenata da adesso per la durata data. Un evento mentre il freno è in corso lo **rinnova**.

Riceve tutto come argomenti, anche l'istante, la soglia e la durata, e non legge niente: ogni chiamante le passa dai
suoi parametri.

---

### ⭐ Una regola per tre freni

* Le due coppie del login (credenziale e macchina, nome inesistente e macchina): una regola scritta due volte prima o poi
  risponde in due modi, e qui la differenza direbbe a chi prova se il nome esiste.
* Il freno dell'iscrizione, coi parametri dell'iscrizione e la sua finestra: una riga ferma da più della finestra il
  chiamante la passa come nuova.

---

### Test

* `test-login-nome-inesistente-v1.sql` — il freno uguale per la credenziale e per il nome che non esiste.

---

### Note di migrazione

* 2026-09-25 — nasce, estratta dalla registrazione del tentativo quando il nome inesistente ha cominciato a contare.

---

{% include-markdown "signature-core.md" %}
