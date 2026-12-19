# Brief DB — La mail del documento stampato, giro 1: controparte, allegato dalla stampa, chi vede tutto, i verbi

## ⏭️ Chi riparte — aggiornato al 2026-12-19

**Riparte: Tid, col via allo sviluppo.** D-11 … D-14 sono accolte come proposte il 2026-12-19 (§3); il giro non è
iniziato, e nessun changeSet è scritto. Al via la sessione DB parte dal lotto 0 (§6), poi i lotti A … H (§5).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | D-11 … D-14, accolte come proposte (2026-12-19) | §3 | — |
| 1-bis | Tid | Il via allo sviluppo | — | 1 |
| 2 | sessione DB | Il giro: pgTAP rossi, changeSet per lotti, prova sullo scratch, doc `manual/` e guide | §5, §6 | 1-bis |
| 3 | sessione DB | `/verifica-db`, in una sessione nuova | — | 2 |
| 4 | Tid | Apply, `ci_apply`, pgTAP verdi, doc auto-generata, commit | — | 3 |
| 5 | team BE/FE | Il giro BE e il giro FE dell'analisi, con le richieste del §7 | analisi §6.2, §6.3; qui §7 | 4 |
| 6 | sessione DB | Archiviazione di questo brief; l'analisi resta aperta fino al collaudo | — | 5 |

**Decisioni aperte di Tid:** nessuna. Prese: D-11 … D-14, come proposte (2026-12-19); la correzione del COMMENT di `fn_get_sorgente_emittente_sr_id` entra nel giro (2026-12-19, §5 lotto H).
**Da committare:** questo brief, e la testata aggiornata di
[analisi-email-documenti-stampati](analisi-email-documenti-stampati.md) (2026-12-19).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-19, su richiesta di Tid. **A chi:** Tid, poi la sessione DB
> che costruisce, poi il team BE/FE.
> **Origine:** [analisi-email-documenti-stampati](analisi-email-documenti-stampati.md), passo 4 e §6.1: il modello
> è deciso lì (D-0 … D-10, 2026-12-01) e qui non si ridiscute. Questo brief porta il giro DB su ciò che il catalogo
> dice **oggi**, e le domande nuove che ne escono.
> **Brief vicini verificati:**
>
> * [analisi-email-documenti-stampati](analisi-email-documenti-stampati.md): è la madre. Resta aperta per i giri BE,
>   FE e il collaudo; il dettaglio del giro DB sta qui e l'analisi rimanda.
> * [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md), riga di `config.email_allegato` nella
>   tabella del debito RLS: «il perimetro lì è l'ambito, non l'emittente». Questo giro non lo cambia: l'allegato resta
>   sotto la policy dei padri (§2.5). Nessuna sovrapposizione.
> * [valutazione-modello-di-dominio-db](valutazione-modello-di-dominio-db.md): nomina `email_log` ed `email_outbox`
>   per le FK verso `django.auth_user`. Tema diverso, nessuna sovrapposizione.
> * [brief-db-reseller](brief-db-reseller.md), giro 2 (D-R-17, 2026-12-19): alcuni tipi di ruolo si vedono per
>   azienda. La controparte della mail viene dal documento, che è della stessa azienda della mail (R-1): nessun
>   conflitto, ma il pgTAP lo costruisce (§6, T9).
> * Chiusi e già letti dall'analisi: `brief-db-email-visibilita-per-ambito`, `brief-db-revisione-documenti` (Q15),
>   `brief-db-email-perimetro-e-invio-di-sistema`, `brief-be-endpoint-senza-porta`. Chiuso dopo l'analisi e rilevante:
>   [brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md), D-VC-3 (2026-12-03), §2.1.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 12 oggetti, 2026-12-19):
>
> | Guida | Esito |
> | --- | --- |
> | [gestione-mail](../../guide/gestione-mail.md) | **coerente** nell'impianto; **indietro** sulla controparte, l'allegato dalla stampa, chi vede tutte le mail, i verbi, il registro immutabile. Si aggiorna nel giro (§5, lotto H) |
> | [documenti-e-stampe](../../guide/documenti-e-stampe.md) | **indietro**: il documento generato si spedisce, l'evento `INVIATO_EMAIL`. Si aggiorna nel giro. Il file citato da una mail non si cancella già oggi, per tutti (§2.4) |
> | [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) | **coerente**: due azioni nuove nel catalogo, i verbi nascono col guard in prima riga |
> | [gestione-dei-contatti](../../guide/gestione-dei-contatti.md) | **coerente**: `fn_get_contatti` e `fn_get_contatto_default` servono già «il contatto di un documento» |
> | [modello-documento-di-vendita](../../guide/modello-documento-di-vendita.md) | trovata per `config.azioni_processo`: **coerente** per assenza, non parla della mail |
>
> **Orfano:** `script.fn_scope_email_ambito` (e la sua gemella `_perimetro`): è la regola di chi vede una mail, un
> concetto del dominio. La guida `gestione-mail` ne descrive il contenuto senza nominarla: il lotto H la aggiunge
> al suo «Vedi anche».

