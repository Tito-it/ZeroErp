# Brief DB — La mail del documento stampato, giro 1: controparte, allegato dalla stampa, chi vede tutto, i verbi

## ⏭️ Chi riparte — aggiornato al 2026-12-20

**Riparte: Tid, col via allo sviluppo.** La seconda verifica critica (2026-12-20, §2.7), fatta sul catalogo e sul
codice BE dopo le D-15 … D-27, ha trovato diciotto fatti: tredici correggono il testo dei lotti, cinque chiedevano
una scelta (D-28 … D-32, §3-ter), e Tid le ha accolte tutte come proposte lo stesso giorno. Il giro non è iniziato,
e nessun changeSet è scritto. Al via la sessione DB parte dal lotto 0 (§6), poi i lotti A … H (§5), letti insieme
al §2.7.

⚠️ Il resto di questo paragrafo è la storia prima della seconda verifica. La verifica critica del 2026-12-19 (§2.6) ha corretto il brief dove il
catalogo bastava a decidere, e ha aperto le scelte D-15 … D-27, con la regola nuova di Tid «nessuno vede tutte le
mail, nemmeno il super admin: si lavora dentro un'azienda scelta» (D-15). Il 2026-12-20 Tid le ha accolte tutte
come proposte (§3-bis). Il giro non è iniziato, e nessun changeSet è scritto. Al via la sessione DB parte dal lotto 0 (§6),
poi i lotti A … H (§5).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | D-11 … D-14, accolte come proposte (2026-12-19) | §3 | — |
| 1-ter | ✅ sessione DB | La verifica critica: le correzioni nel brief, le scelte in §3-bis (2026-12-19) | §2.6, §3-bis | — |
| 1-quater | ✅ Tid | D-15 … D-27, accolte come proposte (2026-12-20) | §3-bis | — |
| 1-quinquies | ✅ sessione DB | La seconda verifica critica: le correzioni e le scelte (2026-12-20) | §2.7, §3-ter | — |
| 1-sexies | ✅ Tid | D-28 … D-32, accolte come proposte (2026-12-20) | §3-ter | — |
| 1-bis | Tid | Il via allo sviluppo | — | — |
| 2 | sessione DB | Il giro: pgTAP rossi, changeSet per lotti, prova sullo scratch, doc `manual/` e guide | §5, §6 | 1-bis |
| 3 | sessione DB | `/verifica-db`, in una sessione nuova | — | 2 |
| 4 | Tid | Apply, `ci_apply`, pgTAP verdi, doc auto-generata, commit | — | 3 |
| 5 | team BE/FE | Il giro BE e il giro FE dell'analisi, con le richieste del §7 | analisi §6.2, §6.3; qui §7 | 4 |
| 6 | sessione DB | Archiviazione di questo brief; l'analisi resta aperta fino al collaudo | — | 5 |

