## 📘 Documentazione Concettuale – Funzione `script.fn_get_setup_status`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — le aziende attive contate
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti OPERATORE contate
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — l'assegnazione di un operatore alla sua azienda
>
> Approfondimento viste:
>
> * [dbops.vw_operatori_senza_emittente](/dbzero/dbops/views/vw_operatori_senza_emittente) — il controllo degli operatori senza azienda, con una regola diversa
>
> Approfondimento funzioni:
>
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando una veste conta
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — chi è super admin
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — chi è assegnato a un'azienda e chi è globale

---

### 🎯 Scopo Principale

Restituisce in un solo oggetto lo stato di setup fra operatori e aziende: quante aziende sono attive, quanti
operatori ci sono, quanti sono assegnati a un'azienda e quanti no. La legge il backend per il banner
dell'amministrazione degli operatori.

---

### Consiglia, non impone

Il banner usa il numero degli operatori non assegnati per suggerire all'amministratore di completare il setup:
nessuna operazione si blocca per questo numero.

---

### Che cosa conta

* **Aziende attive** — gli emittenti fiscali accesi.
* **Operatori** — le vesti OPERATORE utilizzabili oggi (`script.fn_veste_utilizzabile`) la cui credenziale Django
  è attiva.
* **Assegnati** — fra questi, quelli che hanno l'azienda in `config.user_emittenti_fiscali`.
* **Super admin globali** — fra questi, quelli senza azienda che sono super admin (`script.fn_is_super_admin`).
* **Non assegnati** — la differenza fra operatori e assegnati, mai sotto zero.

La funzione è INVOKER: conta le vesti che chi la chiama può vedere. Legge `django.auth_user` da plpgsql, che si
risolve alla prima esecuzione e non alla creazione.

---

### ⚠️ Che cosa oggi non copre

* I non assegnati comprendono i super admin globali: un super admin non ha un'azienda perché le vede tutte, e il
  banner lo conta fra gli operatori da assegnare, mentre il controllo `dbops.vw_operatori_senza_emittente` lo
  esclude. Il numero mostrato dal banner è quindi più alto delle persone da assegnare.
* Fra gli operatori contati ci sono anche gli utenti tecnici dei processi automatici (vesti OPERATORE con il flag
  `tecnica`), che non sono persone da assegnare dal banner.
* Banner e controllo degli operatori senza azienda usano due regole diverse per la stessa domanda.

---

### Test

* `db/pgtap/script/test-fn-get-setup-status.sql` — le cinque chiavi ci sono, le aziende attive non sono negative,
  i non assegnati sono la differenza fra operatori e assegnati; gira nel contesto dell'applicazione, con la RLS.

---

### Note di migrazione

* 2026-04-08 — nasce col modello «operatore assegnato a un'azienda»: prima i super admin si riconoscevano da un
  ruolo di sistema della risorsa umana, poi da `script.fn_is_super_admin`.
* 2026-10-07 — un operatore conta se la sua veste è utilizzabile oggi, non più per «accesa + finestra di validità»
  ricopiati.

---

{% include-markdown "signature-core.md" %}
