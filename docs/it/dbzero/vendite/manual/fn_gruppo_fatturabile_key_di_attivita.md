## 📘 Documentazione Concettuale – Funzione `vendite.fn_gruppo_fatturabile_key_di_attivita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di cui si vuole la chiave
> * [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) — dove la chiave resta salvata
>
> Approfondimento viste:
>
> * [vendite.vw_commesse_attivita_emittibilita](/dbzero/vendite/views/vw_commesse_attivita_emittibilita) — la chiave accanto alla classe della riga
>
> Approfondimento funzioni:
>
> * [vendite.fn_build_gruppo_fatturabile_key](/dbzero/vendite/funzioni/fn_build_gruppo_fatturabile_key) — il costruttore, che decide la forma
> * [vendite.fn_documento_uid_di_attivita](/dbzero/vendite/funzioni/fn_documento_uid_di_attivita) — l'uid del documento, dalla chiave del push
> * [vendite.fn_split_gruppo_fatturabile_key](/dbzero/vendite/funzioni/fn_split_gruppo_fatturabile_key) — il verso inverso
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — la provenienza e le chiavi in testo

---

### 🎯 Scopo Principale

Dice a quale gruppo fatturabile appartiene una riga di commessa, cioè l'unità su cui l'operatore decide «questo lo fatturo adesso»:
il documento da cui la riga nasce, oppure la commessa per le righe senza documento.

---

### ⭐ La porta unica di chi legge la chiave

Elenchi, filtri, lotti e diagnosi passano tutti da qui, e danno gli stessi tre valori della riga: il tipo di sorgente, la chiave del
push e la commessa. Così la stringa che l'operatore vede è la stessa che l'emissione accetta, senza traduzioni.

⛔ Non si compone la chiave a mano, e non si chiama il costruttore partendo da una riga: il costruttore vuole l'uid del documento, e
trovarlo è il mestiere di questa funzione.

---

### Da dove viene l'uid

La chiave nomina il documento col suo uid, per ogni tipo. La riga di commessa però, per i tipi che si riconoscono dall'id (ordine,
contratto, bolla), tiene l'id e non l'uid. L'uid lo porta la chiave del push, e lo estrae
`vendite.fn_documento_uid_di_attivita`.

Una riga senza documento (un onere a mano, una rettifica) non ha tipo, e il suo gruppo è quello della commessa. ⚠️ Una rettifica
porta nella chiave del push l'uid del documento che rettifica, ma non ne nasce: l'uid non si guarda, e la riga sta nel gruppo della
commessa.

---

### Codici errore

Non ne ha di suoi: solleva quelli del costruttore. Una riga col tipo e con una chiave del push senza uid è
`E_PARAMETRO_INVALIDO`. Per una riga salvata non accade: che la chiave nomini il documento della provenienza lo verifica il guard
della riga.

---

### Test

* `db/pgtap/vendite/test-sorgente-commesse-attivita-v1.sql` — la chiave della riga col modello della provenienza.
* `db/pgtap/vendite/test-emissione-mirata-gruppi-fatturabili-v1.sql` — le due forme e i filtri per gruppo.

---

### Note di migrazione

* 2026-11-07 — nasce quando la riga di commessa passa alla provenienza del modello, e l'uid in testo per ogni tipo non è più una
  colonna (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
