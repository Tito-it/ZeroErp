## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_attivita_guard_contratto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la prima tabella su cui è montato
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — la seconda
>
> Approfondimento funzioni:
>
> * [vendite.fn_check_contratto_provenienza](/dbzero/vendite/funzioni/fn_check_contratto_provenienza) — la regola
> * [vendite.trgfn_attivita_guard_listino_riga](/dbzero/vendite/funzioni/trgfn_attivita_guard_listino_riga) — il gemello sull'altra metà della provenienza

---

### 🎯 Scopo Principale

Una riga di commessa e la sua attività fatturabile portano il contratto da cui è venuto il prezzo. Questo guard rifiuta la scrittura
quando quel contratto non è del billing account della commessa. La regola sta in `vendite.fn_check_contratto_provenienza`: qui c'è solo
il **quando**.

---

### Quando scatta

* **Su due tabelle.** Il contratto nasce sulla riga di commessa e l'emissione lo copia sull'attività fatturabile; ma l'attività si può
  anche modificare da sola, quindi il guard sta su entrambe.
* **Dopo la scrittura**, perché giudica la riga **finale**, dopo ogni altro trigger.
* Senza contratto non fa niente. Su una modifica controlla solo se cambiano il contratto o la commessa: emissione e cambi di stato
  riscrivono lo stesso valore.

Viene prima del guard della riga di listino: su una riga che sbaglia tutte e due le provenienze parla il contratto, che è la scelta più a
monte.

---

### È un difetto di chi scrive, non dell'operatore

Il contratto non lo sceglie l'operatore: lo scrive il programma dal calcolo del prezzo. Per questo il codice è tecnico. La frase non
nomina il contratto, perché può essere di un'azienda che l'operatore non vede; i dati per la diagnosi stanno nel contesto dell'errore.

---

### Codici errore

* `E_ATTIVITA_CONTRATTO_INCOERENTE` — il contratto è di un altro billing account, della stessa azienda o di un'altra.

---

### Test

* `db/pgtap/vendite/test-guard-contratto-provenienza-v1.sql` — il contratto giusto che passa, quello di un altro cliente e quello di
  un'altra azienda rifiutati, l'attività fatturabile spostata su un altro cliente rifiutata.

---

### Note di migrazione

* 2026-10-21 — nasce.

---

{% include-markdown "signature-core.md" %}
