## 📘 Documentazione Concettuale – Funzione `script.fn_has_identita_attiva`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti della credenziale
>
> Approfondimento funzioni:
>
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — la regola «utilizzabile oggi», per una veste
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — uno dei risolutori che la usano come cancello
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — vesti e ruoli applicativi
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena dei permessi effettivi

---

### 🎯 Scopo Principale

Dice se una credenziale ha, fra le sue vesti, una veste del ruolo applicativo dato che sia utilizzabile oggi.

---

### Per credenziale e tipo, non per veste

«Utilizzabile oggi» non si scrive qui: lo decide `script.fn_veste_utilizzabile` per ogni veste (accesa e nelle sue
date, soggetto attivo e, per l'operatore umano, rapporto attivo e nelle sue date). Questa funzione fa un'altra
domanda: c'è almeno una veste così, di quel tipo, per quella credenziale?

Con una credenziale NULL la risposta è `false`: il cancello resta chiuso.

La funzione è INVOKER e passa da `script.fn_veste_utilizzabile`, che legge le vesti con la visibilità di chi chiama.

---

### Chi la usa

È il cancello della veste OPERATORE all'inizio della risoluzione dei permessi:

* `script.fn_resolve_livello_area`;
* `script.fn_get_permessi_effettivi_oggetti` e `script.fn_get_permessi_effettivi_azioni`;
* `script.fn_get_user_permissions_map`;
* `script.fn_get_emittenti_scope_pk_ids`.

Il parametro del ruolo applicativo lascia la funzione usabile per altri tipi di veste, ma oggi tutti i chiamanti
chiedono OPERATORE.

---

### Note di migrazione

* 2026-04-19 — nasce per togliere lo stesso controllo ripetuto in una decina di funzioni di permesso e di perimetro.
* 2026-10-07 — «utilizzabile» passa da `script.fn_veste_utilizzabile`: prima qui c'erano solo l'accensione e le date
  della veste.

---

{% include-markdown "signature-core.md" %}
