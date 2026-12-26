## 📘 Documentazione Concettuale – Funzione `script.fn_get_setup_status`

> **Ultimo aggiornamento**: 21 dicembre 2026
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
> * [dbops.vw_operatori_senza_emittente](/dbzero/dbops/views/vw_operatori_senza_emittente) — chi è da assegnare: la regola dei «non assegnati» sta qui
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
* **Non assegnati** — le persone da assegnare: quelle che mostra `dbops.vw_operatori_senza_emittente`. La regola è
  scritta solo nella vista, quindi il banner e il controllo danno sempre lo stesso numero.

⚠️ I non assegnati **non** sono la differenza fra operatori e assegnati. Un super admin senza azienda è fra gli
operatori ma non è da assegnare, perché le vede tutte; un utente tecnico nemmeno, perché la sua azienda la guarda
`dbops.vw_emittenti_non_serviti`.

La funzione è INVOKER: conta le vesti che chi la chiama può vedere. Legge `django.auth_user` da plpgsql, che si
risolve alla prima esecuzione e non alla creazione.

---

### Test

* `db/pgtap/script/test-fn-get-setup-status.sql` — le cinque chiavi ci sono; un operatore senza azienda entra nel conto
  e nella vista, e ne esce quando la riceve; il super admin, la veste scaduta e l'account spento non sono da assegnare.

---

### Note di migrazione

* 2026-04-08 — nasce col modello «operatore assegnato a un'azienda»: prima i super admin si riconoscevano da un
  ruolo di sistema della risorsa umana, poi da `script.fn_is_super_admin`.
* 2026-10-07 — un operatore conta se la sua veste è utilizzabile oggi, non più per «accesa + finestra di validità»
  ricopiati.
* 2026-12-21 — i non assegnati si contano dalla vista `dbops.vw_operatori_senza_emittente`: prima erano la differenza
  fra operatori e assegnati, e comprendevano super admin e utenti tecnici.

---

{% include-markdown "signature-core.md" %}
