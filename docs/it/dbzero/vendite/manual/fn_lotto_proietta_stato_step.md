## 📘 Documentazione Concettuale – Funzione `vendite.fn_lotto_proietta_stato_step`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto, e il suo stato fiscale
> * [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline) — gli step, da cui lo stato ammesso
> * [vendite.recuperi_numeri_fatture](/dbzero/vendite/tabelle/recuperi_numeri_fatture) — la traccia che dice se il lotto è passato da un recupero
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_lotto](/dbzero/vendite/funzioni/fn_cambia_stato_lotto) — il verbo dei passaggi manuali
> * [vendite.fn_sync_lotto_fatture_stato](/dbzero/vendite/funzioni/fn_sync_lotto_fatture_stato) — allinea poi le fatture del lotto
> * [vendite.fn_lotto_sgancia_fatture](/dbzero/vendite/funzioni/fn_lotto_sgancia_fatture) — fa uscire le testate rimaste vuote
> * [vendite.trgfn_fatturazione_lotti_guard_stato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_stato) — giudica la matrice e il fermo
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — i passaggi di processo
> * [Fatturazione](/guide/fatturazione) — gli step della pipeline

---

### 🎯 Scopo Principale

Porta lo stato fiscale del lotto a quello dello step che la pipeline sta eseguendo: emessa, definitiva, inviata. È il
verbo di processo del lotto, e lo chiama il runner a ogni step.

---

### ⭐ Un passaggio di processo non chiede un permesso

Lo scrive la causa, cioè il giro. Il permesso di «numera» si chiede prima, quando l'operatore preme il pulsante; qui il lavoro
sta già girando. Resta il perimetro: il lotto si cerca fra quelli di chi agisce, e si blocca in scrittura.

---

### Quale stato si può chiedere

* Lo stato che il lotto ha già: niente da fare, e nessun errore.
* Altrimenti dev'essere quello di uno step **attivo** della pipeline per il tipo del lotto, massivo o giornaliero.
* ⛔ Mai lo stato iniziale: tornare in bozza è un gesto suo, con la sua pulizia.

La matrice dei passaggi, e la regola «un lotto fermo non diventa definitivo», le giudica il guard di transizione. Le fatture le
allinea poi `vendite.fn_sync_lotto_fatture_stato`.

---

### Le testate rimaste vuote dopo un recupero

Il recupero dei numeri lascia nel lotto le testate, vuote, e la rigenerazione le ritrova e le riempie. Quella che non ritrova
resta senza righe, e una fattura senza righe non si numera: fermerebbe il lotto intero.

Per questo, quando un lotto passato da un recupero lascia la bozza, le sue fatture senza righe **escono dal lotto**. È il solo
momento giusto: prima i task della bozza devono aver rigenerato, dopo viene la numerazione. La testata non si cancella, perché può
portare un PDF superato: resta una bozza vuota, fuori da ogni lotto. Lo sgancio e l'evento nel giornale sono di
`vendite.fn_lotto_sgancia_fatture`, la stessa sede che usa l'annullo.

⚠️ In un lotto mai passato da un recupero una testata vuota resta dov'è: lì è un difetto, e deve fermare la numerazione.

---

### ⚠️ Che cosa oggi non copre

* Il verbo gira come proprietario e non spegne all'ingresso la GUC del reset del lotto
  (`zeroerp.maintenance_reset_lotto_draft`). Se chi chiama la porta accesa, il guard di transizione trova la porta aperta e
  lascia passare senza i suoi controlli: la matrice e il lotto fermo. Resta il controllo fatto qui, che lo stato sia di uno
  step della pipeline (LO-1).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca il lotto o lo stato.
* `E_LOTTO_NON_TROVATO` — il lotto non c'è, o è fuori dal perimetro.
* `E_LOTTO_PARAMETRO_NON_COERENTE` — lo stato non è quello di uno step della pipeline del lotto, o è quello iniziale; anche
  dal guard, se il passaggio non è nella matrice.
* `E_PIPELINE_LOTTO_CRITICAL` — dal guard: il lotto è fermo.

---

### Test

* `db/pgtap/vendite/test-fattura-lotto-al-modello-v1.sql` — il giro porta il lotto allo step; lo stato iniziale e uno stato
  che non è uno step sono rifiutati.
* `db/pgtap/vendite/test-lotto-fermo-non-diventa-definitivo-v1.sql` — il lotto fermo.
* `db/pgtap/vendite/test-recupera-numeri-fatture-v1.sql` — le testate vuote dopo un recupero.

---

### Note di migrazione

* 2026-10-27 — nasce e prende il posto dell'`UPDATE` che il backend faceva da sé.
* 2026-12-25 — lo sgancio delle testate vuote passa alla sede comune con l'annullo.

---

{% include-markdown "signature-core.md" %}
