## 📘 Documentazione Concettuale – Funzione `script.fn_guard_passaggio`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_passaggio](/dbzero/script/funzioni/fn_doc_passaggio) — la riga della matrice dei passaggi che il guard legge
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — l'altra metà del verbo di stato: la scrittura
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il guard che applica l'azione dichiarata sulla riga
> * [vendite.fn_guard_passaggio_lotto](/dbzero/vendite/funzioni/fn_guard_passaggio_lotto) — il guard del lotto, che lo chiama e aggiunge il livello d'area
>
> Guide:
>
> * [Il modello del documento di vendita — chi cambia lo stato](/guide/modello-documento-di-vendita#5-chi-cambia-lo-stato-il-verbo) — il verbo di stato e le sue due metà
> * [Il modello del documento di vendita — il permesso sul passaggio](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — l'azione dichiarata sulla riga della matrice

---

### 🎯 Scopo Principale

La prima riga del verbo di stato di un documento: controlla il permesso del passaggio chiesto, prima che il verbo scriva qualunque cosa.

---

### Il verbo di stato ha due metà

Ogni cambio di stato di un documento sul modello passa da un verbo, e il verbo comune ha due metà: questa, il **permesso** del passaggio, e `script.fn_doc_scrivi_stato`, la **scrittura** dello stato attraverso la porta. Le metà sono due perché i verbi dei documenti lavorano fra l'una e l'altra: la bolla scrive i prelievi dopo il permesso e prima dello stato, il reso i rientri e i carichi.

Lo chiamano il verbo comune dello stato e i verbi di stato dei documenti di vendita: bolla, preventivo, ordine, offerta, contratto e la sua cessazione, commessa, reso, lotto di fatturazione, attivazione della versione di listino. Il verbo lo chiama dopo aver preso la testata in esclusiva.

---

### Che cosa fa, secondo la riga del passaggio

| La riga del passaggio | Che cosa fa |
| --- | --- |
| non c'è, e lo stato chiesto è quello che il documento ha già | `E_DOC_GIA_NELLO_STATO`, prima di ogni lavoro del verbo |
| non c'è, per un cambio di stato | passa: il passaggio lo rifiuta il guard di transizione all'aggiornamento, perché la matrice ha un giudice solo |
| è di processo, non manuale | `E_DOC_PASSAGGIO_DI_PROCESSO`: lo scrive solo il verbo che ne è la causa |
| chiede un'azione | `script.fn_guard_azione`: senza l'azione, `E_PERMESSO_NEGATO` |
| non chiede un'azione | passa |

---

### Lo stato che il documento ha già si rifiuta qui

Il guard di transizione giudica i **cambi** di stato: quando lo stato non cambia esce subito, e deve farlo, perché riscrivere lo stesso stato salvando la riga intera è lecito. Una richiesta al verbo che non cambia niente (un secondo «Emetti», la stessa conferma inviata due volte) la vede solo il verbo: per questo la regola sta nella sua prima riga, comune a tutti i documenti, e parla prima dei controlli del verbo, come quelli della merce sulla bolla.

---

### ⚠️ Che cosa oggi non copre

**Un passaggio manuale senza azione non chiede al database nessun permesso.** Il guard lo lascia passare: il permesso sul documento lo controlla solo il backend, all'endpoint. Il guard del lotto di fatturazione aggiunge il livello d'area per i suoi verbi, che girano come proprietario; gli altri verbi di stato no.

---

### Codici errore

* `E_DOC_GIA_NELLO_STATO` — lo stato chiesto è quello che il documento ha già.
* `E_DOC_PASSAGGIO_DI_PROCESSO` — il passaggio non è manuale: lo scrive solo il verbo che ne è la causa.
* `E_PERMESSO_NEGATO` — dal guard dell'azione, quando la riga ne dichiara una e chi agisce non ce l'ha.
* `E_CONFIG_MANCANTE` — dal guard dell'azione, quando la riga dichiara un'azione che il catalogo non ha.

---

### Test

* `db/pgtap/script/test-doc-verbo-comune-e-porta-v1.sql` — il verbo comune: lo stato già raggiunto, il passaggio di processo, l'azione richiesta.
* I pgTAP «al modello» dei documenti di vendita (`db/pgtap/vendite/test-*-al-modello-v1.sql`) — i verbi di stato di ciascun documento.

---

### Note di migrazione

* 2026-10-25 — nasce col modello del documento di vendita: il permesso del passaggio si dichiara sulla riga della matrice.
* 2026-10-26 — rifiuta qui lo stato che il documento ha già.

---

{% include-markdown "signature-core.md" %}
