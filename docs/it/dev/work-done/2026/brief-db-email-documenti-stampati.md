# Brief DB — La mail del documento stampato, giro 1: controparte, allegato dalla stampa, chi vede tutto, i verbi

## ⏭️ Chi riparte — aggiornato al 2026-12-22: ✅ brief chiuso

**Riparte: nessuno. Il brief è chiuso e archiviato il 2026-12-22**, su indicazione di Tid: la colonna «Allegati»
(§7-nonies) applicata, pgTAP verdi, collaudo a video fatto, suite intera eseguita. I residui dichiarati (le pagine
`manual/` mancanti, le copie della fixture della stampa, il contatore `tentativi`, il tetto del tempo riservato alla
conferma, le prove come applicazione non fatte, il cablaggio della mail dopo l'emissione senza test in quattro drawer)
passano al [registro dei residui aperti](../../work-in-progress/registro-residui-aperti.md), alla voce «Residui di
`work-done/2026/brief-db-email-documenti-stampati.md`». L'analisi madre,
[analisi-email-documenti-stampati](../../work-in-progress/analisi-email-documenti-stampati.md), la chiude Tid.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | DB | ✅ righe delle liste 6 e 90, scritte, provate e committate il 2026-12-21 (`1df29dc18`) | §7-sexies | — |
| 2 | BE/FE | ✅ la whitelist della lista 90, fatta il 2026-12-21, committato il 2026-12-21 | §7-sexies, «La metà BE» | — |
| 3 | Tid | ✅ migrazione, pgTAP col runner, doc auto-generata (2026-12-21) | §7-sexies | — |
| 4 | BE/FE | ✅ il drawer della mail aperto da un documento emesso, corretto il 2026-12-21, committato il 2026-12-21 | §7-septies | — |
| 5 | BE/FE | ✅ la mail proposta subito dopo l'emissione (D-41), fatta il 2026-12-21, committato il 2026-12-21, da collaudare a video | §7-septies | — |
| 5-bis | BE/FE | ✅ i file si vedono senza scaricarli, fatto il 2026-12-21, committato il 2026-12-21, da collaudare a video | §7-octies | — |
| 5-ter | BE/FE | ✅ revisione (`/verifica`): i rifiuti delle rotte PDF dicono il messaggio del backend, 2026-12-21, committato il 2026-12-21 | §7-octies | — |
| 5-quater | BE/FE | ✅ `allegati_count` nella riga della lista `config.email_log`, nelle due porte, e la chiave i18n della colonna, 2026-12-21, committato il 2026-12-21 | §7-nonies | — |
| 5-quinquies | DB | ✅ la colonna «Allegati» a catalogo (id 1298), accesa, col `formato = allegati`, e la sua riga nel preset di sistema: scritte e provate sullo scratch il 2026-12-22, **applicate su dbdev il 2026-12-22** (rilette: `1298` e la riga del preset 31) | §7-nonies | — |
| 5-quinquies-bis | Tid | ✅ migrazione, pgTAP verdi, test BE delle liste (2026-12-22); commit col brief chiuso | §7-nonies, «Esito» | — |
| 5-sexies | BE/FE | ✅ la resa `formato = allegati` (BB `AllegatiSpia`, ok di Tid), 2026-12-21, committato il 2026-12-21; la guida `gestione-mail` la dice, scritta dalla sessione DB insieme alla riga (2026-12-22) | §7-nonies | — |
| 6 | Tid | ✅ commit di 2 … 5-sexies (2026-12-21, su richiesta di Tid); collaudo a video (la mail il 2026-12-21, la colonna «Allegati» il 2026-12-22) e suite intera (2026-12-22) | — | — |
| 7 | sessione DB | ✅ archiviazione del brief, i residui al registro (2026-12-22) | — | — |

Decisioni aperte di Tid: nessuna (D-41 e D-42 prese il 2026-12-21, §7-septies e §7-octies). Tutto committato
(2026-12-22: i due CSV, la guida `gestione-mail` e questo brief, chiuso). Il secondo giro BE/FE (§7-quater) è **fatto e committato il 2026-12-21
(`131413f70`)**: esito nel §7-quinquies.

Il giro DB del §7-ter è **applicato e committato il
2026-12-21**: dodici changeSet `20261220-16 … -27`, i CSV e la baseline B-7; migrazione, pgTAP verdi e doc auto-generata
rigenerata da Tid, dopo la `/verifica-db`. D-34 … D-40 sono accolte come proposte da Tid lo stesso giorno.
Stato, prove e limiti nel §7-ter.3. Il giro BE e il giro FE sono fatti e committati il
2026-12-20 (`637e6dbbe`, §7-bis); le due scelte di posto dello storico le ha confermate Tid lo stesso giorno.

Il lato DB è **chiuso e applicato il 2026-12-20**: lotti **A … H**, il preambolo comune del lotto C e la D-33,
quaranta changeSet `20261219-26 … -65`. Migrazione applicata, pgTAP verdi e doc auto-generata rigenerata da Tid lo
stesso giorno. ⚠️ **`/verifica-db` non è stata fatta, per decisione di Tid (2026-12-20): si procede senza.** Lo
stato, l'elenco, i limiti della prova sullo scratch e ciò che è emerso scrivendo stanno in **§5-bis**.

* ✅ **`20261220-15` applicato il 2026-12-20 notte** (Tid: migrazione, pgTAP verdi, verifica, doc auto-generata rigenerata;
  committato lo stesso giorno), con le righe nuove dei CSV dei codici e dei messaggi e la riga della baseline B-7.
  La CI era rossa sul rubinetto degli accumulatori (`E_VALIDAZIONE` con la famiglia ENUM): la guardia dell'ambito
  è spezzata col codice nuovo `E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO` (§5-bis.3, ultima voce; al BE, §7).
* ✅ **D-33 presa da Tid il 2026-12-20 (§5-bis.3):** `invia_email` non ha tetto d'area. Si toglie il vincolo sul
  minimo d'area e l'azione è seminata con `BLOCCATO`, che si legge «senza tetto» (`20261219-64`, `-65`). Scritta e
  provata lo stesso giorno.
* ✅ ~~Il DB è cambiato per primo, e il BE di oggi è rotto su due percorsi~~: sanato dal giro BE del 2026-12-20
  (§7-bis), che passa ai verbi.
* ⚠️ **Che cosa la prova sullo scratch non aveva visto** (§5-bis.2): il runner come applicazione sotto la RLS vera
  e il caricatore dei CSV, coperti ora dall'apply e dai pgTAP verdi di Tid. Restano non fatti l'`EXPLAIN` come
  applicazione e la propagazione dell'esito chiamata dal job vero: si vedono nel giro BE.

> ✅ **Fatto il 2026-12-20 — il preambolo comune del lotto C.** `script.fn_sorgente_documento_richiesto`
> (`20261219-62`), i `-28` e `-29` riscritti sopra, la gemella ricreata sopra nel `-63` (che prende il posto del
> changeSet del solo commento). Com'è andata, e i due punti in cui differisce da questa nota, in §5-bis.3. Il testo
> della richiesta resta qui sotto com'era.
>
> ⛔ **Da fare prima dell'apply — il preambolo comune del lotto C** (Tid, 2026-12-20, dalla revisione dello schema
> `script`, [brief-db-revisione-script](../../work-in-progress/brief-db-revisione-script.md) §4.1, EH-12; riletto sui corpi dalla sessione
> DB lo stesso giorno).
>
> * **Il fatto.** `fn_get_sorgente_controparte_sr_id` (`20261219-28`) e `fn_get_sorgente_altre_parti` (`-29`)
>   ricopiano dalla gemella `fn_get_sorgente_emittente_sr_id` lo stesso preambolo: il controllo del tipo
>   (`E_SORG_CONF`), `config.fn_sorgente_livelli` col controllo «attiva e con tabella» (`E_SORG_CONF`), la chiave
>   (`E_SORG_KEY_MISSING`), `script.fn_sorgente_documento`. Tre copie della stessa regola: la regola del 2 è
>   passata. Le copie divergono già: per il documento che **non esiste** l'emittente solleva
>   `E_SORG_EMITTENTE_NON_RISOLTO` (fuso con «documento senza emittente»), le due nuove `E_SORG_NOT_FOUND`. La
>   domanda «il documento esiste?» ha due risposte secondo la parte che si chiede.
> * **La correzione.** Un BB in `script` che, dati tipo e chiave, fa i tre controlli, risolve il documento e
>   restituisce codice, tabella (relid, schema, nome) e id; documento inesistente → **un** codice,
>   `E_SORG_NOT_FOUND`. Le tre funzioni lo chiamano e tengono solo la parte loro: quale colonna, come tradurla.
>   I `-28` e `-29` non sono applicati né committati: si riscrivono, nessun changeSet di correzione.
> * **La gemella entra nello stesso giro** (le copie si ritirano con l'estrazione): il lotto H la ricrea già (D-27,
>   stessa firma), e la ricrea sopra il BB. ⚠️ **Garanzia che cambia:** su un documento inesistente
>   `fn_get_sorgente_emittente_sr_id` risponderà `E_SORG_NOT_FOUND`; `E_SORG_EMITTENTE_NON_RISOLTO` resta per il
>   documento senza emittente. Lettori del codice al 2026-12-20: nessuna funzione DB; il pgTAP
>   `vendite/test-sorgente-testate-due-grammatiche-v1`; nel backend solo i file generati
>   (`error_policies_generated.py`, `error_messages_fallback.py`). Al team BE/FE si chiede di censire i lettori che
>   contano su quel codice per il documento inesistente (§7).
> * **Fuori da questa correzione.** La scelta della colonna resta com'è: l'emittente per presenza in un elenco
>   scritto nel codice, la controparte per dichiarazione nel catalogo (`controparte_selector`). Dichiarare anche
>   la colonna dell'emittente nel catalogo è un cambio di modello: resta nel brief della revisione (Q-S-5).
> * **Presidio.** `test-sorgente-controparte-v1` e il pgTAP della gemella provano lo stesso codice sul documento
>   inesistente per le tre parti.

⚠️ Il resto di questo paragrafo è la storia prima del via. La seconda verifica critica (2026-12-20, §2.7), fatta sul catalogo e sul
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
| 1-bis | ✅ Tid | Il via allo sviluppo (2026-12-20) | — | — |
| 1-septies | Tid | ✅ D-33: `invia_email` senza tetto d'area, la (b) — 2026-12-20 | §5-bis.3 | — |
| 2 | ✅ sessione DB | Il giro: pgTAP rossi, changeSet per lotti, prova sullo scratch, doc `manual/` e guide. Lotti A … H (2026-12-20) | §5, §5-bis, §6 | — |
| 2-bis | ✅ sessione DB | Il preambolo comune del lotto C in un BB; `-28`, `-29` riscritti, la gemella sul BB (2026-12-20) | nota in testa, §5-bis.3 | — |
| 3 | ~~sessione DB~~ | ~~`/verifica-db`, in una sessione nuova~~: non fatta, decisione di Tid (2026-12-20) | — | — |
| 4 | ✅ Tid | Apply, pgTAP verdi, doc auto-generata, commit (2026-12-20) | — | — |
| 5 | ✅ team BE/FE, **BE e FE fatti e committati il 2026-12-20** (due richieste al DB, §7-bis) | Il giro BE e il giro FE dell'analisi, con le richieste del §7 | analisi §6.2, §6.3; qui §7 (7-bis) | — |
| 5-bis | ✅ sessione DB | Le due richieste del §7-bis analizzate sul catalogo; D-34 … D-39 proposte (2026-12-20) | §7-ter | — |
| 5-ter | ✅ Tid | D-34 … D-40 accolte come proposte, e il via al giro (2026-12-21) | §7-ter | — |
| 5-quater | ✅ sessione DB | Il giro: la data dell'offerta, la data nel catalogo, l'ambito in composizione; dodici changeSet, pgTAP, CSV, guide e `manual/` (2026-12-21) | §7-ter.3 | — |
| 5-quinquies | ✅ Tid | `/verifica-db`, apply, pgTAP verdi, doc auto-generata, commit (2026-12-21) | §7-ter.3 | — |
| 5-sexies | ✅ team BE/FE, **fatto e committato il 2026-12-21** (`131413f70`) | La data dell'offerta, `documento_data` nella mail, l'ambito nel drawer, i codici nuovi | §7-quater, esito al §7-quinquies | — |
| 5-septies | ⏭️ sessione DB | Le righe del catalogo liste per la data dell'offerta (liste 6 e 90) | §7-quinquies | — |
| 6 | sessione DB | Archiviazione di questo brief; l'analisi resta aperta fino al collaudo | — | 5-septies |

