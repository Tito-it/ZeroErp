## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_fatturazione_commesse`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) · [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la commessa e le sue attività
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — lo stato della commessa
>
> Approfondimento viste:
>
> * [vendite.vw_dash_fatturazione_documenti](/dbzero/vendite/views/vw_dash_fatturazione_documenti) — l'unione delle aree, da cui si legge
> * [vendite.vw_dash_backlog_documenti](/dbzero/vendite/views/vw_dash_backlog_documenti) — dove una commessa ferma compare
>
> Approfondimento funzioni:
>
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — l'emissione, cioè il passo avanti
> * [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) — le aziende di chi legge
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — le lenti viste dall'operatore
> * [Gestione commesse](/guide/gestione-commesse) — approvazione ed emissione

---

### 🎯 Scopo Principale

Le commesse nei cruscotti della fatturazione: una riga per commessa e per mese di competenza, con quanto vale, quanto è già stato emesso e che cosa
ferma il resto.

È l'ultimo tratto prima della fattura. Il mese è quello delle attività, lo stesso con cui lavorano i lotti.

---

### Passata avanti vuol dire emessa

Il passo avanti di una commessa è l'**emissione** delle sue attività verso la fatturazione. Se poi l'attività è già su una fattura è un'informazione in
più, e qui non si guarda.

Il valore è prezzo per quantità delle attività, a imponibile.

---

### Che cosa conta nel totale

Contano solo le attività vive:

* un'attività **annullata** non conta;
* una **rifiutata** in approvazione non conta, a meno che sia già stata emessa: allora è passata avanti, e non va persa.

Un mese con sole attività escluse sparisce: non c'è niente da fatturare. Una commessa senza attività non compare.

---

### Perché è ferma

* `ATTIVITA_NON_APPROVATA` — almeno un'attività ferma aspetta ancora l'approvazione: è quello il collo di bottiglia;
* `ATTIVITA_NON_EMESSA` — sono tutte approvate, manca l'emissione.

Una commessa annullata non ha un motivo, ed esce dai confronti. Una riga che un documento ha mandato in commessa, e che non è ancora emessa, risulta ferma
**anche** nell'area di quel documento: il valore non è avanzato.

⚠️ La colonna della fase qui è sempre vuota, anche se il vocabolario degli stati della commessa ne ha una.

---

### ⚠️ Il perimetro passa due volte

Le commesse sono divise per azienda, come gli altri documenti. In più la vista filtra da sé sulle aziende dell'utente in sessione, e quel filtro vale
**anche** per chi scavalca le regole di visibilità:

* un amministratore generale vede tutto;
* un operatore vede le sue aziende;
* **senza un utente nella sessione non si vede niente**. Chi interroga a mano, o scrive un test, imposta prima l'utente.

L'azienda sta in `emittente_soggetto_ruolo_id`; `emittente_fiscale_id` è vuoto. Nelle altre aree è il contrario.

---

### Per ordinare per numero

Anno e progressivo sono quelli della commessa; la serie è sempre vuota, perché la commessa non ne ha una. Il progressivo è il numero nudo del registro: il
codice come testo non dà l'ordine quando le cifre aumentano.

---

### Test

* `db/pgtap/vendite/test-vw-dash-fatturazione-v1.sql` — valore, attività escluse, motivi e perimetro.

---

{% include-markdown "signature-core.md" %}
