## 📘 Documentazione Concettuale – Funzione `script.fn_check_listino_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini](/dbzero/vendite/tabelle/listini) — il listino, con la sua utility e il suo emittente
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — traduce l'emittente del documento nel ruolo che il listino porta
>
> Approfondimento funzioni:
>
> * [script.trgfn_doc_guard_listino_documento](/dbzero/script/funzioni/trgfn_doc_guard_listino_documento) — il guard di contratti e offerte, che solleva il primo motivo
> * [anagrafiche.trgfn_categorie_clienti_listini_guard_listino](/dbzero/anagrafiche/funzioni/trgfn_categorie_clienti_listini_guard_listino) — il guard del listino di una categoria di clienti, che traduce il motivo in un codice suo
> * [vendite.fn_listini_selezionabili](/dbzero/vendite/funzioni/fn_listini_selezionabili) — la lettura per il modulo, che propone solo i listini senza motivi
> * [script.fn_check_listino_cambiabile](/dbzero/script/funzioni/fn_check_listino_cambiabile) — l'altra regola sul listino: il cambio sotto righe già caricate
>
> Guide:
>
> * [Gestione dei listini](/guide/gestione-listini) — utility ed emittente del listino

---

### 🎯 Scopo Principale

Dice perché un listino non può essere quello di un documento di una certa utility e di un certo emittente; se può,
risponde con un elenco vuoto.

Lavora sui valori e non su una riga: la chiamano i guard prima della scrittura di contratti, offerte commerciali e
listini delle categorie di clienti, e la lettura che propone i listini nel modulo di creazione, quando il documento non
esiste ancora. Così l'elenco proposto e il rifiuto non possono dire due cose diverse. Non solleva errori.

---

### Un listino appartiene a una utility e a un emittente

| Ordine | Motivo | Quando | Codice |
| --- | --- | --- | --- |
| 1 | `LISTINO_UTILITY_DIVERSA` | la utility del listino non è quella del documento | `E_DOC_LISTINO_UTILITY_DIVERSA` |
| 2 | `LISTINO_EMITTENTE_DIVERSO` | l'emittente del listino non è quello del documento | `E_DOC_LISTINO_EMITTENTE_DIVERSO` |

I due motivi possono presentarsi insieme; il guard solleva il primo.

* Il documento indica l'emittente come emittente fiscale, il listino come ruolo del soggetto: la check fa la traduzione.
* Una utility o un emittente non indicati sono diversi per costruzione.
* Un documento senza listino, il negoziato puro del contratto, non produce motivi.

---

### ⭐ Un listino che non si vede è di un altro emittente

La check gira coi privilegi di chi chiama, e il listino ha la RLS per emittente. Il documento sta nel perimetro di chi
agisce; se il listino non si legge, sta fuori da quel perimetro, quindi appartiene a un altro emittente. In quel caso si
presenta solo il secondo motivo: la utility di un listino che non si legge non si giudica.

---

### Che cosa porta ogni motivo

Il **dettaglio** porta il campo da accendere (`listino_id`) e i dati del confronto: le due utility, oppure se il listino
si è letto e quale emittente fiscale aveva il documento. Le frasi sono chiuse, quindi i **valori** sono vuoti. I motivi
non portano una reason_key: oggi li leggono i guard e la lettura per il modulo, che non mostrano il motivo come testo.

Il guard delle categorie di clienti non solleva il codice del motivo: lo traduce in uno della propria matrice, con lo
stesso significato.

---

### Codici errore

* `E_DOC_LISTINO_UTILITY_DIVERSA`, `E_DOC_LISTINO_EMITTENTE_DIVERSO` — non li solleva: sono i codici che porta nei
  motivi.

---

### Test

* `test-doc-listino-documento-v1.sql` — i due motivi, il negoziato puro e i valori mancanti; il rifiuto su offerte e
  contratti, in creazione e in modifica; la lettura per il modulo; il contratto nato da un'offerta porta un listino
  coerente.
* `test-categorie-clienti-listini-guard-listino-v1.sql` — lo stesso giudizio sul listino di una categoria di clienti.
* `test-rubinetto-primo-motivo-v1.sql` — il guard solleva il primo motivo.

---

### Note di migrazione

* 2026-10-08 — nasce con l'emissione dell'offerta, per tenere il listino coerente con utility ed emittente del documento.

---

{% include-markdown "signature-core.md" %}
