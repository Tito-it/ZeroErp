## 📘 Documentazione Concettuale – Tabella `vendite.attivita_fatturabili`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa da cui ogni attività nasce, e che porta la provenienza
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la testata della commessa
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo o servizio
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — l'intestazione economica
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — il punto tecnico
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il documento emesso
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga di fattura che consuma l'attività
> * [vendite.note_attivita_fatturabili](/dbzero/vendite/tabelle/note_attivita_fatturabili) — le note di riga e di kit che porta in fattura
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_attivita_fattore_alla_data](/dbzero/vendite/funzioni/trgfn_attivita_fattore_alla_data) — il fattore alla data dell'attività, quando la riga non lo porta
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — l'emissione dalle righe di commessa
> * [vendite.fn_select_attivita_fatturabili](/dbzero/vendite/funzioni/fn_select_attivita_fatturabili) — che cosa un lotto può prendere
> * [vendite.fn_libera_attivita_fatturabili](/dbzero/vendite/funzioni/fn_libera_attivita_fatturabili) — rimette in coda l'attività
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — dal giro alla fattura
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza, e perché l'attività fatturabile ne resta fuori

---

### 🎯 Scopo Principale

Il registro di ciò che va in fattura. Ogni riga è una voce fatturabile, nata da una riga di commessa: un articolo, una quantità, un prezzo,
il cliente che paga e il mese in cui si può fatturare. Quando un lotto la preleva, diventa dettaglio di una riga di fattura.

---

### Dalla commessa alla fattura

1. **Nasce dall'emissione.** `vendite.fn_emit_attivita_fatturabili_da_commessa` la crea da una riga di commessa, con competenza, quantità,
   prezzo e note. Non c'è un'altra strada: la riga di commessa è obbligatoria.
2. **Si seleziona per un lotto.** `vendite.fn_select_attivita_fatturabili` prende quelle eleggibili e mette il lucchetto.
3. **Si aggancia alla fattura.** `fattura_riga_id` la lega alla riga di fattura, e da quel momento non si modifica e non si cancella.
4. **Può tornare indietro.** Se la fattura si svuota, l'attività si libera e la sua riga di commessa torna da emettere.

---

### Quando si può fatturare

Un'attività è eleggibile quando sono vere tutte:

* è approvata, non sospesa, non fatturata e senza lucchetto;
* il suo mese di competenza non è dopo quello del lotto: un lotto lavora anche gli arretrati;
* il posticipo, se c'è, è già scaduto alla data di fatturazione;
* il tipo di documento fiscale è quello del lotto.

In più un lotto prende solo ciò che il **suo** giro ha emesso.

`competenza_mese` è il mese di fatturazione, scritto come primo giorno del mese. `competenza_dal` e `competenza_al` sono il periodo del
lavoro, e non entrano nella scelta. Le tre date, e il posticipo, le copia l'emissione dalla riga di commessa.

⚠️ `posticipa_al` rimanda il prelievo, ma **non sposta** il mese di competenza: sono due condizioni, e devono valere entrambe.
`sospesa` esclude la riga finché resta accesa, qualunque sia la competenza; `exclude_reason` ne tiene il motivo.

---

### ⭐ Il lucchetto, il marchio e il timbro

Tre segni che sembrano simili rispondono a tre domande diverse:

| Segno | La domanda |
| --- | --- |
| `lock_in_fatturazione` e `lock_batch_id` | chi la sta lavorando adesso? Si azzera quando l'attività si libera |
| `emit_batch_id` | quale giro l'ha consegnata? Sopravvive alla liberazione, e lo riscrive la prossima emissione |
| `fattura_riga_id` e `fatturato` | in quale fattura è? `fatturato` si calcola da solo dal legame: i due non possono divergere |

---

### Le altre colonne da capire

