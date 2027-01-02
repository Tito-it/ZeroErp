## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_lotto_fatture_guard_stato_coerente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il legame fra i due
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fatture_incoerenti](/dbzero/vendite/views/vw_lotti_fatture_incoerenti) — le fatture che divergono
>
> Approfondimento funzioni:
>
> * [vendite.fn_guard_lotto_fatture_stato_coerente](/dbzero/vendite/funzioni/fn_guard_lotto_fatture_stato_coerente) — la verifica, e il codice d'errore

---

### 🎯 Scopo Principale

Presidia un'invariante che coinvolge tre tabelle insieme: lo stato fiscale di una fattura resta coerente con quello
del lotto che la contiene. Riconosce da quale tabella è stata invocata, ricava il lotto toccato e delega la verifica
a `vendite.fn_guard_lotto_fatture_stato_coerente`.

Un lotto passato a DEFINITIVA con dentro fatture ancora provvisorie, o il contrario, dichiara una cosa e ne contiene
un'altra, e da lì in avanti ogni conteggio è sbagliato.

Questa funzione **non contiene la regola**: è il dispatcher. La regola vive in un posto solo, mentre i punti da cui
può essere violata sono tre.

---

### ⚠️ La verifica differita è il punto centrale, non un dettaglio

Un guard immediato qui **non funzionerebbe**. Portare un lotto a uno stato nuovo significa aggiornare il lotto e le
sue fatture: fra le due scritture esiste per forza un istante in cui l'invariante è violata. Un trigger immediato
bloccherebbe quell'istante, cioè l'operazione legittima.

I tre trigger sono vincoli differiti: si accodano e si valutano **alla fine della transazione**. Quello che conta è
lo stato finale, non il transitorio.

Due conseguenze operative:

* **l'errore arriva al `COMMIT`**, non all'istruzione che l'ha causato. Nello stack non c'è la riga colpevole: per
  trovarla si usa `vendite.vw_lotti_fatture_incoerenti`;
* **nei pgTAP che rendono immediati i vincoli il comportamento cambia**: un transitorio legittimo diventa un rosso.
  Un test che muove lotti e fatture insieme va scritto sapendo che questo guard esiste.

---

### Che cosa la fa scattare, e quale lotto verifica

| Dove | Quando | Quale lotto |
| --- | --- | --- |
| il lotto | cambia il suo stato fiscale | il lotto stesso |
| la fattura | nasce, o cambia il suo stato fiscale o il segno `critical` | il lotto che la contiene, letto dal ponte. Se non sta in nessun lotto non c'è niente da verificare |
| il legame | nasce, si cancella, o cambia lotto o fattura | il lotto del legame; se la riga passa da un lotto all'altro, **tutti e due** |

⭐ Una fattura sta in **un lotto solo**: lo garantisce il vincolo univoco sul ponte. Per questo dalla fattura si
ricava un lotto, non un elenco.

Quando una riga del ponte passa da un lotto all'altro si verifica anche quello di provenienza: il perimetro
dell'invariante è cambiato per tutti e due.

Le altre colonne del legame (lo stato d'esecuzione, le copie degli stati) non la fanno scattare: non spostano il
perimetro.

---

### Codici errore

Nessuno sollevato qui: il rifiuto è di `vendite.fn_guard_lotto_fatture_stato_coerente`, che ne porta il codice.

---

### Test

* `db/pgtap/vendite/test-guard-lotto-fatture-stato-coerente.sql` — i tre trigger esistono e sono differiti; il
  disallineamento fallisce a fine transazione.

---

{% include-markdown "signature-core.md" %}
