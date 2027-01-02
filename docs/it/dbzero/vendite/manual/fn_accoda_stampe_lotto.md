## 📘 Documentazione Concettuale – Funzione `vendite.fn_accoda_stampe_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_stampa_coda](/dbzero/vendite/tabelle/fatture_stampa_coda) — la coda in cui accoda
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — le correzioni aperte, che tengono fuori la fattura
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il tipo `FATTURA`
>
> Guide:
>
> * [Documenti e stampe](/guide/documenti-e-stampe) — la coda di stampa delle fatture

---

### 🎯 Scopo Principale

Accoda in `vendite.fatture_stampa_coda` un work-item `PENDING` per ogni fattura del lotto che non sia in
correzione, e restituisce quante ne ha accodate davvero.

---

### La fattura in correzione non si accoda

Una fattura con una correzione aperta è vuota: stamparla darebbe un documento senza contenuto. Resta fuori
finché la correzione non si chiude, e si stampa dopo. È l'unico filtro: ogni altra fattura del lotto si accoda.

---

### Che cosa stampare: `p_tipo_documento_output_id`

Il secondo parametro, facoltativo, è il **tipo di documento** da produrre, e finisce sulla riga
della coda. Senza (`NULL`) la scelta resta al database alla stampa, se fra i modelli che possono
stampare ce n'è uno solo.

Il tipo arriva da chi accoda e non dal lotto. Il lotto dice **quali** fatture (emittente, tipo di
documento fiscale, competenza), non **che cosa** stampare. Se una fattura deve produrre due
documenti, sono due chiamate, ognuna idempotente sul suo tipo.

La funzione non controlla che il tipo possa stampare per le fatture: che esista lo garantisce la
chiave esterna, se può stampare lo decide la scelta del modello al momento della stampa
(`E_DOCUMENTI_TEMPLATE_NON_RISOLTO` sulla riga).

---

### ⭐ Non numera e non stampa

Numerazione (come rete idempotente) e render vivono nel **worker** che svuota la coda, fuori dalla transazione.

La ragione è il lock del registro fiscale: rendere i PDF dentro la transazione che numera
significa tenere quel lock per tutta la durata del rendering, bloccando ogni altra
numerazione. Accodare chiude subito la transazione; il worker lavora con i suoi tempi.

La chiama il task di pipeline `stampa_documenti_lotto`, allo step DEFINITIVA.

---

### Idempotenza: la garantisce il vincolo, non il codice

L'inserimento ignora i conflitti. Il vincolo di esclusione **parziale** `ex_fatture_stampa_coda_vivo` copre solo i
work-item *vivi*, uno per fattura e tipo, e una riga col tipo `NULL` esclude le altre della stessa fattura. Un
vincolo di esclusione ammette solo un «ignora i conflitti» senza bersaglio; l'unico altro vincolo
che l'inserimento può incontrare è la chiave primaria, che è generata.

Il vincolo copre solo i vivi: riaccodare un lotto già accodato non duplica nulla, ma una fattura la cui stampa è
già conclusa (o fallita) **può essere riaccodata**. È voluto: la ristampa deve restare possibile.

⭐ Il valore di ritorno conta le righe **effettivamente inserite**, non quelle esaminate: è «quante nuove», e un
secondo giro sullo stesso lotto restituisce legittimamente **0**.

---

### Nessun id cablato

Il tipo sorgente `FATTURA` è risolto da `config.sorgenti` per `codice_interno`, e la fattura
sta in `sorgente_id`: è la sola chiave della riga di coda, con una chiave esterna vera verso la fattura.

Se quella riga di configurazione manca, la funzione **solleva** `E_VALORE_MANCANTE` invece di
accodare con un tipo nullo.

---

### ⚠️ Che cosa oggi non copre

* **Il lotto che non esiste risponde 0.** La funzione non legge il lotto: un id sbagliato, o di un lotto che chi
  chiama non vede, dà lo stesso zero di «già accodato» (LF-8).

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PARAMETRO_INVALIDO` | `p_lotto_id` nullo o non positivo, `p_tipo_documento_output_id` non positivo |
| `E_VALORE_MANCANTE` | `config.sorgenti` senza la riga `FATTURA` |

---

### Test

* `db/pgtap/vendite/test-stampa-coda-fondamenta-v1.sql`, `db/pgtap/vendite/test-stampa-coda-tipo-documento-v1.sql` —
  l'accodamento, l'idempotenza e il tipo di documento.
* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la fattura in correzione.

---

### Note di migrazione

* 2026-10-20 — arriva `p_tipo_documento_output_id` (brief-db-modelli-documento-standard §9).
* 2026-11-07 — la fattura sta solo in `sorgente_id`: la coda non ha più il doppione testuale
  `sorgente_uid` (brief-db-sorgente-documento-e-riga).
* 2026-12-26 — la fattura con una correzione aperta non si accoda più.

---

{% include-markdown "signature-core.md" %}
