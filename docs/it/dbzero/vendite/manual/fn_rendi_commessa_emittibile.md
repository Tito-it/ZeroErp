## 📘 Documentazione Concettuale – Funzione `vendite.fn_rendi_commessa_emittibile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa che riceve l'invio
>
> Approfondimento funzioni:
>
> * [vendite.fn_approva_commessa_attivita](/dbzero/vendite/funzioni/fn_approva_commessa_attivita) — l'approvazione delle righe
> * [vendite.fn_commessa_proietta_stato_emittibile](/dbzero/vendite/funzioni/fn_commessa_proietta_stato_emittibile) — il passaggio della testata
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il push dei documenti in commessa

---

### 🎯 Scopo Principale

Dopo un invio in commessa, rende la commessa emittibile: approva le righe di **questo** invio e porta la testata nello stato che il
vocabolario dichiara emittibile. Restituisce quante righe ha approvato.

---

### Le righe da approvare

| Elenco ricevuto | Significato |
| --- | --- |
| assente (`NULL`) | nessun filtro: tutte le righe in bozza non emesse della commessa |
| vuoto | nessuna riga di questo invio è atterrata: niente da approvare, ma la testata si porta comunque allo stato emittibile |
| pieno | le sole righe dell'invio: le righe in bozza di altri invii non si toccano |

⭐ **Perché una funzione madre e non un trigger**: «le righe di questo invio» le conosce solo chi orchestra l'invio.

---

### Lo stato della testata

* Già emittibile: non cambia niente.
* `CHIUSA` o `ANNULLATA`: il passaggio si tenta e la matrice lo rifiuta. Non si invia in una commessa chiusa.
* Senza nemmeno una riga approvata da emettere il guard di transizione rifiuta, anche se l'elenco era vuoto.

È la conseguenza dell'invio: non chiede l'azione `cambia_stato_commessa`, che serve all'operatore per lo stesso passaggio.

La transazione la sceglie chi chiama: tutto o niente nell'invio singolo, una commessa alla volta in quello di massa.

---

### ⚠️ Che cosa oggi non copre

* **Con l'elenco vuoto nessuno controlla il perimetro.** L'approvazione è il solo passo che gira coi diritti di chi chiama, e con
  l'elenco vuoto si salta. Il passaggio di stato gira coi diritti del proprietario: una commessa di un'altra azienda, con almeno una
  riga approvata, diventerebbe pronta; una commessa che non esiste risponde zero, come «nessuna riga approvata» (CO-11).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca la commessa.
* `E_COMMESSA_NON_TROVATA` — dall'approvazione, quando l'elenco non è vuoto.
* Dal guard di transizione: `E_COMMESSA_STATO_TRANSIZIONE_INVALIDA` e i codici delle condizioni per diventare pronta.

---

### Test

* `db/pgtap/vendite/test-annullo-commessa-v1.sql` — la commessa resa emittibile dopo l'invio.

---

### Note di migrazione

* 2026-10-12 — nasce la madre: prima i due passi li faceva il backend (brief-db-annullo-a-valle-riapre-a-monte).
* 2026-10-26 — lo stato lo scrive la proiezione dal vocabolario, non più il verbo dell'operatore
  (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
