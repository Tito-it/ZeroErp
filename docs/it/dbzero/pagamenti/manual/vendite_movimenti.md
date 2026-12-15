## 📘 Documentazione Concettuale – Tabella `pagamenti.vendite_movimenti`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il documento che il movimento paga
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — la rata a cui il movimento è imputato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — l'intestatario
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — da dove è arrivato il denaro
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga contabile da cui il movimento nasce
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — dove sono tracciate le compensazioni
>
> Approfondimento viste:
>
> * [pagamenti.vw_rate_fuori_capienza](/dbzero/pagamenti/views/vw_rate_fuori_capienza) — le rate uscite dalla banda, calcolate sui movimenti
> * [pagamenti.vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) — le righe col loro movimento da attribuire
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga) — copia i riferimenti dalla riga contabile
> * [pagamenti.trgfn_vendite_movimenti_guard_immutabile](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_guard_immutabile) — il movimento non cambia e non si cancella
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — la registrazione, che scrive i movimenti
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — il verbo di chi registra una distinta
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il ripensamento, che scrive storni e movimenti nuovi
> * [pagamenti.trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento) — la riga entra in uno stato con movimento solo col suo
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) — il saldo del documento, sommato sui movimenti
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — il saldo delle rate, sommato sui movimenti

---

### 🎯 Scopo Principale

La tabella **`pagamenti.vendite_movimenti`** registra i movimenti di incasso e di rimborso: il
**fatto** che il denaro è stato registrato, sulla fattura a cui è attribuito o, se non si sa
ancora di chi è, **da attribuire**, con la sua provenienza (centro di riscossione) e i dati per il
calcolo degli interessi e la contabilizzazione.

I movimenti sono il risultato della registrazione. Li scrive soltanto il nucleo
[fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna), un
movimento per riga contabile, dietro i due verbi che chiedono l'azione `registra_distinta`:
[fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) e
[fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe). L'applicazione la **legge
soltanto**.

---

### Le colonne che non si capiscono dal nome

* `importo` — positivo o negativo: un rimborso, o lo storno di un ripensamento, è un movimento
  col segno opposto. Quando c'è la riga, è il suo importo.
* `centro_riscossione_id` — l'origine del denaro. Facoltativo; un movimento **senza centro** non
  conta come incassato nelle funzioni dei saldi.
* `contabile_riga_id` — la riga contabile da cui il movimento nasce. È univoca quando c'è: una
  riga produce al più un movimento.
* `fattura_id`, `billing_account_id`, `contabile_id`, `scadenza_id` — quando c'è la riga, sono
  **copiati** dalla riga all'inserimento. Fattura e cliente sono vuoti, tutti e due, sul
  movimento da attribuire.
* `data_registrazione` — il giorno operativo in cui la distinta è stata registrata.
* `data_per_calcolo_interessi` ed `escluso_da_interessi` — la data di riferimento per gli
  interessi, e il flag che toglie il movimento da quel calcolo.
* `data_contabilizzazione` — quando il movimento è stato inviato o registrato in contabilità.

---

### ⭐ Un movimento non cambia: si compensa

Il movimento è il registro del denaro: una volta scritto non si modifica e non si cancella, per
nessuno, proprietario compreso
([trgfn_vendite_movimenti_guard_immutabile](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_guard_immutabile),
`E_MOVIMENTO_IMMUTABILE`); un salvataggio identico passa. Un movimento sbagliato si rimedia
ripensando la sua riga: lo storno è un movimento nuovo di segno opposto, e le destinazioni sono
movimenti nuovi dove il denaro va davvero.

---

### Il movimento da attribuire

Una riga sospesa registrata è denaro nostro di un cliente che non si conosce ancora: diventa un
movimento **senza fattura né cliente**. Due vincoli dicono che cosa il modello ammette:

* fattura e cliente mancano **tutti e due o nessuno**;
* un movimento senza fattura nasce **solo da una riga**, che ne dice la distinta e quindi
  l'azienda.

I saldi lo ignorano da soli: entrano per fattura o per rata, e un valore vuoto non entra in
nessuna chiave. Si attribuisce ripensando la riga: uno storno senza fattura e un movimento sulla
fattura giusta.

---

### ⭐ La rata sta anche sul movimento, perché il movimento è il fatto

Il movimento porta la rata a cui è imputato anche se la stessa rata è già sulla riga contabile.
Il **movimento è il fatto**, e i fatti si leggono da soli: chi somma gli incassi di una rata deve
poterlo fare **senza passare dalla riga** e dalla sua distinta.

⚠️ E non è una seconda sorgente di verità: quando il movimento nomina una riga, i quattro
riferimenti (`contabile_id`, `fattura_id`, `billing_account_id`, `scadenza_id`) **non li scrive
il chiamante**, li copia il trigger di mirror
[trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga).
Chi passa un riferimento, o un importo, diverso da quello della riga viene rifiutato. I guard di
scope, che giudicano la fattura e la distinta, girano dopo il mirror (`z10`), così giudicano ciò
che il mirror ha scritto.

Un movimento con `scadenza_id` vuoto è un incasso «sulla fattura, senza rata»: le funzioni dei
saldi lo imputano alle rate del documento in ordine di scadenza.

