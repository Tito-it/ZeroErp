## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_aperto_documenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_dash_fatturazione_documenti](/dbzero/vendite/views/vw_dash_fatturazione_documenti) — i documenti di tutte le aree, da cui deriva
> * [vendite.vw_dash_aperto_riepilogo](/dbzero/vendite/views/vw_dash_aperto_riepilogo) — le card, contate su questa vista
> * [vendite.vw_dash_competenza_attivita](/dbzero/vendite/views/vw_dash_competenza_attivita) — la lente della competenza
> * [vendite.vw_dash_backlog_documenti](/dbzero/vendite/views/vw_dash_backlog_documenti) — la lente del backlog
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — le tre lenti viste dall'operatore

---

### 🎯 Scopo Principale

I documenti aperti che non sono ancora arrivati in commessa: il serbatoio da cui nasce la fatturazione, documento per documento.

Risponde a «quali documenti aperti, se conclusi, andrebbero in fattura ma non ci sono ancora arrivati, e in che fase sono?». Non ha un asse
del tempo: fotografa adesso.

---

### Chi c'è: cinque aree, quattro condizioni

Le aree sono preventivi, ordini, bolle, offerte e contratti. Un documento è nel serbatoio se:

* **non è una commessa**: la commessa è il traguardo, e la copre la lente della competenza;
* **non è annullato**, rifiutato o superato: conta l'esito negativo del suo stato;
* **non è già passato avanti** per intero. Un preventivo accettato e tutto smistato resta in corso, ma qui non c'è più;
* **non è chiuso**. Un preventivo evaso con una riga residua non è passato avanti per intero, ma è chiuso.

⚠️ Le ultime due condizioni servono entrambe: ognuna toglie documenti che l'altra lascerebbe.

---

### Il contratto entra ed esce

Una **bozza** di contratto non ha un giudizio sul passaggio, e resta nel serbatoio. Un contratto **attivo** c'è solo finché ha qualcosa da
mandare in commessa o un canone che non può partire: con tutto in commessa esce, come un ordine, e rientra quando matura il periodo
dopo. Un contratto cessato è chiuso, e non c'è.

---

### Il valore

È l'imponibile di preventivi, ordini e bolle. Offerte e contratti si contano e basta, e il loro valore è **vuoto**: vuol dire «non si
misura in euro», e zero direbbe una cosa falsa.

Fra ordine e bolla la stessa merce non si conta due volte: quando fattura la bolla, l'ordine porta solo ciò che resta da spedire.

Il motivo del fermo accompagna ogni riga come informazione; qui non filtra niente.

---

### ⭐ Un perimetro solo per card ed elenco

Le card e l'elenco che si apre da loro leggono questa vista: chi la interroga non ripete le condizioni. «Aperti da oltre tanti giorni» è un
filtro dell'elenco, sulla data del documento, e non cambia le card.

---

### ⚠️ Le colonne sono elencate una per una

La proiezione non eredita niente dalla vista a monte. Una colonna nuova nata là, come il nome dell'azienda o il progressivo, qui va aggiunta a
mano: se manca, a video esce vuota senza nessun errore.

---

### Per ordinare per numero

La lista mescola tipi diversi: si ordina per area, poi per anno, serie e progressivo, poi per codice. Anno, serie e progressivo sono vuoti per
preventivi, offerte e contratti, che non hanno un registro: fra loro ordina il codice.

---

### Chi vede che cosa

La vista gira coi privilegi di chi legge: ogni operatore vede i documenti delle sue aziende.

---

### Test

* `db/pgtap/vendite/test-vw-dash-aperto-v1.sql` — il perimetro e le card.
* `db/pgtap/vendite/test-vw-dash-contratti-giudizio-v1.sql` — il contratto che esce e rientra.
* `db/pgtap/vendite/test-viste-dash-emittente-v1.sql` — il nome dell'azienda.

---

### Note di migrazione

* 2026-07-08 — la vista smette di contare anche i documenti già passati avanti: senza un asse del tempo sommava tutta la storia.
* 2026-07-18 — entrano le bolle.
* 2026-10-31 — il contratto attivo si giudica: prima restava sempre nel serbatoio.

---

{% include-markdown "signature-core.md" %}
