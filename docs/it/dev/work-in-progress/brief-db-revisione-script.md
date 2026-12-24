# Brief DB — Revisione dello schema `script`: la documentazione, il codice contro la doc, i duplicati e i building block

## ⏭️ Chi riparte — aggiornato al 2026-12-24, dopo B-12 e il censimento dei numeri

**Riparte: Tid**, col commit del giro BE/FE (non committato) e poi col via al passo 3 di Q-S-1 (DB). **Il team BE/FE
ha fatto le richieste aperte del §7** (sessione `dev/backend-tid`, 2026-12-23; dettaglio al §7 «Esito del giro
BE/FE»): il passo 2 di Q-S-1, il nome nuovo del confronto fra livelli, la sede della catena d'area, le policy
d'errore rigenerate coi ripieghi, D-21 col ritiro di `purge_componenti_riga`, le cifre in aumento nel drawer del
registro. **Il 2026-12-24** il BE ha chiuso la sua metà di B-12 (il filtro resta, sulla funzione del perimetro: §7
«Esito», non committato) e ha censito i numeri di lunghezze diverse, che hanno un brief loro
([brief-db-progressivo-numerico-sui-documenti](brief-db-progressivo-numerico-sui-documenti.md)). Torna a Tid
Q-S-13 (il censimento non trova chi accende l'interruttore). **Alla sessione DB resta il ritiro di
`script.fn_check_ba_visible_for_emittenti`** (riga 5-nonies). Il racconto qui sotto è quello del lato DB, fino
all'apply del passo 1.

**Il giro delle check, C2-8, C2-9, C2-11, è chiuso e committato (`20261222-09` … `-27`, `5c285271d`, PR #537). Il giro
dopo, C2-10 (i motivi delegati, con due BB nuovi) coi due residui del giro delle check, è scritto e provato sullo
scratch (`20261222-28` … `-36`, §4.4, 2026-12-22; D-C10-1 … 3 accolte da Tid), verificato (`/verifica-db`,
2026-12-23: un test in più; poi, su decisione di Tid, il seriale fuori posto esce dal BB nel `-33`), applicato da Tid
su dbdev, pgTAP verdi col runner, doc rigenerata e committato (2026-12-23, `cc3c514b6`). Il giro dopo, le sedi
uniche del catalogo delle sorgenti e delle anagrafiche (Q-S-5, Q-S-8, EH-2, Q-S-10, F-13, F-19), ha il via di Tid ed
è censito e analizzato sul catalogo di dbdev (2026-12-23, §4.4); Tid ha accolto D-SU-1 … D-SU-6 come proposte e dato
il range `20261223-01` … `-30` (2026-12-23). Il giro è scritto e provato sullo scratch, rollback compresa
(`20261223-01` … `-19`, il CSV e il caricatore delle sorgenti, sette pgTAP nuovi o estesi, pagine e guide; §4.4,
2026-12-23), verificato (2026-12-23, §4.4 «Esito della verifica critica»: prova e rollback confermate; V-1 decisa da
Tid, strada b, e scritta nel `-05`), **applicato da Tid su dbdev, pgTAP verdi col runner e doc rigenerata
(2026-12-23)** e committato lo stesso giorno, su richiesta di Tid; gli scheletri `-20` … `-30` sono tolti e i numeri
tornano liberi. Quel giro è chiuso. **Il giro dopo, le righe del §3.3 senza giro (A1-11, A1-12, A2-9, C1-B4 con D-25,
G-30), ha il via di Tid ed è censito e analizzato in sola lettura (2026-12-23, §4.4); Tid ha accolto D-SP-1 … D-SP-4
come proposte e dato il range `20261223-41` … `-60` (2026-12-23). Il giro è scritto e provato sullo scratch, rollback
compresa (`20261223-41` … `-57`, tre pgTAP nuovi e quattro ritoccati, pagine e guida dei permessi; §4.4 «Esito»,
2026-12-23). G-30 resta fuori, dentro Q-S-17. Verificato (`/verifica-db`, 2026-12-23, §4.4 «Esito della verifica
critica»): prova confermata, due COMMENT che nominavano ancora il nome ritirato corretti con `20261223-58` e `-59`.
Le tre cose da guardare (§4.4 «Esito»: il ripiego di D-25 è un BB a sé, la misura del lettore generico, il limite
del test di A2-9) Tid le ha viste, ok (2026-12-23), e il caso di A2-9 ora è costruito (`20261223-60`). **Applicato
da Tid su dbdev (`20261223-41` … `-60`), pgTAP verdi col runner, doc rigenerata e committato (2026-12-23), su
richiesta di Tid. Quel giro è chiuso. Il BE ha la richiesta del nome nuovo (§7): finché non la fa, il pannello del
profilo di reparto è rotto.**

**Da dove si riparte.** Il resto della riga 5, prima tutto il DB e poi il BE (Tid, 2026-12-21), nell'ordine del §0.
La prima voce che non aspetta nessuno è **Q-S-18** (l'esecuzione delle trigger function DEFINER tolta
all'applicazione, nei nove schemi, dal loop dei grant: il censimento è al §5.1): parte la sessione DB, col via di
Tid, da censimento e analisi. **Ripresa il 2026-12-23: censita di nuovo sul catalogo di dbdev e analizzata in sola
lettura (§5.2). Tid ha accolto D-TF-1 e D-TF-2 come proposte e dato il range `20261223-76` … `-81` (2026-12-23). Il
giro è scritto e provato sullo scratch, rollback e mutazioni comprese (`20261223-76`, il loop, il provisioning, un
pgTAP nuovo, linee guida e due pagine; §5.2 «Esito»). Verifica critica fatta il 2026-12-23 (`/verifica-db`,
§5.2 «Esito della verifica critica»: una correzione alle linee guida dei trigger; il range da `-77` in poi è
libero, Tid 2026-12-23). Applicato da Tid, pgTAP verdi col runner, doc rigenerata (Tid, 2026-12-23; §5.2 «Dopo
l'apply») e committato su richiesta di Tid (2026-12-23), coi soli file di questo giro. Quel giro è chiuso.
Riparte la sessione DB, col via di Tid, dalla voce successiva del §0: Q-S-1, il cui primo passo è del DB (il BB
nasce accanto agli adattatori, poi il BE passa al BB, poi il DB ritira: §7), oppure, se Tid la rimanda, la misura
di Q-S-2. Ripresa il 2026-12-23: Q-S-1 è censita di nuovo sul catalogo di dbdev e analizzata in sola lettura
(§5.3). Tid ha accolto D-PE-1, D-PE-2, D-PE-3 e D-PE-5; D-PE-4 è rivista, dentro il giro; il via e il range
(da `20261223-77`) li ha dati Tid (2026-12-23). Il passo 1 è scritto e provato sullo scratch: `20261223-77` …
`-86`, non applicato né committato (§5.3 «Esito del passo 1»). Verifica critica fatta il 2026-12-23 (`/verifica-db`,
sessione nuova, §5.3 «Verifica critica del passo 1»): riprovato, nessun difetto nei changeSet, il test 16 del BB
ora vede anche le `BEGIN ATOMIC`. Applicato da Tid, pgTAP verdi col runner, doc rigenerata e committato su
richiesta di Tid, coi soli file di questo giro (2026-12-23, §5.3 «Dopo l'apply»). Il passo 1 è chiuso. Ora tocca
al team BE: la richiesta del passo 2 è al §7, voce Q-S-1, con l'elenco chiuso. Il passo 3 (DB) riparte quando il
BE ha fatto, col via di Tid.** Delle righe del §3.3
restano tre, e nessuna è un giro da aprire adesso: A1-1 la decide Tid, C1-1 aspetta il modello di `target_table`,
G-30 si fa dentro Q-S-17. Il
team FE ha la richiesta delle cifre in aumento (§7), il team BE la rigenerazione delle policy d'errore per
`E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`, per `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` e per i due testi di D-21, con le righe
di fallback (§7).** Le righe chiuse della tabella e il racconto dei giri chiusi sono nell'archivio
([storia](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-22»).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 5 | sessione DB, poi Tid | Building block e sedi uniche, nell'ordine della sessione DB, prima tutto il DB e poi il BE (Tid, 2026-12-21). Il giro delle check, C2-8, C2-9, C2-11, è chiuso e committato (2026-12-22); C2-10 coi due residui è chiuso (`20261222-28` … `-36`, applicato, verde, doc rigenerata e committato il 2026-12-23). Il giro delle sedi uniche di sorgenti e anagrafiche è scritto, verificato, applicato, verde col runner, con la doc rigenerata e committato (`20261223-01` … `-19`, 2026-12-23). Il giro delle righe del §3.3 (A1-11, A1-12, A2-9, C1-B4 con D-25) è scritto, verificato, applicato, verde col runner, con la doc rigenerata e committato (`20261223-41` … `-60`, 2026-12-23); G-30 va dentro Q-S-17. Q-S-18 è scritta, verificata, applicata, verde col runner e con la doc rigenerata (`20261223-76`, 2026-12-23, §5.2), e committata (2026-12-23): giro chiuso; Q-S-1 è la voce successiva, primo passo del DB: censita e analizzata il 2026-12-23 (§5.3), passo 1 scritto, verificato, applicato, verde col runner, con la doc rigenerata e committato (`20261223-77` … `-86`, 2026-12-23): chiuso | §4.4, §5.2, §5.3, fase 5 | ~~Team BE: il passo 2 di Q-S-1 (§7)~~ fatto il 2026-12-23, non committato. Tid: il via al passo 3 |
| 5-quater | team BE/FE | Le cifre in aumento nel drawer del registro, la chiave i18n del blocco, le policy d'errore rigenerate. ✅ Fatto il 2026-12-23 (§7 «Esito del giro BE/FE»), non committato | §7 | il commit di Tid |
| 5-septies | team BE | `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`: policy rigenerate e una riga di fallback. ✅ Fatto il 2026-12-23, non committato | §7 | il commit di Tid |
| 5-octies | team BE | D-21: le policy rigenerate, i due testi di ripiego (`E_DOC_COMPONENTE_OBBLIGATORIO`, `E_COMPONENTE_PREZZO_PENDENTE`), il ritiro di `purge_componenti_riga`. Mancava nella tabella: al 2026-12-22 nel backend non è fatta. ✅ Fatto il 2026-12-23, non committato | §7 | il commit di Tid |
| 5-nonies | sessione DB | B-12: il ritiro di `script.fn_check_ba_visible_for_emittenti`, che nel backend non ha più chiamanti (presidio `test_scope_ba_delega_alla_fn`, test 3), col suo pgTAP e la pagina `manual/` | §7 «Esito», B-12 | il commit del giro BE del 2026-12-24 |
| 6 | sessione DB | I giri nati dalle decisioni: righe e kit (Q-S-11), indirizzi (Q-S-6), registro errori (Q-S-17), trigger function DEFINER (Q-S-18, chiusa il 2026-12-23) | §4.5, fase 5 | il via; per Q-S-6 la rilettura della storia degli indirizzi |
| 7 | team BE/FE | Le richieste del §7, scritte col percorso intero al via del giro che le porta | §7 | il giro |
| 8 | sessione DB | Il giro dei metadati: COMMENT e il presidio `test-comment-al-presente` esteso a `script` | §3.5, fase 6 | 5 e 6: non si riscrive il COMMENT di un oggetto che si ritira |

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-20. **A chi:** Tid e team DB.
> **Origine:** richiesta di Tid, 2026-12-20: rivedere lo schema `script` come le revisioni di `maintenance`, `ui`,
> `anagrafiche`, `pagamenti` (in `work-done/2026/`): la doc fuori standard o mancante, la doc rimasta indietro rispetto
> al codice, le funzioni che non fanno ciò che la doc promette; per `script` in più i duplicati e i candidati building
> block (regola del 2, `.codex/AGENTS.md`).
> **Brief vicini verificati:**
> [brief-db-email-documenti-stampati](../work-done/2026/brief-db-email-documenti-stampati.md) ha creato in `script` il BB
> `fn_sorgente_documento_richiesto` e le funzioni della controparte e delle altre parti (EH-12, chiuso: storia §4.1); il
> suo lato DB è committato. [brief-db-reseller](../work-done/2026/brief-db-reseller.md) e
> [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md) nominano funzioni di `script`
> senza cambiarle. Il [registro dei residui](registro-residui-aperti.md) ha la voce «i COMMENT con la marca «rev» di
> sei `fn_scope_ef_whitelist_via_*`»: entra qui (B-15 la corregge: sono 32 adattatori più 7 oggetti) e alla chiusura si
> toglie dal registro.
> **Guide verificate:** `scripts/guide_coinvolte.py` su tutti i 480 oggetti dà 42 guide e 23 note di dominio. Le guide
> indietro sono aggiornate nel giro 0 (storia §3.6, §8); restano le parti **contraddette** dal codice, che aspettano
> una decisione (§3.6). Le guide verificate dei giri chiusi (1a, 1b, D-3 e ritiri, D-21, Q-S-23, il super admin fuori
> catalogo, il codice di invocazione dell'annullo) sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md),
> §«Spostato dal documento vivo il 2026-12-22». Quelle del giro in corso stanno nella sua voce del §4.4.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dal catalogo o dalla doc auto-generata, non dagli YAML. Gli id delle
scoperte (`A1-n`, `B-n`…) rimandano all'allegato
[brief-db-revisione-script-censimento](brief-db-revisione-script-censimento.md), dove stanno fatto, citazione e
proposta. Le pagine `manual/` descrivono i difetti aperti in «⚠️ Che cosa oggi non copre»: il giro che ne corregge uno
toglie anche quella riga.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Le voci chiuse sono nell'archivio.

* [x] **Fasi 1-4, le parti chiuse della fase 5 e l'analisi critica** (2026-12-20 … 2026-12-22): censimento, decisioni,
  giro 0, giri 1a e 1b, ritiro dei morti senza dipendenze, D-21 con Q-S-14, Q-S-23, le tre proposte del §8.1. Il piano
  con le spunte com'era al 2026-12-22 è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §0.
* **Fase 5 — I giri con decisione** (§4.3, §4.4, §4.5), uno per tema, nell'ordine della sessione DB, prima tutto il DB
  e poi il BE (Tid, 2026-12-21)
  * [ ] Le altre sedi uniche del §3.3
    * [x] Le copie nelle check dei documenti, C2-8, C2-9, C2-11 (§4.4): censito, piano, range, scritto, provato,
      pagine e guida, verifica critica, applicato da Tid, pgTAP verdi col runner, doc rigenerata (2026-12-22)
    * [x] C2-10, i motivi delegati, coi due residui del giro delle check (i lettori del listino che chiamano il BB a
      un argomento dentro un filtro; il COMMENT di `script.fn_raise_primo_motivo_se_presente`, che dice che tace su un
      non-array mentre il corpo solleva 22023), in un giro solo (§4.4)
      * [x] Censito e analizzato sul catalogo di dbdev, in sola lettura; piano e scelte per Tid (2026-12-22)
      * [x] Il via, il range `20261222-28` … `-36` e D-C10-1 … 3 accolte da Tid (2026-12-22)
      * [x] Scritto, provato sullo scratch, pagine e guide (2026-12-22)
      * [x] Verifica critica (2026-12-23)
      * [x] Applicato da Tid, pgTAP verdi col runner, doc rigenerata, committato (2026-12-23)
    * [x] Le sedi uniche del catalogo delle sorgenti e delle anagrafiche: Q-S-5, Q-S-8, EH-2 (lotto A), Q-S-10, F-13,
      F-19 (lotto B), in un giro solo (§4.4)
      * [x] Il via di Tid al giro, dal censimento (2026-12-23)
      * [x] Censito e analizzato sul catalogo di dbdev, in sola lettura; piano e scelte per Tid (2026-12-23)
      * [x] Il range `20261223-01` … `-30` e D-SU-1 … D-SU-6 accolte da Tid come proposte; range occupato con
        trenta scheletri senza changeSet (2026-12-23)
      * [x] Lotto A scritto, provato sullo scratch, pagine e guide (2026-12-23)
        * [x] Q-S-5 e Q-S-8: `20261223-01` … `-05`, il CSV e il caricatore delle sorgenti, i pgTAP; provati sullo
          scratch (2026-12-23)
        * [x] EH-2: `20261223-06` (il costruttore con l'articolo, i sette dipendenti rimpiazzati sul posto) e `-07`
          (chi passa l'articolo); provati sullo scratch, rollback compresa (2026-12-23)
        * [x] Pagine `manual/` (sei) e le guide `sorgente-polimorfa`, `modello-documento-di-vendita`,
          `gestione-commesse` (2026-12-23)
      * [x] Lotto B scritto, provato sullo scratch, pagine e guide (2026-12-23)
        * [x] Q-S-10 (`20261223-08` … `-13`), F-13 (`-14`, `-15`), F-19 (`-16` … `-19`) coi loro pgTAP; provati
          sullo scratch, rollback compresa (2026-12-23)
        * [x] Pagine `manual/` (undici, più tre nuove), la nota di dominio del contatto predefinito e la guida
          `configurazione-e-gestione-parametri` (2026-12-23)
      * [x] Verifica critica (2026-12-23): prova e rollback confermate; aperta V-1 per Tid (§4.4)
      * [x] V-1 decisa da Tid, strada (b), e il `-05` allineato: la funzione giudica la FK a ogni chiamata;
        caso 18 in `config/test-sorgenti-livelli-v1`, riprovato sullo scratch (2026-12-23)
      * [x] Applicato da Tid su dbdev (`databasechangelog`: `20261223-01` … `-19` `EXECUTED`), pgTAP verdi col
        runner, doc rigenerata (2026-12-23)
      * [x] Tolti gli undici scheletri `20261223-20` … `-30`: i numeri tornano liberi (2026-12-23)
      * [x] Committato, su richiesta di Tid, da un indice privato: solo i file del giro (2026-12-23)
    * [ ] Le righe del §3.3 che non hanno ancora un giro: A1 (la catena d'area; «il livello arriva al minimo»), A2-9,
      C1 (`fn_get_stato_testata_documento`), G (il messaggio nella lingua di sessione), A1-1 (lo decide Tid), C1-1
      (quando si decide il modello di `target_table`)
      * [x] Il via di Tid alla ripresa (2026-12-23)
      * [x] Censito e analizzato sul catalogo di dbdev, in sola lettura; piano e scelte D-SP-1 … D-SP-4 per Tid
        (§4.4, 2026-12-23)
      * [x] Le scelte di Tid e il range: D-SP-1 … D-SP-4 accolte, `20261223-41` … `-60` (2026-12-23)
      * [x] Scritto, provato sullo scratch (rollback e mutazione comprese), pagine e guida dei permessi
        (`20261223-41` … `-57`, 2026-12-23; G-30 fuori, dentro Q-S-17)
      * [x] Verifica critica (2026-12-23): `20261223-58` e `-59`, i due COMMENT rimasti sul nome ritirato; riprovato
        sullo scratch
      * [x] Applicato da Tid su dbdev (`20261223-41` … `-60`), pgTAP verdi col runner, doc rigenerata; committato su
        richiesta di Tid (2026-12-23). Gli scheletri non ci sono più: `-58` … `-60` sono changeSet della verifica
      * [ ] Restano fuori dal giro: A1-1 (la decide Tid), C1-1 (aspetta il modello di `target_table`), G-30 (dentro
        Q-S-17)
  * [ ] Q-S-1: il BB del perimetro, i 13 adattatori vivi, il registro (dopo la richiesta al BE, §7)
    * [x] Censita di nuovo e analizzata sul catalogo di dbdev, in sola lettura; piano in tre passi e scelte
      D-PE-1 … D-PE-5 per Tid (§5.3, 2026-12-23)
    * [x] Le scelte di Tid: D-PE-1, D-PE-2, D-PE-3, D-PE-5 accolte; D-PE-4 rivista, gli involucri `COALESCE`
      escono dentro il giro (2026-12-23)
    * [x] Il via e il range, da `20261223-77` (Tid, 2026-12-23)
    * [x] Passo 1 (DB): il BB, i due presidi estesi, i chiamanti del DB sul BB, il ritiro degli adattatori che il
      BE non chiama (2026-12-23)
      * [x] Scritto e provato sullo scratch: `20261223-77` … `-86`, il pgTAP del BB, i due presidi con la prova
        in rosso, pagine e guide (2026-12-23, §5.3 «Esito del passo 1»)
      * [x] Verifica critica (`/verifica-db`, sessione nuova, 2026-12-23, §5.3 «Verifica critica del passo 1»)
      * [x] Apply, suite col runner, doc autogenerata (Tid, 2026-12-23)
      * [x] Commit, su richiesta di Tid (2026-12-23)
    * [ ] Passo 2 (BE): `via_sr` nel repository dei pagamenti e i due modelli del registro (§7)
    * [ ] Passo 3 (DB): il ritiro di `via_sr`, delle tre funzioni del registro e delle due tabelle
  * [x] Q-S-18: l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi, dal loop dei grant
    * [x] Il via di Tid alla ripresa, senza YAML (2026-12-23)
    * [x] Censito di nuovo e analizzato sul catalogo di dbdev, in sola lettura; piano e scelte D-TF-1, D-TF-2 per
      Tid (§5.2, 2026-12-23)
    * [x] Le scelte di Tid e il range: D-TF-1 e D-TF-2 accolte, `20261223-76` … `-81`, occupato coi segnaposto
      (2026-12-23)
    * [x] Scritto e provato sullo scratch, rollback e mutazioni comprese: il forward `20261223-76`, il loop, il
      provisioning, il pgTAP di postura, linee guida SQL §11.8 e dei trigger, due pagine `manual/` (2026-12-23)
    * [x] Verifica critica (2026-12-23, §5.2 «Esito della verifica critica»)
    * [x] Applicato da Tid, pgTAP verdi col runner, doc rigenerata (Tid, 2026-12-23)
    * [x] Committato su richiesta di Tid, coi soli file del giro (2026-12-23)
  * [ ] La misura di Q-S-2 (il costo della veste di sessione nelle policy) e l'allineamento delle 7 funzioni
  * [ ] Q-S-11, le righe e i kit: D-6, D-2, D-4, D-5, ognuno col pgTAP che costruisce il caso; la guida
    `distinta-dei-kit` §5 resta com'è, è il codice che la raggiunge
  * [ ] Q-S-6, la catena unica dell'indirizzo, dopo la rilettura della storia; la guida `gestione-degli-indirizzi`
    nello stesso giro
  * [ ] Q-S-17, il registro degli errori conserva i valori
  * [ ] Q-S-13, l'accensione del cambio password obbligato: richiesta al BE (§7)
* **Fase 6 — Il giro dei metadati** (§3.5), dopo i ritiri della fase 5
  * [ ] COMMENT al presente (l'elenco raccolto nel giro 0 è nell'archivio, §9), tolti gli oggetti che i giri 1 … 5
    hanno ricreato o ritirato
  * [ ] `script` nel presidio `dbops/test-comment-al-presente-v1`, per ultimo: prima sarebbe rosso
  * [ ] Le guide con nomi di brief o fotografie datate segnalate dal giro 0 (§8.2)
* **Fase 7 — Chiusura**
  * [ ] Suite pgTAP intera, archiviazione in `work-done/`
  * [ ] Il debito che resta va in un brief nuovo «aperto, non iniziato» (Q-S-4, le capability di vendita, è già uno),
    con un rimando breve nel registro

## 1. Il perimetro

Lo schema `script` contiene, al 2026-12-20, 467 funzioni (416 funzioni, 52 trigger function, `fn_log` con due
overload; 328 in plpgsql, 140 in sql) e 13 viste. Non ha tabelle. È la sede dei building block del DB, insieme a `dbops`:
guard e permessi, perimetro RLS, modello del documento, check delle azioni, righe, sorgente polimorfa, anagrafiche,
infrastruttura (log, parametri, tempo, audit).

Per leggerlo è diviso in nove aree. Un oggetto sta in una sola area, anche quando ne tocca due:

| Area | Oggetti | Che cosa |
| --- | --- | --- |
| A1 | 42 | permessi: guard, permessi effettivi ed ereditati, livelli e tetto d'area, azioni, super admin, override |
| A2 | 58 | accessi: credenziali, vesti, porte, login, TOTP, password, utente tecnico, identità di sessione |
| B | 58 | perimetro RLS: `fn_scope_*`, adattatori `via_*`, scope emittenti, guard di scrittura sull'emittente |
| C1 | 48 | modello del documento: `fn_doc_*`, `trgfn_doc_*`, capability `fn_available_actions_*`, stati |
| C2 | 56 | le check delle azioni dei documenti |
| D | 65 | righe del documento: trigger di riga e di componente, check d'articolo, posizioni, note, IVA, UoM |
| EH | 42 | sorgente polimorfa e segment key; check di pagamenti, magazzino, titoli IVA, utility, catasto, conti |
| F | 48 | anagrafiche: CF e P.IVA, indirizzi, stradario, contatti, billing account, cliente, ricerca |
| G | 63 | infrastruttura: log ed errori, parametri, tempo, audit e storico, codici, lucchetti, helper pgTAP |

Ogni difetto si regge sul **modello** (che cosa ammettono colonne, vincoli e corpi). I conteggi che compaiono sono
fatti datati al 2026-12-20, non motivi.

## 2. La forma della documentazione

Chiusa nel giro 0 (2026-12-20): le pagine `manual/` delle nove aree passano i controlli di `standard-guide.md`, e gli
oggetti senza pagina sono dettagli interni elencati area per area. Il censimento della forma e il racconto sono
nella [storia](../work-done/2026/brief-db-revisione-script-storia.md), §2 e §8.

## 3. Che cosa ha trovato il censimento

Conteggi per area, come li riportano i rapporti (le voci sono raggruppate per scoperta, non per oggetto):

| Area | CODICE (verif. + sosp.) | DOC-FALSA | MORTO | DUPLICATO/BB | Senza pagina | Guide non coerenti |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | 3 + 1 | 6 | 1 | 4 (+2 sosp.) | 2 | 5 |
| A2 | 3 + 1 | 4 | 0 | 3 | 12 | 3 |
| B | 1 + 3, 1 fragilità | 5 | 19 + 3 | 2 | 28 | 4 |
| C1 | 1 + 4 | 6 | 1 | 5 | 6 | 4 |
| C2 | 2 + 3 | 5 | 0 | 6 | 14 | 2 |
| D | 3 + 4 | 13 | 0 | 6 | 21 | 2 |
| EH | 2 | 5 | 1 | 4 | 17 | 3 |
| F | 3 + 3 | 3 | 4 | 4 | 11 | 2 |
| G | 6 + 4 | 15 | 4 | 4 | 13 | 3 |

### 3.1 Il codice contro la doc: i difetti più gravi

✅ Tutti corretti nei giri 1a, 1b, D-21 e nel codice di invocazione dell'annullo (2026-12-20 … 2026-12-22). La
tabella è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §3.1. I sospetti restano
nell'allegato: si verificano col pgTAP che li costruisce, nel giro che li tocca.

### 3.2 La doc che dice il falso

Corretta nel giro 0 (2026-12-20, [storia](../work-done/2026/brief-db-revisione-script-storia.md) §3.2 e §8).

### 3.3 Duplicati e candidati building block

Regola del 2, giudicata sul significato. Le coppie solo testualmente simili sono scartate nei rapporti, con il motivo.

**Copie della stessa regola** (si ritirano nel giro dell'estrazione). Le righe chiuse (D-21, A2-1, EH-12, il giorno
operativo) sono nell'archivio, §3.3:

| Id | La regola | Dove sta | Proposta |
| --- | --- | --- | --- |
| A1 | la catena d'area | `fn_resolve_livello_area` e ricopiata in `fn_get_user_permissions_map` | un BB `fn_get_permessi_effettivi_aree`, gemello di azioni e oggetti. **Scritto** (`20261223-41` … `-44`, 2026-12-23) |
| A1 | «il livello arriva al minimo» | `fn_area_consente_azione` e inline nei due guard di livello | una sede. **Scritto** (`20261223-45` … `-51`, 2026-12-23): `fn_livello_arriva_al_minimo`, il nome vecchio ritirato |
| A2-9 | quale veste si guarda | tre ordinamenti diversi (`fn_veste_di_riferimento`, `fn_get_auth_user_id_for_risorsa_umana`, `fn_denominazione_della_credenziale`) | una regola **Scritto** per `fn_get_auth_user_id_for_risorsa_umana` (`20261223-52`, 2026-12-23); `fn_denominazione_della_credenziale` ha un ordine suo dichiarato e non è una copia |
| A2-7 | la veste e l'identità di sessione | 366 letture inline nelle policy, 7 funzioni con due significati della GUC assente; la sede dichiarata la usa una sola funzione | Q-S-2 |
| B-13 | `check(u, resolve(modo, id))` | 32 adattatori `via_*`, e inline in più di 17 verbi | Q-S-1 |
| C1-B1 | l'ossatura della capability | 8 `fn_available_actions_*` di vendita, già divergenti su `can_change_state`, `reason`/`reasons`, il motivo «senza righe» | Q-S-4 |
| C1 | lo stato della testata | `fn_get_stato_testata_documento` ricopia la mappa di `fn_doc_stato_modello` per 7 testate | leggerla dal modello |
| C2-8 | i motivi del lotto | `fn_check_lotto_annullabile` e `_riportabile_a_draft`: quattro motivi su cinque copiati | in `fn_check_lotto_fatture_pre_fiscali` |
| C2-9 | sollevare il primo motivo | a mano in 5 consumatori, accanto a `fn_raise_primo_motivo_se_presente` | il BB esistente |
| C2-10 | rietichettare i motivi di una check primitiva | 10 copie | un BB |
| C2-11 | «validità finita» | inline in 4 corpi, accanto a `fn_validita_finita` | il BB esistente |
| EH-13 | righe e FK delle sorgenti | `fn_get_testata_id_di_riga` scrive a mano ciò che `config.sorgenti` dichiara | Q-S-8 |
| F-12, F-7 | quale indirizzo di tipo X | `fn_get_indirizzo` (col fallback fra tipi) e `fn_resolve_indirizzo_documento` (senza) | Q-S-6 |
| F-13 | lo snapshot dell'indirizzo | due gemelle `fn_snapshot_indirizzo*` | una sede |
| F-14 | il «proposto da parametro» | tre copie fra `script` e `anagrafiche` | Q-S-10 |
| F-19 | il contatto predefinito | la stessa query in tre punti | una sede |
| G | il messaggio nella lingua di sessione | `fn_get_messaggio`, `fn_log_and_raise_error` (che lo legge due volte), `fn_log_error_only` | una sede |
| A1-1 | «il rapporto di lavoro è in corso alla data operativa» (`ru.attivo`, `valido_dal`, `valido_al` contro `fn_data_operativa`) | `fn_veste_utilizzabile` e, dal giro 1a (`20261220-05`), `fn_get_uo_id_for_user`, che la riscrive per la veste tecnica | un BB del rapporto in corso, che le due chiamano: lo decide Tid (verifica del 2026-12-20) |
| C1-1 | la sorgente di una tabella | `trgfn_doc_stato_iniziale`, `trgfn_doc_stato_solo_dal_verbo` e, dal giro 1a, `trgfn_doc_guard_emittente_ba` cercano in `config.sorgenti` la riga di `TG_RELID` | un BB, quando si decide il modello: `target_table` **non è unica** (unici sono solo `codice` e `codice_interno`), e i tre lettori trattano in modo diverso le due righe; il guard del giro 1a lo rifiuta come errore di montaggio |

**Famiglie che non sono copie** (scelte volute, dette nei rapporti): i nomi-porta `fn_stato_*_id` sopra
`fn_stato_per_colonna_id`; le tre capability di magazzino; i guard di riga `erogazione_obbligatoria`,
`periodicita_canone`, `quantita_per_fonte` (ognuno con regola, codice e CHECK suoi); la famiglia CF e P.IVA (nessuna
copia dell'algoritmo).

### 3.4 Gli oggetti morti

Ricalcolati dalla sessione che coordina ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)): nessuna dipendenza in `pg_depend`, nessun corpo che li nomini fuori dai
commenti, nessun trigger, nessun file del backend fuori dai test, nessun CSV del seed. Restano i pgTAP che li provano.

**Senza chiamanti, ritirati** (2026-12-21, §4.3): 19 adattatori, sette funzioni, `script.log` e due viste;
l'elenco è nell'archivio, §3.4.

**Senza chiamanti, ma restano** (⚠️ corretto il 2026-12-20: fino all'analisi critica stavano nell'elenco sopra, e il
§4.3 li avrebbe ritirati contro la decisione Q-S-9):

* `fn_get_record_id_as_of` e `fn_get_snapshot_as_of`: corrette nel giro 1b (G-1), la guida dello storico le raccomanda;
* `fn_subentro_cliente` e `fn_get_conto_bancario_predefinito` (che una guida prescrive): aspettano il consumatore;
* `fn_disdetta_cliente`: come il subentro (Q-S-16, accolta).

⚠️ `fn_subentro_cliente` e `fn_get_conto_bancario_predefinito` sono verbi di un dominio, non resti: «nessun chiamante»
può voler dire «il consumatore non è ancora costruito». Per loro la domanda era diversa (Q-S-9, decisa). Il nome `log` che il primo
censimento dava come usato era un falso positivo (G-26). Vivi solo nei pgTAP perché il registro che dovrebbe guidarli
non lo legge nessuno: `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership` (B-11, Q-S-1).

### 3.5 I metadati

COMMENT delle 468 firme al 2026-12-20: 107 con «rev» o «latest review», 174 che citano un brief, 89 con un id di
changeSet, 152 con una data, 3 vuoti. Diversi elencano chiamanti che non chiamano più o che non esistono (A2-5, C1,
EH). Lo schema `script` non è nell'elenco del presidio `dbops/test-comment-al-presente-v1`: entra lì nel giro dei
metadati, così il difetto non rientra.

### 3.6 Le guide

Le guide indietro sono aggiornate nel giro 0 ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §3.6 e §8). Restano le parti contraddette dal codice.
Le decisioni sono prese (2026-12-20): ogni guida si riallinea nel giro che costruisce la sua decisione. La riga di
`emittenti-fiscali` (Q-S-3, giro 1b) è nell'archivio, §3.6.

| Guida | Che cosa | Decisione |
| --- | --- | --- |
| `gestione-degli-indirizzi` r. 155–159, 196, 198, 806 (al 2026-12-20) | dicono che processi e documenti scelgono l'indirizzo con la catena fra tipi o con `fn_get_indirizzo`; il codice dei documenti non lo fa | Q-S-6 |
| `distinta-dei-kit` §5 | il componente si giudica solo quando il legame nasce o cambia | Q-S-11 |
| `contratto-guc-app` §6 | la sede della veste di sessione | Q-S-2 (la misura) |
| `contratto-guc-app` §5.1 | usa ancora `fn_scope_ef_whitelist` e `fn_scope_ba_ownership` come esempi | cadono con Q-S-1 |

## 4. I lavori proposti

EH-12 è chiuso nel giro della mail ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §4.1).

### 4.2 Giro 1: i difetti verificati

✅ Chiuso: 1a applicato il 2026-12-20, notte, 1b il 2026-12-21, D-3 il 2026-12-21. Il piano, l'esito voce per voce,
le scelte della sessione e le verifiche sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md),
§4.2, con la stessa numerazione: i changeSet e i pgTAP che citano «§4.2» la trovano lì.

### 4.3 Ritiri

⚠️ Riscritto il 2026-12-20: prima diceva «i morti del §3.4, dopo Q-S-1 e Q-S-9», e teneva insieme oggetti che non
dipendono da niente e oggetti che aspettano un building block.

* ✅ **Subito, col via** (fatto il 2026-12-21): il primo elenco del §3.4. I 19 adattatori senza chiamanti non aspettano il BB di Q-S-1: nessuno
  li chiama, e ritirarli non cambia nessun lettore. `fn_get_vie_discendenti` è fra questi (Q-S-20, accolta).
* **Con il giro di Q-S-1** (§4.4): i 13 adattatori vivi, `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`,
  `fn_scope_fornitore_ownership` e le due tabelle del registro.
* **Non si ritirano**: il secondo elenco del §3.4.

Ogni ritiro toglie anche i pgTAP che provano l'oggetto, la pagina `manual/` e le righe delle guide che lo prescrivono.

✅ **Il primo elenco è ritirato** (`20261221-30` … `-34`, 2026-12-21): esito, censimento e prova nell'archivio, §4.3.
**Resta**: altre undici policy hanno un COMMENT che nomina un adattatore ancora vivo. Vanno col giro di Q-S-1, che
ritira quegli adattatori. ⚠️ Riletto il 2026-12-23 (§5.3 «Esito del passo 1»): sei nominano un adattatore che il
passo 1 ritira e sono riscritti in `20261223-86`; quattro nominano `via_sr` e vanno col passo 3; uno nomina
`via_efba`, che resta.

### 4.4 Building block e sedi uniche

Le righe del §3.3, nell'ordine di Tid. Quelli che cambiano un contratto letto dal backend chiedono una richiesta al
team BE/FE (§7).

* **Q-S-1, il perimetro.** Un BB al posto dei 13 adattatori vivi e delle composizioni inline; il registro si ritira.
  È un cambio di modello: revoca il §4.4 di `work-done/2026/sviluppo-multi-face-auth.md` (2026-04-18), che ha creato
  `config.scope_policy` e `config.identita_scope_bindings` (`20260418-50`, `-51`) come sede generale degli scope. Il
  giro ha la sezione «Garanzie ritirate» per le due tabelle. Il BE ne ha due lettori (§7). ⚠️ Corretto dal §5.3
  (2026-12-23): gli adattatori che il BB sostituisce sono 12, `via_efba` è un'altra domanda; il piano è in tre passi.
* ✅ **D-21, il prezzo in attesa sui componenti**, con D-1, D-7 e Q-S-14: `20261221-35` … `-39`, chiuso il
  2026-12-21 (`d97340618`). Il giro, chi scrive sui componenti e la verifica sono nell'archivio, §4.4.
* ✅ **Le copie nelle check dei documenti: C2-8, C2-9, C2-11** (analisi del 2026-12-22, in sola lettura sul catalogo di
  dbdev; scritto, provato, verificato, applicato da Tid, pgTAP verdi col runner e doc rigenerata lo stesso giorno). Il primo giro delle sedi uniche che scelgo: è
  tutto DB, non cambia nessun contratto letto dal BE, e i BB ci sono già quasi tutti. C2-10 (i motivi rietichettati di
  bolla, reso e documenti interni, BB nuovo) va nel giro dopo: tocca altre check e un'altra famiglia di codici.

  **Che cosa esiste già**:

  | Oggetto | Che cosa garantisce | Chi lo prova |
  | --- | --- | --- |
  | `script.fn_raise_primo_motivo_se_presente` | solleva il primo motivo coi suoi `valori`, e l'elenco intero nel contesto | `script/test-rubinetto-primo-motivo-v1.sql` |
  | `dbops.vw_punti_primo_motivo` | i siti che sollevano il primo motivo a mano; quelli la cui check non emette `valori` sono il debito | stesso test, caso 4: soglia 6, «può solo calare» |
  | `script.fn_validita_finita` | la fine c'è ed è passata alla data operativa | i pgTAP del listino; il COMMENT la limita alle versioni di listino |
  | `script.fn_check_fatture_con_rettifiche`, `_con_plafond_consumato` | i motivi delegati delle tre porte di reset | i pgTAP dei reset |

  **Il fatto** (catalogo di dbdev, 2026-12-22). Il debito della vista sono quattro verbi, tutti su check senza `valori`:
  `vendite.fn_annulla_lotto_da_draft`, `fn_riporta_lotto_a_draft`, `fn_elimina_fattura_da_lotto`,
  `fn_riporta_attivita_da_emettere`. Compongono la frase dal `dettaglio` del primo motivo. Il quinto sito di C2-9, il
  guard dell'annullo del preventivo, è passato all'helper nel giro 1a (`20261220-09`). Un sesto fa lo stesso gesto con
  il codice scritto a mano: `vendite.fn_cleanup_fatture_by_ids`, sui motivi di rettifiche e plafond. Le due check del
  lotto ripetono i motivi 3-5 (numerate, rettifiche, plafond) e differiscono solo nel motivo 1; la sede che si dichiara
  «i motivi sul versante fatture», `fn_check_lotto_fatture_pre_fiscali`, ne ha uno solo. Il «validità finita» è
  scritto a mano in `fn_check_preventivo_accettabile`, `fn_check_preventivo_emettibile`,
  `vendite.fn_chiudi_preventivi_scaduti` e `vendite.fn_cessa_contratti_scaduti`.

  **Che cosa si fa**:

  1. **C2-9.** Le check emettono `valori` (il `dettaglio` come testo, che è ciò che la frase riceve oggi):
     `fn_check_lotto_annullabile`, `fn_check_lotto_riportabile_a_draft`, la sede del punto 2,
     `fn_check_fattura_eliminabile_da_lotto`, `fn_check_attivita_riportabile_da_emettere`,
     `fn_check_fatture_con_rettifiche` e `fn_check_fatture_con_plafond_consumato` (le due delegate: senza i loro
     `valori` il motivo delegato uscirebbe col `%s`). I quattro verbi passano a `fn_raise_primo_motivo_se_presente`;
     il bersaglio di `fn_riporta_attivita_da_emettere` passa in `p_context_extra`. Il caso 4 del presidio scende da
     «≤ 6» a «= 0», e la guida degli errori non parla più di sei siti in debito.
  2. **C2-8.** Nasce `script.fn_check_lotto_fatture_demolibili(p_lotto_id)`: i motivi 2-5 di oggi, nello stesso
     ordine. Le due check del lotto tengono il loro motivo 1 e chiamano la sede. `fn_check_lotto_fatture_pre_fiscali`
     non ha altri chiamanti e si ritira nello stesso giro.
  3. **C2-11.** Le quattro sedi chiamano `fn_validita_finita`; il COMMENT del BB perde «per le versioni di listino».
     Nei due job si guarda il piano prima e dopo: il BB è SQL `BEGIN ATOMIC` STABLE, e il filtro deve restare quello
     di oggi.

  **Scelte della sessione** (entrate con l'apply di Tid, 2026-12-22):

  * `fn_cleanup_fatture_by_ids` passa anche lei all'helper. La guida dice che il codice letterale vuole
    `fn_log_and_raise_error`, ma qui il letterale è la copia del codice che il motivo porta già: è lo stesso gesto del
    primo motivo. Il contesto (`detail`, `fatture_ids`) resta uguale;
  * il nome nuovo al posto di `fn_check_lotto_fatture_pre_fiscali`: dopo il giro la sede guarda anche numerate,
    rettifiche e plafond, e il nome di oggi direbbe il falso.

  **Comportamento**: stessi codici, stesse frasi, stesso ordine dei motivi. Nel contesto i motivi hanno una chiave in
  più, `valori`. **Garanzie ritirate**: nessuna. **Nessuna richiesta al BE**: i motivi del lotto li legge
  `fn_available_actions_lotto`, la chiave in più non cambia `reason`, `reason_key` e `dettaglio`. Da censire prima di
  scrivere: un lettore applicativo che confronti l'oggetto del motivo per intero.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui 16 oggetti): `fatturazione` (le porte del reset, coi loro
  codici) **coerente**; `gestione-preventivi` (la scadenza è l'ultimo giorno valido, senza data non scade) **coerente**;
  `processi-pgagent-funzionali` (i due job sotto la porta) **coerente**; `Messaggi-di-Errore-e-Generazione-Log`
  §«Due funzioni per sollevare» **indietro** dopo il giro (i sei siti in debito): si aggiorna nello stesso giro.
  Orfani: le check del lotto e delle attività, `fn_validita_finita`, `fn_riporta_attivita_da_emettere`. Sono dettagli
  interni delle porte che la guida della fatturazione descrive; nessuna guida da scrivere.

  **ChangeSet stimati**: 18. Il range lo dà Tid.

  **Scritto** (2026-12-22): `20261222-09` … `-27`, diciannove changeSet. Il diciannovesimo è la forma a due
  argomenti del BB, qui sotto. Il segnaposto vuoto `20261222-28` è tolto a giro chiuso: il numero torna libero.

  | ChangeSet | Che cosa |
  | --- | --- |
  | `-09`, `-10` | nasce `script.fn_validita_finita(date, date)`; la forma a un argomento la chiama con la data operativa, e il COMMENT perde «per le versioni di listino» |
  | `-11` | nasce `script.fn_check_lotto_fatture_demolibili`: non pre-fiscali, numerate, rettifiche, plafond, con `valori` |
  | `-12`, `-13` | le due delegate, rettifiche e plafond, portano `valori` |
  | `-14`, `-15` | le due check del lotto tengono il motivo 1, con `valori`, e chiamano la sede |
  | `-16` | si ritira `script.fn_check_lotto_fatture_pre_fiscali` |
  | `-17`, `-18` | `fn_check_fattura_eliminabile_da_lotto` e `fn_check_attivita_riportabile_da_emettere` portano `valori` |
  | `-19` … `-22` | i quattro verbi sollevano con l'helper; il bersaglio delle attività va in `p_context_extra` |
  | `-23` | `vendite.fn_cleanup_fatture_by_ids` solleva con l'helper, con `detail` e `fatture_ids` nel contesto |
  | `-24`, `-25` | le check d'accettazione e d'emissione del preventivo chiamano il BB |
  | `-26`, `-27` | i due job chiamano la forma a due argomenti con `(SELECT script.fn_data_operativa())` |

  **Una scelta in più, nata scrivendo** (entrata con l'apply di Tid, 2026-12-22): la forma a due argomenti. Il BB a un argomento
  chiama `fn_data_operativa`, che è plpgsql STABLE; incorporato nel filtro di un job, la chiamata passerebbe a ogni
  riga, dove oggi la sottoselezione la calcola una volta (InitPlan, §13.2 delle linee guida). Il piano di dbdev
  (2026-12-22, `fn_chiudi_preventivi_scaduti`) lo conferma: costo stimato da 78 a 490 col BB a un argomento. La forma
  a due riceve il giorno; la regola resta in un punto solo, perché la forma a uno chiama l'altra. Il piano dei due
  job, dopo l'estratto, è quello di oggi.

  **Censimento dei lettori** (2026-12-22, in lettura): nel DB, i chiamanti di ogni check toccata da `pg_depend` e dai
  corpi; nel backend, `vendite_repository.py` legge il primo motivo con `sql_lateral_primo_motivo` (`reason`,
  `reason_key`) e la lista delle attività riportabili passa `motivi` come lista di dizionari; il frontend legge
  `reason`. Nessuno confronta il motivo per intero: **nessuna richiesta al BE**. Nessuna menzione di
  `fn_check_lotto_fatture_pre_fiscali` nei CSV né nel backend.

  **Provato** (scratch, `prova_changeset.py` coi 51 pgTAP dei nomi toccati, 2026-12-22): l'estratto passa per intero.
  Verdi tutti, salvo i rossi che c'erano già e restano identici con e senza l'estratto:
  `test-soglia-congelamento-sede-unica` (2), `test-capability-annulla-aspetto-e-stato-leggibile` (4),
  `test-fn-raise-primo-motivo-se-presente` (1), `test-annullamento-chiude-la-vita` (1), `test-contratto-al-modello` (1),
  `test-note-riga-fattura-dalla-generazione` (1), `test-porta-reset-lotto-e-fondo` (3),
  `test-reset-fattura-plafond-consumato` (1). Sono rossi dello scratch, da rileggere col runner. Dopo l'estratto: una
  firma per nome, due per `fn_validita_finita`, la sede nuova con l'ACL delle sorelle, `SECURITY`, `search_path`, `ROWS`
  e ACL dei corpi ricreati identici al vivo.

  **pgTAP**: nuovo `script/test-check-lotto-motivi-valori-v1.sql` (15: i motivi del lotto e della fattura coi
  `valori` accanto al `dettaglio`, la frase resa dal verbo dell'annullo senza `%s`, la tavola della forma a due
  argomenti, la forma dei due job). `script/test-rubinetto-primo-motivo-v1.sql`: il caso 4 a zero, il 5 da 84 a 89, il
  6 su un testimone costruito in `pg_temp`, perché `fn_cleanup_fatture_by_ids` non è più l'esempio del codice
  letterale. `vendite/test-stato-fiscale-dal-vocabolario-v1.sql` e `vendite/test-available-actions-lotto-v1.sql`
  prendono il nome nuovo.

  **Pagine e guide** (2026-12-22): le pagine `manual/` delle undici check e BB e delle sette funzioni di `vendite`;
  la pagina della sede è rinominata (`fn_check_lotto_fatture_demolibili.md`); la pagina autogen di
  `fn_check_lotto_fatture_pre_fiscali` cade alla rigenerazione. `Messaggi-di-Errore-e-Generazione-Log` §«Due funzioni
  per sollevare» e `linee-guida-sql` §5: **indietro**, allineate (niente più siti in debito: l'helper presuppone i
  `valori`, e la check che non li emette li impara). `fatturazione`, `gestione-preventivi`,
  `processi-pgagent-funzionali`, `pgtap-come-si-scrive-un-test`: **coerenti**.

  **Verifica critica** (`/verifica-db`, sessione nuova, 2026-12-22). Nessun changeSet del giro è applicato (né dbdev
  né scratch). I diciannove corpi confrontati col vivo di dbdev (`pg_get_functiondef`): cambiano solo `valori`, la
  chiamata alla sede, l'helper e il BB; testate, `SECURITY`, `search_path` e il contesto dell'errore restano quelli di
  oggi (`lotto_id`, `fattura_id`, `attivita_fatturabili_ids`, `bersaglio`, `detail`, `fatture_ids`, poi `motivi`).
  Ogni codice sollevato ha un solo `%s` nel catalogo e ogni motivo un solo valore. Nessun difetto nei changeSet.
  Un pgTAP mancante, aggiunto: nessun test leggeva la frase e il bersaglio del rifiuto di
  `fn_riporta_attivita_da_emettere`, e il bersaglio ora passa da `p_context_extra`.
  `vendite/test-riporta-attivita-da-emettere-v1.sql` ha il test 16 (frase riempita, nessun `%s`, canale `DATATYPE`
  `COMMESSA:<id>,FATTURA:<id>`): verde con e senza l'estratto, cioè il comportamento è quello di oggi. Prova: estratto
  `-09` … `-27` per intero con questo test, con `script/test-check-lotto-motivi-valori-v1` (15/15) e con
  `script/test-rubinetto-primo-motivo-v1` (7/7). Resta senza un caso costruito il valore dei motivi numerate,
  rettifiche e plafond nella frase: lo garantisce il corpo, e i test del plafond leggono solo un frammento della frase.
  Fuori dal giro, da guardare in un giro suo: due lettori del listino chiamano il BB a un argomento dentro un filtro
  (`vendite.fn_versioni_listino_da_chiudere`, `catalogo.fn_articolo_righe_vive_non_ammesse`), su poche righe; il
  COMMENT di `script.fn_raise_primo_motivo_se_presente` dice che tace su un non-array, mentre il corpo lo lascia
  sollevare 22023. Sono una voce del piano (§0).

  **Chiuso** (2026-12-22): Tid applica `-09` … `-27`, i pgTAP sono verdi col runner, la doc auto-generata è
  rigenerata (la pagina di `fn_check_lotto_fatture_pre_fiscali` è caduta). Committato in `5c285271d` (PR #537).

* **C2-10, i motivi delegati, coi due residui del giro delle check** (analisi del 2026-12-22, in sola lettura sul
  catalogo di dbdev). Tutto DB, nessun contratto letto dal BE cambia. Via, range `20261222-28` … `-36` e sì a
  D-C10-1 … 3: Tid, 2026-12-22.

  **Il fatto** (catalogo di dbdev, 2026-12-22). Quattro check di magazzino prendono il primo motivo di una check
  primitiva (`fn_check_riga_magazzino`, `fn_check_registro_chiuso`, `fn_check_disponibilita_uscita`) e lo vestono da
  motivo del documento: il `codice` e i `valori` restano della primitiva, così la frase dell'errore è quella di
  sempre; `reason` e `reason_key` diventano del documento, perché il pulsante parla del documento; il `dettaglio` della
  primitiva si fonde con le chiavi del documento. È la stessa regola (la pagina `manual/` di
  `fn_check_documento_interno_registrabile` la scrive: «cambia solo il vestito che serve al pulsante»), scritta a mano
  in dieci punti:

  | Check | Primitiva → motivo del documento | `riga_reason` nel dettaglio |
  | --- | --- | --- |
  | `fn_check_ddt_merce` | riga di magazzino → `MERCE_NON_PRELEVABILE`; registro → `REGISTRO_CHIUSO`; disponibilità → `MERCE_NON_DISPONIBILE` | sì, no, sì |
  | `fn_check_reso_merce` | riga di magazzino → `MERCE_NON_RICOLLOCABILE`; registro → `REGISTRO_CHIUSO` | sì, no |
  | `fn_check_reso_annullabile` | disponibilità → `RESO_MERCE_USCITA`, col **codice suo** (`E_RESO_ANNULLO_MERCE_USCITA`) e il codice della primitiva in `causa` | no |
  | `fn_check_documento_interno_registrabile` | riga di magazzino → `RIGHE_NON_POSTABILI`; registro → `REGISTRO_CHIUSO`; inventario → `MERCE_GIA_USCITA`; movimento → `MERCE_NON_DISPONIBILE` o `SERIALE_FUORI_POSTO` | sì, no, sì, no |

  Le copie hanno già divergito su `riga_reason` e `riga_reason_key`: cinque le scrivono, cinque no, senza una regola
  che lo decida. Nel movimento del documento interno la `reason` della primitiva è sovrascritta con
  `MERCE_NON_DISPONIBILE` prima di vestirla, e quella vera (`GIACENZA_INSUFFICIENTE`, `MERCE_BLOCCATA_PER_ALTRI`) si
  perde. Il «primo articolo col giorno chiuso» è scritto identico in `fn_check_ddt_merce` (4-bis) e in
  `fn_check_reso_merce` (3-bis), e in forma diversa nel motivo 4 del documento interno (riga per riga, due magazzini
  nel trasferimento); tutti e tre chiamano `fn_check_registro_chiuso` due volte, nel filtro e nella colonna. Il costo è
  una chiamata in più per articolo chiuso, non per articolo: è forma, non prestazione.

  **Che cosa non è una copia** (censito e scartato): la forma ridotta di `fn_check_fattura_eliminabile_da_lotto` e di
  `fn_check_riga_contabile_modificabile`, che sostituisce la sola `reason_key` e lascia `codice`, `reason` e
  `dettaglio` del motivo: è un'altra regola («lo stesso motivo, detto per questo gesto»), e la seconda compone la
  chiave dalla `reason`; le `*_reason_valori` delle capability di bolla, ordine, offerta e documento interno, che
  appiattiscono il primo motivo nel contratto della capability (Q-S-4).

  **Che cosa si fa**:

  1. **Il BB del motivo delegato.** Nasce `script.fn_motivo_delegato(p_motivo jsonb, p_etichetta jsonb, p_dettaglio
     jsonb DEFAULT '{}')`, SQL `BEGIN ATOMIC` IMMUTABLE: `codice` dall'etichetta se c'è, se no della primitiva;
     `reason` e `reason_key` dall'etichetta; `dettaglio` = quello della primitiva, poi `p_dettaglio`, poi
     `riga_reason` e `riga_reason_key` della primitiva; `valori` della primitiva. Un motivo NULL torna NULL: il
     chiamante tiene il suo `IF v_primo IS NOT NULL`. L'etichetta è un `jsonb_build_object('reason', …, 'reason_key',
     …)` scritto dal chiamante: così la chiave resta letterale accanto a `'reason_key'`, ed è la forma che
     `scripts/check_i18n_keys.py` (controllo 4) vede. Un parametro `p_reason_key => '…'` non lo vedrebbe.
  2. **I dieci punti lo chiamano.** Nel movimento del documento interno si toglie la sovrascrittura della `reason`:
     l'etichetta dice `MERCE_NON_DISPONIBILE` (o `SERIALE_FUORI_POSTO` per il ramo del seriale: ⚠️ dal 2026-12-23 il seriale non passa dal BB, vedi «Il seriale non passa dal BB»; il motivo lo
     costruisce da sé), e `riga_reason` porta quella della primitiva. `causa` dell'annullo del reso resta nel
     `p_dettaglio`, com'è oggi.
  3. **Il BB del primo registro chiuso.** Nasce `script.fn_primo_registro_chiuso(p_magazzini bigint[], p_articoli
     uuid[], p_giorno date)`, che torna il primo motivo di `fn_check_registro_chiuso`, articolo per articolo e
     magazzino per magazzino nell'ordine degli array, chiamandola una volta per coppia. Lo chiamano la bolla e il reso
     (un magazzino, gli articoli nell'ordine della prima riga) e il documento interno (uno o due magazzini, gli
     articoli nell'ordine delle righe; la riga del motivo è la prima riga con quell'articolo, ed è la stessa che
     trova oggi l'`ORDER BY r.id, m.ordine`).
  4. **I due residui.** `vendite.fn_versioni_listino_da_chiudere` e `catalogo.fn_articolo_righe_vive_non_ammesse`
     chiamano la forma a due argomenti con `(SELECT script.fn_data_operativa())`, come i due job. Gli altri sei
     lettori della forma a uno la chiamano su una variabile, una volta: restano. Il COMMENT di
     `fn_raise_primo_motivo_se_presente` si riscrive al presente: tace su NULL e sull'array vuoto, e un non-array
     fallisce. È il corpo ad avere ragione: la pagina `manual/` e il commento nel corpo dicono lo stesso, e il
     COMMENT è il solo a dire il contrario.

  **Le scelte per Tid**:

  | # | Domanda | Proposta |
  | --- | --- | --- |
  | D-C10-1 | `riga_reason` e `riga_reason_key` nel `dettaglio` di ogni motivo delegato, anche dove oggi mancano (i tre registri, l'annullo del reso, il movimento del documento interno)? | sì: è la traccia del motivo di partenza, e la divergenza di oggi non ha una regola sotto. Il `dettaglio` guadagna due chiavi, nessuna ne perde |
  | D-C10-2 | il «primo registro chiuso» in un BB anche per il documento interno, che lo chiede riga per riga e su due magazzini? | sì: il significato è lo stesso («il primo articolo del documento col giorno chiuso»), e la forma del BB a due array lo copre |
  | D-C10-3 | la forma ridotta (fattura eliminabile, riga contabile modificabile) fuori dal giro? | sì: è un'altra regola, e un BB con la chiave come parametro la toglierebbe al presidio delle chiavi i18n |

  **Comportamento**: stessi codici, stesse frasi, stessi `reason` e `reason_key`, stesso ordine dei motivi. Con
  D-C10-1 il `dettaglio` dei cinque punti senza `riga_reason` guadagna due chiavi. **Garanzie ritirate**: nessuna.
  **Censimento dei lettori** (2026-12-22, in lettura): nel backend e nel frontend nessuno legge `riga_reason`,
  `riga_reason_key` né `causa` di un motivo (le occorrenze di `causa` sono dei presidi, un'altra cosa); le capability
  leggono `reason`, `reason_key` e `valori`. Nessun pgTAP nomina `riga_reason`; dei tredici che provano le quattro
  check, nessuno confronta il `dettaglio` per intero (da riconfermare con la prova). **Nessuna richiesta al BE**.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui nove oggetti): `gestione-magazzino`, `gestione-ddt`, le note
  `magazzino/_documenti-interni` e `_dominio-magazzino` (le check, chi le solleva e chi le legge) **coerenti**: non
  descrivono la forma del `dettaglio`; `gestione-listini` (il lettore delle versioni da chiudere) **coerente**;
  `Messaggi-di-Errore-e-Generazione-Log` **coerente** (non dice niente del non-array). Indietro, nello stesso giro,
  le pagine `manual/` delle quattro check, dei due lettori del listino e di `fn_raise_primo_motivo_se_presente`.
  Orfani: `fn_check_reso_merce`, `fn_validita_finita`, `fn_articolo_righe_vive_non_ammesse`, dettagli interni di
  porte che le guide descrivono; nessuna guida da scrivere.

  **ChangeSet stimati**: 9. I due BB; le quattro check; il COMMENT dell'helper; i due lettori del listino. Il pgTAP
  nuovo `script/test-motivo-delegato-v1.sql` prova i due BB (la tavola del motivo delegato col codice proprio e senza,
  il NULL, l'ordine delle fusioni; il primo registro chiuso con due magazzini e due articoli costruiti) e, per ogni
  check, un motivo delegato con `riga_reason` accanto a `codice` e `valori` della primitiva.

  **Scritto** (2026-12-22): `20261222-28` … `-36`, nove changeSet, come stimato.

  | ChangeSet | Che cosa |
  | --- | --- |
  | `-28` | nasce `script.fn_motivo_delegato(jsonb, jsonb, jsonb)`, SQL `BEGIN ATOMIC` IMMUTABLE |
  | `-29` | nasce `script.fn_primo_registro_chiuso(bigint[], uuid[], date)`, plpgsql STABLE INVOKER, esce alla prima coppia |
  | `-30`, `-31` | bolla e reso: i motivi delegati dal BB, il giorno chiuso dal BB |
  | `-32` | l'annullo del reso: il motivo della merce dal BB, col codice suo nell'etichetta |
  | `-33` | il documento interno: i quattro motivi delegati, il giorno chiuso dal BB; la `reason` della merce non si sovrascrive più |
  | `-34` | il COMMENT di `fn_raise_primo_motivo_se_presente`, al presente: un non-array fallisce |
  | `-35`, `-36` | i due lettori del listino chiamano la forma a due argomenti di `fn_validita_finita` |

  **Scelte nate scrivendo**:

  * ⚠️ superata dalla correzione del 2026-12-23 (sotto, «Il seriale non passa dal BB»): nel movimento del documento
    interno l'etichetta era una per ramo (`SERIALE_FUORI_POSTO` o `MERCE_NON_DISPONIBILE`), ognuna con la chiave in
    chiaro: prima la chiave usciva da un `CASE` dentro `'reason_key'`, che il controllo 4 di `check_i18n_keys.py` non
    vede. Le due chiavi restano in chiaro anche dopo la correzione;
  * la riga del motivo del giorno chiuso, nel documento interno, si ricava dagli stessi due array (articoli e prima
    riga di ognuno) con cui si chiede il BB: nessuna seconda query;
  * ⚠️ `%TYPE[]` non è sintassi in firma: i due array del BB sono `bigint[]` e `uuid[]`, col motivo scritto accanto;
    `p_giorno` e le variabili restano ancorati. Nel `DECLARE` `%TYPE[]` vale, e le variabili nuove lo usano.

  **Provato** (scratch, `prova_changeset.py`, 2026-12-22): l'estratto passa per intero, catalogo identico dopo il
  `ROLLBACK`. Coi pgTAP che nominano gli oggetti toccati o i loro verbi (70, ne girano 69): verdi tutti, salvo i rossi che c'erano già e
  restano identici con e senza l'estratto (`test-blocco-manuale-e-porta-lotto3` 1, `test-porta-ledger` 4,
  `test-capability-annulla-aspetto-e-stato-leggibile` 4, `test-doc-verbo-comune-e-porta` 2,
  `test-fn-available-actions-ddt-reason-catch-all` 1, `test-fn-raise-primo-motivo-se-presente` 1,
  `test-ddt-righe-evase-dall-ordine` 2, `test-esecutivi-ba-coppia` 1: rossi dello scratch, da rileggere col runner).
  I quattro test toccati sono rossi senza l'estratto e verdi con (la prova di mutazione). Non girato nella prova:
  `vendite/test-documenti-numerazione-trasloco-v1`, che non apre con `BEGIN;`: lo vede il runner. Attributi delle sette
  funzioni ricreate identici al vivo (`provolatile`, `prosecdef`, `proconfig`, `procost`, `prorows`, `proacl`);
  i due BB hanno l'ACL della primitiva. `plpgsql_check` sui corpi: gli stessi quattro avvisi del vivo (i `PERFORM`
  di sollevamento), nessuno nuovo. Cancelli statici verdi (COMMENT al presente, letterali, forme, preambolo e testo
  di catalogo dei pgTAP).

  **pgTAP**: nuovo `script/test-motivo-delegato-v1.sql` (7: la tavola del BB e il presidio «nessuno fonde più a mano
  il dettaglio di un motivo d'altri», col gemello «le quattro check chiamano il BB»).
  `magazzino/test-inventario-alla-data-v1.sql` da 31 a 37: il giorno chiuso su trasferimento, bolla e reso col
  vestito e i valori della primitiva, l'ordine e i vuoti di `fn_primo_registro_chiuso`, e (dalla verifica critica) la
  riga del motivo su un documento interno con più righe.
  `magazzino/test-documenti-interni-merce-e-identita-v1.sql` (1) e `vendite/test-check-reso-annullabile-v1.sql` (6)
  leggono anche `riga_reason`: sotto `MERCE_NON_DISPONIBILE` c'è `GIACENZA_INSUFFICIENTE`. ⚠️ Il test 9 dello stesso
  file, che nella prima stesura voleva `riga_reason` anche sul seriale, dal 2026-12-23 ne vuole l'assenza, e nasce il
  26 (sotto, «Il seriale non passa dal BB»).

  **Pagine e guide** (2026-12-22): nascono le pagine `manual/` dei due BB; aggiornate quelle delle quattro check, di
  `fn_check_registro_chiuso`, di `fn_validita_finita` e dei due lettori del listino. La pagina di
  `fn_raise_primo_motivo_se_presente` diceva già il giusto. `scripts/guide_coinvolte.py` sui nove file dà 35 guide,
  perché conta le tabelle lette dai corpi anche nelle parti che non cambiano; quelle che descrivono le parti cambiate
  (`gestione-magazzino` §6.3 e §6.4, `gestione-ddt`, `gestione-listini`, `Messaggi-di-Errore-e-Generazione-Log`) sono
  **coerenti**.

  **Verifica critica** (`/verifica-db`, sessione nuova, 2026-12-23). I sette corpi riscritti confrontati con la doc
  auto-generata: cambiano solo i punti dichiarati; i changeSet non sono applicati né su dbdev né sullo scratch. Un
  difetto, corretto: la riga del motivo del giorno chiuso su un documento interno (`v_righe[array_position(…)]`) era
  provata solo con documenti di una riga, dove la posizione è sempre la prima; nasce il test 37 di
  `test-inventario-alla-data-v1`, una rettifica con tre righe (W aperto, poi Y e X chiusi) che vuole la riga di Y.
  Il presidio 7 di `test-motivo-delegato-v1` letto sul catalogo di dbdev: oggi le sole quattro check hanno la forma
  a mano, dopo l'apply il conteggio va a zero. Riprovato sullo scratch con il `search_path` del runner: estratto
  intero, i quattro pgTAP toccati verdi con l'estratto (7, 37, 25, 16), catalogo identico dopo il `ROLLBACK`.

  **Il seriale non passa dal BB** (Tid, 2026-12-23, dopo la verifica). Il seriale fuori posto non viene da una
  `fn_check_*`: il motivo lo compone la check del documento interno. Passando dal BB usciva con `riga_reason` uguale
  alla sua `reason` e `riga_reason_key` nullo, e l'etichetta si sceglieva rileggendo la `reason` appena scritta. Nel
  `-33`, non applicato, il motivo del seriale nasce ora completo dove si decide (codice, `reason`, `reason_key`,
  dettaglio col documento, valori) e torna subito; il BB resta per la sola merce, con l'etichetta fissa
  `MERCE_NON_DISPONIBILE`. La regola: `riga_reason` c'è se e solo se il motivo viene da una primitiva. Rispetto al
  vivo il motivo del seriale è identico (stesse chiavi del dettaglio; `gia_spostato` vale 0, come prima, perché il
  seriale si giudica prima del fisico). Il test 9 di `test-documenti-interni-merce-e-identita-v1` vuole l'assenza di
  `riga_reason` e le chiavi del documento; nasce il 26 (plan da 25 a 26) per il ramo del seriale in uscita, che non
  aveva un caso costruito: lo stesso seriale scaricato due volte, la seconda riga lo trova assente. COMMENT e pagine
  `manual/` allineati. Riprovato sullo scratch col `search_path` del runner: estratto intero, i quattro pgTAP verdi
  con l'estratto (7, 37, 26, 16); il 9 e il 26 sono verdi anche senza, cioè il motivo del seriale è quello del vivo.

  **Chiuso** (2026-12-23): Tid applica `-28` … `-36` su dbdev, col `-33` corretto dopo la verifica: il documento
  interno chiama `fn_motivo_delegato` nei quattro motivi che vengono da una primitiva (la riga, il giorno chiuso, la
  merce già uscita, la merce del movimento), e il seriale fuori posto nasce completo nella check, senza passare dal BB.
  Il vivo di dbdev lo conferma (quattro chiamate al BB, una a `fn_primo_registro_chiuso`). I pgTAP sono tutti verdi
  col runner, la doc auto-generata è rigenerata (nascono le pagine di `fn_motivo_delegato` e
  `fn_primo_registro_chiuso`). Committato (`cc3c514b6`).

* **Le sedi uniche del catalogo delle sorgenti e delle anagrafiche: Q-S-5, Q-S-8, EH-2, Q-S-10, F-13, F-19** (via di
  Tid e analisi del 2026-12-23, in sola lettura sul catalogo di dbdev; scritto e provato lo stesso giorno, vedi «Scritto» più sotto). Due lotti in un giro: **A**,
  le sorgenti (Q-S-5, Q-S-8, EH-2); **B**, le anagrafiche (Q-S-10, F-13, F-19). Nessuna firma letta dal backend cambia
  (censito in lettura, sotto).

  **Che cosa esiste già**:

  | Oggetto | Che cosa garantisce | Chi lo prova |
  | --- | --- | --- |
  | `config.sorgenti.controparte_selector`, `altre_parti_selector` | la colonna di una parte si **dichiara**; i CHECK ne giudicano la forma e che ci sia la `target_table` | `config/test-grammatica-catalogo-sorgenti-entita-v1` (la colonna esiste e ha la FK giusta) |
  | `script.fn_sorgente_colonna_parte` | che cosa porta una colonna di parte, dalla sua FK: `RUOLO` (anche attraverso una specializzazione) o `CONTO` | `script/test-sorgente-controparte-v1` |
  | `script.fn_sorgente_documento_richiesto` | tipo, chiave e documento, un codice solo per parte | i pgTAP della sorgente |
  | `config.sorgenti.righe_table`, `righe_fk_column`, `config.fn_sorgente_livelli` | dove stanno le righe di un tipo e con quale colonna puntano alla testata | `config/test-sorgenti-livelli-v1`, `test-grammatica-catalogo-sorgenti-entita-v1` |
  | `config.parameter_fk_surrogate`, `script.fn_parameter_fk_surrogate_regola`, `fn_check_parameter_fk_surrogate` | parametro → tabella → colonna, e il lookup dinamico; rifiuta **alla scrittura** del parametro | `config/test-parameter-fk-surrogate-dispatch-v1`, `-vuoto-v1`, `dbops/test-vw-parameter-fk-surrogate-dangling-v1` |
  | `script.fn_parametro_obbligatorio_di_sessione` | il parametro c'è e non è vuoto (`E_CONFIG_MANCANTE`) | `script/test-fn-parametro-obbligatorio-di-sessione-v1` |
  | `uq_contatti_predefinito_contesto` (`NULLS NOT DISTINCT`) | al più un predefinito per contesto: la lettura dà al più una riga | i pgTAP dei contatti |

  **Il fatto** (catalogo di dbdev, 2026-12-23; letture di struttura):

  * **Q-S-5.** `fn_get_sorgente_emittente_sr_id` sceglie la colonna per **presenza**, in ordine fisso
    (`emittente_soggetto_ruolo_id`, `emittente_fiscale_id`, `billing_account_id`). Le FK dicono già che cosa portano:
    `emittente_fiscale_id` punta a `emittenti_fiscali.id`; `emittente_soggetto_ruolo_id` punta a
    `emittenti_fiscali.soggetto_ruolo_id`, che è a sua volta FK di `soggetti_ruoli.id` (per il BB esistente è già
    `RUOLO`); `billing_account_id` è un `CONTO`. Dei 18 tipi, 12 hanno una delle tre colonne; i tipi d'acquisto e di
    magazzino e l'evento d'asset non ne hanno nessuna e oggi ricevono `E_SORG_CONF`.
  * **Q-S-8.** I sei rami di `fn_get_testata_id_di_riga` coincidono con `righe_table` e `righe_fk_column` del
    catalogo. Il catalogo dichiara le righe di 14 tipi: su tutti la colonna è `NOT NULL` e ha la FK alla testata.
    La funzione è `SECURITY DEFINER` ed eseguibile da `zeroerp_app`. La chiamano tre trigger function
    (`trgfn_doc_righe_lock_fuori_bozza`, `trgfn_componenti_guard_obbligatorio`, `trgfn_ddt_riga_legame_guard`).
  * **EH-2.** Un solo chiamante compone un segmento a mano: `vendite.fn_contratto_canone_pezzi` scrive `:A:<articolo>`
    dentro l'argomento `p_uid`, **solo quando la riga manca**. Riga e articolo sono quindi alternativi, e la chiave è
    `…:A:<articolo>:D:<giorno>` oppure `…:R:<riga>:D:<giorno>`. `fn_segment_key` ha sette dipendenti registrati
    (quattro viste, tre funzioni `BEGIN ATOMIC`): cambiarne la firma vuol dire ricrearli (linee guida SQL §5f).
  * **Q-S-10.** Le copie non sono tre ma **sette**: alle tre del censimento si aggiungono le quattro dentro
    `anagrafiche.fn_iscrizione_cliente_proposto` (categoria, valuta, modalità e termine di pagamento), che leggono il
    parametro con l'emittente esplicito e non dalla sessione, e per tre di essi il vuoto è ammesso. La parte comune è
    quindi il **giudizio** («il valore nomina una riga della tabella che il registro dichiara, altrimenti
    `E_DEFAULT_ERRATO` con tabella, parametro, valore»), non la lettura. `fn_fuso_operativo` non è una copia: giudica
    il fuso con un'altra regola e un altro codice. I tre corpi dicono che la rete deve reggere «col registro spento»,
    mentre `fn_parameter_fk_surrogate_regola` legge le sole regole abilitate.
  * **F-13.** Le due gemelle hanno identici il calcolo di `via` e il `jsonb_build_object` a sette chiavi; cambiano la
    vista letta, la chiave d'ingresso e che cosa vuol dire «non trovato». Le chiama solo
    `fn_resolve_indirizzo_documento` (e il backend, per firma). Il BB sta sotto la catena di Q-S-6 e non la tocca.
  * **F-19.** La stessa sottoquery sta in `anagrafiche.vw_soggetti_ruoli_dettaglio`, `vw_risorse_umane_dettaglio` e
    `script.fn_get_soggetto_dati_by_ruolo`. `fn_get_contatto_default` risponde a un'altra domanda (il predefinito più
    specifico fra i contesti). Le due viste non hanno viste dipendenti.

  **Il piano**:

  | Lotto | Che cosa | Oggetti |
  | --- | --- | --- |
  | A | Q-S-5: la colonna `config.sorgenti.emittente_selector`, con CHECK di forma e sotto `chk_sorgenti_parti_sotto_documento`; i valori nel CSV, uguali a ciò che oggi sceglie la presenza; `fn_sorgente_colonna_parte` impara il verdetto `EMITTENTE` (FK a `emittenti_fiscali.id`); `fn_get_sorgente_emittente_sr_id` legge la colonna dichiarata; controparte e altre parti accettano in modo esplicito le sole loro porte | 1 colonna, 3-4 funzioni, CSV |
  | A | Q-S-8: `fn_get_testata_id_di_riga` legge tabella e colonna da `config.fn_sorgente_livelli`; senza righe dichiarate o tipo ignoto resta `E_DOC_TIPO_NON_GESTITO`; non filtra `attivo` (un lucchetto vale anche su un tipo spento, come oggi) | 1 funzione |
  | A | EH-2: il segmento dell'articolo entra nel costruttore (D-SU-3) | 1 funzione, i dipendenti, 1 chiamante, 1 COMMENT |
  | B | Q-S-10: un BB del giudizio, guidato dal registro; le sette copie lo chiamano; i nomi parlanti restano | 1 BB, 4 funzioni |
  | B | F-13: un BB che compone lo snapshot dai componenti; le due gemelle lo chiamano, firme invariate | 1 BB, 2 funzioni |
  | B | F-19: una sede del «predefinito del contesto del soggetto» (D-SU-6); i tre lettori la leggono | 1 oggetto, 2 viste, 1 funzione |

  Ogni voce ha il pgTAP che **costruisce** il caso, e un presidio di struttura dove la regola è «dichiarato, non
  indovinato»: ogni tipo la cui `target_table` ha una FK a `emittenti_fiscali` dichiara l'`emittente_selector`; ogni
  parametro che un lettore passa al BB ha la sua regola nel registro. I COMMENT degli oggetti ricreati tornano al
  presente (quello di `fn_get_testata_id_di_riga` porta date, brief e «rev»).

  **Le scelte**, tutte accolte da Tid come proposte (2026-12-23):

  | # | La domanda | La proposta accolta |
  | --- | --- | --- |
  | D-SU-1 | Un tipo senza `emittente_selector` (acquisti, magazzino, evento d'asset): la funzione solleva o risponde NULL? | **Solleva** `E_SORG_CONF`, come oggi: i due guard della commessa contano su «mai un NULL». Per la controparte NULL è una risposta, per l'emittente no. Che un ordine d'acquisto non abbia una colonna dell'emittente è un fatto del cantiere acquisti, non di questo giro |
  | D-SU-2 | Consumi e ricevuta trovano l'emittente dal conto: si dichiara `billing_account_id` come `emittente_selector`, la stessa colonna della controparte? | **Sì**: la FK dice `CONTO`, e il conto dice l'emittente. Il CHECK non lo vieta |
  | D-SU-3 | EH-2, la forma: (a) `p_articolo` in coda a `fn_segment_key`, con `DROP` + `CREATE` e i sette dipendenti ricreati identici; (b) un costruttore fratello `fn_segment_key_articolo` scritto sopra `fn_segment_key`, senza toccare i dipendenti | **(a)**: un costruttore solo è la regola che il COMMENT dichiara; (b) lascia la grammatica in due funzioni. Il costo di (a) sono sette oggetti ricreati dal catalogo, tutti nel lotto A |
  | D-SU-4 | EH-2, la grammatica: riga e articolo insieme sono ammessi? | **No per costruzione del chiamante, sì per il costruttore**: l'ordine è `[:R:][:A:][:D:]`, quello che `fn_segment_key_uid` già documenta; le chiavi scritte finora restano identiche perché i due non compaiono mai insieme |
  | D-SU-5 | Q-S-10: il BB giudica anche col registro **spento**? E un parametro senza regola? | **Sì**, legge la regola anche se `enabled` è falso: l'interruttore spegne il rifiuto alla scrittura, non la rete di chi legge. Un parametro senza nessuna regola è un errore di montaggio, e solleva. Il perimetro sono le sette copie, comprese le quattro dell'iscrizione |
  | D-SU-6 | F-19, la forma della sede: una vista `anagrafiche.vw_contatti_predefiniti_soggetto` (soggetto, contatto) messa in join dai tre lettori, o una funzione chiamata per riga? | **La vista**: una funzione che legge una tabella non si espande in linea, e nelle due viste di dettaglio diventerebbe una chiamata per riga (§13.2) |

  **Garanzie ritirate**:

  * `fn_get_sorgente_emittente_sr_id`: «una tabella che ha la colonna è interrogabile da sola». Dopo, la colonna va
    dichiarata. Lettori lato DB: `vendite.fn_check_commessa_sorgente_emittente_omogeneo` e
    `fn_guard_commessa_sorgente_emittente`; non ne dipendono, perché i tipi che interrogano restano dichiarati con la
    stessa colonna. Il presidio di struttura ferma il tipo nuovo che se la dimentica.
  * `fn_get_testata_id_di_riga`: «risponde solo per sei tipi scritti nel corpo». Dopo, per ogni tipo che dichiara le
    righe (oggi 14): l'elenco chiuso passa dal corpo al catalogo. ⚠️ «Che scrive solo il proprietario», com'era scritto qui, è
    falso: vedi V-1 nell'esito della verifica critica. Lettori: i tre
    trigger; nessuno conta sul rifiuto degli altri tipi (`trgfn_doc_righe_lock_fuori_bozza` chiede poi lo stato a
    `fn_get_stato_testata_documento`, che ha il suo elenco).

  **Fuori dal giro**: `fn_get_stato_testata_documento` (C1), gemello di `fn_get_testata_id_di_riga`. Il suo elenco
  non è dichiarato nel catalogo nella stessa forma (tabella di stato ed etichetta cambiano per tipo): ha la sua voce
  nel piano (§0).

  **Backend e frontend** (censito in lettura, 2026-12-23): chiamano `fn_stato_proposto_id`
  (`anagrafiche/db/geo_repository.py`), `fn_garanzia_tipo_proposto` (`anagrafiche/db/clienti_repository.py`), le due
  `fn_snapshot_indirizzo*` e leggono `default_contatto_id` dalle viste (`anagrafiche/db/soggetti_repository.py`).
  Firme e colonne restano: nessuna richiesta. `fn_segment_key` è solo nominata in un commento.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui 13 oggetti: 13 guide, 2 note di dominio):
  `sorgente-polimorfa` §«Aggiungere un tipo di documento al catalogo» è **indietro** (nomina controparte e altre
  parti, non l'emittente) e `modello-documento-di-vendita` dice «elenco chiuso; un tipo nuovo entra col primo blocco»:
  **indietro**, si aggiornano nel giro. `_contatto-predefinito` è **coerente** e guadagna il nome della sede.
  `gestione-commesse`, `gestione-dei-contatti`, `gestione-degli-indirizzi`, `generazione-cliente`,
  `configurazione-e-gestione-parametri`, `_indirizzo-libero-o-dettaglio`: **coerenti** nei passi che nominano gli
  oggetti. `gestione-contratti`, `automazione-db`, `fatturazione`, `gestione-mail`, `gestione-pratiche`,
  `pgtap-come-si-scrive-un-test` nominano `config.sorgenti` o la chiave per altre parti: si rileggono alla scrittura.
  Orfani: `fn_segment_key_uid` e le due `fn_snapshot_indirizzo*` sono dettagli interni.

  **Guide, alla scrittura** (2026-12-23, `guide_coinvolte.py` rilanciato sui diciannove changeSet e sul CSV):
  aggiornate `sorgente-polimorfa` (l'`emittente_selector` e le righe fra ciò che un tipo dichiara),
  `modello-documento-di-vendita` (i tipi della risalita vengono dal catalogo), `gestione-commesse` (l'articolo
  nella chiave), `configurazione-e-gestione-parametri` (il registro serve anche a chi legge, pure da spento) e la
  nota `_contatto-predefinito` (la vista come sede). `gestione-contratti`, `automazione-db`, `fatturazione`,
  `gestione-mail`, `gestione-pratiche`, `pgtap-come-si-scrive-un-test` e le altre note d'anagrafica che lo
  strumento elenca: **coerenti**, nessuna frase dice ciò che il giro cambia. Oggetti nuovi, ognuno con la sua
  pagina `manual/`: `script.fn_parametro_riga_proposta_id`, `script.fn_snapshot_indirizzo_componi`,
  `anagrafiche.vw_contatti_predefiniti_soggetto`. Le pagine generate (`funzioni/`, `views/`, `tabelle/`) le
  rigenera Tid dopo l'apply.

  **Da guardare nella verifica critica.** (1) Le due firme cambiate col «cambia nome, crea, rimpiazza, togli»
  (`-06`, `-08`) al posto del `DROP` + `CREATE` di §5f: stesso esito, nessun oggetto tolto; se piace, è una frase da
  portare nelle linee guida. (2) I `- sql:` con `BEGIN ATOMIC` del `-06` sono i testi di `20261218-21`, uno per
  change, ma non sono passati dal jar di pgJDBC in questa sessione. (3) I presidi sulla forma del corpo (chi scrive
  un pezzo della chiave, chi compone lo snapshot, il codice letterale passato al BB) leggono `prosrc` con una
  regex: dichiarati come tali nei test.

  **Scritto finora, lotto A** (2026-12-23; niente è applicato):

  | File | Che cosa |
  | --- | --- |
  | `00_schema/config/20261223-01` | la colonna `emittente_selector`, con due CHECK suoi (forma, e «sotto il documento»: non si è toccato `chk_sorgenti_parti_sotto_documento`) |
  | `20_code/script/20261223-02` | `fn_sorgente_colonna_parte`: il verdetto `EMITTENTE` (FK a `emittenti_fiscali.id`) |
  | `-03` | `fn_get_sorgente_controparte_sr_id` nomina le sue porte (`RUOLO`, `CONTO`): rifiutava il solo NULL, e col verdetto nuovo avrebbe letto un emittente come un ruolo |
  | `-04` | `fn_get_sorgente_emittente_sr_id` legge la colonna dichiarata; un ruolo vale solo se è quello di un emittente (`E_SORG_EMITTENTE_NON_RISOLTO` altrimenti) |
  | `-05` | `fn_get_testata_id_di_riga` dal catalogo, COMMENT al presente |
  | `80_data/sql/config/sorgenti.csv` e il caricatore `20251002-21` | la colonna in più, coi valori che sceglieva la presenza; il caricatore esteso in place |

  | `20_code/script/20261223-06` | `fn_segment_key`: `p_articolo` in coda con `DEFAULT NULL`, il pezzo `:A:` fra la riga e il giorno |
  | `20_code/vendite/20261223-07` | `fn_contratto_canone_pezzi` passa l'articolo al costruttore, solo per la quota del listino: chiavi identiche |

  **EH-2, come cambia la firma senza togliere chi legge.** D-SU-3 metteva in conto sette oggetti ricreati, e il
  precedente (`20261218-16` e `-21`) ne aveva tolti venticinque, perché sopra i sette stanno altre viste. Qui il
  costruttore di prima **cambia nome**, nasce quello nuovo, i sette (tre funzioni `BEGIN ATOMIC`, quattro viste)
  si rimpiazzano con `CREATE OR REPLACE` e lo **stesso testo** di `20261218-21`, che ora si lega al nuovo, e solo
  allora quello di prima si toglie: se un dipendente fosse rimasto indietro la `DROP` si fermerebbe. Colonne,
  `COMMENT`, `GRANT`, `security_invoker` e chi li legge non si toccano: nessuna garanzia ritirata. Il verso
  «due firme insieme» non si poteva: una chiamata a quattro argomenti preferisce la firma che non usa default, e i
  dipendenti sarebbero rimasti sul vecchio.

  Provato sullo scratch (2026-12-23): l'impronta dei sette (definizione, privilegi, commento, numero di chi li
  legge) è identica senza e con l'estratto; i sette dipendono dal costruttore nuovo e quello di prima non c'è più;
  della funzione dei canoni cambia solo il corpo. La rollback, simulata in avanti dopo i due changeSet, riporta
  ogni impronta a prima. pgTAP: nasce `script/test-fn-segment-key-grammatica-v1` (12: una firma sola, ogni forma
  della chiave, le tre lettrici, e il presidio «nessun'altra funzione né vista scrive un pezzo della chiave a
  mano», sulla forma del corpo); verdi e invariati `vendite/test-push-contratto-canoni-v1` (23) e
  `test-listino-kit-e-periodicita-v1` (21), che asseriscono `…:A:<articolo>:D:<giorno>` sul caso costruito.
  ⚠️ Il costruttore scrive ogni pezzo che riceve: «l'articolo solo senza riga» resta di chi chiama.

  **Scritto, lotto B** (2026-12-23; niente è applicato):

  | File | Che cosa |
  | --- | --- |
  | `20_code/script/20261223-08` | `fn_parameter_fk_surrogate_regola`: `p_anche_spente` in coda (`DEFAULT false`). Stesso giro di EH-2: il risolutore di prima cambia nome, la vista `dbops.vw_parameter_fk_surrogate_dangling` (il solo dipendente registrato) si rimpiazza con lo stesso testo, poi si toglie |
  | `-09` | nasce il BB `script.fn_parametro_riga_proposta_id(p_code, p_valore, p_sede, p_dettaglio)`: l'id della riga che il valore nomina, dove il registro dichiara; nessuna riga `E_DEFAULT_ERRATO`; nessuna regola, o più righe, `E_SCRIPT_CHIAMATA_NON_VALIDA` |
  | `-10`, `-11` | `script.fn_tipo_contatto_proposto_id`, `script.fn_stato_proposto_id` sul BB (lo stato scioglie prima l'ambiguità con `fn_stato_id_da_iso2`: `codice_iso2` non è unico) |
  | `20_code/anagrafiche/-12`, `-13` | `fn_garanzia_tipo_proposto` (rende il codice: del BB usa il solo giudizio) e `fn_iscrizione_cliente_proposto` (quattro chiamate, col codice scritto come letterale) |
  | `20_code/script/-14`, `-15` | nasce il BB `script.fn_snapshot_indirizzo_componi` (dieci pezzi in testo, `LANGUAGE sql`); le due gemelle lo chiamano, firme invariate |
  | `20_code/anagrafiche/-16` | nasce `anagrafiche.vw_contatti_predefiniti_soggetto` (`soggetto_id`, `contatto_id`), `security_invoker`, all'applicazione il solo `SELECT` (i privilegi di default le darebbero la scrittura: `REVOKE` e `GRANT` nel changeSet, come `20261219-59`) |
  | `-17`, `-18`, `20_code/script/-19` | i tre lettori la mettono in `LEFT JOIN` al posto della sottoquery; colonne e firme invariate |

  **Scelte di scrittura, dentro le D-SU accolte.** (1) Il BB di Q-S-10 **rende l'id** e cerca dove il registro
  dichiara: le copie non ripetono più né la tabella né la colonna. (2) Chi lo chiama passa il codice del parametro
  come **letterale**, perché il presidio lo possa leggere dal corpo. (3) Un valore che nomina più righe è un
  errore di montaggio, non una riga a caso. (4) Assente e vuoto restano di chi chiama: è lui a sapere se il
  parametro è obbligatorio (le tre facoltative dell'iscrizione).

  pgTAP nuovi: `script/test-fn-parametro-riga-proposta-id-v1` (14: tabella e regola di prova; la regola spenta
  che chi scrive non vede e chi legge sì; il lettore vero col registro spento; i presidi «codice letterale»,
  «ogni parametro passato ha la sua regola `EXACT` su una tabella con `id`», «i lettori sono i quattro»),
  `script/test-fn-snapshot-indirizzo-componi-v1` (7), `anagrafiche/test-vw-contatti-predefiniti-soggetto-v1`
  (10: il cliente costruito, i predefiniti di ruolo e d'istanza che non contano, il predefinito che passa a un
  altro contatto e i lettori che lo seguono, le dipendenze registrate delle due viste).

  **Prova sullo scratch** (2026-12-23): l'estratto intero dei diciannove changeSet con la simulazione del CSV;
  verdi i sette test nuovi o estesi e, invariati, `vendite/test-push-contratto-canoni-v1` (23),
  `test-listino-kit-e-periodicita-v1` (21), `test-indirizzi-documenti-simmetria-v1` (14),
  `anagrafiche/test-iscrizione-v1` (56), `test-tipo-contatto-proposto-v1` (12), `test-contatti-soggetto-cliente`
  (12), `test-contatto-predefinito-per-contesto-v1` (20), `test-spegnimento-soggetto-v1` (19),
  `test-emittente-denominazione-da-soggetto-v1` (14), `test-funzioni-interne-riservate-v1` (13),
  `test-ruolo-natura-richiesta-v1` (11), `test-indirizzo-libero-due-forme-v1` (28),
  `config/test-parameter-fk-surrogate-dispatch-v1` (14), `-vuoto-v1` (9),
  `dbops/test-vw-parameter-fk-surrogate-dangling-v1` (6), `test-character-n-v1` (8),
  `script/test-fn-crea-utente-tecnico` (14), `test-fn-parametro-obbligatorio-di-sessione-v1` (8),
  `test-fuso-operativo-v1` (22), `test-fn-get-soggetto-dati-and-user-profile` (30). La **rollback** di `-19` … `-06`,
  simulata in avanti dopo l'estratto, riporta definizione e COMMENT di ogni oggetto a prima (cambia solo
  l'ordine delle voci nei privilegi delle due funzioni ricreate). Guardrail delle forme, dei COMMENT e dei
  pgTAP (preambolo, testo di catalogo) verdi.
  Rossi che c'erano già e non sono del giro, uguali senza e con l'estratto, da proprietario sullo scratch:
  `anagrafiche/test-clienti-garanzia-tipo-catalogo-v1` si interrompe dopo 27 asserzioni (cancella una riga di
  seed), `dbops/test-viste-app-solo-select-v1` ha 2 rossi.
  Limiti: gira da proprietario, senza RLS; la conferma col runner su dbdev è di Tid dopo l'apply.
  Gli scheletri `20261223-20` … `-30` sono tolti a giro applicato (2026-12-23).

  `fn_get_sorgente_altre_parti` non cambia: chiedeva già `RUOLO` per nome, e il suo numero resta libero.

  pgTAP: nasce `script/test-sorgente-emittente-dal-catalogo-v1` (10 casi costruiti: le tre porte, «dichiarata, non
  presente», i rifiuti); `config/test-grammatica-catalogo-sorgenti-entita-v1` passa da 17 a 22 (la FK della colonna
  dichiarata, il seed tipo per tipo, il presidio «ogni tabella con una FK ad `emittenti_fiscali` dichiara
  l'emittente», i due CHECK); `config/test-sorgenti-livelli-v1` da 13 a 17 (la colonna della testata `NOT NULL` e
  l'`id` su ogni tabella di righe dichiarata, la commessa, «decide il catalogo» anche da spento, i tipi non gestiti).

  **Prova sullo scratch** (`prova_changeset.py`, 2026-12-23): estratto intero dei cinque changeSet più la
  simulazione del mirror del CSV; verdi con l'estratto i tre pgTAP sopra (22, 10, 17) e, senza differenze,
  `script/test-sorgente-controparte-v1` (22), `vendite/test-commessa-sorgente-emittente-omogeneo-v1` (7),
  `test-righe-e-componenti-le-altre-famiglie-v1` (26), `test-righe-gemelle-secondo-giro-v1` (31); catalogo identico
  dopo il `ROLLBACK`. Limiti: gira da proprietario, e il caricatore del CSV è simulato con degli `UPDATE` (il token
  `NULL` e i tipi li prova l'apply). ⚠️ Da zero, fra `20_code` e `80_data` ogni tipo ha `emittente_selector` a NULL
  e la funzione solleva: nessun changeSet di quella finestra la chiama.

  **Range**: `20261223-01` … `-30` (Tid, 2026-12-23), occupato subito con trenta scheletri
  `20261223-NN-riservato-revisione-script-sedi-uniche-mctit.yaml` in `20_code/script/`, senza changeSet: ognuno si
  sostituisce col file vero, e quelli che avanzano si tolgono a giro chiuso. Lotto A da `-01` a `-07`, lotto B da `-08` a `-19`.
  Gli undici avanzati, `-20` … `-30`, sono tolti il 2026-12-23, dopo l'apply: i numeri tornano liberi.

  **Esito della verifica critica** (2026-12-23, `/verifica` sul solo giro; niente applicato né committato).

  Confermato, rifacendo la prova sullo scratch (da proprietario, in `ROLLBACK`):

  * i diciannove changeSet si applicano per intero; il catalogo dopo differisce dal vivo di dbdev solo nelle
    righe che il giro dichiara (confronto di `pg_get_functiondef`, `pg_get_viewdef`, COMMENT, ACL e opzioni di
    ogni oggetto toccato, prima e dopo): nessuna revisione intermedia regredita;
  * i sette dipendenti di `fn_segment_key` e la vista del presidio dei parametri escono identici (definizione,
    ACL, COMMENT, colonne, numero di lettori), e resta una firma sola per nome;
  * le **rollback** di tutti e diciannove, simulate in avanti in ordine inverso, riportano ogni oggetto a prima
    (cambia solo l'ordine delle voci in due ACL), colonna e CHECK compresi;
  * i valori del CSV sono quelli che sceglieva la presenza, tipo per tipo, sui 18 tipi (letto dal catalogo di
    dbdev); le sette regole del registro nominano tabella e colonna che le copie avevano scritte nel corpo, e
    sei colonne su sette sono uniche (`config.stati.codice_iso2` no, e lo scioglie `fn_stato_id_da_iso2`);
  * ogni `CREATE … BEGIN ATOMIC` del `-06` sta solo nel suo change, in avanti e in rollback, e fuori dai blocchi
    `$…$` non c'è un `?` (pgJDBC);
  * verdi i sette pgTAP del giro e, senza differenze, quattordici vicini (le famiglie di documento, la commessa e
    il suo emittente, le testate, le righe gemelle, la controparte, documento e chiave, lo scope delle sorgenti);
    verdi i guardrail delle forme, dei COMMENT, dei letterali, del fuso, di `runOnChange`, delle preCondition sul
    seed e i due dei pgTAP.

  Corretto: la guida `configurazione-e-gestione-parametri` non aveva `fn_parametro_riga_proposta_id` nell'header
  «Vedi anche»; in questo brief la riga 5, «niente è scritto» e i numeri dei due lotti.

  **V-1, per Tid: il catalogo che la DEFINER del `-05` legge non lo scrive solo il proprietario.** Il corpo e il
  COMMENT di `fn_get_testata_id_di_riga` dicono «il catalogo lo scrive solo il proprietario», ed è l'argomento
  con cui l'SQL dinamico entra in una `SECURITY DEFINER`. Sul catalogo di dbdev (struttura, 2026-12-23):
  `zeroerp_app` ha `INSERT`, `UPDATE`, `DELETE` su `config.sorgenti`; la tabella è nel pannello di configurazione
  (`config.tabelle_gestibili`: `pannello`, `ammette_righe_nuove`, non `solo_super_admin`), e
  `config.fn_pannello_colonne_scrivibili` rende scrivibili `target_table`, `righe_table`, `righe_fk_column` e i
  selettori (ci entrerà anche `emittente_selector`); nessun trigger li blocca. Che la colonna dichiarata sia la FK
  verso la testata lo asserisce un pgTAP sul seed, non la funzione. Dopo il `-05`, chi ha il livello TUTTO su
  `config.sorgenti` sposta la tabella da cui tre guard risalgono alla testata: con le righe a NULL i guard
  sollevano (chiuso), con la tabella di un altro tipo leggono la testata di un altro documento. Prima l'elenco
  nel corpo non dipendeva dal catalogo. Le gemelle della controparte e dell'emittente leggono già così una
  colonna dichiarata, ma verificano la sua FK a ogni chiamata. Tre strade:
  (a) si accetta, e la frase del `-05` diventa vera («lo scrive chi amministra il catalogo dal pannello»);
  (b) la funzione verifica a ogni chiamata che `righe_fk_column` abbia la FK verso la `target_table` del tipo,
  come fanno le gemelle con `fn_sorgente_colonna_parte`;
  (c) le colonne di struttura del catalogo escono dalla scrittura dell'applicazione (postura o `LOCK_COLUMNS`):
  è l'unica che rende vera la frase com'è, e tocca il pannello.

  **V-1 decisa: (b)** (Tid, 2026-12-23). Il `-05`, non ancora applicato, è corretto sul posto: prima di leggere,
  `fn_get_testata_id_di_riga` vuole che `righe_fk_column` sia la FK, a una colonna sola, dalla tabella delle righe
  verso l'`id` della tabella del documento dello stesso tipo (sul catalogo di dbdev le quattordici FK dichiarate
  puntano tutte a `id`); altrimenti `E_SORG_CONF`, il codice delle gemelle per il catalogo incoerente. Corpo,
  COMMENT, testata del file e pagina `manual/` non dicono più «lo scrive solo il proprietario». pgTAP:
  `config/test-sorgenti-livelli-v1` passa da 17 a 18 (una FK verso un'altra tabella, e le righe di un altro tipo
  con la loro FK vera: `E_SORG_CONF`); col controllo tolto dal corpo il caso 18 è rosso, provato. Riprovati verdi
  sullo scratch, con l'estratto intero: i due test del catalogo (18, 22), `test-righe-gemelle-secondo-giro-v1`
  (31), `test-righe-e-componenti-le-altre-famiglie-v1` (26), `test-testata-dopo-emissione-rdb-v1` (38),
  `test-delete-righe-documento-bozza-v1` (10). La rollback del `-05` non cambia.
  ⚠️ Resta fuori, dichiarato: chi sposta **insieme** `target_table` e `righe_table`, in modo coerente, passa il
  controllo. È la strada (c), che tocca il pannello e vale per tutte le funzioni della sorgente: non è di questo giro.

  **Un fatto misurato, non una richiesta** (scratch, 2026-12-23, 20.000 chiamate su righe che non esistono):
  `fn_get_testata_id_di_riga` passa da circa 3 µs a circa 105 µs a chiamata (circa 128 µs col giudizio sulla FK
  di V-1), e gira per riga nei tre guard dei nipoti. Letta direttamente da `config.sorgenti`, senza `config.fn_sorgente_livelli`, sarebbero circa 38 µs: il
  grosso è l'`EXECUTE`.

  **Sui tre punti lasciati alla verifica.** (1) «Cambia nome, crea, rimpiazza, togli» regge: i dipendenti escono
  identici e la `DROP` senza `CASCADE` è la prova che nessuno è rimasto sul vecchio. È fuori dalla lettera di §5f
  delle linee guida (`DROP` + `CREATE`): portarcelo è una decisione di Tid. (2) I `BEGIN ATOMIC` del `-06`
  restano non passati dal jar di pgJDBC: li prova l'apply. (3) I presidi sul corpo con la regex sono dichiarati
  tali nei test.

  **Chiusura del giro** (2026-12-23). Tid ha applicato su dbdev: in `databasechangelog` i diciannove changeSet
  `20261223-01` … `-19` sono `EXECUTED`, quindi i `BEGIN ATOMIC` del `-06` sono passati dal jar di pgJDBC e il
  caricatore vero ha letto il CSV delle sorgenti (i due limiti della prova sullo scratch). pgTAP verdi col runner
  e doc autogenerata rigenerata, riferiti da Tid. Tolti gli scheletri `-20` … `-30`. Committato lo stesso giorno, su
  richiesta di Tid: nel commit i soli file del giro, non quelli della fattura numerata e non inviata. Resta di Tid
  la decisione del punto (1): portare «cambia nome, crea, rimpiazza, togli» in §5f delle linee guida SQL.
* **Le righe del §3.3 senza giro: la catena d'area (A1-11), «il livello arriva al minimo» (A1-12), quale veste si
  guarda (A2-9), lo stato della testata (C1-B4, con D-25), il messaggio nella lingua di sessione (G-30)** (via di Tid
  alla ripresa, 2026-12-23; censito e analizzato lo stesso giorno, in sola lettura sul catalogo di dbdev: corpi da
  `pg_get_functiondef`, chiamanti da `prosrc`, viste e policy, vincoli da `pg_constraint` e `pg_indexes`; i lettori
  del backend censiti in lettura). **Tid ha accolto D-SP-1 … D-SP-4 come proposte e dato il range `20261223-41` …
  `-60` (2026-12-23); il giro è scritto e provato sullo scratch, vedi «Esito» in fondo alla voce.** A1-1 e C1-1
  restano fuori, come dice il §3.3: la prima la decide Tid, la seconda aspetta il modello di `target_table`.

  **Che cosa esiste già**:

  | Oggetto | Che cosa garantisce | Chi lo legge |
  | --- | --- | --- |
  | `script.fn_get_permessi_ereditati_aree` | sede unica del passo «ereditato dal profilo» della catena d'area | `fn_resolve_livello_area`, `fn_get_user_permissions_map`; nel backend il pannello e `permissions_resolver` |
  | `script.fn_get_permessi_effettivi_azioni`, `_oggetti` | sede unica della catena di azioni e oggetti, una riga per voce, con un argomento per la voce puntuale | resolver, mappe, pannello: è la forma che alle aree manca |
  | `script.fn_area_consente_azione` | il confronto `livello <= minimo`, NULL → no; `IMMUTABLE` | `fn_get_permessi_effettivi_azioni`, la fixture `dbops.fn_pgtap_concedi_azione`, e il backend (`amm_software_repository.py:1030`) |
  | `script.fn_veste_di_riferimento` | fra le vesti di un tipo di una **credenziale**: l'accesa, poi la spenta più recente (`data_insert`, poi `id`) | `fn_get_user_profile`, `fn_get_operatore_detail`, due repository del backend |
  | `script.fn_doc_stato_modello`, `fn_doc_stato_codice(regclass, bigint)` | per una testata: colonna di stato, vocabolario, e il codice di uno stato dal suo id | il verbo comune e altri tredici lettori |
  | `config.sorgenti` (`target_table`, `etichetta`, `label_selector`; `codice_interno` unico) con `config.fn_sorgente_livelli` | la testata di un codice sorgente, la parola che la nomina e la colonna del suo numero | `script.fn_sorgente_documento`, che già costruisce la lettura dal catalogo |
  | `script.fn_get_messaggio` | la frase del catalogo nella lingua di sessione, col ripiego su `it` | `fn_log_and_raise_error`, `vendite.fn_ddt_riga_componenti_preview`, tre file del backend |

  **I fatti, riga per riga**:

  * **A1-11, la catena d'area.** `fn_resolve_livello_area` la scrive per un'area (gate di contesto, veste
    OPERATORE, area a catalogo e accesa, super admin, override valido, ereditato, BLOCCATO).
    `fn_get_user_permissions_map` la riscrive per tutte le aree accese, con un `CASE` suo; il COMMENT dice «stessa
    catena di». `fn_get_permessi_riepilogo_aree` chiama il resolver una volta per (operatore, area). Nel backend
    `permissions_resolver.py:393-406` rilegge override ed ereditato per sapere se il livello è una scelta o il
    default: la domanda è un'altra, le due sedi lette sono le stesse. Le due copie oggi rispondono uguale: la mappa
    non rifà il passo dell'area accesa perché filtra `af.attivo`.
    **Proposta**: `script.fn_get_permessi_effettivi_aree(p_auth_user_id, p_area_schema_db DEFAULT NULL)`, gemella
    delle altre due: una riga per area con `livello_override`, `livello_ereditato`, il profilo che lo dà, `livello`
    e `scelto` (c'è un override o un profilo, anche BLOCCATO). Con l'area valorizzata risponde una riga anche per
    un'area fuori catalogo, BLOCCATO, come fa la gemella delle azioni. Il resolver, la mappa e il riepilogo la
    leggono; la copia nella mappa si ritira nello stesso giro. I contratti letti dal backend non cambiano. Al team
    BE va la richiesta di leggere `scelto` dalla funzione invece che dalla sua query (§7, al via).
  * **A1-12, «il livello arriva al minimo».** `fn_guard_livello` e `fn_guard_livello_area` scrivono
    `v_livello IS NULL OR p_livello_minimo IS NULL OR v_livello > p_livello_minimo`, che è la negazione esatta di
    `fn_area_consente_azione`, NULL compresi. **Proposta**: i due guard la chiamano. Resta il nome (D-SP-1): dice
    «area» e «azione», e nel guard dell'oggetto il livello passato è quello dell'oggetto.
  * **A2-9, quale veste si guarda.** Gli indici unici dicono che per una credenziale, e per un `soggetto_ruolo`, la
    veste OPERATORE accesa è al più una: le regole divergono solo fra le spente.
    `fn_get_auth_user_id_for_risorsa_umana` ordina `attivo DESC, id DESC`, il BB `attivo DESC, data_insert DESC, id
    DESC`. Il BB non si può chiamare così com'è: entra dalla credenziale, la funzione entra dal `soggetto_ruolo`
    della risorsa umana. L'unico lettore DB è `anagrafiche.fn_notify_cambio_reparto`, che mette l'`auth_user_id`
    nel NOTIFY. `fn_denominazione_della_credenziale` fa un'altra domanda (il nome di una persona, fra vesti di tipi
    diversi) e il suo COMMENT dichiara l'ordine: non è una copia (D-SP-2).
  * **C1-B4 e D-25, lo stato della testata.** I sette rami-documento di `fn_get_stato_testata_documento` ricopiano
    due cose già dichiarate: testata, colonna di stato e vocabolario (`fn_doc_stato_modello`), e parola più colonna
    del numero (`config.sorgenti.etichetta`, `label_selector`). Confrontati uno a uno il 2026-12-23, coincidono:
    DDT, Ordine, Contratto, Reso e Preventivo su `numero`, Offerta e Commessa su `codice`. Fuori dal catalogo
    restano due cose: il suffisso « rev. n» del preventivo e il ramo `EMAIL`, che non ha un vocabolario e usa
    l'oggetto come etichetta. La fattura sta nel modello e nelle sorgenti ma non ha un ramo: chi la passa riceve
    `E_DOC_TIPO_NON_GESTITO`. È la divergenza che la copia produce; al via si legge chi la può passare fra i tre
    lettori che ricevono il documento come parametro (`fn_documento_ritira_legami`, `fn_articolo_riga_contesto`,
    `fn_check_listino_cambiabile`). La funzione è `SECURITY DEFINER` e la chiamano 23 funzioni, fra cui i lock
    «solo in bozza» montati su una cinquantina di tabelle di righe, note e indirizzi: gira a ogni riga scritta.
    Il ripiego dell'etichetta, `COALESCE(etichetta, …)`, è riscritto in tre chiamanti (D-25). Scelta D-SP-3.
  * **G-30, il messaggio nella lingua di sessione.** La riga del catalogo si legge in quattro query fra
    `fn_get_messaggio`, `fn_log_and_raise_error` (due volte: la frase dal BB, poi causa e soluzione da sé) e
    `fn_log_error_only` (due volte, la seconda per `E_MESSAGGIO_NON_DEFINITO`). **Proposta**: un BB che rende la
    riga (`messaggio`, `causa`, `soluzione`) per codice e lingua, letto dalle tre. Le due funzioni che registrano
    sono quelle che Q-S-17 riscrive (D-SP-4).

  **Le scelte per Tid** (accolte tutte e quattro come proposte, 2026-12-23):

  | Id | Domanda | Proposta |
  | --- | --- | --- |
  | D-SP-1 | `fn_area_consente_azione` cambia nome, ora che la leggono anche i due guard di livello? | **Sì**, un nome che dice la regola (`fn_livello_arriva_al_minimo`), col vecchio ritirato nello stesso giro. Il backend la chiama in un punto (`amm_software_repository.py:1030`): il pannello permessi resta rotto finché il BE non cambia il nome, e la richiesta va nel §7. L'altra strada: il nome resta e il COMMENT dice che vale per ogni livello |
  | D-SP-2 | `fn_get_auth_user_id_for_risorsa_umana`: stesso ordine del BB, o un ordine suo dichiarato? | **Lo stesso del BB** (`data_insert`, poi `id`), detto nel COMMENT come regola del BB, con un pgTAP che costruisce due vesti spente. Una sede sola dell'ordine chiederebbe un BB che entra da tutte e due le chiavi: per un lettore solo non lo propongo |
  | D-SP-3 | `fn_get_stato_testata_documento` diventa generica (lettura costruita dal catalogo), o restano i rami con un presidio che li confronta col modello? | **Generica**: testata da `config.sorgenti`, stato da `fn_doc_stato_codice`, etichetta da `etichetta` e `label_selector`; restano scritti a mano il ramo `EMAIL` e il suffisso del preventivo; il ripiego di D-25 entra nella funzione e le tre copie si ritirano. Una testata nuova entra dal modello e dalle sorgenti, e la fattura smette di essere rifiutata. Il costo: la lettura diventa dinamica dentro i trigger di riga. Prima dell'apply si misura sullo scratch contro i rami di oggi; se la misura smentisce, si torna ai rami col presidio |
  | D-SP-4 | G-30 si fa adesso o dentro il giro di Q-S-17? | **Dentro Q-S-17**: sono le stesse due funzioni, `fn_log_and_raise_error` ha 928 chiamanti, e riscriverla una volta sola dimezza il rischio. In questo giro resta fuori |

  **Il giro, come era proposto**: un BB nuovo e tre lettori riscritti (A1-11); il rinomino, i due guard e i
  tre lettori del nome vecchio (A1-12); una funzione (A2-9); la funzione generica e i tre chiamanti di D-25 (C1).
  Una quindicina di changeSet, tutti in `20_code/script`, nessun dato. I numeri `20261223-31` … `-40` sono occupati
  dal cantiere della fattura numerata e non inviata: serve un range di venti. pgTAP: i file che già provano
  resolver, mappa, guard e stato della testata (27 nominano queste funzioni) restano il presidio del comportamento
  invariato, e al via si scelgono quelli da lanciare; nuovi i casi della gemella delle aree,
  delle due vesti spente e della fattura nella funzione generica.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui quindici oggetti, 2026-12-23: 14 guide, nessuna nota di
  dominio). `architettura-permessi-e-autorizzazioni` (§7.4 e l'elenco delle sedi): **guida indietro** se nasce la
  gemella delle aree e se cambia il nome di D-SP-1, si aggiorna nel giro. `modello-documento-di-vendita` (riga 368):
  **coerente**, lo stato e l'etichetta restano quelli. `Messaggi-di-Errore-e-Generazione-Log`: tocca a G-30, fuori da
  questo giro. `contratto-guc-app`: **coerente**. Le altre dieci nominano `fn_log_and_raise_error` o i guard come
  chiamati: **coerenti**, i contratti non cambiano. Nomi che nessuna guida cita: `fn_area_consente_azione`,
  `fn_get_user_permissions_map`, `fn_get_permessi_riepilogo_aree`, `fn_veste_di_riferimento`,
  `fn_get_auth_user_id_for_risorsa_umana`; i primi tre entrano nell'elenco delle sedi della guida dei permessi
  quando la si aggiorna. Dalla verifica (2026-12-23): `sorgente-polimorfa` entra nell'elenco, perché dal `-53` il
  lettore della testata legge `config.sorgenti` (`etichetta`, `label_selector`). **Coerente**: la guida dice già che
  nessuna funzione tiene un elenco di documenti scritto dentro, e il lettore a rami era l'eccezione.

  **Esito: scritto e provato sullo scratch (2026-12-23).** Diciassette changeSet, `20261223-41` … `-57`, sedici in
  `20_code/script` e uno in `20_code/dbops`; nessun dato. Dalla verifica critica altri due, di solo COMMENT: `-58` in
  `20_code/script` e `-59` in `00_schema/config` (vedi «Esito della verifica critica»). Il numero `-60`, che era uno scheletro riservato, è ora il changeSet
  della fixture delle vesti in `20_code/dbops` (punto 3 qui sotto): in tutto venti changeSet, `-41` … `-60`.

  | changeSet | Che cosa fa |
  | --- | --- |
  | `-41` | nasce `script.fn_get_permessi_effettivi_aree`, la sede della catena d'area: per ogni area livello che vale, override, ereditato col suo profilo, `accesa`, `scelto` |
  | `-42`, `-43`, `-44` | `fn_resolve_livello_area`, `fn_get_user_permissions_map` e `fn_get_permessi_riepilogo_aree` la leggono; la copia della catena nella mappa è ritirata |
  | `-45` | nasce `script.fn_livello_arriva_al_minimo` (D-SP-1) |
  | `-46`, `-47`, `-48` | `fn_get_permessi_effettivi_azioni`, `fn_check_azione_processo` (solo il COMMENT lo nomina) e `dbops.fn_pgtap_concedi_azione` passano al nome nuovo |
  | `-49`, `-50` | `fn_guard_livello` e `fn_guard_livello_area` la chiamano invece di riscrivere il confronto |
  | `-51` | ritira `fn_area_consente_azione`; la preCondition ferma l'apply se una funzione la nomina ancora |
  | `-52` | `fn_get_auth_user_id_for_risorsa_umana` con l'ordine di `fn_veste_di_riferimento` (D-SP-2), `BEGIN ATOMIC` |
  | `-53` | `fn_get_stato_testata_documento` dal catalogo (D-SP-3): stessa firma, stesso contratto, `SECURITY DEFINER` e `search_path` ripetuti |
  | `-54` | nasce `script.fn_doc_etichetta`, il ripiego di D-25 |
  | `-55`, `-56`, `-57` | `fn_articolo_riga_contesto` e i due guard della data di consegna leggono `fn_doc_etichetta` |
  | `-60` | `dbops.fn_pgtap_imposta_veste` scrive anche `data_insert`: serve al caso delle due vesti spente (A2-9) |
  | `-58`, `-59` | dalla verifica: i COMMENT di `script.fn_get_user_actions_map` e della colonna `config.azioni_processo.livello_minimo_area` nominano `fn_livello_arriva_al_minimo` |

  **Tre cose che Tid deve sapere prima dell'apply.**

  1. **Il ripiego di D-25 non è entrato nel lettore: è un BB a sé, `script.fn_doc_etichetta`.** È uno scarto dalla
     proposta accolta di D-SP-3. Il lettore risponde zero righe quando la testata non c'è, e i suoi chiamanti contano
     su quel segnale (il blocco delle righe lo legge come cancellazione a cascata): un ripiego dentro il lettore
     l'avrebbe tolto. **Cambia una frase**: a testata assente il ripiego dice la parola della sorgente
     (`config.sorgenti.etichetta`), «Offerta #12», dove prima riscriveva il codice, «Offerta Commerciale #12». Il
     pgTAP che fissava la frase vecchia è allineato (`vendite/test-grammatica-eccezioni-codice-sorgente-v1`, caso 12).
  2. **La misura di D-SP-3** (fatto datato: scratch `zeroerp_ruoli`, 2026-12-23, 20.000 chiamate per tre giri su un
     ordine in bozza): il lettore a rami costa circa 13 microsecondi a chiamata, quello dal catalogo circa 122. La
     differenza è la lettura costruita, che si ripianifica a ogni chiamata. Sono circa 0,1 millisecondi in più per
     ogni riga che passa dai guard di riga. La proposta accolta diceva «se la misura smentisce, si torna ai rami col
     presidio»: per me non smentisce, ma la soglia è di Tid.
  3. **Il test di A2-9 non costruisce il caso in cui l'ordine conta** (due vesti OPERATORE spente dello stesso
     `soggetto_ruolo`, con data e id in ordine opposto): i guard e l'audit delle vesti non lo lasciano fabbricare
     senza scavalcarli. La proposta di D-SP-2 parlava di «un pgTAP che costruisce due vesti spente». Il test confronta
     l'`ORDER BY` delle due funzioni, testo contro testo, e prova il comportamento su veste accesa, veste spenta e
     risorsa assente. Il limite è scritto in testa al test e nella pagina della funzione.
     **Chiuso il 2026-12-23, su richiesta di Tid: il caso è costruito.** I guard non c'entravano: mancava solo
     il modo di scrivere `data_insert`, che in una transazione sola nasce uguale per tutte le vesti (il DEFAULT
     è `now()`), mentre l'applicazione non aggiorna `identita_digitali` direttamente. `20261223-60` aggiunge
     `data_insert` alle colonne che `dbops.fn_pgtap_imposta_veste` scrive (corpo vivo, una voce in più
     nell'elenco; attributi e permessi invariati). Il test ha due casi in più, 7 e 8: una seconda veste
     OPERATORE nasce con un altro operatore (id più alto, un'altra credenziale), si spegne, passa sul
     `soggetto_ruolo` del primo e nasce un giorno prima; la funzione deve rendere la credenziale del primo.
     Provato sullo scratch nei due versi: con la funzione di prima il caso 8 è rosso (vinceva l'id più alto),
     con `-52` il test è 8 su 8. Gli altri 25 pgTAP che usano la fixture sono senza differenze prima e dopo.

  **pgTAP.** Nuovi: `script/test-permessi-effettivi-aree-v1` (16, runner owner: fabbrica due aree), `script/test-stato-testata-dal-catalogo-v1`
  (14), `script/test-veste-della-risorsa-umana-v1` (8, coi due casi delle vesti spente). Ritoccati: `script/test-permessi-tetto-area-v1` (il nome
  nuovo; il caso 5 chiede anche a resolver, mappa e guard di leggere le sedi), `script/test-fn-get-permessi-ereditati-v1`
  (il caso 4: resolver e mappa d'area leggono la catena effettiva, che chiama il BB dell'ereditato),
  `script/test-permessi-riepilogo-aree-v1` (il caso 3 cerca la sede), `vendite/test-grammatica-eccezioni-codice-sorgente-v1`
  (il caso 12, vedi sopra).

  **Che cosa è stato provato**, tutto con `scripts/prova_changeset.py` sullo scratch, in `ROLLBACK`:

  * i diciassette changeSet in fila: eseguiti per intero, catalogo identico prima e dopo. La preCondition del `-51`
    letta sullo stato di oggi dà 3 (i tre lettori del nome vecchio): diventa 0 dopo `-46` … `-48`, e all'apply la
    valuta Liquibase a quel punto;
  * i tre pgTAP nuovi verdi sopra l'estratto (16, 14, 6);
  * la regressione: 175 pgTAP, quelli che nominano le funzioni toccate e i tre presidi `dbops` su riferimenti morti,
    `search_path` dei DEFINER e DEFINER senza PUBLIC, ognuno senza e con l'estratto. 154 verdi con l'estratto; 20
    con gli stessi rossi senza e con (da owner sullo scratch i test di perimetro lo sono per costruzione: li lancia
    Tid col runner); uno, `vendite/test-documenti-numerazione-trasloco-v1`, lo strumento non lo lancia perché non apre
    con `BEGIN;`. Tre rossi nati dal giro, tutti nei test e tutti corretti: i due casi di forma dei test ritoccati e
    la frase del ripiego;
  * le rollback: i diciassette in avanti, poi le diciassette rollback in ordine inverso, e le funzioni tornano quelle
    di prima per corpo, COMMENT e GRANT (confronto funzione per funzione; cambia solo l'ordine delle voci nell'ACL di
    `fn_area_consente_azione`, a parità di privilegi);
  * la mutazione: cinque difetti iniettati nei changeSet (area spenta giudicata dopo il super admin, override scaduto
    che vale, `scelto` senza l'override, preventivo senza revisione, ordine per solo id) e cinque rossi;
  * i cancelli: `guardrail_forme_changeset`, `guardrail_comment_al_presente`, `guardrail_pgtap_preambolo`,
    `guardrail_pgtap_testo_catalogo` verdi. Il `-53` dichiara in testa l'eccezione di dominio per «rev.» nel COMMENT
    (è il formato dell'etichetta del preventivo), come già `20261113-30`.

  **Non fatto, e di chi è**: i pgTAP col runner su dbdev e l'apply (Tid); la doc auto-generata, dopo l'apply (la
  pagina `funzioni/fn_area_consente_azione.md` sparisce lì; la pagina `manual/` è già ritirata, e al suo posto c'è
  `manual/fn_livello_arriva_al_minimo.md`); la verifica critica (`/verifica-db`, sessione nuova).

  **Pagine e guide.** Nuove in `script/manual/`: `fn_get_permessi_effettivi_aree`, `fn_livello_arriva_al_minimo`,
  `fn_doc_etichetta`. Aggiornate: i due guard, la catena delle azioni, resolver, mappa e riepilogo d'area, la veste
  della risorsa umana, il lettore della testata, i tre chiamanti dell'etichetta, e `dbops/manual/fn_pgtap_concedi_azione`;
  dove il giro chiude un «Che cosa oggi non copre», la sezione è tolta. Guida `architettura-permessi-e-autorizzazioni`:
  le due sedi nuove nell'elenco, nel §3 e nel §7.3 (2026-12-23). `mappa-concentrica-changelog` nomina il nome vecchio
  in una voce datata del 31-10: è storia, resta.

  **Esito della verifica critica (2026-12-23, `/verifica-db`, sessione di revisione).** Niente è applicato: il
  `databasechangelog` di dbdev e dello scratch si ferma a `20261223-40`.

  * **Trovato e corretto: due COMMENT sul nome ritirato.** `script.fn_get_user_actions_map` e la colonna
    `config.azioni_processo.livello_minimo_area` nominano `script.fn_area_consente_azione` nel COMMENT. Il corpo non
    la chiama, quindi la preCondition del `-51` non li vede: dopo l'apply avrebbero indicato una funzione che non c'è.
    Scritti `20261223-58` (`20_code/script`) e `-59` (`00_schema/config`, che da zero gira prima del `20_code`: è un
    testo, non una dipendenza), al posto di due scheletri. Cercato sul catalogo di dbdev: nessun altro COMMENT, vista,
    policy o dipendenza nomina il nome vecchio.
  * **Confermato, senza correzioni:**
    * i corpi e i COMMENT di tutte le rollback, confrontati col vivo di dbdev funzione per funzione: uguali;
    * gli attributi fuori dal corpo (§13.7: `COST`, `ROWS`, `SET`, `SECURITY`, volatilità, proprietario, ACL), letti da
      `pg_proc` prima e dopo l'estratto: invariati su tutte le funzioni riscritte, e una sola firma per nome (i `%TYPE`
      nuovi delle firme si sciolgono negli stessi tipi);
    * la prova: i diciannove changeSet in fila eseguiti per intero, catalogo identico dopo; i tre pgTAP nuovi e i
      quattro ritoccati verdi (16, 14, 6, 27, 16, 37, 12), lanciati anche col `search_path` del runner;
    * `config.sorgenti`: le sette parole e le sette colonne del numero coincidono coi rami ritirati (letto su dbdev);
      `label_selector` ha il CHECK di identificatore e `target_table` è `regclass`, quindi la lettura costruita del
      `-53` non riceve mai testo libero, anche se la tabella la scrive l'applicazione dal pannello;
    * `pre-commit run --files` sul perimetro: verde.
  * **Da sapere, oltre alle tre cose di sopra:** `fn_resolve_livello_area` non ha più le uscite anticipate. Prima il
    super admin, la veste spenta e l'area spenta rispondevano senza leggere override ed ereditato; ora la sede li
    legge sempre e decide nel `CASE`. Il risultato è lo stesso; il costo si guarda su dbdev dopo l'apply, come
    applicazione (§13.1), perché il resolver è chiamato da ogni guard d'area (la misura può solo smentire).
  * **Corretto in un secondo passo (2026-12-23, chiesto da Tid):** il COMMENT dei due guard della data di consegna
    diceva «TG_ARGV[0] = documento (ORDINE, PREVENTIVO)», mentre il montaggio passa `ORDINE_VENDITA`, e portava una
    data. `20261223-56` e `-57`, che riscrivono quelle due funzioni e non erano applicati, portano ora anche il
    COMMENT al presente (col codice della sorgente giusto e `script.fn_doc_etichetta` come fonte dell'etichetta); la
    rollback rimette il testo vivo. Riprovati sullo scratch: `test-data-consegna-vs-data-documento` 22 su 22,
    `test-date-consegna-ordine` 13 su 13, senza differenze.
* **Le 7 funzioni che leggono le GUC della veste con due significati**: si allineano comunque (Q-S-2). La scelta
  della sede aspetta la misura del costo nelle policy, che è una voce del piano (fase 5) e la fa la sessione DB.
* **C1-B1 e C1-2, le capability di vendita**: cantiere a sé con il team BE/FE (Q-S-4), in un brief nuovo alla chiusura.

### 4.5 Difetti con decisione di modello

⚠️ Riscritto il 2026-12-20, notte: le decisioni del §5 sono tutte prese, e ognuna ha il suo giro nella fase 5.

| Decisione | Che cosa si costruisce | Scoperte |
| --- | --- | --- |
| Q-S-6 | una catena sola dell'indirizzo; sul documento il ripiego dello slot; il livello di provenienza | F-7, F-12; `gestione-degli-indirizzi` |
| Q-S-11 | le quattro regole delle righe e dei kit | D-2, D-4, D-5, D-6 |
| Q-S-13 | l'accensione del cambio password obbligato | richiesta al BE (§7) |
| Q-S-17 | i valori nel registro degli errori | G |
| Q-S-18 | l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi | G-8, §5.1 |

**Restano da decidere** le domande di dettaglio dei rapporti, quando il giro tocca il loro oggetto: B-2 (con B-12,
richiesta al BE), B-3, C1-3, C1-4, F-4, e i resi senza guard d'ammissione (area D, domanda 6).

### 4.6 La mappa: ogni scoperta verificata ha un giro

Scritta il 2026-12-20 dall'analisi critica (§9). Le colonne dei giri 1a e 1b sono chiuse: la mappa intera è
nell'archivio, §4.6. Restano:

| Area | BB e sedi uniche (§4.4) | Aspetta una decisione (§4.5) |
| --- | --- | --- |
| A1 | — | — |
| A2 | le 7 funzioni delle GUC (A2-4, A2-7) | — |
| B | B-13 (Q-S-1) | B-2, B-3 |
| C1 | C1-2 (cantiere a sé, Q-S-4) | C1-3, C1-4 |
| C2 | C2-8 … C2-11 | — |
| D | — | — |
| EH | EH-2 | — |
| F | F-13, F-14, F-19 | F-4 |
| G | — | — |

## 5. Le decisioni per Tid

✅ Tutte prese (2026-12-20 … 2026-12-22). Le quattro tabelle, con domanda, proposta ed esito di ciascuna, sono
nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §5. Qui restano le decisioni che **un giro
deve ancora costruire**, con ciò che decidono; la domanda intera si legge lì. Le decisioni non sono il via ai giri:
lo dà Tid giro per giro.

| # | Che cosa si costruisce | Giro |
| --- | --- | --- |
| Q-S-1 | un BB unico al posto dei 32 adattatori `via_*` e delle composizioni inline; il registro `config.scope_policy` / `identita_scope_bindings` si ritira. Revoca il §4.4 di `sviluppo-multi-face-auth` (2026-04-18) | §4.4, §7 |
| Q-S-2 | la sede della veste di sessione si sceglie dopo la misura del costo nelle policy; le 7 funzioni che leggono le GUC con due significati si allineano comunque | §4.4, fase 5 |
| Q-S-4 | le 8 capability di vendita su un BB comune: cantiere a sé con il team BE/FE, in un brief nuovo alla chiusura | §4.4 |
| Q-S-5 | la colonna dell'emittente si dichiara nel catalogo (`emittente_selector`) | §4.4 |
| Q-S-6 | una catena sola per trovare l'indirizzo, usata da tutti i lettori; sul documento il ripiego resta quello dello slot (`tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`); la catena dice da quale livello viene la riga. ⚠️ Prima si rilegge la storia di `work-done/2026/brief-db-indirizzi-documento-seguono-il-cliente.md` | §4.5 |
| Q-S-8 | `fn_get_testata_id_di_riga` legge righe e FK da `config.sorgenti` | §4.4 |
| Q-S-10 | il BB «proposto da parametro», guidato da `config.parameter_fk_surrogate`, coi nomi parlanti come involucri | §4.4 |
| Q-S-11 | (D-6) il componente si giudica contro la distinta solo quando il legame nasce o cambia; (D-2) al cambio d'articolo la riga rilegge unità e fattore; (D-4) niente componenti sotto ADESIONE ed ESCLUSIONE, regola di tabella con un codice suo; (D-5) il kit su una riga a quantità a valle è ammesso, i componenti senza quantità finché il padre non ce l'ha | §4.5 |
| Q-S-13 | il cambio password obbligato si accende quando la password la imposta un amministratore per l'utente: richiesta al BE | §4.5, §7 |
| Q-S-17 | il registro degli errori conserva i **valori**, non la frase | §4.5 |
| Q-S-18 | l'esecuzione delle trigger function DEFINER tolta all'app, dal loop dei grant (linee guida SQL §11.8), in un giro suo. ⚠️ La metà su `fn_log_error_only` (passa a `zeroerp_owner` e perde `PUBLIC`) è **ritirata** da D-TF-2 (Tid, 2026-12-23): la funzione resta l'eccezione di linee guida SQL §11.8 | §4.5, §5.1, §5.2 |

Restano senza giro, per decisione: Q-S-9 e Q-S-16 (i verbi senza consumatore restano, §3.4).

### 5.1 Il censimento per Q-S-18

Fatto il 2026-12-20 sul catalogo di dbdev, in sola lettura; quello di Q-S-15, costruita nel giro 1b, è
nell'archivio, §5.1. Sono letture di struttura (vincoli, ACL, `prosecdef`); i
conteggi sono fatti datati.

**Q-S-18, le trigger function DEFINER eseguibili dall'app.**

* Le trigger function `SECURITY DEFINER` sono 26, in nove schemi: `anagrafiche` 11, `script` 4, `pagamenti` 3,
  `magazzino` 2, `vendite` 2, `catalogo`, `config`, `documenti` e `pratiche` 1 ciascuno.
* `zeroerp_app` ne può eseguire 25, e nessuna di queste controlla il proprietario della tabella. La sola fuori è
  `script.trgfn_storico_generic`, che ha l'esecuzione tolta e il controllo `fn_is_proprietario_tabella`.
* In `script` le tre esposte sono `trgfn_seed_primo_impianto`, `trgfn_sorgente_in_uscita` e
  `trgfn_righe_rinumera_dopo_cancellazione`.
* L'app può creare tabelle in un solo schema, `django`: è lì che potrebbe montarne una. Il privilegio di esecuzione
  si controlla quando il trigger si crea, non quando scatta: toglierlo all'app non ferma i trigger montati.
* `fn_log_error_only`: fra le 57 funzioni DEFINER di `script` è la sola di proprietà di `postgres` e la sola
  eseguibile da `PUBLIC`. ⚠️ Il testo di Q-S-18 dice «che è la regola dello schema»: per le funzioni DEFINER non lo è.

⚠️ Due righe qui sopra sono corrette dal §5.2 (2026-12-23): l'app monta un trigger anche su una tabella temporanea,
non solo in `django`; e `fn_log_error_only` è di `postgres` e aperta a `PUBLIC` per una decisione scritta, non per
una dimenticanza.

### 5.2 Q-S-18: il censimento alla ripresa e l'analisi (2026-12-23)

Sola lettura sul catalogo di dbdev, a `20261223-63` applicato. Niente YAML scritto. Sono letture di struttura (ACL,
`prosecdef`, proprietario, ACL di default); i conteggi sono fatti datati.

**Che cosa esiste già.**

| Oggetto | Che cosa garantisce | Presidio |
| --- | --- | --- |
| il loop `90_end/ci_apply/20260205-41`, ramo delle funzioni | dà `EXECUTE` all'app su ogni funzione del migratore, per nome; toglie `PUBLIC` a ogni DEFINER, **per specie** (Tid, 2026-11-29) | `dbops/test-definer-senza-public-v1` |
| `v_fn_riservate`, nel loop, nel provisioning (fase `post`) e nei forward | toglie `EXECUTE` a `PUBLIC` e all'app, **per nome**. Una sola trigger function ci sta: `script.trgfn_storico_generic` (`20261128-51`) | `storico/test-storico-scritto-dal-proprietario-v1` |
| il guard nel corpo di `trgfn_storico_generic` | risponde solo per una madre del proprietario (`fn_is_proprietario_tabella`) | lo stesso |
| `dbops.sec_functions_owner` e linee guida SQL §11.8, «Eccezione» | le DEFINER di `postgres` restano di `PUBLIC`, non si chiudono con l'ACL, e il presidio lo dichiara | `dbops/test-definer-senza-public-v1`, test 2 |
| ACL di default del migratore, in ogni schema | ogni funzione nuova **nasce** con `EXECUTE` all'app: la chiude solo la passata `ci_apply` | — |

**Il censimento regge.** Le trigger function DEFINER sono ancora 26 nei nove schemi, tutte di `zeroerp_owner`, tutte
col `search_path` fissato. L'app ne esegue 25, e nessuna delle 25 ha il controllo del proprietario. `PUBLIC`,
`zeroerp_job` e `zeroerp_log` non ne eseguono nessuna. Le INVOKER restano fuori: montate dall'app girano come l'app.

**Tre fatti nuovi.**

* **La tabella temporanea.** `zeroerp_app` ha `TEMP` sul database: il trigger lo monta anche su una tabella
  temporanea sua, senza passare da `django`. La chiusura con l'ACL copre tutti e due i casi. Ne viene un caso
  costruibile nel pgTAP **come app**: `CREATE TEMP TABLE`, poi `CREATE TRIGGER … EXECUTE FUNCTION` su una delle 25,
  atteso `42501`.
* **La funzione di domani.** Per le ACL di default una trigger function DEFINER nuova nasce eseguibile dall'app.
  Un elenco per nome la lascerebbe aperta finché qualcuno non la aggiunge in tre sedi.
* **`fn_log_error_only` non si può costruire come dice Q-S-18.** Vedi D-TF-2.

**Il piano, se D-TF-1 è la strada per specie.** Un changeSet forward in `90_end` che toglie `EXECUTE` a `PUBLIC` e
all'app sulle trigger function DEFINER del migratore; nel loop, lo stesso criterio accanto a quello delle DEFINER,
senza il `GRANT` all'app; nel provisioning, fase `post`, il blocco gemello, perché il `GRANT … ON ALL FUNCTIONS` che
lo precede le riapre; la voce `script.trgfn_storico_generic` esce dai due elenchi per nome, che la specie copre. Un
pgTAP nuovo di postura in `dbops`: il criterio sul catalogo, la prova che non guarda il vuoto, il caso della tabella
temporanea come app. Nessun corpo si ricrea: i 25 non prendono il guard del proprietario, come dice la proposta
accolta. Linee guida SQL §11.8 prende il capoverso. Nessuna ricaduta su BE e FE: l'app non crea trigger.

**Le scelte per Tid.**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-TF-1 | La chiusura si dichiara per specie (trigger function DEFINER) o per nome (25 voci in `v_fn_riservate`)? | Per specie, come le DEFINER e `PUBLIC` dal 2026-11-29: vale per la funzione di domani. `trgfn_storico_generic` esce dagli elenchi per nome |
| D-TF-2 | `fn_log_error_only` «passa a `zeroerp_owner` e perde `PUBLIC`» (Q-S-18, 2026-12-20): revoca la decisione del registro e l'eccezione di §11.8 (2026-09-26, confermata il 2026-11-29) senza citarle | Si ritira questa metà di Q-S-18: la funzione resta l'eccezione dichiarata |

Perché D-TF-2. Il proprietario: il registro la vuole di `postgres` perché il canale `dblink` legge il servizio e la
password dalla casa di `postgres`, e la guida `Messaggi-di-Errore-e-Generazione-Log` dà `2F003` quando il
proprietario non è superuser (letto dalla guida e dal registro, non riprovato). `PUBLIC`: la chiamano
`fn_log_and_raise_error`, che è INVOKER, due trigger function INVOKER di `dbops` e undici `fn_run_automations_*`.
Chiunque sollevi un errore deve poterla eseguire, e `zeroerp_job` e `zeroerp_log` oggi la ricevono solo da
`PUBLIC`: tolto quello, sotto un job ogni errore diventerebbe `42501`. Togliere il superuser dal canale di log è un
tema del canale, non di questo giro.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 11 guide e 2 note, lette nei passi che nominano gli
oggetti): `Messaggi-di-Errore-e-Generazione-Log` §«Hardening ownership funzioni» è **contraddetta** dalla seconda
metà di Q-S-18 (D-TF-2; coerente se si ritira); `architettura-permessi-e-autorizzazioni` §«Le porte»,
`automazione-db`, `storicizzazione-tabelle`, `audit-e-tracciabilita`, `sorgente-polimorfa`, `righe-del-documento`,
`messaggi-audit`, `processi-pgagent-funzionali`, `generazione-cliente`, `gestione-degli-indirizzi` e le due note:
**coerenti**, nominano le funzioni per ciò che fanno e non per chi le esegue. La sede della regola è linee guida SQL
§11.8, che si aggiorna nel giro.

**Le scelte di Tid (2026-12-23).** D-TF-1 e D-TF-2 accolte come proposte: la chiusura è per specie, e la metà di
Q-S-18 su `fn_log_error_only` è ritirata. Range `20261223-76` … `-81`.

**Esito (2026-12-23): scritto e provato sullo scratch, non applicato.**

| Sede | Che cosa |
| --- | --- |
| `90_end/20261223-76` | il forward: toglie `EXECUTE` a `PUBLIC` e all'app su ogni funzione trigger DEFINER del migratore. Idempotente. La rollback ridà l'`EXECUTE` all'app, tranne che sullo storico, già chiuso da `20261128-51` |
| il loop `90_end/ci_apply/20260205-41` | il campo `fn_trigger_definer` e un ramo in testa: la specie non riceve il `GRANT` e perde `PUBLIC` e l'app. `script.trgfn_storico_generic` esce da `v_fn_riservate` |
| `scripts/sql/provision_zeroerp.sql`, fase `post` | il blocco gemello dopo il `GRANT … ON ALL FUNCTIONS`; lo storico esce dall'elenco per nome |
| `db/pgtap/dbops/test-trigger-definer-non-montabili-v1.sql` | nuovo, 5 test: il criterio non è vuoto; nessun `EXECUTE` fuori dal proprietario nell'ACL; l'app non ne esegue nessuna; il gemello (un trigger proprio sulla tabella temporanea si monta); nessuna delle funzioni si lascia montare |
| documenti | linee guida SQL §11.8 e linee guida dei trigger (la regola); le pagine `manual/` di `trgfn_seed_primo_impianto` (esce la riga di G-8 da «Che cosa oggi non copre») e di `trgfn_storico_generic`; l'intestazione del pgTAP dello storico |

Senza l'eccezione del registro delle funzioni di `postgres`: quelle restano di `PUBLIC` perché qualcuno le chiama, e
una funzione trigger non la chiama nessuno. Oggi nessuna funzione trigger DEFINER è di `postgres`: se ne nasce una,
il forward e il loop non la possono chiudere e il presidio lo dice.

**Le prove**, con `scripts/prova_changeset.py` sullo scratch, in rollback:

* forward e loop nuovo: il pgTAP nuovo passa da 3 su 5 a 5 su 5; `test-storico-scritto-dal-proprietario-v1`,
  `test-definer-senza-public-v1` e `test-seed-primo-impianto-postura-v1` senza differenze;
* **mutazione del loop**: forward e loop di prima, il pgTAP torna rosso sui test 2 e 3. Senza la modifica del loop
  il forward muore alla prima passata;
* **mutazione del provisioning** (simulato: il `GRANT` largo, poi il blocco preso dal file): col blocco verde,
  senza blocco rosso, e cade anche il test 3 dello storico;
* forward e rollback: lo stato torna quello di prima, lo storico resta chiuso;
* il pgTAP nuovo lanciato **come app** sullo scratch, prima dell'apply: rossi 2, 3 e 5, verdi 1 e 4. È la prova in
  rosso del test 5, che dal proprietario si salta dichiarandolo.

**Che cosa non è provato.** Il test 5 in verde: chiede l'app su un database col forward applicato, cioè il runner
dopo l'apply. Il provisioning vero, da superuser: è provato il suo `SELECT`, eseguito come proprietario. Il migrate
da zero.

**Per l'apply.** Dopo il migrate serve la passata `ci_apply` (`make db-ci-apply`): il loop è `runAlways` e porta la
regola. Poi i pgTAP col runner: il nuovo, quello dello storico, `test-definer-senza-public-v1`. I segnaposto
`20261223-77` … `-81` restano per la verifica e si tolgono ad apply fatto.

**Ricadute su BE e FE.** Nessuna: censito dal DB in lettura, il backend non crea trigger.

**Esito della verifica critica (2026-12-23, `/verifica-db`, sessione di revisione).** Niente era applicato
(`databasechangelog` di dbdev e dello scratch fermo a `20261223-63`). Riletti forward, loop, blocco del provisioning
e pgTAP; riprovato sullo scratch: forward più loop, e il loop **da solo** (la strada di un database ricostruito),
portano il pgTAP nuovo da 3 su 5 a 5 su 5 (il 5 saltato, dal proprietario); `test-storico-scritto-dal-proprietario-v1`
e `test-definer-senza-public-v1` senza differenze. Nel provisioning nessun `GRANT EXECUTE` largo viene dopo il blocco
nuovo. Le mutazioni e la corsa come app non sono state rifatte.

* **Corretto**: in `docs/it/linee-guida-trigger.md` il punto nuovo era stato inserito **in mezzo** al punto
  precedente, staccandone le ultime due righe («Ogni guard su una tabella così si rilegge…»), che finivano sotto la
  regola delle funzioni trigger DEFINER. Rimesso dopo.
* ⚠️ **I segnaposto `20261223-77` … `-81` non ci sono** nel working tree: esiste solo `-76`. Il range dichiarato
  occupato qui sopra non lo è, e `scripts/prossimo_changeset.py` darebbe `-77` alla prima sessione che lo chiede. La
  verifica non ne ha avuto bisogno. **Deciso da Tid (2026-12-23): da `20261223-77` in poi i numeri sono liberi.**

**Dopo l'apply (riferito da Tid, 2026-12-23).** `20261223-76` è applicato, i pgTAP sono verdi col runner, la doc
autogenerata è rigenerata. Col runner che gira come applicazione il test 5 (nessuna delle funzioni si lascia
montare) non si salta più: delle tre voci di «Che cosa non è provato» resta aperto il provisioning vero da
superuser e il migrate da zero, che vede la CI. Le righe «Per l'apply» qui sopra sono storia: i segnaposto non ci
sono e non c'è niente da togliere. Committato su richiesta di Tid lo stesso giorno: il giro è chiuso.

### 5.3 Q-S-1: il censimento alla ripresa e l'analisi (2026-12-23)

Sola lettura sul catalogo di dbdev, a `20261223-76` applicato, e su `backend/`, `frontend/` e `db/pgtap/` in lettura.
Niente YAML scritto. Sono letture di struttura (corpi, `pg_depend`, policy, COMMENT, vincoli); i conteggi sono fatti
datati.

**La storia della decisione.** Q-S-1 (Tid, 2026-12-20) non revoca solo il §4.4 di `sviluppo-multi-face-auth`
(2026-04-18, il registro). Chiude anche due decisioni successive sugli adattatori, che il brief non citava:

* 2026-10-18 (`20261018-32`, `-33`, oggi in linee guida SQL §10.3): le policy smettono di chiamarli e gli adattatori
  «restano per la domanda su un emittente (verbi, guard, backend)». Q-S-1 la **revoca** per questa metà;
* 2026-11-07 (revisione di `dbops`, il registro dei modi): gli adattatori restano scritti a mano, e «il loro ritiro,
  se servirà, è un giro suo con il team BE». Q-S-1 è quel giro: la **completa**.

**Che cosa esiste già.**

| Oggetto | Che cosa garantisce | Presidio |
| --- | --- | --- |
| `script.fn_check_user_emittente_scope(utente, emittente)` | la regola del perimetro su un emittente; non risponde mai NULL | `script/test-scope-emittenti-fail-closed-v1` |
| `script.fn_resolve_emittente_fiscale_id(modo, valore)`, DEFINER, generato dal registro | la strada da una chiave al suo emittente, una per modo; un modo sconosciuto è un errore | `dbops/test-emittente-modi-registro-v1` |
| `dbops.emittente_modi`, 36 modi | la sede dei modi: `contabile`, che non ha adattatore, c'è già | lo stesso, test 13: ogni modo **letterale passato al risolutore** è nel registro |
| `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`, test 5 | nessuna policy chiama un adattatore `fn_scope_ef_whitelist_via_*` per riga | — |

Il BB di Q-S-1 non aggiunge una regola: dà un nome solo alla composizione delle prime due.

**Il censimento regge, con cinque correzioni.**

* **Gli adattatori che sono la composizione sono 12, non 13.** `via_efba` è un'altra domanda: confronta il perimetro
  in convenzione soggetto-ruolo con `fn_get_ba_emittente_sr_id`, e l'emittente di un conto non è un fatto della riga,
  quindi non è un modo. Un BB `(utente, modo, valore)` non lo sostituisce. Lo chiama solo
  `script.trgfn_doc_guard_emittente_ba` (D-PE-2).
* **Chi li chiama nel DB.** 43 funzioni chiamano uno dei dodici: 31 di `vendite`, 9 di `magazzino`, 3 di
  `anagrafiche`. ⚠️ Corretto scrivendo il passo 1: la prima stesura ne contava 44, con l'helper
  `script.fn_pgtap_emittente_sr_operatore`, che però nomina `via_sr` solo in un commento; non si ricrea adesso, il
  commento si aggiorna quando `via_sr` si ritira (passo 3). Due delle 31 sono `BEGIN ATOMIC`
  (`vendite.fn_listini_attivi_uom_non_convertibili`, `vendite.fn_prezzi_legame_oltre_la_fine`): il corpo non le
  mostra, le dà `pg_depend`, e l'adattatore non si lascia togliere finché non sono ricreate. Nessuna vista e nessuna
  policy li chiama.
* **La composizione scritta sul posto**: 17 volte in 15 funzioni, 14 di `pagamenti` e
  `vendite.fn_applica_cancellazione_fondo_fattura`, coi modi `contabile` (9), `fattura` (4), `soggetto_ruolo` (4).
* **I COMMENT.** Le policy con un COMMENT che nomina un nome da ritirare sono 19, non undici: 11 nominano un
  adattatore `via_*`, 8 la funzione del registro `fn_scope_ef_whitelist`. Con loro i COMMENT di
  `config.user_emittenti_fiscali`, di `magazzino.magazzini.emittente_fiscale_id`, di `fn_check_user_emittente_scope`,
  di `fn_resolve_emittente_fiscale_id` e delle funzioni chiamanti.
* **Il backend chiama un adattatore solo**, `via_sr`, in un punto solo (§7). Gli altri undici non hanno lettori
  fuori dal DB: si possono ritirare senza aspettare il BE.

**Due presidi che il BB accecherebbe.** Il test 13 riconosce i modi dal nome del risolutore: una chiamata
`BB(utente, 'fattura', id)` non la vede, e i 43 chiamanti uscirebbero dal presidio restando verdi. Il test 5 riconosce
gli adattatori dal nome `fn_scope_ef_whitelist_via_*`: il BB in una policy passerebbe. Tutti e due si estendono al
nome del BB **nello stesso changeSet che lo crea**, con la prova in rosso.

**Il registro, per il passo 3.** `config.scope_policy` e `config.identita_scope_bindings` non hanno lettori nel DB:
nessuna vista, nessun corpo (solo un commento in `fn_scope_fornitore_ownership`). Intorno hanno: le due ombre in
`storico`, le righe in `config/storico_set_storicizza.csv` e in `dbops/storico_scope_policy.csv`, il seed
`scope_policy.csv` con `20260418-70`, il backfill `80_data/20260418-71` che è `runOnChange` e **scrive** nei legami,
una policy RLS, i trigger d'automazione. ⚠️ Su un database ricostruito da zero `80_data` gira dopo `00_schema`: il
ritiro segue il precedente del registro dei canali (`80_data/20261106-62`, `vendite/test-registro-canali-ritirato-v1`),
non un `DROP` messo dove il seed lo trova già fatto. Il dettaglio si censisce al via del passo 3. ⚠️ Nei pgTAP e nei
CSV il nome `scope_policy` è quasi sempre `dbops.storico_scope_policy`, un'altra tabella che resta.

**Il piano in tre passi.**

1. **DB.** Il BB, sql `STABLE` `INVOKER` come gli adattatori, coi due presidi estesi, il pgTAP e la pagina. I 43
   chiamanti e le 15 funzioni con la composizione sul posto passano al BB. Si ritirano gli undici adattatori senza
   lettori nel backend, coi loro pgTAP, le pagine `manual/`, i COMMENT e le righe delle guide. `via_sr` resta, senza
   più chiamanti nel DB, per il solo backend.
2. **BE.** La chiamata passa al BB e i due modelli del registro si tolgono (§7).
3. **DB.** Si ritirano `via_sr`, le tre funzioni del registro e le due tabelle, con la sezione «Garanzie ritirate».

Il passo 1 ricrea 58 corpi (43 chiamanti e 15 con la composizione sul posto). Ognuno si prende dal catalogo, e la firma si ri-ancora ai suoi `%TYPE`.

**Le scelte per Tid.**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-PE-1 | Nome e firma del BB | `script.fn_scope_ef_via(p_auth_user_id, p_modo, p_valore)`, come nel censimento (B-13) |
| D-PE-2 | `via_efba` non è la composizione: esce da Q-S-1? | Sì: resta col suo nome e il suo unico chiamante. «Il conto è nel perimetro» ha tre scritture (B-12) ed è un tema del BE, già al §7 |
| D-PE-3 | Il passo 1 tocca i verbi di annullo e di cambio stato di **tutti** i documenti di vendita (preventivo, offerta, contratto, ordine, DDT, reso, commessa, lotto, listino): è il caso del fermo dei temi trasversali | L'ok esplicito: è la sostituzione di un nome con un pezzo comune, nessuna regola cambia. Un giro solo, scritto e provato per famiglia (magazzino, anagrafiche, pagamenti, vendite) |
| D-PE-4 | Sette chiamanti avvolgono l'adattatore in `COALESCE(…, false)`, che non serve: la canonica non risponde NULL | ~~Fuori dal giro~~. Rivista il 2026-12-23, sotto: **dentro il giro** |
| D-PE-5 | Sette verbi del lotto (`fn_annulla_lotto_da_draft`, `fn_riporta_lotto_a_draft`, `fn_cambia_stato_lotto`, `fn_elimina_fattura_da_lotto`, i due `proietta_stato`, `fn_escludi_documento_da_giro`) li nomina anche il passo 2 di [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md), che aspetta l'ok | L'ordine fra i due giri lo dà Tid. Chi arriva secondo riparte dal catalogo dopo l'apply del primo |

**Le scelte di Tid (2026-12-23).** D-PE-1, D-PE-2, D-PE-3 e D-PE-5 accolte come proposte. Su D-PE-4 Tid chiede
perché fuori dal giro, e la proposta è **rivista: dentro il giro**. Il motivo dato (la prova per confronto dei
corpi) era una comodità della sessione, non una ragione: i corpi si ricreano comunque, e un `COALESCE` lasciato lì
resta un debito che nessun giro riprende. Riletto sul catalogo: gli involucri sono 26 (4 nei controlli
dell'anagrafica, 14 nei verbi di pagamenti, 8 nei verbi di lotto e fattura; la prima rilettura ne contava 21),
tutti in corpi che il passo 1 ricrea. Che non servano lo dice la struttura:
`fn_check_user_emittente_scope` ritorna `fn_scope_ef_perimetro`, che è `perimetro IS NULL OR coalesce(emittente =
ANY (perimetro), false)` e non risponde NULL per nessun ingresso. Il pgTAP del BB lo fissa (utente NULL, valore
NULL, chiave che non si risolve, perimetro vuoto), così la garanzia che gli involucri davano a mano passa al BB.
Un fatto da scrivere nella pagina del BB, che il `COALESCE` non cambia: col perimetro «tutte» (super admin) una
chiave che non si risolve dà `true`; il «non trovato» lo dice il verbo, non il perimetro. Restano il via e il range.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 5 guide e 2 note; esiti del censimento del 2026-12-20,
rilette oggi `architettura-multi-face-auth` §«Il registro delle regole» e linee guida SQL §10.3):

* `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `contratto-guc-app`,
  `risorse-umane-e-accessi`, `storicizzazione-tabelle`: descrivono il registro, che Q-S-1 ritira. **Contraddette, per
  decisione già presa**: si aggiornano nel passo 3;
* linee guida SQL §10.3 («gli adattatori restano per la domanda su un emittente») e §2, `gestione-magazzino` (la riga
  degli adattatori di magazzino): **contraddette, per decisione già presa**: si aggiornano nel passo 1;
* le note `_identificativo-fiscale` e `_veste-esterna` nominano `via_sr`: coerenti fino al passo 3.

**Ricadute su BE e FE.** Al §7, voce Q-S-1, con l'elenco chiuso. Nel frontend nessuna.

#### Esito del passo 1 (2026-12-23)

Scritto e provato sullo scratch. **Non applicato, non committato.**

**Che cosa c'è.**

| ChangeSet | Che cosa fa |
| --- | --- |
| `script/20261223-77` | crea `script.fn_scope_ef_via(utente, modo, valore)`: sql, `STABLE`, `INVOKER`, `COST 5000`, `EXECUTE` all'app |
| `anagrafiche/20261223-78` | 3 funzioni al BB |
| `magazzino/20261223-79` | 9 funzioni al BB |
| `pagamenti/20261223-80` | 14 funzioni al BB (qui c'era la composizione scritta sul posto) |
| `vendite/20261223-81` … `-84` | 32 funzioni al BB: annullo (7), stato (11), lotto e fattura (8), listino (6, due `BEGIN ATOMIC`) |
| `script/20261223-85` | ritira gli undici adattatori che il backend non chiama; la preCondition chiede che nessuna funzione e nessuna policy li nomini più |
| `script/20261223-86` | otto COMMENT che nominavano un adattatore ritirato: sei policy di `vendite`, `config.user_emittenti_fiscali`, `magazzino.magazzini.emittente_fiscale_id` |

* I 58 corpi vengono dal catalogo di dbdev, cambiati nei soli punti della sostituzione: 50 chiamate a un adattatore,
  17 composizioni sul posto, 26 involucri `COALESCE(…, false)` tolti e un `IS TRUE` in
  `pagamenti.fn_prenota_fatture_distinta`. La testata viene dall'ultimo changeSet che dichiara la funzione, coi suoi
  `%TYPE`. 34 COMMENT di funzione sono riscritti al presente, dove nominavano l'adattatore.
* Restano `via_sr` (lo chiama il backend) e `via_efba` (un'altra domanda, D-PE-2).
* pgTAP nuovo: `script/test-fn-scope-ef-via-v1` (16 asserzioni: forma, dentro e fuori perimetro, mai `NULL`, ogni
  modo del registro, modo sbagliato, gli adattatori rimasti, chi scrive la composizione).
* Presidi estesi: il test 13 di `dbops/test-emittente-modi-registro-v1` legge anche il modo passato al BB (nei corpi
  fra apici, negli apici raddoppiati di un `format()` e nelle `BEGIN ATOMIC`); il test 5 di
  `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` rifiuta il BB in una policy.
* pgTAP adeguati: `rls/test-rls-lotti-satelliti` e `rls/test-rls-listini-satelliti` (chiamavano un adattatore
  ritirato), `dbops/test-comment-al-presente-v1` (l'elenco degli oggetti fuori schema).
* Doc: pagina nuova `script/manual/fn_scope_ef_via`; tolte le pagine `manual/` di `via_commessa`, `via_fattura`,
  `via_magazzino`; aggiornate quelle di `via_sr`, `via_efba`, `fn_check_user_emittente_scope`, le pagine di
  magazzino, listino, anagrafiche e coda di stampa che nominavano un adattatore, le note `_identificativo-fiscale` e
  `_veste-esterna`, le linee guida SQL §10.3, `gestione-magazzino`, `contratto-guc-app`, `api.md` e
  `api_gestione_code`.

**Un fatto di modello fissato nel test e nella pagina.** L'azienda attiva di sessione restringe chiunque: con lei
accesa una chiave che non si risolve dà «no» anche al super admin. Senza, al super admin dà «sì». Il COMMENT del BB
lo dice così.

**Che cosa è provato**, sullo scratch `zeroerp_ruoli`, con `scripts/prova_changeset.py`, in `ROLLBACK`:

* i dieci changeSet girano per intero; dopo `-77` … `-84` la preCondition di `-85` legge 0 (prima 40);
* per le 58 funzioni, prima e dopo: argomenti, risultato, `SECURITY`, volatilità, `SET`, `COST`, `ROWS`, parallelismo,
  ACL e proprietario identici; il corpo cambia solo nelle righe della sostituzione; il corpo di partenza dello
  scratch è uguale a quello di dbdev;
* la rollback, simulata dall'ultimo al primo, riporta funzioni, COMMENT e adattatori allo stato di partenza (cambia
  solo l'ordine delle voci nell'ACL degli adattatori ricreati);
* il pgTAP del BB: 16 su 16; i due presidi: verdi, e **rossi sotto mutazione** (un modo finto in tre forme per il
  test 13, il BB in una policy per il test 5, il BB che risponde `NULL` per i test 7 e 8 del suo pgTAP);
* 21 pgTAP di regressione (uno per ogni funzione ricreata che un test nomina, più `test-riferimenti-morti-v1`,
  `test-catalogo-messaggi-errore-completo`, `test-security-definer-search-path-v1`,
  `test-definer-senza-public-v1`): nessun rosso nuovo;
* i guardrail delle forme, dei COMMENT al presente, di `runOnChange`, del preambolo e del testo di catalogo.

**Che cosa NON è provato.**

* La prova gira da proprietario su uno scratch senza dati di dominio: la suite col runner dell'applicazione, su
  dbdev, è di Tid dopo l'apply. In particolare il pgTAP nuovo crea due aziende e spegne la GUC dell'azienda attiva:
  col runner va visto.
* `magazzino.fn_guard_magazzino_nel_perimetro` non è nominata da nessun pgTAP: la esercitano i verbi che la chiamano.
* ~~Il test 16 del pgTAP del BB non vede una composizione riscritta dentro una `BEGIN ATOMIC`.~~ Chiuso dalla
  verifica (2026-12-23): il test legge anche `pg_get_function_sqlbody`.
* La doc autogenerata non è rigenerata: si rigenera dopo l'apply. Fino ad allora i link alla scheda
  `funzioni/fn_scope_ef_via` puntano a una pagina che non c'è ancora.

**Debito residuo, dichiarato.**

* Il COMMENT di `script.fn_resolve_emittente_fiscale_id` dice «gli adattatori `fn_scope_ef_whitelist_via_*`»: lo
  scrive il generatore `dbops.fn_genera_risolutori_emittente`, e resta vero finché c'è `via_sr`. Va col passo 3.
* Cinque policy nominano nel COMMENT `via_sr` (quattro) o `via_efba` (una, `rls_attivita_consumi_ef_whitelist`), e
  otto la funzione del registro: passo 3.
* Sette pgTAP nominano un adattatore ritirato in un commento datato, che racconta com'era la policy
  (`vendite/test-lista-commessa-attivita-fatturata-v1`, `vendite/test-numerazione-guard-coerenza-v1`,
  `vendite/test-fn-preventivo-ha-residuo-commessa-v1`, `vendite/test-preventivi-approvazione-prezzo`,
  `rls/test-rls-fatture-residuo`, `rls/test-rls-fatture-stampa-coda`, `script/test-policy-funzioni-cost-v1`): non
  toccati.
* `via_sr` resta una seconda scrittura della composizione fino al passo 3.
* Il COMMENT di `script.fn_check_user_emittente_scope` dice ancora che la usano «gli adapter RLS
  (`fn_scope_ef_whitelist` e famiglia)» e porta marche di revisione: non nomina il BB, che ora è il suo chiamante
  principale. Nomina la funzione del registro, quindi si riscrive col passo 3 (aggiunto dalla verifica, 2026-12-23).

**Per l'apply.** I dieci file vanno insieme e nell'ordine dei numeri. D-PE-5: sette verbi del lotto li ricrea
`vendite/20261223-83`; il cantiere della fattura numerata non inviata, se li tocca dopo, riparte dal catalogo.

#### Verifica critica del passo 1 (2026-12-23)

`/verifica-db` in una sessione nuova. Niente applicato né committato (`databasechangelog` di dbdev e dello scratch
fermi a `20261223-76`).

**Che cosa è stato riguardato, senza partire dagli strumenti di chi ha scritto.**

* I dieci changeSet rilanciati sullo scratch nell'ordine dei numeri, e il catalogo letto prima e dopo dentro la
  stessa transazione di prova (`pg_get_functiondef`, attributi di `pg_proc`, ACL, proprietario, COMMENT). Cambiano
  58 funzioni, e in nessuna cambiano argomenti, risultato, `SECURITY`, volatilità, `SET`, `COST`, `ROWS`,
  parallelismo, ACL o proprietario. Nei corpi cambiano solo le righe della sostituzione. Spariscono gli undici
  adattatori, nasce il BB, restano `via_sr` e `via_efba`. La preCondition di `-85` passa da 40 a 0.
* Ogni chiamata sostituita porta il modo che l'adattatore passava al risolutore: i dodici corpi letti dal catalogo
  hanno ciascuno il modo del proprio nome (`via_sr` è `soggetto_ruolo`).
* I 26 involucri `COALESCE` tolti e l'`IS TRUE`: la canonica finisce in `script.fn_scope_ef_perimetro`, che è
  `perimetro IS NULL OR coalesce(…, false)`, e non risponde `NULL`.
* L'ordine da zero (linee guida SQL §11.14): `00_schema` e `20_code` girano per numero, quindi `-77` precede i
  chiamanti e `-85` li segue. Nelle fasi dopo (`80_data`, `90_end`) nessun changeSet pretende un adattatore
  ritirato: i due che lo nominano lo fanno in un testo e in una rollback.
* I 34 COMMENT di funzione, parola per parola: cambiano il nome dell'adattatore e le marche di storia.
* Nomi ritirati fuori dal DB: nessuna chiamata in `backend/`, `frontend/` e nei pgTAP.

**Corretto.**

* `script/test-fn-scope-ef-via-v1`, test 16: leggeva solo `prosrc` e non vedeva una composizione riscritta in una
  `BEGIN ATOMIC`. Ora legge `coalesce(pg_get_function_sqlbody, prosrc)`. Provato in rosso con un mutante `BEGIN
  ATOMIC` che riscrive la composizione: cade il solo test 16.
* `docs/it/backend/vendite/manual/api_fattura_dettaglio.md`: la riga di storia dava `fn_scope_ef_whitelist_via_fattura`
  senza dire che è ritirato.

**Guide.** `scripts/guide_coinvolte.py` sui dieci changeSet dà 49 guide e 17 note, perché i verbi ricreati sono
nominati quasi ovunque. Nessuna guida e nessuna nota nomina più un adattatore ritirato, e le regole non cambiano:
**coerenti**. Restano gli esiti scritti sopra per il registro (passo 3).

**Regressione.** 28 pgTAP sullo scratch, da proprietario: nessun rosso nuovo. ⚠️ In una corsa del lotto il test 16
è uscito rosso una volta e verde nelle quattro corse successive (da solo, in un lotto piccolo, nel lotto intero),
senza che niente fosse cambiato in mezzo: non riprodotto e non spiegato. Se col runner esce rosso, è il primo da
guardare. `pre-commit` sui file del perimetro: verde, tranne `check-i18n-keys`, che è rosso per le chiavi già
chieste al FE in K-4 e K-5 di [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md).

**Non rifatto.** La rollback dei dieci changeSet (provata da chi ha scritto) e le tre prove in rosso dei presidi.

#### Dopo l'apply (2026-12-23)

`20261223-77` … `-86` applicati da Tid su dbdev: i dieci sono nel registro dei changeSet, `script.fn_scope_ef_via`
esiste, e degli adattatori `fn_scope_ef_whitelist_via_*` restano due, `via_sr` e `via_efba` (riletto dal catalogo,
in sola lettura). pgTAP verdi col runner dell'applicazione (Tid). Doc autogenerata rigenerata (Tid): la scheda
`funzioni/fn_scope_ef_via` c'è, le undici degli adattatori ritirati non ci sono più. Committato su richiesta di
Tid, coi soli file di questo giro.

Dei punti lasciati «non provati» nell'esito del passo 1 si chiudono la suite col runner e la doc. Resta aperto
il debito dichiarato lì, tutto del passo 3. **La richiesta al BE (§7, voce Q-S-1) ora può partire.**

## 7. Ricadute su BE e FE

Nessuna nel giro 0. Qui restano le richieste aperte; quelle fatte (D-3, G-6, il giro 1b col ritiro della
scorciatoia del super admin, le due segnalazioni dell'area C2) sono nell'archivio, §7.

* D-21 e Q-S-14 (2026-12-21): nessun percorso del BE si rompe. **Dopo l'apply**, due file da allineare al catalogo:
  `backend/apps/core/services/error_policies_generated.py` (generato: si rigenera) e
  `backend/apps/core/services/error_messages_fallback.py`, riga 529 (`E_DOC_COMPONENTE_OBBLIGATORIO`, il testo nuovo) e
  riga 277 (`E_COMPONENTE_PREZZO_PENDENTE` parla ancora di emissione). `purge_componenti_riga` in
  `backend/apps/vendite/db/_componenti_repo_mixin.py` non ha chiamanti e ora sarebbe rifiutata sugli obbligatori: si
  ritira;
* Le cifre in aumento (§8.1, `20261221-41`, `-42`), **al team FE**, applicate il 2026-12-22: in
  `frontend/src/amministrazione/components/RegistroNumerazioneDrawer.vue` il campo delle cifre è disabilitato quando la
  forma è bloccata (`formaBloccata`), e il payload non le manda. Va abilitato anche a forma bloccata, col minimo alle
  cifre di adesso più una, e mandato nel payload. Il DB rifiuta ogni altro cambio. Il motivo del blocco, con la sua
  `reason_key`, resta quello di oggi; il testo di `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` cambia nel catalogo. Cambia
  anche il testo della chiave `amministrazione.registri_fatturazione.forma_blocco.ha_numerato` in
  `frontend/src/locales/it.json` e `en.json`: dice che la forma «non si può più cambiare», e accanto al campo delle
  cifre abilitato va detto che si possono solo aumentare. ⚠️ Dopo un aumento lo stesso registro ha numeri di
  lunghezze diverse: una lista che li ordina come stringa li mette fuori progressione. Il BE non cambia: la chiamata
  a un argomento della check resta valida;
* Il numero del documento che finisce le cifre (§8.1, `20261221-40`): codice nuovo `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`,
  TECNICO, applicato il 2026-12-22. Si rigenera `backend/apps/core/services/error_policies_generated.py`, e il testo di ripiego
  va in `backend/apps/core/services/error_messages_fallback.py`, come per `E_CODICE_CIFRE_ESAURITE`. Nessun percorso
  cambia: il documento che prima riceveva un numero tagliato ora riceve l'errore;
* **Il nome nuovo del confronto fra livelli (2026-12-23): richiesta al BE e al FE, cambia per primo il DB.**
  `script.fn_area_consente_azione` diventa `script.fn_livello_arriva_al_minimo` (D-SP-1): stessa firma, stessa
  regola, il nome vecchio è ritirato dal `20261223-51`. **Dall'apply, finché il BE non cambia il nome, la lettura
  del profilo di reparto per area fallisce** (funzione inesistente): scelta di Tid, il progetto non è in produzione.
  Censito dal DB il 2026-12-23, in lettura. Elenco chiuso dei file:
  `backend/apps/amm_software/db/amm_software_repository.py`, riga 1030 (la chiamata nella query di `limitata_da_area`)
  e riga 1017 (il commento); `backend/apps/amm_software/tests/api/test_permessi_effettivi_operatore.py`, riga 144
  (`assertNotIn` sul nome vecchio: col nome nuovo, altrimenti il presidio non guarda più niente);
  `backend/apps/amm_software/tests/db/test_profilo_reparto_tetto_area_db.py`, riga 7 (commento);
  `frontend/src/amministrazione/components/OperatorePermessiTab.vue`, riga 34, e `RepartoProfiloEditor.vue`, riga 20
  (commenti). Nessun contratto di risposta cambia;
* **La sede della catena d'area (2026-12-23): proposta al BE, niente si rompe.**
  `backend/apps/core/services/permissions_resolver.py`, intorno alle righe 393-406, chiede «sull'area c'è una scelta
  di qualcuno?» rileggendo `config.user_override_aree` e `script.fn_get_permessi_ereditati_aree`: è la colonna
  `scelto` di `script.fn_get_permessi_effettivi_aree(utente, area)`, che nasce col `20261223-41`. La query di oggi
  resta valida; passare alla sede toglie una seconda lettura della stessa regola;
* **L'etichetta di ripiego del documento (2026-12-23): un controllo al BE.** A testata assente il DB ora dice la
  parola della sorgente e l'id («Offerta #12»), non più il codice riscritto («Offerta Commerciale #12»). A testata
  presente niente cambia. `backend/apps/vendite/services/_righe_bozza_guard.py` tiene in `PAROLA_ETICHETTA` una copia
  voluta delle parole con cui il DB apre l'etichetta, presidiata da `test_righe_bozza_guard`: oggi coincide con
  `config.sorgenti.etichetta`, che dal `20261223-53` è l'unica fonte del DB. La richiesta è censire se un test o una
  schermata fissa la frase di ripiego vecchia; dal DB, in lettura, non ne risultano;
* Q-S-4 e Q-S-2 cambiano contratti letti dal backend: se decisi, la richiesta al team BE/FE si scrive col percorso intero;
* Q-S-1 (aggiunta il 2026-12-20, mancava): il BE chiama un adattatore vivo, `fn_scope_ef_whitelist_via_sr`, in
  `pagamenti_repository.py` (riga 1969 al 2026-12-20), e ha i modelli Django delle due tabelle del registro in
  `apps/config/models.py`. La richiesta è «censisci i lettori degli adattatori `via_*` e delle due tabelle», con questi
  due file come elenco di partenza. **Cambia per primo il DB** per il BB (che nasce accanto agli adattatori), **poi il
  BE** passa al BB e toglie i modelli, **poi il DB** ritira adattatori e tabelle.
  **Censito dal DB il 2026-12-23, in lettura** (§5.3): il backend chiama un adattatore solo, `via_sr`, in
  `backend/apps/pagamenti/db/pagamenti_repository.py`, riga 1969; i due modelli `ScopePolicy` e
  `IdentitaScopeBinding` stanno in `backend/apps/config/models.py`, righe 379-430, e nessun altro file del backend
  li nomina. Quattro commenti nominano un nome che si ritira: `apps/anagrafiche/db/titoli_iva_repository.py` riga 21,
  `apps/vendite/services/vendite_service.py` riga 2018, `apps/core/api/base_views.py` riga 325,
  `apps/pagamenti/tests/db/test_perimetro_conti_incasso.py` riga 22. Nel frontend niente. La richiesta parte quando
  il BB è applicato (passo 1), col suo nome.
  **La richiesta, scritta il 2026-12-23 (parte ad apply fatto).** Il BB è `script.fn_scope_ef_via(utente, modo,
  valore)`, con `EXECUTE` all'applicazione. Elenco chiuso: (1) in `pagamenti_repository.py` la chiamata
  `script.fn_scope_ef_whitelist_via_sr(utente, sr)` diventa `script.fn_scope_ef_via(utente, 'soggetto_ruolo', sr)`:
  stessa risposta, mai `NULL`; (2) i modelli `ScopePolicy` e `IdentitaScopeBinding` si tolgono da
  `apps/config/models.py`; (3) i quattro commenti nominati sopra prendono il nome nuovo. Gli altri undici adattatori
  il backend non li chiama: dopo l'apply non esistono più. Quando il BE ha fatto, il DB ritira `via_sr`, le funzioni
  del registro e le due tabelle (passo 3);
* **Il codice di invocazione dell'annullo (2026-12-22): richiesta al BE, cambia per primo il DB.** Q-S-21 è rivista
  (§8.1): `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `TECNICO`, nasce coi changeSet `20261222-07` e `-08`. Lo sollevano il
  guard di parametro di `script.fn_check_annullo_movimento_titolo_iva`, che prima sollevava `E_PARAMETRO_INVALIDO`, e i
  due di `anagrafiche.fn_annulla_movimento_titolo_iva`, che prima sollevavano `E_TITOLO_IVA_ANNULLO_INCOERENTE`. La
  nota di catalogo di quest'ultimo ora dice solo la coerenza della riga. **Censito dal DB il 2026-12-22, in lettura**:
  nel backend e nel frontend i due codici compaiono solo nei due file qui sotto, e nessun test li nomina.
  Il chiamante (`titoli_iva_service.annulla_movimento`) chiede già il motivo e verifica il movimento prima di chiamare,
  quindi non cambia. Il DB è applicato (2026-12-22): il BE può partire. Elenco chiuso dei file:
  `backend/apps/core/services/error_policies_generated.py`, che si rigenera con `manage.py genera_error_policies`;
  `backend/apps/core/services/error_messages_fallback.py`, una riga a mano senza segnaposto: «L'annullo è stato
  chiamato senza il movimento o senza il motivo.»;
* Q-S-13 (aggiunta il 2026-12-20, notte): il cambio password obbligato si accende quando la password la imposta un
  amministratore per l'utente. Oggi il BE lo mette solo a falso (`auth_repository.set_deve_cambiare_password`). La
  richiesta chiede il censimento dei punti in cui una password è scelta da qualcuno che non è il titolare, e
  l'accensione lì. Se il censimento non ne trova, lo dice: allora l'interruttore non ha chi lo accende e torna a Tid;
* B-12, nell'allegato: il filtro del backend sopra la RLS dei billing account ha il NULL capovolto rispetto al DB. È una
  segnalazione per il team BE/FE, da girare con la richiesta del giro che tocca il perimetro.

### Esito del giro BE/FE (2026-12-23, sessione `dev/backend-tid`)

Non committato. Provato coi test del blocco, sul DB vero dove il binding conta (`ZEROERP_TEST_DB_E2E=1`): 284 test
Django verdi, `vitest` verde sui due spec toccati, `pre-commit` verde sui file del giro.

| Richiesta | Esito |
| --- | --- |
| Q-S-1, passo 2 | ✅ `pagamenti_repository.emittente_nel_perimetro` chiama `script.fn_scope_ef_via(utente, 'soggetto_ruolo', sr)`, senza `COALESCE`; provato sul DB vero (`test_perimetro_conti_incasso`). I modelli `ScopePolicy` e `IdentitaScopeBinding` sono tolti da `apps/config/models.py`, con la loro voce del catalogo BB. I quattro commenti non nominano più nomi che si ritirano. **Il DB può ritirare `via_sr`, le funzioni del registro e le due tabelle (passo 3)** |
| Il nome nuovo del confronto fra livelli | ✅ `fn_livello_arriva_al_minimo` nella query di `limitata_da_area` e nel presidio `assertNotIn`; provato sul DB vero (`test_profilo_reparto_tetto_area_db`). L'elenco chiuso mancava di tre file, corretti: `frontend/src/amministrazione/tettoArea.js` (due commenti), `tettoArea.spec.js`, e la voce di `tettoArea.js` nel catalogo BB frontend |
| La sede della catena d'area | ✅ `PermissionResolver.area_configurata` legge `scelto` di `script.fn_get_permessi_effettivi_aree(utente, area)`. Stessa risposta in ogni caso, area fuori catalogo compresa (dal corpo: `uoa.id IS NOT NULL OR e.area_id IS NOT NULL`); provato sul DB vero (`test_area_configurata_db`) |
| Le policy d'errore e i ripieghi | ✅ `error_policies_generated.py` rigenerato: sedici codici nuovi, nessuna classe cambiata. Sedici ripieghi nuovi in `error_messages_fallback.py`, e tre riscritti: `E_DOC_COMPONENTE_OBBLIGATORIO`, `E_COMPONENTE_PREZZO_PENDENTE` (non parla più di emissione), `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` (dice che le cifre si possono solo aumentare). Fra i sedici ci sono tre codici che nessuna richiesta nominava, `E_CONTATORE_CHIAVE_IMMUTABILE`, `E_CONTATORE_NON_ARRETRA`, `E_CONTATORE_SOTTO_IL_SEME` (brief-db-contatori-non-arretrano), e i codici di [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md) |
| D-21 | ✅ `purge_componenti_riga` ritirato dal mixin, con la riga del test che lo nominava e la voce del catalogo BB |
| Le cifre in aumento | ✅ `RegistroNumerazioneDrawer.vue`: a forma bloccata prefisso e suffisso restano spenti, il campo delle cifre resta acceso e parte nel payload **solo se aumentato**. ⚠️ Scelta diversa dalla richiesta: il minimo del campo è alle cifre salvate, non a quelle più una, così il campo mostra il valore di adesso e «non tocco» resta un valore ammesso; chi non aumenta non manda le cifre. Al massimo delle cifre il campo si spegne. Spec nuovo, `RegistroNumerazioneDrawer.spec.js`, cinque casi, provato in rosso. La chiave `forma_blocco.ha_numerato` dice che le cifre si possono solo aumentare, in italiano e in inglese |
| L'etichetta di ripiego | ✅ Censito: nessun test e nessuna schermata fissa la frase di ripiego vecchia. `PAROLA_ETICHETTA` coincide con `config.sorgenti.etichetta` sulle cinque sorgenti che nomina |
| `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` | ✅ policy rigenerata e ripiego, col testo chiesto |

**Torna a Tid:**

* **Q-S-13, il censimento non trova chi accende l'interruttore.** Nel backend nessuno sceglie la password di un
  altro: l'operatore nasce con un segnaposto non utilizzabile e la sceglie dall'invito
  (`amm_software_service.crea_operatore`), il reset passa da un link monouso, l'iscrizione e l'attivazione della
  veste la chiedono al titolare, il cambio è del titolare, e `crea_primo_amministratore` lo lancia chi diventerà
  amministratore. Resta `provision_utenti_sviluppo`, che genera le password degli utenti `dev.*`: il verbo lo
  rifiuta in PRODUZIONE, e quelle password finiscono nell'ambiente per gli accessi automatici, quindi accendere lì
  l'obbligo fermerebbe gli smoke. Niente è stato acceso;
* **B-12, metà BE fatta il 2026-12-24** (via di Tid, non committata). **Il filtro del backend resta** sopra la RLS
  dei billing account: è la regola scritta in `api.md` §Enforcement RLS («il filtro applicativo sta sulle liste di
  testata di `vendite` e `anagrafiche`»), la presidia `test_scope_ba_delega_alla_fn` («togliere il filtro non è
  delegarlo») e `brief-be-pratiche-perimetro-emittente-lato-python` la estende a `pratiche`. Toglierlo sarebbe un
  cambio di modello, e in due punti non si può nemmeno: `_RUOLO_CL_SCOPE_SQL` (soggetti) e `_SCOPE_EMITTENTE_SQL`
  (istanze) non filtrano righe di billing account, dicono «il ruolo o l'istanza è visibile se lo è un suo conto».
  **Ciò che cambia è la funzione**: le sei chiamate dei quattro repository (`billing_account`, `clienti`,
  `istanze_utility`, `soggetti`) passano a `script.fn_scope_ef_perimetro(<perimetro>,
  script.fn_get_ba_emittente_sr_id(<ba>))`, la composizione della policy, con la convenzione del perimetro (NULL =
  tutti) e un parametro solo dove la riga è il conto. Nei due punti con la `EXISTS` il ramo `IS NULL` davanti
  resta: dice che chi non ha restrizioni vede anche il ruolo senza cliente e l'istanza senza conto.
  Presidi: `test_scope_ba_delega_alla_fn` (le due funzioni nominate dai quattro repository, e la funzione vecchia
  a zero chiamanti) e tre test nuovi sul DB vero in `test_lookup_restore_scope_db` (i quattro perimetri: proprio,
  tutti, un altro, nessuno), provati in rosso. **Al DB**: `script.fn_check_ba_visible_for_emittenti` non ha più
  chiamanti nel backend e si può ritirare (riga 5-nonies), dopo il commit di questo giro;
* **I numeri di lunghezze diverse dopo un aumento delle cifre**: censiti il 2026-12-24. Hanno un brief loro,
  [brief-db-progressivo-numerico-sui-documenti](brief-db-progressivo-numerico-sui-documenti.md), aperto e non
  iniziato, con le quattro decisioni prese da Tid il 2026-12-24: riparte la sessione DB;
* **Q-S-4 e Q-S-2** non hanno una richiesta scritta: non sono decise.

## 8. Ciò che il giro 0 ha lasciato aperto

Il racconto delle aree è nella [storia](../work-done/2026/brief-db-revisione-script-storia.md), §8. Qui solo ciò che chiede ancora lavoro.

### 8.1 Difetti nuovi, trovati scrivendo

✅ Tutti chiusi al 2026-12-22: l'area spenta, l'oggetto fuori catalogo, il numero del documento che finisce le cifre
e le cifre in aumento, i jolly della ricerca, D-21, il codice di invocazione dell'annullo; i contatori in
[brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md). Il testo, con le domande,
le decisioni e le prove, è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §8.1, con la
stessa numerazione: i changeSet e le pagine che citano «§8.1» la trovano lì.

### 8.2 Guide: residui di forma, per il giro dei metadati

* `gestione-commesse`: due nomi di brief (righe 85 e 847 al 2026-12-20).
* `modello-documento-di-vendita`: §10 (una fotografia datata), §12 (link ai brief).
* `processi-automatici-classe-e-identita`: riga 229, un brief citato per percorso.
* Nessuna guida descrive la grammatica della segment key: oggi sta solo nella pagina di `fn_segment_key`. Si scrive
  nella guida delle commesse o in `sorgente-polimorfa` quando serve a un lettore.

### 8.3 Presidi deboli

* Il caso 25 del pgTAP del prezzo in attesa sui contratti si salta quando manca un componente in attesa: può essere
  verde senza provare niente.
* Senza un pgTAP proprio: `fn_sorgente_provenienza`, `fn_segment_key`, `fn_get_catasto_source_by_istanza` e diverse
  funzioni dell'area F (elenco nella storia, §8.8).
* Il seed di `config.scope_policy`, riga `EF_WHITELIST`, dice «whitelist vuota = accesso globale», falso (si ritira col
  registro, Q-S-1).

## 9. L'analisi critica del piano (2026-12-20)

Fatta e corretta lo stesso giorno: i cinque difetti del piano e ciò che non ha fatto sono
nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §9-bis (nell'archivio il §9 è già dei COMMENT).
