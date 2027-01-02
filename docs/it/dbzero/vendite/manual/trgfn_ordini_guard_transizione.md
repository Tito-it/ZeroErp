## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ordini_guard_transizione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — la tabella su cui è montata
> * [config.transizioni_stati_ordini](/dbzero/config/tabelle/transizioni_stati_ordini) — i passaggi ammessi
> * [config.stati_doc_ordini](/dbzero/config/tabelle/stati_doc_ordini) — che cosa vuol dire ogni stato
>
> Approfondimento funzioni:
>
> * [script.fn_available_actions_ordine](/dbzero/script/funzioni/fn_available_actions_ordine) — i pulsanti, dalle stesse regole
> * [script.fn_check_ordine_annullabile](/dbzero/script/funzioni/fn_check_ordine_annullabile) — che cosa vieta l'annullo
> * [script.fn_check_ordine_confermabile](/dbzero/script/funzioni/fn_check_ordine_confermabile) — che cosa vieta la conferma
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — i prezzi in attesa o rifiutati
> * [vendite.fn_cambia_stato_ordine](/dbzero/vendite/funzioni/fn_cambia_stato_ordine) — il verbo dell'operatore, che controlla il permesso
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — il verbo di processo
> * [vendite.trgfn_preventivi_guard_transizione](/dbzero/vendite/funzioni/trgfn_preventivi_guard_transizione) — la gemella del preventivo
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — la gemella dell'offerta
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — il ciclo di vita dell'ordine

---

### 🎯 Scopo Principale

Giudica ogni cambio di stato di un ordine: decide se il passaggio si può fare, e solleva il motivo se no.

Chi può scrivere lo stato lo decide prima la porta: solo i verbi. Qui si decide se **quel** passaggio, su **quell'**ordine, è lecito. Il permesso dell'operatore non si guarda qui: lo controlla il verbo.

---

### Le cinque regole

| # | Quando | Regola |
|---|--------|--------|
| 1 | sempre | il passaggio c'è nella matrice, ed è attivo |
| 2 | dalla bozza alla conferma | l'ordine ha almeno una riga **attiva**; nessun vincolo su quantità e prezzo |
| 3 | verso l'annullo | niente a valle lo vieta: una bolla non annullata, una riga di commessa già emessa |
| 4 | verso la conferma, **da qualunque stato** | c'è almeno una riga di merce fra quelle attive, e ogni riga col prezzo ha l'aliquota |
| 5 | dalla bozza alla conferma | nessun componente acceso ha il prezzo in attesa o rifiutato |

Parla il primo motivo; l'elenco completo viaggia nel contesto dell'errore.

Un salvataggio che non cambia lo stato non fa scattare niente.

---

### ⭐ Le regole 4 e 5 hanno perimetri diversi, ed è voluto

L'ordine **rientra** a confermato da evaso, in automatico, quando una bolla si annulla. Quel rientro non conferma niente di nuovo:

* la **regola 5** (i prezzi) vale solo dalla bozza. Un prezzo rimasto non autorizzato bloccherebbe il rientro, e con lui l'annullo della bolla;
* la **regola 4** (l'aliquota) vale per ogni ingresso: protegge il riepilogo IVA, che non sa da dove si arriva.

---

### Il significato degli stati sta nel vocabolario

Le regole non nominano codici di stato. Leggono dal vocabolario qual è lo stato iniziale, quale l'emissione, quale l'annullo. Oggi sono `DRAFT`, `CONFERMATO` e `ANNULLATO`.

---

### I passaggi

| Da | A | Chi |
|----|---|-----|
| `DRAFT` | `CONFERMATO` | l'operatore: conferma |
| `DRAFT`, `CONFERMATO` | `ANNULLATO` | l'operatore: annulla |
| `CONFERMATO` | `PARZIALMENTE_EVASO`, `EVASO` | il processo: una bolla |
| `PARZIALMENTE_EVASO` | `CONFERMATO`, `EVASO` | il processo |
| `EVASO` | `CONFERMATO`, `PARZIALMENTE_EVASO` | il processo |

Sono righe di configurazione. Un ordine evaso, anche in parte, non si annulla.

---

### ⭐ Il pulsante e il guard non possono dire due cose diverse

Le regole 3, 4 e 5 stanno in funzioni che elencano i motivi, e le stesse funzioni spengono i pulsanti dell'ordine. Il guard solleva soltanto.

---

### ⚠️ Che cosa oggi non copre

* **Due frasi dicono una cosa sbagliata.** Il rifiuto della regola 1 mostra l'id dell'ordine al posto dello stato di partenza, e lo stato di partenza al posto della destinazione. Quello della regola 2 mostra l'id al posto del numero dell'ordine. Il
  rifiuto è giusto, e i valori veri stanno nel contesto dell'errore. (OR-2)
* **Non sa se un passaggio dell'operatore è arrivato dal processo.** Una bozza portata a confermato dalla proiezione dell'evasione passa, se righe, aliquote e prezzi sono a posto: il permesso lo controlla solo il verbo dell'operatore. (OR-1)

---

### Codici errore

* `E_ORDINE_TRANSIZIONE_NON_AMMESSA` — il passaggio non è nella matrice, o non è attivo.
* `E_ORDINE_CONFERMA_SENZA_RIGHE` — si conferma un ordine senza righe attive.
* `E_ORD_ANNULLA_CON_DDT`, `E_SORGENTE_CON_RIGHE_EMESSE` — si annulla un ordine che ha una bolla viva, o righe di commessa già emesse.
* `E_ORDINE_CONFERMA_SOLO_ONERI` — l'ordine ha solo oneri e nessuna merce.
* `E_ORDINE_RIGA_IVA_MANCANTE` — una riga col prezzo non ha l'aliquota.
* `E_DOC_PREZZO_PENDENTE`, `E_DOC_PREZZO_RIFIUTATO` — un componente ha il prezzo in attesa, o rifiutato.

---

### Test

* `db/pgtap/vendite/test-ordini-guard-transizione-v1.sql` — i passaggi ammessi e negati, la riga attiva.
* `db/pgtap/vendite/test-ordini-guard-conferma-iva.sql` — l'aliquota.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — l'ordine di soli oneri.
* `db/pgtap/script/test-fn-check-prezzi-autorizzati-v1.sql` — i prezzi non autorizzati.
* `db/pgtap/vendite/test-ordine-stati-dal-vocabolario-v1.sql` — le regole seguono il vocabolario, non i codici.

---

{% include-markdown "signature-core.md" %}