---

## 0. Il piano

* **Fase 0 — Le decisioni nuove** (Tid)
  * [x] D-11: la sede della controparte di un documento (§3) — 2026-12-19
  * [x] D-12: l'evento `INVIATO_EMAIL` nasce all'esito, non alla conferma (§3) — 2026-12-19
  * [x] D-13: la bozza senza destinatario (§3) — 2026-12-19
  * [x] D-14: dove stanno i formati ammessi per gli allegati email (§3) — 2026-12-19
* **Fase 1 — Il giro DB** (sessione DB, §5)
  * [ ] Lotto 0: i pgTAP rossi (§6)
  * [ ] Lotto A: cataloghi e vocabolari
  * [ ] Lotto B: le colonne
  * [ ] Lotto C: la controparte del documento
  * [ ] Lotto D: chi vede tutte le mail
  * [ ] Lotto E: i guard, e il registro immutabile
  * [ ] Lotto F: il template per sorgente
  * [ ] Lotto G: i verbi e la capability
  * [ ] Lotto H: doc `manual/` e guide
* **Fase 2 — Verifica e apply** (`/verifica-db`, poi Tid)
* **Fase 3 — Le richieste al BE/FE** (§7), consegnate con l'apply

---

## 1. Il modello, in una pagina

Deciso nell'analisi, non si riapre qui: la mail ha una **controparte** (`soggetto_ruolo_id`, D-1), che per la
mail di un documento è quella del documento e la scrive il verbo (D-6); i destinatari sono liberi. L'allegato
della stampa **si cita**, non si copia (D-5). La mail della stampa nasce `REPARTO`, `OPERATORE` a scelta (D-2). Chi
ha `consulta_email_tutte` vede `REPARTO` e `OPERATORE`, sempre dentro il perimetro emittente; `SISTEMA` resta al
super admin (D-3). Vedere il documento non dà la mail (D-4). La PEC non si propone (D-7). Il documento senza file
non si spedisce, col motivo (D-8). Tutto l'outbox passa dai verbi, coi formati in un vocabolario (D-9). Il testo
è `INVIO_DOCUMENTO`, con la sorgente come dimensione di override (D-10). La mail spedita si conserva intera (R-6).

---

## 2. Che cosa dice il catalogo oggi (dbdev e doc auto-generata, 2026-12-19)

Letto da struttura e contratto, non da conteggi.

### 2.1 ⚠️ La funzione che l'analisi voleva estendere è ritirata

L'analisi (§3.1) estende `script.fn_resolve_controparte_sr_id` con i modi di DDT, preventivo, offerta, contratto.
Il 2026-12-03 quella funzione è stata **ritirata** (`20261203-34`) e sostituita da
`script.fn_resolve_controparte_ba_id` (`20261203-30`), per la decisione D-VC-3 di brief-db-accessi-area-clienti:
il perimetro della veste cliente è un insieme di **conti**. La nuova:

* risponde col **billing account**, non col ruolo;
* serve le **policy** del cliente (modi `fattura`, `fattura_sdi`, `ordine`, `ordine_riga`), e il fornitore non la usa.

