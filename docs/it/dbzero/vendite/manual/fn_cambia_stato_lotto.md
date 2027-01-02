## 📘 Documentazione Concettuale – Funzione `vendite.fn_cambia_stato_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto, e il suo stato fiscale
> * [config.stati_doc_fiscale_transizioni](/dbzero/config/tabelle/stati_doc_fiscale_transizioni) — la matrice dei passaggi, con l'azione di ogni riga
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) — l'annullo, che la chiama dopo la pulizia
> * [vendite.fn_lotto_riapri_in_bozza](/dbzero/vendite/funzioni/fn_lotto_riapri_in_bozza) — il ritorno in bozza, che lo stato lo scrive da sé
> * [vendite.fn_lotto_proietta_stato_step](/dbzero/vendite/funzioni/fn_lotto_proietta_stato_step) — i passaggi del giro della pipeline
> * [vendite.fn_guard_passaggio_lotto](/dbzero/vendite/funzioni/fn_guard_passaggio_lotto) — il permesso, chiesto prima della pulizia
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — il controllo comune a tutti i documenti
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — come cambia stato un documento
> * [Fatturazione](/guide/fatturazione) — gli stati del lotto, in diagramma

---

### 🎯 Scopo Principale

Il verbo dei passaggi manuali dello stato fiscale di un lotto di fatturazione: porta il lotto nello stato chiesto, se la
matrice lo ammette e chi agisce ne ha il permesso.

Il gesto che oggi passa di qui è uno: l'**annullo** del lotto in bozza, che chiama questo verbo dopo la sua pulizia. La
fattura non ha pulsanti suoi: lo stato lo guida il lotto.

---

### Il ritorno in bozza e «numera» non passano di qui

* **Riporta in lavorazione** e il recupero dei numeri scrivono lo stato col nucleo comune
  `vendite.fn_lotto_riapri_in_bozza`. Le righe `EMESSA → DRAFT`, `DEFINITIVA → DRAFT` e `INVIATA → DRAFT` sono nella matrice, ma il
  permesso lo chiede il verbo della procedura.
* **Numera** è una riga manuale, perché ha un pulsante e un permesso, ma lo stato lo scrive il giro della pipeline quando il
  lavoro accodato dal pulsante gira: `vendite.fn_lotto_proietta_stato_step`.

---

### Il permesso sta sulla riga del passaggio

Il verbo chiede l'azione scritta sulla riga della matrice. La riga dell'annullo (`DRAFT → ANNULLATA`) non ne ha una, quindi
qui non si chiede niente: il livello sull'area `vendite` lo ha già chiesto l'annullo, **prima** della pulizia, con
`vendite.fn_guard_passaggio_lotto`.

Un passaggio che fa il sistema, come l'avanzamento della pipeline, non si chiede da qui. Nemmeno lo stato che il lotto ha già.

---

### ⚠️ Cambia solo lo stato

Non fa la pulizia (fatture cancellate, attività liberate) e non tocca lo stato operativo: lo fa chi lo chiama. Chiamato da solo su
un lotto con le fatture più avanti, il passaggio lo rifiuta la coerenza fra lotto e fatture.

Il lotto si blocca in scrittura e si cerca nel perimetro di chi agisce: fuori perimetro risponde come un lotto che non
esiste. Lo stato passa dalla porta «solo dal verbo», e lo giudica il guard di transizione del lotto
([vendite.trgfn_fatturazione_lotti_guard_stato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_stato)).

---

### ⚠️ Che cosa oggi non copre

* Il verbo gira come proprietario e non spegne all'ingresso la GUC del reset del lotto
  (`zeroerp.maintenance_reset_lotto_draft`), come fanno invece i verbi del reset. Se chi chiama la porta accesa, il guard di
  transizione trova la porta aperta e lascia passare senza i suoi controlli: la matrice, lo stato che si applica al lotto, il
  lotto fermo. Restano il controllo comune del passaggio e la coerenza fra lotto e fatture (LO-1).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — lotto nullo o non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non c'è, o è fuori dal perimetro.
* `E_STATO_WORKFLOW_NON_TROVATO` — il codice chiesto non è uno stato attivo.
* `E_DOC_GIA_NELLO_STATO` — il lotto è già lì.
* `E_DOC_PASSAGGIO_DI_PROCESSO` — è un passaggio che fa il sistema.
* `E_PERMESSO_NEGATO` — manca l'azione della riga.
* Dai guard della tabella: `E_LOTTO_PARAMETRO_NON_COERENTE` (passaggio fuori matrice) e `E_PIPELINE_LOTTO_CRITICAL` (lotto
  fermo).

---

### Test

* `db/pgtap/vendite/test-fattura-lotto-al-modello-v1.sql` — il verbo gira come proprietario; lo stato che il lotto ha già e il
  passaggio di processo sono rifiutati; un `UPDATE` diretto dello stato non passa.
* `db/pgtap/vendite/test-lotto-fermo-non-diventa-definitivo-v1.sql` — il lotto fermo.

---

### Note di migrazione

* 2026-10-27 — nasce come verbo dei pulsanti del lotto, col modello comune del documento di vendita.
* 2026-11-25 — l'annullo chiede il permesso del passaggio prima della pulizia, e la porta del reset è già chiusa quando questo
  verbo scrive.
* 2026-12-24 — il ritorno in bozza passa al nucleo comune `vendite.fn_lotto_riapri_in_bozza` e non chiama più questo verbo.

---

{% include-markdown "signature-core.md" %}
