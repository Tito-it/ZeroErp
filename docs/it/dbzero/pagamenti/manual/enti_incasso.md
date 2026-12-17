## 📘 Documentazione Concettuale – Tabella `pagamenti.enti_incasso`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il conto su cui atterra il denaro del canale
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — l'origine di incasso a cui il canale si appoggia
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda del canale, ricavata dal conto
> * [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp) — il censimento dei PSP, per i canali `PSP`
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — le distinte che arrivano da un canale
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_crea_ente_incasso](/dbzero/pagamenti/funzioni/fn_crea_ente_incasso) — il verbo che crea un canale
> * [pagamenti.fn_modifica_ente_incasso](/dbzero/pagamenti/funzioni/fn_modifica_ente_incasso) — il verbo che lo modifica e lo ritira
> * [script.fn_check_ente_incasso_ritirabile](/dbzero/script/funzioni/fn_check_ente_incasso_ritirabile) — perché un canale non si ritira
> * [pagamenti.trgfn_enti_incasso_emittente](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_emittente) — l'azienda dal conto
> * [pagamenti.trgfn_enti_incasso_guard_identita](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_identita) — conto, centro, tipo e prestatore di un canale usato
> * [pagamenti.trgfn_enti_incasso_guard_ritiro](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_ritiro) — il guard del ritiro
> * [pagamenti.trgfn_enti_incasso_guard_centro_interno](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_centro_interno) — il centro non è interno
> * [pagamenti.trgfn_enti_incasso_guard_conto_incasso](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_conto_incasso) — il conto deve essere di incasso
> * [pagamenti.trgfn_enti_incasso_guard_psp](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_psp) — la coerenza di un canale `PSP`
> * [anagrafiche.trgfn_psp_guard_enti_incasso_attivi](/dbzero/anagrafiche/funzioni/trgfn_psp_guard_enti_incasso_attivi) — il PSP con canali in uso non si spegne
> * [dbops.trgfn_child_requires_non_obsolete_via_ponte](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_via_ponte) — nessun canale nuovo su un conto ritirato
> * [dbops.trgfn_prevent_deactivate_if_children](/dbzero/dbops/funzioni/trgfn_prevent_deactivate_if_children) — il blocco dello spegnimento
> * [pagamenti.fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta) — risale dal canale all'emittente della distinta
> * [pagamenti.trgfn_vendite_contabili_guard_ente_centro](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_ente_centro) — il centro della distinta è quello del canale
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — il risolutore che la policy usa sull'azienda
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — i canali nel modello degli incassi, e chi vede che cosa
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il legame del ruolo, la filiale e il conto ritirato
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — il ritiro del canale, e il controllo a due passi sul conto ritirato

---

### 🎯 Scopo Principale

La tabella **`pagamenti.enti_incasso`** è il catalogo dei **canali** da cui arrivano i flussi di
incasso (banca, poste, PSP, altro): ogni canale è legato al conto dell'azienda su cui atterra il
denaro e ai riferimenti anagrafici e operativi che servono all'import e alla riconciliazione.

`tipo` vale `BANCA`, `POSTE`, `PSP` o `ALTRO`. `formato_flusso` e `regole_match` sono la
configurazione dell'import e dell'abbinamento automatico: nessuna funzione del database li legge,
perché né l'uno né l'altro sono costruiti.

Il `codice` si scrive in maiuscolo ed è unico **dentro l'azienda**: due aziende possono avere un
canale con lo stesso codice. `codice_interno` non si modifica dopo la creazione.

L'applicazione **legge soltanto**: la tabella la scrivono i due verbi, che chiedono il livello
`TUTTO` sull'area `pagamenti`.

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

⭐ **L'azienda sta anche in colonna**, in `emittente_soggetto_ruolo_id`: la scrive un trigger dal
conto, a ogni scrittura. Regge il perimetro e l'unicità del codice. La filiale invece non sta qui: è
quella del conto, e il canale non ne porta una seconda.

---

### ⚠️ La chiave esterna sa che il conto esiste, non che cosa è

Che il conto sia di **incasso** lo impone
[trgfn_enti_incasso_guard_conto_incasso](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_conto_incasso):
senza di lui un ente potrebbe appoggiarsi al conto dei **pagamenti**, che sta fuori
dall'unicità «un conto di incasso → un solo soggetto», e il perimetro tornerebbe a essere
un'assunzione senza che nessun errore lo dica. Che sia di una **nostra azienda** lo impone
[trgfn_enti_incasso_emittente](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_emittente).

📮 **Conseguenza operativa, ed è voluta**: finché un emittente non ha un conto con
`uso = 'INCASSO'` censito, non può configurare nessun canale. Si fallisce alla configurazione,
dove se ne accorge chi può rimediare, e non in esercizio, dove non se ne accorge nessuno.

