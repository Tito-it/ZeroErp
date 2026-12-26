## 📘 Documentazione Concettuale – Funzione `script.fn_identita_super_admin_senza_scadenza`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings) — il legame col profilo SUPER_ADMIN
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — il blocco della credenziale
>
> Approfondimento funzioni:
>
> * [script.fn_check_almeno_un_super_admin_attivo](/dbzero/script/funzioni/fn_check_almeno_un_super_admin_attivo) — esiste almeno un'identità così?
> * [script.fn_check_ultimo_super_admin_attivo](/dbzero/script/funzioni/fn_check_ultimo_super_admin_attivo) — questo utente è l'unico?
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — la veste utilizzabile oggi
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — l'anti-lockout dei super admin
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — veste, rapporto e credenziale

---

### 🎯 Scopo Principale

Dice se un'identità è un super admin che non scade: è la regola dell'anti-lockout, per cui il sistema deve avere
sempre almeno un amministratore così.

---

### Le condizioni

Un'identità è «super admin senza scadenza» se tutte queste cose sono vere:

| Condizione | Perché |
| --- | --- |
| ha un legame attivo verso un profilo `SUPER_ADMIN` attivo | è un amministratore |
| è una veste OPERATORE utilizzabile oggi (`script.fn_veste_utilizzabile`) | entra oggi |
| la veste non ha data di fine | domani entra ancora |
| il rapporto della sua risorsa umana non ha data di fine | la fine del rapporto chiude l'accesso |
| la credenziale non è bloccata dall'amministratore | un amministratore bloccato non entra |

Legami, profili e credenziali non hanno date: la scadenza sta solo su veste e rapporto. La funzione ragiona per
identità, non per credenziale, perché i guard su veste e rapporto lavorano su righe.

---

### ⭐ «Senza scadenza», non «attivo»

I guard dell'anti-lockout scattano su una scrittura: spegnere una veste, togliere un legame, bloccare una credenziale.
Una data che passa non scrive niente: se tutti gli amministratori avessero una data di fine, il giorno dopo l'ultima
il sistema resterebbe senza, e nessun guard lo vedrebbe. La garanzia si chiede quindi sulla scrittura che mette la
data di fine: si può dare una data di fine a un amministratore solo finché ne resta un altro che non scade.

---

### Chi la usa

* `script.fn_check_almeno_un_super_admin_attivo`, che la chiamano i guard su legame, veste, rapporto e credenziale;
* `script.fn_check_ultimo_super_admin_attivo`, che spegne le azioni del drawer operatore e rifiuta le scritture
  sull'ultimo amministratore.

---

### Test

* `db/pgtap/anagrafiche/test-super-admin-senza-scadenza-v1.sql` — le condizioni della tabella e i guard che le
  usano.

---

### Note di migrazione

* 2026-10-07 — nasce come regola unica: prima le due funzioni di controllo avevano ciascuna i propri filtri, e non
  coincidevano (una guardava le date della veste, l'altra no).

---

{% include-markdown "signature-core.md" %}
