## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_commesse_emittibili`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — le commesse da visitare
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — dice se la testata è emittibile
>
> Approfondimento viste:
>
> * [vendite.vw_commesse_attivita_emittibilita](/dbzero/vendite/views/vw_commesse_attivita_emittibilita) — la classe di ogni riga
>
> Approfondimento funzioni:
>
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — il cancello dopo: quali righe emettere
> * [vendite.fn_list_emittibili_lane](/dbzero/vendite/funzioni/fn_list_emittibili_lane) — le corsie, cioè quali lotti aprire
> * [vendite.fn_classe_emittibilita_per_giro](/dbzero/vendite/funzioni/fn_classe_emittibilita_per_giro) — la classe vista dal lotto che gira
> * [vendite.fn_lotto_da_emit_batch](/dbzero/vendite/funzioni/fn_lotto_da_emit_batch) — il lotto, dal marchio del giro
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il giro di fatturazione

---

### 🎯 Scopo Principale

Elenca le commesse che il giro di fatturazione deve visitare: quelle in uno stato emittibile, con almeno una riga che l'emissione
può ancora prendere. È la scoperta del pull, e non scrive niente.

---

### Quali commesse

* La testata è in uno stato emittibile. È la prima condizione, prima di ogni filtro.
* Ha almeno una riga di classe `PRONTA`, `NON_APPROVATA` o `RIFIUTATA`. Una riga emessa, annullata o trattenuta da un altro lotto non
  conta.

⭐ Le classi ammesse sono un elenco, non «tutto tranne»: una classe nuova non entra da sola.

Anche le righe non approvate contano, perché l'emissione può essere chiesta anche su di loro: una commessa visitata non è ancora una
commessa emessa.

I filtri facoltativi si sommano: mese di competenza, billing account, utility, emittente, corsia immediata o differita, gruppi
fatturabili. Il numero di commesse ha un tetto, mille se non si dice altro e mai più di diecimila.

Per ogni commessa dà anche quante righe il giro potrebbe lavorare, con gli stessi filtri.

---

### ⭐ Due cancelli in serie

Questa funzione decide **quali commesse** visitare; l'emissione decide **quali righe** emettere. Servono entrambi: una commessa con
righe buone e righe trattenute, o con il documento richiesto e un altro non richiesto, passa di qui, ed è l'emissione a prendere solo
le righe giuste.

---

### Il rilancio rivede le proprie commesse

Le righe trattenute da un lotto in gioco sono escluse, con un'eccezione: il lotto che sta girando non esclude **sé stesso**. Quando
un pull fallisce, i suoi documenti restano in mano al lotto, e al rilancio vanno ripresi.

L'eccezione sta in `vendite.fn_classe_emittibilita_per_giro`, la stessa che legge l'emissione: se fosse scritta in un solo cancello,
al rilancio il pull visiterebbe zero commesse e si direbbe completato senza aver emesso niente.

⛔ **Il pull deve dichiarare il proprio giro**: senza, scarta i propri documenti in silenzio. Chi chiama fuori da un giro non ha
eccezioni, e vede fuori tutte le righe trattenute.

---

### L'emissione mirata

Con un elenco di gruppi si visitano solo le commesse che ne contengono almeno una riga. Senza questo filtro i dati sarebbero giusti lo
stesso, perché filtra anche l'emissione, ma il giornale direbbe «ho lavorato quaranta commesse» per un'operazione che ne riguardava
una sola.

---

### ⚠️ Che cosa oggi non copre

* **Gli arretrati.** Il mese di competenza si confronta **uguale**, mentre la corsia e la selezione lavorano «fino a quel mese». Il
  lotto nasce col mese più alto della sua corsia, e passa quello: una commessa che ha solo righe di un mese precedente non viene
  visitata, senza nessun errore (CO-2).

---

### Test

* `db/pgtap/vendite/test-pull-non-prende-trattenuti-v1.sql` — la commessa trattenuta da un altro lotto, la propria al rilancio, il
  percorso intero fino all'emissione.
* `db/pgtap/vendite/test-fn-list-commesse-emittibili-fatturazione-immediata-v1.sql` — la corsia.
* `db/pgtap/vendite/test-emissione-mirata-gruppi-fatturabili-v1.sql` — i gruppi richiesti.

---

### Note di migrazione

* 2026-07-27 — arriva il filtro per gruppo (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-09-09 — il criterio non è più «righe non emesse» ma la classe della vista.
* 2026-09-12 — arriva l'identità del giro: prima l'eccezione per il proprio lotto stava solo nell'emissione, e al rilancio la
  commessa non veniva visitata (brief-db-rilancio-step-non-rivede-le-proprie-commesse).

---

{% include-markdown "signature-core.md" %}