**Il conto ritirato non prende canali.** Un canale nuovo, o lo spostamento di un canale, su un
legame il cui conto è ritirato è rifiutato (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`): il controllo
passa dal legame al conto. I canali che esistono già su quel conto si modificano.

---

### Il centro e il PSP

`centro_riscossione_id` è **obbligatorio**, e dice a quale origine di incasso il canale si appoggia:
il centro delle sue distinte deve essere quello. Non può essere un centro interno, fondi fattura o
compensazioni. Il centro nominato da un canale acceso deve essere acceso, controllo fatto al
`COMMIT`.

Per `tipo = PSP` il `soggetto_ruolo_id` è obbligatorio, deve avere il ruolo `PSP` e deve
esistere una riga in `anagrafiche.psp` per lo stesso soggetto-ruolo, accesa se il canale è in uso.
Sugli altri tipi resta vuoto. Lo verifica
[trgfn_enti_incasso_guard_psp](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_psp).

---

### ⭐ Un canale usato tiene la sua identità

Appena una distinta nomina il canale, in qualunque stato, conto, centro, tipo e prestatore non
cambiano più: le distinte hanno preso da lui l'azienda e il centro. Codice, descrizione, formato e
regole si cambiano sempre. Per un conto nuovo si crea un canale nuovo.

---

### Un canale si ritira

Un canale nominato da una distinta non si spegne (`E_ATTIVO_BLOCK_SI_RITIRA`): si ritira, con
`obsoleto_dal`. La data va dal giorno dell'ultima distinta a oggi, e nessuna distinta del canale
deve essere ancora aperta. I motivi li elenca
[fn_check_ente_incasso_ritirabile](/dbzero/script/funzioni/fn_check_ente_incasso_ritirabile).

Su un canale ritirato non nasce una distinta, non se ne sposta una e non esce un rimborso. Passa
solo la distinta di un **ripensamento**, che corregge un incasso già registrato e tiene il canale
di quella di partenza. Un canale ritirato non trattiene il suo PSP. Svuotando la data il canale
torna in uso, se il PSP è acceso.

`attivo` serve solo per un canale creato per errore, che nessuna distinta nomina.

---

### 🔒 Chi vede un canale: il perimetro è la sua azienda

La tabella ha la row security, con una policy `FOR ALL` (`rls_enti_incasso_perimetro_incasso`) sulla
colonna dell'azienda: una sessione con la veste `OPERATORE` vede i canali delle aziende del suo
perimetro; una sessione con un'altra veste non ne vede nessuno. Senza policy l'elenco dei canali,
IBAN compreso, sarebbe comune a tutte le aziende, e si vedrebbe come un dato, non come un errore.

Chi scrive sono i verbi, da proprietario, che la row security non filtra: il perimetro lo rimettono
loro in modifica, e il guard di scope sulla tabella (`E_SCOPE_EMITTENTE`) sempre.

---

### ⚠️ Che cosa oggi non copre

* **Il formato e le regole non li usa nessuno.** Si scrivono, ma l'import e l'abbinamento
  automatico non sono costruiti, e nessun controllo guarda che cosa contengono.

---

### Codici errore

* `E_ENTE_INCASSO_CONTO_NON_DI_INCASSO`: il conto agganciato ha un uso diverso da `INCASSO`.
* `E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE`: il titolare del conto non è una nostra azienda.
* `E_ENTE_INCASSO_IDENTITA_IMMUTABILE`: si cambia conto, centro, tipo o prestatore di un canale con
  delle distinte.
* `E_ENTE_INCASSO_CENTRO_INTERNO`: il centro scelto è interno.
* `E_ENTE_INCASSO_RUOLO_SOLO_PSP`: un canale di un altro tipo nomina un prestatore.
* `E_ENTE_INCASSO_RITIRO_DATA_FUTURA`, `E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA`,
  `E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE`: il ritiro negato, col suo motivo.
* `E_ENTE_INCASSO_NON_TROVATO`: il canale non c'è, o è fuori dal perimetro.
* `E_SCOPE_EMITTENTE`: il conto è di un'azienda fuori dal perimetro di chi agisce.
* `E_ENTE_INCASSO_PSP_SOGGETTO_RUOLO_OBBLIGATORIO`, `E_ENTE_INCASSO_PSP_RUOLO_NON_PSP`,
  `E_ENTE_INCASSO_PSP_NON_CENSITO`, `E_ENTE_INCASSO_PSP_SPENTO`: un canale `PSP` incoerente, dal
  guard del PSP.
* `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`: canale nuovo, o spostato, su un legame il cui conto è ritirato.
* `E_PADRE_INESISTENTE`: una chiave esterna scritta punta a una riga che non c'è.
* `E_ATTIVO_PADRE_NON_ATTIVO`: al `COMMIT`, il centro di un canale acceso è spento.
* `E_ATTIVO_BLOCK_SI_RITIRA`: si spegne un canale nominato da una distinta.
* `E_CODICE_NON_MODIFICABILE`: un `UPDATE` cambia `codice_interno`.
* `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO`: il `codice` portato in maiuscolo supera la lunghezza della colonna.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — i due verbi, l'identità, il centro
  interno, il ritiro e che cosa passa dopo.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — l'applicazione legge soltanto.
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
* 2026-12-16 — il canale prende l'azienda in colonna, il ritiro e un'identità che le distinte
  fissano; il centro diventa obbligatorio e la filiale sparisce, perché la dice il conto.
  L'applicazione perde la scrittura diretta: nascono i due verbi.

---

{% include-markdown "signature-core.md" %}
