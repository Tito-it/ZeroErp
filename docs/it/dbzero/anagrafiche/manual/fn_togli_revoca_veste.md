## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_togli_revoca_veste`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — il segno della revoca
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_emetti_invito_veste](/dbzero/anagrafiche/funzioni/fn_emetti_invito_veste) — il nuovo invito, da cui ci arriva l'applicazione
> * [script.fn_riattiva_utente_tecnico](/dbzero/script/funzioni/fn_riattiva_utente_tecnico) — la riattivazione di un utente tecnico
> * [anagrafiche.fn_guard_gestione_veste](/dbzero/anagrafiche/funzioni/fn_guard_gestione_veste) — il permesso sulla veste
> * [script.fn_url_porta_principale](/dbzero/script/funzioni/fn_url_porta_principale) — la porta da cui parte il link
> * [anagrafiche.trgfn_identita_digitali_guard_revoca](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_revoca) — chi legge il segno, con la stessa quaterna
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la revoca e il nuovo invito

---

### 🎯 Scopo Principale

`anagrafiche.fn_togli_revoca_veste` toglie il segno della revoca da tutte le vesti della quaterna di una veste
(credenziale, ruolo d'impresa, tipo, azienda) e rende se ne ha tolto almeno uno. La veste resta spenta.

---

### Il segno si toglie dalla quaterna, non dalla riga

Il guard della revoca legge il segno su tutta la quaterna: basta una veste revocata per tenere spente le altre.
Togliere il segno dalla sola riga invitata lascerebbe il link senza effetto. Per questo la funzione lo toglie da
tutte le righe della quaterna, con la stessa regola del guard: l'azienda conta anche quando è vuota, e la revoca su
un'azienda non si toglie da un'altra.

---

### Riservata, ma col permesso

L'applicazione non la esegue: ci arriva dal nuovo invito, che emette anche il link. La chiamano
`anagrafiche.fn_emetti_invito_veste` e la riattivazione di un utente tecnico. Il permesso lo chiede comunque, a ogni
chiamata, anche quando non c'è un segno da togliere; e per una veste con l'azienda vuole la porta principale, da cui
partirà il link. Chiamarla due volte non cambia niente: la seconda risponde falso.

Non prende un lucchetto sulla veste. Il nuovo invito lo prende prima di chiamarla; la riattivazione dell'utente
tecnico no. Non serve alla sua correttezza: la quaterna letta è quella su cui chiede il permesso e quella che la
modifica cerca, e la modifica rilegge ogni riga quando la scrive. Una veste spostata nel frattempo su un'altra
credenziale esce dalla quaterna e tiene il suo segno.

---

### Codici errore

* `E_PERMESSO_NEGATO`, `E_SCOPE_EMITTENTE` — dal guard del permesso.
* `E_AZIENDA_SENZA_PORTA` — l'azienda della veste non ha una porta principale.
* `E_VESTE_NON_TROVATA` — la veste non c'è.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — l'id manca o non è positivo.

---

### Test

* `db/pgtap/anagrafiche/test-veste-revocata-v1.sql` (19-22) — senza permesso non si toglie, nemmeno dove non c'è;
  il nuovo invito la toglie dalla quaterna; l'applicazione non la chiama da sola.
* `db/pgtap/anagrafiche/test-veste-guard-per-azienda-v1.sql` (5, 7, 9) — la revoca su un'azienda resta quando si
  toglie quella sull'altra.
* `db/pgtap/script/test-fn-riattiva-utente-tecnico.sql` — la riattivazione toglie il segno dalle vesti tecniche.
* `db/pgtap/config/test-token-postura-app-v1.sql` (4, 5) — né dell'applicazione né di PUBLIC.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` (20) — senza porta principale il nuovo invito non parte.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
