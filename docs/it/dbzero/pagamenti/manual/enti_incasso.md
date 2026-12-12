## 📘 Documentazione Concettuale – Tabella `pagamenti.enti_incasso`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il conto su cui atterra il denaro del canale
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — l'origine di incasso a cui il canale si appoggia
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — la filiale, solo per i canali `BANCA`
> * [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp) — il censimento dei PSP, per i canali `PSP`
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — le distinte che arrivano da un canale
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_enti_incasso_guard_conto_incasso](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_conto_incasso) — il conto deve essere di incasso
> * [pagamenti.trgfn_enti_incasso_guard_psp](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_psp) — la coerenza di un canale `PSP`
> * [anagrafiche.trgfn_psp_guard_enti_incasso_attivi](/dbzero/anagrafiche/funzioni/trgfn_psp_guard_enti_incasso_attivi) — il PSP con canali accesi non si spegne
> * [dbops.trgfn_child_requires_non_obsolete_via_ponte](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_via_ponte) — nessun canale nuovo su un conto ritirato
> * [dbops.trgfn_prevent_deactivate_if_children](/dbzero/dbops/funzioni/trgfn_prevent_deactivate_if_children) — il blocco dello spegnimento
> * [pagamenti.fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta) — risale dal canale all'emittente della distinta
> * [pagamenti.trgfn_vendite_contabili_guard_ente_centro](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_ente_centro) — il centro della distinta è quello del canale
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — il risolutore che la policy usa sul conto
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — i canali nel modello degli incassi, e chi vede che cosa
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il legame del ruolo e il conto ritirato
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — il controllo a due passi sul conto ritirato

---

### 🎯 Scopo Principale

La tabella **`pagamenti.enti_incasso`** è il catalogo dei **canali** da cui arrivano i flussi di
incasso (banca, poste, PSP, altro): ogni canale è legato al conto dell'azienda su cui atterra il
denaro e ai riferimenti anagrafici e operativi che servono all'import e alla riconciliazione.

`tipo` vale `BANCA`, `POSTE`, `PSP` o `ALTRO`. `formato_flusso` e `regole_match` sono la
configurazione dell'import e dell'abbinamento automatico: nessuna funzione del database li legge,
perché né l'uno né l'altro sono costruiti.

Il `codice` si scrive in maiuscolo ed è unico su tutto il database; `codice_interno` non si
modifica dopo la creazione.

---

### ⭐ Il conto su cui atterra il denaro è il perimetro dei soldi non attribuiti

`soggetto_ruolo_conto_bancario_id` (**obbligatorio**) dice **su quale conto dell'azienda finisce
il denaro di questo canale**.

È il perimetro dei soldi non ancora attribuiti. Quando mille euro arrivano in banca non hanno
ancora una fattura, e il perimetro dell'operatore in questo sistema si risolve *dalla fattura*:
senza questa colonna la coda «da abbinare» sarebbe invisibile **a tutti**, che è peggio di
visibile a chi non dovrebbe, perché una lista vuota sembra una lista di cose finite. Il denaro
ha un padrone dal primo istante: l'ha deciso il cliente scegliendo su quale conto pagare.
Dal conto [fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta)
risale all'emittente di ogni distinta che arriva dal canale.

⚠️ **Obbligatorio su TUTTI i tipi**, non solo su `BANCA`. Un ente `POSTE`, `PSP` o `ALTRO`
senza conto sarebbe lo stesso difetto travestito, con la coda invisibile spostata su un altro
`tipo`. E il dato c'è: un conto corrente postale ha un IBAN, il saldo di un PSP arriva sul conto
di accredito dell'emittente.

⚠️ **Da non confondere con `bank_branch_id`**, che è la **filiale**: è obbligatoria per
`tipo = BANCA` e deve restare vuota negli altri casi. È un fatto diverso, e non è il perimetro.

---

### ⚠️ La chiave esterna sa che il conto esiste, non che cosa è

Che il conto sia di **incasso** lo impone
[trgfn_enti_incasso_guard_conto_incasso](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_conto_incasso):
senza di lui un ente potrebbe appoggiarsi al conto dei **pagamenti**, che sta fuori
dall'unicità «un conto di incasso → un solo soggetto», e il perimetro tornerebbe a essere
un'assunzione senza che nessun errore lo dica.

