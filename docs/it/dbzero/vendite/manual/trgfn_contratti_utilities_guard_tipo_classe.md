## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_contratti_utilities_guard_tipo_classe`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — la tabella su cui è montato
> * [config.tipi_utenze](/dbzero/config/tabelle/tipi_utenze) — i tipi d'uso di ogni utility
> * [config.classi_utenze](/dbzero/config/tabelle/classi_utenze) — le classi, ciascuna di un tipo
> * [vendite.offerte_commerciali_utilities](/dbzero/vendite/tabelle/offerte_commerciali_utilities) — la scheda dell'offerta, dove questo controllo non c'è

---

### 🎯 Scopo Principale

Tiene coerenti tipo d'uso e classe d'utenza sulla scheda di fornitura di un contratto: o ci sono tutti e due e vanno d'accordo, o non c'è nessuno dei due.

---

### Due regimi, e nessuna via di mezzo

* **La utility ha i tipi d'uso** (energia elettrica, gas): tipo e classe sono **obbligatori**, e la classe deve appartenere a quel tipo.
* **La utility non li ha** (commercio): tipo e classe devono essere **vuoti**.

⭐ Il secondo caso è quello che si dimentica. Un tipo d'uso su un contratto di commercio non è un dato in più: non significa niente, e a valle il prezzo lo userebbe.

---

### ⚠️ Il regime si deduce dai dati

Non c'è un interruttore: una utility ha la dimensione se in `config.tipi_utenze` c'è almeno un suo tipo. Ne segue che **togliere** i tipi di una utility ne cambia il regime: da quel momento una scheda che li porta ancora scritti non si può più salvare, anche se era
giusta quando è nata. Va considerato prima di ripulire quella tabella.

---

### Quando scatta

Quando la scheda nasce, e quando cambia il tipo, la classe o la utility: un'altra utility può voler dire un altro regime.

Si giudica la scheda com'è dopo la scrittura. Chi corregge una voce sola non è rifiutato, se il risultato è coerente.

---

### ⚠️ Che cosa oggi non copre

* **Una classe che non esiste** è rifiutata come classe **incoerente**, perché il suo tipo risulta vuoto. Il verso è giusto, ma il messaggio porta fuori strada: quando il contesto non dice il tipo della classe, la classe non c'è.
* **I messaggi mostrano gli id** di classe, tipo e utility invece dei nomi (OC-10).

---

### Codici errore

* `E_CONTRATTO_UTILITY_TIPO_CLASSE_OBBLIGATORI` — la utility ha i tipi d'uso e ne manca uno dei due.
* `E_CONTRATTO_CLASSE_TIPO_INCOERENTE` — la classe è di un altro tipo, o non esiste.
* `E_CONTRATTO_UTILITY_SENZA_DIMENSIONE_TIPO_CLASSE_VIETATI` — la utility non ha i tipi d'uso e ne è stato scritto uno.

---

### Test

* `db/pgtap/vendite/test-contratti-utilities-guard-tipo-classe-v1.sql` — i due regimi e i tre rifiuti.

---

{% include-markdown "signature-core.md" %}