* `billing_account_id` — chi paga, **obbligatorio**. Deve stare sullo stesso punto di fornitura dell'attività.
* `tipo_doc_fiscale_id` e `valuta_id` — arrivano dall'emissione; se mancano li completa il trigger di normalizzazione.
* `natura_doc_id` — fattura, nota di credito o di debito: viene dalla commessa. `natura_dal_segno` marca l'attività diventata nota di
  credito perché il suo documento somma negativo
  ([vendite.fn_lotto_natura_dal_segno](/dbzero/vendite/funzioni/fn_lotto_natura_dal_segno)). Quando si libera riprende la natura
  `FATTURA`, quando si riemette quella della commessa; in tutti e due i casi la marca cade.
* `prezzo_bloccato` — il prezzo è fermo e non si riallinea.
* `descrizione` e `kit_descrizione` — il testo della riga in fattura, e il nome del kit di cui l'attività è un pezzo, vuoto fuori dal kit.
  Il secondo diventa il nome della testa del kit.
* `attivita_consumi_id` — un legame diretto con un consumo, che l'emissione non scrive: la provenienza passa dalla riga di commessa.

La tabella non ha uno storico.

---

### Il fattore verso la base

`factor_to_base` dice quante unità base vale un'unità della riga. Non ha un valore predefinito: un
«1 quando non so» farebbe passare 3 cartoni come 3 pezzi.

* **Il fattore scritto si rispetta**: è la fotografia che l'emissione copia dall'attività di
  commessa.
* **Senza fattore** lo legge `vendite.trgfn_attivita_fattore_alla_data`, alla data
  dell'attività (`data_attivita`), per l'unità operativa, o per l'unità della riga se
  l'operativa non c'è, o per l'unità base se non c'è nessuna delle due: 1 per la base, la
  mappatura dell'articolo o la conversione generale in vigore quel giorno per le altre.
* **Senza neanche quello** la riga è rifiutata con `E_UOM_MISSING`, sul campo dell'unità.
* Se un aggiornamento cambia l'unità e non il fattore, il fattore si rilegge per l'unità nuova.

La quantità base (`quantita`) la porta chi scrive: la tabella non la ricalcola.

---

### Che cosa la tabella difende

* **Una riga di commessa genera al più un'attività** (`uq_attivita_fatturabili_commessa_attivita`).
* **Il mese di competenza è il primo del mese** (`chk_attivita_competenza_mese_primo`), e il periodo non finisce prima di cominciare
  (`chk_attivita_competenza_dal_al`).
* **Il billing account e l'attività** stanno sullo stesso punto di fornitura, e **la riga di commessa** è della commessa dichiarata: due
  guard.
* **La quantità** è quella della riga di commessa: un guard rifiuta un valore diverso.
* **Una riga già in fattura** non si modifica e non si cancella, salvo la porta del reset del lotto.

---

### ⭐ La provenienza è la riga di commessa

L'attività fatturabile **non porta le colonne `sorgente_*`** del modello della provenienza:
nasce sempre da una riga di commessa, e la punta con una **FK vera**, `commessa_attivita_id`,
obbligatoria e unica. Da dove venga la merce o il servizio (il documento d'origine, la sua
riga) lo dice la riga di commessa, con la sua provenienza tipizzata; chi ne ha bisogno la
legge da lì, con un join sulla FK.

* **Niente guard della sorgente**: esistenza e cancellazione le tiene la FK, che il guard unico
  non migliorerebbe.
* **Niente copia della provenienza**: una seconda copia del tipo o della chiave sulla riga
  dell'attività sarebbe una seconda verità, da tenere allineata alla riga di commessa.
* **Unicità**: l'indice unico su `commessa_attivita_id` fa sì che una riga di commessa non
  generi due attività.

---

### Il prezzo porta con sé la sua storia

L'emissione copia dalla riga di commessa, insieme al prezzo, da dove viene: il prezzo di partenza, l'origine, la variazione applicata, la
promozione o il contratto, la categoria del cliente e la classe d'utenza di quel momento. Così la domanda «perché questo prezzo?» ha una
risposta anche a livello di fattura. Il significato di ogni valore è nella pagina di
[vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita).