📮 **Conseguenza operativa, ed è voluta**: finché un emittente non ha un conto con
`uso = 'INCASSO'` censito, non può configurare nessun canale. Si fallisce alla configurazione,
dove se ne accorge chi può rimediare, e non in esercizio, dove non se ne accorge nessuno.

**Il conto ritirato non prende canali.** Un canale nuovo, o lo spostamento di un canale, su un
legame il cui conto è ritirato è rifiutato (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`): il controllo
passa dal legame al conto. I canali che esistono già su quel conto si modificano.

---

### Il centro, la filiale e il PSP

`centro_riscossione_id` dice a quale origine di incasso il canale si appoggia. Nella tabella è
facoltativo; è la distinta a pretenderlo: una distinta su un canale senza centro è rifiutata
(`E_ENTE_INCASSO_SENZA_CENTRO`), e il centro della distinta deve essere quello del canale. Il
centro e la filiale nominati da un canale acceso devono essere accesi, controllo fatto al
`COMMIT`.

Per `tipo = PSP` il `soggetto_ruolo_id` è obbligatorio, deve avere il ruolo `PSP` e deve
esistere una riga in `anagrafiche.psp` per lo stesso soggetto-ruolo, accesa se il canale è acceso.
Un PSP non si spegne finché ha canali accesi. Lo verifica
[trgfn_enti_incasso_guard_psp](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_psp). Sugli
altri tipi `soggetto_ruolo_id` è libero.

---

### Spegnere un canale

Un canale si spegne con `attivo`, e il database lo rifiuta finché una distinta qualsiasi lo
nomina: le distinte non hanno una colonna `attivo`, e il blocco le conta tutte, anche quelle
chiuse o annullate. La tabella non ha `obsoleto_dal`: un canale non si ritira.

---

### 🔒 Chi vede un canale: il perimetro passa dal conto

La tabella ha la row security, con una policy `FOR ALL` (`rls_enti_incasso_perimetro_incasso`)
il cui predicato sta sul **conto**: una sessione con la veste `OPERATORE` vede e scrive i canali
appoggiati a un conto di un emittente del suo perimetro; una sessione con un'altra veste non ne
vede nessuno. Senza policy l'elenco dei canali, IBAN compreso, sarebbe comune a tutti gli
emittenti, e si vedrebbe come un dato, non come un errore: una lista più lunga del vero non la
mette in dubbio nessuno.

⭐ **Perché il conto e non l'id del canale.** Un predicato che rilegge `enti_incasso` per l'id
della riga non vede la riga che il comando sta inserendo: risolverebbe nulla e ogni `INSERT`
verrebbe rifiutato. Il conto è una colonna della riga e punta a una tabella senza row security,
quindi vale identico in lettura e in scrittura: `USING` e `WITH CHECK` dicono la stessa cosa.

⚠️ **La policy tace dove parla il vincolo.** Con il conto a nulla il predicato passa, e a
rifiutare è il `NOT NULL`, col suo messaggio: altrimenti «hai dimenticato il conto» diventerebbe
un errore di permesso (403 al posto di 400). Una policy non deve rispondere a una domanda che un
vincolo risponde meglio.

Il ramo si scrive `num_nulls(soggetto_ruolo_conto_bancario_id) = 1`, non `IS NULL`: la colonna è
`NOT NULL`, e PostgreSQL ne approfitta per ridurre `IS NULL` a falso anche dentro la policy. Il
ramo sparirebbe e la policy tornerebbe a coprire il vincolo. La regola generale è nelle linee
guida SQL, §10.6-bis.

Un canale scritto su un conto fuori dal proprio perimetro lo rifiuta soltanto il `WITH CHECK`
della policy, con un errore di permesso: la tabella non ha un guard di perimetro che risponda con
un codice di dominio.

---

### ⚠️ Che cosa oggi non copre

* **Il conto di un soggetto che non è un emittente.** Il guard guarda solo l'uso `INCASSO`, e un
  legame d'incasso può stare anche sul ruolo di un cliente. Per un operatore la policy rifiuta con
  un errore di permesso; un utente col perimetro «tutti» crea un canale che non è di nessuno, e
  ogni sua distinta fallisce poi con `E_CONFIG_MANCANTE`.
* **Un canale usato da una distinta non si spegne più.** Il blocco conta ogni distinta e il canale
  non ha un ritiro: resta acceso per sempre, e di conseguenza non si spegne nemmeno il suo PSP.
* **Conto, centro e tipo si cambiano anche su un canale con distinte.** Nessuna di queste colonne
  ha un lucchetto, e la coerenza fra canale e distinta si giudica solo quando si scrive la
  distinta: spostato il canale sul conto di un'altra azienda, le distinte già scritte restano
  sotto un canale di un altro emittente, e la coda cambia perimetro senza errori.
* **Il centro è facoltativo, e può essere un centro interno.** Un canale senza centro si salva e
  fallisce alla prima distinta; niente impedisce di appoggiare un canale al centro dei fondi
  fattura o delle compensazioni.
* **La filiale sta in due posti.** Un canale `BANCA` porta la sua filiale, e il conto su cui
  atterra il denaro porta già la propria: le due possono divergere.
* **Il codice è unico su tutto il database**, mentre i canali sono separati per azienda: il
  rifiuto di un codice doppio rivela che il codice esiste in un'altra azienda.
* **`soggetto_ruolo_id` fuori da `PSP` non ha una regola**, e conta lo stesso: un canale di un
  altro tipo che nomina il ruolo di un PSP impedisce di spegnere quel PSP.
* **La tabella non ha storico**: chi ha spostato un canale da un conto a un altro, e quando, non
  resta scritto.

---

### Codici errore

* `E_ENTE_INCASSO_CONTO_NON_DI_INCASSO`: il conto agganciato ha un uso diverso da `INCASSO`.
* `E_ENTE_INCASSO_PSP_SOGGETTO_RUOLO_OBBLIGATORIO`, `E_ENTE_INCASSO_PSP_RUOLO_NON_PSP`,
  `E_ENTE_INCASSO_PSP_NON_CENSITO`, `E_ENTE_INCASSO_PSP_SPENTO`: un canale `PSP` incoerente, dal
  guard del PSP.
* `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`: canale nuovo, o spostato, su un legame il cui conto è ritirato.
* `E_PADRE_INESISTENTE`: una chiave esterna scritta punta a una riga che non c'è.
* `E_ATTIVO_PADRE_NON_ATTIVO`: al `COMMIT`, il centro o la filiale di un canale acceso sono spenti.
* `E_ATTIVO_BLOCK_CHILDREN_EXIST`: si spegne un canale nominato da una distinta.
* `E_CODICE_NON_MODIFICABILE`: un `UPDATE` cambia `codice_interno`.
* `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO`: il `codice` portato in maiuscolo supera la lunghezza della colonna.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-conto-incasso.sql` — un ente senza conto non si crea,
  qualunque sia il tipo; con un conto di incasso si crea, con un conto di pagamento è rifiutato
  e la frase dice quale uso ha trovato; un `UPDATE` che non tocca il conto passa.
* `db/pgtap/pagamenti/test-enti-incasso-psp.sql` — i tre rifiuti della forma del canale `PSP`.
* `db/pgtap/anagrafiche/test-ruoli-impresa-psp-vettore-gestore-v1.sql` — il canale spento che si
  modifica col PSP spento, il canale che non si riaccende finché il PSP è spento, il PSP che non
  si spegne coi canali accesi.
* `db/pgtap/anagrafiche/test-conto-bancario-ritirato-v1.sql` — sul conto ritirato un canale non
  nasce e non si sposta, e quello che c'è si modifica.
* `db/pgtap/rls/test-rls-pagamenti-perimetro.sql` — la policy è `FOR ALL`; un canale sul
  proprio conto si crea, su quello di un altro emittente è rifiutato, e l'altro emittente non
  lo vede.

---

### Note di migrazione

* 2026-08-22 — nasce `soggetto_ruolo_conto_bancario_id`, obbligatorio su tutti i tipi, con il
  guard sul conto di incasso.
* 2026-08-28 — si accende la row security, su una tabella ancora vuota; lo stesso giorno
  la policy viene corretta perché non copra più il «manca il conto».
* 2026-12-09 — il test della veste nella policy passa in una sottoquery, calcolata una volta per
  istruzione; la regola non cambia.

---

{% include-markdown "signature-core.md" %}