Estenderla per la mail le darebbe un secondo mestiere e un risultato del tipo sbagliato. La sede va ridecisa: D-11.

### 2.2 La sorgente di un documento generato, e le sue colonne di controparte

`documenti_generati` porta `sorgente_tipo_id` (FK `config.sorgenti`) e la chiave (`sorgente_id` o `sorgente_uid`).
Il catalogo delle sorgenti ha già il BB gemello di ciò che serve: `script.fn_get_sorgente_emittente_sr_id`, «chi
emette questo documento», che sceglie la colonna dalla **presenza** nella tabella del tipo. Per la controparte la
presenza non basta, perché più colonne sono candidate:

| Sorgente (`codice_interno`) | Tabella | Colonne di parte, dal catalogo | Controparte (proposta D-11) |
| --- | --- | --- | --- |
| `ORDINE_VENDITA` | `vendite.ordini` | `soggetto_ruolo_id` (NOT NULL), `agente_soggetto_ruolo_id`, `billing_account_id` | `soggetto_ruolo_id` |
| `DDT_VENDITA` | `vendite.ddt` | `destinatario_…` (NOT NULL), `mittente_…`, `vettore_…`, `billing_account_id` (nullable) | `destinatario_soggetto_ruolo_id` (D-6) |
| `RESO_VENDITA` | `vendite.resi` | `destinatario_soggetto_ruolo_id`, `billing_account_id` | ⚠️ da leggere sul modello del reso: chi è il destinatario di un reso di vendita |
| `FATTURA`, `PREVENTIVO`, `OFFERTA_COMMERCIALE`, `CONTRATTO`, `COMMESSA`, `ATTIVITA_CONSUMI` | `vendite.*` | `billing_account_id` (più l'emittente su fattura e commessa) | il ruolo del conto (`billing_account.soggetto_ruolo_id`) |
| `RICEVUTA` | `shop.ricevute` | `soggetto_ruolo_id`, `billing_account_id` | `soggetto_ruolo_id` |
| `ORDINE_ACQUISTO` | `acquisti.ordini` | `soggetto_ruolo_id` | `soggetto_ruolo_id` (il fornitore) |
| `DDT_ACQUISTO` | `acquisti.ddt` | `destinatario_…`, `mittente_…` | `mittente_soggetto_ruolo_id` (il fornitore) |
| `DISTINTA_INCASSO` | `pagamenti.vendite_contabili` | solo l'emittente | nessuna |
| `INVENTARIO`, `RETTIFICA`, `TRASFERIMENTO`, `EVENTO_ASSET`, `EMAIL` | | nessuna | nessuna |

⭐ La tabella copre **tutte** le sorgenti del catalogo, non solo quelle che oggi hanno un modello di stampa: una
sorgente può prendere un modello domani, e la sua controparte deve essere già scritta (regola zero). Il DDT di
acquisto mostra perché la colonna si dichiara e non si indovina: lì la controparte è il **mittente**.

### 2.3 Le tabelle della mail

| Oggetto | Oggi | Che cosa serve |
| --- | --- | --- |
| `email_outbox`, `email_log` | nessun legame con una controparte; `destinatario varchar(255) NOT NULL` sull'outbox | `soggetto_ruolo_id`; D-13 |
| `email_allegato` | `file_path NOT NULL`; `chk_email_allegato_origine` = `UPLOAD`, `TEMPLATE`; il guard `trgfn_email_allegato_guard_solo_bozza` già impedisce di toccare l'allegato di una mail spedita | origine `DOCUMENTO`, `documento_generato_file_id` |
| `email_log` | ⛔ **`zeroerp_app` ha `UPDATE` e `DELETE`**, nessun trigger li ferma: R-6 **non** è presidiata. Il BE aggiorna `stato`, `errore`, `inviato_at`, `email_account_id`, `tentativi` (`email_repository.update_log_stato`) e `email_outbox_id` (`update_log_outbox_link`); per `SISTEMA` passa da `config.fn_chiudi_email_sistema` | il guard dell'immutabilità (lotto E) |
| policy `rls_email_log_ambito`, `rls_email_outbox_ambito` | chiamano `script.fn_scope_email_ambito_perimetro`, **pura** e `IMMUTABLE`, con quattro risposte su chi guarda già calcolate dalla policy | una quinta risposta, `consulta_email_tutte` (lotto D) |
| `config.fn_resolve_email_template(p_codice, p_unita_organizzativa_id, p_tipo_prestazione_id, p_lingua)` | nessuna dimensione per sorgente; `email_template` ha `unita_organizzativa_id`, `tipo_prestazione_id`, `lingua` | la sorgente (lotto F) |
| `config.azioni_processo` | nessuna azione della mail; l'area `documenti` (id 11) ha `documenti_template_manage` | `invia_email`, `consulta_email_tutte` |

⚠️ **Le sedi da correggere rispetto all'analisi.** L'analisi (§4.2) mette la regola in `fn_scope_email_ambito`;
le policy chiamano la gemella `fn_scope_email_ambito_perimetro`, e `fn_scope_email_ambito` è la sua composizione
per chi chiama fuori da una policy. La sede della regola è `_perimetro`; l'altra la eredita.

### 2.4 I documenti generati

* `documenti_generati_file`: `trg_…_a03_block_delete_dlt` vieta **già** ogni DELETE
  (`E_FILE_DOCUMENTO_DELETE_VIETATA`). La «garanzia nuova» dell'analisi (§6.1, il file citato non si cancella) è
  già vera per tutti i file: la FK `RESTRICT` la rende vera anche se il blocco un giorno si allentasse. Il lettore
  da censire, la pulizia dello storage, non può cancellare la riga già oggi.
* `documenti_generati_eventi.evento_tipo`: `CHECK` letterale (`GENERATO`, `SCARICATO`, `ALLEGATO_AGGIUNTO`,
  `RISTAMPA_FEDELE`), con `esito` `OK`/`KO`/`WARN`; tabella immutabile (blocco di UPDATE e DELETE).
* I formati: il vocabolario c'è, `config.formati_file` (`mime_type`, `estensione`), con le tabelle di
  abbinamento `documenti.tipi_file_documento_formati` e `tipi_asset_documento_formati`, lette da
  `documenti.trgfn_guard_formato_ammesso`. Il BE tiene i formati della mail in `ALLOWED_MIME_TYPES`
  (`backend/apps/core/services/email_outbox_service.py`): D-14.

### 2.5 Il presidio degli stati

`dbops.vw_stati_check_scrittori` e il suo cancello pgTAP (`test-stati-check-scrittori-v1`) chiedono che ogni
valore di una colonna di stato abbia uno scrittore. I valori nuovi di questo giro (`DOCUMENTO` per l'origine,
`INVIATO_EMAIL` per l'evento) li scrivono i verbi del lotto G: devono nascere nello stesso giro, o il cancello è
rosso. Va riletto al lotto 0 se `origine` ed `evento_tipo` sono fra le colonne censite.

---

## 3. Le decisioni nuove (Tid) — accolte come proposte il 2026-12-19

| # | Domanda | Decisione (la proposta, accolta) | Alternativa scartata |
| --- | --- | --- | --- |
| D-11 | Dove sta «la controparte di un documento», ora che `fn_resolve_controparte_sr_id` non c'è (§2.1) | **(a)** Una colonna nel catalogo `config.sorgenti`, accanto a `label_selector`: il nome della colonna della tabella del tipo che porta la controparte (un `*soggetto_ruolo_id` o `billing_account_id`), NULL se la sorgente non ne ha. La legge un BB nuovo, `script.fn_get_sorgente_controparte_sr_id(tipo, id, uid)`, gemello di `fn_get_sorgente_emittente_sr_id`: stessa forma, stesso fail-closed su catalogo incoerente; il conto si traduce nel suo ruolo. I valori sono quelli della §2.2 | (b) Estendere `fn_resolve_controparte_ba_id`: risponde col conto, serve le policy del cliente, e il fornitore non ha conto. (c) Un `CASE` sul `codice_interno` dentro la funzione: un'altra lista da tenere allineata al catalogo, e §6d |
| D-12 | Quando nasce l'evento `INVIATO_EMAIL` sul documento | **All'esito**, non alla conferma: lo scrive il verbo che chiude l'esito, con `esito` `OK` su `SENT`/`SIMULATA` e `KO` sul fallimento definitivo, e `detail` col riferimento al registro. Uno per mail, non uno per tentativo. ⚠️ Corregge l'analisi §3.3 («all'invio confermato»): alla conferma la mail non è ancora partita, e il registro degli eventi è immutabile, quindi un evento scritto lì e poi fallito resterebbe falso | All'invio confermato, come nell'analisi |
| D-13 | La bozza dal documento quando la controparte non ha un contatto email: `destinatario` è `NOT NULL` | **`destinatario` nullable finché la mail è `DRAFT`**, con un `CHECK` che lo chiede in ogni altro stato: la bozza nasce, e l'operatore scrive l'indirizzo. È una garanzia ritirata (§4) | Rifiutare la bozza: l'operatore non potrebbe scrivere a mano l'indirizzo che D-6 ammette |
| D-14 | Dove stanno i formati ammessi per gli allegati email (D-9) | Una tabella di abbinamento **`config.email_formati_ammessi`** (`formato_file_id`), sul modello di `tipi_file_documento_formati`, letta da un guard su `email_allegato` per ogni origine; `ALLOWED_MIME_TYPES` del BE si ritira | Una colonna booleana su `config.formati_file`: mescola in un vocabolario comune l'uso di un dominio solo |

---

## 4. Garanzie ritirate (censimento lato DB, 2026-12-19)

Il censimento DB va riconfermato al lotto 0 con `pg_depend`, `prosrc` e i pgTAP. Quello applicativo è la
richiesta del §7.

| Oggetto | Proprietà che i lettori davano per scontata | Lettori DB | Esito |
| --- | --- | --- | --- |
| `email_allegato.file_path NOT NULL` | «ogni allegato ha un file sul disco delle mail» | `trgfn_email_allegato_guard_solo_bozza` (confronta la riga intera in `to_jsonb`, non legge `file_path`); `test-email-guard-solo-bozza` | non ne dipende: il guard confronta le righe, non il file |
| `chk_email_allegato_origine` | «l'origine è `UPLOAD` o `TEMPLATE`» | nessuna funzione DB legge `origine` | non ne dipende |
| `fn_scope_email_ambito_perimetro` | «una mail `OPERATORE` la vede solo l'autore o il super admin» | le due policy; `fn_scope_email_ambito`; `dbops.vw_email_da_guardare`; i pgTAP `rls/test-rls-email-*` | le policy e la composizione si adeguano nel lotto D; la vista del presidio legge come chi la apre: da rileggere al lotto 0 |
| `email_outbox.destinatario NOT NULL` (se D-13) | «ogni bozza ha un destinatario» | `fn_get_stato_testata_documento` (legge l'outbox come sorgente `EMAIL`) | da rileggere al lotto 0 |

---

## 5. Il giro

Ogni lotto: pgTAP rosso, changeSet, prova con `scripts/prova_changeset.py … --pgtap`, sullo scratch. I numeri dei
changeSet si prendono con `scripts/prossimo_changeset.py` al momento di salvare.

### Lotto A — Cataloghi e vocabolari (`80_data` dai CSV, `00_schema` per i `CHECK`)

* `config.azioni_processo`: `invia_email`, `consulta_email_tutte`, area `config`, non pericolose (analisi §4.2,
  §4.3). ⚠️ L'area `config` va confermata leggendo `config.aree_funzionali`; l'analisi la proponeva, il catalogo
  ha anche `documenti`.
* `config.sorgenti`: la colonna della controparte e i valori della §2.2 (D-11). Serve un presidio che la colonna
  dichiarata esista nella tabella del tipo: si guarda se `test-grammatica-catalogo-sorgenti-entita-v1` lo fa già
  per `label_selector`, e lo si estende; se no, nasce lì.
* `chk_email_allegato_origine` con `DOCUMENTO`; `chk_documenti_generati_eventi_evento_tipo` con `INVIATO_EMAIL`.
* `config.email_formati_ammessi` e il suo seed dai formati di `ALLOWED_MIME_TYPES` di oggi (D-14): seed di
  catalogo (§11.7).
* Il template `INVIO_DOCUMENTO` in `config.email_template`. ⚠️ Da classificare secondo §11.7: il testo lo
  personalizza l'utente, quindi è con ogni probabilità **primo impianto**, non catalogo.

### Lotto B — Le colonne (`00_schema`)

* `email_outbox.soggetto_ruolo_id`, `email_log.soggetto_ruolo_id`: FK `anagrafiche.soggetti_ruoli`, nullable.
  Indice `email_log (soggetto_ruolo_id, inviato_at DESC)` per lo storico, provato con EXPLAIN **come
  applicazione** (§13.1), con la policy accesa.
* `email_allegato`: `documento_generato_file_id` (FK `documenti.documenti_generati_file`, `ON DELETE RESTRICT`),
  `file_path` nullable, un `CHECK` di forma (`num_nonnulls(file_path, documento_generato_file_id) = 1`) e uno di
  coerenza con l'origine (`DOCUMENTO` ⇔ il file della stampa). Indice sulla FK.
* `email_template.sorgente_tipo_id` (FK `config.sorgenti`, nullable), e l'unicità della risoluzione allargata
  alla dimensione nuova.
* `email_outbox.destinatario` nullable in `DRAFT`, col suo `CHECK` (D-13).

### Lotto C — La controparte del documento (`20_code`)

* `script.fn_get_sorgente_controparte_sr_id(p_sorgente_tipo_id, p_sorgente_id, p_sorgente_uid)` (D-11):
  `SECURITY DEFINER`, `search_path` bloccato, `STABLE`; solleva su catalogo incoerente come la gemella, risponde
  NULL solo per «questa sorgente non ha controparte». Pagina `manual/`.

### Lotto D — Chi vede tutte le mail (`20_code`)

* `fn_scope_email_ambito_perimetro` prende un quinto argomento, `p_vede_tutte boolean`, in OR con autore e reparto
  su `REPARTO` e `OPERATORE`, **sempre in AND con l'emittente**; `SISTEMA` invariato. Cambio di firma: DROP e
  CREATE (§5f), con le dipendenze.
* Le due policy lo calcolano una volta per istruzione, in sottoquery, come le altre quattro risposte:
  `(SELECT script.fn_check_azione_processo(<utente di sessione>, 'consulta_email_tutte'))`. EXPLAIN come
  applicazione.
* `fn_scope_email_ambito` lo compone come compone le altre.

### Lotto E — I guard (`20_code`, linee-guida-trigger)

* Su `email_allegato`, per l'origine `DOCUMENTO`: il documento è della stessa azienda della mail (R-1); la
  controparte del documento (lotto C) è quella della mail, o il documento non ne ha (D-6, «una mail, una
  controparte»). Nei due sensi: un UPDATE di `emittente_fiscale_id` o `soggetto_ruolo_id` sull'outbox con allegati
  `DOCUMENTO` incoerenti è rifiutato.
* Il formato ammesso (D-14), per ogni origine.
* **Il registro immutabile (R-6)**: su `email_log` un `BEFORE UPDATE` che ammette solo le colonne dell'esito
  (`stato`, `errore`, `tentativi`, `prossimo_tentativo`, `inviato_at`, `email_account_id`) e `email_outbox_id` da
  NULL a un valore; un `BEFORE DELETE` che rifiuta sempre. I codici d'errore nuovi nel catalogo, con la policy.
  ⚠️ Il percorso di oggi del BE (`update_log_stato`, `update_log_outbox_link`) resta ammesso: il guard non rompe il
  BE prima che arrivino i verbi.

### Lotto F — Il template per sorgente (`20_code`)

* `fn_resolve_email_template` con `p_sorgente_tipo_id` **in coda, `DEFAULT NULL`**: la chiamata di oggi del BE a
  quattro argomenti resta valida. La sorgente entra nell'ordine degli override accanto a reparto e tipo
  prestazione (D-10); la precedenza fra le dimensioni si scrive nel corpo e nel COMMENT.

### Lotto G — I verbi e la capability (`20_code`)

Tutti con `script.fn_guard_azione(<utente>, 'invia_email')` in prima riga (R-5), sotto RLS di chi chiama.

* `config.fn_email_bozza_crea(…)`: l'unico INSERT dell'outbox (regola del 2). La usa il BE per le bozze da
  pratica e da template, e la compone il verbo seguente.
* `config.fn_email_bozza_da_documento(p_documento_generato_id, p_ambito)`: azienda e controparte dal documento,
  ambito `REPARTO` o `OPERATORE` (senza reparto: `OPERATORE`, analisi §4.1), account e template risolti, il
  destinatario predefinito, gli allegati `DOCUMENTO` del file principale e degli allegati della stampa. Rifiuta il
  documento senza file principale (D-8).
* `config.fn_email_destinatari_proposti(p_documento_generato_id)`: lettura; i contatti email della controparte e
  degli altri ruoli del documento, dalla cascata di `fn_get_contatti`, col predefinito marcato; niente PEC (D-7).
* `config.fn_email_bozza_modifica(…)`, `config.fn_email_bozza_allega_documento(…)`,
  `config.fn_email_bozza_allega_file(…)` (la riga dell'upload: il file lo scrive il BE),
  `config.fn_email_bozza_togli_allegato(…)`, `config.fn_email_bozza_annulla(…)`: solo in `DRAFT`.
* `config.fn_email_bozza_conferma(…)`: `READY`, la riga di registro con la controparte, l'aggancio degli allegati
  e il legame outbox ↔ log nella stessa transazione.
* **L'esito**: `config.fn_chiudi_email_sistema` si allarga a ogni ambito (regola del 2: non nasce una seconda
  chiusura). Per l'ambito non di sistema chiude solo una mail che chi chiama vede, e scrive l'evento
  `INVIATO_EMAIL` sui documenti citati (D-12). ⚠️ Il nome «sistema» non dice più il vero: se cambia, è un cambio
  di firma col BE (§7).
* La capability per riga (§12.5): `script.fn_check_invia_email_documento(p_documento_generato_id)`, coi motivi
  di **stato** (senza file, D-8). Il permesso `invia_email` non è un motivo: nasconde l'azione (§12.1).

### Lotto H — Doc

* `manual/` delle funzioni nuove e cambiate; i COMMENT al presente.
* Guide: `gestione-mail` (controparte, origine `DOCUMENTO`, le due azioni, i verbi, il registro immutabile,
  `fn_scope_email_ambito` nel «Vedi anche»); `documenti-e-stampe` (§6, §10, §12 dell'analisi §7). Le pagine
  `manual/` del BE restano al team BE (§7).
* **Il COMMENT di `script.fn_get_sorgente_emittente_sr_id`** (Tid, 2026-12-19): fuori dal tema della mail, ma
  la funzione è la gemella di quella del lotto C, ed entra in questo giro. Il COMMENT dice «il billing account e'
  facoltativo su ordini, preventivi, bolle e resi»; il catalogo (2026-12-19) ha `billing_account_id` **NOT NULL**
  su ordini e preventivi (`20261009-64`, `20261008-52`), nullable solo su `vendite.ddt` e `vendite.resi`. La strada
  (2), l'emittente prima del conto, resta giusta: sui documenti di vendita l'emittente è NOT NULL, e su bolle e
  resi il conto può mancare. Solo `COMMENT ON` in `20_code/script`, con la firma ancorata (`%TYPE`) e il testo vivo
  nel `rollback`. La frase da sostituire diventa: «(2) emittente_fiscale_id tradotto in soggetto_ruolo (i
  documenti di vendita, dove e' NOT NULL, mentre il billing account puo' mancare su bolle e resi)».
  ⚠️ La stessa cosa sbagliata sta nel commento del **corpo** («su ordini, preventivi, ddt e resi il BA e'
  NULLABLE»): correggerlo vuol dire ricreare la funzione, ed è fuori dalla richiesta. Lo si scrive qui, e decide
  Tid se ricrearla nello stesso giro.

---

## 6. I pgTAP (lotto 0, rossi prima del giro)

Ogni caso si **costruisce** nel test: niente prove sulla popolazione di oggi.

| # | Che cosa |
| --- | --- |
| T1 | Ambiti con e senza `consulta_email_tutte`: `REPARTO` e `OPERATORE` visibili all'autorizzato, `SISTEMA` no; due aziende, l'autorizzato di una sola non vede l'altra |
| T2 | L'allegato `DOCUMENTO` di un'altra azienda: rifiutato |
| T3 | L'allegato di un documento con un'altra controparte: rifiutato; quello di un documento senza controparte: ammesso |
| T4 | Il `CHECK` di forma e di origine dell'allegato |
| T5 | `fn_get_sorgente_controparte_sr_id`: un caso per ogni colonna dichiarata nel catalogo (ruolo diretto, conto tradotto, mittente del DDT di acquisto), NULL per la sorgente senza controparte, errore su catalogo incoerente |
| T6 | Il registro: UPDATE dell'esito ammesso, UPDATE del contenuto rifiutato, DELETE rifiutato |
| T7 | I verbi senza `invia_email`: rifiutati; con: la bozza dal documento ha azienda, controparte, ambito e allegati attesi; senza file: rifiutata col codice |
| T8 | L'esito scrive un evento per mail sui documenti citati, `OK` o `KO` (D-12) |
| T9 | La controparte di un tipo di ruolo visibile per azienda (D-R-17 del reseller): la mail di quell'azienda la porta, l'altra azienda non la vede |
| T10 | La risoluzione del template con la sorgente: override per sorgente, ripiego senza |
| T11 | I pgTAP esistenti da rileggere: `rls/test-rls-email-*`, `config/test-email-guard-solo-bozza`, `config/test-fn-email-sistema`, `dbops/test-vw-email-da-guardare`, `dbops/test-stati-check-scrittori-v1`, `config/test-grammatica-catalogo-sorgenti-entita-v1` |

---

## 7. Le richieste al team BE/FE

Si consegnano con l'apply. Il lato DB resta allineato a ciò che il BE fa **oggi** fino al loro arrivo: il lotto E
ammette il percorso attuale del registro, il lotto F tiene la firma a quattro argomenti.

* **Censisci gli scrittori dell'outbox, del registro e degli allegati**, e passali ai verbi del lotto G. Quelli già
  noti: `backend/apps/core/db/email_repository.py` (`create_outbox`, `update_outbox`, `update_outbox_stato`,
  `create_allegato`, `delete_allegato`, `delete_allegati_by_outbox`, `copy_allegati_to_log`, `insert_log`,
  `update_log_stato`, `update_log_outbox_link`), `services/email_outbox_service.py`, `services/email_service.py`,
  `management/commands/send_pending_emails.py`. L'elenco non è chiuso: chiamano la mail anche
  `apps/vendite/services/approvazioni_prezzo_service.py`, `core/services/presidi_digest.py`,
  `core/services/coda_lavori/notifica_digest_muto_handler.py`, `apps/amm_software/api/email_views.py`.
* **Censisci i lettori di `email_allegato.file_path` che contano sul file proprio della mail** (download, guard di
  path traversal, `_delete_file`/`_delete_files`, l'invio): con l'origine `DOCUMENTO` il file sta nello storage
  dei documenti, con la `storage_key`.
* **Censisci i lettori di `origine`** e di `email_outbox.destinatario` (D-13).
* `ALLOWED_MIME_TYPES` si ritira: il formato lo dice il DB (D-14).
* Le view dell'outbox sull'azione `invia_email`, la lista sull'ambito allargato (filtro «solo le mie»), i filtri
  dello storico, la rotta `da-documento`: analisi §6.2. La capability del lotto G arriva alla lista dei documenti
  generati come colonne di riga (§12.5).
* Le pagine `manual/` del BE: analisi §7.

---
{% include-markdown "signature-core.md" %}
