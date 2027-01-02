## 📘 Documentazione Concettuale – Funzione `vendite.fn_libera_attivita_fatturabili`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività che si liberano
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe di commessa che tornano da emettere
>
> Approfondimento funzioni:
>
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — la pulizia di una fattura, che rimette in coda il suo lavoro
> * [vendite.fn_correzione_riprendi_attivita](/dbzero/vendite/funzioni/fn_correzione_riprendi_attivita) — la correzione di una fattura, che rende le attività portate altrove
> * [vendite.fn_riporta_attivita_da_emettere](/dbzero/vendite/funzioni/fn_riporta_attivita_da_emettere) — il recupero a mano di un'attività residua
> * [vendite.trgfn_attivita_fatturabili_guard_fatturato](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_guard_fatturato) — protegge l'attività ancora in una fattura
> * [vendite.fn_lotto_natura_dal_segno](/dbzero/vendite/funzioni/fn_lotto_natura_dal_segno) — decide fattura o nota di credito dal segno del documento

---

### 🎯 Scopo Principale

Rimette in coda di fatturazione un insieme di attività: le libera dal giro e dalla fattura, e riporta a `NON_EMESSA` le righe di
commessa che erano passate a `EMESSA` per causa loro. Restituisce due contatori separati, uno per livello.

---

### ⭐ Un fatto solo, scritto su due livelli

«Questo lavoro torna disponibile» è un fatto solo, ma sta scritto in due tabelle: l'attività fatturabile e la riga di commessa. Se
le due divergono, un livello torna in coda e l'altro no, **in silenzio**: nessun errore, nessun contatore fuori posto, e il lavoro
esce dal giro.

Per questo la coppia di scritture è una primitiva condivisa. La usano la pulizia delle fatture, la correzione di una fattura e il
recupero a mano, e nessuna delle tre la riscrive.

---

### Che cosa scrive, e in che ordine

1. **Raccoglie** le righe di commessa delle attività indicate, prima di toccarle.
2. **Libera** le attività: via il lucchetto, il giro che lo teneva, il legame con la riga di fattura e lo stato di esecuzione.
   L'attività che il segno del documento aveva fatto nota di credito riprende la natura `FATTURA` e perde la marca: la prossima
   composizione del lotto decide di nuovo.
3. **Riporta a `NON_EMESSA`** le sole righe di commessa in `EMESSA`.

⚠️ **Solo le `EMESSA`**: le `ANNULLATA` sono state annullate di proposito, e non tornano in coda per una pulizia.

⭐ I due livelli si contano separatamente perché chi chiama possa accorgersi se uno dei due non ha fatto niente.

Il marchio del giro che ha emesso l'attività (`emit_batch_id`) non si tocca: lo riscrive la prossima emissione.

---

### ⛔ Non apre la porta di manutenzione

`vendite.trgfn_attivita_fatturabili_guard_fatturato` rifiuta di toccare un'attività legata a una fattura, salvo la porta del reset del
lotto: la GUC `zeroerp.maintenance_reset_lotto_draft` e il proprietario della tabella.

Se questa funzione accendesse la GUC da sé, diventerebbe **il modo di scollegare una fattura viva**. Aprire la porta resta una
decisione di chi chiama, e ne ha diritto solo chi sta svuotando la fattura. Il recupero a mano non la apre: agisce su attività senza
fattura, dove il guard lascia passare da sé.

---

### L'insieme vuoto non è un errore

Con un elenco assente o vuoto non scrive niente e i contatori sono a zero: una fattura senza righe non ha attività da liberare, e la
pulizia la chiama legittimamente così. ⚠️ Rifiutare l'elenco vuoto è un dovere del **verbo** che la usa, non della primitiva.

---

### ⚠️ Il timbro cade da solo, il lucchetto no

`fatturato` è una colonna generata dal legame con la riga di fattura: tolto il legame, il timbro cade da solo, e lo stato «timbrata
senza fattura» non si può rappresentare.

Il lucchetto invece si scrive a mano, e deve: è vero legittimamente **durante** il giro, quando la riga di fattura non esiste ancora.
Togliere il legame e dimenticare il lucchetto lascerebbe il lavoro fuori dal giro per un'altra colonna.

---

### Il perimetro è di chi chiama

Gira coi diritti di chi la chiama, e tutte e due le tabelle hanno la sicurezza di riga: un'attività fuori dal perimetro non si
libera e non si conta. La primitiva non lo segnala: il controllo che ogni attività esista e si veda lo fa il verbo, prima.

---

### Test

* `db/pgtap/vendite/test-riporta-attivita-da-emettere-v1.sql` — i due livelli, dal recupero a mano.
* `db/pgtap/vendite/test-fatturazione-reset-lotto-draft.sql` e `test-elimina-fattura-da-lotto-effetti-v1.sql` — dalla pulizia.
* `db/pgtap/vendite/test-lotto-natura-dal-segno-v1.sql` — la natura che torna `FATTURA`.
* `db/pgtap/vendite/test-af-emessa-non-lockata-reset-e-riporto-v1.sql` — l'attività emessa e non ancora in un giro.

---

### Note di migrazione

* 2026-08-26 — nasce insieme al recupero a mano, perché la coppia di scritture non si copiasse una seconda volta; nello stesso
  giorno `fatturato` diventa una colonna generata (brief-db-lavoro-che-non-torna-indietro).
* 2026-10-31 — la natura decisa dal segno del documento torna `FATTURA`.

---

{% include-markdown "signature-core.md" %}
