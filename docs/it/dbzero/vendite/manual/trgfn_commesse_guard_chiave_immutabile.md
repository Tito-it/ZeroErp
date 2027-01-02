## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_commesse_guard_chiave_immutabile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la tabella su cui è montato
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe che rendono ferma la chiave
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — costruisce la chiave, di undici elementi
> * [vendite.fn_resolve_termini_pagamento](/dbzero/vendite/funzioni/fn_resolve_termini_pagamento) — legge le condizioni dalla commessa
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset del lotto: la GUC e il proprietario

---

### 🎯 Scopo Principale

Impedisce di modificare le **condizioni di pagamento** di una commessa
(`termine_pagamento_id`, `modalita_pagamento_id`) quando la commessa **ha già
attività collegate**.

---

### 🔑 Perché quelle due colonne sono «chiave»

Termine e modalità sono due degli undici **elementi della chiave di
raggruppamento** di `fn_get_or_create_commessa`. Due documenti con condizioni
diverse aprono commesse diverse.

Cambiarle a posteriori su una commessa che ha già raccolto lavoro significa
**spostare sotto una chiave nuova ciò che era stato raggruppato sotto quella
vecchia**: la commessa non corrisponde più al criterio che l'ha generata, e la
prossima aggregazione non la ritrova.

---

### 🚦 La soglia è «ha attività collegate», NON lo stato

Scelta deliberata. Il danno non è che la commessa sia avanzata di stato: è che
**qualcosa sia già stato raggruppato** sotto la chiave vecchia.

Conseguenze pratiche:

- commessa ancora **vuota** → modifica **ammessa**, anche se lo stato è avanzato;
- commessa con attività → **respinta**, anche se è appena nata.

Riscrivere lo **stesso** valore è sempre ammesso (`IS DISTINCT FROM`): un `UPDATE`
che non cambia nulla non deve fallire.

---

### Perimetro stretto: `UPDATE OF` le due colonne

Il trigger si sveglia **solo** quando quelle due colonne sono nell'elenco
dell'`UPDATE`. Tutto il resto della commessa resta liberamente modificabile.

⭐ Il perimetro è stretto per prudenza: gli aggiornamenti che già girano sulla commessa, come il cambio di
stato, non nominano quelle due colonne e non svegliano il guard.

---

### La porta del reset del lotto

Il guard lascia passare la scrittura quando la **porta del reset del lotto** è aperta. La legge
[`vendite.fn_porta_reset_lotto_aperta`](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta), che
risponde sì solo se la GUC `zeroerp.maintenance_reset_lotto_draft` è accesa **e** chi scrive è il
proprietario della tabella.

La aprono solo funzioni che girano coi diritti del proprietario: la pulizia di un lotto, la correzione o
l'eliminazione di una fattura. ⛔ Per l'applicazione la porta è sempre chiusa: accendere la GUC da sé e
scrivere diretta non apre niente.

---

### 💡 La decisione che questo guard protegge

Il termine «personalizzato» di un documento **non si insegue a valle** risalendo
dalla fattura alla sorgente: **spacca la commessa alla fonte**.

Una commessa raccoglie documenti di tipi diversi, e **contratti e DDT non hanno colonne di
pagamento**. Risalire spaccherebbe le fatture per *assenza del campo*, non per
una scelta di qualcuno.

Decidendo alla fonte, la divergenza si vede al push. Questo guard è ciò che
impedisce di annullarla dopo.

---

### ⚠️ Che cosa oggi non copre

* **Gli altri elementi della chiave.** Con le attività dentro restano modificabili il tipo di commessa, la politica
  di fatturazione, la fatturazione immediata, la priorità operativa, il periodo di competenza e l'utility. La ragione
  del guard, non spostare sotto una chiave nuova ciò che è già raggruppato, vale anche per loro. Azienda e billing
  account hanno un guard che li tiene coerenti fra loro, non fermi (CO-10).

---

### Codici errore

* `E_COMMESSA_CHIAVE_IMMUTABILE` — si cambia una condizione di pagamento su una commessa con attività.

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — con la GUC accesa dall'applicazione
  la porta resta chiusa.

---

### Note di migrazione

* 2026-08-01 — nasce quando le condizioni di pagamento entrano nella chiave della commessa.
* 2026-11-25 — la porta del reset si legge da `vendite.fn_porta_reset_lotto_aperta` e chiede anche
  il proprietario; prima bastava la GUC, che l'applicazione poteva accendere da sé
  (brief-db-porte-aperte-dalla-sola-guc, giro 1-7).

---

{% include-markdown "signature-core.md" %}
