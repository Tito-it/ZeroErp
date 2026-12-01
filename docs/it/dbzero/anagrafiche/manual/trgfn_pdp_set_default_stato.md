## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_pdp_set_default_stato`

> **Ultimo aggiornamento**: 30 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il PDP che nasce
> * [config.stati_pdp](/dbzero/config/tabelle/stati_pdp) — gli stati tecnici
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_pdp_occupato](/dbzero/anagrafiche/funzioni/fn_check_pdp_occupato) — se il PDP ha un cliente, letto dal periodo

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_pdp_set_default_stato` dà lo stato tecnico «in esercizio» (`ESE`) a un PDP che nasce
senza stato.

---

### Lo stato di nascita

Il trigger scatta solo alla nascita: se chi scrive passa uno stato (`DTEC`, `DISM`), lo tiene; se non lo
passa, scrive `ESE`, cercato per codice interno nel catalogo degli stati. Lo stato non dice se il PDP ha un
cliente: quello si legge dal periodo dei clienti. Dopo la nascita lo stato lo cambiano i processi della rete,
e nessun trigger della tabella lo tocca.

Che lo stato sia attivo nel catalogo lo controlla al COMMIT il trigger generico del genitore attivo.

---

### Codici errore

* `E_CODICE` — manca lo stato `ESE` nel catalogo; nella frase il codice cercato e la tabella, nel contesto
  `codice_interno` e `tabella`.

---

### Test

* `db/pgtap/anagrafiche/test-create-pdp.sql` — i PDP creati senza stato nascono `ESE`.
* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` (5) — lo stesso, sul builder dei PDP.

---

{% include-markdown "signature-core.md" %}