**Decisioni aperte di Tid:** nessuna. Prese: D-28 … D-32, come proposte (2026-12-20, §3-ter); D-11 … D-14, come proposte (2026-12-19), con
la D-12 e la D-13 corrette dalla verifica (§3); la correzione del COMMENT di `fn_get_sorgente_emittente_sr_id` entra
nel giro (2026-12-19, §5 lotto H); D-15 (a, b, c) … D-27, come proposte (2026-12-20, §3-bis), con la D-11, la D-15c,
la D-21 e la D-25 corrette dalla seconda verifica (§2.7 W8, W6, W2, W9).
**Da committare:** la seconda verifica e le sue decisioni (§2.7, §3-ter e i marcatori ⚠️ di questo brief), la testata di
[analisi-email-documenti-stampati](analisi-email-documenti-stampati.md) e la riga del cantiere in
`.codex/PROJECT_CONTEXT.md` (2026-12-20). Il resto è già committato.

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
> | [sorgente-polimorfa](../../guide/sorgente-polimorfa.md) | ⚠️ mancava al primo giro, trovata dalla verifica (2026-12-19, script rilanciato su 14 oggetti): è la guida di `config.sorgenti` e della gemella del lotto C. **Indietro**: §4 («chi fa che cosa») non ha la riga «chi è la controparte?», e §7 («Aggiungere una tabella che nasce da») non chiede la colonna della controparte (D-11). Si aggiorna nel lotto H |
> | [gestione-mail](../../guide/gestione-mail.md), sulla D-15 | **contraddetta: cambio di modello deciso (D-15, Tid, 2026-12-20)**: §«Ambito e visibilità» dà all'ADMIN le mail `REPARTO` e `OPERATORE` delle aziende del suo perimetro, che per il super admin è l'universo. È il cambio di modello della D-15, che restringe per la sola mail la decisione del 2026-08-17 («il super admin è l'unico attore multi-emittente», `fn_get_emittenti_scope_pk_ids`). Si aggiorna nel lotto H |
>
> | [processi-automatici-classe-e-identita](../../guide/processi-automatici-classe-e-identita.md) | ⚠️ mancava, trovata dalla seconda verifica (2026-12-20, script su 17 oggetti) per `dbops.vw_email_da_guardare`: **coerente**. Il presidio resta «dovuta da più di un'ora»; cambia sotto di lui la vista della coda (§2.7 W2), non la sua domanda |
> | [configurazione-e-gestione-parametri](../../guide/configurazione-e-gestione-parametri.md) | ⚠️ mancava, trovata dalla seconda verifica per `config.parameters` (D-26): **coerente**, i due parametri nuovi sono parametri tabellari come gli altri (§2.7 W14) |
> | [gestione-mail](../../guide/gestione-mail.md), dalla seconda verifica | **indietro** anche in §«Allegati» (formati e limiti dal DB: D-14, D-26), §«Coda email e retry» (chi riprova: D-28; la `PENDING` in invio: D-21) e §«Settings Django» (i due limiti). Si aggiornano nel lotto H |
>
> **Orfano:** `script.fn_scope_email_ambito` (e la sua gemella `_perimetro`): è la regola di chi vede una mail, un
> concetto del dominio. La guida `gestione-mail` ne descrive il contenuto senza nominarla: il lotto H la aggiunge
> al suo «Vedi anche». Con la seconda verifica anche `config.vw_email_in_coda`, la sede di «che cosa è in coda»
> (§2.7 W2): stessa guida, stesso «Vedi anche».

---

## 0. Il piano

* **Fase 0 — Le decisioni nuove** (Tid)
  * [x] D-11: la sede della controparte di un documento (§3) — 2026-12-19
  * [x] D-12: l'evento `INVIATO_EMAIL` nasce all'esito, non alla conferma (§3) — 2026-12-19
  * [x] D-13: la bozza senza destinatario (§3) — 2026-12-19
  * [x] D-14: dove stanno i formati ammessi per gli allegati email (§3) — 2026-12-19
  * [x] La verifica critica: correzioni nel brief (§2.6) — 2026-12-19
  * [x] D-15 … D-27, le scelte della verifica e la regola «un'azienda scelta» (§3-bis) — 2026-12-20
  * [x] La seconda verifica critica: correzioni nel brief (§2.7) — 2026-12-20
  * [x] D-28 … D-32, le scelte della seconda verifica (§3-ter) — 2026-12-20
* **Fase 1 — Il giro DB** (sessione DB, §5)
  * [ ] Lotto 0: i pgTAP rossi (§6)
  * [ ] Lotto A: cataloghi e vocabolari
  * [ ] Lotto B: le colonne
  * [ ] Lotto C: la controparte del documento
  * [ ] Lotto D: chi vede le mail, dentro un'azienda scelta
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
ha `consulta_email_tutte` vede `REPARTO` e `OPERATORE`, sempre dentro il perimetro emittente (⚠️ ristretta dalla
D-15, 2026-12-20, §3-bis: la mail si vede dentro un'azienda scelta, per tutti); `SISTEMA` resta al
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

| Sorgente (`codice_interno`) | Tabella | Colonne di parte, dal catalogo | Controparte (D-11) |
| --- | --- | --- | --- |
| `ORDINE_VENDITA` | `vendite.ordini` | `soggetto_ruolo_id` (NOT NULL), `agente_soggetto_ruolo_id`, `billing_account_id` | `soggetto_ruolo_id` |
| `DDT_VENDITA` | `vendite.ddt` | `destinatario_…` (NOT NULL), `mittente_…`, `vettore_…`, `billing_account_id` (nullable) | `destinatario_soggetto_ruolo_id` (D-6) |
| `RESO_VENDITA` | `vendite.resi` | `destinatario_soggetto_ruolo_id` (NOT NULL), `billing_account_id` (nullable) | `destinatario_soggetto_ruolo_id`: il COMMENT della colonna dice «cliente, ereditato dal DDT», e `fk_resi_ba_cliente` lo lega al ruolo del conto (verifica, 2026-12-19) |
| `FATTURA`, `PREVENTIVO`, `OFFERTA_COMMERCIALE`, `CONTRATTO`, `COMMESSA`, `ATTIVITA_CONSUMI` | `vendite.*` | `billing_account_id` (più l'emittente su fattura e commessa) | il ruolo del conto (`billing_account.soggetto_ruolo_id`) |
| `RICEVUTA` | `shop.ricevute` | `soggetto_ruolo_id`, `billing_account_id` | `soggetto_ruolo_id` |
| `ORDINE_ACQUISTO` | `acquisti.ordini` | `soggetto_ruolo_id` | `soggetto_ruolo_id` (il fornitore) |
| `DDT_ACQUISTO` | `acquisti.ddt` | `destinatario_…`, `mittente_…` | `mittente_soggetto_ruolo_id` (il fornitore) |
| `DISTINTA_INCASSO` | `pagamenti.vendite_contabili` | solo l'emittente | nessuna |
| `INVENTARIO`, `RETTIFICA`, `TRASFERIMENTO`, `EVENTO_ASSET`, `EMAIL` | | nessuna | nessuna |

⭐ La tabella copre **tutte** le sorgenti del catalogo, non solo quelle che oggi hanno un modello di stampa: una
sorgente può prendere un modello domani, e la sua controparte deve essere già scritta (regola zero). Il DDT di
acquisto mostra perché la colonna si dichiara e non si indovina: lì la controparte è il **mittente**.

⭐ **Perché ordine, bolla, reso e fattura della stessa vendita finiscono nello stesso storico** (verifica,
2026-12-19): non per caso, per contratto. Le FK composte `fk_ordini_ba_cliente`, `fk_ddt_ba_cliente`,
`fk_resi_ba_cliente` (`billing_account_id, <ruolo>, utility_id` → `billing_account(id, soggetto_ruolo_id,
utility_id)`) obbligano il ruolo del documento a essere il ruolo del conto, quando il conto c'è. Per questo «una
mail, una controparte» non rifiuta l'ordine allegato insieme alla sua fattura.
⚠️ `shop.ricevute` questa FK composta **non** ce l'ha: ruolo e conto di una ricevuta possono divergere. La
controparte è `soggetto_ruolo_id`, la parte diretta, come per l'ordine; il conto resta il canale dell'istanza (lotto C).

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

⚠️ **Corretto dalla verifica (2026-12-19).** La vista censisce `stato` ed `esito`, non `origine` né `evento_tipo`:
per quelle due il cancello tace. L'impatto vero è su due colonne già censite, le cui dichiarazioni diventano false
quando a scrivere sono i verbi:

| Colonna | Valori | Oggi | Dopo il lotto G |
| --- | --- | --- | --- |
| `email_outbox.stato` | `READY`, `SENT`, `SIMULATA`, `CANCELLED` | `DICHIARATO_APPLICAZIONE` | scritti dai verbi: la dichiarazione si toglie nello stesso giro |
| `documenti_generati_eventi.esito` | `KO` e `WARN` (D-17) | `KO` `ESENTE`, `WARN` `DICHIARATO_APPLICAZIONE` | scritti dal verbo dell'esito (D-12): si rilegge la dichiarazione |

### 2.6 La verifica critica (2026-12-19): ciò che il catalogo aggiunge

Letti su dbdev (struttura, corpi, policy) e sul codice BE in sola lettura. Ogni riga ha la sua conseguenza nel
lotto indicato; dove serve una scelta, rimanda a §3-bis.

| # | Fatto | Conseguenza |
| --- | --- | --- |
| V1 | Le tre policy della mail (`rls_email_outbox_ambito`, `rls_email_log_ambito`, `rls_email_allegato_ambito`) valgono per **tutti i comandi** (`*`, `USING` = `WITH CHECK`), e `zeroerp_app` ha `UPDATE`/`DELETE` sulle tre tabelle | Un ramo «vede tutte» messo in `fn_scope_email_ambito_perimetro` darebbe anche la **scrittura**: la bozza `OPERATORE` di un collega, i suoi allegati, l'esito del registro. Ogni allargamento della lettura va in una policy `FOR SELECT` sua; le scritture restano sull'ambito di oggi (lotto D, D-15a) |
| V2 | `fn_get_emittenti_scope_pk_ids`: super admin = `NULL` (l'universo) se non c'è un'azienda attiva (`app.current_emittente_id`); con l'azienda attiva lo scope si interseca con lei | È già il meccanismo della D-15: «scegliere un'azienda» = `app.current_emittente_id`. Per la mail il perimetro `NULL` deve diventare «nessuna», non «tutte» (lotto D) |
| V3 | `fn_chiudi_email_sistema` rifiuta di proposito ogni riga non `SISTEMA` (`E_EMAIL_LOG_NON_DI_SISTEMA`): [brief-db-email-perimetro-e-invio-di-sistema](../work-done/2026/brief-db-email-perimetro-e-invio-di-sistema.md) §4.1 (2026-09-06), «non è una porta di servizio», presidiato da `test-fn-email-sistema` | Allargarla (lotto G, prima stesura) **revoca** quella decisione: D-16 |
| V4 | `SIMULATA` vuol dire «non partita» ([brief-db-stato-email-console-non-e-inviata](../work-done/2026/brief-db-stato-email-console-non-e-inviata.md)); il BE stesso rifiuta di scrivere `SENT` sull'outbox quando il canale è la console | La D-12 «`OK` su `SENT`/`SIMULATA`» scriverebbe sul documento, in un registro immutabile, che è partita una mail mai spedita: D-17 |
| V5 | `send_pending_emails` riprende `PENDING` sempre e `FAILED`/`RETRY` finché `tentativi < max_tentativi`; dal drawer, un invio fallito riporta l'outbox a `DRAFT` (con `email_log_id` valorizzato) e un nuovo «invia» crea una **nuova** riga di registro | Un outbox ha N righe di registro; «fallito» non è terminale finché ci sono tentativi. «Uno per mail» della D-12 va detto sul modello: D-18 |
| V6 | Il guard degli allegati ammette lo spostamento di `email_log_id` «a ogni nuovo tentativo»: la riga di registro fallita **perde** i suoi allegati | Contro R-6 per le righe fallite: D-20 |
| V7 | `fk_email_log_outbox` è `ON DELETE SET NULL`; l'outbox si cancella in `DRAFT`, e una `DRAFT` può avere un log (V5) | La cancellazione fa un UPDATE di `email_log.email_outbox_id` a NULL, che il guard di R-6 («solo da NULL a un valore») rifiuta: D-19 |
| V8 | Le FK `auth_user_id` e `creato_da_user_id` del registro sono `ON UPDATE CASCADE` | Un cambio di id utente è un UPDATE del registro: il guard lo dichiara (ammesso solo su quelle due colonne, lotto E) |
| V9 | `vendite.ddt`, `vendite.resi`, `vendite.ordini` legano ruolo e conto con FK composte | §2.2: il reso è chiuso, lo storico di una vendita è uno |
| V10 | I limiti di numero e dimensione degli allegati sono nel BE (`EMAIL_ATTACHMENT_MAX_SIZE_MB`, `EMAIL_ATTACHMENT_MAX_COUNT`, settings); il verbo del lotto G crea gli allegati `DOCUMENTO` nel DB | Il verbo salterebbe i limiti che l'analisi §3.3 vuole anche per la stampa: D-26 |
| V11 | Il conferma del lotto G crea la riga di registro `PENDING` prima dello SMTP, e il job prende le `PENDING` sempre | Finestra di doppio invio fra l'invio sincrono e il job. Esiste già oggi (`send_raw` inserisce e poi spedisce, in autocommit): il giro non la peggiora, ma la porta nel DB. D-21 |
| V12 | `fn_get_stato_testata_documento` per `EMAIL` legge solo `stato` e `oggetto` | Il lettore di `destinatario` del §4 non ne dipende: chiuso |
| V13 | `test-grammatica-catalogo-sorgenti-entita-v1` controlla solo `target_table` (test 7); nessun pgTAP presidia `label_selector` | Il presidio «la colonna dichiarata esiste» nasce lì, per `label_selector` e per la colonna della controparte (lotto A) |
| V14 | Una mail `SISTEMA` ha `emittente_fiscale_id` NULL; `documenti_generati.emittente_fiscale_id` è NOT NULL | Un allegato `DOCUMENTO` su una mail `SISTEMA` va rifiutato esplicitamente (`IS DISTINCT FROM`), non lasciato al NULL (lotto E, T2) |

### 2.7 La seconda verifica critica (2026-12-20): ciò che il catalogo e il codice aggiungono

Letti su dbdev (policy, corpi, vincoli, viste) e sul codice BE in sola lettura, dopo le D-15 … D-27. Le righe V1 … V14
del §2.6 sono riconfermate. Dove il catalogo basta a decidere la correzione è scritta qui e vale sul testo dei lotti;
dove serve una scelta, rimanda a §3-ter.

| # | Fatto | Conseguenza |
| --- | --- | --- |
| W1 | Dal drawer un invio fallito scrive sul registro `FAILED` con `tentativi = 1` e `max_tentativi = 3` (default della colonna), e riporta la bozza a `DRAFT`. Quella riga è **in coda** (`config.vw_email_in_coda`: `FAILED` con tentativi residui e `prossimo_tentativo` NULL): il job la rispedisce al giro dopo, e `retry_log_entry` aggiorna solo il registro. La bozza resta `DRAFT` con una mail partita; se l'operatore preme di nuovo «invia» nasce una seconda riga e la mail parte due volte | Una mail ha **due** padroni del nuovo tentativo: il job (sulla riga di registro) e l'operatore (sulla bozza). Il lotto G lo conserva («di nuovo `DRAFT` sul fallimento, come fa oggi il BE») e contraddice la D-18 (fallita solo a tentativi esauriti). Tocca anche D-13 (la bozza si modifica mentre la riga vecchia è in coda) e D-19 (si annulla una bozza la cui riga il job spedirà): D-28 |
| W2 | La conferma (lotto G) è una chiamata di funzione: la transazione si chiude **prima** dello SMTP, che il BE tiene fuori da ogni transazione (`confirm_and_send`, fix #16). E la sede di «che cosa è in coda» è `config.vw_email_in_coda`, che prende le `PENDING` **sempre**, senza guardare `prossimo_tentativo`; la legge anche il presidio `dbops.vw_email_da_guardare` | D-21: `FOR UPDATE SKIP LOCKED` non è praticabile, il lucchetto non sopravvive alla conferma. Resta `prossimo_tentativo` nel futuro, e chiede di **cambiare la vista** (`PENDING` dovuta solo se `prossimo_tentativo` è NULL o passato), che il brief non nominava. Se il BE muore fra conferma e SMTP, alla scadenza il job la riprende: è anche il recupero delle `READY` rimaste a metà. Lotto G; T12 |
| W3 | `rls_email_allegato_ambito` vale per tutti i comandi e chiede solo che il padre **si veda** (`EXISTS` sul padre, sotto le policy di lettura del padre) | Con la policy `FOR SELECT` della D-15a chi ha `consulta_email_tutte` vede la bozza del collega, quindi **scrive** i suoi allegati (INSERT, UPDATE, DELETE finché è `DRAFT`). Il lotto D diceva «eredita la lettura e la scrittura dei padri»: eredita la sola lettura, per ogni comando. La policy degli allegati si divide: `FOR SELECT` con l'`EXISTS` di oggi; le scritture con un `EXISTS` che ricalcola sul padre il predicato **delle scritture** (`fn_scope_email_ambito_perimetro` sulle colonne del padre, senza il ramo dell'azione). T1 lo prova già |
| W4 | Il guard degli allegati rifiuta **ogni** INSERT che non sia su una bozza `DRAFT` (riga col solo `email_log_id`: `E_EMAIL_ALLEGATO_NON_BOZZA`; riga con la bozza `READY`: idem). Oggi alla storia di una mail non si aggiunge un allegato, e `zeroerp_app` ha `INSERT` sulla tabella | La copia della D-20 è un INSERT di una riga legata al registro, a bozza `READY`: il guard va aperto, ed è una garanzia ritirata che il §4 non censiva. Va detto **quando** l'INSERT è ammesso, o chi scrive sotto RLS aggiunge allegati a una mail spedita: D-29 |
| W5 | `fn_check_azione_processo` applica il **tetto d'area**: l'area dell'azione deve arrivare al suo `livello_minimo_area` (`fn_area_consente_azione`). Tutte le 44 azioni del catalogo lo hanno a `TUTTO` | La D-23 (area `config`) è a metà: con `TUTTO`, `invia_email` passa solo a chi ha l'area `config` per intero, cioè a chi amministra, ed è la porta chiusa che l'analisi §1.2 punto 5 vuole aprire. Serve il livello minimo delle due azioni: D-30 |
| W6 | `config.user_emittenti_fiscali` ha `UNIQUE (auth_user_id)`: un operatore ha **una** azienda. Il BE dà la scelta al solo super admin (`puo_scegliere`), e la scelta è il claim del token, che l'autenticazione scrive in `app.current_emittente_id` per tutta la sessione | L'«operatore multi-azienda» della D-15c e del lotto D il modello non lo ammette: il perimetro è NULL (super admin senza scelta), una azienda, o vuoto. Il ramo «più aziende senza scelta» resta scritto fail-closed ma non ha un test (T1-bis: il caso non si costruisce) né una richiesta al BE. La D-15c si riduce a: sceglie solo il super admin |
| W7 | Col perimetro NULL che vale «nessuna», il super admin in modalità globale non passa nemmeno il `WITH CHECK`: la bozza dal documento (che lui vede, la D-15 tocca solo la mail) finisce in un rifiuto di RLS senza codice. Il §7 fa «impostare al BE l'azienda del documento» per lo storico: non è il meccanismo che c'è (claim → GUC all'autenticazione), è un `set_config` per richiesta, con le trappole note (`_cursore_scope_di_diritto`) | Va deciso che cosa fa il super admin senza azienda scelta davanti a un documento: D-31. In ogni caso il motivo entra nella capability del lotto G, non resta un 42501 |
| W8 | Le colonne di ruolo di `vendite.ordini`, `vendite.ddt`, `vendite.resi` stanno in **due** FK: quella semplice verso `soggetti_ruoli` e quella composta verso `billing_account` (§2.2). E per queste sorgenti (e per `shop.ricevute`) la colonna dichiarata è il ruolo | D-11 corretta: (1) il tipo della colonna si legge dalla FK **a una colonna sola** (`cardinality(conkey) = 1`), o la risposta è ambigua; (2) la «coppia» non esce dalla sola colonna dichiarata: quando è un ruolo, il conto si prende da `billing_account_id` **per presenza** nella tabella (FK semplice verso `billing_account`), NULL dove è nullable e vuoto (bolla, reso). Senza, l'istanza dei contatti si perde proprio su ordine, bolla, reso e ricevuta. Lotto A (presidio), lotto C, T5 |
| W9 | `vendite.ddt.vettore_soggetto_ruolo_id` ha la FK verso `anagrafiche.vettori(soggetto_ruolo_id)`, non verso `soggetti_ruoli` | Il presidio del lotto A («FK verso `soggetti_ruoli` o `billing_account`») rifiuterebbe il vettore, l'esempio della D-25. Per le «altre parti» il presidio ammette anche la FK verso una colonna che a sua volta è FK di `soggetti_ruoli.id` (la specializzazione del ruolo); il valore resta un id di ruolo |
| W10 | La bozza nasce con `oggetto` e `corpo_html` NOT NULL, già resi. Oggi li rende Python (`resolve_and_render`: `render_template` per `{{…}}`, `render_html` che rende testo ogni valore). `fn_email_bozza_da_documento(p_documento_generato_id, p_ambito)` non riceve testi | Non è scritto chi rende il template `INVIO_DOCUMENTO`. Reso nel DB è un secondo motore accanto a quello Python (la stessa regola, compresa la protezione dell'HTML, in due livelli): D-32 |
| W11 | L'esito lo scrive anche il job, con l'utente tecnico dell'azienda (`giro_per_azienda`: identità e azienda attiva). Un utente tecnico non ha azioni di processo se nessuno gliele dà | «Tutti con `fn_guard_azione(…, 'invia_email')`» non vale per `fn_email_chiudi_esito`: la sua porta è l'azione **oppure** l'identità viva del processo (`script.fn_scope_identita_processo(…, 'send_pending_emails')`, la stessa sede della policy). Chiudere un esito non è spedire. T8 lo prova dai due chiamanti |
| W12 | `config.formati_file` ha sette formati (pdf, gif, jpg, png, svg, webp, css). `ALLOWED_MIME_TYPES` ne ha dieci, e sei non sono nel vocabolario: docx, xlsx, xls, doc, txt, csv. `email_allegato.mime_type` è `varchar(100)` e `nome_file` `varchar(255)`; sul file della stampa sono `varchar(120)` e `text` | Lotto A: le sei righe nuove entrano prima in `config.formati_file` (seed di catalogo), poi l'abbinamento. Lotto B: le due colonne di `email_allegato` si allineano a quelle del file della stampa, o il verbo che allega dà 22001 su un nome lungo |
| W13 | `config.email_template` è già sotto `script.trgfn_seed_primo_impianto('COLONNA', chiave, colonne dell'utente)`: oggetto, corpo e `attivo` sono dell'utente dal primo tocco, per ogni template | La D-24 è già la regola della tabella: nessun meccanismo nuovo. Manca invece nel lotto B: `sorgente_tipo_id` entra nell'elenco delle colonne **chiave** di quel trigger (DROP e CREATE del trigger) oltre che in `uq_email_template_codice_uo_tp_lingua` |
| W14 | La sede dei parametri c'è: `config.parameters` con gli override, e i gemelli `documenti_allegato_upload_max_mb`, `documenti_pdf_generato_max_mb` | D-26: due parametri lì, sullo stesso modello di nome e di tipo (`INTERO_POSITIVO`); `ammette_override` si decide scrivendo |
| W15 | Il BE non cancella mai una riga di `email_outbox` (nessun `DELETE` nel repository né altrove): annulla. Il guard di cancellazione è il BB condiviso `vendite.trgfn_doc_guard_delete_solo_bozza` | §4, riga della D-19: chiusa per il BE. Il «suo codice» è un ramo nel BB condiviso, come quello dei contratti successivi: non `E_DELETE_DOC_CON_RIGHE`, che direbbe una cosa falsa |
| W16 | Le policy permissive dello stesso comando si sommano | Lotto D: non serve dividere la policy `*` in tre. Resta com'è (lettura e scrittura sull'ambito), e si **aggiunge** la sola `FOR SELECT` dell'azione. Dividerla senza lasciare una `FOR SELECT` con la regola d'ambito toglierebbe la lettura a tutti gli altri |
| W17 | «Tentativi esauriti» lo dicono la vista della coda (`tentativi < max_tentativi`), il guard del registro (lotto E) e il verbo dell'esito (D-18) | Tre sedi dello stesso significato: un predicato solo in `script`, usato dai tre (regola del 2). Dice anche di `RETRY` a tentativi finiti, che il lotto E non nominava: è terminale come `FAILED` |
| W18 | Chi scrive fuori dall'outbox (approvazioni prezzo, digest dei presidi, inviti, reset, iscrizione) scrive solo `SISTEMA` | La D-15 non li tocca: l'elenco «non chiuso» del §7 è chiuso per l'outbox, lo scrive solo `email_outbox_service` |

---

## 3. Le decisioni nuove (Tid) — accolte come proposte il 2026-12-19

| # | Domanda | Decisione (la proposta, accolta) | Alternativa scartata |
| --- | --- | --- | --- |
| D-11 | Dove sta «la controparte di un documento», ora che `fn_resolve_controparte_sr_id` non c'è (§2.1) | **(a)** Una colonna nel catalogo `config.sorgenti`, accanto a `label_selector`: il nome della colonna della tabella del tipo che porta la controparte (un `*soggetto_ruolo_id` o `billing_account_id`), NULL se la sorgente non ne ha. La legge un BB nuovo, `script.fn_get_sorgente_controparte_sr_id(tipo, id, uid)`, gemello di `fn_get_sorgente_emittente_sr_id`: stessa forma, stesso fail-closed su catalogo incoerente; il conto si traduce nel suo ruolo. I valori sono quelli della §2.2. ⚠️ **Corretto dalla verifica (2026-12-19):** il BB risponde la **coppia** controparte e conto (`soggetto_ruolo_id`, `billing_account_id`, il secondo NULL se la sorgente non ha conto): la cascata di `fn_get_contatti` vuole l'istanza, che sta sul conto (`billing_account.istanza_utility_id`, NOT NULL), e col solo ruolo andrebbe persa (analisi §3.4). Il tipo della colonna dichiarata (ruolo o conto) si legge dalla FK della colonna (`pg_constraint.confrelid`), non dal suffisso del nome. Gli **altri** ruoli del documento (vettore, agente) non sono la controparte: D-25 | (b) Estendere `fn_resolve_controparte_ba_id`: risponde col conto, serve le policy del cliente, e il fornitore non ha conto. (c) Un `CASE` sul `codice_interno` dentro la funzione: un'altra lista da tenere allineata al catalogo, e §6d |
| D-12 | Quando nasce l'evento `INVIATO_EMAIL` sul documento | **All'esito**, non alla conferma: lo scrive il verbo che chiude l'esito, con `esito` `OK` su `SENT`/`SIMULATA` e `KO` sul fallimento definitivo, e `detail` col riferimento al registro. Uno per mail, non uno per tentativo. ⚠️ Corregge l'analisi §3.3 («all'invio confermato»): alla conferma la mail non è ancora partita, e il registro degli eventi è immutabile, quindi un evento scritto lì e poi fallito resterebbe falso. ⚠️ **Riaperta in due punti dalla verifica (2026-12-19, §2.6 V4, V5):** l'esito su `SIMULATA` (D-17) e che cosa vuol dire «fallimento definitivo» e «uno per mail» (D-18). Il momento (all'esito) resta | All'invio confermato, come nell'analisi |
| D-13 | La bozza dal documento quando la controparte non ha un contatto email: `destinatario` è `NOT NULL` | **`destinatario` nullable finché la mail è `DRAFT`**, con un `CHECK` che lo chiede in ogni altro stato: la bozza nasce, e l'operatore scrive l'indirizzo. È una garanzia ritirata (§4). ⚠️ **Corretto dalla verifica (2026-12-19):** «ogni altro stato» comprende `CANCELLED`, e una bozza nata senza indirizzo non si potrebbe più annullare. Il `CHECK` lo chiede in `READY`, `SENT`, `SIMULATA`: `stato IN ('DRAFT','CANCELLED') OR num_nonnulls(destinatario) = 1`, più il rifiuto della stringa vuota. `email_log.destinatario` resta NOT NULL: la conferma lo esige | Rifiutare la bozza: l'operatore non potrebbe scrivere a mano l'indirizzo che D-6 ammette |
| D-14 | Dove stanno i formati ammessi per gli allegati email (D-9) | Una tabella di abbinamento **`config.email_formati_ammessi`** (`formato_file_id`), sul modello di `tipi_file_documento_formati`, letta da un guard su `email_allegato` per ogni origine; `ALLOWED_MIME_TYPES` del BE si ritira | Una colonna booleana su `config.formati_file`: mescola in un vocabolario comune l'uso di un dominio solo |

---

## 3-bis. Le decisioni della verifica — accolte come proposte il 2026-12-20

### D-15 — Nessuno vede tutte le mail: si lavora dentro un'azienda scelta

**La regola (Tid, principio il 2026-12-19, punti a, b, c il 2026-12-20):** nessuno vede le mail di tutte le aziende insieme, nemmeno il
super admin. Chi apre la gestione delle mail sceglie un'azienda, e vede le mail di quella.

È un **cambio di modello**, e lo si dichiara: restringe, per la sola mail, la decisione del 2026-08-17 per cui il
super admin è «l'unico attore legittimamente multi-emittente» (`fn_get_emittenti_scope_pk_ids`, perimetro `NULL` =
tutto). Il meccanismo per «scegliere un'azienda» c'è già: `app.current_emittente_id` (§2.6 V2). Per la mail, un
perimetro `NULL` (super admin senza azienda scelta) diventa «nessuna mail», non «tutte». I processi (il job di
invio) non sono persone e restano come oggi.

Tre punti, decisi come proposte (2026-12-20):

| # | Domanda | Decisione (la proposta, accolta) | Alternativa scartata |
| --- | --- | --- | --- |
| D-15a | Dentro l'azienda scelta, qualcuno vede le mail **personali** (`OPERATORE`) dei colleghi? | **Sì, chi ha `consulta_email_tutte`** (la D-3 resta, ma dentro una sola azienda). Il super admin tiene il ramo di oggi (vede le `OPERATORE` perché è super admin), ristretto all'azienda scelta come tutto il resto: la D-15 toglie la vista su più aziende, non il ruolo; il ramo nuovo per chi ha l'azione è **sola lettura**: policy `FOR SELECT` separata (§2.6 V1) | Nessuno: la mail personale la vede solo l'autore. La D-3 cade, l'azione `consulta_email_tutte` non nasce, e il super admin perde la vista di oggi |
| D-15b | Le mail **di sistema** (reset password, inviti, avvisi) non hanno azienda: chi le vede? | Il super admin, in una vista «mail di sistema» a parte, senza scegliere un'azienda: è il solo caso in cui l'azienda non c'è da scegliere | Nessuno dall'interfaccia: restano al solo job e al registro tecnico |
| D-15c | Chi lavora per **una sola** azienda deve sceglierla comunque? | **No**: la scelta serve solo quando il perimetro ha più aziende (super admin, operatore multi-azienda); con un'azienda sola è già quella | Sempre, per tutti: più uniforme, un passaggio in più per l'operatore |

Lo storico nel documento e nella scheda del cliente lavora già dentro un'azienda (quella del documento): il BE la
imposta da lì (§7).

### Le altre scelte

| # | Domanda, in breve | Decisione (la proposta, accolta) | Alternativa scartata |
| --- | --- | --- | --- |
| D-16 | Chi scrive l'esito («partita», «fallita») delle mail delle aziende? Oggi la funzione dell'esito è **solo** per le mail di sistema, per una decisione del 2026-09-06 (§2.6 V3) | **Una funzione nuova** per le mail delle aziende, che rispetta chi può vedere cosa; la parte che scrive l'esito si mette in comune con quella di sistema. La decisione del 2026-09-06 resta | Allargare quella di sistema a tutte le mail (prima stesura del brief): revoca la decisione del 2026-09-06 |
| D-17 | Una mail **simulata** (ambiente di prova, non partita davvero): cosa scriviamo sul documento? | **Un evento `WARN`** con «simulata» nel dettaglio: resta la traccia, senza dire che è partita | Nessun evento |
| D-18 | Quando una mail è «fallita **definitivamente**»? Oggi il job ritenta da solo, e dal drawer l'operatore può riprovare | Quando il job ha finito i tentativi (`FAILED` con `tentativi >= max_tentativi`). Un evento per ogni esito finale: se dopo un fallimento definitivo l'operatore riprova e va bene, sul documento restano tutti e due (`KO`, poi `OK`) | Un evento a ogni tentativo |
| D-19 | Una bozza che ha già un invio fallito si può **cancellare**? (§2.6 V7) | **No**, si annulla (`CANCELLED`): ha già una storia nel registro. La FK diventa `RESTRICT` | Sì: il guard del registro ammette che il legame con la bozza si svuoti |
| D-20 | Gli allegati di un **tentativo fallito**: restano a quel tentativo? (§2.6 V6) | **Sì**: ogni riga del registro tiene i suoi allegati (al nuovo invio si copiano, non si spostano). Il file caricato a mano si cancella solo quando nessuna riga lo cita più | Solo l'ultimo tentativo ha gli allegati (come oggi) |
| D-21 | Il **doppio invio**: fra l'invio dal drawer e il job c'è un istante in cui tutti e due possono prendere la stessa mail (c'è già oggi, §2.6 V11) | **Chiuderlo in questo giro**: il job prende una mail `PENDING` solo se nessuno la sta spedendo (riga bloccata con `SKIP LOCKED`, o `prossimo_tentativo` impostato nel futuro dalla conferma) | Lasciarlo com'è, scritto come debito |
| D-22 | Il testo per tipo di documento e quello del reparto: **chi vince** se ci sono tutti e due? | Vince il **tipo di documento** (il testo parla del documento); il reparto viene dopo | Vince il reparto |
| D-23 | Le due azioni nuove (`invia_email`, `consulta_email_tutte`) in quale **area** di permessi? | **`config`**, come proposto nell'analisi: valgono anche per le mail che non partono da un documento (le pratiche) | `documenti` |
| D-24 | Il testo `INVIO_DOCUMENTO` è un dato **che l'utente cambia** o un dato di sistema? | **Lo cambia l'utente** (primo impianto): un aggiornamento non lo sovrascrive | Dato di sistema, riscritto a ogni aggiornamento |
| D-25 | Nella bozza si propongono anche i contatti degli **altri** del documento (il vettore della bolla, l'agente dell'ordine), come vuole l'analisi §3.4? | **Sì**, dichiarandoli nel catalogo delle sorgenti accanto alla controparte (una lista di colonne «altre parti»), non con un elenco scritto nella funzione | No: si propone solo la controparte, gli altri si scrivono a mano |
| D-26 | I **limiti** degli allegati (quanti, quanto grandi) oggi stanno nelle impostazioni del BE, e il verbo che allega la stampa li salterebbe (§2.6 V10) | **Portarli nel DB** (un parametro di configurazione), letti dal verbo e dal BE | Restano nel BE, che li ricontrolla dopo il verbo |
| D-27 | Il commento sbagliato **dentro** `fn_get_sorgente_emittente_sr_id` (lotto H): ricreare la funzione per correggerlo? | **Sì**, nello stesso giro: stessa firma, si cambia solo il commento | No: si corregge solo il COMMENT esterno |

---

## 3-ter. Le scelte della seconda verifica — accolte come proposte il 2026-12-20

Cinque, tutte dal §2.7. Tid le ha accolte tutte nella colonna «Decisione» (2026-12-20). Nessuna riapre una decisione presa: la D-28 completa la D-18, la D-29 la D-20, la D-30 la
D-23, la D-31 la D-15, la D-32 il lotto G.

| # | Domanda, in breve | Decisione (la proposta, accolta) | Alternativa scartata |
| --- | --- | --- | --- |
| D-28 | Una mail spedita dal drawer fallisce: **chi riprova**? Oggi tutti e due, il job da solo e l'operatore dalla bozza, e la mail può partire due volte (§2.7 W1) | **Il job.** La bozza resta `READY` («in invio») finché il job non ha un esito finale; torna `DRAFT` solo a tentativi esauriti, e allora riprova l'operatore. È ciò che la D-18 già dice («fallita quando il job ha finito i tentativi»). Sul caso di partenza: primo invio fallito, la bozza non torna modificabile, il job la rispedisce, l'esito chiude bozza e registro insieme; nessun secondo «invia» possibile nel mezzo | **L'operatore.** Il fallimento dal drawer chiude la riga di registro (fuori dalla coda), la bozza torna `DRAFT` subito. Il job non ritenta mai una mail nata da una bozza, e la D-18 va riscritta: per queste mail «definitivo» è il primo fallimento |
| D-29 | Con la D-20 gli allegati si **copiano** sulla riga di registro: è un INSERT nella storia di una mail, che oggi il guard vieta sempre (§2.7 W4). Quando è ammesso? | Solo su una riga di registro **mai tentata** (`PENDING`, `tentativi = 0`) e legata a una bozza `READY`: l'istante della conferma. Dopo il primo tentativo la storia è chiusa come oggi. Entra nel §4 come garanzia ritirata | Solo dal verbo, con una porta dichiarata (verbo `SECURITY DEFINER` e GUC di porta): più stretto, ma la conferma non gira più sotto la RLS di chi chiama |
| D-30 | Le due azioni stanno in `config` (D-23), e ogni azione ha un **livello minimo d'area**: oggi tutte chiedono l'area per intero (§2.7 W5). Con quel minimo spedisce solo chi amministra | `invia_email` col minimo più largo (l'azione decide da sola, l'area non fa da tetto); `consulta_email_tutte` col minimo di oggi (`TUTTO`): vedere la posta dei colleghi resta di chi amministra l'area. Al lotto 0 si prova l'operatore **senza** riga per l'area `config` | Spostare `invia_email` in un'area che l'operatore ha già (`documenti`), col minimo di oggi: riapre la D-23, e le mail da pratica starebbero sotto `documenti` |
| D-31 | Il super admin **senza azienda scelta** apre un documento (lo vede) e vuole la mail o il suo storico (§2.7 W7) | **Niente mail finché non sceglie**, in lettura e in scrittura: lo storico dice «scegli un'azienda», «Invia per email» è spento col motivo dalla capability. Una regola sola, quella della D-15, e nessun secondo modo di impostare l'azienda | Il BE restringe all'azienda del documento per quella richiesta (il §7 di oggi, solo per lo storico): comodo, ma «un'azienda scelta» diventa «scelta dal programma», e va esteso alla scrittura |
| D-32 | Chi **rende** il testo `INVIO_DOCUMENTO` (variabili, protezione dell'HTML)? Oggi rende Python; il verbo della bozza non riceve testi (§2.7 W10) | **Il BE**, col motore che ha: chiede il template al DB (lotto F), lo rende, e passa oggetto e corpo al verbo, che fa tutto il resto (azienda, controparte, ambito, allegati, destinatario). Un motore solo | Il verbo rende nel DB: una chiamata sola, ma un secondo motore da tenere uguale al primo |

---

## 4. Garanzie ritirate (censimento lato DB, 2026-12-19)

Il censimento DB va riconfermato al lotto 0 con `pg_depend`, `prosrc` e i pgTAP. Quello applicativo è la
richiesta del §7.

| Oggetto | Proprietà che i lettori davano per scontata | Lettori DB | Esito |
| --- | --- | --- | --- |
| `email_allegato.file_path NOT NULL` | «ogni allegato ha un file sul disco delle mail» | `trgfn_email_allegato_guard_solo_bozza` (confronta la riga intera in `to_jsonb`, non legge `file_path`); `test-email-guard-solo-bozza` | non ne dipende: il guard confronta le righe, non il file |
| `chk_email_allegato_origine` | «l'origine è `UPLOAD` o `TEMPLATE`» | nessuna funzione DB legge `origine` | non ne dipende |
| `fn_scope_email_ambito_perimetro` | «una mail `OPERATORE` la vede solo l'autore o il super admin» | le due policy; `fn_scope_email_ambito`; `dbops.vw_email_da_guardare`; i pgTAP `rls/test-rls-email-*` | le policy e la composizione si adeguano nel lotto D; la vista del presidio legge come chi la apre: da rileggere al lotto 0 |
| `email_outbox.destinatario NOT NULL` (D-13) | «ogni bozza ha un destinatario» | `fn_get_stato_testata_documento` (legge l'outbox come sorgente `EMAIL`) | ✅ non ne dipende: per `EMAIL` legge solo `stato` e `oggetto` (verifica, 2026-12-19, §2.6 V12) |
| `fn_get_emittenti_scope_pk_ids` = `NULL` → «tutte le mail» (D-15) | «il super admin vede la posta di tutte le aziende» | le due policy della mail, `fn_scope_email_ambito`, `dbops.vw_email_da_guardare` | le policy e la composizione si adeguano nel lotto D; la vista del presidio va riletta al lotto 0 (chi la apre senza azienda scelta non vede più niente) |
| `fk_email_log_outbox ON DELETE SET NULL` (D-19) | «una bozza si cancella anche se ha un tentativo nel registro» | il guard di cancellazione della bozza (`vendite.trgfn_doc_guard_delete_solo_bozza`), il BE | ✅ il BE non cancella mai una bozza, la annulla (seconda verifica, 2026-12-20, §2.7 W15); il guard prende un ramo suo nel lotto B |
| `trgfn_email_allegato_guard_solo_bozza`: nessun INSERT fuori da una bozza `DRAFT` (D-20, D-29) | «alla storia di una mail spedita non si aggiunge un allegato» | il BE (`copy_allegati_to_log`, che oggi sposta e non inserisce), `test-email-guard-solo-bozza` | ⚠️ aggiunta dalla seconda verifica (§2.7 W4): si ritira per la sola copia alla conferma, nei limiti della D-29; il test si adegua nel lotto E |
| `config.vw_email_in_coda`: «una `PENDING` è sempre in coda» (D-21) | «il job prende ogni `PENDING` al primo giro» | `send_pending_emails` (legge la vista, senza `WHERE` sua), `dbops.vw_email_da_guardare`, `test-vw-email-da-guardare` | ⚠️ aggiunta dalla seconda verifica (§2.7 W2): il job non ne dipende, legge ciò che la vista dà; il presidio conta da `data_insert` e resta giusto finché il termine dato dalla conferma sta sotto la sua ora |

---

## 5. Il giro

Ogni lotto: pgTAP rosso, changeSet, prova con `scripts/prova_changeset.py … --pgtap`, sullo scratch. I numeri dei
changeSet si prendono con `scripts/prossimo_changeset.py` al momento di salvare.

⚠️ **La seconda verifica (2026-12-20, §2.7) corregge il testo dei lotti qui sotto, e dove dicono cose diverse vale
lei.** Lotto A: W8, W9, W12 (e W5 con la D-30). Lotto B: W12, W13. Lotto C: W8. Lotto D: W3, W6, W16 (e W7 con la
D-31). Lotto E: W4 con la D-29, W15, W17. Lotto G: W1 con la D-28, W2, W10 con la D-32, W11, W14. Lotto H: le
sezioni in più di `gestione-mail` (testata, «Guide verificate»).

### Lotto A — Cataloghi e vocabolari (`80_data` dai CSV, `00_schema` per i `CHECK`)

* `config.azioni_processo`: `invia_email`, `consulta_email_tutte`, area `config`, non pericolose (analisi §4.2,
  §4.3). L'area è `config` (D-23); `consulta_email_tutte` nasce, dentro l'azienda scelta (D-15a).
* `config.sorgenti`: la colonna della controparte e i valori della §2.2 (D-11); la lista delle colonne «altre parti»
  (vettore, agente: D-25), con lo stesso presidio. Serve un presidio che la colonna
  dichiarata esista nella tabella del tipo, e sia una FK verso `soggetti_ruoli` o `billing_account`.
  `test-grammatica-catalogo-sorgenti-entita-v1` oggi controlla solo `target_table` (§2.6 V13): il presidio nasce lì,
  per la colonna della controparte e per `label_selector`, e per la lista delle «altre parti» (D-25).
  ⭐ La controparte di `RESO_VENDITA` è `destinatario_soggetto_ruolo_id` (§2.2, chiusa dalla verifica).
* `chk_email_allegato_origine` con `DOCUMENTO`; `chk_documenti_generati_eventi_evento_tipo` con `INVIATO_EMAIL`.
* `config.email_formati_ammessi` e il suo seed dai formati di `ALLOWED_MIME_TYPES` di oggi (D-14): seed di
  catalogo (§11.7).
* Il template `INVIO_DOCUMENTO` in `config.email_template`. Seed di **primo impianto** (§11.7, D-24): il testo
  lo cambia l'utente, un aggiornamento non lo sovrascrive.
* Il parametro dei limiti degli allegati (numero, dimensione), dal BE al DB (D-26).

### Lotto B — Le colonne (`00_schema`)

* `email_outbox.soggetto_ruolo_id`, `email_log.soggetto_ruolo_id`: FK `anagrafiche.soggetti_ruoli`, nullable.
  Indice `email_log (soggetto_ruolo_id, inviato_at DESC)` per lo storico, provato con EXPLAIN **come
  applicazione** (§13.1), con la policy accesa.
* `email_allegato`: `documento_generato_file_id` (FK `documenti.documenti_generati_file`, `ON DELETE RESTRICT`),
  `file_path` nullable, un `CHECK` di forma (`num_nonnulls(file_path, documento_generato_file_id) = 1`) e uno di
  coerenza con l'origine (`DOCUMENTO` ⇔ il file della stampa). Indice sulla FK.
* `email_template.sorgente_tipo_id` (FK `config.sorgenti`, nullable), e l'unicità della risoluzione allargata
  alla dimensione nuova.
* `email_outbox.destinatario` nullable, col suo `CHECK` (D-13, corretta: richiesto in `READY`, `SENT`, `SIMULATA`;
  libero in `DRAFT` e `CANCELLED`).
* D-19: `fk_email_log_outbox` da `ON DELETE SET NULL` a `RESTRICT`, e il guard di cancellazione della bozza
  rifiuta la `DRAFT` che ha già un tentativo, col suo codice.

### Lotto C — La controparte del documento (`20_code`)

* `script.fn_get_sorgente_controparte_sr_id(p_sorgente_tipo_id, p_sorgente_id, p_sorgente_uid)` (D-11):
  `SECURITY DEFINER`, `search_path` bloccato, `STABLE`; solleva su catalogo incoerente come la gemella, risponde
  NULL solo per «questa sorgente non ha controparte». Pagina `manual/`.
  ⚠️ Corretto dalla verifica: `RETURNS TABLE (soggetto_ruolo_id, billing_account_id)`, il conto per l'istanza dei
  contatti (D-11). Riusa i BB della gemella, `config.fn_sorgente_livelli` e `script.fn_sorgente_documento`: niente
  seconda risoluzione del documento. Il tipo della colonna (ruolo o conto) dalla sua FK, non dal nome.

### Lotto D — Chi vede le mail: un'azienda scelta (`20_code`)

⚠️ **Riscritto dalla verifica (2026-12-19) e dalla D-15.** La prima stesura metteva `p_vede_tutte` dentro
`fn_scope_email_ambito_perimetro`, che le policy usano per **tutti** i comandi: chi «vede tutte» avrebbe anche
scritto su tutte (§2.6 V1). E la D-15 toglie a chiunque la vista su più aziende insieme.

* **L'azienda scelta (D-15).** Per `REPARTO` e `OPERATORE` il perimetro della mail è **una sola azienda**: un
  perimetro `NULL` (super admin senza `app.current_emittente_id`) vale «nessuna», e un perimetro di più aziende senza
  azienda scelta vale «nessuna» anch'esso; un perimetro di una sola azienda è già la scelta (D-15c). La regola sta in `fn_scope_email_ambito_perimetro`, non in
  `fn_get_emittenti_scope_pk_ids`, che resta com'è per il resto del sistema. Il processo d'invio resta fuori
  dall'obbligo (`p_processo`).
* **`SISTEMA`** (D-15b): il super admin, senza azienda scelta, come oggi; la gestione la mostra in una vista a parte.
* **Le scritture restano sull'ambito di oggi**: la policy `*` attuale diventa la policy delle scritture
  (`INSERT`, `UPDATE`, `DELETE`), invariata salvo l'azienda scelta. Il ramo del super admin resta (D-15a), dentro
  l'azienda scelta.
* **D-15a:** una policy `FOR SELECT` in più, permissiva, che ammette `REPARTO` e `OPERATORE` a chi
  ha `consulta_email_tutte`, **sempre dentro l'azienda scelta**. L'azione si calcola una volta per istruzione, in
  sottoquery, come le altre risposte: `(SELECT script.fn_check_azione_processo(<utente di sessione>,
  'consulta_email_tutte'))`. La regola resta in una sede: un secondo predicato puro accanto a `_perimetro`, o un
  argomento in più che le policy di scrittura passano `false`. Cambio di firma: DROP e CREATE (§5f), con le
  dipendenze. EXPLAIN come applicazione.
* `rls_email_allegato_ambito` legge i padri con `EXISTS`: eredita la lettura e la scrittura dei padri. Va provato
  che chi ha solo la lettura allargata **non** tocchi gli allegati di un collega.
* `fn_scope_email_ambito` lo compone come compone le altre.

### Lotto E — I guard (`20_code`, linee-guida-trigger)

* Su `email_allegato`, per l'origine `DOCUMENTO`: il documento è della stessa azienda della mail (R-1); la
  controparte del documento (lotto C) è quella della mail, o il documento non ne ha (D-6, «una mail, una
  controparte»). Nei due sensi: un UPDATE di `emittente_fiscale_id` o `soggetto_ruolo_id` sull'outbox con allegati
  `DOCUMENTO` incoerenti è rifiutato. ⚠️ Una mail `SISTEMA` (emittente NULL) non porta allegati `DOCUMENTO`: il
  confronto si scrive con `IS DISTINCT FROM`, e il caso ha il suo test (§2.6 V14, T2).
* Il formato ammesso (D-14), per ogni origine.
* **Il registro immutabile (R-6)**: su `email_log` un `BEFORE UPDATE` che ammette solo le colonne dell'esito
  (`stato`, `errore`, `tentativi`, `prossimo_tentativo`, `inviato_at`, `email_account_id`) e `email_outbox_id` da
  NULL a un valore; un `BEFORE DELETE` che rifiuta sempre. I codici d'errore nuovi nel catalogo, con la policy.
  ⚠️ **Corretto dalla verifica (2026-12-19):**
  * le colonne dell'esito **non** sono libere: una riga in stato terminale (`SENT`, `SIMULATA`, e `FAILED` a
    tentativi esauriti, D-18) non cambia più esito. Le transizioni ammesse si scrivono nel guard
    (`PENDING`/`RETRY`/`FAILED` non esaurito → qualunque esito; terminale → nessuno);
  * il confronto «tutto il resto è uguale» riusa `script.fn_colonne_fuori_confronto(TG_RELID)`, il BB del guard
    degli allegati, per `tx_id` e le colonne tecniche: niente seconda lista;
  * `auth_user_id` e `creato_da_user_id` cambiano solo per la `ON UPDATE CASCADE` delle loro FK (§2.6 V8): il
    guard lo ammette su quelle due colonne, e lo dice nel commento;
  * `email_outbox_id` da un valore a NULL: lo produce la `ON DELETE SET NULL` della FK (§2.6 V7). Con la D-19
    la FK diventa `RESTRICT` e il caso sparisce: il guard non lo ammette.
  * Con la D-20 anche il guard degli allegati cambia: l'aggancio di un allegato **già** legato a un'altra
    riga di registro non si sposta, si copia (riga nuova); lo spostamento oggi ammesso «a ogni nuovo tentativo» si
    ritira.
  ⚠️ Il percorso di oggi del BE (`update_log_stato`, `update_log_outbox_link`) resta ammesso: il guard non rompe il
  BE prima che arrivino i verbi.

### Lotto F — Il template per sorgente (`20_code`)

* `fn_resolve_email_template` con `p_sorgente_tipo_id` **in coda, `DEFAULT NULL`**: la chiamata di oggi del BE a
  quattro argomenti resta valida. La sorgente entra nell'ordine degli override accanto a reparto e tipo
  prestazione (D-10); la precedenza fra le dimensioni si scrive nel corpo e nel COMMENT. La precedenza è una
  scelta di modello: la sorgente prima del reparto (D-22).

### Lotto G — I verbi e la capability (`20_code`)

Tutti con `script.fn_guard_azione(<utente>, 'invia_email')` in prima riga (R-5), sotto RLS di chi chiama.

* `config.fn_email_bozza_crea(…)`: l'unico INSERT dell'outbox (regola del 2). La usa il BE per le bozze da
  pratica e da template, e la compone il verbo seguente.
* `config.fn_email_bozza_da_documento(p_documento_generato_id, p_ambito)`: azienda e controparte dal documento,
  ambito `REPARTO` o `OPERATORE` (senza reparto: `OPERATORE`, analisi §4.1), account e template risolti, il
  destinatario predefinito, gli allegati `DOCUMENTO` del file principale e degli allegati della stampa. Rifiuta il
  documento senza file principale (D-8). ⚠️ I limiti di numero e dimensione valgono anche qui (analisi §3.3): con
  la D-26 li legge dal DB; altrimenti il BE li ricontrolla e annulla la bozza.
* `config.fn_email_destinatari_proposti(p_documento_generato_id)`: lettura; i contatti email della controparte,
  dalla cascata di `fn_get_contatti` con l'istanza del conto (lotto C), col predefinito marcato; niente PEC (D-7).
  Quelli degli altri ruoli del documento (vettore, agente) per la D-25, letti dal catalogo, mai da un elenco
  scritto nella funzione.
* `config.fn_email_bozza_modifica(…)`, `config.fn_email_bozza_allega_documento(…)`,
  `config.fn_email_bozza_allega_file(…)` (la riga dell'upload: il file lo scrive il BE),
  `config.fn_email_bozza_togli_allegato(…)`, `config.fn_email_bozza_annulla(…)`: solo in `DRAFT`.
* `config.fn_email_bozza_conferma(…)`: `READY`, la riga di registro con la controparte, l'aggancio degli allegati
  (copiati, con la D-20) e il legame outbox ↔ log nella stessa transazione. ⚠️ La riga nasce `PENDING`, e il job la
  prende: con la D-21 la conferma la marca come «in invio» per il job (`prossimo_tentativo` nel futuro, o
  il job la prende con `FOR UPDATE SKIP LOCKED`), così non partono due invii.
* **L'esito** — ⚠️ riscritto dalla verifica (§2.6 V3). La prima stesura allargava `config.fn_chiudi_email_sistema` a
  ogni ambito: revoca la decisione del 2026-09-06 («non è una porta di servizio»). Con la D-16: un verbo
  nuovo, `config.fn_email_chiudi_esito(…)`, **INVOKER** sotto la RLS di chi chiama (o del processo d'invio), per le
  mail delle aziende; la scrittura dell'esito (le colonne, `tentativi + 1`, il `COALESCE` di `inviato_at` e
  dell'account) si estrae in un pezzo comune che le due chiamano (regola del 2 sul significato), e
  `fn_chiudi_email_sistema` resta solo `SISTEMA`. Il verbo nuovo:
  * chiude anche l'**outbox**: `SENT` o `SIMULATA` con `email_log_id`, oppure di nuovo `DRAFT` sul fallimento, come
    fa oggi il BE (`confirm_and_send`). Senza questo, la D-9 («tutto l'outbox dai verbi») resta a metà;
  * scrive l'evento sui documenti citati secondo la D-12, la D-17 (`WARN` su `SIMULATA`) e la D-18 (`KO` solo
    a tentativi esauriti; un evento per esito finale).
* La capability per riga (§12.5): `script.fn_check_invia_email_documento(p_documento_generato_id)`, coi motivi
  di **stato** (senza file, D-8). Il permesso `invia_email` non è un motivo: nasconde l'azione (§12.1).

### Lotto H — Doc

* `manual/` delle funzioni nuove e cambiate; i COMMENT al presente.
* Guide: `gestione-mail` (controparte, origine `DOCUMENTO`, le due azioni, i verbi, il registro immutabile,
  `fn_scope_email_ambito` nel «Vedi anche»; con la D-15 (a, b, c) la tabella «Ambito e visibilità»: la posta si vede dentro
  un'azienda scelta, anche dall'ADMIN); `documenti-e-stampe` (§6, §10, §12 dell'analisi §7); `sorgente-polimorfa`
  (§4 la riga «chi è la controparte?», §7 la colonna da dichiarare per una tabella nuova). Le pagine `manual/` del
  BE restano al team BE (§7).
* Il registro delle dichiarazioni degli stati: le righe di `email_outbox.stato` e di
  `documenti_generati_eventi.esito` che i verbi ora scrivono (§2.5).
* **Il COMMENT di `script.fn_get_sorgente_emittente_sr_id`** (Tid, 2026-12-19): fuori dal tema della mail, ma
  la funzione è la gemella di quella del lotto C, ed entra in questo giro. Il COMMENT dice «il billing account e'
  facoltativo su ordini, preventivi, bolle e resi»; il catalogo (2026-12-19) ha `billing_account_id` **NOT NULL**
  su ordini e preventivi (`20261009-64`, `20261008-52`), nullable solo su `vendite.ddt` e `vendite.resi`. La strada
  (2), l'emittente prima del conto, resta giusta: sui documenti di vendita l'emittente è NOT NULL, e su bolle e
  resi il conto può mancare. Solo `COMMENT ON` in `20_code/script`, con la firma ancorata (`%TYPE`) e il testo vivo
  nel `rollback`. La frase da sostituire diventa: «(2) emittente_fiscale_id tradotto in soggetto_ruolo (i
  documenti di vendita, dove e' NOT NULL, mentre il billing account puo' mancare su bolle e resi)».
  ⚠️ La stessa cosa sbagliata sta nel commento del **corpo** («su ordini, preventivi, ddt e resi il BA e'
  NULLABLE»): correggerlo vuol dire ricreare la funzione, ed è fuori dalla richiesta. Si ricrea nello stesso
  giro, stessa firma, cambia solo il commento (D-27).

---

## 6. I pgTAP (lotto 0, rossi prima del giro)

Ogni caso si **costruisce** nel test: niente prove sulla popolazione di oggi.

| # | Che cosa |
| --- | --- |
| T1 | Ambiti con e senza `consulta_email_tutte`: `REPARTO` e `OPERATORE` visibili all'autorizzato, `SISTEMA` no; due aziende, l'autorizzato di una sola non vede l'altra. ⚠️ Con la verifica: l'autorizzato **legge** e non scrive (UPDATE e DELETE sulla bozza `OPERATORE` di un collega, INSERT e DELETE dei suoi allegati: rifiutati) |
| T1-bis | La D-15: il super admin **senza** azienda scelta non vede mail `REPARTO`/`OPERATORE`; con l'azienda A vede quelle di A e non di B; l'operatore di due aziende idem (D-15c); quello di una sola le vede senza scegliere; il processo d'invio le vede tutte; `SISTEMA` secondo la D-15b |
| T2 | L'allegato `DOCUMENTO` di un'altra azienda: rifiutato; su una mail `SISTEMA` (emittente NULL): rifiutato |
| T3 | L'allegato di un documento con un'altra controparte: rifiutato; quello di un documento senza controparte: ammesso |
| T4 | Il `CHECK` di forma e di origine dell'allegato |
| T5 | `fn_get_sorgente_controparte_sr_id`: un caso per ogni colonna dichiarata nel catalogo (ruolo diretto, conto tradotto, mittente del DDT di acquisto, destinatario del reso), il conto restituito quando c'è, NULL per la sorgente senza controparte, errore su catalogo incoerente (colonna inesistente, colonna senza FK verso ruolo o conto) |
| T6 | Il registro: UPDATE dell'esito ammesso, UPDATE del contenuto rifiutato, DELETE rifiutato. Con la verifica: `SENT` → `FAILED` rifiutato, `FAILED` esaurito → `SENT` rifiutato, `RETRY` → `SENT` ammesso; la cascata dell'id utente ammessa; la cancellazione di una `DRAFT` con un tentativo, secondo la D-19 |
| T6-bis | Il nuovo tentativo dopo un fallimento: la riga di registro fallita tiene i suoi allegati (D-20) |
| T6-ter | La bozza dal documento senza destinatario si annulla (`CANCELLED`); non si conferma (D-13 corretta) |
| T7 | I verbi senza `invia_email`: rifiutati; con: la bozza dal documento ha azienda, controparte, ambito e allegati attesi; senza file: rifiutata col codice |
| T8 | L'esito scrive un evento sui documenti citati (D-12): `OK` su `SENT`; su `SIMULATA` secondo la D-17; `KO` solo a tentativi esauriti (D-18), niente evento su un `FAILED` che il job ritenterà; l'outbox chiuso nello stesso verbo |
| T8-bis | Il verbo di sistema `fn_chiudi_email_sistema` rifiuta ancora una mail d'azienda (D-16): l'asserzione di `test-fn-email-sistema` su `E_EMAIL_LOG_NON_DI_SISTEMA` resta com'è |
| T9 | La controparte di un tipo di ruolo visibile per azienda (D-R-17 del reseller): la mail di quell'azienda la porta, l'altra azienda non la vede |
| T10 | La risoluzione del template con la sorgente: override per sorgente, ripiego senza |
| T12 | Dalla seconda verifica (§2.7). La coda: una `PENDING` con `prossimo_tentativo` nel futuro **non** è in `vw_email_in_coda`, scaduto il termine sì (W2). Chi riprova, secondo la D-28: dopo un fallimento con tentativi residui la bozza è nello stato deciso, e un secondo «conferma» è rifiutato o ammesso di conseguenza (W1). La copia degli allegati secondo la D-29: ammessa alla conferma, rifiutata su una riga già tentata (W4). L'esito dal job senza `invia_email`: ammesso; da un operatore senza l'azione: rifiutato (W11). Il presidio del catalogo: la colonna di ruolo in due FK si legge da quella semplice, il vettore passa (W8, W9). Il super admin senza azienda davanti al documento, secondo la D-31 (W7). ⚠️ T1-bis: «l'operatore di due aziende» si toglie, il modello non lo ammette (W6) |
| T11 | I pgTAP esistenti da rileggere: `rls/test-rls-email-*` (tre file, compreso `test-rls-email-ambito-reparto-operatore`), `config/test-email-guard-solo-bozza`, `config/test-fn-email-sistema`, `config/test-fn-resolve-email-template` (lotto F, mancava), `dbops/test-vw-email-da-guardare`, `dbops/test-stati-check-scrittori-v1`, `config/test-grammatica-catalogo-sorgenti-entita-v1`. ⚠️ I test di RLS che oggi provano il super admin senza azienda scelta cambiano esito con la D-15 |

---

## 7. Le richieste al team BE/FE

Si consegnano con l'apply. Il lato DB resta allineato a ciò che il BE fa **oggi** fino al loro arrivo: il lotto E
ammette il percorso attuale del registro, il lotto F tiene la firma a quattro argomenti.

⚠️ **Dalla seconda verifica (2026-12-20, §2.7), da leggere insieme all'elenco:**

* Con la D-28 (riprova il job): al primo fallimento la bozza **non** torna a `DRAFT`, resta `READY` finché il job
  non ha un esito finale; torna `DRAFT` solo a tentativi esauriti, e lo fa il verbo dell'esito. `retry_log_entry`
  chiude l'esito dal verbo nuovo, che aggiorna anche la bozza. Oggi la mail può partire due volte (W1): è un
  difetto di oggi, non del giro. La schermata mostra «in invio» sulla bozza `READY`.
* Con la D-21 corretta (W2): il job non cambia, legge la vista; è la vista a non dare la `PENDING` in invio.
* Con la D-31: la richiesta «lo storico imposta l'azienda del documento» **cade** (più sotto, nel punto della
  D-15). Il super admin senza azienda scelta non vede e non scrive mail: lo storico dice «scegli un'azienda»,
  «Invia per email» è spento col motivo della capability.
* Con la D-29: `copy_allegati_to_log` inserisce le copie alla conferma, prima del primo tentativo; dopo, il guard
  rifiuta.
* Con la D-30: le view dell'outbox chiedono `invia_email`, che non ha il tetto dell'area `config`.
* Con la D-32: `resolve_and_render` resta la sede del testo; la rotta `da-documento` chiede il template al DB
  (lotto F, con la sorgente), lo rende e passa oggetto e corpo al verbo della bozza.
* L'«operatore di più aziende» non c'è (W6): la scelta dell'azienda resta del solo super admin, com'è oggi.
* Chi scrive fuori dall'outbox scrive solo `SISTEMA` (W18): l'elenco degli scrittori dell'outbox è chiuso a
  `email_outbox_service.py` e al repository; gli altri file dell'elenco qui sotto sono scrittori del **registro**.
* Il BE non cancella righe di `email_outbox` (W15): niente da adeguare per la D-19.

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
  dello storico, la rotta `da-documento`: analisi §6.2.
* **Con la D-15: la gestione delle mail chiede l'azienda** a chi ne ha più di una (super admin compreso), e la
  passa al DB come azienda attiva (`app.current_emittente_id`, il meccanismo che c'è già). Senza azienda scelta la
  lista è vuota, ed è voluto: la schermata lo dice («scegli un'azienda»), non mostra un vuoto muto. ⚠️ ~~Lo storico nel
  documento e nella scheda cliente imposta l'azienda del documento~~: ritirato dalla D-31 (2026-12-20). Censisci i lettori del registro e dell'outbox
  che girano **senza** azienda attiva e contano di vedere tutto (super admin, digest, presidi).
* Con la D-16: l'esito delle mail d'azienda passa dal verbo nuovo, non più da `update_log_stato`; e il verbo chiude
  anche l'outbox (oggi in `confirm_and_send`).
* Con la D-20: `copy_allegati_to_log` copia, non sposta; `_delete_file` cancella un file solo quando nessuna riga lo
  cita più.
* Con la D-21: il job `send_pending_emails` non prende una `PENDING` che la conferma sta spedendo.
* Con la D-26: `EMAIL_ATTACHMENT_MAX_SIZE_MB` ed `EMAIL_ATTACHMENT_MAX_COUNT` si leggono dal DB. La capability del lotto G arriva alla lista dei documenti
  generati come colonne di riga (§12.5).
* Le pagine `manual/` del BE: analisi §7.

---
{% include-markdown "signature-core.md" %}
