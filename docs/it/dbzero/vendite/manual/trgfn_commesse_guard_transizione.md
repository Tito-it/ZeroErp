## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_commesse_guard_transizione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la tabella su cui è montato
> * [vendite.transizioni_stati_commessa](/dbzero/vendite/tabelle/transizioni_stati_commessa) — la matrice dei passaggi ammessi
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — il vocabolario degli stati
>
> Approfondimento funzioni:
>
> * [script.fn_check_commessa_pronta_fatturazione](/dbzero/script/funzioni/fn_check_commessa_pronta_fatturazione) — che cosa impedisce di renderla pronta
> * [script.fn_check_commessa_chiudibile](/dbzero/script/funzioni/fn_check_commessa_chiudibile) — che cosa impedisce di chiuderla
> * [script.fn_check_commessa_annullabile](/dbzero/script/funzioni/fn_check_commessa_annullabile) — che cosa impedisce di annullarla
> * [script.fn_available_actions_commessa](/dbzero/script/funzioni/fn_available_actions_commessa) — i pulsanti, che leggono le stesse regole
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — solleva il primo motivo, con l'elenco intero nel contesto
> * [vendite.fn_cambia_stato_commessa](/dbzero/vendite/funzioni/fn_cambia_stato_commessa) — il verbo di stato dell'operatore
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il ciclo di vita della commessa

---

### 🎯 Scopo Principale

Rifiuta un cambio di stato della commessa che la matrice non ammette, o che la commessa non è in condizione di fare. Vale per ogni
strada che scrive lo stato, quindi nessuna applicazione può forzare un passaggio.

---

### Quando scatta

Prima di ogni aggiornamento di `vendite.commesse` che nomina lo stato. Se lo stato scritto è quello che c'era già, non controlla
niente. La nascita non è un passaggio: lo stato iniziale lo decide `script.trgfn_doc_stato_iniziale`.

---

### Prima la matrice, poi le condizioni

1. **Il passaggio deve esistere** ed essere attivo in `vendite.transizioni_stati_commessa`.
2. **Tre stati di arrivo hanno una condizione propria**:

| Verso | Che cosa serve |
| --- | --- |
| `PRONTA_FATTURAZIONE` | almeno una riga approvata, non emessa e col tipo di documento fiscale; un'azienda emittente sulla testata |
| `CHIUSA` | nessuna riga approvata ancora da emettere: la chiusura è irreversibile e la perderebbe |
| `ANNULLATA` | nessuna riga già emessa, anche se la fattura non è ancora definitiva |

---

### ⭐ Il guard solleva, non decide

Le condizioni stanno in tre funzioni di controllo, e le leggono anche i pulsanti dell'interfaccia
(`script.fn_available_actions_commessa`). Un pulsante spento e un rifiuto del database danno così la stessa ragione. La matrice
resta solo la forma del percorso.

Il rifiuto porta il codice del primo motivo e, nel contesto, l'elenco di tutti.

---

### Che cosa non controlla

Il permesso dell'operatore e il perimetro della sua azienda li controlla il verbo di stato, prima di scrivere. Che lo stato passi dal
verbo lo impone `script.trgfn_doc_stato_solo_dal_verbo`; la conferma dei documenti collegati, all'annullo, la chiede
`vendite.trgfn_doc_guard_annullo_con_legami`.

---

### ⚠️ Che cosa oggi non copre

* **La frase del passaggio non ammesso è sbagliata.** Il guard passa tre valori (l'id della commessa, lo stato di partenza, quello di
  arrivo) a un messaggio che ne ha due: l'operatore legge l'id al posto dello stato di partenza e lo stato di partenza al posto di
  quello di arrivo. I valori giusti stanno nel contesto dell'errore (CO-4).

Le condizioni si riconoscono dal codice dei tre stati di arrivo, non dai flag del vocabolario: un nuovo stato emittibile, o di
chiusura, entrerebbe senza la sua condizione.

---

### Codici errore

* `E_COMMESSA_STATO_TRANSIZIONE_INVALIDA` — il passaggio non è nella matrice, o è spento.
* `E_COMMESSA_NESSUNA_RIGA_APPROVATA` — verso `PRONTA_FATTURAZIONE`, nessuna riga che un giro prenderebbe.
* `E_COMMESSA_EMITTENTE_MANCANTE` — verso `PRONTA_FATTURAZIONE`, la testata non ha l'azienda emittente.
* `E_COMMESSA_CHIUSURA_CON_RIGHE_PENDENTI` — verso `CHIUSA`, ci sono righe approvate da emettere.
* `E_COMMESSA_ANNULLA_CON_RIGHE_EMESSE` — verso `ANNULLATA`, ci sono righe già emesse.

---

### Test

* `db/pgtap/vendite/test-commesse-transizioni-stati-v1.sql` — la matrice e il passaggio a pronta con e senza righe approvate.
* `db/pgtap/vendite/test-commessa-pronta-fatturazione-v1.sql` — guard e pulsante leggono lo stesso verdetto.
* `db/pgtap/vendite/test-guard-uscita-commessa-v1.sql` — chiusura e annullo.

---

### Note di migrazione

* 2026-08-04 — la condizione delle righe approvate, che era scritta nel trigger, passa alla funzione di controllo: il passaggio a
  pronta è diventato anche un pulsante, e le due risposte devono coincidere.

---

{% include-markdown "signature-core.md" %}
