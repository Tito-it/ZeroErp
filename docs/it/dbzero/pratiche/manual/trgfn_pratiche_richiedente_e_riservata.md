## 📘 Documentazione Concettuale – Funzione trigger `pratiche.trgfn_pratiche_richiedente_e_riservata`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica della richiesta
> * [pratiche.tipi_prestazione](/dbzero/pratiche/tabelle/tipi_prestazione) — dove si sceglie la riservatezza
>
> Approfondimento funzioni:
>
> * [script.fn_scope_pratica_riservata](/dbzero/script/funzioni/fn_scope_pratica_riservata) — la regola di chi legge
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

Alla nascita di una pratica scrive due colonne che poi non cambiano più:

* `richiedente_auth_user_id`, chi l'ha aperta: l'utente di sessione;
* `riservata`, copiata dal tipo di pratica.

⭐ **Il valore passato da chi scrive non conta**: nessuno apre una pratica a nome di un altro, né ne sceglie la riservatezza.
Senza un utente di sessione, come in un processo, il richiedente passato resta com'è.

Vale per ogni strada: il servizio, i verbi, la generazione da un flusso. Dopo la nascita le due colonne le ferma il lucchetto di
colonna, con `E_COLONNA_NON_MODIFICABILE`.

---

### Test

* `pratiche/test-richiesta-amministratore-riservatezza-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
