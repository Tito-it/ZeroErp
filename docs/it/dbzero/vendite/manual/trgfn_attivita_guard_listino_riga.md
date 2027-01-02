## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_attivita_guard_listino_riga`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la prima tabella su cui è montato
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — la seconda
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la riga di listino citata
>
> Approfondimento funzioni:
>
> * [vendite.fn_check_listino_provenienza](/dbzero/vendite/funzioni/fn_check_listino_provenienza) — la regola
> * [vendite.trgfn_attivita_guard_contratto](/dbzero/vendite/funzioni/trgfn_attivita_guard_contratto) — il gemello sul contratto
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — l'altra regola sulla riga di listino citata

---

### 🎯 Scopo Principale

Una riga di commessa e la sua attività fatturabile portano la provenienza del prezzo: la riga di listino che l'ha dato e, sulla
commessa, la versione del listino. Questo guard rifiuta la scrittura quando quella provenienza non è ammessa. La regola sta in
`vendite.fn_check_listino_provenienza`: qui c'è solo il **quando**.

---

### Che cosa non è ammesso

* Una riga di listino di un altro articolo, di un'altra unità di misura o, sulla commessa, di un'altra versione.
* Un listino di un'altra azienda rispetto alla commessa.
* Una versione in bozza: mai un prezzo da una bozza.

---

### Quando scatta

* **Dopo la scrittura**, perché giudica la riga **finale**: articolo e unità di misura non devono poter cambiare per una strada che il
  guard non vede.
* Senza riga di listino **e** senza versione non fa niente. Una riga con la sola versione si giudica per azienda e bozza.
* Su una modifica controlla solo se cambia la riga di listino, l'articolo, l'unità di misura, la versione o la commessa: emissione e
  cambi di stato non rileggono il listino.
* L'attività fatturabile non ha la versione: lì azienda e bozza si giudicano sulla versione della riga di listino.

---

### Perché sta sulla tabella

La provenienza la scrivono strade diverse: la madre del push, il riallineamento del prezzo nel backend, che aggiorna la riga direttamente,
e l'emissione, che la copia. Sulla tabella il guard le copre tutte.

---

### È un difetto di chi scrive, non dell'operatore

La riga di listino la trova il programma, cercandola proprio per articolo, unità di misura e versione. Per questo i tre codici sono
tecnici. Il primo dice quale riga di listino; gli altri due non nominano il listino, perché può essere di un'azienda che l'operatore non
vede.

Sulla commessa, la riga di listino senza la versione la rifiuta già il vincolo `chk_commesse_attivita_listino_riga_con_versione`. Che
articolo, unità di misura e versione di una riga di listino non cambino dopo la nascita lo tiene il blocco di colonna del listino
(`E_LISTINO_RIGA_IDENTITA_IMMUTABILE`).

---

### Codici errore

* `E_ATTIVITA_LISTINO_RIGA_INCOERENTE` — articolo, unità di misura o versione diversi.
* `E_ATTIVITA_LISTINO_EMITTENTE_DIVERSO` — il listino è di un'altra azienda.
* `E_ATTIVITA_LISTINO_VERSIONE_BOZZA` — la versione è in bozza.

---

### Test

* `db/pgtap/vendite/test-guard-listino-riga-coerente-v1.sql` — la riga coerente che passa, i rifiuti di coerenza, il listino di un'altra
  azienda, la versione in bozza, l'attività fatturabile spostata su un'altra unità di misura.

---

### Note di migrazione

* 2026-10-15 — nasce sulla coerenza della riga; il giorno dopo si aggiungono azienda e bozza
  (brief-db-coerenza-listino-della-riga-di-commessa).

---

{% include-markdown "signature-core.md" %}
