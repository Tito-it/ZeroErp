## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_offerta`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_offerta](/dbzero/vendite/funzioni/fn_cambia_stato_offerta) — il verbo che scrive lo stato
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — i legami che l'annullo riapre
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — la conferma, comune a tutti i documenti
> * [script.fn_check_offerta_annullabile](/dbzero/script/funzioni/fn_check_offerta_annullabile) — che cosa vieta l'annullo
> * [vendite.fn_annulla_contratto](/dbzero/vendite/funzioni/fn_annulla_contratto) — lo stesso verbo per il contratto
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — l'annullo e i legami
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — annullare un'offerta o una revisione

---

### 🎯 Scopo Principale

Annulla un'offerta commerciale, con la sua motivazione e dopo la conferma di ciò che l'annullo riapre. Restituisce quanti legami sono stati confermati, zero se non ce n'erano.

È tutto in una transazione.

---

### Prima ciò che vieta, poi la conferma, poi lo stato

1. **Ciò che vieta.** Un'offerta da cui vive un contratto o un ordine non si annulla (`E_OFFERTA_ANNULLO_CON_DOCUMENTI_VIVI`): prima si annulla quel documento.
2. **La conferma.** Annullare l'ultima revisione viva fa tornare **emessa** la revisione precedente, ed è un legame: chi annulla dichiara quanti ne ha visti, e se non corrispondono l'annullo è rifiutato
   (`E_DOC_ANNULLO_CON_LEGAMI`). Senza legami non c'è niente da confermare.
3. **Lo stato**, dal verbo di stato dell'offerta, con la **motivazione**, che per l'annullo è obbligatoria. Se l'offerta era accettata serve anche l'azione `emetti_offerta`. La revisione precedente torna emessa da
   sé.

---

### Il perimetro

Un'offerta che l'operatore non vede è come inesistente. La funzione gira coi diritti del proprietario, e per questo controlla da sé il perimetro di chi chiama.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — l'offerta non è indicata.
* `E_OFFERTA_NON_TROVATA` — l'offerta non c'è, o è fuori perimetro.
* `E_OFFERTA_ANNULLO_CON_DOCUMENTI_VIVI` — un contratto o un ordine vivo è nato dall'offerta.
* `E_DOC_ANNULLO_CON_LEGAMI` — i legami confermati non sono quelli di adesso.
* `E_OFFERTA_MOTIVAZIONE_OBBLIGATORIA` — manca la motivazione.

Passano anche gli altri rifiuti del verbo di stato.

---

### Test

* `db/pgtap/vendite/test-offerta-al-modello-v1.sql` — la conferma, la motivazione, la revisione che torna emessa.
* `db/pgtap/vendite/offerte_commerciali/test-offerte-rientro-padre-revisione-annullata.sql` — il rientro.
* `db/pgtap/vendite/offerte_commerciali/test-righe-ammesse-ai-passi-e-annullo-v1.sql` — l'annullo di un'offerta accettata.

---

### Note di migrazione

* 2026-10-26 — nasce coi verbi dell'offerta (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
