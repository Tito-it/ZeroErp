## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_fatturazione_documenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.motivi_fermo](/dbzero/config/tabelle/motivi_fermo) — la classe e l'azione di ogni motivo
>
> Approfondimento viste:
>
> * [vendite.vw_dash_fatturazione_preventivi](/dbzero/vendite/views/vw_dash_fatturazione_preventivi) · [vendite.vw_dash_fatturazione_ordini](/dbzero/vendite/views/vw_dash_fatturazione_ordini) · [vendite.vw_dash_fatturazione_ddt](/dbzero/vendite/views/vw_dash_fatturazione_ddt) · [vendite.vw_dash_fatturazione_offerte](/dbzero/vendite/views/vw_dash_fatturazione_offerte) · [vendite.vw_dash_fatturazione_contratti](/dbzero/vendite/views/vw_dash_fatturazione_contratti) · [vendite.vw_dash_fatturazione_commesse](/dbzero/vendite/views/vw_dash_fatturazione_commesse) — le sei aree, ognuna con le sue regole
> * [vendite.vw_dash_aperto_documenti](/dbzero/vendite/views/vw_dash_aperto_documenti) · [vendite.vw_dash_backlog_documenti](/dbzero/vendite/views/vw_dash_backlog_documenti) — le due lenti che la leggono
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — le tre lenti viste dall'operatore

---

### 🎯 Scopo Principale

Tutti i documenti che portano alla fatturazione, in una lista sola: quanto vale ognuno, quanto è già passato avanti e, se è fermo, perché.

Unisce sei aree: preventivi, ordini, bolle, offerte, contratti e commesse. È la base delle lenti del serbatoio e del backlog.

---

### ⭐ Non aggiunge uno stato ai documenti

Che un documento sia passato avanti si ricava da ciò che l'invio in commessa scrive già: nessuno lo registra a parte, e niente può restare
indietro.

La regola è la stessa che decide che cosa resta da mandare: un'attività di commessa conta solo se è **emessa**. Una riga già in commessa ma non
emessa è ancora ferma, e risulta tale sia nella sua area sia fra le commesse.

---

### Una riga per documento, salvo le commesse

Ogni documento ha una riga sola. La commessa ne ha una **per mese di competenza** delle sue attività.

Le regole di ogni area (che cosa vale il documento, quando è passato avanti, perché è fermo) stanno nella scheda della sua vista. Chi consulta i
cruscotti passa da questa o dalle due lenti, non dalle viste di area.

Due cose da sapere:

* **non tutte le bolle** ci sono: solo quelle che fattureranno davvero;
* **i resi non ci sono**, perché vanno nel verso opposto. Compaiono solo nel backlog.

---

### Il significato delle colonne comuni

* **`area`** è il codice della sorgente del documento.
* **Il valore** è l'imponibile. Per offerte e contratti è vuoto: quelle aree si contano e basta.
* **Le unità** sono le righe di preventivi, ordini e bolle, le attività delle commesse, e uno per offerte e contratti.
* **`is_transitato`** vuol dire passato avanti **per intero**. È vuoto per un contratto in bozza, che non si giudica.
* **`is_abortito`** è un documento annullato, rifiutato o superato. ⛔ Sta fuori da ogni confronto fra totale e passato: dentro, i due numeri non
  tornerebbero mai uguali.
* **`motivo_fermo`** è vuoto se il documento è passato avanti o è annullato.
* **La fase** viene dal vocabolario degli stati, ed è vuota per le commesse.
* **Il cliente** si legge per ogni area dalla strada della sua lista.

---

### Il vocabolario dei motivi

| Motivo | Area | Che cosa vuol dire |
| --- | --- | --- |
| `DOC_BOZZA` | preventivi, ordini, bolle, offerte | ancora in bozza |
| `IN_ATTESA_ACCETTAZIONE` | preventivi, offerte | emesso, aspetta il cliente |
| `RIGA_RESIDUA` | preventivi | accettato, con righe non ancora smistate |
| `PUSH_NON_ESEGUITO`, `PUSH_PARZIALE` | ordini, bolle | pronto per la commessa, e non ci è andato niente o solo una parte |
| `IN_ATTESA_DDT` | ordini | lo fattura la sua bolla: non tocca all'ordine |
| `IN_TRANSITO` | bolle | la merce non è ancora allo stato che fattura |
| `SENZA_FIGLIO` | offerte | accettata, nessun contratto né ordine generato |
| `FIGLIO_ABORTITO` | offerte | il documento generato è stato annullato: l'offerta si sblocca generandone un altro |
| `CANONE_NON_GENERATO` | contratti | un addebito maturato non è ancora in commessa |
| `CANONE_NON_GENERABILE` | contratti | un canone che non può partire |
| `ATTIVITA_NON_APPROVATA`, `ATTIVITA_NON_EMESSA` | commesse | manca l'approvazione, oppure l'emissione |

---

### ⚠️ L'azienda sta in due colonne diverse

`emittente_fiscale_id` è valorizzato su tutte le aree tranne le commesse; `emittente_soggetto_ruolo_id` **solo** sulle commesse. Chi filtra su una sola
delle due perde delle aree intere, senza nessun errore.

Il nome dell'azienda invece c'è sempre: si risolve qui una volta, da quella delle due che è scritta.

---

### ⚠️ Una colonna nuova non arriva da sola alle lenti

Le due lenti elencano le colonne una per una, e sono loro che l'applicazione legge. Una colonna aggiunta qui e non là esce vuota a video, senza nessun
errore a spiegarlo.

---

### Per ordinare per numero

Anno, serie e progressivo danno l'ordine vero dei documenti: il codice come testo non lo dà, quando le cifre del registro aumentano. Sono vuoti per
preventivi, offerte e contratti, che non hanno un registro; la serie c'è solo su ordini e bolle.

---

### Chi vede che cosa

Ogni operatore vede i documenti delle sue aziende, commesse comprese. Le commesse hanno in più un filtro dentro la loro vista: ⚠️ senza un utente nella
sessione la loro parte è vuota anche per chi scavalca le regole di visibilità.

---

### Test

* `db/pgtap/vendite/test-vw-dash-fatturazione-v1.sql` — le aree e le colonne comuni.
* `db/pgtap/vendite/test-viste-dash-emittente-v1.sql` — il nome dell'azienda.

---

### Note di migrazione

* 2026-07-18 — entrano le bolle, la sesta area.
* 2026-08-18 — entra il nome dell'azienda.
* 2026-10-31 — entrano i due motivi dei contratti.

---

{% include-markdown "signature-core.md" %}