---

### Le compensazioni non stanno sul movimento

Un movimento non sa di essere nato da una compensazione o da un'altra sistemazione: il legame va
dall'atto alla contabile, ed è [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni)
a puntare la testata contabile che ha prodotto. Il movimento porta solo il centro, che per una
compensazione è il centro di compensazione.

---

### 🔒 Chi li vede: il documento che pagano, o la distinta che li ha registrati

La policy `rls_vendite_movimenti_ef_whitelist` è **`FOR ALL`**, con il cancello del ruolo
`OPERATORE` fail-closed (il test di ruolo in una sottoquery, calcolata una volta per
istruzione):

* un movimento **con la fattura** appartiene al **documento che paga**, e l'azienda si risolve
  dalla fattura;
* il movimento **da attribuire**, senza fattura, appartiene alla **distinta** che l'ha
  registrato, e l'azienda si risolve da `contabile_id`.

La policy `rls_vendite_movimenti_ba_ownership` è la veste **`CLIENTE`**, in **sola lettura**: il
cliente vede i movimenti delle fatture dei propri conti con l'azienda della sua veste, la stessa
regola con cui vede le rate. Senza, i saldi gli direbbero che niente è pagato. Il movimento da
attribuire, che non ha ancora una fattura, non lo vede nessun cliente; e le righe contabili restano
interne.

⚠️ **L'asimmetria con la riga contabile è voluta.** Il conto racconta *da dove* il denaro è
arrivato, e quella è una domanda sulla **lavorazione**, che si fa sulla riga contabile dove la
lavorazione vive. A saldo fatto, l'unica proprietà che conta è del documento; la distinta conta
solo finché il documento non c'è.

In scrittura due guard di perimetro
([script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope)),
uno sulla fattura e uno sulla distinta (`trg_vendite_movimenti_z10_guard_scope_conto_ins_upd`):
quello sulla fattura tace se la fattura manca, e il movimento da attribuire lo copre il secondo.
Il `WITH CHECK` è il predicato intero: l'applicazione ha solo `SELECT`, e scrivono i verbi.

⚠️ I saldi (`fn_get_saldo_fattura`, `fn_get_saldo_rata`,
[vw_rate_fuori_capienza](/dbzero/pagamenti/views/vw_rate_fuori_capienza)) sommano i
movimenti **che l'utente può vedere**. Chi legge un saldo a zero deve poter distinguere «non è arrivato
niente» da «non è roba mia»: la distinzione la fa il cancello della veste, fail-closed per
costruzione, e il fatto che un saldo si chieda sempre **partendo da un documento** che il
perimetro ha già filtrato.

---

### Test

* `db/pgtap/pagamenti/test-vendite-movimenti-contabile-riga.sql` — i riferimenti derivati dalla
  riga contabile, il rifiuto di un riferimento incoerente, l'unicità della riga.
* `db/pgtap/pagamenti/test-abbinamento-rata.sql` — il mirror copia la rata sul movimento e
  rifiuta un movimento che ne nomina un'altra.
* `db/pgtap/pagamenti/test-fn-posta-contabile.sql` — la registrazione che scrive i movimenti, e
  il movimento della sospesa senza fattura né cliente.
* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — il movimento immutabile anche per il
  proprietario, la riscrittura identica che passa, i vincoli del movimento da attribuire, e la
  policy: il movimento da attribuire di un'azienda non lo vede l'altra.
* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — storni e destinazioni come movimenti
  nuovi, e la quadratura del denaro.
* `db/pgtap/rls/test-rls-movimenti-cliente-v1.sql` — il cliente vede i movimenti delle sue fatture,
  non quelli altrui né quello da attribuire, e il saldo che legge è quello vero.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — un inserimento diretto
  dall'applicazione è rifiutato dai permessi.

---

### Note di migrazione

* 2026-08-22 — `scadenza_id` entra fra i riferimenti copiati dalla riga: erano tre, diventano
  quattro.
* 2026-08-22 — si accende la row security, via fattura. Il guard di scrittura sull'emittente
  c'era già da giugno 2026: fino ad allora si poteva non poter scrivere un movimento e poterlo
  leggere.
* 2026-08-22 — il legame con le compensazioni gira verso: la testata contabile perde
  `compensazione_id`, ed è l'atto di sistemazione a puntare la contabile.
* 2026-12-14 — l'applicazione perde inserimento, modifica e cancellazione diretti: i movimenti
  si scrivono solo dai verbi della registrazione.
* 2026-12-14 — revisione pagamenti, giro 2b: nasce il movimento da attribuire. `fattura_id` e
  `billing_account_id` perdono il `NOT NULL` con i due vincoli; la policy, che risolveva
  l'azienda dalla sola fattura, passa dalla distinta per il movimento senza fattura, e nasce il
  guard di perimetro sulla distinta. Il movimento diventa immutabile per un guard e non più solo
  per i permessi; la registrazione tardiva, l'altra strada che scriveva movimenti, esce.
* 2026-12-15 — revisione pagamenti, giro 4: nasce la policy di lettura per la veste `CLIENTE`.

---

{% include-markdown "signature-core.md" %}