**Decisioni aperte di Tid:** nessuna. Prese: D-34 … D-40, come proposte (2026-12-21, §7-ter); D-33, la (b) (2026-12-20, §5-bis.3); D-28 … D-32, come proposte (2026-12-20, §3-ter); D-11 … D-14, come proposte (2026-12-19), con
la D-12 e la D-13 corrette dalla verifica (§3); la correzione del COMMENT di `fn_get_sorgente_emittente_sr_id` entra
nel giro (2026-12-19, §5 lotto H); D-15 (a, b, c) … D-27, come proposte (2026-12-20, §3-bis), con la D-11, la D-15c,
la D-21 e la D-25 corrette dalla seconda verifica (§2.7 W8, W6, W2, W9).
**Da committare:** il giro del §7-ter (2026-12-21): changeSet `20261220-16 … -27`, CSV, pgTAP, guide, `manual/`, baseline
B-7 e questo brief. I lotti A … H, il giro BE/FE e
`20261220-15` sono committati e mergiati (PR #522). Il commit lo decide Tid.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-19, su richiesta di Tid. **A chi:** Tid, poi la sessione DB
> che costruisce, poi il team BE/FE.
> **Origine:** [analisi-email-documenti-stampati](../../work-in-progress/analisi-email-documenti-stampati.md), passo 4 e §6.1: il modello
> è deciso lì (D-0 … D-10, 2026-12-01) e qui non si ridiscute. Questo brief porta il giro DB su ciò che il catalogo
> dice **oggi**, e le domande nuove che ne escono.
> **Brief vicini verificati:**
>
> * [analisi-email-documenti-stampati](../../work-in-progress/analisi-email-documenti-stampati.md): è la madre. Resta aperta per i giri BE,
>   FE e il collaudo; il dettaglio del giro DB sta qui e l'analisi rimanda.
> * [sviluppo-multi-face-da-completare](../../work-in-progress/sviluppo-multi-face-da-completare.md), riga di `config.email_allegato` nella
>   tabella del debito RLS: «il perimetro lì è l'ambito, non l'emittente». Questo giro non lo cambia: l'allegato resta
>   sotto la policy dei padri (§2.5). Nessuna sovrapposizione.
> * [valutazione-modello-di-dominio-db](../../work-in-progress/valutazione-modello-di-dominio-db.md): nomina `email_log` ed `email_outbox`
>   per le FK verso `django.auth_user`. Tema diverso, nessuna sovrapposizione.
> * [brief-db-reseller](brief-db-reseller.md), giro 2 (D-R-17, 2026-12-19): alcuni tipi di ruolo si vedono per
>   azienda. La controparte della mail viene dal documento, che è della stessa azienda della mail (R-1): nessun
>   conflitto, ma il pgTAP lo costruisce (§6, T9).
> * Chiusi e già letti dall'analisi: `brief-db-email-visibilita-per-ambito`, `brief-db-revisione-documenti` (Q15),
>   `brief-db-email-perimetro-e-invio-di-sistema`, `brief-be-endpoint-senza-porta`. Chiuso dopo l'analisi e rilevante:
>   [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md), D-VC-3 (2026-12-03), §2.1.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 12 oggetti, 2026-12-19):
>
> | Guida | Esito |
> | --- | --- |
> | [gestione-mail](../../../guide/gestione-mail.md) | **coerente** nell'impianto; **indietro** sulla controparte, l'allegato dalla stampa, chi vede tutte le mail, i verbi, il registro immutabile. Si aggiorna nel giro (§5, lotto H) |
> | [documenti-e-stampe](../../../guide/documenti-e-stampe.md) | **indietro**: il documento generato si spedisce, l'evento `INVIATO_EMAIL`. Si aggiorna nel giro. Il file citato da una mail non si cancella già oggi, per tutti (§2.4) |
> | [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) | **coerente**: due azioni nuove nel catalogo, i verbi nascono col guard in prima riga |
> | [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md) | **coerente**: `fn_get_contatti` e `fn_get_contatto_default` servono già «il contatto di un documento» |
> | [modello-documento-di-vendita](../../../guide/modello-documento-di-vendita.md) | trovata per `config.azioni_processo`: **coerente** per assenza, non parla della mail |
> | [sorgente-polimorfa](../../../guide/sorgente-polimorfa.md) | ⚠️ mancava al primo giro, trovata dalla verifica (2026-12-19, script rilanciato su 14 oggetti): è la guida di `config.sorgenti` e della gemella del lotto C. **Indietro**: §4 («chi fa che cosa») non ha la riga «chi è la controparte?», e §7 («Aggiungere una tabella che nasce da») non chiede la colonna della controparte (D-11). Si aggiorna nel lotto H |
> | [gestione-mail](../../../guide/gestione-mail.md), sulla D-15 | **contraddetta: cambio di modello deciso (D-15, Tid, 2026-12-20)**: §«Ambito e visibilità» dà all'ADMIN le mail `REPARTO` e `OPERATORE` delle aziende del suo perimetro, che per il super admin è l'universo. È il cambio di modello della D-15, che restringe per la sola mail la decisione del 2026-08-17 («il super admin è l'unico attore multi-emittente», `fn_get_emittenti_scope_pk_ids`). Si aggiorna nel lotto H |
>
> | [processi-automatici-classe-e-identita](../../../guide/processi-automatici-classe-e-identita.md) | ⚠️ mancava, trovata dalla seconda verifica (2026-12-20, script su 17 oggetti) per `dbops.vw_email_da_guardare`: **coerente**. Il presidio resta «dovuta da più di un'ora»; cambia sotto di lui la vista della coda (§2.7 W2), non la sua domanda |
> | [configurazione-e-gestione-parametri](../../../guide/configurazione-e-gestione-parametri.md) | ⚠️ mancava, trovata dalla seconda verifica per `config.parameters` (D-26): **coerente**, i due parametri nuovi sono parametri tabellari come gli altri (§2.7 W14) |
> | [gestione-mail](../../../guide/gestione-mail.md), dalla seconda verifica | **indietro** anche in §«Allegati» (formati e limiti dal DB: D-14, D-26), §«Coda email e retry» (chi riprova: D-28; la `PENDING` in invio: D-21) e §«Settings Django» (i due limiti). Si aggiornano nel lotto H |
>
> **Esito del lotto H (2026-12-20):** `gestione-mail`, `documenti-e-stampe` e `sorgente-polimorfa` aggiornate allo
> stato del database; le altre restano coerenti. Rilanciato `scripts/guide_coinvolte.py` sugli oggetti del lotto G
> e del preambolo: escono in più `righe-del-documento`, `modello-documento-di-vendita` e la nota
> `anagrafiche/_copia-indirizzo` per `config.azioni_riga` (**coerenti**: una riga in più nel registro delle azioni
> di riga), `integrazione-ai` e `tx_id_implementation_guide` per `config.parameters` (**coerenti**).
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
  * [x] Lotto 0: i pgTAP rossi (§6), scritti lotto per lotto insieme ai changeSet — 2026-12-20
  * [x] Lotto A: cataloghi e vocabolari — 2026-12-20
  * [x] Lotto B: le colonne — 2026-12-20 (l'`EXPLAIN` come applicazione dello storico si fa col suo lettore, lotto G)
  * [x] Lotto C: la controparte del documento — 2026-12-20
  * [x] Lotto D: chi vede le mail, dentro un'azienda scelta — 2026-12-20 (provato con la RLS forzata sullo
    scratch; l'`EXPLAIN` come applicazione resta al runner di Tid, §5-bis.2)
  * [x] Lotto E: i guard, e il registro immutabile — 2026-12-20
  * [x] Lotto F: il template per sorgente — 2026-12-20
  * [x] Lotto G: i verbi e la capability — 2026-12-20
  * [x] Il preambolo comune del lotto C (nota in testa) — 2026-12-20
  * [x] Lotto H: doc `manual/` e guide, il commento della gemella — 2026-12-20
  * [x] D-33, la (b): `invia_email` senza tetto d'area (`-64`, `-65`, CSV, pgTAP, guide) — 2026-12-20
* **Fase 2 — Verifica e apply** (Tid)
  * ~~`/verifica-db` in una sessione nuova~~: non fatta, decisione di Tid — 2026-12-20
  * [x] Apply, pgTAP come applicazione verdi, doc auto-generata rigenerata (Tid) — 2026-12-20
  * [x] Commit del giro DB — 2026-12-20
  * [x] Push (Tid), PR #522
* **Fase 3 — Le richieste al BE/FE** (§7)
  * [x] Giro BE (analisi §6.2, qui §7) — 2026-12-20
  * [x] Giro FE (analisi §6.3, qui §7) — 2026-12-20
  * [x] Secondo giro DB: data dell'offerta, data nel catalogo, ambito in composizione (§7-ter) — 2026-12-21
  * [x] Secondo giro BE/FE (§7-quater, esito al §7-quinquies) — 2026-12-21, committato (`131413f70`)
  * [x] Le righe del catalogo liste per la data dell'offerta (sessione DB, §7-sexies) — 2026-12-21, committate (`1df29dc18`)
  * [x] La colonna «Allegati» della lista delle mail (sessione DB, §7-nonies) — 2026-12-22, scritta e provata sullo scratch
  * [x] Apply della colonna «Allegati» (Tid) — 2026-12-22
  * [x] pgTAP di `db/pgtap/ui` e test BE delle liste (Tid) — 2026-12-22
  * [x] Collaudo a video, suite intera (Tid) — 2026-12-22
  * [x] Archiviazione di questo brief, i residui al registro — 2026-12-22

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
| V3 | `fn_chiudi_email_sistema` rifiuta di proposito ogni riga non `SISTEMA` (`E_EMAIL_LOG_NON_DI_SISTEMA`): [brief-db-email-perimetro-e-invio-di-sistema](brief-db-email-perimetro-e-invio-di-sistema.md) §4.1 (2026-09-06), «non è una porta di servizio», presidiato da `test-fn-email-sistema` | Allargarla (lotto G, prima stesura) **revoca** quella decisione: D-16 |
| V4 | `SIMULATA` vuol dire «non partita» ([brief-db-stato-email-console-non-e-inviata](brief-db-stato-email-console-non-e-inviata.md)); il BE stesso rifiuta di scrivere `SENT` sull'outbox quando il canale è la console | La D-12 «`OK` su `SENT`/`SIMULATA`» scriverebbe sul documento, in un registro immutabile, che è partita una mail mai spedita: D-17 |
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
| `email_log`: `UPDATE` e `DELETE` liberi per l'applicazione (R-6, lotto E) | «una riga del registro si corregge o si toglie» | `fn_chiudi_email_sistema`; i pgTAP `test-vw-email-da-guardare` (retrodatava le righe), `test-fn-email-sistema` (richiudeva una riga già consegnata); lato BE `update_log_stato`, `update_log_outbox_link` | ✅ 2026-12-20: i due verbi del BE scrivono solo esito e legame e passano; i due test adeguati. Chi richiude una riga già `SENT`, `SIMULATA` o esaurita riceve `E_EMAIL_LOG_ESITO_CHIUSO`: va censito nel BE (§7) |
| `trgfn_email_allegato_guard_solo_bozza`: «a bozza `DRAFT` ogni allegato si tocca», «il nuovo tentativo riaggancia» (D-20, lotto E) | «dopo un invio fallito gli allegati si sistemano nella bozza» | il BE (`delete_allegato`, `delete_allegati_by_outbox`, `copy_allegati_to_log`), `test-email-guard-solo-bozza` (caso 9), `test-rls-email-ambito-reparto-operatore` (fixture) | ⚠️ 2026-12-20: i test riscritti; il BE va adeguato (§7), e fino ad allora il secondo invio dopo un fallimento è rifiutato |
| `script.fn_get_sorgente_emittente_sr_id`: documento inesistente → `E_SORG_EMITTENTE_NON_RISOLTO` (preambolo comune) | «il documento che non c'è e quello senza emittente hanno lo stesso codice» | `vendite.fn_check_commessa_sorgente_emittente_omogeneo` e `vendite.fn_guard_commessa_sorgente_emittente` (non leggono il codice: lo lasciano salire, o lo avvolgono in `WHEN OTHERS`); `test-sorgente-testate-due-grammatiche-v1` caso 14; nessuna vista | ✅ 2026-12-20, censito su scratch e dbdev (`prosrc`, `pg_get_viewdef`): nessun lettore DB del codice; il test adeguato; nel BE solo i file generati (§7) |
| `chk_azioni_processo_livello_minimo_area` (D-33) | «il minimo d'area di un'azione è `TUTTO` o `LETTURA`», e quindi «con l'area `BLOCCATO` nessuna azione dell'area è concessa» | `script.fn_area_consente_azione`, `script.fn_get_permessi_effettivi_azioni` (e da lì `fn_check_azione_processo`, `fn_get_user_actions_map`, `fn_guard_azione`), `dbops.fn_pgtap_concedi_azione`; nessuna vista; i pgTAP dei permessi; lato BE/FE i lettori del §7 | ✅ 2026-12-20: nessuna funzione ne dipende, confrontano con `<=` e non elencano i due valori; la fixture non apre l'area per un'azione senza tetto, ed è giusto; `test-permessi-tetto-area-v1` adeguato. La seconda frase vale ora per le sole azioni che hanno un tetto |
| `config.fn_resolve_email_template`: l'identità a quattro argomenti (lotto F) | «la funzione si nomina con quattro argomenti» | `script/test-fn-codice-normalizzato-v1` caso 9 (`regprocedure`); nessuna funzione DB la nomina con la firma | ✅ 2026-12-20: il test adeguato. La **chiamata** a quattro argomenti resta valida |
| `config.fn_chiudi_email_sistema`: prima lo stato, poi la riga (lotto G) | «uno stato non ammesso è rifiutato anche su una riga che non esiste» | `test-fn-email-sistema` caso 9; nel BE `email_repository.update_log_stato` | ✅ 2026-12-20: stessi codici, cambia quale arriva per primo quando sono sbagliati tutti e due; il test adeguato |
| `config.vw_email_in_coda`: «una `PENDING` è sempre in coda» (D-21) | «il job prende ogni `PENDING` al primo giro» | `send_pending_emails` (legge la vista, senza `WHERE` sua), `dbops.vw_email_da_guardare`, `test-vw-email-da-guardare` | ⚠️ aggiunta dalla seconda verifica (§2.7 W2): il job non ne dipende, legge ciò che la vista dà; il presidio conta da `data_insert` e resta giusto finché il termine dato dalla conferma sta sotto la sua ora |

---

## 5. Il giro

Ogni lotto: pgTAP rosso, changeSet, prova con `scripts/prova_changeset.py … --pgtap`, sullo scratch. I numeri dei
changeSet si prendono con `scripts/prossimo_changeset.py` al momento di salvare.

⚠️ **La seconda verifica (2026-12-20, §2.7) corregge il testo dei lotti qui sotto, e dove dicono cose diverse vale
lei.** Lotto A: W8, W9, W12 (e W5 con la D-30). Lotto B: W12, W13. Lotto C: W8. Lotto D: W3, W6, W16 (e W7 con la
D-31). Lotto E: W4 con la D-29, W15, W17. Lotto G: W1 con la D-28, W2, W10 con la D-32, W11, W14. Lotto H: le
sezioni in più di `gestione-mail` (testata, «Guide verificate»).

### 5-bis. Lo stato del giro — aggiornato al 2026-12-20

#### 5-bis.1 Che cosa è scritto

Tutti i changeSet sono `20261219-NN`, **applicati da Tid il 2026-12-20** (mentre si scrivevano non lo erano: letto
`databasechangelog` su scratch e dbdev lo stesso giorno). ⛔ Da qui non si modificano più: una correzione è un changeSet nuovo.
I numeri li ha dati `scripts/prossimo_changeset.py` fino al `-50`; l'altra sessione DB (reseller) si è fermata a
`-25`. Dal `-51` sono in progressione, su indicazione di Tid («lavori solo tu», 2026-12-20).

| Lotto | File | Che cosa |
| --- | --- | --- |
| A | `00_schema/config/…-26-alter-sorgenti-add-controparte-selector` | `config.sorgenti.controparte_selector` e `altre_parti_selector` coi loro `CHECK` (D-11, D-25) |
| C | `20_code/script/…-27-create-fn-sorgente-colonna-parte` | che cosa porta una colonna di parte, dalla sua FK a una colonna sola: `RUOLO`, `CONTO` o niente (W8, W9) |
| C | `20_code/script/…-28-create-fn-get-sorgente-controparte-sr-id` | la gemella: ruolo e conto della controparte di un documento. Riscritto sul preambolo comune (`-62`) |
| C | `20_code/script/…-29-create-fn-get-sorgente-altre-parti` | vettore, agente: le parti che non sono la controparte (D-25). Riscritto sul preambolo comune (`-62`) |
| A | `00_schema/config/…-30-alter-email-allegato-chk-origine-documento` | l'origine `DOCUMENTO` |
| A | `00_schema/documenti/…-31-alter-documenti-generati-eventi-chk-evento-inviato-email` | l'evento `INVIATO_EMAIL` |
| A | `00_schema/config/…-32-create-email-formati-ammessi` | `config.email_formati_ammessi` (D-14) |
| A | `90_end/…-33-revoke-app-scrittura-email-formati-ammessi` | sola lettura per l'applicazione; le altre due sedi (§11.8) sono il loop `90_end/ci_apply/20260205-41` e `scripts/sql/provision_zeroerp.sql`, ritoccati |
| A | `80_data/changelog/…-34-seed-email-formati-ammessi` | il mirror della lista |
| B | `00_schema/config/…-35-alter-email-outbox-add-soggetto-ruolo-destinatario-in-bozza` | controparte sulla bozza; destinatario facoltativo in `DRAFT` e `CANCELLED` (D-13) |
| B | `00_schema/config/…-36-alter-email-log-add-soggetto-ruolo-fk-outbox-restrict` | controparte sul registro col suo indice; `fk_email_log_outbox` a `RESTRICT` (D-19) |
| B | `00_schema/config/…-37-alter-email-allegato-add-documento-generato-file` | il file della stampa sull'allegato, i due `CHECK`, le larghezze (W12) |
| B | `00_schema/config/…-38-alter-email-template-add-sorgente-tipo` | il tipo di documento sul template, l'unicità allargata (W13) |
| B | `20_code/vendite/…-39-update-trgfn-doc-guard-delete-solo-bozza-email-con-tentativi` | il ramo della D-19 nel BB condiviso (W15) |
| — | `20_code/dbops/…-40-create-fn-pgtap-crea-stampa` | fixture: la stampa di un documento col suo modello pubblicato e il PDF |
| F | `20_code/config/…-41-recreate-fn-resolve-email-template-per-sorgente` | `fn_resolve_email_template` col quinto argomento `p_sorgente_tipo_id DEFAULT NULL`: DROP e CREATE, la chiamata a quattro argomenti resta valida (D-10, D-22) |
| D | `20_code/script/…-42-create-fn-scope-email-azienda-scelta` | tre funzioni: `fn_scope_email_azienda_scelta` (pura: il perimetro è una sola azienda, ed è quella della mail), `fn_scope_email_consulta_perimetro` (pura: l'azione, un ambito di persone, l'azienda scelta), `fn_scope_email_consulta_tutte` (la risposta dell'azione per l'utente, `COST 5000`) |
| D | `20_code/script/…-43-update-fn-scope-email-ambito-azienda-scelta` | `fn_scope_email_ambito_perimetro`: le persone dentro l'azienda scelta, super admin compreso; il processo e `SISTEMA` come prima. `fn_scope_email_ambito`: la regola d'ambito **oppure** la consultazione allargata |
| D | `00_schema/config/…-44-create-policy-email-consulta-tutte-allegati-lettura` | due policy `FOR SELECT` in più su outbox e registro (D-15a); sugli allegati la policy di oggi resta quella delle scritture e ne nasce una di sola lettura |

| E | `20_code/script/…-45-create-fn-email-esito-finale` | `script.fn_email_tentativi_esauriti` e `script.fn_email_esito_finale`: la sede unica di «questa riga non cambierà più esito» (W17) |
| E | `20_code/config/…-46-create-fn-email-letture-dei-guard-allegati` | le due letture `SECURITY DEFINER` dei guard: `config.fn_email_log_aperto_agli_allegati` (D-29) e la check `config.fn_check_email_allegato_documento` (azienda e controparte, V14) |
| E | `20_code/config/…-47-update-trgfn-email-allegato-guard-solo-bozza-storia-del-registro` | l'allegato di un tentativo è storia (D-20); la copia sul registro solo prima del primo tentativo (D-29) |
| E | `20_code/config/…-48-create-trgfn-email-allegato-guard-formato-documento` | tre funzioni trigger: il formato ammesso (D-14), la stampa allegata, e l'altro verso sulla bozza |
| E | `20_code/config/…-49-create-trgfn-email-log-guard-registro` | il registro immutabile (R-6) |
| E | `20_code/config/…-50-create-trigger-email-guard-allegati-registro` | i montaggi; il guard «allegati solo in bozza» rimontato da `a10` ad `a05` |
| G | `20_code/config/…-51-update-vw-email-in-coda-prossimo-tentativo` | `config.vw_email_in_coda`: in coda è la riga senza esito finale (`script.fn_email_esito_finale`) col prossimo tentativo già dovuto, `PENDING` compresa (D-21, W2). Stesse colonne |
| G | `20_code/config/…-52-create-fn-email-log-scrivi-esito-update-chiudi-sistema` | `config.fn_email_log_scrivi_esito`, il pezzo comune della scrittura dell'esito (D-16); `config.fn_chiudi_email_sistema` ricreata sopra, stessa firma |
| G | `20_code/config/…-53-create-fn-email-chiudi-esito-propaga` | `config.fn_email_chiudi_esito` (INVOKER: il job o chi ha `invia_email`) e `config.fn_email_esito_propaga` (`SECURITY DEFINER`: la bozza e l'evento `INVIATO_EMAIL`, solo a esito finale; D-12, D-17, D-18, D-28) |
| G | `20_code/config/…-54-create-fn-email-bozza-crea-modifica-annulla` | `fn_email_bozza_crea`, `fn_email_bozza_prendi` (il BB «la bozza bloccata, o il rifiuto»), `fn_email_bozza_modifica`, `fn_email_bozza_annulla` |
| G | `20_code/config/…-55-create-fn-email-bozza-allegati` | `fn_email_bozza_guard_limiti_allegati` (D-26), `fn_email_bozza_allega_file`, `fn_email_bozza_allega_documento`, `fn_email_bozza_togli_allegato` |
| G | `20_code/config/…-56-create-fn-email-bozza-conferma` | `fn_email_bozza_conferma`: registro, copia degli allegati (D-20, D-29) e bozza `READY` in un passo; il tempo riservato (D-21) |
| G | `20_code/config/…-57-create-fn-email-destinatari-proposti` | `fn_email_destinatari_proposti`: controparte e altre parti dal catalogo (D-25), niente PEC (D-7) |
| G | `20_code/script/…-58-create-fn-check-invia-email-documento` | la check dell'azione: `AZIENDA_NON_SCELTA` (D-31), `SENZA_FILE` (D-8) |
| G | `20_code/documenti/…-59-create-vw-documenti-generati-azioni` | la superficie dell'azione di riga: per ogni documento generato, il motivo di blocco |
| G | `20_code/config/…-60-create-fn-email-bozza-da-documento` | `fn_email_bozza_da_documento`: compone la check, `fn_email_bozza_crea` e `fn_email_bozza_allega_documento` |
| G | `80_data/changelog/…-61-delete-stati-check-dichiarazioni-email-outbox-eventi` | le sei dichiarazioni di stati senza scrittore che ora uno scrittore ce l'hanno (§2.5) |
| C | `20_code/script/…-62-create-fn-sorgente-documento-richiesto` | il preambolo comune delle tre funzioni che dicono una parte di un documento (nota in testa) |
| H | `20_code/script/…-63-update-fn-get-sorgente-emittente-sr-id-preambolo-comune` | la gemella sul preambolo comune; il COMMENT e il commento del corpo corretti (D-27) |

CSV toccati (`80_data/sql`): `config/sorgenti.csv` (due colonne, loader `20251002-21` esteso), `config/azioni_processo.csv`
(id 45 e 46; `invia_email` con minimo d'area `BLOCCATO`, D-33), `config/formati_file.csv` (id 8 … 13: docx, doc, xlsx, xls, txt, csv), `config/email_formati_ammessi.csv`
(nuovo, dieci righe), `config/email_template.csv` (colonna `sorgente_tipo_id`, loader `20260329-61` esteso; riga 11
`INVIO_DOCUMENTO`), `config/parameters.csv` (id 75 `email_allegato_max_mb`, id 76 `email_allegati_max_numero`),
`config/codici_errore.csv` e `config/messaggi_errore.csv` (`E_DELETE_EMAIL_CON_TENTATIVI`, id 1719; col lotto E
sette codici, id 1720 … 1726: `E_EMAIL_ALLEGATO_DI_UN_TENTATIVO`, `E_EMAIL_FORMATO_NON_AMMESSO`,
`E_EMAIL_ALLEGATO_ALTRA_AZIENDA`, `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE`, `E_EMAIL_LOG_IMMUTABILE`,
`E_EMAIL_LOG_ESITO_CHIUSO`, `E_EMAIL_LOG_DELETE_VIETATA`),
`dbops/automazione_seed_primo_impianto.csv` (riga 2: `sorgente_tipo_id` fra le colonne del software).
Col lotto G: `config/codici_errore.csv` e `config/messaggi_errore.csv` (sette codici, id 1727 … 1733:
`E_EMAIL_LOG_DI_SISTEMA`, `E_EMAIL_BOZZA_SENZA_DESTINATARIO`, `E_EMAIL_ALLEGATO_TROPPO_GRANDE`,
`E_EMAIL_FILE_STAMPA_NON_TROVATO`, `E_EMAIL_AZIENDA_NON_SCELTA`, `E_EMAIL_DOCUMENTO_SENZA_FILE`,
`E_EMAIL_DOCUMENTO_NON_TROVATO`; e la nota «lo solleva anche il database» su sei codici che il BE aveva già),
`config/parameters.csv` (id 77 `email_invio_attesa_minuti`, 10, con override per azienda),
`config/azioni_riga.csv` (id 28 `INVIA_EMAIL_DOCUMENTO`), `dbops/stati_check_dichiarazioni.csv` (sei righe tolte).
Col preambolo: la nota e la causa di `E_SORG_EMITTENTE_NON_RISOLTO`, che non copre più il documento inesistente.

pgTAP: nuovi `script/test-sorgente-controparte-v1` (22, T5), `config/test-email-formati-ammessi-v1` (8),
`config/test-email-colonne-forma-v1` (21: T4, la D-13 sul `CHECK`, la D-19, l'unicità del template); estesi
`config/test-grammatica-catalogo-sorgenti-entita-v1` (da 9 a 13: il presidio delle colonne di parte) e
`documenti/test-documenti-generati-eventi` (da 16 a 17: `INVIATO_EMAIL` con esito `KO`).
Coi lotti D e F: `config/test-fn-resolve-email-template` (da 12 a 18: T10), `rls/test-rls-email-ambito-reparto-operatore`
(da 22 a 34: T1 e T1-bis; l'operatore con `consulta_email_tutte` legge e non scrive, il super admin con e senza
azienda scelta, la riga `SISTEMA`), `script/test-fn-scope-email-ambito-perimetro-v1` (da 14 a 24, riscritto sulla
regola nuova), `script/test-policy-funzioni-cost-v1` (due voci in più fra le economiche misurate).
Col lotto E: nuovi `config/test-email-allegato-formato-documento-v1` (18: T2, T3, il formato, l'altro verso) e
`config/test-email-log-registro-immutabile-v1` (19: T6); riscritto `config/test-email-guard-solo-bozza` (da 13 a
18: T6-bis, la D-29); adeguati, con la ragione scritta sopra, `dbops/test-vw-email-da-guardare` (la fixture fa
nascere le righe già retrodatate, non le ritocca), `config/test-fn-email-sistema` (caso 14 su una riga appena
accodata), `rls/test-rls-email-ambito-reparto-operatore` (la fixture aggancia l'allegato per il percorso vero),
`script/test-rubinetto-primo-motivo-v1` (da 80 a 82 funzioni sull'helper) e
`dbops/test-immutabilita-parla-per-prima-v1` (due funzioni in più nell'elenco chiuso).
Con la D-33: `00_schema/config/20261219-64` (via `chk_azioni_processo_livello_minimo_area`, COMMENT della colonna) e
`20_code/script/20261219-65` (`script.fn_area_consente_azione`: commento e COMMENT, regola invariata);
`script/test-permessi-tetto-area-v1` (27: il caso 2 rovesciato, il caso 3 esteso, il 7-bis nuovo) e il caso 35 di
`test-email-verbi-bozza-v1`; guida dei permessi (§3), scheda `config/manual/azioni_processo.md`, guida della mail.

Col lotto G: nuovi `config/test-email-verbi-bozza-v1` (35 con la D-33: T7, T6-ter, T9, T12, la D-31, i limiti, la conferma, la
coda, il permesso in prima riga di ogni verbo) e `config/test-email-esito-v1` (26: T8, T8-bis, T6-bis, W11, D-28,
D-17, D-18); adeguati `config/test-fn-email-sistema` (caso 9: gli stati ammessi si leggono dal pezzo comune) e
`script/test-rubinetto-primo-motivo-v1` (da 82 a 83).
Col preambolo e il lotto H: `script/test-sorgente-controparte-v1` (casi 12 e 17: il tipo senza controparte risponde
vuoto su un documento che c'è, e `E_SORG_NOT_FOUND` su uno che non c'è), `vendite/test-sorgente-testate-due-grammatiche-v1`
(caso 14: l'emittente di un documento inesistente è `E_SORG_NOT_FOUND`), `script/test-fn-codice-normalizzato-v1`
(caso 9: la firma a cinque argomenti di `fn_resolve_email_template`; sfuggito al lotto F, trovato dalla regressione).

Doc (lotto H): le guide `gestione-mail`, `documenti-e-stampe`, `sorgente-polimorfa`; le pagine `manual/` riscritte
secondo lo standard `config/email_outbox`, `email_log`, `email_allegato`, `email_template`,
`fn_resolve_email_template`, `vw_email_in_coda`; aggiornate `documenti/documenti_generati_eventi`,
`script/fn_get_sorgente_emittente_sr_id`, `script/fn_scope_email_ambito_perimetro`; nuove `config/email_formati_ammessi`,
`fn_email_chiudi_esito`, `fn_email_bozza_conferma`, `fn_email_bozza_da_documento`, `fn_email_destinatari_proposti`,
`script/fn_get_sorgente_controparte_sr_id`, `script/fn_sorgente_documento_richiesto`. ⚠️ **Debito dichiarato:** le
altre funzioni nuove del giro non hanno una pagina `manual/` (i verbi minori della bozza, i guard del lotto E, le
funzioni di visibilità del lotto D, `fn_get_sorgente_altre_parti`, `fn_sorgente_colonna_parte`): le descrive il loro
COMMENT, che la doc auto-generata pubblica.

#### 5-bis.2 La prova, e i suoi limiti

`scripts/prova_changeset.py` sullo scratch (`zeroerp_ruoli`), transazione ritirata, catalogo identico prima e
dopo. I mirror dei CSV e il giro delle automazioni del seed di primo impianto sono **simulati** con YAML di prova
(non provano il caricatore di Liquibase). Esiti del 2026-12-20, con i lotti A, B, C in testa: i tre test nuovi
verdi salvo un caso; i due estesi verdi; nessun rosso nuovo in diciotto test vicini e presidi
(`test-email-guard-solo-bozza`, i tre `rls/test-rls-email-*`, `test-fn-email-sistema`,
`test-fn-resolve-email-template`, `test-vw-email-da-guardare`, i tre del seed di primo impianto,
`test-stati-check-scrittori-v1`, `test-fk-nome-dice-cosa-porta-v1`, `test-catalogo-messaggi-errore-completo`,
`test-storico-scope-policy-v1`, `test-definer-senza-public-v1`, i due `test-delete-*-bozza`, i test dei permessi).

* ⚠️ **La prova gira da proprietario, non da applicazione.** Il caso 8 di `test-email-formati-ammessi-v1`
  (una scrittura dell'applicazione risponde 42501) è rosso sullo scratch per questo, come il gemello di
  `test-documenti-vocabolari-forma-v1`: lo giudica il runner di Tid. Per la stessa ragione i test di RLS della
  mail, già rossi sullo scratch prima del giro, non dicono niente qui.
* ⚠️ **La finestra di dev fra migrate e `ci_apply`.** Il trigger del seed di primo impianto di
  `config.email_template` si rigenera con `sorgente_tipo_id` solo al giro delle automazioni, e i trigger generati
  di `config.email_formati_ammessi` (audit, `tx_id`, padri esistenti) nascono lì. Dopo l'apply serve
  `make db-ci-apply`.
* La mutazione dei test nuovi non è stata provata esplicitamente; il rosso «prima» è il file che si interrompe
  sugli oggetti mancanti.

* ⚠️ **Lotti D e F (2026-12-20).** Con tutti i lotti scritti in testa: `test-fn-resolve-email-template` 18/18,
  `test-fn-scope-email-ambito-perimetro-v1` 24/24, `test-policy-funzioni-cost-v1` 4/4,
  `test-scope-ef-perimetro-una-volta-per-istruzione-v1` 9/9, `test-definer-senza-public-v1` 5/5. La RLS si prova
  da proprietario solo forzandola: con un YAML di prova che mette `FORCE ROW LEVEL SECURITY` sulle tre tabelle della
  mail, `rls/test-rls-email-ambito-reparto-operatore` è 34/34 e `test-email-guard-solo-bozza` 13/13. Gli altri test
  di RLS della mail (`test-rls-email-log-ambito`, `test-fn-email-sistema`, `test-vw-email-da-guardare`) con la RLS
  forzata si interrompono anche **senza** i lotti, perché le loro fixture passano da funzioni `DEFINER`: non sono
  giudicabili sullo scratch, li giudica il runner di Tid. Senza forzatura non hanno rossi nuovi.
* ⚠️ **Lotto E (2026-12-20).** Verdi: i due test nuovi (18/18, 19/19), `test-email-guard-solo-bozza` 18/18
  (prima del lotto: 10 ok e 8 rossi, cioè il rosso atteso), gli altri adeguati, e con la RLS forzata i quattro
  della mail che la reggono. Rilanciati tutti i pgTAP che nominano le tre tabelle della mail, l'helper del primo
  motivo o il trigger della chiave inesistente: nessun rosso nuovo del lotto. `test-padri-esistenti-v1` caso 6 è
  rosso per `config.email_formati_ammessi` (lotto A): il suo trigger generato nasce in `ci_apply`, come detto sopra.
* ⚠️ **Non fatto:** l'`EXPLAIN` come applicazione delle policy nuove e dell'indice dello storico (§13.1). Lo
  scratch non ha un ruolo applicativo sotto cui provarlo coi dati: resta al runner, col lettore del lotto G.
* ⚠️ **Lotti G, H e preambolo (2026-12-20).** Con tutti i trentotto changeSet in testa, eseguiti per intero:
  * verdi senza forzatura: `test-email-esito-v1` 26/26, `test-fn-email-sistema` 18/18, `test-vw-email-da-guardare`
    8/8, `test-stati-check-scrittori-v1` 17/17, `test-azioni-riga-registro-v1` 8/8,
    `test-catalogo-messaggi-errore-completo` 7/7, `test-definer-senza-public-v1` 5/5, `test-policy-funzioni-cost-v1`
    4/4, `test-rubinetto-primo-motivo-v1` 7/7, `test-sorgente-controparte-v1` 22/22,
    `test-sorgente-testate-due-grammatiche-v1` 15/15, gli altri tre che nominano la gemella, `test-fn-codice-normalizzato-v1` 12/12;
  * verdi con la RLS forzata: `test-email-verbi-bozza-v1` 34/34, `rls/test-rls-email-ambito-reparto-operatore` 34/34,
    `test-email-guard-solo-bozza` 18/18, `test-email-log-registro-immutabile-v1` 19/19,
    `test-email-allegato-formato-documento-v1` 18/18;
  * regressione: i 153 pgTAP che nominano le tabelle e i registri toccati (dopo il lotto G), e i 113 presidi di
    catalogo sulle funzioni in `dbops/` e `script/` (dopo il preambolo). Rossi non del giro: `test-clienti-garanzia-tipo-catalogo-v1`
    e `test-veste-revocata-v1`, uguali con e senza i changeSet. Rossi della finestra fra migrate e `ci_apply`:
    `test-padri-esistenti-v1` caso 6 e `test-automazione-attivo-senza-filtro-nome-v1` caso 1 (la FK
    `email_template.sorgente_tipo_id` aspetta i suoi trigger `ATTIVO`); **verdi tutti e due** simulando il giro delle
    due automazioni in coda ai changeSet.
* ⚠️ **`test-email-esito-v1` non regge la RLS forzata sullo scratch**, ed è un limite della simulazione: forzata sul
  proprietario, la RLS ferma anche `config.fn_email_esito_propaga`, che è `SECURITY DEFINER` proprio per scavalcarla.
  Su dbdev le tabelle della mail non hanno `FORCE` e sono del proprietario delle funzioni. **Resta da vedere col
  runner di Tid, come applicazione:** il job che chiude l'esito di una mail di reparto e riporta la bozza a `DRAFT`,
  col trigger del perimetro emittente sull'outbox sulla strada.
* **Cancelli (2026-12-20), verdi sui trentotto changeSet e sui pgTAP toccati:** `guardrail_forme_changeset`,
  `guardrail_comment_al_presente`, `guardrail_sql_letterali`, `guardrail_run_on_change`,
  `guardrail_timestamp_senza_fuso`, `guardrail_precondition_seed`, `guardrail_grant_ruolo_batch`,
  `guardrail_ddl_su_trigger_automazione`, `guardrail_pgtap_preambolo`, `guardrail_pgtap_testo_catalogo`; i CSV
  ricontati campo per campo. ⚠️ **Rosso atteso, del lato FE:** `scripts/check_i18n_keys.py` segnala sei chiavi dei
  formati nuovi (§7). Segnala anche nove chiavi `anagrafiche.resellers.col_*`, che non sono di questo giro.
* ⚠️ **Non provata** la mutazione dei test del lotto G; **non fatto** l'`EXPLAIN` come applicazione (lo storico per
  controparte, la superficie `vw_documenti_generati_azioni`, che chiama la check per riga).
* Le due funzioni pure nuove nominate dalle policy stanno fra le «economiche misurate» di
  `test-policy-funzioni-cost-v1`: circa 0,0019 e 0,0010 ms a chiamata su un milione di chiamate (scratch, da
  proprietario, 2026-12-20). È un fatto datato: la regola è «pura, senza letture», non il numero.

* **D-33 (2026-12-20), con i quaranta changeSet in testa:** `test-permessi-tetto-area-v1` 27/27 (senza il giro: 25
  e due rossi, i casi nuovi), `test-permessi-funzioni-risoluzione` 34/34, `test-permessi-riepilogo-aree-v1` 16/16,
  `test-fn-get-permessi-ereditati-v1` 27/27, `test-email-verbi-bozza-v1` 35/35, `test-rls-email-ambito-reparto-operatore`
  34/34, `test-email-guard-solo-bozza` 18/18, `test-email-allegato-formato-documento-v1` 18/18, `test-email-esito-v1`
  26/26; cancelli verdi sui due changeSet e sui due pgTAP. ⚠️ `config/test-porta-override-permessi-v1` è interrotto
  sullo scratch **con e senza** il giro, allo stesso punto (`E_OVERRIDE_MOTIVO_OBBLIGATORIO` in una fixture): non è
  del giro, ma legge `livello_minimo_area` e un rosso che c'era già nasconde: va guardato quando Tid lancia i pgTAP.

#### 5-bis.3 Ciò che è emerso scrivendo

* ✅ **D-33, presa da Tid il 2026-12-20: la (b).** `invia_email` non ha tetto d'area. Si toglie
  `chk_azioni_processo_livello_minimo_area` (`20261219-64`): un `livello_minimo_area` `BLOCCATO` dichiara
  un'azione **senza tetto**, e `invia_email` è seminata così. Nessuna funzione cambia nella logica: la regola
  resta `livello_area <= minimo` (`script.fn_area_consente_azione`), e con minimo `BLOCCATO` ogni livello arriva;
  il `-65` ne aggiorna commento e COMMENT. `consulta_email_tutte` resta a `TUTTO`: la D-30 parlava solo di chi
  spedisce. È un cambio al modello del tetto d'area (brief-db-permessi-tetto-area R1, 2026-10-04, vietava il
  valore perché «non vieterebbe niente»: è proprio ciò che ora serve dire), e la guida dei permessi lo racconta.
  ⚠️ ~~Tre strade: (a) resta `LETTURA`; (b) si toglie il vincolo; (c) l'azione cambia area~~: scartate la (a),
  che chiedeva a chi spedisce una fattura un livello sull'area della configurazione, e la (c), che riapriva la D-23.
* **Le due `SECURITY DEFINER` del lotto C** nascono chiuse a PUBLIC e date all'applicazione nel loro changeSet
  (`test-definer-senza-public-v1` era rosso senza).
* **`fk_email_log_outbox` non aveva un indice.** Con `RESTRICT` e col conteggio del guard serve:
  `ix_email_log_email_outbox_id`, nel `-36`.
* **I due limiti degli allegati** (`ammette_override` deciso scrivendo, W14): `true`, come i gemelli delle stampe;
  il verbo li legge per l'azienda della mail. Valori di partenza 10 MB e 10 allegati, quelli dei settings del BE.
* **Il template `INVIO_DOCUMENTO`** dichiara sei variabili: `documento_tipo`, `documento_numero`,
  `documento_data`, `controparte`, `azienda`, `operatore`. È la lista che il BE deve valorizzare (D-32): entra nel §7.
* **Il codice della D-19** è `E_DELETE_EMAIL_CON_TENTATIVI` (`CONFLITTO_STATO`), detto dopo
  `E_DELETE_DOC_NON_BOZZA`.
* **L'azione nelle policy passa da un involucro** (lotto D). Il brief scriveva
  `(SELECT script.fn_check_azione_processo(…, 'consulta_email_tutte'))` nella policy: il presidio del costo
  (`test-policy-funzioni-cost-v1`) la rifiuta, perché `fn_check_azione_processo` ha il costo predefinito e una
  policy che la nomina può farla valutare per riga. `script.fn_scope_email_consulta_tutte(p_auth_user_id)` la
  avvolge con `COST 5000`, e rende `false` dove l'azione risponde NULL.
* **`fn_scope_email_ambito` ora dice «chi VEDE»** (lotto D): la regola d'ambito oppure la consultazione
  allargata. Prima diceva una cosa sola, e vista e scrittura coincidevano. Chi la usa per decidere una
  **scrittura** sbaglia: per quello c'è `fn_scope_email_ambito_perimetro`, che le policy di scrittura chiamano.
  Lettori lato DB: nessuna funzione oltre alle policy; lato BE va censito (§7).
* **Il super admin senza azienda scelta non vede né scrive posta d'azienda** (D-15, lotto D): vale anche per le
  bozze sue. Vede e scrive `SISTEMA`, come prima. I test del BE e del FE che lo usano come «quello che vede tutto»
  cambiano esito (§7).
* **Gli allegati hanno due policy** (lotto D): quella di oggi, per ogni comando, legge il padre con la regola
  d'ambito, e quindi chi ha solo la consultazione allargata non inserisce né cancella l'allegato di un collega;
  quella nuova, `FOR SELECT`, lo lascia leggere. Il ramo del processo vale solo per gli allegati del registro.
* **Il ripiego sulla lingua `it` del template guarda anche la sorgente** (lotto F): chiesto un template in una
  lingua che non c'è, il ripiego prende la riga `it` della sorgente prima di quella generica. Le righe con reparto
  o tipo prestazione restano fuori dal ripiego, com'era.
* **Lotto E — l'allegato di un tentativo è storia, in ogni stato della bozza.** Con la D-20 non basta ritirare
  lo spostamento: la riga con `email_log_id` valorizzato non si modifica e non si toglie nemmeno quando la bozza
  torna `DRAFT` (codice suo, `E_EMAIL_ALLEGATO_DI_UN_TENTATIVO`). ⚠️ **Rompe il BE di oggi su un percorso** (§7):
  dopo un invio fallito, togliere un allegato già agganciato o premere di nuovo «invia» (che riaggancia) riceve
  il rifiuto, il secondo **dopo** che la mail è partita. Cambia per primo il DB; il BE passa alla copia.
* **Lotto E — la porta dell'aggancio era aperta su ogni riga del registro.** Il guard lasciava scrivere su un
  allegato di bozza qualunque `email_log_id`, anche quello di una mail già partita, e a bozza `DRAFT` anche
  insieme ad altre modifiche. Ora passa solo la riga **di quella bozza**, a bozza `READY`
  (`config.fn_email_log_aperto_agli_allegati`): è il percorso di oggi del BE (`update_log_outbox_link`, poi
  l'aggancio), che resta valido al primo invio.
* **Lotto E — `a05` per «allegati solo in bozza».** Con due guard di valore accanto (formato, documento), su una
  mail partita l'operatore avrebbe letto «formato non ammesso» invece di «non è più in bozza».
* **Lotto E — la check dell'allegato non dà valori.** `config.fn_check_email_allegato_documento` risponde i
  motivi nella forma del progetto, ma senza valori: del documento di un'altra azienda chi scrive non vede niente,
  e la frase non lo nomina. La stessa check serve il picker «allega documento» del FE (§12.6).
* **Lotto E — la cascata dell'id utente si riconosce dall'annidamento** (`pg_trigger_depth()`), non leggendo
  `django.auth_user`: il ruolo dei job non ha accesso a quello schema, e un lettore sul percorso di un trigger
  li romperebbe. Limite dichiarato: passa anche un trigger del database che scrivesse quelle colonne.
* **Lotto E — non fatto, e detto:** il contatore `tentativi` può scendere su una riga non finale (il guard
  giudica gli stati, non la monotonia). Non falsifica la storia di un invio concluso; allunga i tentativi.
* **Lotto G — l'autore della bozza non è un campo.** `fn_email_bozza_crea` scrive `creato_da_user_id` dall'utente
  di sessione e lo stato `DRAFT`, e rifiuta chi prova a passarli: altrimenti l'ambito `OPERATORE` si aggira.
* **Lotto G — `email_outbox.email_log_id` è l'ultimo tentativo.** Si scrive alla conferma, e resta quando la bozza
  torna `DRAFT`: è il legame che fa dire al guard di cancellazione «questa bozza ha un tentativo» (D-19).
* **Lotto G — la conferma copia tutti gli allegati della bozza**, anche dopo un fallimento: il tentativo nuovo ha le
  sue righe, quello vecchio tiene le sue (D-20). Lo stesso file può quindi essere citato da più righe: per questo
  i verbi che tolgono o annullano **rendono i percorsi** da cancellare, cioè quelli che nessuna riga cita più.
* **Lotto G — i limiti stanno nei verbi, non in un trigger** (D-26). Un trigger avrebbe fermato anche la copia sul
  registro e l'aggancio di oggi del BE. Conseguenza: finché il BE inserisce gli allegati da sé, i limiti del DB non
  lo fermano; restano i suoi settings.
* **Lotto G — un parametro in più**, `email_invio_attesa_minuti` (id 77): il tempo riservato alla conferma (D-21).
  Dieci minuti, con override per azienda. Il presidio della coda guarda «dovuta da più di un'ora»: il termine deve
  restare sotto quell'ora, e il parametro oggi non ha un tetto.
* **Lotto G — l'ordine dei rifiuti di `fn_chiudi_email_sistema` cambia.** Prima giudicava lo stato, poi la riga; ora
  la riga (non trovata, non di sistema) e poi lo stato, che sta nel pezzo comune. Gli stessi codici, nessun lettore
  DB dell'ordine; nel BE la chiama solo `email_repository.update_log_stato`, che non distingue i due.
* **Lotto G — `E_EMAIL_LOG_NOT_FOUND` riusato** dal verbo dell'esito: il BE lo aveva già, e la nota del catalogo
  ora dice che lo solleva anche il database. Lo stesso per altri cinque codici della bozza.
* **Lotto G — una superficie nuova per l'azione di riga**, `documenti.vw_documenti_generati_azioni`: i documenti
  generati non ne avevano una. `security_invoker`, sola lettura; chiama la check per riga.
* **Lotto G — `fn_email_destinatari_proposti` è `VOLATILE`**, perché lo sono `fn_get_contatti` e
  `fn_get_contatto_default` che compone. È una lettura: lo dice il COMMENT.
* **Lotto G — il presidio degli stati.** Sei dichiarazioni «stato senza scrittore» (`email_outbox.stato`
  `CANCELLED`, `READY`, `SENT`, `SIMULATA`; `documenti_generati_eventi.esito` `KO`, `WARN`) ora hanno uno scrittore
  nel database: il presidio le dà per estinte, e il `-61` le toglie.
* **Il preambolo comune — due differenze dalla nota in testa.**
  * *L'ordine dei rifiuti.* Il BB giudica tipo, chiave e documento **prima** della colonna della parte. Prima un
    tipo senza controparte rispondeva vuoto senza cercare il documento, e una tabella senza colonne d'emittente
    dava `E_SORG_CONF` anche su un documento inesistente. Ora di un documento che non esiste si dice
    `E_SORG_NOT_FOUND` in ogni caso. I chiamanti del giro passano sempre documenti veri (`documenti_generati` ha il
    guard della provenienza). I casi 12 e 17 di `test-sorgente-controparte-v1` sono riscritti di conseguenza.
  * *I numeri.* La gemella non è più il `-62` del solo commento: il BB è il `-62`, la gemella sul BB il `-63`.
    I `-28` e `-29` non hanno una preCondition sul BB: sono `plpgsql`, il nome si risolve alla chiamata, e fra
    cartelle l'ordine dei changeSet non è quello dei numeri.
  * Il BB è `INVOKER` e prende il nome di chi chiede (`p_chi`), che finisce nel registro degli errori.
* **I cancelli del pre-commit, passati a fine giro su tutti i trentotto changeSet e sui pgTAP (2026-12-20),** hanno
  trovato tre difetti dei lotti precedenti, corretti nei file (nessuno applicato) e riprovati:
  * `-43` (lotto D): le due funzioni d'ambito ricreate coi tipi nudi al posto dei `%TYPE` della revisione
    precedente. Firma ri-ancorata; l'identità non cambia.
  * `-46` (lotto E): `config.fn_email_log_aperto_agli_allegati` è `BEGIN ATOMIC` e stava nello stesso blocco `sql:`
    delle altre istruzioni. Ora ha il suo blocco.
  * `test-email-verbi-bozza-v1` e `test-email-esito-v1` (lotto G) non mettevano i vincoli a `IMMEDIATE`. Il primo
    girava con **tutti** i vincoli differiti per tenere in piedi la stampa senza file: ora differisce quel solo
    vincolo.
  ⚠️ I cancelli vanno passati lotto per lotto, non alla fine: qui tre lotti erano «chiusi» con una forma che il
  pre-commit avrebbe rifiutato.
* **Lotto F, trovato dalla regressione del lotto H:** `script/test-fn-codice-normalizzato-v1` nominava la firma a
  quattro argomenti di `fn_resolve_email_template` come `regprocedure`. La firma a quattro argomenti resta
  **chiamabile** (il quinto ha un default), ma non è più l'identità della funzione: va in §4 e in §7.
* **Una fixture nuova**, `dbops.fn_pgtap_crea_stampa`: la stampa di un documento serviva a più test del giro (T2,
  T3, T4, T7, T8) e in cinque file esistenti è ricopiata a mano. Quelle copie non sono state toccate: debito
  dichiarato, fuori da questo giro.
* **Dopo l'apply: il rubinetto degli accumulatori della CI** (2026-12-20, `scripts/codici-errore-baseline.sh`, nella
  CI di `ci-validate`). Rosso su `E_VALIDAZIONE`, «famiglia nuova: ENUM»: la guardia dell'ambito di
  `config.fn_email_bozza_da_documento` (`-60`) diceva lo stesso codice per l'ambito che manca e per l'ambito che c'è
  ma non è di un documento (`SISTEMA`). ✅ Deciso da Tid lo stesso giorno: la guardia si spezza col codice nuovo.
  `20261220-15` (`20_code/config`): `p_ambito IS NULL` resta `E_VALIDAZIONE`; il valore fuori da `REPARTO`/`OPERATORE`
  è `E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO`, **TECNICO** come `E_EMAIL_LOG_DI_SISTEMA` (l'ambito non lo sceglie una
  persona: un valore sbagliato è un difetto del chiamante), messaggio 1736 con l'ambito nella frase. Corpo da `-60`,
  uguale al vivo di dbdev. Il caso 10 di `test-email-verbi-bozza-v1` asserisce le due strade; la pagina `manual/`
  elenca i due codici; la baseline prende la sola riga del codice nuovo (`ENUM`, 1 punto), senza `--update`.
  Prova sullo scratch, coi CSV simulati dal file: il caso 10 rosso senza e verde con; il 17 rosso in tutte e due le
  corse, perché da owner la RLS non c'è (test di perimetro); `test-email-esito-v1` e `test-rubinetto-primo-motivo-v1`
  verdi e invariati. La vista del rubinetto nella stessa transazione: `E_VALIDAZIONE` torna `PARAMETRO`, il codice
  nuovo nasce con `ENUM` solo. Al BE: §7, il codice nuovo.

### Lotto A — Cataloghi e vocabolari (`80_data` dai CSV, `00_schema` per i `CHECK`)

* `config.azioni_processo`: `invia_email`, `consulta_email_tutte`, area `config`, non pericolose (analisi §4.2,
  §4.3). L'area è `config` (D-23); `consulta_email_tutte` nasce, dentro l'azienda scelta (D-15a).
  ✅ D-33 (2026-12-20): `invia_email` ha minimo d'area `BLOCCATO`, cioè nessun tetto; `consulta_email_tutte` `TUTTO`.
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

⚠️ **Dal lotto E (2026-12-20), ciò che cambia sotto il BE di oggi all'apply.** Cambia per primo il DB.

* **Il secondo invio dopo un fallimento è rifiutato** finché `copy_allegati_to_log` sposta: l'`UPDATE` di
  `email_log_id` su allegati già agganciati dà `E_EMAIL_ALLEGATO_DI_UN_TENTATIVO`, e oggi arriva dopo lo SMTP.
  Percorso: `email_outbox_service.confirm_and_send` → `email_repository.copy_allegati_to_log`. Con la copia
  (righe nuove col solo `email_log_id`, sulla riga `PENDING` mai tentata) passa.
* **Un allegato già agganciato non si toglie**, nemmeno a bozza `DRAFT`: `delete_allegato` e
  `delete_allegati_by_outbox` su quelle righe ricevono lo stesso codice. `_delete_file` non cancella il file.
* **Il registro**: `update_log_stato` su una riga con esito finale dà `E_EMAIL_LOG_ESITO_CHIUSO`; ogni `UPDATE`
  di altre colonne e ogni `DELETE` danno `E_EMAIL_LOG_IMMUTABILE` e `E_EMAIL_LOG_DELETE_VIETATA`. Vanno censiti
  i test Django che ritoccano o cancellano righe di `config.email_log` per costruire una fixture.
* **Il formato**: un `mime_type` fuori da `config.email_formati_ammessi` dà `E_EMAIL_FORMATO_NON_AMMESSO` dal DB,
  qualunque cosa dica `ALLOWED_MIME_TYPES`.
* **Sette codici nuovi** da mappare (classe nel catalogo): `E_EMAIL_ALLEGATO_DI_UN_TENTATIVO`,
  `E_EMAIL_FORMATO_NON_AMMESSO`, `E_EMAIL_ALLEGATO_ALTRA_AZIENDA`, `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE`,
  `E_EMAIL_LOG_IMMUTABILE`, `E_EMAIL_LOG_ESITO_CHIUSO`, `E_EMAIL_LOG_DELETE_VIETATA`; più
  `E_DELETE_EMAIL_CON_TENTATIVI` del lotto B.
* Dai lotti D e F: `fn_scope_email_ambito` ora dice «chi vede» (comprende la consultazione allargata): chi la
  usa per decidere una scrittura va censito; il super admin senza azienda scelta non vede né scrive posta
  d'azienda, e i test che lo usano come «quello che vede tutto» cambiano; `fn_resolve_email_template` prende un
  quinto argomento facoltativo, la sorgente; il template `INVIO_DOCUMENTO` aspetta sei variabili
  (`documento_tipo`, `documento_numero`, `documento_data`, `controparte`, `azienda`, `operatore`).

⚠️ **Dal lotto G e dal preambolo (2026-12-20): i verbi ci sono, e questo è l'elenco di ciò che li aspetta.** I nomi
dei metodi sono quelli letti nel BE il 2026-12-20 (`email_repository.py`, `email_outbox_service.py`,
`email_service.py`, `send_pending_emails.py`).

| Oggi nel BE | Diventa | Note |
| --- | --- | --- |
| `create_outbox` | `config.fn_email_bozza_crea(p_dati jsonb)` | l'ambito è obbligatorio; stato e autore li scrive il verbo, e passarli è un rifiuto |
| `update_outbox` | `config.fn_email_bozza_modifica(id, p_dati)` | solo `destinatario`, `destinatari_cc`, `oggetto`, `corpo_html`, `corpo_testo`; un destinatario vuoto diventa NULL |
| `create_allegato` (upload) | `config.fn_email_bozza_allega_file(outbox, nome, mime, bytes, path)` | formato e limiti li giudica il DB; il file lo scrive prima il BE, e se il verbo rifiuta lo cancella |
| — (nuovo) | `config.fn_email_bozza_allega_documento(outbox, documento_generato_file_id)` | il picker «allega documento»; idempotente |
| `delete_allegato` | `config.fn_email_bozza_togli_allegato(allegato_id)` → percorso o NULL | il BE cancella il file **solo** se il verbo rende un percorso |
| `update_outbox_stato` (annulla), `delete_allegati_by_outbox` | `config.fn_email_bozza_annulla(id)` → percorsi | idem: si cancellano i soli percorsi resi |
| `confirm_and_send`: `insert_log`, `update_log_outbox_link`, `copy_allegati_to_log`, `update_outbox_stato` | `config.fn_email_bozza_conferma(id)` → id del registro | un passo solo; poi il BE spedisce quella riga e chiude l'esito |
| `update_log_stato` sulle mail d'azienda, e la chiusura dell'outbox in `confirm_and_send` | `config.fn_email_chiudi_esito(id, stato, errore, inviato_at, account)` | anche dal job; chiude la bozza e scrive l'evento sul documento. Per `SISTEMA` resta `fn_chiudi_email_sistema` |
| — (nuovo) | `config.fn_email_bozza_da_documento(documento, ambito, oggetto, corpo_html, corpo_testo, template, contesto)` | la rotta `da-documento`: il BE risolve `INVIO_DOCUMENTO` con la sorgente (lotto F), rende le sei variabili e passa oggetto e corpo (D-32) |
| — (nuovo) | `config.fn_email_destinatari_proposti(documento)` | lettura, per il campo destinatario del drawer |

* **La capability di riga** (§12.5): `documenti.vw_documenti_generati_azioni` dà, per `documento_generato_id`,
  `invia_email_blocco_reason` e `invia_email_blocco_reason_key`. Le chiavi i18n nuove:
  `documenti.generati.invia_email_reason.azienda_non_scelta` e `…senza_file`. L'azione è la riga 28 di
  `config.azioni_riga` (`INVIA_EMAIL_DOCUMENTO`). Il permesso `invia_email` non è un motivo: nasconde l'azione.
* **Sette codici nuovi del lotto G** da mappare (classe nel catalogo): `E_EMAIL_LOG_DI_SISTEMA`,
  `E_EMAIL_BOZZA_SENZA_DESTINATARIO`, `E_EMAIL_ALLEGATO_TROPPO_GRANDE`, `E_EMAIL_FILE_STAMPA_NON_TROVATO`,
  `E_EMAIL_AZIENDA_NON_SCELTA`, `E_EMAIL_DOCUMENTO_SENZA_FILE`, `E_EMAIL_DOCUMENTO_NON_TROVATO`. E sei che il BE
  ha già e che ora arrivano anche dal DB: `E_EMAIL_BOZZA_NOT_FOUND`, `E_EMAIL_NON_BOZZA`,
  `E_EMAIL_ALLEGATO_NOT_FOUND`, `E_EMAIL_ACCOUNT_NON_CONFIGURATO`, `E_EMAIL_ALLEGATI_LIMITE`, `E_EMAIL_LOG_NOT_FOUND`.
* **Un codice nuovo dopo l'apply (`20261220-15`, 2026-12-20):** `E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO`, classe
  `TECNICO`, sollevato da `config.fn_email_bozza_da_documento` quando l'ambito non è `REPARTO` né `OPERATORE`.
  La policy generata (`backend/apps/core/services/error_policies_generated.py`, dal suo generatore) e il ripiego in
  `backend/apps/core/services/error_messages_fallback.py` (✅ tutti e due fatti il 2026-12-20 notte dal giro BE/FE del
  reseller, che ha rigenerato il modulo: [brief-db-reseller](brief-db-reseller.md) §6.6.9; da committare). L'ambito mancante resta `E_VALIDAZIONE`. La rotta
  `da-documento` passa solo `REPARTO` o `OPERATORE`.
* **Sei chiavi i18n da aggiungere ai locales** (`frontend/src/locales/it.json` ed `en.json`, sotto
  `config.formati_file`, dove ci sono già `png`, `jpeg`, `svg`, `webp`, `gif`, `pdf`, `css`): `docx`, `doc`, `xlsx`,
  `xls`, `txt`, `csv`. Sono le `etichetta_key` delle righe 8 … 13 di `config/formati_file.csv` (lotto A). Finché
  mancano, `scripts/check_i18n_keys.py` è rosso, e lo è il pre-commit su un commit che tocca quel CSV.
* **Il tempo riservato** (`email_invio_attesa_minuti`, 10 minuti): dopo `fn_email_bozza_conferma` il BE ha quel tempo
  per spedire e chiudere l'esito; oltre, la riga la prende il job. Uno SMTP più lento di così va gestito, o la mail
  parte due volte.
* **`E_SORG_EMITTENTE_NON_RISOLTO` non copre più il documento inesistente**: `fn_get_sorgente_emittente_sr_id` su un
  documento che non c'è risponde `E_SORG_NOT_FOUND`. Censito nel BE il 2026-12-20: il codice compare solo nei file
  generati (`error_policies_generated.py`, `error_messages_fallback.py`); da confermare che nessun test Django
  conti su quel codice per il documento inesistente.
* **`fn_resolve_email_template`**: la chiamata a quattro argomenti resta valida; chi la nomina per firma (un test,
  una `regprocedure`) la trova con cinque.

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
* **Con la D-33: un'azione può non avere un tetto d'area** (`livello_minimo_area = 'BLOCCATO'`, oggi la sola
  `invia_email`). Il DB cambia per primo e il BE/FE di oggi **non si rompe**: i lettori confrontano, non elencano i
  valori. Elenco chiuso dei lettori di `livello_minimo_area` (censiti il 2026-12-20):
  * `backend/apps/amm_software/db/amm_software_repository.py`: la lettura del profilo del reparto chiama
    `script.fn_area_consente_azione` (giusta da sola); i permessi effettivi e la lista delle azioni rendono il valore
    come testo, che ora può essere `BLOCCATO`. Niente da cambiare; i commenti che dicono «il tetto d'area
    dell'azione» restano veri.
  * `backend/apps/core/api/me_view.py`: solo la descrizione dello schema, vera anche ora.
  * `frontend/src/amministrazione/tettoArea.js`: la copia dichiarata della regola confronta i ranghi, e con minimo
    `BLOCCATO` risponde già «consente». ⚠️ `tettoArea.spec.js` riproduce il caso 3 del pgTAP, che è cresciuto di tre
    esiti (`BLOCCATO`/`BLOCCATO` sì, `TUTTO`/`BLOCCATO` sì, `NULL`/`BLOCCATO` no): va riallineato.
  * `OperatorePermessiTab.vue`, `RepartoProfiloEditor.vue`: mostrano il minimo solo nella frase «limitata
    dall'area», che per un'azione senza tetto non compare mai. Da decidere lato FE se dire a video che l'azione
    «non dipende dal livello dell'area»: oggi l'admin non lo vede.
  * Dati, non codice: `invia_email` va abilitata nei profili di chi spedisce; nessun profilo deve più aprire l'area
    della configurazione per questo.
* Le pagine `manual/` del BE: analisi §7.

### 7-bis. Il giro BE/FE — preso in carico il 2026-12-20

* ⭐ **Il flag `multi_emittente` della lista `config.email_log` resta `t`** (Tid, 2026-12-20, scelta (a)). Con la D-15
  il super admin senza azienda scelta riceve dal DB le sole mail `SISTEMA`: la stessa lista, senza azienda, è la
  «vista delle mail di sistema» della D-15b, e la schermata dice «scegli un'azienda per la posta d'azienda». Scartata
  la (b), il flag a `f`: la lista si sarebbe chiusa con 422 anche sulle mail di sistema. Nessuna richiesta al DB.
* Il piano, a blocchi: (1) repository sui verbi, nessuna scrittura diretta su outbox, allegati e registro d'azienda;
  (2) service: conferma → spedizione della riga del registro → `fn_email_chiudi_esito`, una sede con il job; gli
  allegati `DOCUMENTO` dallo storage dei documenti; ritirati `ALLOWED_MIME_TYPES` e i due settings dei limiti;
  (3) view: scritture su `invia_email`, letture con `skip_area_check`; `da-documento`, destinatari proposti,
  dettaglio del registro, filtri dello storico; (4) la capability nella lista dei documenti generati; (5) codici
  d'errore; (6) test e doc. Poi il giro FE.
* ⛔ **Richiesta al team DB — la data del documento** (Tid, 2026-12-20). Il template `INVIO_DOCUMENTO` scrive
  «del {{documento_data}}», ma nessuna fonte dichiarata dà la data di un documento qualunque: `config.sorgenti`
  dichiara il numero (`label_selector`, reso da `script.fn_sorgente_documento` come `documento_numero`), non la data.
  Si chiede la gemella: una colonna di catalogo per la data (per esempio `data_selector`, valorizzata per ogni tipo
  che si stampa) e `script.fn_sorgente_documento` che rende anche `documento_data`, con la stessa regola del numero
  (NULL se il catalogo non la dichiara; la riga intera cade se la dichiara e la colonna non c'è). Scartate: lo
  snapshot della stampa (`context_json` non ha una forma comune: un contratto nuovo su ogni context builder) e la
  data della stampa (`generato_at` è quando si è stampato, non la data del documento).
  Il BE legge tipo (`config.sorgenti.etichetta`) e numero da lì già oggi; finché la data non arriva, la rotta
  `da-documento` lascia `{{documento_data}}` scritto com'è nella bozza (`render_template` non tocca una variabile
  senza valore), e l'operatore lo vede prima di confermare. **Chi cambia per primo: il DB**; il BE aggiunge la colonna alla lettura.
* ✅ **Giro BE fatto** (2026-12-20, committato in `637e6dbbe`). I sei blocchi del piano sono nel codice: repository sui verbi
  (`EmailRepository.bozza_*`, `destinatari_proposti`, `dati_invio_documento`), `EmailOutboxService` riscritto,
  `spedisci_riga_registro` sede unica di conferma e job, BB `contenuto_allegato`, view con `invia_email` e letture
  `skip_area_check`, rotte `bozze/da-documento/`, `destinatari-proposti/`, `outbox/{id}/allegati/documento/`,
  `log/{id}/`, filtri dello storico e «solo le mie», capability `invia_email_blocco_reason` nella lista delle
  stampe, 15 codici con policy e ripieghi. Test dei moduli toccati verdi su DB vero; doc in `api_email.md`,
  `api_documenti_per_sorgente.md` e nelle guide gestione-mail e documenti-e-stampe.
* ⭐ **Due scelte del giro FE** (Tid, 2026-12-20). (1) **Il corpo si modifica come testo semplice**: una textarea
  col testo ricavato dall'HTML del template (paragrafi = righe vuote, a capo = a capo); al salvataggio il FE riscrive
  l'HTML dal testo e manda tutte e due le forme. Scartati l'editor ricco (una dipendenza nuova, Quill) e il corpo
  fisso. (2) **Il picker «allega documento» offre le altre stampe dello stesso documento**, con i loro file: la lista
  delle stampe che c'è già, in modo scelta. Stessa azienda e stessa controparte per costruzione (le controlla
  comunque il DB).
* ✅ **Giro FE fatto** (2026-12-20, committato in `637e6dbbe`). Il drawer di composizione `EmailDocumentoDrawer` («Invia per
  email» nel kebab della lista delle stampe, nascosto senza `invia_email`, spento col motivo del registro
  `INVIA_EMAIL_DOCUMENTO`): bozza alla nascita, proposti come A/CC, testo semplice, avviso sui `{{campi}}` non resi,
  allegati dal disco e dalle altre stampe del documento, invio con l'esito (SENT, SIMULATA, READY «in invio»),
  uscita che annulla. Lo storico in tre punti, sulla stessa lista del registro: scheda «Email» del dialog delle
  stampe di un documento, «Email inviate» nel kebab della lista clienti, Strumenti › Email con «Solo le mie»;
  il dettaglio della mail (`GET /core/email/log/{id}/`); l'avviso «scegli un'azienda» al super admin senza
  azienda. Chiavi i18n (formati, motivi, schermate), `tettoArea.spec.js` riallineato al caso 3 del pgTAP.
  Spec: `EmailDocumentoDrawer` (6), `corpoEmail` (6); lint, guardie, build e i test dei domini toccati verdi.
* ✅ **Due scelte di posto fatte nel giro FE**, confermate da Tid il 2026-12-20. (1) Lo storico del documento sta nel **dialog
  delle stampe** (seconda scheda «Email»), non in una scheda di ogni drawer di vendita come scriveva l'analisi
  §6.3: è il punto da cui ogni documento arriva alle sue stampe, una sede per tutti. (2) Lo storico della
  controparte si apre dal **kebab della lista clienti** («Email inviate», un drawer), non da una scheda del
  `ClienteDrawer`, che oggi non ha schede.
* ⛔ **Corretto nel giro BE: il default dell'ambito della rotta `da-documento` è `REPARTO`** (D-2 dell'analisi),
  non `OPERATORE` come l'aveva scritto il giro BE dello stesso giorno. Presidio: il test 9 di
  `test_email_e_permessi_codici_mirati`.
* ⛔ **Richiesta al team DB — l'ambito in composizione** (2026-12-20). D-2 vuole «`OPERATORE` a scelta alla
  composizione», ma la bozza nasce all'apertura del drawer e `config.fn_email_bozza_modifica` non ammette
  `ambito`. Si chiede che il verbo lo ammetta (`REPARTO`/`OPERATORE`, il reparto ricavato come alla nascita,
  e `REPARTO` per chi non ha un reparto rifiutato o reso `OPERATORE` con la stessa regola). **Chi cambia per
  primo: il DB**; poi il drawer offre la scelta (nessun cambio BE: la PATCH passa intera al verbo).
* ⭐ **Il filtro dello storico per documento prende il codice del tipo** (`sorgente_codice`, il
  `config.sorgenti.codice_interno`), non l'id (`sorgente_tipo_id`): il FE conosce i codici (`SORGENTE_CODES`), e un
  id numerico nel FE è un id cablato. Un codice sconosciuto è un 400 sul campo.
* ✅ **`/verifica` del giro BE/FE** (2026-12-20, sessione di revisione, committata col giro in `637e6dbbe`). Corretto:
  * *Costo.* Il filtro dello storico per documento confrontava la chiave dentro la query con `IS NOT DISTINCT
    FROM` sulle due colonne, che non usa un indice: l'`EXISTS` scorreva tutte le stampe del tipo. Ora la chiave si
    risolve prima (BB `DocumentiRepository.chiave_sorgente`) e si confronta per uguaglianza sulla sola colonna
    valorizzata. `EXPLAIN` come applicazione: `ix_documenti_generati_sorgente_uid`. Gli altri due piani nuovi
    (storico per controparte su `ix_email_log_soggetto_ruolo_inviato`; capability innestata sopra la pagina,
    per chiave primaria) erano già giusti.
  * *Copia di un BB.* `EmailRepository.sorgente_tipo_id_da_codice` rifaceva `SorgentiRepository.get_sorgente_attiva`:
    tolta. Un codice di sorgente **spenta** è ora un 400 sul campo come quello sconosciuto.
  * *Il drawer.* La risposta della nascita arrivata a drawer chiuso, o dopo un cambio di stampa, restava in mano al
    componente: alla riapertura su un'altra stampa si componeva la mail del documento di prima. Ora quella bozza si
    annulla. La bozza tornata `DRAFT` dall'invio (tentativi finiti, D-28) era detta «in invio»: ora è un errore, e
    il drawer resta aperto (chiave `documenti.email.esito_fallita`).
  * *Il testo.* `testoDaHtml` portava nel testo da modificare il contenuto di uno `<style>` del template, e
    sollevava su un'entità numerica fuori da Unicode. Il dettaglio della mail poteva mostrare la risposta di una
    lettura precedente.
  * *Regola del 2* (ok Tid): `usePostaSenzaAzienda` (l'avviso «scegli un'azienda», era in due liste) e le classi
    `app-elenco-voci` (l'elenco dei file, era in tre `<style scoped>`), nei cataloghi.
  * *Test in più.* I filtri della rotta dello storico (codice del tipo, coppia tipo e chiave, «solo le mie»); sul DB
    vero il primo invio fallito che lascia la bozza `READY` e rifiuta un secondo «invia» (W1, D-28 dal percorso
    del BE); gli spec 7, 8, 9 del drawer. ⚠️ Presidio di sola forma, dichiarato: il filtro dello storico per un tipo
    con chiave `id` (il mondo di prova ha un preventivo, chiave `uid`).
  * *Guide* (`scripts/guide_coinvolte.py` sui file di codice del giro, 32 guide): `gestione-mail` **indietro** di una
    riga (l'invio fallito a video), aggiornata; `documenti-e-stampe` e `sorgente-polimorfa` **coerenti**; le altre
    entrano per oggetti generici (soggetti, clienti, emittenti) e il giro non ne tocca il modello.
  * ⚠️ **Non provato:** il job vero (`send_pending_emails`) che chiude l'esito di una mail di reparto come
    applicazione (§5-bis.2); il drawer in un browser.
* ⏭️ **Resta**: la data del documento (richiesta al DB qui sopra) e l'ambito in composizione (idem).

### 7-ter. Le due richieste del §7-bis, analizzate dalla sessione DB — 2026-12-20

Letto sul catalogo di dbdev (`pg_get_functiondef`, `pg_depend`, `prosrc`) e, per i lettori, sul codice BE in sola
lettura. Le scelte qui sotto le ha accolte Tid, come proposte, il 2026-12-21; il giro scritto è nel §7-ter.3.

**Guide** (`scripts/guide_coinvolte.py --oggetti config.sorgenti script.fn_sorgente_documento
config.fn_email_bozza_modifica config.fn_email_bozza_crea config.email_outbox`, 7 guide):
[gestione-mail](../../../guide/gestione-mail.md) **indietro** su tutte e due (dice che la data «il catalogo non la
dichiara ancora» e che «la bozza non cambia ambito dopo la nascita»): si aggiorna nel giro.
[sorgente-polimorfa](../../../guide/sorgente-polimorfa.md) **indietro**: il BB rende id, uid e numero, non la data; si
aggiorna nel giro. Le altre cinque (automazione-db, fatturazione, gestione-commesse, gestione-pratiche,
modello-documento-di-vendita) entrano per `config.sorgenti` e il giro non ne tocca il modello: **coerenti**.

#### 7-ter.1 La data del documento

> ⚠️ **Riscritto il 2026-12-21** dopo la domanda di Tid: «all'offerta manca la data?». Nella prima stesura (2026-12-20)
> D-34 ammetteva una colonna `timestamptz`, convertita nel giorno dell'azienda con `script.fn_giorno_operativo`, per
> dare all'offerta la sua `data_emissione`. Scartato: il difetto è dell'offerta, non del catalogo (D-40). Con
> l'offerta allineata, ogni data dichiarata è un `date`, e la conversione col fuso non serve più.

**Il fatto.** Preventivo, contratto, ordine, bolla e fattura hanno la data del documento: `data date NOT NULL
DEFAULT script.fn_data_operativa()`, e la revisione del preventivo nasce con la data del giorno. L'offerta no: ha solo
gli istanti dei passaggi di stato (`data_emissione`, `data_accettazione`, `data_rifiuto`, `data_annullamento`,
`timestamptz`, NULL finché il passaggio non c'è), e la sua stampa mostra `offerta.data_emissione`. È nata così con
l'analisi DB dell'offerta (`work-done/2026/analisi-offerta-commerciale-db.md`): nessuna decisione la dice voluta. Un
istante di passaggio non è la data del documento.

* **D-40 (accolta, 2026-12-21)** — **l'offerta prende la data del documento, come gli altri**: `vendite.offerte_commerciali.data
  date NOT NULL DEFAULT script.fn_data_operativa()`. La revisione nasce con la data del giorno, come quella del
  preventivo. Le offerte che ci sono prendono il giorno operativo di `data_emissione`, se emesse, altrimenti di
  `data_insert`. `data_emissione` resta com'è: è l'istante dell'emissione, non la data. Ricadute BE/FE: la data nel
  form, nella lista e nel dettaglio dell'offerta, e il contesto della stampa (`offerta.data`). Il modello di stampa
  dell'offerta e le copie degli emittenti passano a `offerta.data` in un secondo tempo, dopo il builder: fino ad
  allora stampano `data_emissione` come oggi.
* **D-34 (accolta, 2026-12-21)** — `config.sorgenti.data_selector`, `varchar(63)` nullable, coi `CHECK` di forma della gemella
  (identificatore; solo sotto una `target_table`). La colonna dichiarata è un `date`. Colonna assente o di un altro
  tipo = difetto di catalogo: cade la riga intera, come per l'etichetta.
* **D-35 (accolta, 2026-12-21)** — i valori nel CSV:

  | Tipo | Colonna |
  | --- | --- |
  | `PREVENTIVO`, `CONTRATTO`, `ORDINE_VENDITA`, `DDT_VENDITA`, `FATTURA`, `RESO_VENDITA`, `ORDINE_ACQUISTO`, `DDT_ACQUISTO`, `INVENTARIO`, `RETTIFICA`, `TRASFERIMENTO`, `OFFERTA_COMMERCIALE` (D-40) | `data` |
  | `COMMESSA` | `data_apertura` |
  | `RICEVUTA` | `data_emissione` (un `date`) |
  | `DISTINTA_INCASSO` | `data_contabile` (accolta; ha anche `data_registrazione` e `data_conferma`) |
  | `EVENTO_ASSET` | NULL: un evento interno, con un istante (`data_evento`) e non una data di documento |
  | `ATTIVITA_CONSUMI` | NULL: non ha una data sua, ha un periodo |
  | `EMAIL` | NULL: la data della mail è l'invio, e la bozza non ce l'ha |

> **Com'è andata (2026-12-21):** le firme cresciute sono due, non tre; vedi §7-ter.3.

**La forma, senza scelte.** Tre firme di ritorno crescono in coda, quindi `DROP` + `CREATE` (linee-guida-sql §5f):
`config.fn_sorgente_livelli` (+ `data_selector`, + `documento_data_tipo regtype`, NULL se la colonna non c'è),
`script.fn_sorgente_documento` (+ `documento_data date`), `script.fn_sorgente_documento_da_chiave` (+
`documento_data`; è `BEGIN ATOMIC` sopra la precedente, si toglie e si ricrea nello stesso changeSet). Lettori al
2026-12-20: nel DB 10 funzioni chiamano `fn_sorgente_documento` e 6 `fn_sorgente_livelli`, **tutte per nome di
colonna**; nel BE `resi_repository.get_stato_e_ddt_origine` e `email_repository.dati_invio_documento`, per nome.
Nessuno si rompe. Presidi: `config/test-sorgenti-livelli-v1`, `script/test-sorgente-documento-e-chiave-v1`, e
`config/test-grammatica-catalogo-sorgenti-entita-v1` per il seed (la colonna esiste ed è `date`).
Al BE: `documento_data` in `dati_invio_documento`, e il formato con cui la scrive nel testo.

#### 7-ter.2 L'ambito in composizione

**I fatti.** Oggi l'ambito decide tre colonne insieme: `ambito`, `unita_organizzativa_id` (il reparto, per
`REPARTO`) e `email_account_id` (`config.fn_resolve_email_account` sul reparto, o l'account di sistema). Alla nascita
le ricava `fn_email_bozza_da_documento`, dall'utente che chiama. La policy `rls_email_outbox_ambito` fa vedere e
scrivere una bozza `REPARTO` a chi è di quel reparto, una `OPERATORE` solo al suo autore (`creato_da_user_id`), in
`USING` e in `WITH CHECK`.

* **D-36 (accolta, 2026-12-21)** — **l'ambito lo cambia solo l'autore della bozza.** Un collega di reparto che la passa a
  personale la farebbe dell'autore e la perderebbe: oggi lo fermerebbe la `WITH CHECK` con un 42501 grezzo. Il
  verbo lo rifiuta prima, con un codice nuovo (`E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE`). Con l'autore che chiama, «il
  reparto ricavato come alla nascita» è il suo.
* **D-37 (accolta, 2026-12-21)** — **chi non ha un reparto e chiede `REPARTO` la riceve `OPERATORE`**, con la regola della
  nascita, e non un rifiuto: una domanda, una risposta. La regola passa in un BB (regola del 2:
  `fn_email_bozza_da_documento` e il verbo di modifica), che dato utente e ambito chiesto rende ambito, reparto e
  account. Il drawer rilegge la bozza e mostra l'ambito vero.
  *Alternativa:* il rifiuto in modifica; la nascita resta col ripiego.
* **D-38 (accolta, 2026-12-21)** — **l'account segue l'ambito**: al cambio si ricalcola come alla nascita (reparto → il suo
  account o quello di sistema; personale → quello di sistema). Ambito uguale a quello di prima: niente si muove.
* **D-39 (accolta, 2026-12-21)** — **si sceglie fra `REPARTO` e `OPERATORE`.** Un `SISTEMA` chiesto, o una bozza `SISTEMA` da
  cambiare, è rifiutato. Il codice di oggi (`E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO`) dice «la mail di un documento»,
  mentre il verbo di modifica vale per ogni bozza: proposto un codice generico (`E_EMAIL_BOZZA_AMBITO_NON_AMMESSO`),
  che usano tutti e due i verbi, ritirando quello del documento; oppure il codice di oggi riscritto nel testo.
  Il BE ha già quel codice nella tassonomia (§7): la scelta gli cambia un nome.

Al BE: niente per la PATCH (passa intera al verbo); i codici nuovi in policy e ripieghi. Al FE: la scelta nel
drawer, e la bozza riletta dopo la modifica.

#### 7-ter.3 Il giro scritto — 2026-12-21

**Applicato il 2026-12-21** (Tid: migrazione, pgTAP verdi, doc auto-generata rigenerata). Prima dell'apply, provato con
`scripts/prova_changeset.py` sullo scratch (`zeroerp_ruoli`), tutto in `ROLLBACK`.

| ChangeSet | Che cosa |
| --- | --- |
| `20261220-16` | `vendite.offerte_commerciali.data`, nuda: un default nell'`ADD COLUMN` leggerebbe il fuso prima del suo seed |
| `-17` | i valori delle offerte esistenti: giorno operativo di `data_emissione`, senza emissione di `data_insert` |
| `-18` | `DEFAULT script.fn_data_operativa()` e `NOT NULL` |
| `-19` | `data` nel lucchetto fuori bozza (`E_DOC_IDENTITA_FUORI_BOZZA`). Dopo il `-17`: le offerte emesse lo rifiuterebbero |
| `-20` | `data` in coda a `vendite.vw_offerte_commerciali_lista` |
| `-21` | `vendite.vw_dash_fatturazione_offerte`: `data_riferimento` è la data dell'offerta, come nel preventivo |
| `-22` | `config.sorgenti.data_selector` e i due `CHECK`; i valori dal CSV, col mirror `20251002-21` esteso |
| `-23` | `config.fn_sorgente_livelli`: `data_selector`, `documento_ha_data` |
| `-24` | `script.fn_sorgente_documento`: `documento_data` |
| `-25` | `config.fn_email_ambito_bozza`, la regola sola di ambito, reparto e account |
| `-26` | `config.fn_email_bozza_da_documento` la chiede al BB |
| `-27` | `config.fn_email_bozza_modifica` ammette `ambito` |

CSV: `sorgenti` (la colonna nuova), `codici_errore` (due codici nuovi, uno ritirato), `messaggi_errore` (id 1737, 1738).
Baseline B-7: esce la riga del codice ritirato, entra `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` (`ENUM,VALORE_ATTESO`, 2 punti:
l'ambito chiesto fuori elenco, e la bozza di sistema da cambiare).

**Dove il giro si scosta dall'analisi:**

* **Il ponte non rende la data.** `script.fn_sorgente_documento_da_chiave` tiene la sua firma: sotto ha
  `vendite.fn_get_sorgente_documento_ref` e la vista `vendite.vw_dash_competenza_gruppi`, e nessuno di loro chiede la
  data. Nel `-24` si stacca con un corpo provvisorio e si riattacca con lo stesso di prima; la vista non si tocca.
* **`documento_ha_data boolean`**, non il tipo della colonna: con D-40 la domanda è una sola, «c'è ed è un `date`?».
* **Il mese di competenza dell'offerta** nella dashboard è quello di `validita_dal`, che è `NOT NULL`: i ripieghi su
  emissione e inserimento non si raggiungevano, e se ne vanno. ⚠️ Cambia invece l'**anzianità delle offerte in bozza**:
  contava dall'inizio della validità, ora dalla data del documento.
* **Le righe del catalogo liste non sono in questo giro.** Come per `listino_versione_bloccata` (2026-12-17): prima la
  whitelist dell'ordinamento nel BE, poi la riga del CSV. Al contrario, l'ordinamento sarebbe rifiutato e il test BE
  che confronta catalogo e whitelist rosso.
* **`E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE` è `NON_PERMESSO`** (403): il diritto manca, e non dipende dallo stato della bozza.

**Garanzie che cambiano:** il codice `E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO` non esce più (al 2026-12-21 nessun lettore in
`backend/` né `frontend/`); la data di un'offerta emessa non si cambia, mentre prima non esisteva.

**Prove** (scratch, 2026-12-21): il riporto del `-17` su un'offerta emessa e una in bozza costruite prima; pgTAP nuovi
`vendite/offerte_commerciali/test-offerta-data-documento-v1` (8) e `config/test-email-bozza-ambito-v1` (15); estesi
`config/test-grammatica-catalogo-sorgenti-entita-v1` (17), `config/test-sorgenti-livelli-v1` (13),
`script/test-sorgente-documento-e-chiave-v1` (32); adeguati `vendite/test-testata-dopo-emissione-v1` e
`config/test-email-verbi-bozza-v1`. Verdi, coi pgTAP vicini (offerta, dashboard, provenienza, mail): nessun rosso nuovo.

**Che cosa la prova sullo scratch non copriva:** il caricatore dei CSV (i valori erano simulati con un `UPDATE` o un `INSERT`); il runner
come applicazione (sullo scratch si gira da proprietario; per l'ambito con la RLS di `email_outbox` forzata: senza, il caso 17 di
`test-email-verbi-bozza-v1` è rosso, come prima del giro); la suite intera; il riporto del `-17` sulle offerte vere di dbdev.
I dodici rollback sono stati eseguiti in ordine inverso, e i pgTAP di prima tornano verdi.

**Riletto su dbdev dopo l'apply (2026-12-21):** i dodici changeSet risultano eseguiti; le 17 offerte hanno la data attesa dal
`-17`, comprese le 5 senza emissione (dalla data di inserimento); i valori dei CSV sono caricati.

**Verifica in una sessione nuova (`/verifica-db`, 2026-12-21).** Corretto prima dell'apply:

* il `COMMENT` di `script.fn_sorgente_documento_da_chiave` nel `-24` partiva da una versione vecchia: ripreso quello vivo
  (le chiavi che sono testo per costruzione), anche nel rollback;
* il super admin vede ogni bozza dell'azienda scelta, ma non ne cambia l'ambito (D-36 dice «solo l'autore»): lo dicono ora
  il `COMMENT` del `-27`, il codice e il messaggio, la guida della mail, e lo prova il caso 15 di `test-email-bozza-ambito-v1`;
* la data dell'offerta nelle pagine `manual/` che descrivevano ancora il ripiego sull'emissione:
  `vw_dash_fatturazione_offerte`, `vw_dash_backlog_documenti`, `vw_offerte_commerciali_lista`, `fn_crea_revisione_offerta`, e
  `api_dashboard_backlog.md`.

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del giro): `gestione-mail`, `sorgente-polimorfa` e
`gestione-offerte-commerciali` indietro, aggiornate; `automazione-db`, `fatturazione`, `gestione-commesse`,
`gestione-pratiche` e `modello-documento-di-vendita` coerenti (entrano per `config.sorgenti`).

### 7-quater. Le richieste al team BE/FE del giro del §7-ter — 2026-12-21

Il DB cambia per primo. Fino al giro BE nulla si rompe: l'offerta creata senza data prende quella di oggi.

**La data dell'offerta (D-40)**

1. `offerte_repository.py`: `data` in `_SELECT_COLS_OFFERTA` e fra i campi di creazione e modifica (le due liste che
   portano `listino_versione_bloccata`), con le stesse in `offerte_service.py`; `data` in `_ORDER_COLS_OFFERTE` e in
   `OFFERTA_REVISIONI_ORDER_COLUMNS`. In quest'ultima `data_emissione` resta finché la lista 90 la usa.
2. `offerta_document_context_builder.py`: `offerta.data` e `offerta.data_iso` accanto a `data_emissione`. Il modello di
   stampa e le copie degli emittenti passano a `offerta.data` in un secondo tempo.
3. FE: la data nel form e nel dettaglio dell'offerta (`OffertaDrawer.vue`), modificabile solo in bozza: la
   capability la mette già fra i campi non modificabili fuori bozza. La revisione nasce con la data di oggi.
4. Chiave i18n `vendite.offerte.col_data`. Quando whitelist e chiave ci sono, **si chiede al DB** la riga della lista 6
   (`vendite.offerte`), e per la lista 90 il passaggio di `campo_sorgente` da `data_emissione` a `data`.

**La data nella mail (D-34)**

5. `email_repository.dati_invio_documento`: aggiungere `sd.documento_data` alla lettura di `script.fn_sorgente_documento`,
   e passarla al modello come `documento_data`, nel formato delle date di stampa. È NULL per i tipi senza data.

**L'ambito in composizione (D-36 … D-39)**

6. `PATCH` della bozza: `ambito` (`REPARTO` o `OPERATORE`) passa al verbo. Reparto e account non si passano: li decide il
   database. ⚠️ Rileggere la bozza dopo la modifica: chi non ha un reparto e chiede `REPARTO` resta `OPERATORE`.
7. Drawer: la scelta fra reparto e personale, attiva solo per l'autore.
8. Codici: `E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE` (403) e `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` (tecnico) nei file generati di
   policy e ripieghi.
9. `docs/it/guide/gestione-mail.md` dice che la data non arriva ancora al modello e che il drawer non ha ancora la scelta:
   chi chiude i punti 5 e 7 toglie le due frasi.

### 7-quinquies. L'esito del secondo giro BE/FE, e le richieste al DB — 2026-12-21

Fatto dal team BE/FE il 2026-12-21, **committato** (`131413f70`). Nessun file del DB toccato.

**Esito per punto del §7-quater**

| # | Esito | Dove |
| --- | --- | --- |
| 1 | ✅ `data` nella lettura, in creazione e in modifica dell'offerta, e nella whitelist della lista delle offerte. ⚠️ **Non** nella whitelist della lista 90: vedi sotto, richiesta 2 | `vendite/db/offerte_repository.py`, `vendite/services/offerte_service.py`, `vendite/types.py` |
| 2 | ✅ `offerta.data` e `offerta.data_iso` nel contesto di stampa, accanto a `data_emissione` | `vendite/services/offerta_document_context_builder.py` |
| 3 | ✅ La data nel form (sezione validità, accanto a «valido dal»), spenta dalla capability fuori bozza; in testa al drawer la data del documento prende il posto della data di emissione | `OffertaDrawer.vue` |
| 4 | ✅ `vendite.offerte.col_data` e `vendite.offerte.field_data`, it e en | `locales/` |
| 5 | ✅ `documento_data` letta dal catalogo e passata al modello in `DD-MM-YYYY` (`format_date`). NULL non si passa vuota: `{{documento_data}}` resta scritto e il drawer lo segnala | `core/db/email_repository.py`, `core/services/email_outbox_service.py` |
| 6 | ✅ `ambito` fra i campi della `PATCH`; la risposta è la bozza riletta (lo era già) | `email_outbox_service.py`, `core/api/schema_email.py` |
| 7 | ✅ La scelta «il reparto / solo io» nel drawer: scritta subito, accesa solo per l'autore, a video l'ambito della bozza che torna (D-37: lo si dice con un avviso) | `EmailDocumentoDrawer.vue` |
| 8 | ✅ Policy rigenerate dal catalogo (i due codici nuovi, `E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO` ritirato), ripieghi allineati | `error_policies_generated.py`, `error_messages_fallback.py` |
| 9 | ✅ Le due frasi tolte da `gestione-mail` | `docs/it/guide/gestione-mail.md` |

**Guide del dominio** (`scripts/guide_coinvolte.py` su `vendite.offerte_commerciali`, `script.fn_sorgente_documento`,
`config.fn_email_bozza_modifica`, `config.email_outbox`): `gestione-mail` **indietro**, aggiornata (punto 9);
`gestione-offerte-commerciali` e `sorgente-polimorfa` **coerenti**.

**Prove.** Sul database vero (opt-in `ZEROERP_TEST_DB_E2E=1`): `vendite/tests/db/test_offerta_data_documento_db.py`
(nuovo, sei casi: default la data operativa, giro in creazione e modifica, data malformata rifiutata sul campo,
ordinamento della lista, lucchetto fuori bozza e capability, contesto di stampa) e
`core/tests/db/test_email_bozza_invio_db.py` (la data resa nella bozza; il caso 6-bis, l'ambito cambiato dalla `PATCH`
e riletto, `SISTEMA` rifiutato). Vitest: `EmailDocumentoDrawer.spec.js`, casi 10 … 12. Verdi i blocchi toccati, ruff,
mypy, eslint, `check_i18n_keys`.

**Verifica critica (2026-12-21, sessione di revisione).** Due rossi trovati e corretti, nessuno nel comportamento
del giro:

* `data` mancava da `CAMPI_FORM_TESTATA_OFFERTA` (`frontend/src/vendite/offerte/constants.js`), l'elenco da cui
  `useTestataDocumento` calcola se la testata si cambia ancora: il form la spegneva con `testata.bloccato('data')` ma
  l'elenco non la contava. Presidio `vendite/campiFormTestata.spec.js`, rosso prima e verde dopo.
* Il pannello di configurazione non aveva l'etichetta di quattro colonne nuove: `data_selector` (D-34), e con lei
  `controparte_selector`, `altre_parti_selector` (primo giro di questo brief) e `privato_ammesso` (brief-db-reseller
  §6.6.8). Aggiunte in `config_panel.campi`, it e en. Presidio
  `core/tests/db/test_config_panel_registro_db.py`, rosso prima e verde dopo.

* Su richiesta di Tid, dopo la revisione: la `PATCH` della bozza porta `ambito` in maiuscolo come la `POST` che la
  fa nascere (`update_draft`); prima un `"reparto"` minuscolo usciva `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO`, un 500.
  Test `UpdateDraftTests.test_l_ambito_va_al_verbo_in_maiuscolo`.

Corse: `apps.core.tests` e `apps.vendite.tests` sul database vero (5210 test) col solo rosso delle etichette, poi
rilanciato verde il suo modulo; vitest di `vendite` e `documenti` verde dopo la correzione; ruff, eslint,
`check_i18n_keys` e `check_classi_morte` puliti. mypy non rilanciato dalla revisione.

**Le richieste al DB**

1. **Lista 6 (`vendite.offerte`): la riga di `ui.lista_colonna` per `data`.** Codice e `campo_sorgente` `data`, tipo
   data, ordinabile, chiave `vendite.offerte.col_data`. La whitelist del BE (`_ORDER_COLS_OFFERTE`) e la chiave i18n
   ci sono: la riga entra senza altro lavoro BE/FE. La colonna «Emessa» (`data_emissione`) resta com'è.
2. **Lista 90 (`vendite.offerta_revisioni`): `campo_sorgente` della colonna `data` da `data_emissione` a `data`.**
   ⚠️ **Qui l'ordine del §7-quater non regge, e chi cambia per primo non c'è: le due metà entrano nello stesso
   albero.** Il presidio `apps/core/tests/test_liste_configurabili_seed.py` confronta il CSV del seed e la whitelist
   del repository nello stesso checkout, nei due versi:
   * `data` in whitelist **prima** del CSV è rosso (`test_whitelist_chiavata_sul_campo_sorgente`: nella lista 90 `data`
     è oggi il **codice logico** di una colonna che legge `data_emissione`, e una whitelist non porta un codice
     logico). Provato in questo giro: per questo la voce non è entrata;
   * il CSV **prima** della whitelist è rosso nell'altro verso (colonna ordinabile senza la sua voce).

   La metà BE è una riga: in `OFFERTA_REVISIONI_ORDER_COLUMNS` entra `"data": "v.data"` ed esce `data_emissione`
   (`backend/apps/vendite/db/offerte_repository.py`), con le righe gemelle in `api_offerte.md` (§revisioni) e nel caso
   4 di `test_offerta_data_documento_db.py`. **Proposta:** la sessione DB scrive il changeSet e il CSV e lascia qui
   il via; il team BE/FE aggiunge la riga sullo stesso ramo prima del merge. *Alternativa:* la colonna `data` della
   lista 90 resta su `data_emissione`, e la data del documento entra come colonna nuova col suo codice: nessun
   incrocio, ma due colonne di data nel tab delle revisioni. Decide Tid.

**Da sapere, senza richiesta**

* **Forma dei dati dell'offerta.** `offerta.data` è nel contesto ma nessun modello la legge: la forma resta la 4.
  Quando il modello di stampa e le copie degli emittenti passano da `offerta.data_emissione` a `offerta.data` (§7-quater,
  punto 2) è una forma nuova: `CONTEXT_VERSION` del builder sale nello stesso giro del changeSet del modello.
* Il drawer della mail confronta l'autore della bozza con l'utente (`creato_da_user_id`): oggi compone solo bozze
  appena nate, quindi dell'operatore. La regola resta del verbo.

### 7-sexies. Le righe del catalogo liste per la data dell'offerta — 2026-12-21

**Committate (`1df29dc18`) e applicate il 2026-12-21** (Tid: migrazione, pgTAP verdi, doc auto-generata rigenerata). Le righe
`987` e `1297` rilette sul database lo stesso giorno. Nessun changeSet nuovo: cambiano i CSV, li ricaricano i mirror
`runOnChange` che ci sono.

**Decisioni di Tid (2026-12-21).** Lista 90: la colonna `data` **cambia sorgente** (la proposta del §7-quinquies, punto 2;
scartata la colonna nuova). Lista 6: la colonna `data` è **visibile** nella vista standard, come in preventivi, contratti,
ordini e bolle.

| File | Che cosa |
| --- | --- |
| `80_data/sql/ui/lista_colonna.csv` | riga nuova `1297` (lista 6, `data`, ordine 25, priorità 60, `vendite.offerte.col_data`); riga `987` (lista 90): `campo_sorgente` da `data_emissione` a `data`; descrizione delle righe `980` (lista 89) e `987`, che dicevano «di emissione dell'offerta (vuota in bozza)» |
| `80_data/sql/ui/lista_preset_colonna.csv` | `1297` nel preset 6, dopo «Rev» e prima di «Cliente», visibile |
| `db/pgtap/ui/test-lista-offerte-seed.sql` | caso 10: 16 colonne visibili; caso 17 nuovo: nelle due liste `data` legge la data del documento |

L'ordinamento di partenza della lista 6 resta `validita_dal`: nessuno ha chiesto di cambiarlo.

**La metà BE** (la sessione DB non tocca `backend/`). ✅ **Fatta il 2026-12-21**, i quattro punti più uno non censito, la
descrizione OpenAPI di `order_by` in `api/views_offerte.py`. `data_emissione` non ordina più le revisioni: è un 400.

1. `vendite/db/offerte_repository.py`, `OFFERTA_REVISIONI_ORDER_COLUMNS`: entra `"data": "v.data"`, esce `data_emissione`;
   coi commenti sopra la costante, che descrivono l'attesa;
2. `vendite/tests/db/test_revisioni_lista.py`, **caso 8** (`test_offerta_data_emissione_senza_direzione_va_asc`): ordina per
   `data_emissione` e diventa rosso; passa a `data`. ⚠️ Non era nell'elenco del §7-quinquies;
3. `vendite/tests/db/test_offerta_data_documento_db.py`, caso 4;
4. `docs/it/backend/vendite/manual/api_offerte.md`, `order_by` e `order_dir` delle revisioni.

⚠️ **CSV e codice vanno insieme**: dove c'è uno solo dei due, ordinare le revisioni per «Data» risponde 400.

⚠️ *Prima del punto 1, ora fatto:* **fino al punto 1** `core/tests/test_liste_configurabili_seed.py` è rosso su `vendite.offerta_revisioni` (solo lì: la
lista 6 è a posto), e dove il CSV è già caricato ordinare le revisioni per data risponde 400.

**Prove (2026-12-21).** I due CSV per intero, simulati con un upsert, e i 35 pgTAP di `db/pgtap/ui`, sullo scratch in
`ROLLBACK`: nessun rosso nuovo; `test-lista-offerte-seed` ha 2 rossi senza le righe e 17 verdi con le righe. Sette file hanno
rossi uguali con e senza (si gira da proprietario). La sequenza di `ui.lista_colonna` dello scratch è avanzata a 1297:
`setval` non torna indietro. **Non coperti:** il caricatore vero dei CSV e il runner come applicazione.

**Guide verificate:** `configurazione-liste` e `gestione-offerte-commerciali` **coerenti** (la seconda descrive già `data` come
data del documento e `data_emissione` come istante).

### 7-septies. Il collaudo di Tid: dal documento emesso la mail non partiva — 2026-12-21

**Il fatto** (Tid, a video, su un preventivo): l'emissione non chiede niente della mail, e dopo l'emissione «Invia per
email» non si può usare. Sono due cose distinte.

1. ✅ **Difetto, corretto (committato il 2026-12-21).** Il drawer di un documento emesso è in sola lettura e lo dice ai figli con la
   catena `READONLY_KEY`. `EmailDocumentoDrawer`, aperto dal pulsante PDF di quel drawer, la ereditava: corpo spento e
   «Invia» assente. Riguardava ogni documento che apre le stampe dal proprio drawer in sola lettura; dalla voce PDF
   delle liste la catena non c'è. Ora il drawer della mail la azzera: la mail è un altro oggetto, e chi la spedisce lo
   decidono `invia_email` (senza tetto d'area, D-33) e il verbo. I dodici test non lo vedevano perché montavano un
   `AppDrawer` finto: il caso 13 usa quello vero, rosso prima e verde dopo.
2. ✅ **Pezzo mancante: D-41, accolta da Tid e fatta il 2026-12-21 (committato il 2026-12-21).** L'analisi (§6.3) metteva «Invia per email» anche **dopo «emetti»**; il giro FE
   l'ha costruito solo nella lista delle stampe. **Proposta:** a emissione riuscita si chiede «Vuoi inviarlo per
   email?», e il sì apre il drawer di composizione sulla stampa appena nata. Dopo, e non dentro il dialog di
   emissione: la stampa da allegare nasce con l'emissione, e una mail non partita non deve toccarla. Per tutti i
   documenti che emettono una stampa, e solo a chi ha `invia_email`.

   **Com'è fatta.** BB `EmailDopoEmissione`, montato nei drawer di preventivo, offerta, contratto, ordine e bolla; il BE
   non cambia, `emetti/` torna già la stampa. In preventivo, ordine e bolla `saved` chiude il drawer: esce solo a mail
   finita (o dopo «Non ora»). La domanda non si fa al super admin senza un'azienda scelta, che riceverebbe un rifiuto.
   **Fuori:** le fatture, che si emettono dalla pipeline a lotti e non da un drawer; si spediscono dalla loro stampa.
   **Prove:** `EmailDopoEmissione.spec.js`, e l'ordine mail → `saved` nel caso 5 di `PreventiviDrawer.spec.js`. ⚠️ Negli
   altri quattro drawer il cablaggio non ha un test suo.

**Guide verificate:** `gestione-mail` e `documenti-e-stampe` **indietro** sul punto 2, aggiornate.

### 7-octies. Vedere un file senza scaricarlo — 2026-12-21

**Collaudo di Tid:** la mail parte correttamente. **Richiesta sua, nata lì:** gli allegati e i documenti si vedono senza
scaricarli, e «Scarica» resta. ✅ **Fatto lo stesso giorno (committato il 2026-12-21, da collaudare a video)**, solo FE: BB
`AnteprimaFileDialog` / `AnteprimaFile`, coi consumatori elencati nel catalogo. Le anteprime di bozze e fatture, che
scaricavano il file, ora si vedono.

✅ **D-42, presa da Tid il 2026-12-21:** «Vedi» su una stampa conservata usa la rotta del download e registra `SCARICATO`,
come scaricarla: il file esce comunque dall'archivio. Nessun evento suo, nessun giro DB.

✅ **Revisione del 2026-12-21** (`/verifica`), committata il 2026-12-21 con il resto. Il rifiuto del backend sulle rotte dei PDF arriva
come Blob: la dialog di emissione lo leggeva come JSON, e chi emetteva senza un modello pubblicato vedeva sempre la frase
generica. Ora l'anteprima d'emissione, «Scarica originale», «Ristampa fedele» e lo scarico di un allegato dicono il
messaggio del backend (`messaggioErroreDownload`). Prove: `DocumentoEmissioneDialog.spec.js`,
`DocumentiGeneratiSorgenteList.spec.js`, rossi sul codice di prima.
Nello stesso giro, con l'ok di Tid, due estrazioni per la regola del 2, copie ritirate: `useAnteprimaDocumento`
(pulsante PDF, fattura, lotto) ed `extractFileName` (`core/utils/download`, erano tre). Allineate le pagine API delle
stampe: la forma di `GET …/allegati/`, la scelta del modello, `SCARICATO` anche su «Vedi».

✅ **Il nome del file nelle risposte binarie** (ok di Tid, 2026-12-21, committato il 2026-12-21). Le quattro rotte dei PDF e lo scarico
di un asset componevano `Content-Disposition` a mano: un nome con «–» o «€» usciva illeggibile, e il file si salvava con
un nome di ripiego; una virgoletta lo troncava. Ora lo compone Django (`content_disposition_header`), come già gli
allegati delle mail, e `extractFileName` legge anche le virgolette protette. Prove, rosse sul codice di prima: caso 7 di
`test_fatture_documenti_api.py`, caso 22-0 di `test_documenti_api.py`, `download.spec.js`. Stessa correzione nella coda degli
export delle liste (`build_export_response`, ok di Tid), dove il nome oggi è sempre ASCII ma viene dal renderer:
`test_export_nome_file.py`.

✅ **Il pulsante «Vedi»** (regola del 2, ok di Tid, 2026-12-21, committato il 2026-12-21): `VediFileButton` in `core/components`, al posto
delle quattro copie negli allegati della mail, nello storico mail, nei file di una stampa e negli allegati da emettere.
Prova: `VediFileButton.spec.js`; i consumatori restano coperti dai loro spec, dove ci sono. Il gemello «Scarica»,
`ScaricaFileButton`, ha preso il posto delle tre copie negli allegati della mail, nello storico mail e nei file di una
stampa (`ScaricaFileButton.spec.js`). ⚠️ Cambia un testo a video: il tooltip è «Scarica» anche dove diceva «Scarica
originale», e ora il pulsante ha un nome accessibile.


### 7-nonies. La spia degli allegati nella lista delle mail — 2026-12-21

**Richiesta di Tid:** in ogni elenco di mail (la scheda «Email» del dialog delle stampe, lo storico della controparte,
Strumenti › Email, il log dell'amministratore) una riga dice a colpo d'occhio se la mail ha allegati. **Scelta di Tid,
lo stesso giorno:** una **colonna «Allegati» a catalogo**, non una graffetta dentro la cella dell'oggetto: si ordina, si
esporta, l'operatore la sposta o la nasconde come le altre. Gli elenchi sono tutti la lista `config.email_log` (id 31):
una colonna sola li serve tutti.

**Cosa conta.** Gli allegati del **tentativo** (`config.email_allegato.email_log_id`), cioè ciò che è partito, non quelli
della bozza: dopo l'invio non cambiano più. Zero è un valore, non un vuoto.

**Chi cambia per primo: il backend, già fatto (5-quater).** La lista non ha una `vista_sql`: le celle le riempie il
repository, quindi la colonna nasce **accesa** (regola «Una colonna nuova nasce spenta finché il backend non la
proietta», [ui.lista_colonna](../../../dbzero/ui/manual/lista_colonna.md)). Fatto:

* `EmailRepository.list_logs` (`backend/apps/core/db/email_repository.py`) proietta `allegati_count`, sottoquery su
  `config.email_allegato` (passa da `ix_email_allegato_log_id`; la RLS degli allegati segue quella della mail), e la
  chiave sta in `EMAIL_LOG_ORDER_COLUMNS`. Le due porte (`/amm-software/email-log/`, `/core/email/log/`) leggono la stessa
  query. Prova sul DB vero: caso 3-ter di `apps/core/tests/db/test_email_bozza_invio_db.py` (1 con la stampa, 0 senza,
  l'ordinamento nei due versi), rosso col codice di prima (`order_by_invalid`).
* La chiave dell'etichetta `amministrazione.email_allegati` («Allegati» / «Attachments») è già nei due file di lingua.
* Pagina API: [api_email.md](../../../backend/core/manual/api_email.md), le due sezioni del log.

**Richiesta al team DB (5-quinquies)**, solo dati di seed, nessun DDL:

1. `ui/lista_colonna.csv`, una riga sulla lista 31 (l'id col prossimo libero):

   | campo | valore |
   | --- | --- |
   | `codice` | `allegati` |
   | `etichetta` / `etichetta_estesa` | `Allegati` / `Numero dei file partiti con la mail` |
   | `campo_sorgente` | `allegati_count` (`origine_campo` `VISTA`) |
   | `tipo_colonna` / `tipo_dato` / `formato` | `informazione` / `numeric` / `allegati` (la resa `AllegatiSpia` di `CellaConfigurabile`, già fatta: il presidio 9 di `test_liste_configurabili_seed` la trova) |
   | `larghezza_default` / `ordine_default` / `allineamento` | `90` / `35` (dopo «Oggetto») / `center` |
   | `filtrabile` / `ordinabile` / `esportabile` | `f` (il backend non ha un filtro sul numero) / `t` / `t` |
   | `ricercabile_full` / `sensibile` / `attivo` | `f` / `f` / `t` |
   | `etichetta_i18n_key` | `amministrazione.email_allegati` |
   | `priorita` | `40`: scende prima di destinatario e oggetto, la spia è un di più |
   | `vuoto_ordinato_come_massimo` | `f` (il numero non è mai vuoto) |

2. `ui/lista_preset_colonna.csv`, la colonna nel preset di sistema `email_log_default` (id 31): `31,<id nuovo>,35,t,f`.
   Senza, la cascata la metterebbe in coda e spenta, come oggi «Emittente».

Presidi che la riga incontra: `test_liste_configurabili_seed` (la whitelist copre già `allegati_count`) e
`test_lista_proiezione_campo_sorgente` (il campo arriva nella riga e l'ordinamento è SQL valido). Larghezza, priorità e
ordine sono una proposta: li può correggere il team DB o Tid.

**Frontend (5-sexies), fatto prima del DB.** Con l'ok di Tid la spia è un building block, `AllegatiSpia` (la graffetta
col numero, niente a zero), e non uno slot nelle due liste che montano `config.email_log`: è la resa di
**`formato = allegati`** in `CellaConfigurabile`, come `predefinito` è `PredefinitoSegno` (regola di
frontend-standards: una cella resa allo stesso modo in due liste è un formato). Va prima del seed perché il presidio dei
formati rifiuta un formato che il frontend non rende. Prova: `AllegatiSpia.spec.js`, il caso 3 rosso sul
`CellaConfigurabile` di prima. Documentati il formato (guida `configurazione-liste` §5.2.1, frontend-standards) e il
BB (catalogo). Resta, con la riga a DB, la guida `gestione-mail` (§A video, «Lo storico»).

**Esito della richiesta 5-quinquies (sessione DB, 2026-12-22).** Scritte le due righe come proposte, senza correzioni:

| File | Che cosa |
| --- | --- |
| `80_data/sql/ui/lista_colonna.csv` | riga nuova `1298` (lista 31, `allegati`, `allegati_count`, `numeric`, formato `allegati`, larghezza 90, ordine 35, `center`, non filtrabile, ordinabile, esportabile, priorità 40, `amministrazione.email_allegati`) |
| `80_data/sql/ui/lista_preset_colonna.csv` | `31,1298,35,t,f`: nel preset `email_log_default`, dopo «Oggetto», visibile |

Nessun changeSet nuovo: le ricaricano i mirror `runOnChange` che ci sono. L'id è il primo libero sul CSV, sullo scratch e
su dbdev (`max(id)` 1297 il 2026-12-22); nessun `INSERT` su `ui.lista_colonna` fuori dai CSV. Il guard del campo sorgente
(`a10`) non giudica la colonna: la lista 31 non ha `vista_sql`, e il campo lo proietta il repository. Il DB non ha un
vocabolario dei formati: `allegati` lo giudica il presidio BE dei formati.

**Prove (2026-12-22).** Le due righe simulate con un `INSERT` (non provano il caricatore dei CSV), sullo scratch in
`ROLLBACK`, coi 35 pgTAP di `db/pgtap/ui` e `dbops/test-fn-seed-superficie-v1`: nessun rosso nuovo, i rossi uguali con e
senza le righe (si gira da proprietario). CSV ricontati campo per campo dopo l'ultima modifica, nessun ritorno carrello,
`git diff --numstat` una riga per file. **Non coperti:** il caricatore vero, il runner come applicazione e i due test BE
delle liste, che girano dopo l'apply.

**Guide verificate:** `gestione-mail` (§A video, «Lo storico») **indietro** una volta a DB la riga: aggiornata il
2026-12-22 (la colonna, che cosa conta, niente a zero); §Allegati coerente; `configurazione-liste` §5.2.1 **indietro** sul formato nuovo, aggiornata; §2.2, §5.2.2 e §10.1 coerenti: la
richiesta ne segue la strada. Le altre ventuno che lo script
elenca arrivano dagli altri oggetti del repository delle mail e da questo lavoro non sono toccate.

---
{% include-markdown "signature-core.md" %}
