## 📘 Documentazione Concettuale – Funzione `script.fn_snapshot_indirizzo`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — gli indirizzi del layer ruolo, di cui compone lo snapshot
> * [vendite.fatture_indirizzi](/dbzero/vendite/tabelle/fatture_indirizzi) — uno dei satelliti dei documenti in cui lo snapshot si congela
>
> Approfondimento viste:
>
> * [anagrafiche.vw_indirizzi_resolved_ruolo](/dbzero/anagrafiche/views/vw_indirizzi_resolved_ruolo) — la sorgente dei componenti
>
> Approfondimento funzioni:
>
> * [script.fn_snapshot_indirizzo_soggetto](/dbzero/script/funzioni/fn_snapshot_indirizzo_soggetto) — la gemella sul layer soggetto
> * [script.fn_resolve_indirizzo_documento](/dbzero/script/funzioni/fn_resolve_indirizzo_documento) — la catena dei documenti, che la chiama per il layer ruolo
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi congelati sui documenti

---

### 🎯 Scopo Principale

Dato l'id di un indirizzo del layer ruolo, compone lo snapshot che un documento congela: intestazione, via, CAP, città,
provincia, stato e indirizzo leggibile, e dice da quale soggetto-ruolo viene. È la sede unica lato server della forma di
uno snapshot preso dall'anagrafica.

---

### Chi la usa

* `script.fn_resolve_indirizzo_documento`, la catena che sceglie l'indirizzo di un documento, per il layer ruolo: da lì
  passano il congelamento degli indirizzi della fattura e lo slot di default degli altri documenti.
* Il backend, quando l'operatore sceglie un indirizzo dell'anagrafica per un documento: il client manda solo il tipo e
  l'indirizzo d'origine, lo snapshot lo compone questa funzione.

Le funzioni che **copiano** gli indirizzi da un documento padre a un derivato non la chiamano: copiano lo snapshot già
congelato, così com'è.

---

### La forma dello snapshot

La forma la compone `script.fn_snapshot_indirizzo_componi`, la stessa sede da cui la prende la gemella del layer di
soggetto: lo stesso indirizzo non cambia forma a seconda del layer da cui viene.

Sette chiavi con etichette umane: `intestazione` (la ragione sociale completa del soggetto), `via` (via e civico se
l'indirizzo è normalizzato, altrimenti il testo libero), `cap`, `citta`, `prov`, `stato` (il codice ISO a due lettere),
`display` (l'indirizzo leggibile pronto per la stampa). Una chiave senza valore non compare.

Ogni valore è ripulito dagli spazi in testa e in coda, e un valore vuoto diventa assente. Non è cosmesi: la sigla della
provincia e il codice dello stato vengono da colonne a larghezza fissa, e senza la pulizia lo snapshot congelerebbe gli
spazi di riempimento per sempre, mentre la provincia della fattura elettronica è di due caratteri.

I contatti (email, telefono, note) non sono nello snapshot che compone la funzione: li aggiunge il backend o il form
dell'indirizzo digitato a mano.

`origine_soggetto_ruolo_id` è il ruolo di provenienza, così chi congela valorizza la provenienza senza una seconda
lettura.

---

### Codici errore

* `E_VALIDAZIONE` — l'id dell'indirizzo manca o non è positivo.
* `E_INDIRIZZO_SNAPSHOT_NOT_FOUND` — l'indirizzo non esiste nel layer ruolo, o non è visibile a chi chiama.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documenti-simmetria-v1.sql` — l'id inesistente solleva, il testo
  dell'indirizzo di un cliente costruito, il ruolo di provenienza.
* `db/pgtap/vendite/test-snapshot-indirizzi-fattura-v1.sql` — lo snapshot del layer ruolo dentro la catena della fattura.

---

### Note di migrazione

* 2026-07-11 — nasce come sede unica lato server dello snapshot, al posto degli snapshot composti dal client.
* 2026-07-31 — ogni valore passa dalla pulizia degli spazi, dopo una provincia congelata con gli spazi di riempimento.
* 2026-12-23 — la forma dello snapshot passa alla sede comune `script.fn_snapshot_indirizzo_componi`.

---

{% include-markdown "signature-core.md" %}