Il contratto citato deve essere del billing account della commessa. La riga di listino deve essere dello stesso articolo e della stessa unità
di misura, di un listino dell'azienda della commessa e di una versione non in bozza; questa tabella non ha la versione, e conta quella della
riga di listino. Li tengono due guard, gli stessi della commessa
([contratto](/dbzero/vendite/funzioni/trgfn_attivita_guard_contratto),
[listino](/dbzero/vendite/funzioni/trgfn_attivita_guard_listino_riga)).

---

### Registro della riga: `tipo_movimento`

Insieme alle 8 colonne dello snapshot pricing, l'emissione propaga 1:1 anche
`tipo_movimento` — il **registro** della riga: `NORMALE` (merce/servizio che rispecchia il
documento d'origine), `ONERE` (voce di valore caricata dalla porta dedicata, quantita' 1
fissa), `RETTIFICA` (la quota accreditata di un reso, a quantita' negativa). CHECK sul dominio, come per
`origine_prezzo`.

Serve qui, e non solo sulla commessa, perche' **il conto della merce si fa su questa
tabella**: il contatore della fatturazione (`tenuti − fatturati`) somma le quantita' delle
righe `NORMALE` e delle `RETTIFICA`, che sono negative e quindi le riducono; gli `ONERE` restano
fuori. E l'esistenza stessa della riga di attivita' fatturabile e' la prova
che quella merce e' stata emessa. Se il registro vivesse solo sulla commessa, il contatore
dovrebbe risalire la catena per sapere se sta guardando merce o un onere.

Semantica e razionale completi: [`vendite.commesse_attivita`](/dbzero/vendite/tabelle/commesse_attivita),
sezione "Registro della riga".

---

### ⚠️ Che cosa oggi non copre

* **Un'attività può restare col marchio del lotto sbagliato.** L'emissione la consegna al suo lotto senza guardare tipo di documento,
  competenza e posticipo; se il lotto poi la scarta, nessun altro la cerca. Succede sempre a un posticipo non ancora scaduto. La via d'uscita
  è «Riporta da emettere» (CO-1).

---

### Test

* `db/pgtap/vendite/test-attivita-fatturabili.sql` — la struttura e le regole di base.
* `db/pgtap/vendite/test-af-billing-account-obbligatorio-v1.sql` — il billing account obbligatorio e coerente.
* `db/pgtap/vendite/test-attivita-guardrail-commessa-v1.sql` — il legame con la commessa.
* `db/pgtap/vendite/test-af-emit-batch-marchio-v1.sql` — il marchio del giro.

---

### Note di migrazione

* 2026-02-24 — `commessa_id` e `commessa_attivita_id` diventano obbligatorie; l'indice unico
  d'idempotenza sulla sorgente (`uq_attivita_fatturabili_v_sorgente_fk`) lascia il posto a
  `uq_attivita_fatturabili_commessa_attivita`.
* 2026-02-25 — staccato il guard polimorfo della sorgente: nel flusso che passa sempre dalla
  commessa la FK `commessa_attivita_id` garantiva già il padre.
* 2026-08-26 — `fatturato` diventa una colonna calcolata dal legame con la fattura.
* 2026-09-04 — arriva il marchio del giro che ha emesso l'attività.
* 2026-09-10 — il billing account diventa obbligatorio.
* 2026-11-07 — ritirate le colonne `sorgente_tipo_id`, `sorgente_uid`, `sorgente_riga` (col
  suo default 0) e `sorgente_origine_tipo_id`, con le loro FK: erano una copia della riga di
  commessa e un'impronta d'idempotenza che nessuno leggeva più. La provenienza si legge dalla riga di
  commessa (brief-db-sorgente-documento-e-riga).
* 2026-11-10 — `factor_to_base` perde il `DEFAULT 1`; il fattore lo copia l'emissione dalla
  commessa, e se manca lo legge il trigger alla data dell'attività (brief-db-revisione-catalogo).
* 2026-12-10 — arriva `kit_descrizione`.

---

{% include-markdown "signature-core.md" %}
