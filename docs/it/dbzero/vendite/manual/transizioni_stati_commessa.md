## 📘 Documentazione Concettuale – Tabella `vendite.transizioni_stati_commessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — gli stati di partenza e di arrivo
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa che cambia stato
> * [config.azioni_processo](/dbzero/config/tabelle/azioni_processo) — l'azione che un passaggio chiede
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_commesse_guard_transizione](/dbzero/vendite/funzioni/trgfn_commesse_guard_transizione) — applica la matrice e le condizioni
> * [vendite.fn_cambia_stato_commessa](/dbzero/vendite/funzioni/fn_cambia_stato_commessa) — il verbo dell'operatore
> * [script.fn_available_actions_commessa](/dbzero/script/funzioni/fn_available_actions_commessa) — i pulsanti, dalla stessa matrice
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il ciclo di vita della commessa
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — la matrice, comune ai documenti

---

### 🎯 Scopo Principale

La matrice dei passaggi di stato ammessi per una commessa. Un passaggio che non c'è, o che è spento, il database lo rifiuta da qualunque
strada arrivi.

È la stessa forma degli altri documenti. Sta nello schema `vendite`, e non in `config`, perché lì vive il vocabolario degli stati della
commessa.

---

### I passaggi attivi

| Da | A | Azione richiesta | Che cos'è |
| --- | --- | --- | --- |
| `BOZZA` | `PRONTA_FATTURAZIONE` | `cambia_stato_commessa` | «rendi pronta» |
| `APERTA` | `PRONTA_FATTURAZIONE` | `cambia_stato_commessa` | «rendi pronta» |
| `PRONTA_FATTURAZIONE` | `APERTA` | `cambia_stato_commessa` | «riapri» |
| `PRONTA_FATTURAZIONE` | `CHIUSA` | `cambia_stato_commessa` | «chiudi» |
| `APERTA` | `CHIUSA` | `cambia_stato_commessa` | «chiudi» della commessa riaperta |
| `BOZZA` | `ANNULLATA` | nessuna | l'annullo della bozza |
| `APERTA` | `ANNULLATA` | `cambia_stato_commessa` | «annulla» |
| `PRONTA_FATTURAZIONE` | `ANNULLATA` | `cambia_stato_commessa` | «annulla» |

```text
BOZZA ----------------> PRONTA_FATTURAZIONE ----> CHIUSA
  |                       |     ^      \
  |                riapri v     | rendi \--> ANNULLATA
  |                      APERTA --------> CHIUSA / ANNULLATA
  +--> ANNULLATA
```

`APERTA` è la commessa **riaperta** dopo essere stata pronta: dalla bozza non ci si arriva. `CHIUSA` e `ANNULLATA` sono terminali.

I passaggi da e verso `IN_ESECUZIONE`, stato ritirato, e quello dalla bozza ad aperta ci sono ancora, spenti.

---

### L'azione richiesta

`azione_processo_codename` dice quale azione serve per quel passaggio; vuota vuol dire che basta il permesso sulla commessa. La
controlla il verbo dell'operatore, e la leggono il backend e i pulsanti.

La push porta la commessa a pronta **senza** quell'azione: è la conseguenza dell'invio, col permesso della push.

---

### Le condizioni non stanno qui

La matrice dice la forma del percorso. Se la commessa è in condizione di fare quel passaggio lo decidono tre controlli, che il guard
chiama: almeno una riga approvata e un'azienda emittente per diventare pronta, nessuna riga da emettere per chiudersi, nessuna riga emessa
per annullarsi.

Anche la nascita non passa di qui: una commessa nasce nello stato iniziale del vocabolario, e uno stato diverso è un errore. Chi la vuole
più avanti la crea e poi la porta avanti coi passaggi.

---

### Il contratto con l'interfaccia: `meta`

Un passaggio **manuale** diventa un pulsante, e deve dire quale azione è (`action_key`) e con quale testo si mostra (`label_key`): lo
impone un vincolo. Può chiedere una conferma (`requires_confirm`). Ogni riga deve dichiarare se è manuale.

Un passaggio **di processo** non diventa un pulsante, e chiesto a mano è un errore. Icona e colore non sono dati del database: li sceglie
l'interfaccia dall'azione.

---

### Spegnere, non cancellare

`attivo` toglie un passaggio senza perderne la storia. Per ogni coppia di stati c'è una riga sola, e uno stato non passa a sé stesso.

---

### Codici errore

La tabella non ne solleva. Un passaggio che non ammette esce come `E_COMMESSA_STATO_TRANSIZIONE_INVALIDA` dal guard; una nascita in uno
stato avanzato come `E_DOC_STATO_INIZIALE_NON_VALIDO`.

---

### Test

* `db/pgtap/vendite/test-commesse-transizioni-stati-v1.sql` — le righe della matrice, un passaggio ammesso e uno rifiutato.
* `db/pgtap/vendite/test-fn-available-actions-commessa-v1.sql` — i pulsanti che ne nascono.

---

### Note di migrazione

* 2026-06-07 — nasce: la commessa era l'unico documento senza una matrice, e nessun percorso la portava a pronta.
* 2026-10-26 — `IN_ESECUZIONE` esce dal percorso, «riapri» porta ad `APERTA`, e l'azione richiesta sta sulla riga del passaggio
  (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
