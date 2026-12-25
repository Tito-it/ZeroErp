## 📘 Documentazione Concettuale – Funzione `vendite.fn_lotto_sgancia_fatture`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il legame fra lotto e fattura
> * [vendite.event_log](/dbzero/vendite/tabelle/event_log) — il giornale
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) — l'annullo del lotto, che la chiama
> * [vendite.fn_elimina_fattura_da_lotto](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto) — «togli la fattura», che la chiama
> * [vendite.fn_lotto_proietta_stato_step](/dbzero/vendite/funzioni/fn_lotto_proietta_stato_step) — il passo della pipeline, che la chiama
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri e le vie d'uscita da un lotto

---

### 🎯 Scopo Principale

Toglie delle fatture da un lotto e lo scrive nel giornale del lotto, con l'evento `LOTTO_TESTATE_SGANCIATE`: quali
fatture e quante. La fattura non si cancella: resta una bozza vuota fuori da ogni lotto, coi suoi PDF superati.

---

### Quali fatture, lo decide chi chiama

| Chi chiama | Quali fatture escono |
| --- | --- |
| il passo della pipeline, quando un lotto passato da un recupero lascia la bozza | le testate che la rigenerazione non ha ritrovato, rimaste senza righe |
| l'annullo del lotto, e «togli la fattura» | le fatture recuperate con soli PDF superati, dopo averle svuotate |

I due criteri sono diversi, la scrittura è una.

Con un elenco vuoto, o di fatture che non sono in quel lotto, non scrive niente e non lascia nessun evento.

---

### Chi la chiama

È **riservata al proprietario**: l'applicazione non la può eseguire. Non chiede permessi e non guarda il perimetro: ci
arriva solo chi è già passato da un verbo, che tiene il lotto bloccato.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — lotto assente o non positivo.

---

### Test

* `vendite/test-annulla-lotto-dopo-recupero-v1.sql` — l'uscita con l'annullo e con «togli la fattura», e la funzione chiusa all'applicazione.
* `vendite/test-recupera-numeri-fatture-v1.sql` — l'uscita quando il lotto lascia la bozza.

---

{% include-markdown "signature-core.md" %}
