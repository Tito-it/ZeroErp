## 📘 Documentazione Concettuale – Tabella `vendite.recuperi_numeri`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.recuperi_numeri_fatture](/dbzero/vendite/tabelle/recuperi_numeri_fatture) — le fatture liberate da ogni atto
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori che un recupero abbassa
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupero_fatture_insieme](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme) — la domanda: che cosa libera un punto di partenza
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri di fatture non inviate
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — i registri che scadono, e questo che non scade

---

### 🎯 Scopo Principale

È il registro dei recuperi di numeri di fattura. Ogni riga è un **atto**: una volta in cui la procedura di recupero ha
liberato la coda di uno o più contatori, riportando in bozza i lotti che li avevano numerati.

Risponde a una domanda che nessun altro registro tiene abbastanza a lungo: «perché questo numero è stato dato due
volte?». Dice da quale punto si è partiti, chi l'ha fatto, perché, e com'erano i contatori prima e dopo.

---

### Tre regole

* **Sola aggiunta.** Una riga non si modifica e non si cancella, nemmeno da chi amministra il database. Il rifiuto è
  `E_RECUPERO_TRACCIA_IMMUTABILE`.
* **Non scade.** I diari del lotto e della fattura si puliscono dopo 750 giorni. I numeri liberati di un registro
  fiscale sono un fatto da tenere più a lungo: questa tabella non ha una scadenza.
* **La scrive solo la procedura.** L'applicazione la legge soltanto. Un operatore vede gli atti delle aziende su cui
  lavora.

---

### Che cosa porta un atto

* **Il punto di partenza**: registro, anno del contatore (`0` per la numerazione continua), serie e primo numero
  liberato.
* **Chi e perché**: la credenziale di chi ha lanciato il recupero e il motivo che ha scritto. Il motivo è obbligatorio.
* **La dichiarazione** (`dichiarata_nessuna_copia`): vera se un PDF era uscito dal sistema e chi ha lanciato il recupero
  ha dichiarato che nessun cliente ne ha più una copia. Falsa vuol dire «non richiesta». Un recupero fatto prima del
  27 dicembre 2026 può avere l'avviso del PDF uscito e la dichiarazione falsa: allora non si chiedeva.
* **Tre fotografie del momento**, in `jsonb`:
  * `contatori` — ogni contatore toccato, col numero e la data di prima e di dopo. Un recupero può toccarne più di
    uno: un lotto numera su più registri e serie, e si libera intero;
  * `avvisi` — ciò che l'operatore ha letto e accettato confermando (il PDF già uscito, il plafond sopra il tetto);
  * `plafond_movimenti` — i movimenti di plafond IVA che il recupero ha cancellato. Dopo l'atto nel loro registro
    non ci sono più: restano qui.

---

### Chi la scrive

Il solo verbo [`vendite.fn_recupera_numeri_fatture`](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture).

---

{% include-markdown "signature-core.md" %}
