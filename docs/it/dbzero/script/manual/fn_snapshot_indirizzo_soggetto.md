## 📘 Documentazione Concettuale – Funzione `script.fn_snapshot_indirizzo_soggetto`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — gli indirizzi del layer soggetto, uno per tipo
>
> Approfondimento viste:
>
> * [anagrafiche.vw_indirizzi_resolved_soggetto](/dbzero/anagrafiche/views/vw_indirizzi_resolved_soggetto) — la sorgente dei componenti
>
> Approfondimento funzioni:
>
> * [script.fn_snapshot_indirizzo](/dbzero/script/funzioni/fn_snapshot_indirizzo) — la gemella sul layer ruolo
> * [script.fn_resolve_indirizzo_documento](/dbzero/script/funzioni/fn_resolve_indirizzo_documento) — la catena dei documenti, che la usa come secondo layer
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi congelati sui documenti

---

### 🎯 Scopo Principale

Compone lo snapshot di un indirizzo del layer soggetto, dato il soggetto e il tipo d'indirizzo. È la gemella di
`script.fn_snapshot_indirizzo` per gli indirizzi che appartengono al soggetto e non a un suo ruolo: stessa forma in
uscita, sorgente diversa.

---

### La chiave è (soggetto, tipo), non un id

La vista del soggetto espone un `indirizzo_id` che è la chiave di `anagrafiche.indirizzi_soggetti`, un'altra tabella
rispetto alla gemella. Passarlo a `script.fn_snapshot_indirizzo` restituirebbe in silenzio l'indirizzo di ruolo che ha
per caso lo stesso numero. Per questo la funzione prende la coppia soggetto e tipo: il soggetto ha al più un indirizzo
per tipo, quindi la risposta è una sola e lo scambio è impossibile.

---

### Assenza = zero righe, non errore

Un soggetto può non avere un indirizzo di quel tipo. La funzione allora non solleva: restituisce zero righe, e decide
chi chiama se l'assenza è un problema. È quello che permette alla catena dei documenti di provare il layer soggetto dopo
il ruolo senza fermarsi. La gemella invece riceve un id che deve esistere, e solleva se non lo trova.

---

### La forma è quella della gemella

Le sette chiavi (`intestazione`, `via`, `cap`, `citta`, `prov`, `stato`, `display`), la via composta da via e civico o
dal testo libero, e la pulizia degli spazi su ogni valore le compone `script.fn_snapshot_indirizzo_componi`, la stessa sede
di `script.fn_snapshot_indirizzo`: lo stesso indirizzo non cambia forma a seconda del layer da cui viene. La
spiegazione della forma sta nella pagina della gemella.

---

### Codici errore

* `E_VALIDAZIONE` — manca il soggetto, oppure il tipo manca o non è positivo.

---

### Test

* `db/pgtap/vendite/test-snapshot-indirizzi-fattura-v1.sql` — il layer soggetto dentro la catena della fattura:
  l'indirizzo di consegna risolto dal soggetto, senza indirizzo d'origine. Nessun test la chiama da sola.

---

### Note di migrazione

* 2026-07-31 — ogni valore passa dalla pulizia degli spazi, come nella gemella. La correzione era stata rinviata per
  parità con la gemella, ed è arrivata dopo che un documento aveva già congelato una provincia con gli spazi di
  riempimento.
* 2026-12-23 — la forma dello snapshot passa alla sede comune `script.fn_snapshot_indirizzo_componi`.

---

{% include-markdown "signature-core.md" %}
