## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_sistemazioni_guard_transizione`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — il registro di cui il guard governa gli stati
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — il fondo che un riporto lascia dietro, e che il varco fa cadere
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_sistemazioni_guard_atto_terminale](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_atto_terminale) — la metà dell'atto terminale e del varco, che parla prima
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — il verbo che porta l'atto a `CONFERMATA`
> * [pagamenti.fn_annulla_sistemazione](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione) — il verbo che porta l'atto ad `ANNULLATA`, e che si affida ai due guard per lo stato
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il ripensamento delle righe della distinta, il rimedio per un rimborso o una compensazione sbagliati

---

### 🎯 Scopo Principale

Governa il percorso di un atto di sistemazione: nasce in `BOZZA`, va a `CONFERMATA` o ad `ANNULLATA`, e da lì non si muove più, salvo l'annullamento di un riporto confermato.

La regola si divide fra due funzioni, montate sulla stessa tabella:

* **questa** (fase a10, trigger `trg_sistemazioni_a10_guard_transizione_ins_upd`, prima
  dell'inserimento e dell'aggiornamento) tiene il **percorso**: si nasce in `BOZZA`, e da
  `BOZZA` si va a `CONFERMATA` o ad `ANNULLATA`;
* [pagamenti.trgfn_sistemazioni_guard_atto_terminale](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_atto_terminale)
  (fase a05, trigger `trg_sistemazioni_a05_guard_atto_terminale_upd`, prima dell'aggiornamento)
  tiene l'**atto terminale**: non si modifica, salvo il varco del riporto.

```text
BOZZA ──► CONFERMATA    (l'atto diventa un fatto: genera distinta o fondo)
  │           └────► ANNULLATA   (solo RIPORTO: il fondo cade con l'atto)
  └────► ANNULLATA      (la decisione si scarta)
```

Non c'è ritorno da `CONFERMATA` perché a quel punto **il denaro si è già mosso**: il
rimedio è una sistemazione **nuova**, o il ripensamento delle righe della sua distinta. È la stessa
regola della distinta contabile chiusa.

---

### ⭐ Chi parla prima

I trigger della stessa tabella girano in ordine di nome, e la fase nel nome decide chi parla
per primo. L'atto terminale (a05) parla prima della chiave inesistente (a09), dei guard di
valore e di questo percorso (a10): chi tocca un atto confermato riceve
`E_SISTEMAZIONE_IMMUTABILE` anche se nella stessa istruzione scrive una chiave che non esiste.
Quando l'update arriva qui, l'atto è una `BOZZA`, oppure è l'annullamento del varco, che il
percorso lascia passare (`ANNULLATA` è fra gli arrivi ammessi).

---

### ⛔ Niente tabella-matrice, e non è una dimenticanza

`vendite_contabili` e le sue righe hanno una matrice di transizioni seminata a dato. Qui no, di
proposito:

* tre stati e pochi passaggi: una matrice sarebbe una tabella di poche righe che nessuno
  interroga;
* la matrice esiste anche perché il **frontend** ci legge le azioni con la loro etichetta. Qui
  le azioni **sono i due verbi**, e non c'è una terza via da scoprire leggendo una tabella.

⚠️ Chi cerca la regola guardando i dati non la troverà: è **qui**, ed è il motivo per cui il
codice errore la nomina per esteso.

---

### Tre regole, tre codici

Su un atto terminale si rifiuta ogni update, salvo il varco del riporto: l'immutabilità, il varco e il perché
li descrive la pagina della metà a05,
[pagamenti.trgfn_sistemazioni_guard_atto_terminale](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_atto_terminale).
Le regole sono tre, e ciascuna ha il suo codice, perché dicono cose diverse a chi legge:

| Che cosa si sta facendo | Codice | Chi lo dice |
| --- | --- | --- |
| far nascere l'atto in uno stato diverso da `BOZZA` | `E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA` | questa funzione (a10) |
| annullare un `RIMBORSO` o una `COMPENSAZIONE` già confermati | `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` | atto terminale (a05) |
| toccare **qualunque altra cosa** di un atto già terminale, compreso riportarlo in `BOZZA` | `E_SISTEMAZIONE_IMMUTABILE` | atto terminale (a05) |

---

### Codici errore

* `E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA` — l'atto nasce in uno stato diverso da `BOZZA`. È
  l'unico codice di questa funzione. Il corpo lo solleva anche su un aggiornamento da `BOZZA`
  verso uno stato fuori dal percorso, ma quel ramo non scatta mai: il `CHECK` sullo stato
  ammette solo `BOZZA`, `CONFERMATA` e `ANNULLATA`, e da `BOZZA` sono gli arrivi previsti.

Della metà a05 (`pagamenti.trgfn_sistemazioni_guard_atto_terminale`), che parla prima:

* `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` — si annulla un rimborso o una compensazione già
  confermati.
* `E_SISTEMAZIONE_IMMUTABILE` — si modifica un atto già terminale fuori dal varco.

---

### Test

* `db/pgtap/pagamenti/test-sistemazione-annullo-riporto.sql` — i tre assi del varco: l'importo
  resta immutabile da solo (test 5) e insieme all'annullamento (test 6), da `CONFERMATA` non si
  torna in `BOZZA` (test 7), un atto confermato con una chiave inesistente riceve
  `E_SISTEMAZIONE_IMMUTABILE` (test 7b: l'atto terminale parla prima), l'annullamento del
  riporto passa, e su una compensazione il rifiuto è quello che nomina l'alternativa.
* `db/pgtap/pagamenti/test-sistemazioni-registro.sql` — il test 11: un atto non nasce già
  confermato; il test 14: da `BOZZA` non va in uno stato diverso da `CONFERMATA` e `ANNULLATA`.
* `db/pgtap/pagamenti/test-sistemazioni-giro-completo.sql` — il test 8: modificare l'importo di un
  atto eseguito è rifiutato.

---

### Note di migrazione

* 2026-12-08 — la funzione si divide in due: l'atto terminale e il varco del riporto passano a
  `pagamenti.trgfn_sistemazioni_guard_atto_terminale` (a05), qui resta il percorso da `BOZZA`, e
  il trigger diventa `trg_sistemazioni_a10_guard_transizione_ins_upd` (era in a15). Su un atto
  terminale parla prima l'immutabilità, anche davanti a una chiave inesistente.
* 2026-08-22 — nasce con il registro `sistemazioni`: percorso `BOZZA → CONFERMATA | ANNULLATA`,
  entrambi terminali senza eccezioni.
* 2026-08-31 — si apre il varco `CONFERMATA → ANNULLATA` sul solo `RIPORTO`, con il nuovo codice
  `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` per gli altri due rami.
* 2026-12-14 — revisione pagamenti, giro 2b: il rimedio per un rimborso o una compensazione
  sbagliati passa dalla correzione guidata della distinta (ritirata) al ripensamento delle sue
  righe, e il messaggio di `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` lo nomina.

---

{% include-markdown "signature-core.md" %}
