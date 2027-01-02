## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ddt_guard_transizione_approvazione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — i componenti dei kit, col prezzo e la sua approvazione
>
> Approfondimento funzioni:
>
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — i prezzi in attesa o rifiutati, per tutti i documenti
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — la sede delle regole dell'emissione
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — il componente in attesa non si modifica
> * [vendite.trgfn_ddt_guard_transizione](/dbzero/vendite/funzioni/trgfn_ddt_guard_transizione) — i passaggi ammessi

---

### 🎯 Scopo Principale

Ferma l'emissione di una bolla che vende con un prezzo non autorizzato, o con un componente di kit ancora senza prezzo.

---

### I tre motivi

* un prezzo aspetta l'approvazione (`E_DOC_PREZZO_PENDENTE`);
* un prezzo è stato rifiutato (`E_DOC_PREZZO_RIFIUTATO`);
* un componente acceso non ha un prezzo (`E_DOC_COMPONENTI_PENDING_VALORIZZAZIONE`).

Un componente **spento** non conta.

---

### ⭐ Solo se la bolla vende

Se la causale non è fatturabile nessuno dei tre si guarda. Un kit in conto visione viaggia senza prezzi, e un prezzo da approvare non ha niente da dire su una
bolla che non produce valore. È la stessa regola dei prezzi di riga, un livello più sotto.

---

### Chi decide, e chi solleva

Le regole le valuta `script.fn_check_ddt_emittibile`, la stessa che spegne il pulsante «Emetti»; il guard ne solleva i soli motivi del prezzo, quando la bolla entra
nello stato di emissione. Il prezzo non autorizzato è chiesto allo stesso modo da preventivo, contratto, offerta e ordine.

Nella frase c'è **quanti** prezzi fermano la bolla; quali, riga e componente, sta nel contesto.

⚠️ `E_COMPONENTE_PREZZO_PENDENTE` non è un codice di questa funzione: è del controllo di riga, che impedisce di modificare un componente in attesa.

---

### Codici errore

I tre elencati sopra.

---

### Test

* `db/pgtap/vendite/test-ddt-componenti-senza-prezzo-v1.sql` — il kit senza prezzo su una bolla che vende e su una che non vende.
* `db/pgtap/vendite/test-ddt-stati-dal-vocabolario-v1.sql` — lo stato di emissione letto dal vocabolario.

---

### Note di migrazione

* 2026-08-19 — i motivi si chiedono solo se la causale vende (brief-ddt-righe-senza-prezzo).
* 2026-09-24 — anche il prezzo rifiutato ferma la bolla, e il componente spento non conta più (brief-db-preventivi-congelamento-pricing).

---

{% include-markdown "signature-core.md" %}
