## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_sistemazioni_guard_atto_terminale`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — dove è montato
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — il fondo che un riporto lascia dietro, e che il varco fa cadere
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_sistemazioni_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_transizione) — il percorso da `BOZZA`, che parla dopo
> * [pagamenti.fn_annulla_sistemazione](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione) — il verbo che usa il varco
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il ripensamento delle righe della distinta, il rimedio per un rimborso o una compensazione sbagliati

---

### 🎯 Scopo Principale

Un **atto terminale** di sistemazione (`CONFERMATA`, `ANNULLATA`) non si modifica
(`E_SISTEMAZIONE_IMMUTABILE`), salvo **un varco**: l'annullamento di un `RIPORTO` confermato. L'annullamento di
un `RIMBORSO` o di una `COMPENSAZIONE` confermati ha un codice suo, che nomina l'alternativa
(`E_SISTEMAZIONE_ANNULLO_NON_AMMESSO`).

È montata col trigger `trg_sistemazioni_a05_guard_atto_terminale_upd`, prima dell'aggiornamento.

---

### ⭐ Chi parla prima

La fase a05 è quella delle regole di stato e di strada: parla prima della chiave inesistente (a09), dei guard del
perimetro e del percorso da `BOZZA`
([pagamenti.trgfn_sistemazioni_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_transizione),
a10). Chi tocca un atto confermato riceve `E_SISTEMAZIONE_IMMUTABILE` anche se nella stessa istruzione scrive una
chiave che non esiste.

---

### ⚠️ Su un atto terminale si rifiuta *ogni* update

Non solo quelli che cambiano stato. Un atto confermato ha generato un documento: se il registro potesse cambiare
sotto, racconterebbe una cosa e il documento un'altra. ⭐ La conferma non ci inciampa: parte da `BOZZA`.

⭐ «Non può passare da `CONFERMATA` a `BOZZA`» è vero; ma se qualcuno prova a correggere l'importo di un atto già
eseguito quella frase non lo aiuta: il problema non è lo stato, è che **quel denaro si è già mosso**. Per la
stessa ragione il rifiuto dell'annullamento su rimborso e compensazione **nomina l'alternativa**, il ripensamento
delle righe della sua distinta, invece di dire soltanto «immutabile».

---

### ⭐ Un varco, e uno solo: l'annullamento del riporto

`CONFERMATA → ANNULLATA` si apre **per il solo `RIPORTO`**. Le altre due destinazioni lasciano dietro una
**distinta**, e per una distinta sbagliata il rimedio esiste già: il ripensamento delle sue righe. Il riporto lascia un
**fondo** in `vendite`, e per quello non c'era niente. Una sistemazione nuova non è la contropartita di un riporto
sbagliato: dirottare un credito già promesso a una fattura con un secondo atto lascerebbe il primo fondo in piedi.

⚠️ **Il varco è chirurgico su tre assi**, e devono valere tutti insieme:

1. **la transizione**: solo `CONFERMATA → ANNULLATA`;
2. **la destinazione**: solo `RIPORTO`. ⛔ Due strade per disfare lo stesso fatto sono il modo in cui due
   meccanismi cominciano a divergere: la prima volta fanno la stessa cosa, alla prima regola nuova no, e nessuno
   sa più quale sia quella giusta;
3. **le colonne**: passano solo `stato`, `motivo`, `data_esecuzione`, `user_esecuzione`, `fondo_source_id`,
   `meta` e le colonne fuori confronto; ogni altra colonna deve restare com'era.

⭐ Il confronto elenca le colonne **ammesse**, non quelle vietate: così una colonna nuova sulla tabella nasce
**chiusa** invece di diventare modificabile in silenzio.

⚠️ `fondo_source_id` deve uscire **azzerato**: `fk_sistemazioni_fondo_source` è `NO ACTION`, e finché l'atto
punta il fondo il fondo non si cancella. Con lui cade `data_esecuzione`, che `chk_sistemazioni_eseguita` vuole
vuota fuori da `CONFERMATA`, e cade `user_esecuzione`, che il `CHECK` non nomina ma appartiene allo stesso dato
composito: si sposta intero o non si sposta. La memoria dell'esecuzione la conserva `fn_annulla_sistemazione`
dentro `meta`.

---

### ⚠️ Che cosa oggi non copre

* **Il varco non sa chi lo apre.** Il guard guarda la transizione, la destinazione e le
  colonne, non da dove arriva l'aggiornamento: un aggiornamento diretto della tabella che porta
  il riporto ad `ANNULLATA` e azzera il puntatore al fondo passa come quello del verbo, e il
  fondo resta vivo.

---

### Codici errore

* `E_SISTEMAZIONE_IMMUTABILE` — si modifica un atto già terminale fuori dal varco, compreso riportarlo in
  `BOZZA`.
* `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` — si annulla un rimborso o una compensazione già confermati.

---

### Test

* `db/pgtap/pagamenti/test-sistemazione-annullo-riporto.sql` — i tre assi del varco: l'importo resta immutabile
  da solo (test 5) e insieme all'annullamento (test 6), da `CONFERMATA` non si torna in `BOZZA` (test 7), un atto
  confermato con una chiave inesistente riceve `E_SISTEMAZIONE_IMMUTABILE` (test 7b), l'annullamento del riporto
  passa, e su una compensazione il rifiuto è quello che nomina l'alternativa.
* `db/pgtap/pagamenti/test-sistemazioni-giro-completo.sql` — il test 8: modificare l'importo di un atto eseguito
  è rifiutato.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il presidio dell'ordine: ogni guard «non si tocca mai» è montato in a03, ogni guard di stato e di strada in a05, e nessun trigger di riga ordina prima di loro senza esserlo.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione di `pagamenti.trgfn_sistemazioni_guard_transizione`: l'atto terminale e il
  varco del riporto passano in fase a05, lì resta il percorso da `BOZZA` (a10). La storia del varco (aperto il
  2026-08-31) sta nella pagina del percorso.
* 2026-12-14 — revisione pagamenti, giro 2b: il rimedio per un rimborso o una compensazione
  sbagliati passa dalla correzione guidata della distinta (ritirata) al ripensamento delle sue
  righe, e il messaggio di `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` lo nomina.

---

{% include-markdown "signature-core.md" %}
