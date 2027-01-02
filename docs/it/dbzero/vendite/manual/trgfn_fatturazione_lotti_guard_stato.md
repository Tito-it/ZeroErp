## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatturazione_lotti_guard_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — la tabella che protegge
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — gli stati: quali si applicano al lotto, quali congelano
> * [config.stati_doc_fiscale_transizioni](/dbzero/config/tabelle/stati_doc_fiscale_transizioni) — la matrice dei passaggi
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_segnalazioni_summary](/dbzero/vendite/views/vw_lotti_segnalazioni_summary) — la sede unica del verdetto «fermo»
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_lotto](/dbzero/vendite/funzioni/fn_cambia_stato_lotto) — il verbo dei passaggi manuali
> * [vendite.fn_lotto_proietta_stato_step](/dbzero/vendite/funzioni/fn_lotto_proietta_stato_step) — il verbo del giro della pipeline
> * [vendite.fn_lotto_riapri_in_bozza](/dbzero/vendite/funzioni/fn_lotto_riapri_in_bozza) — il ritorno in bozza
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset del lotto: la GUC e il proprietario
> * [vendite.fn_guard_lotto_fatture_stato_coerente](/dbzero/vendite/funzioni/fn_guard_lotto_fatture_stato_coerente) — l'altra metà della regola: lotto e fatture insieme
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — gli stati del lotto, in diagramma

---

### 🎯 Scopo Principale

Controlla ogni cambio dello stato fiscale di un lotto di fatturazione: lo stato d'arrivo deve valere per un lotto, il passaggio
dev'essere nella matrice, e un lotto fermo non diventa definitivo.

---

### I tre controlli

Scatta prima di ogni `UPDATE` dello stato, quando lo stato cambia davvero. Alla nascita non c'è: lo stato iniziale lo mette un
altro trigger, e che valga per il lotto lo garantisce un vincolo del vocabolario.

1. **La destinazione si applica al lotto** (`applica_lotto` del vocabolario). Uno stato della sola fattura è rifiutato.
2. **Il passaggio è una riga ammessa della matrice**, non riservata alla fattura. Se la riga dichiara un tipo di lotto, vale solo
   per i lotti di quel tipo.
3. **Un lotto fermo non entra in uno stato definitivo** (sotto).

Non dice chi può fare il passaggio: il permesso lo chiedono i verbi. E un `UPDATE` diretto non arriva fin qui, perché la porta
«solo dal verbo» lo ferma prima.

---

### ⭐ Un lotto fermo non diventa definitivo

La regola, decisa da Tid: *se un documento del lotto è in errore, gli altri non possono passare a uno stato definitivo; prima i
documenti non conformi si tolgono dal lotto, o si correggono e si rilancia lo step.*

* Vale quando il lotto sta per entrare in uno stato **congelato e non abortito**, letto dal vocabolario e non da un elenco di
  codici. Il verdetto lo dà la sede unica `vendite.vw_lotti_segnalazioni_summary`: segnalazioni critiche, fatture in errore,
  documenti in errore.
* Il rifiuto è `E_PIPELINE_LOTTO_CRITICAL`, lo **stesso codice** del runner della pipeline. La regola è una, i punti in cui si
  applica due: il runner si ferma prima, il database decide anche per chi scrive senza passare dal runner.
* Un passaggio che **non** congela, per esempio a Emessa, resta ammesso, e così l'**annullo**.

L'altra metà della regola sta nell'invariante lotto ↔ fatture, `vendite.fn_guard_lotto_fatture_stato_coerente`.

---

### La porta del reset del lotto

Il guard lascia passare la scrittura, senza controlli, quando la **porta del reset** è aperta: la GUC accesa **e** il
proprietario della tabella che scrive. Si apre mentre la pulizia lavora, e si richiude prima che il verbo vada avanti. ⛔
L'applicazione che accende la GUC da sé e scrive diretta non apre niente.

⭐ **Lo stato che i verbi del reset scrivono lo giudica questo guard.** L'annullo e il ritorno in bozza lo scrivono dopo la
pulizia, a porta richiusa. I loro passaggi (`DRAFT → ANNULLATA`, `EMESSA → DRAFT`) sono righe ammesse della matrice, e il fermo
non li riguarda: l'annullo è uno stato abortito, la bozza non congela.

---

### ⚠️ Che cosa oggi non copre

* **La porta si può trovare aperta anche fuori dalla pulizia.** I due verbi che scrivono lo stato girano come proprietario e non
  spengono la GUC all'ingresso: se chi li chiama l'ha accesa, il guard tace su tutti e tre i controlli (LO-1).
* **La frase del rifiuto nomina il valore sbagliato.** `E_LOTTO_PARAMETRO_NON_COERENTE` dice «(lotto_id …)», ma qui al posto del
  lotto arrivano l'id dello stato chiesto, quando la destinazione non vale per un lotto, o il tipo del lotto, quando il
  passaggio non è ammesso (LO-2).

---

### Codici errore

* `E_LOTTO_PARAMETRO_NON_COERENTE` — lo stato non si applica al lotto, oppure il passaggio non è ammesso.
* `E_PIPELINE_LOTTO_CRITICAL` — il lotto è fermo.

---

### Test

* `db/pgtap/vendite/test-lotto-fermo-non-diventa-definitivo-v1.sql` — il lotto fermo non diventa definitivo.
* `db/pgtap/vendite/test-stati-doc-transizioni-giornaliero.sql` — i passaggi della corsia giornaliera.
* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — con la GUC accesa dall'applicazione la porta resta chiusa; col
  permesso l'annullo riesce, e lo stato d'annullo passa da questo guard.

---

### Note di migrazione

* 2026-10-24 — il lotto fermo non entra in uno stato definitivo.
* 2026-11-25 — la porta del reset chiede anche il proprietario; prima bastava la GUC, che l'applicazione poteva accendere da
  sé, e che restava accesa fino a fine transazione.

---

{% include-markdown "signature-core.md" %}
