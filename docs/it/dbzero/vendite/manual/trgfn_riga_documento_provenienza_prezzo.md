## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_riga_documento_provenienza_prezzo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — una delle dieci tabelle su cui è montata
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — un'altra, dove il prezzo può mancare
>
> Approfondimento funzioni:
>
> * [vendite.fn_provenienza_prezzo_coerente](/dbzero/vendite/funzioni/fn_provenienza_prezzo_coerente) — la regola che giudica il risultato
> * [vendite.fn_origine_prezzo_ammessa](/dbzero/vendite/funzioni/fn_origine_prezzo_ammessa) — le origini
> * [vendite.trgfn_riga_documento_guard_listino_provenienza](/dbzero/vendite/funzioni/trgfn_riga_documento_guard_listino_provenienza) — il controllo sul listino citato
> * [script.fn_ricalcola_prezzo_padre_da_componenti](/dbzero/script/funzioni/fn_ricalcola_prezzo_padre_da_componenti) — il prezzo del kit, che si dichiara `COMPONENTI`
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — il prezzo scritto a mano e la sua provenienza

---

### 🎯 Scopo Principale

Fa sì che la provenienza del prezzo **segua il prezzo** sulle righe e sui componenti dei documenti di vendita: la toglie quando il prezzo non
c'è, e la riporta a «manuale» quando il prezzo cambia senza che nessuno ne dichiari una nuova.

È montata prima dell'inserimento e della modifica su dieci tabelle: righe e componenti di preventivi, ordini, contratti, DDT e offerte. Non
solleva errori: corregge la riga.

---

### Le tre regole

1. **Senza prezzo, nessuna provenienza.** Origine, versione e riga di listino si svuotano.
2. **Un prezzo da listino che cambia decade.** Se una modifica cambia il prezzo, l'articolo o l'unità di misura operativa e lascia la
   provenienza com'era, l'origine diventa `MANUALE` e versione, riga e contesto del calcolo si svuotano.
3. **Un prezzo senza origine è `MANUALE`.**

---

### ⭐ Chi riprende il prezzo dal listino lo dice nella stessa scrittura

Il trigger confronta i valori di prima e di dopo. Se insieme al prezzo cambia anche la provenienza, qualcuno l'ha dichiarata, e resta. Chi
ricalcola un prezzo dal listino scrive quindi prezzo e provenienza **nella stessa istruzione**: in due, la prima farebbe decadere la riga.

Un cambio che non tocca prezzo, articolo o unità (la quantità, una nota) non tocca la provenienza.

`MANUALE` e `COMPONENTI` non decadono: non citano un listino, quindi non possono smentirlo.

---

### Perché la regola sta nella tabella

Senza, una riga potrebbe dire «prezzo del listino» con un prezzo che qualcuno ha cambiato a mano. Chi cerca da dove viene un importo, mesi
dopo, troverebbe una risposta falsa.

---

### Quando scatta rispetto agli altri

In fase a20, dopo i controlli di valore della riga e prima dei vincoli. Il risultato lo giudicano poi il vincolo di coerenza della tabella e,
per il listino citato, il guard della provenienza.

Senza prezzo il contesto del calcolo resta scritto sulla riga: chi lo legge lo ignora quando l'origine è vuota.

---

### Test

* `db/pgtap/vendite/test-provenienza-prezzo-riga-documento-v1.sql` — il prezzo senza origine, la decadenza, la quantità che non fa decadere,
  prezzo e provenienza nuovi insieme, il montaggio sulle dieci tabelle.
* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — i componenti del preventivo.

---

### Note di migrazione

* 2026-11-13 — nasce insieme alle colonne della provenienza sulle righe dei documenti.

---

{% include-markdown "signature-core.md" %}
