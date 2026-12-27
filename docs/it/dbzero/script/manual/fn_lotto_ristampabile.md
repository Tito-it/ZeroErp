## 📘 Documentazione Concettuale – Funzione `script.fn_lotto_ristampabile`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — il vocabolario degli stati, da cui si legge la risposta
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
>
> Approfondimento funzioni:
>
> * [script.fn_available_actions_lotto](/dbzero/script/funzioni/fn_available_actions_lotto) — la capability del lotto, che aggiunge la ristampa dove questa dice di sì
> * [vendite.fn_accoda_stampe_lotto](/dbzero/vendite/funzioni/fn_accoda_stampe_lotto) — mette in coda le stampe delle fatture del lotto
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il lotto e il suo ciclo

---

### 🎯 Scopo Principale

Dice se in uno stato il lotto di fatturazione si ristampa, cioè se si possono rifare i PDF di tutte le sue fatture. Riceve lo **stato**, non il lotto: chi elenca molti lotti ha già lo stato di ognuno.

---

### La regola

Si ristampa quando le fatture sono **numerate**. Lo dice il vocabolario degli stati, con tre colonne insieme:

* `applica_lotto` — lo stato vale per un lotto;
* `congela_fiscale` — i dati fiscali non cambiano più;
* non `is_abortito` — non è lo stato d'annullo. Anche l'annullo congela, ma un lotto si annulla prima di avere i numeri.

Oggi rispondono di sì il lotto **definitivo** e quello **inviato**: le fatture sono le stesse.

Uno stato assente o `NULL` dà `false`.

---

### Che cosa non fa

Non è un passaggio di stato e non chiede un permesso: stampare è leggere. Non accoda niente, risponde soltanto.

---

### Test

* `db/pgtap/vendite/test-available-actions-lotto-v1.sql` — test 13-16: gli stati, lo stato assente, il lotto inviato e quello annullato.

---

{% include-markdown "signature-core.md" %}
