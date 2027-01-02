## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_preventivi_guard_annullamento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la tabella su cui è montato
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — quale stato è un annullo
>
> Approfondimento funzioni:
>
> * [script.fn_check_preventivo_annullabile](/dbzero/script/funzioni/fn_check_preventivo_annullabile) — la regola: i motivi che vietano
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — solleva il primo motivo
> * [vendite.trgfn_preventivi_guard_transizione](/dbzero/vendite/funzioni/trgfn_preventivi_guard_transizione) — la matrice, che parla dopo
> * [vendite.trgfn_doc_guard_annullo_con_legami](/dbzero/vendite/funzioni/trgfn_doc_guard_annullo_con_legami) — l'avviso quando c'è qualcosa da ritirare
> * [vendite.fn_annulla_preventivo](/dbzero/vendite/funzioni/fn_annulla_preventivo) — il verbo dell'annullo
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — annullare un preventivo che ha generato altro

---

### 🎯 Scopo Principale

Rifiuta l'annullo di un preventivo che ha un ordine vivo, o che ha righe già emesse dalla commessa: l'annullo cancellerebbe il capostipite di
una catena che continua a esistere.

La regola non è scritta qui: i motivi li elenca `script.fn_check_preventivo_annullabile`, e questo guard solleva soltanto.

---

### Che cosa vieta, e che cosa no

* **Un ordine nato dal preventivo**, in qualunque stato tranne annullato. Conta anche un ordine in bozza: prima si annulla quello. Un ordine
  già annullato non conta, perché un documento morto non deve bloccare il suo per sempre.
* **Righe già emesse dalla commessa**: a valle c'è lavoro in viaggio verso una fattura.

⚠️ **Essere entrato in una commessa non basta a vietare.** Se le righe non sono ancora emesse il preventivo si annulla, con la conferma: la
chiede un altro guard, e la raccoglie il verbo dell'annullo.

---

### ⭐ Pulsante e database dicono la stessa cosa

La stessa funzione la legge la capability del preventivo per spegnere «Annulla» col motivo. Se la regola cambia, cambia in un posto solo.

---

### Quando scatta

Quando lo stato cambia davvero **verso uno stato di annullo**, quello che il vocabolario marca come tale. Ogni altro passaggio esce subito.

---

### Il codice dell'errore è quello del motivo

Chi legge riceve la causa vera, col numero del preventivo nella frase, e non un generico «non annullabile». Due conseguenze:

* i codici possibili si cercano nella funzione che li costruisce, non qui;
* se i motivi sono più d'uno la frase dice il primo, e gli altri stanno nel contesto dell'errore. Tolto il primo ostacolo, il secondo
  tentativo può fermarsi sul successivo.

---

### ⚠️ Parla prima del guard di transizione

I trigger della tabella scattano in ordine di nome, e questo viene prima di quello della matrice. Su un preventivo con un ordine vivo,
quindi, si legge sempre il motivo del divieto, mai «transizione non ammessa».

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PREV_ORDINE_GIA_GENERATO` | c'è un ordine non annullato nato dal preventivo |
| `E_PREV_ANNULLA_COMMESSA_EMESSA` | la commessa ha già emesso righe del preventivo |

---

### Test

* `db/pgtap/vendite/test-preventivo-stati-dal-vocabolario-v1.sql` — l'ordine vivo che vieta, la frase col numero, la marca di annullo spostata
  su un altro stato.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il passaggio del primo motivo, comune a tutti i guard che sollevano da una check.

---

### Note di migrazione

* 2026-08-26 — cade il divieto per chi è solo entrato in commessa: da quando l'annullo ritira le righe non emesse, una via d'uscita c'è.
* 2026-12-20 — la frase porta il numero del preventivo; prima usciva col segnaposto vuoto.

---

{% include-markdown "signature-core.md" %}
