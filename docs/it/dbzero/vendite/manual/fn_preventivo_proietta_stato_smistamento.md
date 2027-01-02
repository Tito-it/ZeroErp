## 📘 Documentazione Concettuale – Funzione `vendite.fn_preventivo_proietta_stato_smistamento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il documento di cui si aggiorna lo stato
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_ha_residuo_ordine](/dbzero/vendite/funzioni/fn_preventivo_ha_residuo_ordine) — la strada della merce
> * [vendite.fn_preventivo_ha_residuo_commessa](/dbzero/vendite/funzioni/fn_preventivo_ha_residuo_commessa) — la strada dei servizi
> * [vendite.fn_preventivo_in_smistamento](/dbzero/vendite/funzioni/fn_preventivo_in_smistamento) — da dove si parte
> * [vendite.trgfn_commesse_attivita_proietta_stato_preventivo](/dbzero/vendite/funzioni/trgfn_commesse_attivita_proietta_stato_preventivo) — chi la chiama dalla commessa
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — la gemella dell'ordine
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — quando il preventivo diventa evaso
> * [Gestione commesse](/guide/gestione-commesse) — che cosa riapre l'annullo di una commessa

---

### 🎯 Scopo Principale

Porta un preventivo nello stato che il suo smistamento dice: evaso quando tutte le righe sono andate a destinazione, di nuovo accettato
quando una torna da smistare.

---

### La regola

Ogni riga va da una parte sola: la merce nell'ordine, i servizi in commessa.

| Stato di oggi | Residuo su almeno una strada? | Diventa |
| --- | --- | --- |
| lo stato di accettazione | no | `EVASO` |
| `EVASO` | sì | lo stato di accettazione |
| qualunque altro | — | niente |

La stessa regola vale **all'andata**, quando lo smistamento svuota le strade, e **al ritorno**, quando annullare l'ordine o la commessa ne
riapre una. Un preventivo che non esiste non è un errore: non succede niente.

---

### Quali stati, e come si riconoscono

Lo stato di accettazione è quello che il vocabolario marca con la colonna `accettazione`: lo stesso da cui la capability e lo smistamento
verso l'ordine aprono il lavoro, quindi la proiezione parte da dove lo smistamento lavora.

`EVASO` si nomina col codice: è la destinazione del processo, come la nomina la riga della matrice.

---

### ⭐ Una sede sola

La chiamano tutte le strade che muovono un residuo:

* lo smistamento verso l'ordine;
* l'annullo dell'ordine, che libera le righe del preventivo;
* il trigger sulle righe di commessa: invio, ritiro, annullo della commessa.

Chi aggiunge una strada nuova chiama questa funzione, e non riscrive la regola.

---

### È il verbo dei passaggi di processo

L'andata e ritorno fra accettato ed evaso non si chiede a mano: nella matrice sono passaggi di processo, e li scrive solo questa funzione,
attraverso la porta dei documenti. Il passaggio lo giudica comunque il guard di transizione.

Per passare dalla porta gira coi diritti del proprietario. Non controlla il perimetro: lo stato è la conseguenza dei residui, non una scelta
di chi chiama, e il perimetro di chi agisce lo controllano i chiamanti.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_VENDITE_CHIAMATA_NON_VALIDA` | identificativo del preventivo assente, zero o negativo |
| `E_CONFIG_MANCANTE` | lo stato di destinazione non c'è nel vocabolario |

---

### Test

* `db/pgtap/vendite/test-annullo-commessa-v1.sql`, `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — l'andata e il ritorno, per
  le due strade.
* `db/pgtap/vendite/test-fn-push-preventivo-a-ordine-v1.sql` — evaso nella stessa transazione dell'ordine, o niente di tutti e due.
* `db/pgtap/vendite/test-preventivo-stati-dal-vocabolario-v1.sql` — la marca di accettazione spostata su un altro stato.

---

### Note di migrazione

* 2026-10-12 — la regola stava in tre posti su due livelli: due copie nel database, e il passaggio a evaso che il backend tentava dopo
  l'invio in commessa (brief-db-annullo-a-valle-riapre-a-monte).

---

{% include-markdown "signature-core.md" %}
