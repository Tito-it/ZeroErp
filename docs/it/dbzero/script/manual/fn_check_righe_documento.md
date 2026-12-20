## 📘 Documentazione Concettuale – Funzione `script.fn_check_righe_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le righe dell'offerta
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe del contratto
>
> Approfondimento funzioni:
>
> * [script.fn_check_riga_documento_su_contesto](/dbzero/script/funzioni/fn_check_riga_documento_su_contesto) — la riga intera, giudicata una per una
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — l'emissione dell'offerta
> * [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato) — l'attivazione del contratto
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — spegne «Emetti» e il passaggio al contratto
> * [script.fn_available_actions_contratto](/dbzero/script/funzioni/fn_available_actions_contratto) — spegne «Attiva»
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — emissione e passaggio al contratto
> * [Gestione contratti](/guide/gestione-contratti) — l'attivazione

---

### 🎯 Scopo Principale

Le righe attive di un'offerta commerciale o di un contratto che la regola della riga intera non
ammette più: un motivo per riga, in ordine di riga, `[]` se sono tutte ammesse.

---

### ⭐ Le righe già scritte le ferma il primo passo che le usa

I guard di riga giudicano la riga quando la si scrive, ma la regola dipende da dati che stanno
fuori dalla riga: il listino operativo, la tipologia, il perimetro delle erogazioni dell'articolo.
Una riga ammessa ieri può non esserlo oggi. La intercetta il primo passo che la usa:

| Documento | Passo | Chi la chiama |
| --- | --- | --- |
| offerta commerciale | l'emissione | il guard di transizione dell'offerta, e la capability che spegne «Emetti» |
| offerta commerciale | il passaggio al contratto | la capability, che spegne l'azione |
| contratto | l'attivazione | il guard di transizione del contratto, e la capability che spegne «Attiva» |

Guard e capability chiamano questa stessa funzione, nello stesso ordine rispetto agli altri
motivi: il pulsante e il rifiuto non possono dissentire.

---

### Il motivo è del documento, e nomina la riga

Ogni riga non ammessa dà un motivo `E_DOC_RIGA_NON_AMMESSA` (`reason` `RIGA_NON_AMMESSA`,
`reason_key` `common.azione_reason.riga_non_ammessa`). I `valori` sono l'etichetta del documento e
il codice dell'articolo; il `dettaglio` porta la riga, l'articolo e, in `motivo_riga`, il primo
motivo della riga, col suo codice.

Il contesto del documento si legge una volta; per ogni riga cambia solo il tipo d'eccezione. Un
documento che non è un'offerta commerciale né un contratto solleva `E_DOC_TIPO_NON_GESTITO`.

`STABLE`, `SECURITY INVOKER`: legge le righe sotto le policy di chi chiama.

---

### ⚠️ Che cosa oggi non copre

* Quando la riga è fuori per l'erogazione o per la tipologia, il `motivo_riga` viene da
  `script.fn_check_riga_erogazione` ed è **senza `reason_key`**: l'interfaccia non sa tradurre il
  motivo di dettaglio.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il documento non è `OFFERTA_COMMERCIALE` né `CONTRATTO`.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test-righe-ammesse-ai-passi-e-annullo-v1.sql` — le righe
  non più ammesse all'emissione, al passaggio e all'attivazione.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il primo motivo, sollevato dai passi.

---

### Note di migrazione

* 2026-10-21 — nasce, per far rileggere le righe già scritte ai passi di offerta e contratto.

---

{% include-markdown "signature-core.md" %}
