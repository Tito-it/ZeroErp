## 📘 Documentazione Concettuale – Funzione `vendite.fn_provenienza_prezzo_coerente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_origine_prezzo_ammessa](/dbzero/vendite/funzioni/fn_origine_prezzo_ammessa) — l'elenco delle origini
> * [vendite.trgfn_riga_documento_provenienza_prezzo](/dbzero/vendite/funzioni/trgfn_riga_documento_provenienza_prezzo) — deriva la provenienza prima che il vincolo la giudichi
> * [vendite.trgfn_riga_documento_guard_listino_provenienza](/dbzero/vendite/funzioni/trgfn_riga_documento_guard_listino_provenienza) — giudica il listino citato
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la provenienza del prezzo sulle righe

---

### 🎯 Scopo Principale

Dice se la **provenienza** scritta su una riga di documento va d'accordo col suo prezzo.

La provenienza è l'origine del prezzo, la versione e la riga di listino da cui viene. La funzione è la regola dei vincoli di coerenza delle
dieci tabelle che portano un prezzo di documento: righe e componenti di preventivi, ordini, contratti, DDT e offerte.

---

### La regola

* L'origine è una di quelle ammesse.
* **Senza prezzo non c'è provenienza**: né origine, né versione, né riga di listino.
* **Con un prezzo c'è un'origine**, sempre.
* Una **riga di listino porta la sua versione**. La versione da sola è ammessa: un prezzo di componente viene da un listino, ma non da una
  riga di listino.
* `MANUALE` e `COMPONENTI` **non citano un listino**: un prezzo scritto a mano non ne ha uno, e nella somma dei componenti il listino sta su
  ciascun componente.

La risposta è sempre sì o no, mai vuota: un vincolo prenderebbe il vuoto per un sì.

---

### ⭐ Che cosa resta fuori, e chi lo guarda

Un vincolo vede solo la sua riga. Che la riga di listino sia dello stesso articolo, della stessa azienda e di una versione non in bozza si sa
solo leggendo altre tabelle: lo giudica il trigger `vendite.trgfn_riga_documento_guard_listino_provenienza`.

Chi scrive un prezzo senza dichiarare da dove viene di norma non incontra questo vincolo: prima passa
`vendite.trgfn_riga_documento_provenienza_prezzo`, che mette `MANUALE`. Il vincolo ferma le contraddizioni dichiarate, come un prezzo a mano
che cita una riga di listino.

---

### Test

* `db/pgtap/vendite/test-provenienza-prezzo-riga-documento-v1.sql` — la regola caso per caso, i dieci vincoli che la leggono, il prezzo a mano
  con una riga di listino rifiutato.

---

### Note di migrazione

* 2026-11-13 — nasce insieme alle colonne della provenienza sulle righe dei documenti.

---

{% include-markdown "signature-core.md" %}
