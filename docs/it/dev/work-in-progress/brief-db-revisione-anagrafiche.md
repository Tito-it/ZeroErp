# Brief DB — Revisione dello schema `anagrafiche`: la documentazione, le segnalazioni di codice, i metadati

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: la sessione DB.** Il giro BE di T3 (§33.7 punto 12: policy e ripieghi dei cinque codici nuovi, la copia BE della
whitelist di `fn_update_cliente` ritirata con la scelta (a), la lettura tipata dei campi del cliente) è committato su
`dev/backend-tid` (2026-12-01); a Tid la PR. Alla sessione DB restano un commento da correggere
nel corpo di `fn_update_cliente` (§33.7 punto 12, R-BE-T3-1), da portare col prossimo changeSet sulla funzione, e il tipo
di garanzia in una tabella di codici (R-DB-T3-2, scelta 2 di Tid). Il giro T3 è chiuso lato DB:
applicato, pgTAP verdi, doc auto-generata rigenerata, `/verifica-db` fatta, committato in `c252dffb4` e mergiato con la
PR #315 (2026-12-01). T10, i titoli IVA, è passato il 2026-12-01 a
[brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md), con le decisioni già prese:
lì aspetta il via. **Poi la sessione DB**: T11, la forma, col via di Tid. Per Tid restano il collaudo a
video del giro BE/FE di T13 (§31.9.2, `9b268af15`, PR #312), quello di §30.3 (`f698949ec`) e la baseline B-7 di Q-BE-4
se vuole confermarla (§29.4). Q-BE-3 e R-BE6 sono passate a
[brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6.6 (Tid, 2026-11-29). Tid, quando vuole: il
collaudo a video del ritiro (§27.8.3).
Lo stato di ogni giro sta nel piano a spunta del §0 e nella sua sezione: qui solo chi e dove.
I giri chiusi (§12-§16, §18-§26) sono in
[brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md), con la stessa
numerazione (Tid, 2026-11-30); i loro residui aperti sono in §32.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ team BE/FE | La richiesta del giro T8b: censita (2026-11-27) | §26.1 | — |
| 2 | team BE/FE | ✅ La richiesta del giro T8a, committata (`e3b39de2b`). Tid: i residui di dbdev | §26.1; §25.11.2 | — |
| 2-bis | Tid | T12: ✅ applicato, pgTAP verdi, doc auto-generata rigenerata, baseline B-7 allineata, committato (2026-11-29). Dopo: T3, T10, T11, ciascuno col via | §27.6, H4; §0 fase 8 | — |
| 2-ter | ✅ team BE/FE | T12: il campo «Ritirato dal», i picker, i codici, il censimento dei lettori: fatto e provato (2026-11-29). Tid: commit e collaudo a video | §27.8 | — |
| 3 | ✅ team BE/FE | La richiesta del giro T8c: censita; la riconsegna senza vettore (D-BE-2) fatta il 2026-11-27, il picker di vettore e PSP (D-BE-1) il 2026-11-29 | §26.1, §26.2, §30 | — |
| 4 | ✅ team BE/FE | Il giro 6: censito, e la scheda «Billing account» in consultazione, del solo SUPER_ADMIN (2026-11-27) | §26.2 D-BE-3 | — |
| 5 | ✅ team BE/FE | `test_gli_obbligatori_copiati_dal_primo`, adeguato a D-T7a-4 (2026-11-27) | §26.1 | — |
| 6 | ✅ team BE/FE | Fase 7: le due correzioni erano già fatte; R-BE6 passata con Q-BE-3 a brief-db-accessi-area-clienti §5.6.6 (2026-11-29) | §26.1 | — |
| 6-bis | ✅ team BE/FE | Q-BE-2 e Q-BE-5: applicati e committati (2026-11-28); la richiesta al BE evasa (2026-11-29: Q-BE-2 senza codice, le chiavi `ba_blocco` tolte, nessun lettore di `reason_key`). Restano Q-BE-1, -3, -4 (sessione DB) | §26.4.2, §27.8 | — |
| 6-ter | ✅ team BE/FE | La colonna «Ritirato dal»: seed (§28.5), chiave i18n, ordinamento e cella fatti (2026-11-29); `check_i18n_keys` pulito | §28.6 (3), §30 | — |
| 6-quater | Tid | Q-BE-1 con D-T12-6: ✅ applicato, pgTAP verdi, doc auto-generata rigenerata, baseline e B-7 verdi, committato (`1bcb50f31`, 2026-11-29) | §28.5 | — |
| 6-quinquies | ✅ team BE/FE | La richiesta di §28.6: picker di vettore e PSP dalla vista, il codice nuovo, la colonna, il censimento: fatti e provati (2026-11-29). Tid: commit e collaudo a video | §30 | — |
| 6-sexies | Tid | Q-BE-4: ✅ applicato, pgTAP verdi, doc rigenerata, committato e pushato (2026-11-29); ✅ §29.5 fatto dal team BE/FE (il test di §21.7 dal requisito della natura, §30). Tid: baseline B-7 | §29.4, §30 | — |
| 6-septies-bis | sessione DB | T13: ✅ il giro scritto e provato sullo scratch (2026-11-29): il BB e le madri, le viste e le liste, area e permessi, la simmetria delle tabelle, la doc | §31.6 | — |
| 6-septies-ter | ✅ Tid | T13: ✅ apply, pgTAP verdi, doc auto-generata rigenerata (2026-11-29); ✅ il -41 `runAlways` provato, le due viste a `r`; ✅ baseline B-7; ✅ commit (2026-11-30); ✅ push e PR #309, mergiata | §31.6, §31.8 | — |
| 6-septies | ✅ team BE/FE | T13: le chiavi i18n, i modelli `anagrafiche/vettore` e `pagamenti/psp`, il censimento della ricerca (2026-11-30) | §31.7, §31.9 | — |
| 6-octies | ✅ team BE/FE | T13: le due gestioni sul BB delle specializzazioni (D-BE-T13-1 (a)), fatte e provate (2026-11-30) | §31.9.1 | — |
| 6-nonies | Tid | T13: ✅ commit del giro BE/FE (`9b268af15`, PR #312, 2026-11-30); collaudo a video | §31.9.2 … §31.9.4 | — |
| 6-decies | Tid | ✅ T3: decise tutte il 2026-11-30 (D-T3-1 … -11 e -3-bis) | §33.4 | — |
| 6-undecies | ✅ sessione DB (lettura, 2026-11-30) | T3: il censimento di §33.6 (le chiavi di `fn_update_cliente`, i lettori delle due viste, i codici che cambiano, chi confronta `data_chiusura` a mano, chi legge `ATT`/`DISP`, `pdp.cliente_id`) | §33.6 | — |
| 6-duodecies | sessione DB | ✅ T3: il giro scritto e provato il 2026-11-30 (§33.8) | §33.7 | — |
| 6-terdecies | ✅ Tid | T3: apply, pgTAP verdi, baseline allineata, doc auto-generata rigenerata (giro del §33.8 e -29 del §33.9), `/verifica-db`, commit `c252dffb4`, PR #315 mergiata (2026-12-01) | §33.8, §33.9 | — |
| 6-quaterdecies | ✅ team BE/FE | T3: policy e ripieghi dei cinque codici nuovi; la copia BE della whitelist di `fn_update_cliente` ritirata, scelta (a) di Tid; la lettura tipata dei campi del cliente (`/verifica`). Committato su `dev/backend-tid` (2026-12-01); Tid: PR | §33.8, §33.6.1, §33.7 (12) | — |
| 6-quindecies | sessione DB | T3: R-BE-T3-1, il commento di `fn_update_cliente` che nomina `CLIENTE_UPDATE_ALLOWED` (ritirata), col prossimo changeSet sulla funzione | §33.7 (12) | — |
| 6-sexdecies | sessione DB | T3: R-DB-T3-2, il tipo di garanzia del cliente in una tabella di codici con FK e un codice per il rifiuto (scelta 2 di Tid) | §33.7 (12) | — |
| 7 | sessione DB | Il brief nuovo di T6 (con l'ultimo contatto del soggetto, §22.7); S1 in `sviluppo-gestione-clienti-v2` | §0 fase 6; §17.1 | — |
| 7-bis | ✅ Tid | T10, i titoli IVA (S44): analisi e decisioni fatte, poi spostato in [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md) (2026-12-01) | §34 | — |
| 7-ter | sessione DB | T11, la forma | §17; §0 fase 8 | il via di Tid |
| 8 | sessione DB | Il giro dei metadati, per ciò che i giri di codice non hanno già riscritto | §8 | 2-bis |
| 9 | sessione DB | L'archiviazione in `work-done/`, col debito dei temi spostati nei loro brief | §11 | 2 … 8 |

**Decisioni aperte di Tid:** il via a T11. T10 è nel suo brief (2026-12-01). Nessuna su T3: D-T3-1 … -11, -3-bis e -4-bis decise il 2026-11-30, via al giro lo stesso giorno (§33.4, §33.7): D-T3-4 (a) è un cambio di modello; D-T3-9 corregge il periodo del cliente sulla chiusura **inclusiva**. Nessuna su T13 (D-BE-T13-2 e -3 decise «ok» il 2026-11-30 e fatte, §31.9.4); D-BE-T13-1 decisa **(a)** il 2026-11-30, §31.9. Nessuna sul giro DB di T13 (D-T13-0 … -2, §31.2, e D-T13-3 … -11, §31.5.2, decise il 2026-11-29; via lo stesso giorno). Nessuna su Q-BE-4 (D-QBE4-1 … -3 come proposte, 2026-11-29). Nessuna sul giro del §28: D-QBE1-1 … -6 come proposte, D-QBE1-7 **c** (rosso i18n
temporaneo accettato), 2026-11-29. Nessuna su T12 (D-T12-0 … -6 e D-U-14 decise il
2026-11-29, §27.4); D-T12-6 prende D-T8a-6 e va con Q-BE-1, in §28. D-T8a-12 è passata a
[brief-db-block-attivo-e-validita](../work-done/2026/brief-db-block-attivo-e-validita.md) (chiuso il 2026-11-28: il modello resta, il ritiro del conto in
[brief-db-ritiro-conto-bancario](../work-done/2026/brief-db-ritiro-conto-bancario.md)), D-T8a-6 a T12.
**Da committare:** niente. Il giro BE di T3 (§33.7 punto 12, 2026-12-01: policy, ripieghi, la copia BE della whitelist ritirata, la lettura tipata dei campi del cliente, `api_clienti.md`, la richiesta R-DB-T3-2) è committato su `dev/backend-tid`, PR da aprire; il riallineamento di questa testata, del §0, del §32 e del §33 alla chiusura di T3, e lo spostamento di T10 (§34) nel suo brief sono nei commit del 2026-12-01 su `main`. Il
giro T3, con S1 in `sviluppo-gestione-clienti-v2` §6 e la nota di S17/S35 in `brief-db-catena-istanze-pdp` §5, è in
`c252dffb4` (PR #315). Il giro BE/FE di §31.9, con le correzioni della verifica (§31.9.3), è in
`9b268af15` (PR #312). Lo spostamento dei
giri chiusi in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) e il
§32 sono in `858599a32`. Il giro T13, il loop dei grant `runAlways` e la correzione dei due pgTAP dello storico sono nel
commit «DB: anagrafiche giro T13, la nascita di vettori e PSP» (`8fc6ec610`), mergiato con la PR #309. Il giro BE/FE di §30 è in `f698949ec`. Il giro di Q-BE-4 è
nel commit «DB: anagrafiche, il requisito degli indirizzi della natura (Q-BE-4)» (2026-11-29), il §5.6.6 degli accessi
(Q-BE-3) in `aa2064bb2`.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Il dettaglio sta nella sezione indicata.

Le voci dei giri chiusi, una per una, sono nel piano com'era al 2026-11-30, in testa a [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md).

* **Fase 1 — Il censimento in sola lettura** (§3-§9)
  * [x] La forma delle 195 pagine, il contenuto falso e stantio per area, gli oggetti senza pagina, le guide, le
    segnalazioni di codice, i metadati (2026-11-22)
* **Fase 2 — Le decisioni Q1-Q8** (§10)
  * [x] Q1-Q8 decise da Tid; Q7 riaperta e decisa di nuovo, strada (b), estesa a `config.stradario` (2026-11-22)
  * [x] R-BE1 … R-BE5, le risposte del team BE/FE (§9.1, 2026-11-22)
* **Fase 3 — Il giro 0, la documentazione, un'area per sessione** (§12-§16, in archivio)
  * [x] Le cinque aree C, A, B, D, E scritte e committate, doc auto-generata rigenerata (2026-11-22)
* **Fase 4 — Il passo A: il brief riallineato e il vaglio preparato** (2026-11-23)
  * [x] Testata, piano, §2, §9 riallineati; S31 riletta; i metadati raccolti in §8.1; il vaglio per temi (§17);
    committato (`a35a6636dc`)
* **Fase 5 — Il giro 1: Q7, lo storico continuo di indirizzi, civici e stradario** (§18, in archivio)
  * [x] Scritto, provato, applicato, doc rigenerata, committato (2026-11-23, `a35a6636dc`)
* **Fase 6 — Il vaglio per temi** (Tid, §17)
  * [x] Per ogni tema: qui, nel brief vicino o in un brief nuovo; l'ordine dei giri (Tid, 2026-11-23, §17.1)
  * [x] S4: la chiave è la coppia CF e P.IVA. S53: tema proprio (T12). S64 e S67 vanno nel brief degli accessi (T9)
    (Tid, 2026-11-23)
  * [x] Il brief nuovo di T9: [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md), aperto il 2026-11-25
  * [x] S1 scritta in `sviluppo-gestione-clienti-v2` §6 (2026-11-30, col giro T3)
  * [ ] Il brief nuovo di T6
* **Fase 7 — Le ricadute sul backend** (team BE/FE)
  * [x] R-BE6: le due scritture del portale su credenziale e veste (§16.3). La veste è chiusa (accessi 3c); la
    credenziale, con Q-BE-3, è passata a [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6.6
    (Tid, 2026-11-29)
  * [x] `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md`, riga 90: nomina
    `trgfn_emittenti_fiscali_guard_attivo`, che non esiste (§15.2)
  * [x] `docs/it/backend/core/manual/api_tracciamento.md`: la data va dopo lo Scopo, o l'indice la prende come
    descrizione (§12.4). Entrambe già a posto (team BE/FE, 2026-11-27, §26.1)
* **Fase 8 — I giri di codice dei temi che restano qui** (uno per tema, nell'ordine deciso in fase 6)
  * [x] Giro 2: T2, i permessi delle viste: niente da cambiare dentro `anagrafiche`; la postura delle viste passata a
    `brief-db-porte-aperte-dalla-sola-guc` (2026-11-23, §19, in archivio)
  * [x] Giro 3: T5, il soggetto: natura, identificativo, ruoli; col 3-bis, il tipo di contatto proposto. Applicato,
    committato, passaggio al BE fatto (2026-11-24/26, §20, in archivio)
  * [x] Giro 4: T7a, gli indirizzi. Applicato, passaggio al BE fatto (2026-11-24/26, §21, in archivio)
  * [x] Giro 5: T7b, i contatti e il catasto. Applicato, committato, passaggio al BE fatto (2026-11-25/26, §22, in
    archivio; il debito residuo in §32)
  * [x] Giro 5-bis: il titolo IVA che chiede la partita IVA, ⚠️ ritirato da Tid (2026-11-26, §23, in archivio)
  * [x] Giro 6: T4, l'azienda del billing account, col rosso del rubinetto chiuso dal `-42`. Applicato, committato,
    passaggio al BE fatto (2026-11-26/27, §24, in archivio)
  * [x] T8 in tre giri, T8c (i ruoli d'impresa), T8b (l'emittente), T8a (i conti bancari): decisi, applicati,
    committati, passaggi al BE fatti; il reseller portato in [brief-db-reseller](brief-db-reseller.md)
    (2026-11-26/27, §25, in archivio)
  * [x] Il ritorno del team BE/FE del 2026-11-27: esiti, decisioni D-BE-1 … -4, domande Q-BE-1 … -5 (§26, in archivio)
  * [ ] Poi un giro per tema nell'ordine di §17.1: T12, T3, T10, T11 (T12 e T3 fatti; T10 spostato nel suo brief il
    2026-12-01; resta T11)
  * [x] T12: analisi sul catalogo, decisioni esistenti, guide verificate; la guida degli emittenti riallineata su S53 (2026-11-29, §27)
  * [x] T12: le decisioni D-T12-0 … -6 e D-U-14, tutte come proposte (Tid, 2026-11-29, §27.4)
  * [x] T12: il piano a spunta del giro (2026-11-29, §27.6)
  * [x] T12: via di Tid; range `20261128-11 … -26` occupato coi segnaposto, più `-27` (2026-11-29)
  * [x] T12: pgTAP rosso, diciassette changeSet, CSV, pgTAP adeguati, guide e pagine, provati sullo scratch (2026-11-29, §27.6.1-§27.6.3)
  * [x] T12: apply su scratch e dbdev, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-11-29)
  * [x] T12: baseline B-7: il giro non tocca nessuna riga, confronto di Tid su dbdev (2026-11-29, §27.6 H2)
  * [x] T12: commit (2026-11-29, «DB: anagrafiche giro T12, l'azienda che smette si ritira»)
  * [x] T12: la richiesta al BE (§27.7): fatta, provata e committata (team BE/FE, 2026-11-29, §27.8)
  * [ ] T12: il collaudo a video del ritiro (Tid, §27.8.3)
  * [x] Q-BE-2 e Q-BE-5: decise come proposte, applicate, committate, la richiesta al BE evasa (2026-11-28/29, §26.4,
    in archivio)
  * [x] Q-BE-1 con D-T12-6 e §27.8.4: analisi sul catalogo, guide verificate, proposte D-QBE1-1 … -6 (2026-11-29, §28)
  * [x] Q-BE-1: D-QBE1-1 … -6 decise come proposte, via e range `20261128-34 … -36` (Tid, 2026-11-29)
  * [x] Q-BE-1: pgTAP nuovo, vista, guard del legame, CSV, doc, prova sullo scratch (2026-11-29, §28.5); `-36` tolto
  * [x] Q-BE-1: D-QBE1-7 c, il seed parte prima e il rosso i18n temporaneo è accettato (Tid, 2026-11-29)
  * [x] Q-BE-1: apply su dbdev, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-11-29)
  * [x] Q-BE-1: baseline pgTAP dei modificati e B-7 verdi, nessuna riga da allineare (Tid, 2026-11-29)
  * [x] Q-BE-1: commit (`1bcb50f31`, 2026-11-29)
  * [x] Q-BE-1: la richiesta al BE (§28.6): fatta e provata (team BE/FE, 2026-11-29, §30); committata (`f698949ec`)
  * [x] Q-BE-3: spostata, con R-BE6, a [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6.6
    (Tid, 2026-11-29): la credenziale del cliente si progetta una volta, col giro dell'iscrizione
  * [x] Q-BE-4: analisi sul catalogo, guide, proposte D-QBE4-1 … -3 (2026-11-29, §29)
  * [x] Q-BE-4: D-QBE4-1 … -3 come proposte, via e range `20261128-36 … -38` (Tid, 2026-11-29)
  * [x] Q-BE-4: tre changeSet, pgTAP nuovo e uno adeguato, doc, prova sullo scratch (2026-11-29, §29.4)
  * [x] Q-BE-4: apply su dbdev e scratch, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-11-29)
  * [x] Q-BE-4: commit e push (2026-11-29)
  * [ ] Q-BE-4: baseline B-7 (atteso niente; Tid)
  * [x] Q-BE-4: la richiesta al BE (§29.5): fatta e provata (team BE/FE, 2026-11-29, §30); committata (`f698949ec`)
  * [ ] Il collaudo a video del giro BE/FE di §30 (Tid, §30.3)
  * [x] T13, la gestione dei vettori e dei PSP: analisi e decisioni D-T13-0 … -2 (Tid, 2026-11-29, §31)
  * [x] T13: l'analisi della sessione DB sul catalogo, guide verificate, proposte D-T13-3 … -11 (2026-11-29, §31.5)
  * [x] T13: le decisioni D-T13-3 … -11, tutte come proposte (Tid, 2026-11-29, §31.5.2)
  * [x] T13: via di Tid (2026-11-29). D-T13-10 coi nomi proposti, `anagrafiche/vettore` e `pagamenti/psp` (il BE li
    adotta); D-T13-9 strada **c**, il seed parte prima e il rosso di `check_i18n_keys` è accettato finché le chiavi
    arrivano, come D-QBE1-7
  * [x] T13: range `20261128-52 … -60` (da `scripts/prossimo_changeset.py`), occupato coi segnaposto (2026-11-29)
  * [x] T13: il giro di §31.5.3: pgTAP nuovo, otto changeSet `20261128-52 … -59`, sei CSV, pgTAP adeguato, pagine
    `manual/` e guide, provati sullo scratch (2026-11-29, §31.6); `-60` tolto
  * [x] T13: apply su dbdev, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-11-29)
  * [x] T13: il loop dei grant `20260205-41` torna `runAlways` (Tid, strada 2; scritto il 2026-11-29, §31.8)
  * [x] T13: la prova del -41 con `scripts/ci-local.sh --ci-apply` e l'update di dbdev: riparte, le due viste a `r`
    (Tid, 2026-11-30, §31.8)
  * [x] T13: baseline B-7 (Tid, 2026-11-30)
  * [x] T13: commit (2026-11-30, «DB: anagrafiche giro T13, la nascita di vettori e PSP»)
  * [x] T13: la richiesta al BE (§31.7) e le due gestioni (§31.4) sul BB delle specializzazioni, D-BE-T13-1 (a) (team
    BE/FE, 2026-11-30, §31.9)
  * [x] T13: commit del giro BE/FE (`9b268af15`, PR #312, 2026-11-30)
  * [ ] T13: il collaudo a video del giro BE/FE (Tid, §31.9.2)
  * [x] T3: via all'analisi (Tid, 2026-11-30)
  * [x] T3: analisi sul catalogo, esito di ogni segnalazione, cosa esiste già, guide verificate, proposte D-T3-1 … -11
    (2026-11-30, §33); S17 e S35 (parent) riportate in `brief-db-catena-istanze-pdp`
  * [x] T3: D-T3-1 decisa (a), il legame PDP-cliente resta sul periodo del cliente (2026-11-30)
  * [x] T3: D-T3-4 decisa (a), l'occupazione del PDP non si memorizza: `ATT`/`DISP` escono dagli stati (2026-11-30)
  * [x] T3: D-T3-2, -5 … -8, -10, -11 come proposte; D-T3-3 `DISM` resta; D-T3-9 chiusura inclusiva (2026-11-30)
  * [x] T3: D-T3-3-bis, nessun cliente né istanza su un PDP `DTEC`/`DISM` (2026-11-30)
  * [x] T3: il censimento BE/FE, letto dalla sessione DB su richiesta di Tid (§33.6.1, 2026-11-30): nessun lettore rompe, il DB va per primo
  * [x] T3: il piano a spunta del giro (§33.7)
  * [x] T3: D-T3-4-bis (a), lo stato neutro `ESE`, e il via di Tid (2026-11-30)
  * [x] T3: il giro scritto e provato sullo scratch (§33.8, 2026-11-30)
  * [x] T3: apply, pgTAP verdi, baseline, doc auto-generata rigenerata (Tid, 2026-12-01, §33.8, §33.9)
  * [x] T3: `/verifica-db` e commit (`c252dffb4`, PR #315 mergiata, 2026-12-01); i residui nuovi nel §32
  * [x] T3: la richiesta al BE (§33.8 «Al team BE/FE»): policy e ripieghi dei cinque codici nuovi (2026-12-01)
  * [x] T3: la copia BE della whitelist di `fn_update_cliente` (§33.6.1, riga 1): ritirata, scelta (a) di Tid (2026-12-01)
  * [ ] T3: R-BE-T3-1, il commento di `fn_update_cliente` (sessione DB, col prossimo changeSet sulla funzione)
  * [ ] T3: R-DB-T3-2, `clienti.garanzia_tipo` in una tabella di codici (sessione DB, scelta 2 di Tid, 2026-12-01)
  * [x] T10: via all'analisi (Tid, 2026-12-01)
  * [x] T10: analisi sul catalogo, esito di ogni parte di S44, cosa esiste già, storia delle decisioni (P4, decisione C,
    lista sfondati), guide verificate, proposte D-T10-1 … -8 (2026-12-01, §34)
  * [x] T10: D-T10-1 … -8 e -3-bis decise da Tid, tutte come proposte; D-T10-4 strada (a) (2026-12-01, §34.4)
  * [x] T10: spostato in [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md)
    (Tid, 2026-12-01, §34); il resto del suo piano sta lì
* **Fase 9 — Il giro dei metadati** (§8)
  * [ ] I COMMENT, i commenti nei corpi e le note di seed che i giri di codice non hanno già riscritto
* **Fase 10 — L'archiviazione** (§11)
  * [ ] I criteri di §11; il brief in `work-done/`, il debito spostato nei brief dei temi

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-22. **A chi:** Tid e team DB.
> **Origine:** revisione della documentazione dello schema `anagrafiche` chiesta da Tid: cercare le parti stantie e
> quelle che non descrivono lo sviluppo di oggi. Metodo dei brief di revisione di `catalogo`, `dbops`, `documenti`,
> `maintenance` e `ui` ([brief-db-revisione-ui](../work-done/2026/brief-db-revisione-ui.md)).
> **Brief vicini verificati:**
> [brief-db-catena-istanze-pdp](../work-done/2026/brief-db-catena-istanze-pdp.md) ha già i rami irraggiungibili di
> `trgfn_clienti_set_parent_istanza` (suo §2.1) e cinque decisioni aperte: qui quel trigger si documenta com'è e la
> segnalazione rimanda lì. [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md) tiene subentro e disdetta
> come sviluppo da fare: la segnalazione S1 (§7) tocca le stesse due funzioni e va letta insieme.
> [analisi-critiche-modello-clienti-utilities-catasto-v2](analisi-critiche-modello-clienti-utilities-catasto-v2.md)
> parla dell'orchestratore Django del cliente, che la guida `generazione-cliente` dà ancora per «previsto» (§6).
> [piano-be-fe-accessi-credenziale-e-vesti](../work-done/2026/piano-be-fe-accessi-credenziale-e-vesti.md) e
> [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md) sono lavoro BE/FE sugli accessi: non
> toccano le pagine `manual/`. Nel [registro dei residui](registro-residui-aperti.md) tre voci hanno per oggetto
> tabelle di `anagrafiche` (i residui di `brief-db-dati-fiscali-e-societari-del-soggetto`, «La coerenza tra codice
> fiscale e sesso», «Le FK verso `django.auth_user`»): nessuna riguarda la documentazione, e nessuna segnalazione di
> §7 le ripete. Nessun brief aperto ha per tema la documentazione di `anagrafiche`.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dalla doc auto-generata (`docs/it/dbzero/anagrafiche/…`),
rigenerata il 2026-11-22 (`469b4c80e5`). Lo stesso giorno il catalogo di dbdev e le schede coincidono per elenco di
oggetti: 35 tabelle, 19 viste, 195 funzioni. Prima di scrivere una pagina si riverifica: un changeSet successivo
sull'oggetto rende stantia la scheda.

## 1. Il perimetro

Lo schema `anagrafiche` ha 35 tabelle, 19 viste e 195 funzioni (di cui un centinaio di trigger function). La
documentazione scritta a mano che lo descrive è:

* **195 pagine** in `docs/it/dbzero/anagrafiche/manual/` (circa 21.000 righe);
* **cinque guide** che hanno lo schema per oggetto: `soggetti-e-ruoli-anagrafici`, `gestione-dei-contatti`,
  `gestione-conti-bancari`, `generazione-cliente`, `risorse-umane-e-accessi`; e tre che lo toccano in alcune sezioni:
  `gestione-degli-indirizzi`, `gestione-delle-istanze-utility`, `architettura-multi-face-auth`.

Il censimento è diviso in cinque aree, che sono anche le unità di lavoro del giro 0:

| Area | Contenuto | Oggetti | Pagine | Senza pagina |
| --- | --- | --- | --- | --- |
| **A** | Soggetti, natura, dati societari, titoli IVA | 52 | 31 | 21 |
| **B** | Indirizzi, contatti, catasto | 66 | 38 | 28 |
| **C** | Clienti, billing account, istanze, PDP, categorie clienti, legame emittente-BA | 63 | 57 | 6 |
| **D** | Ruoli d'impresa (emittenti, fornitori, gestori, vettori, reseller, PSP) e banche | 47 | 46 | 1 |
| **E** | Accessi: identità digitali, risorse umane, sincronizzazione con `django.auth_user` | 23 | 23 | 0 |

Ogni fatto si regge sul **modello**: che cosa ammettono colonne, vincoli, trigger e corpi, letti dalle schede e dal
catalogo. Nessun conteggio di righe entra come motivo. I numeri di questo brief contano **pagine e oggetti**, non
dati, e valgono al 2026-11-22.

**Come è fatto il censimento.** Due passate. La prima è meccanica: su ogni pagina i sei controlli di
`standard-guide.md` §«Verifica di una pagina `manual/`», più il confronto di ogni nome citato (oggetti, colonne,
trigger, vincoli, indici, codici errore, file pgTAP, link) col catalogo di dbdev. La seconda è di contenuto: cinque
agenti, uno per area, hanno letto ogni pagina per intero contro la scheda auto-generata e il catalogo. I fatti
portati come gravi sono riverificati sul catalogo dalla sessione che coordina (marcati ✔︎ in §7).

## 2. Il piano: i giri

Deciso con Q5 e Q6 (Tid, 2026-11-22); i giri dopo il giro 0 sono nel §0, fasi 5-9. Il giro 0 qui è sei volte quello di `ui` (195 pagine contro 32): si fa
**un'area per sessione**. L'ordine è per distanza dal codice: prima le aree dove la pagina racconta un modello che
non c'è più.

| Giro | Contenuto | Perché in quest'ordine |
| --- | --- | --- |
| 0a | **Area C**, clienti e billing account: 57 pagine (11 da riscrivere), 6 oggetti senza pagina, guida `generazione-cliente`, le sezioni di `gestione-delle-istanze-utility` | Le quattro pagine di tabella raccontano «1 istanza ⇄ 1 cliente», che non è più il modello; sette pagine di trigger descrivono un corpo sostituito |
| 0b | **Area A**, soggetti: 31 pagine (5 da riscrivere), 21 oggetti senza pagina, guida `soggetti-e-ruoli-anagrafici` | La famiglia «cambio di natura» non ha nessuna pagina; `soggetti` e `dati_societari` si contraddicono al loro interno |
| 0c | **Area B**, indirizzi, contatti, catasto: 38 pagine (9 da riscrivere), 28 oggetti senza pagina, guida `gestione-dei-contatti`, le sezioni di `gestione-degli-indirizzi` | È l'area con più oggetti senza pagina; la parte indirizzi è la più recente e regge |
| 0d | **Area D**, ruoli d'impresa e banche: 46 pagine (9 da riscrivere), 1 oggetto senza pagina, 1 pagina da ritirare, guida `gestione-conti-bancari` | Sette guard di ruolo con lo stesso corpo e sette pagine che dicono cose diverse |
| 0e | **Area E**, accessi: 23 pagine (4 da riscrivere), guida `risorse-umane-e-accessi`, le sezioni di `architettura-multi-face-auth` | L'area più piccola; la guida è il pezzo grosso |
| 1 … | I giri di codice, un tema per giro, nell'ordine deciso col vaglio (§17.1) | — |
| ultimo | Metadati: i COMMENT (§8) | Si riscrivono una volta sola, dopo i giri di codice |

Ogni giro 0 comprende: le pagine esistenti nella cornice, col contenuto al presente; le pagine nuove; i difetti
trovati scritti nella pagina in una sezione «⚠️ Che cosa oggi non copre», che si toglie quando il giro che li
corregge è applicato; la guida dell'area; le sei verifiche su ogni pagina; poi la rigenerazione della doc
auto-generata (Tid). Il giro 0 **non scrive changeSet**: un COMMENT falso si annota in §8 e si corregge nel giro dei
metadati.

## 3. La forma: nessuna pagina è allo standard

> ⚠️ **Censimento di partenza (2026-11-22), superato dal giro 0.** Le pagine sono portate nella cornice nei giri
> 0a-0e (§12-§16); i numeri qui sono la fotografia di quel giorno, e non si aggiornano.

Censimento meccanico del 2026-11-22 sulle 195 pagine. Nessuna passa tutti e sei i controlli dello standard.

| Controllo | Pagine che non lo passano |
| --- | --- |
| Titolo nella forma della cornice (`## 📘 Documentazione Concettuale – <Tipo> …`) | 129 |
| Un titolo `#` in testa (formato vecchio) | 8 |
| Più di un `##`, o nessuno | 16 |
| `### 🎯 Scopo Principale` assente o ripetuto | 27 |
| Primo paragrafo dello Scopo che comincia con un marcatore (`(latest review …)`, `(rev …)`) | 156 |
| Etichette del «Vedi anche» fuori dalla citazione | 104 |
| Firma `signature-core.md` assente | 61 |
| Blocchi di codice (119 `sql`, 13 senza linguaggio, 1 `python`, in 71 pagine) | 71 |
| Riga «Ultimo aggiornamento» assente | 172 |
| Marcatori di revisione, nomi di brief, id di changeSet nel corpo | 178 |
| Link alla pagina `manual/` invece che alla scheda (182 link) | 77 |
| Link a un file che non esiste | 11 |

Le 23 pagine con la data sono tutte di novembre 2026, e sono le più vicine al codice; nessuna è nell'area C né
nell'area E. Per area:

| Area | Pagine | Con la data | Con blocchi di codice | Senza firma |
| --- | --- | --- | --- | --- |
| A | 31 | 6 | 10 | 5 |
| B | 38 | 14 | 19 | 13 |
| C | 57 | 0 | 22 | 30 |
| D | 46 | 3 | 16 | 8 |
| E | 23 | 0 | 4 | 5 |

**L'indice dello schema porta i marcatori come descrizioni.** `anagrafiche/index.md` è generato dal primo paragrafo
dello Scopo: oggi `billing_account` è descritto come «(latest review 20-04-2026 — aggiunta colonna
`canale_origine`)», `categorie_clienti` come «(latest review 14-04-26)», `fornitori` come «(rev 2026-11-21)». Si
corregge da solo quando le pagine sono nella cornice e la doc è rigenerata.

**Riferimenti a nomi che non esistono** (catalogo di dbdev, 2026-11-22). Sono la prova più secca che una pagina è
ferma a un modello precedente:

| Pagina | Cita | Oggi |
| --- | --- | --- |
| `fn_crea_soggetto_pg` | `fn_crea_cliente_pg`, `fn_crea_emittente`, `fn_crea_fornitore_pg` | Non esistono: `fn_crea_cliente`, `fn_crea_emittente_fiscale`, `fn_crea_fornitore` |
| `fn_crea_auth_user`, `fn_get_or_create_indirizzo_dettaglio` | `fn_crea_admin`, `fn_crea_operatore` | Esiste solo `fn_crea_operatore_v2` |
| `fn_crea_operatore_v2`, `fn_crea_risorsa_umana_v2`, `identita_digitali`, `risorse_umane` | `config.ruolo_sistema`, `anagrafiche.risorse_umane_auth_user`, `fn_crea_risorsa_umana` | Il tipo è `config.ruolo_applicativo`; la tabella ponte e la funzione non esistono |
| `soggetti_titoli_iva`, `soggetti_titoli_iva_ambiti` | `anagrafiche.clienti.iva_id` | La colonna non esiste |
| `fn_consuma_plafond_titolo_iva_righe` | `fn_consuma_plafond_titolo_iva` | Ritirata: resta la forma `_righe` |
| `trgfn_soggetti_normalize` | `fn_get_default_by_param` | Non esiste |
| `soggetti` | `trg_soggetti_valida_cf_piva_ins_upd` | `trg_soggetti_valida_cf_piva_dispatch_ins_upd` |
| `fn_get_evento_stato_corrente_cliente` | `vw_clienti_con_stato_corrente` | Non esiste |
| `trgfn_pdp_a10_guard` | `trgfn_pdp_protect_cols`, `trg_pdp_protect_cols_upd` | Nomi di prima |
| `trgfn_billing_account_guard_soggetto_coerenza_istanza` | Trigger in fascia `a10` | La fascia è `a20` |
| `trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo`, `vw_indirizzi_resolved_ruolo`, `vw_indirizzi_resolved_soggetto` | `fn_get_indirizzo_preferito`, `fn_get_indirizzo_resolved` | I resolver sono in `script`: `fn_get_indirizzo`, `fn_get_indirizzi_by_ruolo`, `fn_get_indirizzi_by_soggetto` |
| `bank_branches` | `trgfn_bank_check_ruolo_bank_branches` e il suo trigger | `…guard…` |
| `clienti`, `contatti`, `gestori`, `gestori_utilities`, `istanze_utilities`, `pdp`, `soggetti_conti_bancari`, `catasto_unita_immobiliari`, `categorie_clienti_listini` | Tredici nomi di vincolo e di indice | Vincoli ritirati o con un altro nome (`uq_clienti_istanza_utility` → `uq_clienti_billing_account`, `uq_gest_util` → `uq_gestore_utility`, gli indici col prefisso `ix_anagrafiche_`) |
| Sette pagine dell'area C | Link `/it/guide/gestione-delle-istanze-utility` | Il prefisso `/it` è di troppo |
| `gestori`, `gestori_utilities`, `identita_digitali`, `soggetti` | Sette link `/dbzero/…` senza `tabelle/` o a una scheda che non c'è | — |

Falsi allarmi del controllo, verificati: `anagrafiche.accessi_sistema`, `accessi_altri` e `operatori` nelle pagine
delle due viste degli accessi sono codici di `ui.lista_definizione`, non oggetti; `liquidazione_enum`,
`socio_unico_enum`, `config.canale_origine` e `config.ruolo_applicativo` sono tipi, `vettori_codice_seq` è una
sequenza, `uq_catunitaindir` esiste.

**Una pagina senza oggetto, una senza posto.** `trgfn_emittenti_fiscali_guard_attivo` descrive una funzione che
non esiste più: la regola la regge il trigger generato dall'automazione ATTIVO su `emittenti_fiscali` (Q4).
`catasto-architettura` non corrisponde a nessun oggetto: è il racconto di un flusso fra tabelle e trigger di due
schemi (Q3).

## 4. Il contenuto: che cosa è falso o stantio, per area

> ⚠️ **Censimento di partenza, superato dal giro 0** (2026-11-23). Le pagine qui giudicate sono riscritte nei giri
> 0a-0e (§12-§16), che hanno anche corretto questo censimento dove sbagliava (i §12.2, 13.2, 14.2, 15.2, 16.2). Resta
> come fonte delle segnalazioni di codice; non descrive più le pagine.

Forma compatta: una riga per pagina, col giudizio e ciò che non è vero. I giudizi: **riscrivere** (la pagina
racconta un modello superato), **ritocco** (pochi punti), **regge** (contenuto vero, resta la forma). Dove non è
detto altro, la fonte è la scheda auto-generata dello stesso oggetto. La cronaca («latest review», «da oggi»,
«prima era…») c'è in quasi tutte le pagine e non è ripetuta riga per riga.

### 4.1 Area C — clienti, billing account, istanze, PDP

Il modello di prima, che più pagine ripetono: «un'istanza ha al massimo un cliente». Oggi un cliente è di un billing
account (`uq_clienti_billing_account`), un'istanza ha un BA per utility, e l'unicità sul PDP la dà l'esclusione per
periodo `ex_clienti_no_overlap_stesso_pdp`. Il secondo fatto ripetuto: la «storia» che blocca il cambio di emittente
di un BA è descritta come «fatture o commesse», ed è «un documento numerato di qualunque famiglia».

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `clienti` | riscrivere | «PA, split payment» e `iva_id` (colonne che non esistono); l'ER senza `billing_account` e `pdp`. Tace il lock della fornitura, il guard stato/date, la chiave unica differita, l'esclusione sul PDP, le tre policy RLS, i verbi (`fn_crea_cliente`, `fn_update_cliente`, disdetta e subentro in `script`) |
| `billing_account` | riscrivere | FK con `ON DELETE SET NULL` / `RESTRICT` (hanno solo `ON UPDATE CASCADE`); «il super admin non crea BA» (crea, con l'azienda di lavoro in sessione); il CF «del codice» (si confronta il CF del soggetto dell'istanza); 7 trigger su 17; la policy `ef_whitelist` taciuta; «Strategia di rollout» e passi sul backend |
| `istanze_utilities` | riscrivere | §7.1 e §7.6 «al massimo un cliente» con un UNIQUE che non esiste, in contraddizione col §7.3; FK con azioni inventate; «parent non sé stessa» (niente lo vieta); 4 trigger su 14; tace `chk_iu_pdp_not_fittizia` e la colonna del catasto |
| `trgfn_clienti_set_periodo` | riscrivere | Dice di sollevare `E_DATA_CHIUSURA` / `E_DATA_APERTURA`: il corpo non solleva nulla (i controlli sono in `trgfn_clienti_guard_stato_date`); «chiusura inclusiva» accanto a `[attivazione, chiusura)` (S1) |
| `trgfn_clienti_sync_stato_pdp` | riscrivere | «AT→ATTIVO, CH→DISPONIBILE, non verifica altri clienti»: segue l'occupazione per periodo (`fn_check_pdp_occupato`) e ricalcola anche il PDP lasciato; colonne dell'`UPDATE OF` e valore di ritorno sbagliati |
| `trgfn_clienti_sync_utility_from_ba` | riscrivere | Tre codici errore che non solleva più; oggi delega a `script.fn_cliente_dal_billing_account` e copia anche il ruolo |
| `trgfn_clienti_set_parent_istanza` | riscrivere | «I clienti senza PDP non partecipano» (le istanze fittizie hanno la loro catena); «strettamente minore» (è `<=`); «schema suggerito» del trigger (esiste, con altri eventi e una `WHEN`) |
| `trgfn_clienti_guard_ruolo_cliente` | riscrivere | Ruolo `'GE'` (il corpo passa `'CL'`); «verificata o creata» (verifica soltanto) |
| `trgfn_billing_account_guard_normalize` | riscrivere | Il controllo delle date (tolto: è di `script.trgfn_guard_date_validita`); «normalizza il codice» (non lo tocca); nessuno dei sei codici che solleva |
| `trgfn_billing_account_guard_soggetto_coerenza_istanza` | riscrivere | L'esempio 3 non è raggiungibile (parla prima il lock, `E_BA_ISTANZA_IMMUTABILE`); tace il controllo sul tipo di ruolo `CL`; metà pagina è cronaca di deploy |
| `fn_guard_ba_cambio_emittente` | riscrivere | «Storia: fatture e commesse. Ordini e DDT no» |
| `pdp` | ritocco | `extra_info` (è `meta`); lo stato «per eventi commerciali»; tace `attivo`, i due guard di immutabilità, `clienti.pdp_id`. «Cliente corrente: `cliente_id`» (S14) |
| `vw_pdp` | ritocco | «Non è `security_invoker`, nessuna tabella ha RLS»: false tutte e due; «letta dentro il livello DB»: nessuna vista né funzione la nomina |
| `emittenti_fiscali_billing_account`, `fn_guard_albero_ba_emittente`, `fn_guard_albero_ba_gestore_globale`, `trgfn_efba_guard_albero_emittente`, `trgfn_billing_account_link_ef` | ritocco | La definizione di storia di prima; «il super admin è bloccato»; in `efba_guard_albero` «sono TRE movimenti» (il trigger presidia anche la creazione) |
| `categorie_clienti_listini` | ritocco | «Nessun trigger di tabella» (ne ha tre); tace la RLS |
| `categorie_clienti` | ritocco | Tace `codice_interno`; «Seed iniziale» con le righe ricopiate |
| `fn_crea_cliente`, `fn_crea_billing_account` | ritocco | Mancano il parametro dell'emittente e tre codici errore |
| `fn_update_cliente` | ritocco | «PA» fra i campi modificabili (non è nella lista) |
| `fn_get_evento_stato_corrente_cliente` | ritocco | «Il guard di consistenza va messo su `clienti`» (esiste); codice del backend in una pagina DB |
| `trgfn_clienti_sync_pdp` | ritocco | «Caso 2, cambio istanza» (l'istanza è bloccata); «Caso 3» irraggiungibile |
| `vw_clienti_codice_ba`, `vw_clienti_lista` | ritocco | «Due clienti possono condividere un BA»; «le tabelle non hanno RLS»; granularità «soggetto × utility» (è per BA) |
| `istanze_dati_precontrattuali` | ritocco | FK a `tipi_utenze` (non c'è); «valuta una unique» e «immutabilità consigliata» (esistono tutte e due) |
| `vw_istanze_dati_precontrattuali_dettaglio`, `vw_istanze_utilities_dettaglio` | ritocco | La utility esposta è quella **del PDP**, non della riga né dell'istanza (S16) |
| `trgfn_pdp_a10_guard`, `trgfn_pdp_set_default_stato` | ritocco | «`NULL → valore` consentito» (le colonne sono NOT NULL); la seconda pagina è troncata a metà frase |
| `trgfn_istanze_utilities_gen_codice`, `trgfn_billing_account_gen_codice` | ritocco | `CODICE_NON_MODIFICABILE` (è `E_CODICE_NON_MODIFICABILE`); il lock copre più colonne di quelle dette |
| `trgfn_istanze_utilities_normalize` | ritocco | «Tutti i record hanno un codice generato»: la funzione non fa niente (S15) |
| `fn_lookup_utilities_per_ba`, `fn_guard_istanza_ba_emittente`, `fn_check_ba_coppia_emittente_omogenea`, `fn_ba_ha_storia_emittente`, `fn_get_storia_emittente_ba`, `fn_guard_ba_gestore_globale_storia` | ritocco | L'azienda di un BA si risolve su tre livelli, non due; i parametri di sistema quando manca l'override; per l'ultima vedi S2 |

Reggono: `fn_clienti_stessa_chiave`, `fn_guard_cliente_chiave_unica`, `trgfn_clienti_guard_stato_date`,
`trgfn_categorie_clienti_listini_guard_listino`, `trgfn_guard_istanza_del_ruolo`, `fn_istanza_di_altro_soggetto`,
`trgfn_istanze_utilities_require_utility_dichiarata`, `trgfn_istanze_dati_precontrattuali_protect_update`,
`fn_guard_istanza_ba_gestore_globale`, `fn_guard_istanza_ha_ba`, `trgfn_billing_account_guard_admin_globale`,
`trgfn_billing_account_guard_albero_emittente`, `trgfn_billing_account_guard_istanza_emittente`,
`trgfn_billing_account_require_istanza_ha_ba`, `trgfn_efba_guard_istanza_emittente`,
`trgfn_efba_guard_storia_emittente`.

### 4.2 Area A — soggetti, natura, dati societari, titoli IVA

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `soggetti` | riscrivere | In coda il modello di prima: `tipo_soggetto` F/G/X (colonna rimossa, lo dice il punto 1 della stessa pagina), natura NOT NULL (è nullable, e più guard trattano il caso), «almeno uno fra CF e P.IVA» (decide la natura), `ON DELETE RESTRICT` su quattro FK. Tace il cambio di natura, il blocco del codice, i guard differiti. Restano buone le sezioni su regime PA, sesso, identificativo fiscale |
| `dati_societari` | riscrivere | «Cambiare natura: una società che diventa ente» (rifiutato per primo da `E_CAMBIO_NATURA_ALTRA_MACRO_TIPOLOGIA`); forma giuridica «testo»; capitale e REA «obbligatori» (decide la forma); unicità di SDI e PEC (non sono unici, e la pagina lo dice più su); la sezione «Integrazione 2025-12-03» con nature che non esistono; la frase finale «Se vuoi, posso aggiornare anche la doc…». Tace i verbi di scrittura e di eliminazione e il guard del canale |
| `soggetti_ruoli` | riscrivere | «I trigger di audit mantengono un log» (c'è solo l'ultimo autore: la tabella non ha storico); FK con azioni inventate. Tace il guard della natura ammessa e il blocco di `soggetto_id` |
| `trgfn_soggetti_normalize` | riscrivere | «Pulisce e normalizza i campi»: il corpo imposta solo lo stato proposto |
| `fn_crea_soggetto_pg` | ritocco, largo | Tabella dei parametri da rifare: SDI e PEC «unique», default `SU` / `LN` (sono NULL: decidono i parametri), natura `DI` ammessa (è rifiutata), `E_GENERICO` (è `E_CODICE`), `ragione_sociale_completa` «calcolata dal trigger» (è una colonna generata) |
| `fn_crea_soggetto_pf` | ritocco | Come sopra per la colonna generata; mancano due esiti dello stato; il contatto lo scrive `fn_crea_contatto` |
| `soggetti_titoli_iva_ambiti`, `soggetti_titoli_iva_movimenti` | ritocco | «Il titolo si spegne con `attivo`»: con righe di ambito o movimenti la disattivazione è rifiutata, si chiude `valido_al`. Tacciono la RLS |
| `soggetti_titoli_iva` | ritocco | «Un consumatore solo» (i lettori sono cinque); la sezione «Stato (aggiornato 2026-09-02)»; due rifiuti del cambio di natura mancanti |
| `trgfn_dati_societari_guard_tipo_soggetto` | ritocco | Nome del trigger; «gestisce REQUIRED» (è del guard differito su `soggetti`); un codice errore mancante |
| `trgfn_soggetti_titoli_iva_guard_coerenza` | ritocco | «Il nome sceglie l'ordine» rispetto a guard che sono `AFTER` differiti: l'ordine alfabetico non li riguarda |
| `trgfn_soggetti_valida_cf_piva_dispatch` | ritocco | Nome del trigger; «controlli locali e internazionali» (c'è solo il ramo `IT`) |
| `trgfn_soggetti_gen_codice`, `trgfn_soggetti_guard_cf_piva_obbligatori`, `trgfn_soggetti_ruoli_guard_natura_ammessa`, `trgfn_soggetti_guard_dati_societari_required`, `vw_dati_societari`, `fn_scrivi_dati_societari_alla_nascita`, `fn_annulla_movimento_titolo_iva` | ritocco | Il codice del lock; fotografie del seed; `CURRENT_DATE` dove il corpo usa il giorno operativo; «per modificare, operare sulle tabelle base» (l'app ha solo SELECT: si scrive col verbo) |

Reggono: `fn_id_fiscale_bloccato`, `trgfn_soggetti_guard_id_fiscale_immutabile`,
`trgfn_dati_societari_guard_forma_giuridica`, `vw_soggetti_ruoli_dettaglio`, `fn_ruolo_di_altro_soggetto`,
`fn_check_titolo_iva_ambito`, `fn_consuma_plafond_titolo_iva_righe`, i due guard degli ambiti,
`trgfn_soggetti_titoli_iva_movimenti_accumulatore`, `trgfn_stiva_movimenti_guard_annullo`,
`vw_stiva_movimenti_dettaglio`.

### 4.3 Area B — indirizzi, contatti, catasto

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `catasto_unita_immobiliari` | riscrivere | Datata 3 novembre 2026, descrive colonne `indirizzo_dettaglio_id` e `istanza_utility_id`, le loro FK e un UNIQUE che non esistono; l'ER ha il verso rovesciato. Il legame vero è `istanze_utilities.catasto_unita_immobiliare_id` più la tabella ponte, e lo dice il COMMENT della tabella |
| `contatti` | riscrivere | «Un default per soggetto» (è per soggetto e contesto); FK del ruolo «ON DELETE CASCADE»; tre indici con nomi di prima. Tace il guard del contesto, il verbo `fn_crea_contatto`, due colonne. Esempi con `INSERT` diretti |
| `trgfn_contatti_set_default_contatto` | riscrivere | `NEW.utility_id` e contesto `'utility'` (sono `istanza_utility_id` e `'istanza'`); «`default_context` sempre valorizzato» (solo sul default) |
| `trgfn_soggetti_guard_soggetto_contatti` | riscrivere | Il filtro sul contesto `'soggetto'` che il corpo non ha; il nome del trigger |
| `trgfn_indirizzi_dettaglio_normalize` | riscrivere | Descrive un corpo con `INTO STRICT` su una vista: oggi delega a `fn_build_indirizzo_normalizzato`; il ramo «civico diverso da 0» è ritirato |
| `fn_search_indirizzi_dettaglio` | riscrivere | «Con lo stradario il pattern è ignorato» (è applicato sempre); data «28-11-2026», nel futuro |
| `vw_indirizzi_dettaglio` | riscrivere | `indirizzo_normalizzato` «generated column» (la scrive il trigger); «join diretto», «in futuro comune e provincia» (ci sono già) |
| `vw_indirizzi_resolved_ruolo`, `vw_indirizzi_resolved_soggetto` | riscrivere | «La vista parte dalla tabella e applica join»: sono proiezioni di `vw_indirizzi_resolved_base`; resolver con nomi che non esistono; indici «consigliati» che esistono |
| `indirizzi`, `indirizzi_dettaglio` | ritocco | «Ogni modifica va nello storico»: su queste due tabelle lo storico nasce spento (S9). In `indirizzi_dettaglio`, `proc_bump_indirizzi_dettaglio` «apre la manutenzione» (è un UPDATE neutro: il flag lo accende solo `dbops.fn_admin_merge_stradario`). Tacciono i lucchetti sul titolare e i guard differiti degli obbligatori |
| `indirizzi_soggetti` | ritocco | «La data corrente» (è il giorno operativo); tace il lucchetto e le madri |
| `catasto-architettura` | ritocco | Vera nell'essenziale; sbagliati gli eventi del trigger che aggancia il parent e due tipi nel diagramma; «il legame è 1:1» (S11) |
| `catasto_unita_immobiliari_indirizzi` | ritocco | «Al subentro la nuova istanza è collegata alla stessa unità»: il catasto si **clona** |
| `trgfn_iu_clone_catasto_from_parent` | ritocco | Promette `CATASTO_SOURCE_NOT_FOUND`: oggi senza sorgente non fa niente |
| `trgfn_indirizzi_soggetti_guard_tipo_indirizzo` | ritocco | Il codice errore (`E_TIPO_INDIRIZZO_TIPO_SOGGETTO_NON_PERMESSO`), il nome e le colonne del trigger |
| `fn_crea_indirizzo_soggetto`, `fn_crea_indirizzo_ruolo` | ritocco | «Dettaglio e libero insieme: vale il dettaglio» (vale il libero); manca il terzo motivo di rifiuto |
| `trgfn_indirizzi_dettaglio_protect_update`, `trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo`, `trgfn_soggetti_ruoli_guard_indirizzi_required`, `trgfn_indirizzi_base_normalize`, `trgfn_iu_sync_catasto_unita_indirizzo`, `fn_get_or_create_indirizzo_dettaglio`, `fn_create_indirizzo`, `fn_crea_indirizzi_ruolo`, `fn_crea_indirizzi_soggetto`, `fn_crea_contatto`, `fn_indirizzo_elemento_dettaglio`, `vw_indirizzi_resolved_all`, `vw_indirizzi_resolved_base` | ritocco | Nomi di trigger, funzioni «(futuro)» che esistono, cronaca del passaggio dal backend, rami non più raggiungibili |

Reggono: `trgfn_contatti_guard_contesto_soggetto`, `trgfn_indirizzi_dettaglio_guard_chiave`,
`trgfn_indirizzi_guard_forma_libera`, `trgfn_indirizzi_sync_geoloc`, `trgfn_soggetti_guard_indirizzi_required`,
`fn_build_indirizzo_normalizzato`, `fn_indirizzo_elemento`.

### 4.4 Area D — ruoli d'impresa e banche

Due fatti di famiglia. I sette guard di ruolo (`trgfn_*_guard_ruolo_*`: banca, emittente, fornitore, gestore, PSP,
reseller, vettore) hanno lo stesso corpo e cambia solo il codice del ruolo: `script.fn_guard_soggetto_ruolo`
**verifica soltanto**, e più pagine dicono «verificata o creata». I tre `*_normalize` di emittenti, reseller e
vettori non fanno niente, e due pagine dicono «la generazione del codice è demandata a `config.sistema_codici`»,
dove ci sono righe solo per fornitori e vettori.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `gestori` | riscrivere | `soggetto_id` e la sua FK (non esistono); azioni delle FK inventate; in coda dà per vivo `uq_gestori_singleton`, che più su dice ritirato; «in fase di definizione», «Sviluppi futuri» |
| `gestori_utilities` | riscrivere | `extra` (è `meta`), `uq_gest_util`, «cancellazione a cascata», guard che la tabella non ha |
| `trgfn_soggetti_conti_bancari_guard`, `trgfn_soggetti_ruoli_conti_bancari_guard` | riscrivere | Documentano il controllo delle date e un payload che il corpo non ha più: oggi fanno solo «conto attivo» |
| `trgfn_bank_guard_ruolo_bank_branches`, `trgfn_gestori_guard_ruolo_gestore` | riscrivere | «Verificata o creata», «registra `user_insert`»; la prima nomina la tabella `anagrafiche.bank` |
| `vw_conti_bancari_per_ruolo` | riscrivere | Colonne `priority` e una CTE che non esistono; «ne espone uno solo» (la vista è piatta, e lo dice in testa): metà pagina è del modello di prima |
| `fn_get_emittente_fiscale_id` | riscrivere | Regola a due livelli (sono tre, delegata a `script.fn_get_ba_emittente_sr_id`); «circa 33 funzioni» |
| `conti_bancari` | riscrivere | «Nessuna FK» (la filiale è obbligatoria); firma di `fn_get_conto_bancario_predefinito` a due parametri (sono tre) |
| `bank_branches` | ritocco | Datata 14 novembre: nomi di trigger e funzione sbagliati, ruolo «ISTITUTO_CREDITO» (il codice è `BANK_B`), trigger «futuri» che esistono |
| `soggetti_conti_bancari`, `soggetti_ruoli_conti_bancari` | ritocco | La prima tace l'esclusione «un conto d'incasso, un solo soggetto», che la gemella descrive; `CURRENT_DATE` |
| `emittenti_fiscali` | ritocco | Il codice dell'emittente non è trattato (forma, immutabilità, uso nel codice commessa); dei trigger che vietano lo spegnimento ne nomina uno |
| `emittenti_fiscali_utilities` | ritocco | «min <= max» (il vincolo è «tutte e due o nessuna»); tace `attivo` |
| `trgfn_sepa_mandati_guard` | ritocco | `E_DATA_ATTIVAZIONE_MANDATO` (non esiste: solleva `E_DATA_ERRATA`); nome del trigger |
| `fornitori`, `vw_fornitori_dettaglio`, `trgfn_fornitori_gen_codice` | ritocco | Colonne citate negli esempi che non esistono; rating «0–100 o 1–5»; «non di lista» due righe sotto «sorgente della lista»; «`acquisti` conta oggi 11 oggetti» |
| `vettori`, `trgfn_vettori_gen_codice`, `trgfn_vettori_normalize` | ritocco | «Oggi è vuota — misurato il 2026-08-21» (una fotografia); il codice del lock; «da oggi», «fin da gennaio» |
| `resellers`, `resellers_billing_account`, `trgfn_resellers_normalize`, `trgfn_resellers_guard_ruolo_reseller`, `psp`, `trgfn_gestori_guard`, `trgfn_conti_bancari_normalize`, `trgfn_emittenti_fiscali_default_guard`, `trgfn_emittenti_fiscali_guard_ruolo_emi_fis`, `trgfn_emittenti_fiscali_normalize`, `fn_get_emittente_fiscale_pk` | ritocco | I due fatti di famiglia; vincoli e trigger taciuti; un esempio di IBAN che non passa il CHECK |
| `trgfn_emittenti_fiscali_guard_attivo` | ritirare | L'oggetto non esiste (Q4) |

Reggono: `fn_crea_emittente_fiscale`, `fn_crea_fornitore`, `fn_parametri_importo_utility`,
`trgfn_emittenti_fiscali_default_bootstrap`, i due `regime_conferma`, `fn_check_fornitore_attivo`,
`fn_guard_fornitore_attivo`, `trgfn_fornitori_guard_normalize`, `trgfn_fornitori_guard_ruolo_fornitore`,
`trgfn_psp_guard_ruolo_psp`, `trgfn_resellers_guard_attivo`, `trgfn_vettori_guard_ruolo_vettore` (la migliore della
famiglia: è il modello per le sorelle).

### 4.5 Area E — accessi

Il modello di prima, che più pagine ripetono: una tabella ponte `risorse_umane_auth_user` fra la risorsa e la
credenziale, e un accesso che si spegne quando si spegne **la** veste. Oggi il ponte non esiste, la credenziale è
accesa quando **almeno una** veste è utilizzabile, e «utilizzabile» ha una sede sola (`script.fn_veste_utilizzabile`).

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `risorse_umane` | riscrivere | Il ponte verso Django «tramite `risorse_umane_auth_user`»; non nomina nessuno dei trigger di oggi (identità attiva, ultimo SUPER_ADMIN, sync, notifica, blocchi di disattivazione, la validità) |
| `trgfn_identita_digitali_sync_auth_user_active` | riscrivere | «Simmetrica al trigger su `risorse_umane_auth_user`», «al cutover diventerà l'unico», «doppia verifica con il legacy» |
| `fn_sync_auth_user_expired` | riscrivere | Tre strati di cronaca; in coda «UNION», «solo utenti ancora attivi», «numero di utenti disattivati»: oggi è una query sola e riallinea nei due versi |
| `fn_crea_risorsa_umana_v2` | riscrivere | Scritta come differenza dalla v1, che non esiste più; tace il rifiuto `E_RISORSA_UMANA_GIA_PRESENTE`; «post-cutover è una vista» |
| `identita_digitali` | ritocco, largo | «Se `attivo` è false la credenziale si spegne» (solo se non resta nessuna veste utilizzabile); default `CURRENT_DATE`; il profilo SUPER_ADMIN «seed id 9100» scritto da una funzione che non esiste; trigger taciuti |
| `fn_sync_auth_user_is_active` | ritocco | Metà pagina è cronaca; i chiamanti descritti sono quelli di prima |
| `fn_crea_operatore_v2`, `fn_crea_auth_user` | ritocco | La storia si ferma a settembre: mancano il sesso obbligatorio, gli indirizzi, le date che vanno su rapporto e veste; `fn_crea_admin` «(futuro)» |
| `trgfn_identita_digitali_guard_ultimo_super_admin`, `trgfn_identita_digitali_guard_coerenza`, `trgfn_risorse_umane_guard_identita_attiva`, `trgfn_risorse_umane_sync_auth_user_active`, `vw_risorse_umane_dettaglio` | ritocco | Cronaca, un id di seed, il consiglio di disabilitare il trigger, un codice errore fuori dalla tabella |

Reggono: `trgfn_identita_digitali_guard_natura_credenziale`, `trgfn_risorse_umane_guard_ruolo`,
`trgfn_risorse_umane_guard_ultimo_super_admin`, `trgfn_risorse_umane_notify_cambio_reparto`,
`fn_notify_cambio_reparto`, `fn_crea_veste_portale`, `fn_accendi_veste`, `fn_provisiona_dati_di_sviluppo`,
`vw_accessi_altri`, `vw_accessi_sistema`.

## 5. Gli oggetti senza pagina

> ⚠️ **Censimento di partenza (2026-11-22), superato dal giro 0.** Le pagine mancanti le hanno scritte i giri
> 0a-0e (§12-§16); l'elenco qui è la fotografia di quel giorno.

56 oggetti del catalogo non hanno una pagina `manual/` (uno è una vista, gli altri funzioni). Si raccolgono in
famiglie: la forma della pagina la decide Q2.

| Area | Famiglia | Oggetti |
| --- | --- | --- |
| A | **Il cambio di natura del soggetto** (nove motivi di rifiuto, il picker, i guard) | `fn_check_cambio_natura_soggetto`, `trgfn_soggetti_guard_cambio_natura`, `fn_nature_proponibili_soggetto`, `fn_soggetto_primo_documento`, `trgfn_soggetti_guard_obbligatori_ruoli`, `trgfn_soggetti_guard_forma_giuridica_natura` |
| A | Le regole per natura sul soggetto | `trgfn_soggetti_guard_sesso_policy`, `trgfn_soggetti_guard_regime_pa`, `fn_regime_pa_campo_non_ammesso`, `fn_soggetto_id_fiscale_bloccato` |
| A | **I dati societari: i verbi** | `fn_scrivi_dati_societari` (la porta di scrittura), `fn_elimina_dati_societari`, `fn_check_elimina_dati_societari`, `fn_forma_giuridica_ammessa`, `trgfn_dati_societari_guard_canale_fe` |
| A | Il titolo IVA ammesso dalla natura | `trgfn_soggetti_titoli_iva_guard_tipo_soggetto`, `fn_titolo_iva_vigente`, `fn_titolo_iva_ammesso`, `fn_titoli_iva_non_ammessi`, `fn_titoli_iva_non_ammessi_conta`, `fn_titolo_iva_vigente_su_natura_esiste` |
| B | Il tipo d'indirizzo ammesso (predicati e check) | `fn_tipo_indirizzo_ammesso_per_natura`, `fn_tipo_indirizzo_ammesso_per_ruolo`, `fn_check_tipo_indirizzo_soggetto`, `fn_check_tipo_indirizzo_soggetto_su_contesto`, `fn_check_tipo_indirizzo_ruolo`, `fn_check_tipo_indirizzo_ruolo_su_contesto` |
| B | Il picker dei tipi d'indirizzo | `fn_tipi_indirizzo_proponibili_soggetto`, `_natura`, `_ruolo`, `_tipo_ruolo` |
| B | Gli indirizzi obbligatori | `fn_indirizzi_obbligatori_ruolo`, `fn_tipo_indirizzo_obbligatorio_per_ruolo`, `fn_indirizzi_obbligatori_mancanti_ruolo`, `_soggetto`, `_soggetto_e_ruoli`, `fn_guard_indirizzi_obbligatori_ruolo`, `_soggetto`, `trgfn_indirizzi_guard_obbligatori_ruolo`, `trgfn_indirizzi_soggetti_guard_obbligatori_soggetto`, `fn_nomi_tipo_indirizzo_richiesto`, `fn_indirizzi_con_obbligatori` |
| B | **La copia di un indirizzo** (i verbi del drawer) | `fn_copia_indirizzo_soggetto`, `fn_copia_indirizzo_ruolo`, `fn_copia_indirizzo_soggetto_su_ruolo`, `fn_crea_copie_indirizzo_ruolo`, `fn_indirizzo_elemento_da_riga`, `fn_check_copia_indirizzo_soggetto`, `vw_indirizzi_soggetti_azioni` |
| C | La chiave unica del cliente manuale | `fn_guard_clienti_chiave_unica_di`, `fn_guard_clienti_chiave_unica_gestore_globale`, `trgfn_clienti_guard_chiave_unica`, `trgfn_efba_guard_clienti_chiave`, `trgfn_istanze_utilities_guard_clienti_chiave` |
| C | L'occupazione del PDP | `fn_check_pdp_occupato` |
| D | Il codice dell'emittente | `trgfn_emittenti_fiscali_guard_codice_forma` |

Due famiglie già documentate chiedono lo stesso trattamento, perché oggi la stessa regola è ripetuta, e in parte
contraddetta, in più pagine: nell'area E «la sincronizzazione dell'accesso» (tre trigger, la funzione, il batch) e
«l'ultimo SUPER_ADMIN» (quattro guard e la check); nell'area D i sette guard di ruolo.

## 6. Le guide

> ⚠️ **Censimento di partenza (2026-11-22), superato dal giro 0.** Le guide le hanno riscritte i giri 0a-0e
> (§12-§16) e i giri di codice, ciascuno nella sua riga «Guide verificate».

| Guida | Data | Che cosa non è vero o manca |
| --- | --- | --- |
| `soggetti-e-ruoli-anagrafici` | 9 ottobre 2026 | Ferma a prima dei cantieri su dati fiscali e societari, titoli IVA per natura, identificativo fiscale bloccato, cambio di natura. «REFERENTE (RE)» (`RE` è il reseller, e non c'è un ruolo referente); §5a-bis «l'emittente compare in un solo posto» (anche in `soggetti_titoli_iva`, `emittenti_fiscali_utilities`, `categorie_clienti_listini`); §5b `soggetti_ruoli.valido_dal/valido_al` (colonne che non esistono); «Vincoli e trigger» con quattro guard di `soggetti` su dodici; «in qualsiasi ordine» grazie ai trigger differiti (i guard dei dati societari sono immediati); l'ER con tipi e colonne di prima; i conti bancari «legati al ruolo» |
| `generazione-cliente` | 14 ottobre 2026 | La creazione attribuita a un `ClienteService` Django «previsto»: dal 18 ottobre la sede è `fn_crea_cliente` con `fn_crea_billing_account`, e la guida non li nomina. L'ordine dei trigger su `clienti` è sbagliato; lo stato del PDP è «AT→ATTIVO, CH→DISPONIBILE»; «l'istanza eredita indirizzo e utility dal PDP»; «il suo unico cliente» |
| `risorse-umane-e-accessi` | 25 ottobre 2026 | `DISABILITATO` descritto come veste viva in cinque punti, contro altri due punti della stessa guida e contro il CHECK che lo rifiuta; l'assunzione in quattro passi di scrittura diretta (nessuno dei quattro verbi dell'area è nominato); il trigger di sync «su UPDATE di `attivo`» (cinque colonne); un nome di trigger; il batch «ogni giorno alle 06:00» (S7); mancano la regola «persona o macchina», lo stato della veste, le liste degli accessi |
| `gestione-dei-contatti` | 19 settembre 2026 | «Un default diverso per il ruolo CLIENTE», «un solo default per contesto (soggetto, ruolo, istanza)»: la chiave è soggetto più contesto (S8). Mancano il guard del contesto e il verbo `fn_crea_contatto`, nati dopo; gli esempi sono `INSERT` diretti; l'ordine di `fn_get_contatti` |
| `gestione-conti-bancari` | 19 settembre 2026 | I guard dei legami «verificano la coerenza delle date» (è del guard generico); manca l'esclusione «un conto d'incasso, un solo soggetto», su cui poggia il perimetro degli incassi; «non si disattiva se ha legami **attivi**» (i legami non hanno `attivo`: basta che esistano); «valido oggi» (giorno operativo); l'esempio «una sostituzione pianificata» viola l'indice unico del predefinito |
| `gestione-degli-indirizzi` (a campione) | 20 novembre 2026 | §Storicizzazione «tutte le modifiche sono tracciate» (S9); `proc_bump_indirizzi_dettaglio` come riclassificazione; «27 colonne» (26); un esempio di indirizzo normalizzato in un formato che non è quello prodotto. Le regole R1-R7 reggono |
| `gestione-delle-istanze-utility` (a campione) | 4 novembre 2026 | «Ogni modifica viene storicizzata» (`istanze_utilities` non ha storico); «le utility devono coincidere» e «il PDP deve essere DISPONIBILE» al collegamento (nessun oggetto lo controlla lì: la utility si confronta alla nascita del cliente); «l'istanza non cambia PDP» (il lock non copre `pdp_id`); due relazioni dell'ER; «il vincolo 1 istanza = 1 cliente» in chiusura |
| `architettura-multi-face-auth` (sezioni su `anagrafiche`) | 25 ottobre 2026 | §3.1 «la veste nasce spenta» come regola generale (vale per l'operatore; il portale ammette la veste accesa); §9 manca il trigger su `risorse_umane` fra chi chiama la sync |

## 7. Le segnalazioni di codice

Leggendo le pagine contro i corpi sono emersi punti in cui il **codice** non fa ciò che è scritto o deciso, oppure
il modello ammette un caso che nessuno gestisce. Non sono ancora difetti: sono letture del corpo, e ognuna va
vagliata (Q1). ✔︎ = riletta sul catalogo dalla sessione che coordina; le altre sono lette dall'agente dell'area e
vanno provate con un caso costruito prima di scriverne la correzione.

| # | Dove | Che cosa |
| --- | --- | --- |
| S1 ✔︎ | `clienti.data_chiusura` | **Due significati.** `trgfn_clienti_set_periodo` calcola `[attivazione, chiusura)`: il giorno di chiusura è fuori. I COMMENT di `data_chiusura` («inclusiva») e di `periodo` («`data_chiusura+1`») dicono il contrario. `script.fn_subentro_cliente` chiude il cliente uscente a «attivazione nuova − 1 giorno», che sotto la regola del trigger lascia un giorno senza cliente sul PDP; `script.fn_disdetta_cliente` scrive la data di cessazione così com'è. Da leggere con `sviluppo-gestione-clienti-v2` |
| S2 ✔︎ | `fn_guard_ba_gestore_globale_storia` | Sceglie i BA da controllare con «ha fatture o commesse» e `LIMIT 1`, poi delega a `fn_guard_ba_cambio_emittente`, che dal 31 agosto decide su «documento numerato di qualunque famiglia». Le due definizioni non coincidono: un BA con soli ordini o DDT numerati non viene scelto; un BA con una fattura in bozza viene scelto, la delegata non solleva, e gli altri non si guardano |
| S3 ✔︎ | `vw_indirizzi_resolved_base` | Il join con `script.vw_indirizzo_completo` è sul solo `comune_id`, e quella vista ha una riga per **via**: un indirizzo libero col comune valorizzato esce una volta per ogni via del comune. Da provare con un caso |
| S4 ✔︎ | `fn_crea_soggetto_pf`, `fn_crea_soggetto_pg` | Il pre-controllo «CF già presente» confronta `id_fiscale_univoco_cf_piva` col solo CF (o la sola P.IVA), ma la colonna generata vale «CF spazio P.IVA» quando ci sono tutti e due e sono diversi. Anche l'indice unico è sulla colonna generata: il modello ammette lo stesso CF su due soggetti con P.IVA diverse. ~~Da decidere se è voluto~~ → deciso (Tid, 2026-11-23, §17.1): la chiave è la coppia, il pre-controllo si allinea all'indice nel giro T5 |
| S5 | La sincronizzazione di `is_active` | Tre casi che il trigger non copre e che riallinea solo il batch: il cambio di `auth_user_id` di una veste (la credenziale di prima resta com'era); il cambio di `soggetto_ruolo_id` della risorsa; lo spegnimento del soggetto (`fn_veste_utilizzabile` legge `soggetti.attivo`, nessun trigger su `soggetti` chiama la sync) |
| S6 | `fn_crea_risorsa_umana_v2` | `p_attivo DEFAULT true` contro la regola «la veste nasce spenta» (la funzione gemella del portale non ha default apposta); `p_is_super_admin = true` senza credenziale è ignorato in silenzio |
| S7 ✔︎ | Il job `sync_auth_user_expired_daily` | ~~Da dire quale dei due è il progetto~~. **Non è un difetto di codice: è voluto** (letto il 2026-11-22). Dal 2026-10-09 il job ha una sveglia oraria al minuto 10, perché la funzione è idempotente e una scadenza si riallinea entro l'ora invece che il mattino dopo; lo stesso changeSet ha portato `chiusura_scadenze_daily` alla sveglia oraria. Stantii sono guida, pagina e COMMENT, che dicono ancora «ogni giorno alle 06:00»: si correggono nel giro 0e. Il nome del job, che dice «daily», resta |
| S8 | I contatti | Il default è unico per (soggetto, contesto) e non scende al ruolo né all'istanza: due ruoli dello stesso soggetto condividono un default. Togliere il flag all'unico default lascia il contesto senza; nessuna promozione alla cancellazione. Un contatto con l'istanza e senza il ruolo è ammesso e non ha unicità per tipo. `trgfn_soggetti_guard_soggetto_contatti` chiede in pratica «almeno un contatto», di qualunque contesto. `script.fn_get_contatti` scarta i contatti con un'unità organizzativa quando il parametro non è passato; `fn_get_contatto_default` fra tipi diversi ordina per id |
| S9 ✔︎ | Lo storico degli indirizzi | `storicizza` ha default `false` su `indirizzi` e `indirizzi_dettaglio` (`true` sulle altre tabelle dello schema che l'hanno). ~~Voluto~~ → ⚠️ Q7 riaperta: R-BE5 (§9.1) smentisce la premessa, Tid sceglie lo storico **continuo**, strada (b) (§10). Come lavora oggi il DB (`script.trgfn_storico_generic`): una riga con `storicizza = true` lascia nello storico la versione precedente, poi il trigger rimette il flag a `false`, perché le due tabelle non sono in `config.storico_set_storicizza`; nessun oggetto del DB lo riaccende. Lo storico è quindi «a richiesta di chi scrive». Tid ricorda che le scritture dell'app passano `true`: se è così, ogni modifica fatta dall'app lascia la sua traccia. Le pagine scrivono la regola del DB e il ruolo di chi scrive, senza promettere una traccia continua; R-BE5 conferma il lato applicativo |
| S10 | `fn_search_indirizzi_dettaglio` | L'estensione del civico si confronta col valore grezzo (`'A'` non trova `/A`); `RAISE EXCEPTION` diretto invece di `fn_log_and_raise_error`; `p_limit` senza tetto |
| S11 | Il catasto | «Un'istanza, un catasto» vale solo per la strada della clonazione: nessun UNIQUE su `istanze_utilities.catasto_unita_immobiliare_id` |
| S12 ✔︎ | I reseller | `resellers.codice` è NOT NULL e nessun trigger lo genera (è la lacuna che i vettori avevano fino ad agosto). `resellers_billing_account` non ha né UNIQUE né esclusione: due reseller sullo stesso BA nello stesso periodo sono ammessi, e la colonna generata `validita` non è usata da nessun vincolo. `trgfn_resellers_guard_attivo` è scritto a mano perché la FK punta a `soggetti_ruoli`, e manca il verso opposto (un legame verso un reseller spento) |
| S13 | `psp` | Unica specializzazione senza blocco della cancellazione e senza lock del codice; nessuna FK punta alla tabella, quindi `psp.attivo` non ferma niente |
| S14 | `pdp.cliente_id` | COMMENT e `vw_pdp` la presentano come «cliente corrente». Da verificare chi la scrive: l'unica funzione del DB che aggiorna `pdp` è `trgfn_clienti_sync_stato_pdp` (R-BE2 per il lato applicativo). Sullo stesso `pdp` due presìdi dell'immutabilità, di cui il secondo non parla mai. ⚠️ Precisato nel giro 0a (§12.2): `trgfn_clienti_sync_stato_pdp` scrive solo `stato_pdp_id`, quindi nessuna funzione del DB scrive `cliente_id`; e il presidio muto è il **lock delle colonne** (`trg_pdp_a10_lock_columns_upd`), che per nome viene dopo `trg_pdp_a10_guard_upd`, non il guard |
| S15 | Quattro trigger che non fanno niente | `trgfn_istanze_utilities_normalize`, `trgfn_emittenti_fiscali_normalize`, `trgfn_resellers_normalize`, `trgfn_vettori_normalize` sono `RETURN NEW` e scattano a ogni scrittura |
| S16 | Le viste di dettaglio delle istanze | `vw_istanze_dati_precontrattuali_dettaglio` mostra come utility della riga quella del PDP: su un'istanza con più utility tutte le righe mostrano la stessa. `vw_indirizzi_dettaglio` ha un join interno che fa sparire i civici di una via che non si risolve |
| S17 | I clienti | Un cambio di `istanze_utilities.pdp_id` dopo la nascita del cliente non arriva al cliente fino alla sua prossima scrittura (la colonna dell'istanza non è bloccata). `fn_crea_cliente` rifiuta la chiave sconosciuta, `fn_update_cliente` la ignora in silenzio |
| S18 | I conti bancari | «Il conto è attivo» sta in due sedi (il guard `BEFORE` e il trigger differito dell'automazione ATTIVO, che così non parla mai per primo). «Un conto predefinito non si blocca» la tiene solo il backend. `paese` non si ricalcola al cambio di IBAN. `emittenti_fiscali_utilities.utility_id` è `bigint`, `config.utilities.id` è `integer` |
| S19 | Le FK geografiche | `ON DELETE SET NULL` su `indirizzi`, nessuna azione su `indirizzi_soggetti`: gemelle che divergono, e il SET NULL urterebbe il CHECK della forma libera |
| S20 | `trgfn_soggetti_guard_cf_piva_obbligatori` | Guarda solo `IS NULL`: una stringa vuota passa la presenza |
| S21 | Forma | Trigger senza fascia nel nome (`trg_soggetti_normalize_ins_upd`, `trg_soggetti_valida_cf_piva_dispatch_ins_upd`, `trg_dati_societari_guard_tipo_soggetto_ins_upd`, tre su `billing_account`); variabili senza `%TYPE` (`trgfn_gestori_guard`, `trgfn_risorse_umane_guard_ruolo`, `trgfn_soggetti_valida_cf_piva_dispatch`); `zeroerp_app` ha il DML sulla vista `vw_risorse_umane_dettaglio`; il codice `CODICE_NON_MODIFICABILE` senza prefisso è ancora in `config.messaggi_errore` → La parte sul DML della vista è chiusa: decisa da Tid il 2026-11-23, lavoro di `brief-db-porte-aperte-dalla-sola-guc` §5 (§19.3). Il resto resta in T11 |
| S22 | I nomi `_v2` | `fn_crea_operatore_v2` e `fn_crea_risorsa_umana_v2` non hanno più una versione accanto: è un nome rimasto. Caso analogo `fn_sync_auth_user_expired`, che ora anche riaccende. → Tutta nel brief degli accessi (T9, §17.1) |
| S23 | Lo strumento della doc | `scripts/gen_db_docs.py` non mostra i vincoli `EXCLUDE` fra i vincoli della scheda (`ex_clienti_no_overlap_stesso_pdp`, `ex_categ_cli_listini_no_overlap`): compaiono solo fra gli indici |

I rami irraggiungibili di `trgfn_clienti_set_parent_istanza` non sono qui: sono il §2.1 di
[brief-db-catena-istanze-pdp](../work-done/2026/brief-db-catena-istanze-pdp.md).

## 8. I metadati

Stato dei COMMENT dello schema al 2026-11-22 (catalogo di dbdev). Si riscrivono interi, secondo
`linee-guida-sql.md` §5d, nel giro dei metadati.

**Senza COMMENT.** 7 funzioni su 195 (le cinque `trgfn_*_gen_codice`, `trgfn_iu_clone_catasto_from_parent`,
`trgfn_indirizzi_dettaglio_protect_update`); 9 viste su 19; la tabella `risorse_umane`; 166 colonne su 551, più
fitte in `soggetti` (20 su 27), `indirizzi_dettaglio` (17 su 21), `risorse_umane` (12 su 16), `billing_account` (12
su 19), `indirizzi` (11 su 20), `soggetti_titoli_iva` (10 su 23); 273 trigger su 328.

**Con marcatori** (nomi di brief, date, id di changeSet, «§», «Tid»): 97 funzioni su 195, 9 tabelle, 4 viste, 23
colonne.

**Dicono il falso.**

| # | Dove | Che cosa |
| --- | --- | --- |
| M1 | `clienti.data_chiusura`, `clienti.periodo` | «Inclusiva», «`data_chiusura+1`»: il corpo calcola la chiusura esclusa (S1) |
| M2 | `clienti.pdp_id` | «→ `config.pdp.id`»: la tabella è `anagrafiche.pdp` |
| M3 | Tabella `billing_account` | «Storico dei codici cliente definitivi per utility» |
| M4 | Tabella `identita_digitali`, colonna `auth_user_id` | «Una sola attiva», «mapping 1:1»: gli indici unici sono per (credenziale, veste) |
| M5 | Tabella `emittenti_fiscali` | «Preferenze di numerazione, IBAN predefinito»: nessuna colonna del genere |
| M6 | Tabelle `vettori`, `resellers` | Ruolo «RES»: i codici sono `VT` e `RE`; quello dei vettori è copiato dai reseller |
| M7 | Tabella `soggetti_titoli_iva_ambiti` | «A spegnere il titolo c'è `attivo`»: con righe di ambito la disattivazione è rifiutata |
| M8 | Tabella `pdp` | «Storicizzazione obbligatoria»: `storicizza` è un booleano che si può spegnere; il NOT NULL di `meta` si chiama ancora `pdp_extra_info_not_null` |
| M9 | `fn_guard_ba_gestore_globale_storia`, i quattro guard dell'albero | «Fatture o commesse» (S2); in `trgfn_efba_guard_albero_emittente` «TRE movimenti» contro «Movimento 4» nel corpo |
| M10 | `fn_crea_cliente` | Attribuisce il rifiuto «la utility richiede il PDP» al trigger sbagliato |
| M11 | `fn_crea_risorsa_umana_v2` | «Body identico a v1 salvo…» |
| M12 | `trgfn_emittenti_fiscali_normalize`, `trgfn_resellers_normalize` | «Codice demandato a `config.sistema_codici`»: nessuna riga per i due |
| M13 | `trgfn_billing_account_guard_normalize`, `trgfn_conti_bancari_normalize` | «Normalizza il codice», «aggiorna l'audit»: i corpi non lo fanno |
| M14 | `trgfn_bank_guard_ruolo_bank_branches` e gli altri guard di ruolo | Tabella `anagrafiche.bank`; nei corpi «ID vero (nuovo o esistente)», «creazione/verifica» |
| M15 | `trgfn_soggetti_titoli_iva_movimenti_accumulatore`, `trgfn_soggetti_titoli_iva_guard_tipo_soggetto` | Citano come vive `fn_consuma_plafond_titolo_iva` e `trgfn_soggetti_guard_titoli_iva_ammessi`, che non esistono |
| M16 | `trgfn_soggetti_guard_sesso_policy`, `trgfn_soggetti_guard_forma_giuridica_natura`, `fn_scrivi_dati_societari` | Descrivono un cambio di natura fra macro-tipologie, oggi vietato |
| M17 | `fn_lookup_utilities_per_ba`, `fn_parametri_importo_utility`, `fn_guard_istanza_ba_emittente`, `fn_indirizzo_elemento`, i due `fn_tipo_indirizzo_ammesso_*` | Elenchi di lettori e di chiamanti non più veri |
| M18 | `script.fn_veste_utilizzabile` | «`CURRENT_DATE`»: il corpo usa il giorno operativo. Fuori schema, segnalato |

### 8.1 Le voci trovate nei giri 0a-0e (raccolte il 2026-11-23)

I giri 0a-0e hanno trovato altri metadati falsi. Questo elenco è la loro sede: i §x.2 dei giri rimandano qui, perché il
giro dei metadati parta da una lista e non da sei. Il «(§x.2)» di ogni riga dice il giro che l'ha trovata. La colonna «Sede» dice **dove si corregge**, e decide chi lo fa:

* **COMMENT**: un `COMMENT ON`, nel giro dei metadati;
* **corpo**: un commento dentro il corpo di una funzione, che si cambia solo con un `CREATE OR REPLACE`. Lo corregge
  il giro di codice che riscrive quella funzione; se nessun giro la tocca, resta nel giro dei metadati, che allora
  riscrive il corpo solo per il commento;
* **seed**: una riga di `80_data`, che si corregge dal CSV (`linee-guida-sql.md` §11.2), non con un `UPDATE`.

⭐ Regola per i giri di codice: il COMMENT resta attaccato alla funzione anche dopo un `CREATE OR REPLACE`. Un giro
che riscrive una funzione ne riscrive anche il COMMENT, nello stesso changeSet, e la voce si spunta qui: così nessun
COMMENT si scrive due volte.

| # | Dove | Che cosa | Sede |
| --- | --- | --- | --- |
| M9-bis | `trgfn_billing_account_link_ef`, `trgfn_efba_guard_storia_emittente` | «Fatture o commesse», come M9 (§12.2) | COMMENT |
| M19 | `fn_get_emittente_fiscale_id` | La regola dell'azienda del BA a due livelli: sono tre (§12.2) | corpo |
| M20 | `emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id` | «→ `soggetti_ruoli.id`»: la FK punta a `emittenti_fiscali.soggetto_ruolo_id` (§12.2) | COMMENT |
| M21 | `trgfn_clienti_sync_utility_from_ba` | «Scrive se manca» vale per la utility, non per il ruolo, che il guard prima rifiuta NULL (§12.2) | COMMENT |
| M15-bis | `trgfn_soggetti_titoli_iva_guard_coerenza`, `fn_consuma_plafond_titolo_iva_righe` | «Il nome sceglie l'ORDINE»; «l'imponibile si legge dalla riga» (il corpo usa l'importo passato e pretende che coincida) (§13.2) | COMMENT |
| M22 | `trgfn_soggetti_titoli_iva_guard_tipo_soggetto` | Nomina come vivo `trgfn_soggetti_guard_titoli_iva_ammessi`, ritirato il 2026-11-14 (§13.2) | corpo |
| M16 | `trgfn_soggetti_guard_forma_giuridica_natura` | ⚠️ Correzione di M16: questo COMMENT non descrive il cambio di natura, ha solo un marcatore «Brief: …» (§13.2) | COMMENT |
| M23 | `indirizzi_dettaglio.storicizza` | «Default=True», quando è `false`. ✅ Riscritto dal giro 1 (`20261123-38`, §18), insieme a quelli di `indirizzi` e `config.stradario` | COMMENT |
| M24 | `fn_check_tipo_indirizzo_soggetto` | «I tipi che chi chiama vede»: le tabelle sotto non hanno RLS, nessun filtro (§14.2) | COMMENT |
| M25 | `contatti.default_context`, `contatti.is_default` | «soggetto\|ruolo\|utility», «per il soggetto»: il contesto è `istanza`, la chiave è soggetto e contesto (§14.2) | COMMENT |
| M17-bis | `fn_indirizzi_con_obbligatori`, i predicati del tipo ammesso | Marcatori di cantiere; i lettori veri (§14.2) | COMMENT |
| M26 | `vettori.soggetto_ruolo_id`, `fornitori.rating` | «Ruolo atteso: RES» (è `VT`); «0-100 o 1-5» (il CHECK è 0..100) (§15.2) | COMMENT |
| M27 | `trgfn_emittenti_fiscali_guard_codice_forma` | «`varchar(10)`»: la colonna è `varchar(32)`, il limite di 10 lo tiene il CHECK. Lo ripete il test 9 del suo pgTAP (§15.2) | corpo, pgTAP |
| M14-bis | Tre guard di ruolo | «Nuovo o esistente» nel corpo (§15.2) | corpo |
| M28 | `identita_digitali.tecnica` | «Non ha MAI il profilo SUPER_ADMIN»: nessun oggetto lo impedisce (S63) | COMMENT, o la regola con T8 |
| M29 | `fn_sync_auth_user_expired`, `maintenance.proc_sync_auth_user_expired_job`, `pgagent.pga_job.jobdesc` di `sync_auth_user_expired_daily` | «Batch notturno», «disattiva», «una volta per giorno aziendale»: è orario e riallinea nei due versi (§16.2) | COMMENT; il `jobdesc` dal changeSet che crea il job |
| M30 | `fn_crea_operatore_v2`, `trgfn_risorse_umane_guard_ruolo` | Un elenco di revisioni con nomi di brief; il guard tace il controllo del soggetto, e l'intestazione del corpo parla di fornitori (§16.2) | COMMENT, corpo |
| M31 | La sync della veste, `fn_crea_operatore_v2` | Commenti nei corpi che danno `DISABILITATO` per vivo (§16.2) | corpo |
| M32 | `config.codici_errore` | La nota di `E_PROFILO_ULTIMO_SUPER_ADMIN` (una sede sola, «post-cutover»); la `causa` vuota di `E_RISORSA_UMANA_SOGGETTO_MISMATCH` (§16.2) | seed |

Senza COMMENT, oltre all'elenco sopra: la tabella `risorse_umane` e quasi tutte le sue colonne, la vista
`vw_risorse_umane_dettaglio` (§16.2).

## 9. Ricadute su BE e FE

Il giro 0 non cambia nessun contratto: non ci sono ricadute da sviluppare. Ci sono cinque domande di censimento
(R-BE6, la sesta, è nata nel giro 0e: §16.3),
che la sessione DB non può chiudere perché non legge `backend/`, e la cui risposta decide che cosa scrivono le
pagine:

| # | Domanda al team BE/FE | Serve a |
| --- | --- | --- |
| R-BE1 | Quali endpoint, service o liste leggono `anagrafiche.vw_risorse_umane_dettaglio`, `vw_pdp` e `vw_clienti_codice_ba`? Nel DB nessuna vista né funzione le nomina | Dire nella pagina chi le legge, o proporne il ritiro |
| R-BE2 | Il backend scrive `anagrafiche.pdp.cliente_id`? | S14 |
| R-BE3 | Chi chiama `fn_check_fornitore_attivo` e `fn_guard_fornitore_attivo`? Nel DB nessun corpo plpgsql le nomina | Dire nella pagina i lettori veri |
| R-BE4 | La regola «un conto predefinito non si blocca» è solo nel service dei conti bancari? In quali punti | S18: se diventa una regola del DB, il brief dirà chi cambia per primo |
| R-BE5 | Ogni scrittura dell'app su `anagrafiche.indirizzi` e `anagrafiche.indirizzi_dettaglio` (UPDATE e DELETE, compresi i verbi di copia e le madri) passa `storicizza = true`? Quali no. E prima di una DELETE l'app riscrive la riga con `true`? Il DB guarda il flag *salvato*, che dopo ogni modifica è `false` (§14.2) | S9, Q7: la guida degli indirizzi dirà quali modifiche lasciano traccia |

### 9.1 Le risposte del team BE/FE — 2026-11-22

Censimento in sola lettura su `backend/`, `frontend/src` e i CSV di `80_data` (sessione BE, `dev/backend-tid`).
I test sono contati a parte: nessuno nomina direttamente gli oggetti delle domande.

**R-BE1 — I lettori delle tre viste.**

| Vista | Lettori | Esito per la pagina |
| --- | --- | --- |
| `vw_risorse_umane_dettaglio` | Due, di produzione. (1) Il lookup delle risorse umane: `anagrafiche_repository._risorse_umane_lookup`, `GET /api/v1/anagrafiche/risorse-umane/lookup/`, usato dal drawer della commessa. (2) La testata della commessa, per il nome del responsabile: `commesse_repository.get_commessa_testata`, `GET /api/v1/vendite/commesse/{id}/stato/` (anche in risposta alla PATCH della testata) | La pagina nomina i due lettori |
| `vw_pdp` | Nessuno: né il backend, né il frontend, né il catalogo delle liste (`ui/*.csv`) | Candidata al ritiro |
| `vw_clienti_codice_ba` | Nessuno per nome nel backend, ma **è viva**: è l'`entita_tabella` del ruolo CLIENTE in `config.tipi_ruoli`, letta in modo dinamico da `script.fn_get_entita_ruolo_detail`, a sua volta chiamata da `script.fn_get_search_detail`. Il percorso dell'app: `SearchRepository.get_search_detail` → `GET /api/v1/core/search/{id}/detail/` → il dettaglio della ricerca universale nel FE | La pagina nomina il lettore dinamico: **non** è da ritirare |

**R-BE2 — Il backend scrive `anagrafiche.pdp.cliente_id`?** No. Il backend non scrive mai su
`anagrafiche.pdp`, né direttamente né attraverso una funzione del DB. Fa solo letture (`LEFT JOIN
anagrafiche.pdp` nei repository di istanze utility, billing account e pagamenti), e nessuna legge
`pdp.cliente_id`. `fn_crea_cliente` non riceve il PDP nei suoi campi. La tabella non è in
`config.tabelle_gestibili`, quindi il pannello generico non la scrive. Lato DB l'unico che la scrive
è `trgfn_clienti_sync_stato_pdp`, e scrive solo `stato_pdp_id`.

**R-BE3 — Chi chiama `fn_check_fornitore_attivo` e `fn_guard_fornitore_attivo`?** Nessuno: né il
backend, né il frontend, né il DB, né i pgTAP. In `backend/` c'è solo un commento in
`portale/services/invito_portale_service.py`, il cui codice fa un controllo suo (`E_FORNITORE_NON_TROVATO`)
senza chiamarle. `E_FORNITORE_NON_ATTIVO` vive solo nei cataloghi errori. Candidate al ritiro. ⚠️ Il 2026-11-27 la
questione passa a [analisi-simmetria-ordini-acquisto](analisi-simmetria-ordini-acquisto.md) §4.10 (D-18): la regola
«il fornitore bloccato non riceve ordini» si decide col cantiere acquisti.

**R-BE4 — «Un conto predefinito non si blocca».** Nel BE sta **solo** in
`ContiBancariService._guard_predefinito_bloccato`. Sullo stato risultante (in update, il payload sopra
le bandiere correnti) rifiuta `predefinito AND bloccato` col codice **generico** `E_ANAG_VALIDAZIONE`
(400), non con un codice suo. Lo chiamano quattro punti: crea e aggiorna del conto del soggetto, crea
e aggiorna del conto del ruolo. Non ci sono altre strade di scrittura su
`soggetti_conti_bancari`/`soggetti_ruoli_conti_bancari`, che non stanno in `tabelle_gestibili`. Nel FE
`ContoBancarioForm.vue` rende le due spunte alternative (spuntarne una toglie l'altra). La chiave i18n
`anagrafiche.conti_bancari.bloccato_predefinito_hint` esiste ma nessun componente la usa. A DB non c'è
nessun vincolo. **Se la regola passa al DB (S18):** serve un codice errore suo, con la policy
generata e il messaggio di ripiego; cambia per primo il DB, poi il BE ritira il guard e il codice
generico.

**R-BE5 — Le scritture sugli indirizzi passano `storicizza = true`?** **No, nessuna.** Il flag non
compare in nessuna scrittura dell'app su queste due tabelle. Né le whitelist delle colonne
(`INDIRIZZO_RUOLO_UPDATE_COLS`, le colonne ammesse di `update_indirizzo_dettaglio`) né le funzioni
chiamate lo portano.

| # | Scrittura | Percorso dell'app | `storicizza` |
| --- | --- | --- | --- |
| 1 | UPDATE `indirizzi` | `soggetti_repository.update_indirizzo_ruolo`, PATCH dell'indirizzo del ruolo | no |
| 2 | DELETE `indirizzi` | `soggetti_repository.delete_indirizzo_ruolo`, chiamata **dalla view** senza service | no |
| 3 | DELETE + INSERT `indirizzi` | `soggetti_service.replace_indirizzo_ruolo`, PUT dell'indirizzo del ruolo | no |
| 4 | UPDATE `indirizzi_dettaglio` | `indirizzi_repository.update_indirizzo_dettaglio` (`geo_service.update_indirizzo`), PATCH dell'indirizzo | no |
| 5 | INSERT `indirizzi` | le madri e i verbi di copia (`fn_crea_indirizzo_ruolo`, `fn_crea_indirizzi_ruolo`, `fn_copia_indirizzo_*`, `fn_crea_indirizzo_soggetto`, `fn_crea_cliente`/`fn_crea_fornitore`) | non serve all'INSERT; la riga nasce col default `false` |
| 6 | UPDATE `indirizzi_dettaglio` **nascosto** | `fn_get_or_create_indirizzo_dettaglio` (la riattivazione `attivo = true`), raggiunta dalle madri e dalle copie attraverso `fn_indirizzo_elemento_dettaglio` e `fn_create_indirizzo` | no |

Non verificate: le cancellazioni a cascata dovute alla cancellazione di un soggetto o di un ruolo.
Fuori dall'app, `dbops.fn_admin_merge_stradario` e `maintenance.proc_bump_indirizzi_dettaglio`: il
backend non le chiama.

⚠️ **R-BE5 smentisce la premessa di Q7**: Q7 riaperta e decisa di nuovo, in §10.

Le ricadute dei giri di codice, se nascono, si scrivono qui giro per giro, come nei brief precedenti.

## 10. Le decisioni di Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| Q1 | **Il perimetro.** Questo brief tiene solo la documentazione, oppure anche i giri di codice che nascono dal vaglio di §7 e il giro dei metadati di §8? | Come le revisioni precedenti: tutto qui, in giri successivi al giro 0, ciascuno col via. Le segnalazioni che toccano un brief aperto (S1 con la gestione clienti, il parent con la catena delle istanze) vanno là |
| Q2 | **Gli oggetti senza pagina.** Una pagina per oggetto, oppure un testo solo per famiglia? | Un blocco comune per famiglia (`_<famiglia>.md`, come prevede lo standard) che racconta la regola una volta, e per ogni oggetto una pagina corta con cornice e Scopo che lo include: così ogni scheda ha la sua pagina e l'indice la sua descrizione, e la regola ha una sede sola. Lo stesso per le tre famiglie già documentate di §5 |
| Q3 | **`catasto-architettura`.** Dove va il racconto del flusso del catasto? | Una guida (`guide/catasto-delle-istanze`): è un flusso fra più tabelle e due schemi. La pagina della tabella diventa corta e rimanda lì; il link di `generazione-cliente` si aggiorna |
| Q4 | **`trgfn_emittenti_fiscali_guard_attivo`.** La pagina di un oggetto che non c'è più | Si ritira; «dove vive oggi la regola» scende nella pagina `emittenti_fiscali` |
| Q5 | **Le guide.** Quali entrano nel giro 0 | Le cinque dello schema per intero, ciascuna con la sua area; le tre toccate solo nei punti di §6 |
| Q6 | **L'ordine e il passo.** Un'area per sessione, nell'ordine C, A, B, D, E | Come in §2. La rigenerazione della doc dopo ogni area, non alla fine |
| Q7 | **Lo storico degli indirizzi (S9).** `storicizza` spento su `indirizzi` e `indirizzi_dettaglio` è voluto? | Serve prima del giro 0c: se è voluto la pagina dice «a richiesta» e la guida si corregge; se non lo è, è un difetto e la pagina lo porta in «Che cosa oggi non copre» |
| Q8 | **Il batch degli accessi (S7).** Giornaliero alle 06:00 o ogni ora? | Serve prima del giro 0e, per lo stesso motivo |

**Decise da Tid il 2026-11-22.** Q1-Q6 come proposte, con una precisazione su Q1: prima si chiude tutto il giro 0
(documentazione), e i giri che cambiano il comportamento vengono per ultimi. Q7: voluto (S9) — ⚠️ **riaperta e
decisa di nuovo il 2026-11-22, vedi sotto**. Q8: Tid non ricordava
se fosse una scelta dello sviluppo; letto nel changelog, è voluto dal 2026-10-09 (S7), quindi si corregge la
documentazione e non il job.

**Q7 riaperta — Tid, 2026-11-22: strada (b), le modifiche agli indirizzi lasciano traccia.** La prima
risposta («voluto») si appoggiava al ricordo che le scritture dell'app passino `storicizza = true`:
R-BE5 (§9.1) lo smentisce, nessuna lo fa. Oggi nessuna modifica a un indirizzo lascia traccia.
Decisione: lo storico di `indirizzi` e `indirizzi_dettaglio` diventa **continuo**, come quello di
`indirizzi_soggetti` e di `soggetti`, con la garanzia nel DB e non nei cinque punti del BE (che
dimenticherebbero il prossimo percorso di scrittura, e non coprono la riattivazione dentro
`fn_get_or_create_indirizzo_dettaglio`). **Richiesta al team DB**, come giro di codice (in coda, Q1):
le due tabelle in `config.storico_set_storicizza`, e il default di `storicizza` allineato alle altre
tabelle dello schema, più le righe esistenti; la forma la decide il team DB. **Ricadute BE:** nessuna
attesa; il BE non passa il flag. Il giro 0c scrive le pagine e la guida col comportamento di oggi
(«nessuna traccia») in «Che cosa oggi non copre», col rimando a questo giro. ✅ **Fatto (sessione DB,
2026-11-22, dopo il merge della PR #204):** il giro 0c, committato prima della risposta, scriveva «È voluto»;
corretti `manual/indirizzi.md`, `manual/indirizzi_dettaglio.md` («Che cosa oggi non copre») e la guida
`gestione-degli-indirizzi` §Storicizzazione. ✅ **Tid, 2026-11-22: anche `config.stradario`**, che aveva la
stessa regola «a richiesta»: lo storico continuo vale per tutte e tre le tabelle, e il giro di codice di Q7 porta
anche lei in `config.storico_set_storicizza`, col default e le righe esistenti. Quali scritture dello stradario
passano oggi il flag non è censito (R-BE5 copriva le due tabelle degli indirizzi): con la regola nel DB non serve.
⚠️ La pagina `config/manual/stradario.md` dice ancora «il front-end dovrà sempre impostare a true»: è fuori da
questa revisione (schema `config`), si corregge col giro di codice.

## 11. Alla chiusura

* Ogni pagina `manual/` passa i sei controlli di `standard-guide.md` con la data aggiornata; nessun link `/dbzero/…`
  o `/guide/…` morto; nessun nome citato che il catalogo non conosce.
* Ogni oggetto dello schema ha la sua pagina, e l'indice dello schema non porta più marcatori come descrizioni.
* Le sezioni «⚠️ Che cosa oggi non copre» rimaste aperte hanno ciascuna un giro o un brief che le chiude.
* Le segnalazioni di §7 sono tutte vagliate: difetto con il suo giro, oppure voluta e scritta come tale nella
  pagina. Una segnalazione che il vaglio (§17) manda in un brief vicino o in uno nuovo conta come vagliata quando
  quel brief la porta scritta, col rimando a questo.
* Il brief va in `work-done/` quando i giri sono applicati e le domande R-BE hanno risposta.
* I residui dei giri chiusi (§32) hanno ciascuno un esito: chiuso, oppure portato nel brief del suo tema.
* **Debito da portare nel registro dei residui** (con la riga in PROJECT_CONTEXT): «`anagrafiche` sul verbo, per tutte
  le specializzazioni insieme». Fornitori, vettori, PSP e le altre specializzazioni oggi sono scrivibili dall'app;
  T13 non le porta al modello «una scrittura = un verbo» (D-T13-11 a, Tid, 2026-11-29, §31.5.2).

## 12. Giro 0a — l'area C, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §12, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 13. Giro 0b — l'area A, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §13, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 14. Giro 0c — l'area B, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §14, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 15. Giro 0d — l'area D, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §15, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 16. Giro 0e — l'area E, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §16, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 17. Il vaglio per temi — proposta del 2026-11-23

Le 68 segnalazioni stanno in sei tabelle (§7, 12.3, 13.3, 14.3, 15.3, 16.3). Quasi tutte sono lette sui corpi e non
provate, e mescolano difetti, scelte da dichiarare, forma e permessi. Vagliarle una per una sono 68 decisioni. Per
**tema** sono una decina, e ogni tema è già un giro di codice. Per ogni tema Tid decide **dove va** (qui, nel brief
vicino, in un brief nuovo) e l'**ordine**. Dentro un tema, il giro distingue ancora difetto da scelta voluta, riga per
riga, e scrive la scelta nella pagina.

Due regole valgono per tutti i giri:

* **Ogni segnalazione non ✔︎ entra nel suo giro con un pgTAP che costruisce il caso e lo vede rosso**, prima della
  correzione (regola zero, corollario sui test). Se il caso non si costruisce, la segnalazione non era un difetto, e
  lo si scrive.
* **I pgTAP vanno col loro tema**: i test mancanti elencati in coda a §12.3-16.3, e i rossi in baseline della
  famiglia (`create-soggetto-gestori.sql` con T7; i quattro della sync, `test-sync-auth-user-is-active-multi-role`,
  `test-fn-sync-auth-user-is-active-or`, `test-identita-digitali-unique-multi-veste`,
  `test-identita-digitali-guard-coerenza`, con T8). Non c'è un giro solo per i pgTAP.

| Tema | Segnalazioni | La più grave, sul modello | Proposta: dove va |
| --- | --- | --- | --- |
| **T1** Lo storico degli indirizzi | S9 | Nessuna modifica fatta dall'app lascia traccia | Qui. **Deciso** (Q7), è il giro 1 (§18) |
| **T2** I permessi delle viste e delle funzioni | S21 (il DML), S37 (`security_invoker`), S40, S51, S58, S68 | `fn_soggetto_primo_documento` e `fn_titoli_iva_non_ammessi_conta` sono `SECURITY DEFINER` con EXECUTE a `PUBLIC` | Qui, giro 2. Il `REVOKE` del DML sulle viste va nel loop dei grant, non in un changeSet a parte (`linee-guida-sql.md` §11.8) |
| **T3** Il cliente e il PDP | S1, S14, S16 (prima metà), S17, S34, S35, S36, S37 (`vw_pdp`); il ritiro di `vw_pdp` (R-BE1) | S1: il subentro lascia un giorno senza cliente sul PDP | **S1 in [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md)** (Q1). Il resto qui. La catena delle istanze resta in [brief-db-catena-istanze-pdp](../work-done/2026/brief-db-catena-istanze-pdp.md) |
| **T4** L'azienda del billing account | S2 ✔︎, S24, S25, S26, S27, S28, S29, S31 ✔︎, S32, S33 | S2: due definizioni di «storia» fanno scegliere i BA sbagliati da controllare | Qui. S27 monta su `vendite.fatture` il guard che ordini, DDT, commesse e resi hanno già: poggia su un pezzo comune già fatto, quindi il fermo allentato del 2026-10-25 lo ammette |
| **T5** Il soggetto: natura, identificativo, ruoli | S4, S20, S30, S38 ✔︎, S41, S42, S43, S52 | S38: passando dalla natura vuota si aggirano i due divieti definitivi del cambio di natura | Qui. Bloccare `soggetti_ruoli.tipo_ruolo_id` (S30) chiude anche S52 e metà di S49 |
| **T6** Lo spegnimento del soggetto e il contatto obbligatorio | S39, S45 | Un soggetto non si spegne: delle nove figlie che bloccano, sette non hanno `attivo` | **Brief nuovo**: è una decisione di modello («che cosa vuol dire spegnere un soggetto»), non una correzione |
| **T7** Indirizzi e contatti | S3 ✔︎, S8, S10, S11, S16 (seconda metà), S19, S46, S47, S48, S49, S50 | S3: un indirizzo libero esce una volta per ogni via del comune. S48: un requisito nuovo blocca la prossima scrittura di chi esiste già | Qui. ⚠️ 2026-11-23: la porta di S50 (`zeroerp.maintenance_indirizzi_dettaglio`) è la **porta 14** di `brief-db-porte-aperte-dalla-sola-guc`: ~~la regola si decide lì (D-C), e D-D propone di applicarla qui, in T7~~ ⚠️ decise da Tid il 2026-11-23: D-C **b**, D-D **a**, la porta la chiude il giro 1 di quel brief, non T7. T7 non tocca `trgfn_indirizzi_dettaglio_protect_update` |
| **T8** Ruoli d'impresa, conti, emittente | S12 ✔︎, S13, S15 (parte), S18, S53, S54, S55, S56, S57; il ritiro di `fn_check_fornitore_attivo` e `fn_guard_fornitore_attivo` (R-BE3); «un predefinito non si blocca» al DB (R-BE4) | S12: `resellers.codice` è NOT NULL e nessuno lo genera. S53: un emittente con fatture si spegne | Qui, salvo S53, che tocca tutte le tabelle di documento che puntano a `soggetti_ruoli`: ~~da decidere se è un tema proprio~~ → lo è, T12 (§17.1) |
| **T9** Gli accessi | S5, S6, S22 (⚠️ tutta, §17.1), S59-S67, R-BE6 | S59: una credenziale rimasta senza vesti resta accesa per sempre. S61: l'ultimo SUPER_ADMIN si sposta senza passare da un guard | **Brief DB nuovo sugli accessi**, che porti anche **R-4** di [piano-be-fe-accessi-credenziale-e-vesti](../work-done/2026/piano-be-fe-accessi-credenziale-e-vesti.md) (la veste revocata), che aspetta un brief DB mai scritto. S67 (lo shop nasce acceso o spento) è la stessa materia di R-4 |
| **T10** I titoli IVA | S44 | Nessuna funzione scrive i movimenti `NOTA_CREDITO`, e niente impedisce di restituire più di quanto la fattura aveva consumato | Qui, oppure col cantiere che porterà le note di credito: ~~da decidere~~ → qui (§17.1). ⚠️ 2026-12-01: in un brief suo, [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md) (§34) |
| **T11** La forma | S15 (i quattro `*_normalize` vuoti), S21 (fasce, `%TYPE`, `CODICE_NON_MODIFICABILE`), ~~S22 (i nomi `_v2`)~~ → in T9 (§17.1) | — | Qui, per ultimo |
| fuori DB | S23 (`scripts/gen_db_docs.py` non mostra i vincoli `EXCLUDE` fra i vincoli) | — | Una correzione dello strumento della doc, quando Tid lo dice |

Già chiuse: **S7** (voluto, la doc è corretta nel giro 0e).

**L'ordine proposto** dei giri che restano qui, per gravità sul modello: T1 (giro 1), T2 (giro 2), T5, T7, T4, T8,
T3, T10, T11. ⚠️ Deciso con T12 dopo T8: §17.1.

**Le tre decisioni aperte**, con la proposta (⚠️ decise il 2026-11-23: §17.1):

| # | Domanda | Proposta |
| --- | --- | --- |
| S4 | Lo stesso codice fiscale su due soggetti con partite IVA diverse è ammesso? | Il difetto c'è comunque: il pre-controllo dei due verbi e l'indice unico dicono due regole diverse. Tid sceglie la regola; il giro T5 porta la seconda sede sulla prima |
| S64 | `ATTIVO` in `script.fn_stato_veste` vuol dire «accesa» o «utilizzabile»? | Resta «accesa», come dice il suo COMMENT, e la lista degli accessi mostra l'utilizzabilità a parte. Si decide nel brief degli accessi (T9) |
| S67 | La veste dello shop nasce accesa (COMMENT di `fn_crea_veste_portale`) o spenta, accesa dalla verifica dell'email (`architettura-multi-face-auth` §8.2)? | Nel brief degli accessi (T9), insieme a R-4: lo shop self-service non c'è ancora |

### 17.1 Decise da Tid — 2026-11-23

* **Le proposte della tabella, tutte accettate**: T2, T4, T5, T7, T8, T11 qui; T3 qui, con S1 in
  [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md); T6 in un brief nuovo; T9 in un brief DB nuovo sugli
  accessi, con R-4 del piano accessi (la veste **non** si tratta qui); S23 fuori DB, quando lo dice Tid. L'ordine è quello
  proposto, con T12 dopo T8: T2 (giro 2), T5, T7, T4, T8, T12, T3, T10, T11.
* **T10, i titoli IVA: qui**, come giro di questa revisione e non col cantiere delle note di credito. ⚠️ Revocato da
  Tid il 2026-12-01 per il solo T10: dopo l'analisi va in
  [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md) (§34).
* **S4: la chiave è la coppia** CF e P.IVA, come l'indice unico `uq_soggetto_idstato_id_fiscale_univoco`. Il giro T5
  allinea il pre-controllo «già presente» di `fn_crea_soggetto_pf` e `fn_crea_soggetto_pg` all'indice. Argomento sul
  modello: i membri di un gruppo IVA hanno la stessa P.IVA e CF diversi.
* **S64, S67**: nel brief degli accessi (T9).
* **S22, i nomi `_v2`: tutta in T9**, non in T11 (Tid, 2026-11-23): sono verbi degli accessi che quel brief riscrive
  per S6 e S65, e due brief sulle stesse funzioni si pestano i piedi. Il rinomino e la sua richiesta al BE le scrive lì.
* **S53 è un tema proprio: T12, lo spegnimento dell'emittente.** La regola di Tid: **un emittente definito non si
  spegne se ha qualunque cosa associata** (un'anagrafica, un documento, un registro, una riga di qualunque tabella che
  lo nomini), non solo le figlie che oggi fermano lo spegnimento. Il giro, prima di costruire, cerca la decisione
  esistente sullo spegnimento dei ruoli (l'automazione ATTIVO, `E_ATTIVO_*`) e dice se la completa o la revoca; censisce
  le tabelle che puntano all'emittente (direttamente o attraverso `soggetti_ruoli`). Viene dopo T8 (Tid, 2026-11-23),
  che tocca gli stessi ruoli d'impresa. Il resto di S53 si divide così: il primo emittente nato spento va con T12; la
  FK mancante di `emittenti_fiscali.valuta_id` va con S29, in T4.
  ⚠️ **T12 prende anche D-T8a-6** (Tid, 2026-11-27, §25.10): `soggetti_ruoli` non ha `attivo`, e «il legame del
  ruolo vuole un ruolo acceso» si decide insieme a che cosa vuol dire un ruolo acceso.
  ⚠️ **T12 prende anche Q-DB-1 e D-U-14** di
  [brief-db-utility-gestite-dall-emittente](../work-done/2026/brief-db-utility-gestite-dall-emittente.md) §12.1 (Tid, 2026-11-28).
  Un'azienda che gestisce utility non si spegne, e il rifiuto `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` dà un rimedio
  sbagliato («spegnere le righe»): la riga non si spegne, ha un `attivo` fisso a `true`. D-U-14 propone di togliere
  quella colonna, così il rifiuto diventa `…_CHILDREN_EXIST`, il cui rimedio è «togliere le righe».
  ⭐ **La proposta di Tid (2026-11-28): un'azienda che ha lavorato non si spegne, si ritira con una data**, come
  le voci di catalogo con `obsoleto_dal` (guida [uso-di-obsoleto](../../guide/uso-di-obsoleto.md)). Da quella data
  non nasce niente di nuovo, e quello che c'è resta valido, congelato a quella data. Completa la regola di sopra, non
  la revoca. Con qualcosa associato non si spegne. `attivo` resta per l'azienda vuota creata per errore. Fatti
  (catalogo dello scratch, 2026-11-28):
  * il block generico risponde già `E_ATTIVO_BLOCK_SI_RITIRA` («si ritira con una data») quando il padre ha
    `obsoleto_dal`: su `emittenti_fiscali` basta la colonna, senza codice nuovo;
  * già oggi un'azienda con anche un solo billing account non si spegne: il collegamento del BA non ha `attivo`, e
    il block conta ogni sua riga. Lo spegnimento funziona solo su un'azienda vuota;
  * il confronto con la data operativa ha un BB, `script.fn_e_obsoleto`. Il rifiuto del nuovo su una voce ritirata
    è `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`, ma è agganciato per relazione: va montato dove serve.

  Le domande per Tid, prima di costruire:
  * **D-T12-1 — che cosa si ferma dalla data**: i clienti nuovi, i billing account, le utility, i preventivi; e i
    documenti nuovi sui clienti che ci sono già?
  * **D-T12-2 — che cosa continua**: incassi delle fatture emesse, note di credito, chiusura dei DDT aperti,
    fatturazione dell'ultimo periodo dei contratti in corso, i job e le distinte.
  * **D-T12-3 — `attivo` dell'azienda**: resta per la sola azienda vuota (proposta), o si ritira anche lui.
  * **D-U-14** (sopra): la colonna `attivo` della riga delle utility si toglie (proposta).
  ⚠️ Vicino da leggere nel giro: [brief-db-block-attivo-e-validita](../work-done/2026/brief-db-block-attivo-e-validita.md) (il block
  e la validità delle figlie, lo stesso trigger; chiuso il 2026-11-28: il block conta anche le figlie scadute).

## 18. Giro 1 — Q7, lo storico continuo di indirizzi, civici e vie (2026-11-23, applicato, pgTAP verdi, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §18, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 19. Giro 2 — T2, i permessi delle viste e delle funzioni (2026-11-23, analisi letta sul catalogo)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §19, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 20. Giro 3 — T5, il soggetto: natura, identificativo, ruoli (2026-11-23, decise da Tid; applicato, pgTAP verdi, committato il 2026-11-24)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §20, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 21. Giro 4 — T7a, gli indirizzi (2026-11-24: decisioni prese, applicato, pgTAP verdi)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §21, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 22. Giro 5 — T7b, i contatti e il catasto (2026-11-25: decisioni prese, scritto e provato sullo scratch)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §22, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 23. Giro 5-bis — il titolo IVA che chiede la partita IVA (2026-11-26: ⚠️ RITIRATO da Tid lo stesso giorno, §23.4)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §23, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 24. Giro 6 — T4, l'azienda del billing account (2026-11-26: decisioni prese, applicato, pgTAP verdi, committato; il passaggio al BE fatto, §26.1)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §24, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 25. T8 — ruoli d'impresa, conti, emittente (2026-11-26: analisi letta sul catalogo; 2026-11-27: tre giri, decisi, applicati, committati)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §25, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 26. Il ritorno del team BE/FE (2026-11-27)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §26, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 27. T12 — lo spegnimento e il ritiro dell'emittente (2026-11-29: analisi letta sul catalogo, decisioni per Tid)

> **Da:** sessione DB (`dev/db-tid`). **A:** Tid. Letto sul catalogo dello scratch (`zeroerp_ruoli`: `pg_constraint`,
> `pg_trigger`, `pg_proc`, `dbops.automazione_attivo_eccezioni`) il 2026-11-29. Nessun changeSet: le proposte aspettano
> le decisioni e il via. Il perimetro è quello di §17.1: S53, la proposta di Tid del 2026-11-28 (il ritiro con una
> data), D-T12-1 … -3, D-U-14 e D-T8a-6.

### 27.1 Le decisioni esistenti che T12 completa

* **Il BLOCK conta ogni figlia, anche scaduta** (D-BV-0 **A**, Tid, 2026-11-28,
  [brief-db-block-attivo-e-validita](../work-done/2026/brief-db-block-attivo-e-validita.md) §4.6). Spegnere vuol dire «non esiste
  più»; per «non lo uso più per il nuovo» c'è il ritiro (guida [uso di obsoleto](../../guide/uso-di-obsoleto.md)). La
  proposta di Tid del 2026-11-28 ne è l'applicazione all'emittente: **la completa, non la revoca**.
* **Il precedente più vicino è il ritiro del conto bancario** (D-RC-1 … -4, Tid, 2026-11-29,
  [brief-db-ritiro-conto-bancario](../work-done/2026/brief-db-ritiro-conto-bancario.md) §3): `obsoleto_dal` sul padre; il ritiro ferma
  ogni uso nuovo, anche quello che passa da un legame già esistente; i legami in corso restano; chi sceglie non
  propone il ritirato. La forma si ricalca. Il perimetro dell'emittente è molto più largo, perché i suoi «usi
  nuovi» sono documenti.
* **Le eccezioni «è storia»** (forma di Q31, 2026-11-10): `documenti.documenti_generati` (la stampa è una fotografia),
  `ui.lista_preset` e `ui.dashboard_preset` (configurazione dell'interfaccia) sono già in
  `dbops.automazione_attivo_eccezioni` verso l'emittente.

### 27.2 Chi nomina l'emittente (struttura, 2026-11-29)

| Come lo nomina | Tabelle | Che cosa fa oggi lo spegnimento |
| --- | --- | --- |
| **FK diretta** su `emittenti_fiscali(id)` o `(soggetto_ruolo_id)`, con un BLOCK generato | `emittenti_fiscali_billing_account`, `emittenti_fiscali_utilities`, `soggetti_titoli_iva`, `config.parameter_overrides`, `user_emittenti_fiscali`, `user_emittente_attivo`, `email_log`, `email_outbox`, `template_documenti`, `template_asset`, `pratiche`, `workflow_definizioni`, `preventivi`, `offerte_commerciali`, `contratti`, `ordini`, `ddt`, `resi`, `magazzini`, `lotti` (di magazzino), `assets` | lo ferma il BLOCK (21 trigger). Il REQUIRE sulle stesse figlie impedisce che nasca qualcosa sotto un'azienda spenta |
| **FK diretta, eccezione «è storia»** | `documenti_generati`, `ui.lista_preset`, `ui.dashboard_preset` | non lo ferma (voluto) |
| **FK diretta senza BLOCK** | `dbops.coda_lavori` (nullable) | non lo ferma |
| **FK verso `soggetti_ruoli`**, non verso l'emittente | `vendite.fatture`, `commesse`, `registri_fatturazione`, `fatturazione_lotti`, `listini`, `fatture_arrotondamenti_scope`, `fatture_fondi_fattura_source`, `event_log`; `pagamenti.vendite_contabili`, `sistemazioni`; `anagrafiche.categorie_clienti_listini` | il BLOCK non le vede. Per sette di loro lo spegnimento è fermato **di riflesso**: fatture, commesse, arrotondamenti e fondi hanno il BA `NOT NULL`, e il collegamento del BA all'azienda non si toglie (`E_BA_COLLEGAMENTO_NON_SI_TOGLIE`); listini, commesse e categorie-listini hanno l'utility `NOT NULL` e una FK composta verso `emittenti_fiscali_utilities` (dal giro delle utility gestite, 2026-11-28), che quindi non si cancella (le fatture e i registri ce l'hanno solo quando l'utility c'è); le sistemazioni nominano una fattura. **Non lo fermano**: `vendite_contabili`, i lotti di fatturazione senza BA (BA e utility nullable), i registri senza utility, `event_log` |
| **Nessuna FK** | `dbops.request_log.emittente_attivo_id`, `vendite.fatture.emittente_snapshot` (JSONB) | log e fotografia: non c'entrano |

⚠️ **S53 è superata in parte.** «Un emittente con fatture si spegne» era vero il 2026-11-22. Con la FK composta verso
l'utility gestita e il collegamento del BA che non si toglie non lo è più: lo spegnimento si ferma, ma per un'altra
riga, e il rifiuto nomina quella (`E_ATTIVO_BLOCK_CHILDREN_ACTIVE` sull'utility, `…_EXIST` sul collegamento). La
guida [emittenti-fiscali](../../guide/emittenti-fiscali.md) §«Che cosa oggi non copre» lo diceva ancora: **guida
indietro**, riscritta in questo passo (2026-11-29).

**Il ritiro, sul catalogo:** `emittenti_fiscali` non ha `obsoleto_dal`. Con la colonna, il BLOCK risponde già
`E_ATTIVO_BLOCK_SI_RITIRA` (riconosce la colonna sul padre, come per il conto), senza codice nuovo. Il guard generico
`dbops.trgfn_child_requires_non_obsolete_parent` prende la **colonna referenziata** fra i suoi argomenti: si monta
anche sulle figlie che nominano l'emittente col `soggetto_ruolo_id`. Il guard **non** si monta sulle tabelle che oggi
puntano a `soggetti_ruoli`: per quelle il padre della FK non è l'emittente.

### 27.3 Le guide

| Guida o nota | Esito |
| --- | --- |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) | **indietro** su S53 (sopra), riscritta. Sul resto **coerente** con lo spegnimento di oggi. Il ritiro la **completa** (§«Spegnere un emittente, non cancellarlo» prenderà «… o ritirarlo») |
| [uso di obsoleto](../../guide/uso-di-obsoleto.md) | **coerente**: è la ricetta. §«Dove è applicato» prenderà l'emittente. ⚠️ La guida parla di «cataloghi»; il conto ha già aperto il caso dell'entità |
| [automazione-db](../../guide/automazione-db.md) | **coerente** (il BLOCK, le eccezioni di storia) |
| [gestione-conti-bancari](../../guide/gestione-conti-bancari.md) | **coerente**: è il precedente, non cambia |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md), [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **coerenti**: «un ruolo acceso» oggi vuol dire «la sua specializzazione è accesa»; D-T12-6 lo scrive |
| [generazione-cliente](../../guide/generazione-cliente.md), [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md), [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md), [gestione-ddt](../../guide/gestione-ddt.md), [gestione-ordini](../../guide/gestione-ordini.md) | **coerenti** oggi; ognuna prenderà una riga sul rifiuto del nuovo quando il giro monta il guard sulle sue tabelle |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md), [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md), [configurazione-e-gestione-parametri](../../guide/configurazione-e-gestione-parametri.md), [contratto-guc-app](../../guide/contratto-guc-app.md), [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md), [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md), [gestione-dei-contatti](../../guide/gestione-dei-contatti.md), [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md) | **coerenti**: nominano gli oggetti per altro (il perimetro, i parametri, la GUC) |
| note [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md), [_chiave-unica-cliente](../../dbzero/anagrafiche/_chiave-unica-cliente.md), [_guard-di-ruolo](../../dbzero/anagrafiche/_guard-di-ruolo.md) | **coerenti**; la prima prenderà il gestore globale che non sta su un'azienda ritirata (D-T12-4) |

### 27.4 Le decisioni — ✅ prese da Tid il 2026-11-29, tutte come proposte

> Tid, 2026-11-29: «procedi come da proposte». Decise D-T12-0 (a), D-T12-1 con -1b (sì), D-T12-2 con -2a (si ferma),
> -2b (non si rinnova), -2c (passa), D-T12-3, D-T12-4 (1) e (2), D-T12-5, D-U-14 (a), D-T12-6. Il piano è in §27.6;
> lo sviluppo parte col via e col range dei numeri.

La regola che le tiene insieme, dalla proposta di Tid: **dalla data di ritiro non nasce niente di nuovo; ciò che è
nato prima arriva in fondo**. Il ritiro si ferma alle **radici** (un rapporto nuovo, un documento d'origine), e lascia
passare le **conseguenze** di ciò che esiste (la bolla dell'ordine, la fattura del periodo, l'incasso, la nota di
credito). Così il guard sta su poche tabelle, e nessun documento deve sapere se è «l'ultimo».

* **D-T12-0 — le FK verso `soggetti_ruoli` passano all'emittente** (prerequisito della regola di §17.1, «qualunque
  cosa associata»). (a) Le undici colonne `emittente_soggetto_ruolo_id` di §27.2 puntano a
  `emittenti_fiscali(soggetto_ruolo_id)`, come già fanno collegamento e utility: l'automazione monta da sola BLOCK e
  REQUIRE, e il guard del ritiro si può montare dove serve. `event_log` (append-only) entra come eccezione «è
  storia»; `coda_lavori` resta fuori (`dbops`, lavori di passaggio). (b) Resta il riflesso di oggi, e la regola si
  scrive come limite per contabili, lotti senza BA e registri senza utility. **Proposta (a)**: oggi la garanzia dipende
  da due vincoli scritti per altro, e una FK che nomina un ruolo qualunque dice meno di quello che il dato è.
  Costo: undici FK (su `fatture` e `vendite_contabili` la `VALIDATE` legge tutta la tabella), i trigger rigenerati da
  `ci_apply`, la richiesta al BE di censire i lettori dei nomi dei vincoli.
* **D-T12-1 — che cosa si ferma dalla data.** Proposta, le radici:
  * un **collegamento nuovo** di un billing account all'azienda, o il cambio d'azienda di un BA verso di lei: niente
    clienti nuovi con un BA nuovo;
  * un'**utility attivata** nuova;
  * i **documenti d'origine**: preventivo, offerta, contratto, ordine, **anche per i clienti che ci sono già** (il
    ritiro è dell'azienda, non del cliente);
  * un **listino** nuovo e una **categoria–listino** nuova (sono le condizioni del vendere nuovo, D-T12-0 (a) serve
    per montarlo);
  * un **magazzino** nuovo.
  * ❓ **D-T12-1b**: un **cliente nuovo (un'istanza, un PDP) sotto un BA che c'è già**. È un rapporto nuovo, e fattura
    senza passare da un contratto: proposta **sì, si ferma**, con un guard a due passi (cliente → BA → collegamento →
    emittente), lo stesso disegno di `trgfn_legame_ruolo_conto_guard_non_ritirato`. Regola del 2: il secondo guard a
    due passi è l'occasione per un BB, da valutare nel giro.
* **D-T12-2 — che cosa continua.** Proposta: tutto ciò che discende da una cosa nata prima. DDT e resi (D-T12-2a qui
  sotto), fatture (anche del periodo dei contratti in corso), note di credito, incassi, contabili, sistemazioni,
  pratiche, job, distinte, i registri (le note di credito di un anno nuovo vogliono il registro dell'anno), i
  parametri, i modelli di stampa, gli operatori assegnati (servono a incassare e rettificare).
  * ❓ **D-T12-2a — la bolla e il reso senza ordine.** La bolla dell'ordine in corso e il reso di una bolla sono
    conseguenze. Una bolla **libera**, senza ordine, è una vendita nuova. Proposta: si ferma, con l'esenzione della
    riga derivata (la colonna di esenzione del guard generico, come per gli articoli). Da verificare nel giro quale
    colonna dice «derivata» su DDT e resi.
  * ❓ **D-T12-2b — il contratto in corso dopo la data.** Fattura fino alla sua scadenza. Il **rinnovo** (tacito o
    esplicito) è un uso nuovo? Proposta: sì, il contratto di un'azienda ritirata non si rinnova.
  * ❓ **D-T12-2c — la fattura manuale** (canale `ADMIN`, senza un documento d'origine). Il catalogo non distingue una
    fattura «conseguenza» da una «radice». Proposta: passa (la nota di credito e la rettifica a mano sono obblighi
    fiscali), e la responsabilità è di chi la scrive a mano.
* **D-T12-3 — `attivo` dell'azienda.** Proposta: **resta**, per la sola azienda vuota (creata per errore), come dice
  la guida «uso di obsoleto» per ogni padre. Il **primo emittente nato spento** (S53) è respinto al COMMIT con
  `E_ATTIVO_PADRE_NON_ATTIVO` sul collegamento predefinito: per il modello è giusto (un'azienda che nasce «non
  esistente» non ha senso, e la predefinita la vuole accesa); il rimedio va scritto nella guida, niente codice.
* **D-T12-4 — il gestore globale.** È il collegamento senza BA, e decide l'azienda dei BA che **nasceranno**: su
  un'azienda ritirata sarebbe una radice. Proposta: (1) il gestore globale non si sposta su un'azienda ritirata (lo dà
  il guard del collegamento di D-T12-1); (2) **un'azienda che ha il gestore globale non si ritira**, neanche con una
  data futura: prima si sposta il gestore. È un controllo sul ritiro, con un codice nuovo da catalogare.
* **D-T12-5 — l'azienda di lavoro.** Un operatore può ancora scegliere un'azienda ritirata come azienda di lavoro
  (`config.fn_imposta_emittente_attivo`): gli serve per incassare e rettificare. Il default che mette l'azienda sulle
  righe nuove (`script.trgfn_default_emittente_fiscale`) non cambia: il rifiuto lo dà il guard della tabella radice.
  Proposta: **invariato**. Chi sceglie un'azienda «per il nuovo» (i picker dei documenti d'origine, D-BE) non propone
  le ritirate.
* **D-U-14 — la colonna `attivo` di `emittenti_fiscali_utilities`**: proposta **(a)**, si toglie col suo `CHECK`
  (brief-db-utility-gestite-dall-emittente §12.1). Con l'utility che non si spegne, il rifiuto diventa
  `E_ATTIVO_BLOCK_CHILDREN_EXIST`; con il ritiro dell'azienda il BLOCK risponde comunque `E_ATTIVO_BLOCK_SI_RITIRA`.
  Le due cose non si sostituiscono: il codice del BLOCK lo sceglie il padre (ha il ritiro) prima della figlia; il
  verso opposto (il REQUIRE generato su `attivo, emittente_soggetto_ruolo_id`) va smontato prima del `DROP COLUMN`
  (§11.5) e lo rimonta `ci_apply`.
* **D-T12-6 — D-T8a-6, «un ruolo acceso».** `soggetti_ruoli` non ha `attivo`: l'«acceso» di un ruolo sta nella sua
  specializzazione. È la stessa domanda di **Q-BE-1** (la sede che dice «la specializzazione del ruolo è accesa»).
  Proposta: si decide **con Q-BE-1**, in un BB solo: acceso = la specializzazione è accesa; utilizzabile per il nuovo
  = accesa **e** non ritirata, dove la specializzazione ha il ritiro (oggi l'emittente, dopo T12). Il legame del ruolo
  col conto (S55c) legge quel BB. Per T12 basta il secondo predicato sull'emittente.

### 27.5 Il giro, se le proposte passano (⚠️ superato dal piano di §27.6)

1. `obsoleto_dal` su `emittenti_fiscali`, col `COMMENT`; il controllo del gestore globale (D-T12-4 (2)).
2. D-T12-0 (a): le undici FK, l'eccezione di `event_log`.
3. Il guard generico sulle radici di D-T12-1 (collegamento, utility, preventivi, offerte, contratti, ordini, listini,
   categorie-listini, magazzini; DDT e resi con l'esenzione); il guard a due passi del cliente (D-T12-1b).
4. D-U-14 (a).
5. pgTAP costruito: un'azienda ritirata con un ordine in corso (la bolla passa, l'ordine nuovo no), con un contratto in
   corso (la fattura del periodo passa), il gestore globale, la data futura, la riapertura (si toglie la data).
6. Guide (emittenti-fiscali, uso di obsoleto, e le righe di §27.3), pagine `manual/`, richiesta al BE/FE (il campo
   «Ritirato dal», i picker «per il nuovo», i codici, il censimento dei lettori dei vincoli rinominati).

**Garanzie ritirate:** nessuna. Il ritiro aggiunge rifiuti e non ne toglie. D-T12-0 (a) **aggiunge** una garanzia («un
emittente spento non è nominato da nessun documento»), D-U-14 toglie una colonna senza lettori (`pg_depend`,
2026-11-28).

### 27.6 Il piano del giro T12 (2026-11-29, dopo le decisioni; aspetta il via)

**Fatti di struttura su cui poggia** (scratch, 2026-11-29):

* le undici FK verso `soggetti_ruoli` hanno nomi propri (`fk_fatture_emittente`, `fk_vendite_contabili_emittente_sr`,
  `fk_sistemazioni_emittente`, `fk_event_log_emittente`, `fk_commesse_emittente`, `fk_listini_emittente_soggetto_ruolo`,
  `fk_registri_fatturazione_emitt`, `fk_fatturazione_lotti_emittente_sr`, `fk_fatture_arrotondamenti_scope_emittente`,
  `fk_fondi_source_emittente`, `fk_categ_cli_listini_emittente`). Quattro sono in `dbops/fk_index_policy.csv`, che
  lavora sul **nome**: la FK nuova riprende lo stesso nome, così la policy e i lettori dei nomi lato BE restano validi.
  Su quattro c'è `ON UPDATE CASCADE`, e la FK nuova lo conserva tabella per tabella. Il padre nuovo,
  `emittenti_fiscali(soggetto_ruolo_id)`, ha il vincolo unico `uq_emittenti_fiscali_ruolo`;
* sullo scratch nessuna riga delle undici tabelle viola la FK nuova (fatto datato: è il controllo da rifare su dbdev
  prima dell'apply, non la ragione della FK);
* il **reso** ha `sorgente_tipo_id NOT NULL`: nasce sempre da un documento, quindi è una conseguenza (D-T12-2) e **non
  prende il guard**. La **bolla** ha `sorgente_tipo_id` nullable: è la colonna di esenzione del guard generico
  (D-T12-2a), come per le righe derivate degli articoli;
* il **contratto** non ha un verbo di rinnovo (nessuna funzione `rinnov|proroga` in `vendite`). Un rinnovo è un
  contratto nuovo, e lo ferma il guard sull'`INSERT`. L'allungamento di `valido_al` di un contratto emesso lo deve
  fermare `trgfn_doc_testata_lock_fuori_bozza`: **da provare** nel pgTAP, non da dare per scontato (D-T12-2b);
* il **cliente** nasce da `anagrafiche.fn_crea_cliente` e nomina il BA (`clienti.billing_account_id NOT NULL`):
  l'emittente sta due passi sopra, BA → collegamento → azienda (D-T12-1b);
* il guard a due passi esistente, `anagrafiche.trgfn_legame_ruolo_conto_guard_non_ritirato` (giro del conto,
  2026-11-29), ha il ponte scritto nel corpo. Quello del cliente è la **seconda occorrenza** dello stesso significato
  («la riga nuova non nasce se il padre del suo ponte è ritirato»): si estrae un BB, e il guard del conto si ritira
  nello stesso giro (regola del 2);
* i lettori di `emittenti_fiscali_utilities.attivo` (`pg_depend`): il REQUIRE generato
  `trg_emittenti_fiscali_utilities_a10_emittenti_fiscali_re_62dfda`, il default, il `NOT NULL`,
  `chk_emittenti_fiscali_utilities_attivo`; nessuna funzione e nessuna vista (`fn_provisiona_dati_di_sviluppo` nomina
  la tabella ma non la colonna). Tre pgTAP la scrivono o la leggono: `anagrafiche/test-fn-lookup-utilities-per-ba`
  (riga 126), `vendite/test-numerazione-guard-coerenza-v1` (riga 120), `vendite/test-parametri-importo-utility-v1`
  (riga 322);
* a catalogo ci sono già `E_ATTIVO_BLOCK_SI_RITIRA` ed `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` (`CONFLITTO_STATO`). Nasce un
  solo codice nuovo, quello del gestore globale.

**I passi.** I numeri si prendono al via da `scripts/prossimo_changeset.py` (oggi il primo libero è `20261128-11`) e
si occupano subito. Ordine dei file = ordine di esecuzione.

* **Fase A — il pgTAP rosso, prima del codice**
  * [x] A1 `db/pgtap/anagrafiche/test-emittente-ritirato-v1.sql`, costruito (fixture proprie, niente popolazione):
    1. la colonna e il BLOCK: un'azienda con un ordine, spenta → `E_ATTIVO_BLOCK_SI_RITIRA`; vuota → si spegne;
    2. le radici: con `obsoleto_dal` passato si rifiutano un collegamento di BA nuovo, il cambio d'azienda di un BA
       verso di lei, un'utility nuova, un preventivo, un'offerta, un contratto, un ordine, un listino, una
       categoria–listino, un magazzino, un cliente nuovo su un BA esistente → `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`;
    3. le conseguenze: la bolla dell'ordine (con la sorgente) passa, la bolla libera no; il reso della bolla passa; la
       fattura del periodo di un contratto in corso passa; la nota di credito passa; una riga esistente avanza di
       stato;
    4. il contratto emesso non allunga `valido_al` (D-T12-2b);
    5. la data futura: fino al giorno prima tutto nasce; la riapertura (si toglie la data) riapre;
    6. il gestore globale: l'azienda che lo ha non si ritira, neanche con una data futura (codice nuovo); il gestore
       non si sposta su un'azienda ritirata;
    7. D-T12-0: le undici FK puntano a `emittenti_fiscali` (per OID, `fn_pgtap_definizione_vincolo`); un'azienda con
       sole contabili non si spegne; `event_log` non ferma lo spegnimento (eccezione);
    8. D-U-14: `emittenti_fiscali_utilities` non ha `attivo`; lo spegnimento di un'azienda con utility risponde
       `…_CHILDREN_EXIST` (senza ritiro) o `…_SI_RITIRA` (col ritiro).
  * [x] A2 il test gira **rosso sui suoi motivi** sullo scratch (`scripts/prova_changeset.py --pgtap`, senza i changeSet).
* **Fase B — la colonna e il catalogo** (`00_schema`, `70_dati_sistema` o `80_data` secondo dove stanno i due seed)
  * [x] B1 `00_schema/anagrafiche/…-alter-emittenti-fiscali-add-obsoleto-dal`: `obsoleto_dal date NULL`, `COMMENT` al
    presente.
  * [x] B2 il codice `E_EMITTENTE_RITIRO_GESTORE_GLOBALE` (`CONFLITTO_STATO`) nel CSV dei codici e il suo messaggio
    («Prima di ritirare l'azienda, sposta il gestore globale su un'altra»), col campo sulla data; i CSV contati dopo
    l'ultima modifica.
  * [x] B3 la riga di `vendite.event_log.emittente_soggetto_ruolo_id` nel seed di
    `dbops.automazione_attivo_eccezioni` (`20260925-49`, il CSV), motivo «registro append-only: storia, non un figlio
    vivo».
* **Fase C — D-T12-0, le FK** (`00_schema`, un file per schema: `vendite`, `pagamenti`, `anagrafiche`)
  * [x] C1 per ogni tabella: `DROP CONSTRAINT` della FK verso `soggetti_ruoli`, `ADD CONSTRAINT` con lo **stesso
    nome** verso `emittenti_fiscali(soggetto_ruolo_id)`, la stessa azione su `UPDATE`, `NOT VALID`, poi `VALIDATE` nello
    stesso changeSet (le righe ci sono già; nessun seed le scrive dopo).
  * [x] C2 per Tid, prima dell'apply su dbdev: la query di controllo delle righe orfane, tabella per tabella (nel
    commento di testa del changeSet).
  * [x] C3 i BLOCK e i REQUIRE nuovi li genera l'automazione ATTIVO (`ci_apply`, o la corsa notturna su dbdev): nessun
    `CREATE TRIGGER` a mano (§11.5). La policy degli indici FK resta valida per nome; si verifica che le sette righe
    senza voce non chiedano un indice nuovo (`apply_fk_index_policy`, `90_end`).
* **Fase D — il BB a due passi e i guard del ritiro** (`20_code`)
  * [x] D1 il BB `dbops.trgfn_child_requires_non_obsolete_via_ponte`: argomenti dal `CREATE TRIGGER` (colonna della
    figlia; tabella ponte e la sua chiave; colonna del ponte verso il padre; padre e colonna referenziata; colonna della
    data), stesso predicato (`script.fn_e_obsoleto`) e stesso codice del guard generico, `UPDATE` che conta solo il
    cambio della colonna; argomenti sbagliati → `E_TRIGGER_ARGOMENTI_INVALIDI`. Il contesto dell'errore tiene le chiavi
    del guard del conto (`parent_table`, `ref_col`, `ref_val`, `obsoleto_dal`, `campo`, il bersaglio sul padre) e
    `legame_id` diventa `ponte_id`.
  * [x] D2 il guard del conto si ritira: mandati SEPA e canali d'incasso rimontati sul BB (`DROP TRIGGER IF EXISTS` +
    `CREATE TRIGGER` con lo stesso nome), `DROP FUNCTION anagrafiche.trgfn_legame_ruolo_conto_guard_non_ritirato`.
    `test-conto-bancario-ritirato-v1` deve restare verde, a parte l'eventuale chiave `legame_id` (da adeguare).
  * [x] D3 il BB montato su `anagrafiche.clienti` (`billing_account_id` → `emittenti_fiscali_billing_account` →
    `emittenti_fiscali.obsoleto_dal`).
  * [x] D4 il guard generico `dbops.trgfn_child_requires_non_obsolete_parent` montato sulle radici, una riga
    `CREATE TRIGGER` per relazione, un file per schema:
    * `anagrafiche`: `emittenti_fiscali_billing_account`, `emittenti_fiscali_utilities`, `categorie_clienti_listini`
      (colonna `emittente_soggetto_ruolo_id`, referenziata `soggetto_ruolo_id`);
    * `vendite`: `preventivi`, `offerte_commerciali`, `contratti`, `ordini` (`emittente_fiscale_id`, referenziata
      `id`); `listini` (`emittente_soggetto_ruolo_id`); `ddt` con l'esenzione `sorgente_tipo_id`;
    * `magazzino`: `magazzini`.
    Il gestore globale che si sposta su un'azienda ritirata lo ferma il guard sul collegamento (`UPDATE OF
    emittente_soggetto_ruolo_id`).
  * [x] D5 `anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore` su `emittenti_fiscali`, `BEFORE INSERT OR UPDATE
    OF obsoleto_dal`: un'azienda col collegamento `is_default` non riceve una data di ritiro →
    `E_EMITTENTE_RITIRO_GESTORE_GLOBALE`, bersaglio sulla data.
  * [x] D6 il controllo dei verbi «per il nuovo» che scelgono un'azienda: `script.fn_get_ba_nuovo_emittente_sr_id`
    (il BA nuovo nasce sull'azienda di chi agisce, poi sulla predefinita: su un'azienda ritirata lo ferma D4, e il
    corpo non cambia; si legge e si scrive l'esito). `config.fn_imposta_emittente_attivo` invariato (D-T12-5).
* **Fase E — D-U-14** (`20_code`, poi `00_schema`)
  * [x] E1 un changeSet che fa una cosa sola: `DROP TRIGGER IF EXISTS` del REQUIRE generato su
    `emittenti_fiscali_utilities` (§11.5; lo rimonta `ci_apply` senza la colonna).
  * [x] E2 `ALTER TABLE … DROP CONSTRAINT chk_emittenti_fiscali_utilities_attivo, DROP COLUMN attivo`.
  * [x] E3 i tre pgTAP che la nominano, adeguati (righe 126, 120, 322 citate sopra).
* **Fase F — la prova sullo scratch** (`scripts/prova_changeset.py` con tutti i file, nell'ordine)
  * [x] F1 il test nuovo: rosso senza, verde con.
  * [x] F2 verdi senza e con, uguali: `test-conto-bancario-ritirato-v1`, `test-conti-bancari-forma-e-legami-v1`,
    `pagamenti/test-enti-incasso-conto-incasso`, `pagamenti/test-enti-incasso-psp`, `test-fn-crea-emittente-fiscale-v1`,
    `test-fn-utilities-emittente-v1`, `test-fn-lookup-utilities-per-ba`, `test-ba-cambio-emittente-storia-v1`,
    `vendite/test-parametri-importo-utility-v1`, `vendite/test-numerazione-guard-coerenza-v1`,
    `script/test-trgfn-default-emittente-fiscale-v1`, i presidi `dbops/test-bersaglio-guard-attivo-v1`,
    `test-riferimenti-morti-v1`, `test-vw-bersagli-non-dichiarati`, `test-punti-canale-campo-v1`,
    `test-vw-codici-errore-motivo-nominato`; più i test di DDT, ordini, contratti e clienti che
    `grep -l` trova sulle tabelle montate in D4.
  * [x] F3 i guardrail: forme dei changeSet, COMMENT al presente, `runOnChange`, DDL su trigger dell'automazione,
    testo di catalogo dei pgTAP; `scripts/guide_coinvolte.py --base` sul diff.
* **Fase G — la documentazione**
  * [x] G1 guide: [emittenti-fiscali](../../guide/emittenti-fiscali.md) (§«Spegnere un emittente» diventa «spegnere o
    ritirare»; il gestore globale; tolto il limite di §«Che cosa oggi non copre»; tabella dei codici),
    [uso di obsoleto](../../guide/uso-di-obsoleto.md) (§«Dove è applicato»: l'emittente, le nove relazioni, il BB a due
    passi al posto del guard del conto), [automazione-db](../../guide/automazione-db.md) (l'eccezione di `event_log`),
    [gestione-conti-bancari](../../guide/gestione-conti-bancari.md) (il guard dei mandati è il BB),
    [generazione-cliente](../../guide/generazione-cliente.md) (il cliente nuovo su un'azienda ritirata),
    [gestione-ddt](../../guide/gestione-ddt.md) e [gestione-ordini](../../guide/gestione-ordini.md) (il rifiuto),
    la nota [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md) (il gestore);
    data di revisione su ognuna.
  * [x] G2 pagine `manual/` del BB, del guard del gestore, di `emittenti_fiscali`, `emittenti_fiscali_utilities`, e
    delle tabelle che prendono il guard.
* **Fase H — Tid**
  * [x] H1 apply su scratch e dbdev (prima, su dbdev, la query di C2), pgTAP del giro col runner: verdi (Tid, 2026-11-29).
  * [x] H2 baseline B-7 (2026-11-29). Il confronto di Tid su dbdev: 213 codici, nessun accumulo, nessun ristretto, un
    rientrato, `E_EMITTENTE_DEFAULT_SINGLETON` (era `PARAMETRO`), che non è di T12 ma di Q-BE-5 (§26.4.1). T12 non
    tocca nessuna riga: `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` resta nelle sue famiglie anche col BB a due passi, e i
    due codici nuovi non hanno famiglie da presidiare. La riga rientrata si è tolta a mano, la sola (non
    `--update`); il confronto sullo scratch: 212 codici, zero accumuli, zero ristretti, zero rientrati.
  * [x] H3 doc auto-generata rigenerata (Tid, 2026-11-29).
  * [x] H4 commit (2026-11-29).
* **Fase I — la richiesta al team BE/FE** (si scrive in §27.7 col giro)
  * [x] I1 il campo «Ritirato dal» nel drawer dell'emittente; il gestore globale che lo spegne col motivo.
  * [x] I2 i picker dell'azienda «per il nuovo» (documenti d'origine, BA, utility) senza le ritirate
    (`includi_obsoleti = false`); la scelta dell'azienda di lavoro invariata.
  * [x] I3 i codici: `E_EMITTENTE_RITIRO_GESTORE_GLOBALE` (nuovo), `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` sulle tabelle
    di D3-D4, `E_ATTIVO_BLOCK_SI_RITIRA` sullo spegnimento; Q-DB-1 chiusa (il rimedio giusto nel drawer).
  * [x] I4 **censisci i lettori** di `emittenti_fiscali_utilities.attivo` (proiezioni, liste, test) e della chiave
    `legame_id` nel contesto del rifiuto del conto ritirato, che diventa `ponte_id`.
  * [x] I5 le FK di D-T12-0 hanno lo stesso nome: si conferma che nessuna traduzione dipende dalla tabella puntata.

**Garanzie ritirate:** «`emittenti_fiscali_utilities` ha una colonna `attivo`, sempre vera» (lettori DB: solo il
REQUIRE generato e tre pgTAP; lato BE: I4). La chiave `legame_id` nel contesto del rifiuto del conto (I4). Nessun'altra:
il resto del giro aggiunge rifiuti e una garanzia («un emittente spento non è nominato da nessun documento»).

#### 27.6.1 Che cosa è scritto (2026-11-29: provato sullo scratch, applicato da Tid, pgTAP verdi, doc rigenerata)

Le voci A-G e I sopra sono scritte e provate sullo scratch; l'apply, i pgTAP verdi col runner e la doc auto-generata
sono di Tid (2026-11-29). I tre rossi «per costruzione» del test nuovo (4, 19, 24: i CSV) e i 10-11 del presidio del
proprietario (da owner) sono verdi dopo l'apply. Committato (H4).

| File | Che cosa |
| --- | --- |
| `00_schema/anagrafiche/20261128-11` | `emittenti_fiscali.obsoleto_dal date NULL`, `COMMENT` (B1) |
| `00_schema/vendite/20261128-12`, `00_schema/pagamenti/20261128-13`, `00_schema/anagrafiche/20261128-14` | le undici FK verso `emittenti_fiscali(soggetto_ruolo_id)`, stessi nomi, `NOT VALID` + `VALIDATE`; nel commento di testa la query delle righe orfane per dbdev (C1, C2) |
| `00_schema/anagrafiche/20261128-15` | il REQUIRE generato sull'utility, smontato per funzione e argomenti (E1) |
| `00_schema/anagrafiche/20261128-16` | `emittenti_fiscali_utilities`: via `attivo` e il suo `CHECK`, senza `CASCADE` (E2) |
| `20_code/dbops/20261128-17 … -19` | il BB a due passi: la grammatica `dbops.fn_trigger_ponte_argomenti`, la lettura `SECURITY DEFINER` `dbops.fn_trigger_padre_stato_via_ponte`, la funzione trigger `dbops.trgfn_child_requires_non_obsolete_via_ponte` (D1) |
| `20_code/pagamenti/20261128-20`, `20_code/anagrafiche/20261128-21` | mandati e canali sul BB, stessi nomi; `anagrafiche.trgfn_legame_ruolo_conto_guard_non_ritirato` ritirata (D2) |
| `20_code/anagrafiche/20261128-22` | il BB sul cliente: BA → collegamento → azienda (D3) |
| `20_code/anagrafiche/20261128-23`, `20_code/vendite/20261128-24`, `20_code/magazzino/20261128-25` | il guard generico sulle dieci radici; la bolla con l'esenzione `sorgente_tipo_id` (D4) |
| `20_code/anagrafiche/20261128-26` | `anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore`, sull'azienda e sul collegamento (D5) |
| `20_code/vendite/20261128-27` | `vendite.trgfn_contratti_guard_rinnovo_emittente_ritirato`: la scadenza non si allunga (D-T12-2b, nato dalla prova: §27.6.2) |
| CSV | `codici_errore` e `messaggi_errore`: `E_EMITTENTE_RITIRO_GESTORE_GLOBALE` (id 1573) ed `E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA` (id 1574); `automazione_attivo_eccezioni`: `vendite.event_log` (B2, B3). Campi contati dopo l'ultima modifica, nessun id doppio |
| pgTAP nuovo | `anagrafiche/test-emittente-ritirato-v1.sql`, plan 27 |
| pgTAP adeguati | `anagrafiche/test-conto-bancario-ritirato-v1` (test 3: il BB), `dbops/test-guard-attivo-occhi-del-proprietario-v1` (plan 9 → 12: la TEMP dell'app e il presidio del proprietario per il BB), e i cinque che scrivevano o leggevano `attivo` dell'utility: `anagrafiche/test-fn-lookup-utilities-per-ba`, `vendite/test-numerazione-guard-coerenza-v1`, `vendite/test-parametri-importo-utility-v1` (test 18 riscritto), `config/test-stati-doc-fiscale-congela-fiscale`, `vendite/test-ricalcola-totali-fattura-arrotondamento`, `config/test-utilities-tipi-ruolo-guard-uscita-ef-v1`; un commento in `vendite/test-commesse-emittente-invariante-v1` |
| guide e note | [emittenti-fiscali](../../guide/emittenti-fiscali.md), [uso di obsoleto](../../guide/uso-di-obsoleto.md), [automazione-db](../../guide/automazione-db.md), [gestione-conti-bancari](../../guide/gestione-conti-bancari.md), [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md), [generazione-cliente](../../guide/generazione-cliente.md), [gestione-ddt](../../guide/gestione-ddt.md), [gestione-ordini](../../guide/gestione-ordini.md), [gestione-contratti](../../guide/gestione-contratti.md), la nota [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md) |
| pagine `manual/` | nuove: `dbops/trgfn_child_requires_non_obsolete_via_ponte`, `anagrafiche/trgfn_emittenti_fiscali_guard_ritiro_gestore`, `vendite/trgfn_contratti_guard_rinnovo_emittente_ritirato`; aggiornate: `anagrafiche/emittenti_fiscali`, `anagrafiche/emittenti_fiscali_utilities`, `anagrafiche/conti_bancari`, `dbops/trgfn_child_requires_non_obsolete_parent` |

#### 27.6.2 Che cosa ha trovato la prova (2026-11-29, `scripts/prova_changeset.py`, scratch)

* **Il test nuovo:** senza i changeSet 0 ok, interrotto (la colonna non c'è); con 24/27. I tre rossi sono **per
  costruzione**: la prova non carica i CSV di `80_data`, e il 4 (l'eccezione di `event_log`), il 19 e il 24 (le
  frasi dei due codici nuovi, che escono come `[MESSAGGIO NON DEFINITO: …]` col codice giusto) lo dicono. Verdi
  dopo l'apply.
* **Il 19 era un difetto vero**, e ha cambiato il giro: un contratto `ATTIVO` allungava `valido_al` senza che niente
  lo fermasse. Il piano contava sul lucchetto della testata fuori bozza, che la scadenza non la blocca (accorciarla
  deve restare possibile: cessazione e successione). D-T12-2b («non si rinnova») non era garantito: nasce
  `20261128-27`, numero preso subito dopo il range.
* **Il 25 aveva l'atteso sbagliato.** Con `obsoleto_dal` sull'azienda il BLOCK sceglie il codice guardando il
  padre prima della figlia, e risponde sempre `E_ATTIVO_BLOCK_SI_RITIRA`: D-U-14 non porta mai a `…_CHILDREN_EXIST`
  sull'emittente. Il §27.4 lo diceva già («con il ritiro dell'azienda il BLOCK risponde comunque `SI_RITIRA`»); il
  test ora lo asserisce.
* ⚠️ **Il censimento dei lettori di `attivo` dell'utility fatto su `pg_depend` era cieco** (2026-11-28 e §27.6):
  le funzioni PL/pgSQL non registrano le colonne che leggono. Rifatto sui corpi (`prosrc`), nessuna funzione del
  database la legge; ma due pgTAP la scrivevano, e un commento diceva il falso («`fn_ricalcola_totali_fattura`
  filtra su `attivo`»). Li ha trovati la regressione, non il censimento. Lezione: il censimento di una colonna si
  fa su `pg_depend` **e** sui corpi PL/pgSQL.
* **La regressione:** 133 pgTAP (i 112 che scrivono direttamente le undici tabelle, quelli del piano, i presidi
  trasversali), senza e con. 129 uguali; i due che scrivevano `attivo` dell'utility, corretti e riprovati (24 test
  della seconda corsa, uguali); `dbops/test-automazione-attivo-senza-filtro-nome-v1` test 1 rosso **per
  costruzione** («ogni FK verso un padre con `attivo` è legata»: le FK nuove si legano alla passata
  dell'automazione, che la prova non esegue) — su dbdev resta rosso fino alla corsa notturna, in CI è verde perché
  `ci_apply` gira; `vendite/test-commesse-emittente-invariante-v1` non lanciato dalla prova (comincia con un `DO`
  fuori transazione): la sua azienda estranea è un emittente vero, la FK nuova la accetta.
* **Il presidio del proprietario:** i test 10-11 sono rossi da owner per costruzione, come i fratelli 6-8 (la TEMP è
  dell'owner, e la lettura la accetta): si vedono come app. Il 12 è verde.
* **I guardrail** sui diciassette file: forme dei changeSet, COMMENT al presente, `runOnChange`, DDL sui trigger
  dell'automazione, preCondition sul seed, GRANT ai batch, letterali SQL: puliti. pgTAP: preambolo e testo di
  catalogo puliti.
* Su dbdev, prima dell'apply, la query delle righe orfane (nel commento di `-12 … -14`): sullo scratch zero righe.

* ⚠️ **Due rossi fuori dalla regressione, dalla baseline dello scratch** (Tid, 2026-11-29, dopo l'apply). Le
  undici FK passate a `emittenti_fiscali` portano sull'emittente anche `vendite.registri_fatturazione`, e
  l'azienda di `fn_crea_emittente_fiscale` nasce coi suoi registri: non si spegne più, si ritira.
  `vendite/test-registri-per-emittente-v1` test 6 ora asserisce `E_ATTIVO_BLOCK_SI_RITIRA` (il ramo B resta
  asserito da `script/test-fn-check-registro-disattivabile-v1` e `dbops/test-automazione-attivo-senza-filtro-nome-v1`).
  `ui/test-fn-preset-di-base-v1` test 7 prova l'azienda **ritirata**, che applica ancora il suo preset (scelta di
  Tid): «azienda spenta col suo preset» il modello non la raggiunge più per un'azienda vera, e il filtro su
  `ef.attivo` di `ui.fn_preset_di_base` resta senza un test qui. Guida configurazione-liste aggiornata (il preset
  dell'azienda ritirata vale). Verdi sullo scratch col runner.

#### 27.6.3 Le guide (`scripts/guide_coinvolte.py` sui file del giro, 2026-11-29)

Indietro e aggiornate nel giro: emittenti-fiscali, uso di obsoleto, automazione-db, gestione-conti-bancari,
gestione-dei-pagamenti, generazione-cliente, gestione-ddt, gestione-ordini, gestione-contratti, la nota
_emittente-del-billing-account. **Coerenti** le altre restituite (fatturazione, processi pgAgent, istanze utility,
soggetti e ruoli, commesse, listini, numerazione, risorse umane, messaggi d'errore, parametri, permessi,
multi-face, GUC, IVA, liste, storicizzazione, catasto, indirizzi, contatti, offerte, preventivi, pgTAP e le altre
con un oggetto in comune): nominano le tabelle toccate per altro (le colonne, i documenti, il perimetro), e nessuna
descrive la FK dell'azienda, `attivo` dell'utility o lo spegnimento dell'emittente. Le note `_chiave-unica-cliente`,
`_guard-di-ruolo` e le altre di `anagrafiche`: coerenti. La doc `backend/` che nomina `attivo` dell'utility
(`api_emittenti_fiscali.md`, `api_listini.md`) va al team BE/FE (§27.7, punto 4).

⚠️ Fuori dal giro: nel working tree ci sono sette pgTAP modificati da un'altra sessione
(`create-soggetto-bank-branches`, `test-fn-is-super-admin-operatore-only`, `test-fn-resolve-regression-operatore`,
due di `offerte_commerciali`, `test-registro-forma-numero-immutabile-v1`): non sono di T12, e il commit del giro non
li prende.

### 27.7 La richiesta al team BE/FE (aperta il 2026-11-29: il DB è applicato)

1. **Il ritiro dell'azienda nel drawer dell'emittente**: il campo «Ritirato dal» (`obsoleto_dal`, una data,
   vuota = in uso), che si scrive e si toglie con il permesso con cui oggi si modifica l'emittente (l'app scrive
   la tabella direttamente). Lo spegnimento di un'azienda in uso risponde `E_ATTIVO_BLOCK_SI_RITIRA`, col campo
   sulla data: il drawer accende il campo «Ritirato dal», non «Attivo». Q-DB-1 di
   brief-db-utility-gestite-dall-emittente è chiusa così.
2. **I picker dell'azienda «per il nuovo»** (l'azienda di un documento d'origine, di un BA, di un'utility, la
   «Rendi predefinita» del gestore globale) non propongono le aziende ritirate (`includi_obsoleti = false`, o il
   filtro con la data operativa). La scelta dell'azienda di lavoro (`config.fn_imposta_emittente_attivo`) resta
   invariata: serve a incassare e rettificare.
3. **I codici**: `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` (409) sulle tabelle radice (collegamento del BA, utility,
   categoria–listino, cliente, preventivo, offerta, contratto, ordine, listino, magazzino, bolla senza origine), col
   bersaglio sull'azienda e il campo della colonna dell'azienda; `E_EMITTENTE_RITIRO_GESTORE_GLOBALE` (nuovo, 409,
   campo `obsoleto_dal` sull'azienda o `emittente_soggetto_ruolo_id` sul collegamento);
   `E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA` (nuovo, 409, campo `valido_al`). Le frasi stanno nel catalogo.
4. **Censisci i lettori** di `anagrafiche.emittenti_fiscali_utilities.attivo` (la colonna non c'è più: proiezioni,
   repository, serializer, liste, test; noti: `api_emittenti_fiscali.md`, `api_listini.md`), di chi conta su «lo
   spegnimento di un'azienda in uso risponde `…_CHILDREN_ACTIVE` o `…_CHILDREN_EXIST`» (ora `…_SI_RITIRA`), e della
   chiave `legame_id` nel contesto del rifiuto del conto ritirato su mandati e canali, che diventa `ponte_id`
   (accanto a `ponte_tabella`).
5. **Le undici FK** di D-T12-0 hanno lo stesso nome: si conferma che nessuna traduzione dei vincoli dipende dalla
   tabella puntata (attesi: nessuna).

Chi cambia per primo: il DB. Fino al giro BE/FE il ritiro si scrive solo da SQL.

### 27.8 Il giro BE/FE di T12 e di §26.4.2 (2026-11-29: fatto, provato e committato su `dev/backend-tid`)

> **Da:** team BE/FE (`dev/backend-tid`), col via di Tid (2026-11-29, «procedi come da proposta»). Indici dei building
> block BE e FE letti per intero; `scripts/guide_coinvolte.py` sugli oggetti e poi sul diff.

#### 27.8.1 Che cosa è scritto, richiesta per richiesta

| Richiesta | Esito |
| --- | --- |
| §27.7 (1), il ritiro nel drawer | **Fatto.** `obsoleto_dal` nel contratto della PATCH (`EMITTENTE_UPDATE_ALLOWED`, data validata dal service: una data malformata è un 400 sul campo, `null` toglie il ritiro); `obsoleto_dal` e `ritirato` (`script.fn_e_obsoleto`, alla data operativa) in lista e dettaglio, come per il conto bancario. Nel drawer (`EmittenteFiscaleDrawer.vue`, solo in modifica) il campo «Ritirato dal» accanto ad «Attivo», col tag «Ritirata» e la frase di che cosa si ferma e che cosa continua. Lo spegnimento rifiutato (`E_ATTIVO_BLOCK_SI_RITIRA`, campo `obsoleto_dal`) accende in rosso il campo accanto all'interruttore: il gesto «porta lo sguardo al campo» dell'articolo (`portaAlRitiro`) qui non serve, e non se ne fa una seconda copia |
| §27.7 (2), i picker «per il nuovo» | **Fatto, dove c'è una scelta.** Il lookup `GET /amm-software/lookup/emittenti-fiscali/` porta `obsoleto_dal` e `ritirato` per riga e **continua a elencare anche le ritirate**: lo legge `useEmittenteFiscaleField` per dare il nome all'azienda di lavoro (che resta sceglibile, D-T12-5) e lo leggono i filtri e l'assegnazione degli operatori, che sono conseguenze. L'unico picker che elenca aziende per una **radice** è quello della categoria–listino (`CategoriaClienteListinoDrawer.vue`): in creazione toglie le ritirate, in modifica il campo è fermo e resta intero. Documenti d'origine, magazzino e listino prendono l'azienda di lavoro dalla sessione (campo in sola lettura dal 2026-09-02): non c'è un picker da filtrare, e il rifiuto lo dà il DB. Il BA nuovo prende l'azienda da `script.fn_get_ba_nuovo_emittente_sr_id`, senza picker. Utility: `can_attivare` è falso sull'azienda ritirata oggi, e la scheda lo dice con un avviso. «Rendi predefinita»: spento col motivo quando l'azienda ha una data di ritiro, anche futura (nuovo nel riepilogo: `emittente_con_data_ritiro`; il predicato è quello del guard, `obsoleto_dal IS NOT NULL`, e il DB resta l'autorità) |
| §27.7 (3), i codici | **Fatto.** `E_EMITTENTE_RITIRO_GESTORE_GLOBALE` ed `E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA`: policy rigenerate (`genera_error_policies`, diff con i soli due codici; `--check` allineato) e ripiego senza segnaposto in `error_messages_fallback.py`. `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` ed `E_ATTIVO_BLOCK_SI_RITIRA` erano già registrati |
| §27.7 (4), i lettori | **Censiti.** `emittenti_fiscali_utilities.attivo`: nessun lettore BE o FE della colonna. Restava una voce morta, la traduzione di `chk_emittenti_fiscali_utilities_attivo` nel service (tolta), due commenti e la doc `api_emittenti_fiscali.md` §6.0 (riscritti). `api_listini.md` nomina solo `listini_tipologie_utilities.attivo`, che non c'entra. Una PATCH con `attivo` resta un 400 del contratto (`test_attivo_rifiutato`, verde). `…_CHILDREN_ACTIVE`/`…_EXIST` sullo spegnimento dell'emittente: nessun lettore (gli altri lettori sono di magazzino, ubicazioni e lotti). `legame_id` nel contesto del rifiuto del conto: nessun lettore (le occorrenze del nome sono alias SQL dei test e un parametro della distinta) |
| §27.7 (5), le FK con lo stesso nome | **Confermato:** nessuna traduzione dei vincoli dipende dalla tabella puntata |
| §26.4.2 (1), Q-BE-2 | **Nessun codice**, come atteso. Il test `test_group_attivita_parametri_importo_db.py` non prende i due casi col NULL (la richiesta diceva «se serve»): resta coperto dal pgTAP `test-parametri-importo-utility-v1` (21-24) |
| §26.4.2 (2), Q-BE-5 | **Fatto.** Tolte da `it.json` ed `en.json` le chiavi `amministrazione.emittenti_fiscali.ba_blocco.con_storia` e `.default_singleton`; nessun lettore di `reason_key` nel contesto di `E_BA_EMITTENTE_CON_STORIA`. `scripts/check_i18n_keys.py`: pulito (nessuna chiave emessa dal DB irrisolvibile, parità it/en) |

File: `anagrafiche/db/emittenti_fiscali_repository.py`, `anagrafiche/services/emittenti_fiscali_service.py`,
`anagrafiche/api/views_emittenti_fiscali.py` (schema OpenAPI della PATCH e del riepilogo),
`amm_software/db/amm_software_repository.py`, `core/services/error_policies_generated.py`,
`core/services/error_messages_fallback.py`; il test nuovo `anagrafiche/tests/db/test_emittente_ritiro_db.py`; FE
`EmittenteFiscaleDrawer.vue`, `EmittenteFiscaleBillingAccountTab.vue`, `EmittenteFiscaleUtilitiesDrawer.vue`,
`EmittenteFiscaleUtilitiesTab.vue`, `CategoriaClienteListinoDrawer.vue`, `stores/emittentiFiscaliBA.js`,
`EmittentiFiscaliListView.vue`, i due `locales`; doc `backend/anagrafiche/manual/api_emittenti_fiscali.md`.

#### 27.8.2 Le prove

* `test_emittente_ritiro_db` (sul DB vero, mondo costruito: due aziende, il gestore globale spostato sulla seconda,
  date dal DB): 7/7 — ritiro e riapertura (dettaglio, lista cercata per codice e lookup), ritiro programmato (non ritira oggi, spegne già
  «Rendi predefinita»), `can_attivare` prima e dopo, data malformata, i due rifiuti del gestore globale (entrambi
  `E_EMITTENTE_RITIRO_GESTORE_GLOBALE`), lo spegnimento di un'azienda in uso (`E_ATTIVO_BLOCK_SI_RITIRA`), il
  riepilogo di un ruolo senza azienda (`None`, poi 404: la query del riepilogo ora parte dall'azienda e senza di lei
  non torna righe, dove prima c'era un `assert`; rosso col codice di prima, provato in revisione).
* I moduli di test dei file toccati e di chi li chiama (emittenti, lookup, riepilogo, catalogo errori): 239 verdi,
  1 saltato già prima. mypy a cricchetto: nessun rilievo nuovo. Vitest dell'area `amministrazione`: 116/116, più
  `core/i18n.spec.js`. Tre spec nuovi, scritti in revisione, ciascuno rosso con la sua rottura provata:
  `CategoriaClienteListinoDrawer.spec.js` (la ritirata non si propone in creazione, resta in modifica),
  `EmittenteFiscaleDrawer.spec.js` (`obsoleto_dal` nella PATCH come `'YYYY-MM-DD'`, `null` quando si toglie,
  uguale se non si tocca, assente in creazione), `EmittenteFiscaleBillingAccountTab.spec.js` (con lo store vero:
  «Rendi predefinita» spento col motivo da `emittente_con_data_ritiro`, senza il motivo sulla predefinita). eslint sui file FE: pulito. `ruff` (quello dell'ambiente del pre-commit) sui file Python: pulito.
  In revisione: 1100 test di `anagrafiche`, `amm_software` e dei due moduli `core` vicini, verdi sul DB vero.
* Guide (`guide_coinvolte.py` sul diff; l'elenco è largo perché policy, ripieghi e `locales` nominano centinaia di
  oggetti): [emittenti-fiscali](../../guide/emittenti-fiscali.md) **indietro** su una riga («Rendi predefinita»
  spento anche sull'azienda con la data di ritiro), aggiornata; sul resto **coerente** (che cosa si ferma, che cosa
  continua, il gestore globale). [uso di obsoleto](../../guide/uso-di-obsoleto.md) **coerente**. Le altre restituite
  nominano gli oggetti per altro (i codici del catalogo, le chiavi dei `locales`): **coerenti**.

#### 27.8.3 Il collaudo a video (Tid)

Sul backend di sviluppo serve prima il `kill -HUP` del master di gunicorn (niente autoreload).

1. Amm. Software → Emittenti fiscali, un'azienda in uso: togliere «Attivo» e salvare → rifiutato, «Ritirato dal» in
   rosso, il toast dice di ritirarla.
2. Scrivere una data futura in «Ritirato dal» e salvare → nessun tag; «Vedi billing account»: «Rendi predefinita»
   spento con la frase sotto.
3. Data di oggi → tag «Ritirata»; «Gestisci utilities»: l'avviso, e nessuna utility attivabile; nuova
   categoria–listino: l'azienda non è fra quelle proposte.
4. Sull'azienda del gestore globale scrivere una data → rifiutato (`E_EMITTENTE_RITIRO_GESTORE_GLOBALE`), campo in
   rosso.
5. Togliere la data → l'azienda torna in uso.

#### 27.8.4 Richiesta al prossimo giro DB: la colonna «Ritirato dal» nella lista degli emittenti (Tid, 2026-11-29: sì)

> Era una proposta del team BE/FE; Tid l'ha accettata il 2026-11-29 («scrivilo nel brief per il prossimo giro del
> db»). Chi cambia per primo: il DB (il seed), poi il BE/FE (ordinamento e cella).

**Che cosa manca.** La lista degli emittenti (`ui.lista_definizione` 18, `anagrafiche.emittenti_fiscali`) mostra
«Stato» (`attivo`, riga 264 di `80_data/sql/ui/lista_colonna.csv`), ma non il ritiro. Dal giro BE/FE di T12 la riga
della lista porta già `obsoleto_dal` (`YYYY-MM-DD` o `null`) e `ritirato` (`script.fn_e_obsoleto`, alla data
operativa): manca solo la colonna a catalogo.

**Al team DB** (`80_data`, dal CSV, mai con un `UPDATE`: linee-guida-sql §11.2):

1. Una riga nuova di `ui.lista_colonna` per la lista 18: `codice` `obsoleto_dal`, `campo_sorgente` `obsoleto_dal`,
   `tipo_colonna` `informazione`, `tipo_dato` `date`, nel gruppo «Stato» (`gruppo_ordine` 3) subito dopo
   «Stato» (`ordine_default` fra 50 e 60), `ordinabile` `t`, `filtrabile` `f`, `esportabile` `t`, chiave i18n
   `amministrazione.emittenti_fiscali.col_obsoleto_dal`. Il vuoto è «mai ritirata», cioè una scadenza senza fine:
   `vuoto_ordinato_come_massimo` `t` (la regola delle date di validità). Il formato della data, la priorità di ritiro
   dinamico e se la colonna entra nel preset `emittenti_fiscali_default` li decide il team DB sulla forma delle
   colonne-data delle altre liste.
2. ⚠️ Vedi §28.5 (D-QBE1-7 c): il presidio è rosso sul seed senza la chiave, e `ci-validate` lo rilancia sulla PR DB;
   Tid accetta il rosso temporaneo, e la chiave arriva col giro BE/FE. Il presidio delle intestazioni (`check_i18n_keys.py`, «tutte le
   intestazioni di colonna sono tradotte») chiederà la chiave nei due `locales`: la mette il team BE/FE nello stesso
   giro di arrivo, ed è il motivo per cui il seed va prima.
3. Le guide: [emittenti-fiscali](../../guide/emittenti-fiscali.md) §«Spegnere un emittente, non cancellarlo» può
   dire dove si vede il ritiro in lista; [configurazione-liste](../../guide/configurazione-liste.md) solo se la
   colonna introduce una forma nuova (attesi: no).

**Al team BE/FE, dopo il seed:** `obsoleto_dal` nella whitelist d'ordinamento della lista
(`_EMITTENTI_ORDER_COLS` di `emittenti_fiscali_repository.py`), con il vuoto come massimo dichiarato dal catalogo
(BB `applica_vuoti_come_massimo`, mai `COALESCE` in whitelist); la chiave i18n; lo slot della cella in
`EmittentiFiscaliListView.vue` col tag «Ritirata» quando `ritirato` (la chiave `tag_ritirata` c'è già).

**Garanzie ritirate:** nessuna (una colonna in più nel catalogo della lista).

## 28. Q-BE-1 con D-T12-6, «il ruolo acceso», e la colonna «Ritirato dal» (2026-11-29: decise da Tid come proposte; scritto e provato sullo scratch, §28.5)

> Tid, 2026-11-29: «procedi come hai consigliato», cioè l'analisi di Q-BE-1 e D-T12-6 in sola lettura, con dentro
> §27.8.4. Niente changeSet prima del via e del range. Catalogo letto su dbdev, il REQUIRE di `soggetti_ruoli`
> riverificato sullo scratch.
> Poi, lo stesso giorno, «ok procedi» sulle proposte D-QBE1-1 … -6 e sul range preso da
> `scripts/prossimo_changeset.py` (`20261128-34 … -36`).

### 28.1 Che cosa c'è già (struttura, 2026-11-29)

* **`soggetti_ruoli` non ha `attivo`, e non ne ha bisogno per il soggetto.** Il soggetto di un ruolo è acceso per
  costruzione. Lo garantiscono il REQUIRE generato `trg_soggetti_ruoli_a10_soggetti_require_attivo_ins_upd` (il ruolo
  nasce su un soggetto acceso, al COMMIT) e il BLOCK `trg_soggetti_a10_soggetti_ruoli_block_deact_upd`: un soggetto
  con ruoli non si spegne (`…_CHILDREN_EXIST`). L'«acceso» di un ruolo, dunque, dipende soltanto dalla sua
  specializzazione. La guida lo dice già a metà («un ruolo si appoggia a un soggetto attivo»).
* **Le specializzazioni con una riga per ruolo** (vincolo unico su `soggetto_ruolo_id`, guard di ruolo):

  | Tipo | Tabella | `attivo` | Ritiro | Altro stato |
  | --- | --- | --- | --- | --- |
  | `FO` | `fornitori` | sì | — | `stato_fornitore_id` (`blocca_ordini`: D-T8c-6, nell'analisi degli ordini d'acquisto) |
  | `GE` | `gestori` | **no** | — | singleton (`uq_gestori_singleton`) |
  | `EF` | `emittenti_fiscali` | sì | `obsoleto_dal` (T12) | — |
  | `RE` | `resellers` | sì | — | il significato in [brief-db-reseller](brief-db-reseller.md), D-R-0 |
  | `VT` | `vettori` | sì | — | — |
  | `PSP` | `psp` | sì | — | — |
  | `RIS_UMANA` | `risorse_umane` | sì | — | `valido_dal`/`valido_al`: nessun lettore la usa come «si sceglie» (`fn_get_uo_id_for_user` filtra il solo `attivo`) |

* **Le specializzazioni con più righe per ruolo**: `clienti` (una per billing account, con `stato_cliente_id` e senza
  `attivo`) e `bank_branches` (una per filiale, con `attivo`). In questi due casi lo stato è della fornitura o della
  filiale, non del ruolo.
* **Senza specializzazione**: `VE`, `DI`, `PROC_AUTO`. Nessun interruttore li spegne.
* **La mappa «tipo di ruolo → tabella» non è leggibile**. Sta scritta come costante nei corpi dei nove guard di ruolo
  (`p_cd_int_ruolo := 'VT'`…). `config.tipi_ruoli.entita_esistenza` **non è quella mappa**: dice quale tabella fa
  esistere un ruolo nella ricerca universale, e il suo COMMENT esclude lo stato in modo esplicito («il rapporto finito
  si deve ritrovare»). Non si riusa: risponde alla domanda opposta.
* **Chi legge oggi l'«acceso» di una specializzazione.** `vendite.trgfn_ddt_guard_vettore_attivo` legge
  `vettori.attivo`, `pagamenti.trgfn_enti_incasso_guard_psp` legge `psp.attivo`; ognuno parte da una FK o da un tipo
  che fissa già la tabella, e mette il codice della specializzazione nel messaggio. Fuori dal giro:
  `anagrafiche.fn_check_fornitore_attivo` e `fn_guard_fornitore_attivo` (D-T8c-6). Le letture di `risorse_umane.attivo`
  in `script`/`pratiche` partono dall'identità dell'operatore, non da un ruolo da scegliere.
* **Il legame fra ruolo e conto (S55c).** `soggetti_ruoli_conti_bancari` ha il REQUIRE e il ritiro sul **conto**,
  nulla sul **ruolo**. `soggetto_ruolo_id` è bloccato (`E_CONTO_LEGAME_IMMUTABILE`), quindi un guard sul ruolo
  serve solo alla nascita.
* **§27.8.4, la lista 18.** `ui.lista_definizione` 18 ha `vista_sql` NULL: il guard del campo sorgente
  (`trgfn_ui_lista_colonna_a10_valida_campo_sorgente`) non entra in gioco, e il campo lo dà la riga del repository
  BE, che porta già `obsoleto_dal`. Il CSV `ui/lista_colonna.csv` lo ricarica il mirror `runOnChange`
  `20260806-15`, e `ui/lista_preset_colonna.csv` il suo mirror: **nessun changeSet**, due righe di CSV. Nessuna lista
  ha ancora una colonna su `obsoleto_dal`. La forma più vicina è quella delle colonne `valido_al` (`date`,
  `date_short`, `center`, `vuoto_ordinato_come_massimo` `t`).

### 28.2 Le guide (`scripts/guide_coinvolte.py --oggetti`, 11 oggetti, 2026-11-29)

| Guida o nota | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **guida indietro, da aggiornare nel giro**: «la riga non ha date né un suo `attivo`: il ruolo c'è o non c'è» resta vero, ma manca che cosa vuol dire un ruolo acceso, e dove si legge |
| nota [_guard-di-ruolo](../../dbzero/anagrafiche/_guard-di-ruolo.md) | **indietro, già oggi**: la tabella non ha la riga `trgfn_risorse_umane_guard_ruolo` (`risorse_umane`, `RIS_UMANA`), che ha lo stesso corpo. Si corregge nel giro |
| [gestione-conti-bancari](../../guide/gestione-conti-bancari.md) | **indietro se passa D-QBE1-4**: le regole del legame (righe 176-183) hanno il conto e il soggetto, non il ruolo |
| [uso-di-obsoleto](../../guide/uso-di-obsoleto.md), [emittenti-fiscali](../../guide/emittenti-fiscali.md) | **coerenti**: «utilizzabile per il nuovo» è il loro «non ritirato». Emittenti: può dire dove si vede il ritiro in lista (§27.8.4 (3)) |
| [configurazione-liste](../../guide/configurazione-liste.md) | **coerente**: la colonna nuova non introduce una forma |
| [gestione-ddt](../../guide/gestione-ddt.md), [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md) | **coerenti**: i guard del vettore e del PSP non cambiano (D-QBE1-5) |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md), [automazione-db](../../guide/automazione-db.md) | **coerenti**: la validità della risorsa non entra (D-QBE1-3) e l'automazione non si tocca |
| le altre restituite (`generazione-cliente`, `gestione-dei-contatti`, `gestione-commesse`, `iva-risolutore-di-riga`, `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `contratto-guc-app`, `configurazione-e-gestione-parametri`; note `_emittente-del-billing-account`, `_ultimo-super-admin`) | **coerenti**: nominano gli oggetti per altro |

Orfani: nessuno.

### 28.3 Le decisioni per Tid

D-T12-6 (2026-11-29) ha già fissato i due predicati: **acceso** = la specializzazione è accesa; **utilizzabile per il
nuovo** = accesa **e** non ritirata, dove la specializzazione ha il ritiro. Qui restano la forma e il perimetro.

* **D-QBE1-1 — la forma del building block.**
  (a) **Una vista** `anagrafiche.vw_soggetti_ruoli_stato`, una riga per ogni ruolo di `soggetti_ruoli`, con
  `soggetto_ruolo_id`, `tipo_ruolo_id`, la specializzazione attesa per il tipo, `attivo`, `obsoleto_dal`, `acceso`,
  `utilizzabile`. Dentro, un ramo statico per specializzazione (`UNION ALL`). La mappa «tipo → tabella» sta in un solo
  punto della vista, e un pgTAP di postura verifica che ogni tabella con guard di ruolo e una riga per ruolo abbia il
  suo ramo. Il BE la mette in join nel lookup con un parametro.
  (b) Una colonna di registro su `config.tipi_ruoli` e una funzione con SQL dinamico.
  **Proposta (a).** Il planner spinge il filtro dentro i rami, mentre l'SQL dinamico per riga di un lookup è lento e
  non si vede in `pg_depend`. Una colonna di registro sarebbe poi una terza copia della mappa accanto ai nove guard,
  senza poterli sostituire: ogni guard ha comunque bisogno della sua tabella.
* **D-QBE1-2 — il perimetro.** Proposta:
  * entrano le sei specializzazioni con `attivo` (`FO`, `EF`, `RE`, `VT`, `PSP`, `RIS_UMANA`) e il gestore, che è
    acceso se la riga c'è (non ha interruttore);
  * un ruolo del tipo con la specializzazione **senza la sua riga** non è acceso: non si sceglie, e i guard dei
    consumatori lo rifiutano comunque;
  * `CL` e `BANK_B` restano **fuori**: lo stato è della fornitura o della filiale, e il ruolo conta acceso come `VE`,
    `DI` e `PROC_AUTO`, che nessun interruttore spegne;
  * il reseller entra in sola lettura del suo `attivo` e non anticipa D-R-0.
* **D-QBE1-3 — che cosa resta fuori dai predicati.** Proposta:
  * `stato_fornitore.blocca_ordini` resta fuori, perché è «si ordina», non «acceso» (D-T8c-6);
  * la validità della risorsa umana resta fuori, perché nessun lettore la usa per scegliere e il ritiro di D-T12-6 è
    `obsoleto_dal`;
  * il soggetto resta fuori, perché è acceso per costruzione (§28.1).

  Se un giorno uno di questi diventa «si sceglie», entra nella vista e non in un consumatore.
* **D-QBE1-4 — S55c, il legame fra ruolo e conto (D-T8a-6).**
  * **Il verso del figlio.** Proposta: un guard `BEFORE INSERT` su `soggetti_ruoli_conti_bancari`, «il ruolo del
    legame è **acceso**», letto dalla vista. Si sceglie **acceso** e non «utilizzabile»: l'azienda ritirata incassa
    (D-T12-2), e il conto su cui incassa è una conseguenza, non una radice. Il guard serve solo all'`INSERT`, perché
    `soggetto_ruolo_id` è bloccato. Il codice d'errore è nuovo, nel catalogo, e va al BE.
  * **Il verso del padre** (spegnere un vettore che ha legami ai conti). Proposta: **no**, e l'asimmetria si scrive.
    Il legame non ha `attivo`, quindi un BLOCK direbbe `…_CHILDREN_EXIST` per sempre, anche coi legami chiusi.
    D-BV-0 A ([brief-db-block-attivo-e-validita](../work-done/2026/brief-db-block-attivo-e-validita.md)) ha deciso che il
    BB non impara la validità. È lo stesso disegno della bolla col vettore: il legame nasce su un ruolo acceso, e un
    ruolo spento dopo resta su di lui.
* **D-QBE1-5 — i guard del vettore e del PSP.** Proposta: **invariati**. Leggono una colonna della tabella che la loro
  FK o il loro tipo fissa già, e mettono il codice della specializzazione nel messaggio: non sono una copia della
  mappa. I consumatori del BB sono due, il lookup del BE e il guard di D-QBE1-4, e la regola del 2 lo giustifica.
* **D-QBE1-6 — §27.8.4, la colonna «Ritirato dal».** Proposta:
  * una riga in `ui/lista_colonna.csv` (`id` 1169, il primo libero): `obsoleto_dal`, «Ritirato dal», `informazione`,
    `date`, `date_short`, larghezza 120, `ordine_default` 55, `center`, gruppo «Stato» (3), `filtrabile` `f`,
    `ordinabile` `t`, `esportabile` `t`, chiave `amministrazione.emittenti_fiscali.col_obsoleto_dal`, `priorita` 55
    (fra «Stato», 60, e «Valuta», 30), `VISTA`, `vuoto_ordinato_come_massimo` `t`;
  * una riga in `ui/lista_preset_colonna.csv`: `18,1169,55,t,f`, visibile nel preset di default accanto a «Stato»,
    perché un'azienda ritirata è un fatto che si deve vedere.

  ⚠️ Il caricamento del CSV non si prova con `scripts/prova_changeset.py`: lo vede solo l'apply.

### 28.4 Il giro, se le proposte passano

1. pgTAP rosso nuovo (`anagrafiche/test-ruolo-acceso-v1.sql`): un ruolo per ogni tipo costruito nel test, con la
   specializzazione accesa, spenta, assente, e l'emittente ritirato e programmato. Poi il legame su un ruolo spento,
   rifiutato, e quello sul ruolo spento dopo, che resta. Infine la postura: ogni tabella con guard di ruolo e una riga
   per ruolo ha il suo ramo.
2. `20_code/anagrafiche`: la vista (`security_invoker`, la postura delle viste del §19.3), con il COMMENT al presente.
3. `20_code/anagrafiche`: il guard del legame e il suo trigger `a10`. Codice e messaggio in `config/codici_errore.csv` e
   `messaggi_errore.csv`.
4. I due CSV di `ui` (D-QBE1-6).
5. La doc: le pagine `manual/` della vista e del guard, la guida `soggetti-e-ruoli-anagrafici` (che cosa vuol dire
   «acceso» e dove si legge), la nota `_guard-di-ruolo` (la riga delle risorse umane), `gestione-conti-bancari` (la
   regola del ruolo del legame) ed `emittenti-fiscali` (il ritiro in lista).
6. Prova sullo scratch con `scripts/prova_changeset.py … --pgtap`; apply di Tid; baseline B-7 sulle righe del giro.
7. La richiesta al team BE/FE:
   * il lookup dei ruoli legge `utilizzabile` dalla vista, con un parametro (D-BE-1);
   * il codice nuovo del legame;
   * la chiave i18n `col_obsoleto_dal`, l'ordinamento e la cella della lista 18 (§27.8.4, «al team BE/FE»);
   * censire i lettori che contano su «un legame del ruolo nasce su qualunque ruolo» (attesi: nessuno).

**Garanzie ritirate:** nessuna. Il giro aggiunge un rifiuto (il legame su un ruolo spento) e una lettura.

### 28.5 Che cosa è scritto (2026-11-29: provato sullo scratch, applicato da Tid, pgTAP verdi, doc rigenerata)

Range `20261128-34 … -36`, occupato subito coi segnaposto. Usati `-34` e `-35`; **il `-36` è tolto** ed è libero.

| File | Che cosa |
| --- | --- |
| `20_code/anagrafiche/20261128-34` | `anagrafiche.vw_soggetti_ruoli_stato`, `security_invoker`, `GRANT SELECT` all'app, COMMENT della vista e delle sei colonne nuove (D-QBE1-1 … -3) |
| `20_code/anagrafiche/20261128-35` | `anagrafiche.trgfn_conti_legami_guard_ruolo_acceso` e `trg_soggetti_ruoli_conti_bancari_a10_guard_ruolo_acceso_ins`, `BEFORE INSERT` (D-QBE1-4) |
| `config/codici_errore.csv`, `config/messaggi_errore.csv` | `E_CONTO_LEGAME_RUOLO_SPENTO`, `CONFLITTO_STATO`, messaggio `id` 1575: «Il ruolo %s è spento: un conto si lega solo a un ruolo acceso.» (VARIADIC la descrizione del tipo di ruolo) |
| `ui/lista_colonna.csv`, `ui/lista_preset_colonna.csv` | la colonna 1169 «Ritirato dal» della lista 18 e la sua riga nel preset 18, come in D-QBE1-6 |
| `db/pgtap/anagrafiche/test-ruolo-acceso-v1.sql` | nuovo, plan 22 |
| pagine `manual/` | nuove: `vw_soggetti_ruoli_stato`, `trgfn_conti_legami_guard_ruolo_acceso` |
| guide e note | `soggetti-e-ruoli-anagrafici` (§«Il ruolo acceso, e il ruolo che si sceglie per il nuovo», «Vedi anche»), `gestione-conti-bancari` (la regola del ruolo del legame, «Vedi anche»), `emittenti-fiscali` (il conto dell'azienda ritirata nasce; la colonna in lista), nota `_guard-di-ruolo` (la riga delle risorse umane; chi dice l'acceso) |

* **Una scelta presa scrivendo.** La vista sta in `anagrafiche`, come le altre 19 viste di dominio dello schema
  (`vw_conti_bancari_per_ruolo`…), e non in `script`, che linee-guida-sql §6 indica per le viste applicative: legge
  solo tabelle di `anagrafiche`. Il guard non mette un bersaglio: `script.fn_bersaglio_di_riga` risponde solo sulla
  chiave del tipo, e il legame nomina il ruolo, non la riga della specializzazione; basta il campo.
* **La prova** (`scripts/prova_changeset.py` sullo scratch, con i due changeSet):
  * `test-ruolo-acceso-v1`: senza, interrotto al primo test (la vista non c'è); con, 20 ok e 2 rossi, il 15 e il 16.
    Sono attesi: cadono su `E_CONTO_LEGAME_RUOLO_SPENTO` (letto dalla diagnostica: «[MESSAGGIO NON DEFINITO: …]»),
    perché la prova non carica il CSV dei messaggi. Verdi dopo l'apply;
  * regressione, identici senza e con, sui pgTAP che scrivono un legame del ruolo (14 file, censiti con un `grep`
    sugli `INSERT`, anche su più righe e dentro `format()`) e su `test_fn_get_conto_bancario_predefinito`,
    `test_vw_conti_bancari_per_ruolo_gestore`, `test-emittente-ritirato-v1`, `test-vettori-gen-codice`,
    `create-soggetto-gestori`, `test-risorse-umane`. Nessuna fixture lega un conto a un ruolo spento.
    ⚠️ `test-distinta-numerazione-registro-v1` (18, 19) e `test-rls-pagamenti-perimetro` (3 … 11) hanno rossi
    **già senza**, gli stessi test con l'estratto: sono di visibilità sotto RLS, e la prova gira come proprietario,
    che le policy non le applica. Non sono in baseline perché il runner li gira come app;
  * nessuna funzione del DB scrive `soggetti_ruoli_conti_bancari` (letto su `prosrc`): i legami li scrivono il BE e
    i pgTAP;
  * guardrail dei changeSet (forme, COMMENT al presente, `runOnChange`, preCondition sul seed, DDL sui trigger
    dell'automazione, letterali, grant ai ruoli batch, timestamp, v1), preambolo e testo di catalogo del pgTAP:
    verdi. CSV: tutti i campi contati dopo l'ultima modifica (5, 6, 26, 5).
* **Guide verificate** (`scripts/guide_coinvolte.py` sui tre file del giro): le quattro aggiornate sopra; le altre
  restituite nominano le tabelle o i builder pgTAP per altro, **coerenti**. Orfano: `dbops.fn_pgtap_crea_soggetto_ruolo`,
  un builder di test, dettaglio interno. La vista e il guard sono «senza pagina nel DB» finché la doc auto-generata
  non è rigenerata dopo l'apply.
* ⚠️ **Il presidio delle intestazioni i18n rovescia l'ordine di §27.8.4 (2).** `scripts/check_i18n_keys.py` è rosso
  sulla riga nuova («INTESTAZIONI DI COLONNA senza traduzione», `amministrazione.emittenti_fiscali.col_obsoleto_dal`),
  e `ci-validate` rilancia gli hook del pre-commit sul range della PR: la PR DB con il solo seed sarebbe **rossa**.
  Il presidio non segnala le chiavi senza colonna, quindi l'ordine che non si rompe è il contrario di quello scritto:
  **prima la chiave nei due `locales`** (team BE/FE), poi il seed. Decide Tid: **D-QBE1-7**, (a) il team BE/FE mette
  la chiave per prima e la PR DB parte dopo; (b) la PR DB parte senza le due righe di `ui`, che arrivano in un
  commit successivo; (c) la PR DB parte rossa e la chiave arriva subito dopo. Proposta **(a)**: è una riga per
  `locale`, e nessuno dei due PR resta rosso.
  ✅ **Decisa (c)** (Tid, 2026-11-29: «non è importante se va in rosso temporaneamente, poi si sistema»): la PR DB
  parte col seed, `check_i18n_keys` resta rosso finché il team BE/FE non mette la chiave (§28.6 (3)). È un rosso
  dichiarato: non si spegne il presidio e non si toglie la riga per farlo passare.

**Dopo l'apply** ✅ (Tid, 2026-11-29): `20261128-34` e `-35` applicati (letti nel `databasechangelog` di dbdev, col
codice `E_CONTO_LEGAME_RUOLO_SPENTO` e la colonna 1169 caricati dai CSV), pgTAP verdi, doc auto-generata rigenerata
(`views/vw_soggetti_ruoli_stato.md`, `funzioni/trgfn_conti_legami_guard_ruolo_acceso.md`, la scheda di
`soggetti_ruoli_conti_bancari` col trigger nuovo). Baseline ✅ (Tid, dbdev): `scripts/pgtap-baseline.sh --modificati`,
runner app, 0 rossi su 1 (`test-ruolo-acceso-v1`); B-7 `scripts/codici-errore-baseline.sh`, 212 codici presidiati,
accumuli nuovi 0, ristretti 0, rientrati 0: nessuna riga da allineare.

### 28.6 La richiesta al team BE/FE (aperta il 2026-11-29: il DB è applicato)

1. **D-BE-1, il picker del vettore e del PSP**: il lookup dei ruoli (`SoggettiRepository.search_ruoli_lookup`) legge
   `utilizzabile` da `anagrafiche.vw_soggetti_ruoli_stato` (join su `soggetto_ruolo_id`), con un parametro che lo
   accende, senza una mappa «tipo di ruolo → tabella» nel BE. Per vettore e PSP si propongono solo i ruoli
   `utilizzabile`. La vista dà anche `acceso` e `ritirato`, se un picker deve mostrare il motivo.
2. **Il codice nuovo** `E_CONTO_LEGAME_RUOLO_SPENTO` (409, `CONFLITTO_STATO`, campo `soggetto_ruolo_id`): policy e
   ripiego. Chi crea un legame del ruolo col conto dal BE lo riceve quando il fornitore, il vettore, il PSP o la
   risorsa umana sono spenti, o quando il ruolo non ha ancora la riga della sua specializzazione.
3. **La colonna «Ritirato dal»** della lista 18 (§27.8.4, «al team BE/FE»): la chiave
   `amministrazione.emittenti_fiscali.col_obsoleto_dal` nei due `locales` (`check_i18n_keys` è rosso finché manca,
   D-QBE1-7 c),
   `obsoleto_dal` nella whitelist d'ordinamento con il vuoto come massimo (BB `applica_vuoti_come_massimo`), la cella
   col tag «Ritirata».
4. **Censisci i lettori** che contano su «un legame del ruolo col conto nasce su qualunque ruolo» (attesi: nessuno,
   oltre a chi crea i legami).

## 29. Q-BE-4 — il requisito degli indirizzi della natura, gemello di quello del ruolo (2026-11-29: decise come proposte, scritto e provato sullo scratch, §29.4)

> Tid, 2026-11-29: «facciamo Q-BE-4». Analisi in sola lettura sul catalogo di dbdev; niente changeSet prima del via.
> La domanda del team BE/FE è in §26.3.

### 29.1 Che cosa c'è oggi (struttura, 2026-11-29)

I due livelli degli indirizzi obbligatori (nota [_indirizzi-obbligatori](../../dbzero/anagrafiche/_indirizzi-obbligatori.md))
non hanno la stessa forma.

| | Livello ruolo | Livello soggetto |
| --- | --- | --- |
| Il requisito (tipo + ripiego) | `fn_indirizzi_obbligatori_ruolo(tipo_ruolo, natura, giorno)`, una funzione | **nessuna**: il ripiego si calcola dentro `fn_indirizzi_obbligatori_mancanti_soggetto` (il `CASE` su `fallback_tipo_indirizzo_id`) |
| «Questo tipo è obbligatorio?» | `fn_tipo_indirizzo_obbligatorio_per_ruolo`, un `EXISTS` sul requisito | `fn_tipo_indirizzo_obbligatorio_per_natura`, che rilegge la matrice da sé (riga col flag e tipo ammesso) |
| I mancanti | `fn_indirizzi_obbligatori_mancanti_ruolo`, sopra il requisito | `fn_indirizzi_obbligatori_mancanti_soggetto`, che rilegge la matrice e chiama `_per_natura` riga per riga |

Le regole del soggetto oggi sono queste (corpi su dbdev):

* una riga di `config.tipi_soggetto_dettaglio_tipi_indirizzo` col flag `obbligatorio`, attiva e valida il giorno
  dato (`fn_tipo_indirizzo_ammesso_per_natura` sulla stessa riga), chiede il suo tipo;
* il ripiego vale se è un tipo diverso che la natura ammette quel giorno; altrimenti è NULL e la riga chiede il solo
  tipo;
* natura NULL: nessuna richiesta.

⭐ **La differenza col ruolo è del modello, ed è giusta: non si copia.** Il ruolo legge due matrici, quella del ruolo e
quella della natura, e quando la natura non ammette il tipo chiede il ripiego da solo. Il soggetto ne legge una sola:
la riga spenta non chiede niente, nemmeno il ripiego. Anche il NULL è diverso: per il ruolo «la natura non conta»,
per il soggetto «nessuna richiesta». La gemella prende la forma del ruolo, non il suo comportamento.

**Chi legge oggi** (`pg_depend` e `prosrc`):

* `fn_tipo_indirizzo_obbligatorio_per_natura` la leggono i mancanti del soggetto, i picker
  `fn_tipi_indirizzo_proponibili_natura` e `_soggetto`, la madre `fn_crea_indirizzi_soggetto`, i builder
  `dbops.fn_pgtap_crea_soggetto_pf` e `_pg` e `fn_provisiona_dati_di_sviluppo`;
* `fn_indirizzi_obbligatori_mancanti_soggetto` la leggono `fn_guard_indirizzi_obbligatori_soggetto`,
  `fn_crea_indirizzi_soggetto` e `fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli`.

**La seconda copia** è il test BE di §21.7 (`test_gli_obbligatori_copiati_dal_primo`, §26.1): ricompone tipo e
ripiego dalle due funzioni `_obbligatorio_per_natura` e `_ammesso_per_natura`. È la regola del 2: il requisito della
natura si estrae.

### 29.2 Le guide (`scripts/guide_coinvolte.py --oggetti`, 5 oggetti, 2026-11-29)

| Guida o nota | Esito |
| --- | --- |
| nota [_indirizzi-obbligatori](../../dbzero/anagrafiche/_indirizzi-obbligatori.md) | **indietro al giro**: dice «quali tipi la natura chiede lo dice una funzione sola, `fn_tipo_indirizzo_obbligatorio_per_natura`», e il diagramma ha la natura senza requisito. Dopo il giro il requisito è la funzione nuova, e `_per_natura` le sta sopra come `_per_ruolo` sta sul suo |
| [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) | **indietro al giro**, alla stessa frase (R9, righe 435-439) e nel «Vedi anche» |
| nota [_tipo-indirizzo-ammesso](../../dbzero/anagrafiche/_tipo-indirizzo-ammesso.md) | **coerente**: il predicato dell'ammesso non cambia |

Nessuna guida è contraddetta: il comportamento resta identico, cambia la sede.

### 29.3 Le decisioni per Tid

* **D-QBE4-1 — la funzione nuova.** Proposta: `anagrafiche.fn_indirizzi_obbligatori_natura(p_tipo_soggetto_dettaglio_id,
  p_oggi) RETURNS TABLE(tipo_indirizzo_id, ripiego_tipo_indirizzo_id)`, `BEGIN ATOMIC`, `STABLE`, `SECURITY INVOKER`,
  tipi ancorati alla matrice. Ha lo stesso contratto di oggi: una riga per ogni riga obbligatoria ammessa, il
  ripiego se è diverso e ammesso, nessuna riga con la natura NULL, ordinata per tipo. È la gemella di
  `fn_indirizzi_obbligatori_ruolo` nella firma e nelle colonne.
* **D-QBE4-2 — chi la legge.** Proposta:
  * `fn_indirizzi_obbligatori_mancanti_soggetto` la legge con un `CROSS JOIN LATERAL`, come i mancanti del ruolo, e
    perde il `CASE` del ripiego;
  * `fn_tipo_indirizzo_obbligatorio_per_natura` diventa un `EXISTS` sul requisito, come `_per_ruolo`. Senza questo
    passo il predicato «riga obbligatoria e ammessa» resterebbe scritto due volte, nella funzione nuova e nel
    booleano.

  Firme e risultati invariati, quindi i lettori di §29.1 non si toccano. Si riscrivono col corpo preso dal catalogo,
  `CREATE OR REPLACE` (le dipendenze `BEGIN ATOMIC` restano).
* **D-QBE4-3 — la prova.** Proposta: un pgTAP nuovo che costruisce una natura con la sua matrice. I casi:
  * una riga obbligatoria con un ripiego ammesso;
  * una con un ripiego che la natura non ammette;
  * una col ripiego uguale al tipo;
  * una riga spenta e una scaduta;
  * una riga non obbligatoria;
  * la natura NULL;
  * la natura senza righe.

  Lo stesso pgTAP confronta, caso per caso, `_per_natura` col requisito. Come regressione girano i tre pgTAP che
  leggono le due funzioni (`test-indirizzi-obbligatori-mancanti-v1`, `test-indirizzi-obbligatori-requisito-nuovo-v1`,
  `test-check-tipo-indirizzo-v1`) e quello del ripiego (`test-indirizzi-obbligatori-ripiego-e-cancellazione-v1`).

**Il giro, se passano:** tre changeSet in `20_code/anagrafiche`: la funzione nuova, poi i mancanti, poi il booleano.
Poi il pgTAP, la nota e la guida, e la pagina `manual/` della funzione nuova. La richiesta al BE è una sola: il test
`test_gli_obbligatori_copiati_dal_primo` legge l'atteso da `fn_indirizzi_obbligatori_natura`, e toglie la sua
ricomposizione da `_per_natura` e `_ammesso_per_natura`.

**Garanzie ritirate:** nessuna, perché il comportamento è identico.

### 29.4 Che cosa è scritto (2026-11-29: provato sullo scratch, applicato da Tid, pgTAP verdi, doc rigenerata)

Tid, 2026-11-29: «ok procedi» sulle proposte. Range `20261128-36 … -38`, da `scripts/prossimo_changeset.py`,
occupato subito, tutto usato.

| File | Che cosa |
| --- | --- |
| `20_code/anagrafiche/20261128-36` | nuova `anagrafiche.fn_indirizzi_obbligatori_natura(natura, giorno)`, `BEGIN ATOMIC`, tipi ancorati alla matrice e al soggetto come la gemella del ruolo (D-QBE4-1) |
| `20_code/anagrafiche/20261128-37` | `fn_indirizzi_obbligatori_mancanti_soggetto` sopra il requisito: il `CASE` del ripiego esce, firma e risultato uguali (D-QBE4-2) |
| `20_code/anagrafiche/20261128-38` | `fn_tipo_indirizzo_obbligatorio_per_natura` è un `EXISTS` sul requisito, come `_per_ruolo` (D-QBE4-2) |
| `db/pgtap/anagrafiche/test-indirizzi-obbligatori-natura-v1.sql` | nuovo, plan 8: due nature costruite nel test (una con matrice, una senza righe); le dipendenze dei due lettori lette da `pg_depend`, per OID (D-QBE4-3) |
| `db/pgtap/anagrafiche/test-indirizzi-obbligatori-requisito-nuovo-v1.sql` | il presidio 2, «una sola funzione legge `obbligatorio` dalla matrice della natura», ora attende la funzione nuova |
| pagine `manual/` | nuova `fn_indirizzi_obbligatori_natura`; riallineate `fn_indirizzi_obbligatori_mancanti_soggetto` e `fn_tipo_indirizzo_obbligatorio_per_natura` |
| nota e guida | `_indirizzi-obbligatori` (il livello soggetto, il diagramma), `gestione-degli-indirizzi` (R9, «Vedi anche») |

* **Un fatto trovato dalla prova.** Il caso «ripiego uguale al tipo» di D-QBE4-3 non si costruisce: lo vieta il
  CHECK `chk_tsd_tipi_indirizzo_fallback_not_self` della matrice. La condizione `<> tipo` resta nella funzione,
  com'era nei mancanti: è un controllo che il vincolo già garantisce. Il test lo dichiara, e al suo posto prova una
  riga obbligatoria senza ripiego.
* **Il primo giro della forma.** Il `CREATE … BEGIN ATOMIC` e il suo `COMMENT` stavano nello stesso `sql:`.
  `guardrail_forme_changeset` (regola `begin-atomic-da-solo`) lo ha fermato, e ora sono due `sql:`, come in
  `20261123-78`.
* **La prova** (`scripts/prova_changeset.py`, sullo scratch, coi tre changeSet):
  * `test-indirizzi-obbligatori-natura-v1`: senza, interrotto (la funzione non c'è); con, 8/8;
  * `test-indirizzi-obbligatori-requisito-nuovo-v1`: senza, 10 ok e il 2 rosso (attende la sede nuova); con, 11/11;
  * regressione, identici senza e con: `test-check-tipo-indirizzo-v1` (34), `test-fn-pgtap-crea-soggetto-pf-v1` (9),
    `-pg-v1` (4), `test-indirizzi-obbligatori-mancanti-v1` (11), `test-indirizzi-obbligatori-ripiego-e-cancellazione-v1`
    (27), `test-indirizzi-singolare-e-plurale-v1` (14), `test-tipi-indirizzo-proponibili-v1` (25),
    `test-indirizzo-obbligatorio-mancante-frase-v1` (10), `test-fornitore-privato-indirizzi-v1` (24),
    `test-copia-indirizzo-v1` (16), `test-fn-crea-fornitore-v1` (21). Gli altri 60 pgTAP che usano i builder dei
    soggetti passano dalla stessa `_per_natura`, provata dai test dei due builder;
  * i due avvisi della prova sulle preCondition di `-37` e `-38` («attesa 1, avuto 0») sono attesi: le legge prima
    che `-36` crei la funzione che chiedono;
  * guardrail dei changeSet (forme, COMMENT al presente, `runOnChange`, preCondition sul seed, DDL sui trigger,
    letterali, timestamp), preambolo e testo di catalogo dei pgTAP: verdi.
* **Guide verificate** (`scripts/guide_coinvolte.py` sui file del giro): `gestione-degli-indirizzi` e la nota
  `_indirizzi-obbligatori`, **indietro**, aggiornate; `_tipo-indirizzo-ammesso` **coerente**; le altre restituite
  nominano soggetti, builder e tabelle per altro: **coerenti**. Orfani: `fn_provisiona_dati_di_sviluppo` e
  `dbops.fn_pgtap_crea_soggetto_ruolo`, dettagli interni.

**Dopo l'apply** ✅ (Tid, 2026-11-29): `20261128-36 … -38` nel `databasechangelog` di dbdev e dello scratch, pgTAP
verdi, doc auto-generata rigenerata (`funzioni/fn_indirizzi_obbligatori_natura.md` nuova, le schede di
`fn_indirizzi_obbligatori_mancanti_soggetto` e `fn_tipo_indirizzo_obbligatorio_per_natura`, `anagrafiche/index*.md`).
Resta la baseline B-7, dove non è atteso niente di nuovo: nessuna delle tre funzioni solleva codici.

### 29.5 La richiesta al team BE/FE (aperta il 2026-11-29: il DB è applicato)

1. `test_gli_obbligatori_copiati_dal_primo` (§21.7, §26.1) legge l'atteso del soggetto da
   `anagrafiche.fn_indirizzi_obbligatori_natura(natura, giorno)`, che dà tipo e ripiego, e toglie la sua
   ricomposizione da `fn_tipo_indirizzo_obbligatorio_per_natura` e `fn_tipo_indirizzo_ammesso_per_natura`. Per il
   ruolo resta `fn_indirizzi_obbligatori_ruolo`.
2. Censisci altri lettori BE della matrice `config.tipi_soggetto_dettaglio_tipi_indirizzo` che ricompongono «obbligatorio
   e ripiego» (attesi: nessuno oltre al test).

## 30. Il giro BE/FE di §28.6 e §29.5 (2026-11-29: fatto e provato su `dev/backend-tid`, da committare)

> **Da:** team BE/FE (`dev/backend-tid`). Indici dei building block BE e FE letti per intero;
> `scripts/guide_coinvolte.py` sugli oggetti e poi sul diff.

### 30.1 Che cosa è scritto, richiesta per richiesta

| Richiesta | Esito |
| --- | --- |
| §28.6 (1), D-BE-1, il picker del vettore e del PSP | **Fatto.** Il lookup dei ruoli (`GET /anagrafiche/soggetti-ruoli/lookup/`) ha il parametro `solo_utilizzabili`: `SoggettiRepository.search_ruoli_lookup` tiene i soli ruoli con `utilizzabile` di `anagrafiche.vw_soggetti_ruoli_stato` (un `EXISTS` sul `soggetto_ruolo_id`, nessuna mappa «tipo di ruolo → tabella» nel BE) e toglie le righe «senza ruolo». `SoggettoRuoloLookup` ha la prop `soloUtilizzabili`. Il vettore del DDT (`DdtForm.vue`) passa da `solo-con-ruolo` (qualunque tipo di ruolo, che la FK verso `anagrafiche.vettori` rifiutava comunque) a `tipo-ruolo` `VT` con `solo-utilizzabili`; il PSP del canale (`CanaleIncassoDrawer.vue`) aggiunge `solo-utilizzabili`. Il restore by-id non filtra: un vettore spento dopo resta leggibile sulla bolla che lo ha. Gli altri consumatori (pratica, destinatario e mittente del DDT, blocco di magazzino) restano com'erano: non scelgono un ruolo che il DB rifiuta spento |
| §28.6 (2), `E_CONTO_LEGAME_RUOLO_SPENTO` | **Fatto.** Policy rigenerata (`genera_error_policies`: la diff ha il solo codice nuovo, `CONFLITTO_STATO`) e ripiego senza segnaposto in `error_messages_fallback.py`. Il traduttore del legame di ruolo (`_db_errors_legame_ruolo`) porta già codice e campo (`soggetto_ruolo_id`) dei rifiuti strutturati: nessun codice nuovo nel service |
| §28.6 (3), la colonna «Ritirato dal» | **Fatto.** La chiave `amministrazione.emittenti_fiscali.col_obsoleto_dal` nei due `locales` (`check_i18n_keys`: pulito, il rosso temporaneo di D-QBE1-7 c è chiuso). `obsoleto_dal` in `_EMITTENTI_ORDER_COLS`; il vuoto come massimo lo applica la base view dal catalogo (BB `applica_vuoti_come_massimo`, la colonna 1169 lo dichiara), nessun `COALESCE`. In `EmittentiFiscaliListView.vue` lo slot `#cell-obsoleto_dal`: la data (il trattino se vuota) e il tag «Ritirata» quando `ritirato`; una data futura resta senza tag |
| §28.6 (4), i lettori di «un legame del ruolo nasce su qualunque ruolo» | **Censiti: nessuno.** L'unico che scrive il legame dal BE è `ContiBancariService.create_conto_ruolo`. I test che lo scrivono (`test_enti_incasso_create_db`, `test_perimetro_conti_incasso`, `test_conti_bancari_vincoli_mappati_db`, `test_date_validita_guard_comune_db`) usano l'emittente o il cliente, accesi per costruzione: verdi. Lo smoke `smoke-test-conti-bancari.sh` prende il ruolo di un cliente; il ripiego «primo ruolo del soggetto» potrebbe cadere su un ruolo spento, e allora lo smoke riceverebbe il rifiuto: è il comportamento voluto, non un lettore che conta sulla proprietà. I lettori del legame (`pagamenti_repository`, `enti_incasso_service`) leggono legami esistenti, che restano |
| §29.5 (1), `test_gli_obbligatori_copiati_dal_primo` | **Fatto.** `_requisiti_pf` legge tipo e ripiego da `anagrafiche.fn_indirizzi_obbligatori_natura(natura, giorno)` (`CROSS JOIN LATERAL`, come `_tipi` legge `fn_indirizzi_obbligatori_ruolo`); la ricomposizione da `_obbligatorio_per_natura` e `_ammesso_per_natura` è tolta. La regola del 2 è chiusa |
| §29.5 (2), altri lettori della matrice della natura | **Censiti: nessuno.** Le altre letture di `fallback_tipo_indirizzo_id` nel BE sono il CRUD della matrice **del ruolo** (`tipi_ruolo_tipi_indirizzo_repository`), che la scrive e non ricompone il requisito |

File: `anagrafiche/db/soggetti_repository.py`, `anagrafiche/services/soggetti_service.py`,
`anagrafiche/api/views_soggetti.py` (schema OpenAPI del parametro), `anagrafiche/db/emittenti_fiscali_repository.py`,
`core/services/error_policies_generated.py`, `core/services/error_messages_fallback.py`; test nuovi
`anagrafiche/tests/db/test_lookup_soggetti_ruoli_utilizzabili_db.py` e (dalla `/verifica`)
`anagrafiche/tests/api/test_lookup_ruoli_filtri_api.py`, adeguati `test_conti_bancari_forma_e_legami_db.py`
(test 11), `test_creazioni_dalle_madri_db.py`, `test_soggetti_service.py`; FE `SoggettoRuoloLookup.vue` (e lo spec nuovo),
`DdtForm.vue`, `CanaleIncassoDrawer.vue`, `EmittentiFiscaliListView.vue`, i due `locales`; doc
`backend/anagrafiche/manual/api_soggetti.md` e (dalla `/verifica`) `api_emittenti_fiscali.md` (`obsoleto_dal` fra le
colonne ordinabili), la voce `SoggettoRuoloLookup` del catalogo BB FE (indice rigenerato, senza righe cambiate), le guide
`gestione-ddt` e `gestione-dei-pagamenti` e (dalla `/verifica`) `soggetti-e-ruoli-anagrafici` ed `emittenti-fiscali`.

### 30.2 Le prove

* `test_lookup_soggetti_ruoli_utilizzabili_db` (DB vero, soggetti costruiti: vettore acceso, spento, senza la riga di
  `vettori`, un venditore, un soggetto senza ruoli): 3/3. Rosso con la rottura provata (il parametro tolto dalla
  query: 2 rossi su 3), verde col filtro.
* `test_lookup_ruoli_filtri_api` (dalla `/verifica` del 2026-11-29): il TRASPORTO dei due filtri dalla query al
  service, e `solo_utilizzabili=forse` → 400 `E_VALIDATION_INPUT`. Prima nessun test lo vedeva: una view che non
  passasse il parametro faceva tornare i ruoli spenti nei picker, coi test del repository e dello spec FE verdi.
  4/4; rosso con la rottura provata (la view che passa `False`).
* `test_conti_bancari_forma_e_legami_db` 11: un vettore spento rifiuta il legame con `E_CONTO_LEGAME_RUOLO_SPENTO` sul
  campo `soggetto_ruolo_id`; riacceso, il legame nasce. Modulo 11/11.
* `test_creazioni_dalle_madri_db`: 17/17, i tre del soggetto plurale eseguiti (non saltati).
* I moduli dei file toccati e di chi li chiama (emittenti API, restore dei lookup, ritiro dell'emittente, service dei
  soggetti, proiezione e ricerca delle liste, catalogo errori e suo guardrail, seed delle liste, `ui_action`, API e
  service dei conti, i quattro test che scrivono legami): verdi. mypy a cricchetto: nessun rilievo nuovo. `ruff`
  (quello del pre-commit): pulito.
* Vitest di `amministrazione`, `vendite/ddt`, `pagamenti`, `core/i18n.spec.js` e lo spec nuovo
  `SoggettoRuoloLookup.spec.js` (i parametri chiesti al backend; rosso con la prop che non manda il parametro): 186/186.
  eslint sui file FE: pulito.
* Guide (`guide_coinvolte.py` sul diff; elenco largo per policy, ripieghi e `locales`):
  [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) **indietro di una riga** («la leggono i
  picker che propongono un ruolo» diceva tutti i picker: la leggono quelli di vettore e PSP), aggiornata dalla
  `/verifica`; [emittenti-fiscali](../../guide/emittenti-fiscali.md) **indietro di mezza riga** (il tag «Ritirata» e
  il ritiro programmato senza tag), aggiornata dalla `/verifica`; [gestione-ddt](../../guide/gestione-ddt.md) e [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md)
  **indietro di mezza riga** (il campo propone solo vettori e PSP accesi), aggiornate;
  [gestione-conti-bancari](../../guide/gestione-conti-bancari.md),
  [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) **coerenti**; le altre restituite nominano gli
  oggetti per altro: **coerenti**.

### 30.3 Il collaudo a video (Tid)

Sul backend di sviluppo serve prima il `kill -HUP` del master di gunicorn.

⚠️ Vettori e PSP non hanno una schermata loro (né una lista, né il pannello di configurazione): lo spegnimento, per
il collaudo, si scrive da SQL (`UPDATE anagrafiche.vettori SET attivo = false WHERE soggetto_ruolo_id = …`, e lo
stesso su `anagrafiche.psp`), e si riaccende allo stesso modo.

1. DDT in bozza, campo «Vettore»: propone solo vettori; un vettore spento non c'è più. Una bolla che lo aveva già lo
   mostra ancora.
2. Canale d'incasso di tipo PSP: il campo del PSP non propone i PSP spenti.
3. Amm. Software → Emittenti fiscali: la colonna «Ritirato dal», col tag «Ritirata» sull'azienda ritirata oggi;
   ordinando per la colonna, le aziende in uso (data vuota) vanno in fondo in crescente.

## 31. T13 — la gestione dei vettori e dei PSP (2026-11-29: D-T13-0 … -11 decise da Tid; il giro DB applicato, pgTAP verdi, doc rigenerata, §31.6; poi il team BE/FE, §31.7)

> **Da:** team BE/FE (`dev/backend-tid`), durante la `/verifica` del giro di §30. Tid, 2026-11-29: «andrebbero fatte
> le gestioni di vettori e psp»; poi «ok proposta a e aggiungilo al brief».
> **Brief vicini verificati:** questo (il vettore e il PSP acceso, §25, §28, §30), che è la sede (D-T13-0);
> [brief-db-reseller](brief-db-reseller.md), che tiene il reseller (D-R-0) e non tocca vettori e PSP.
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.vettori anagrafiche.psp
> anagrafiche.fn_crea_fornitore script.fn_get_or_create_soggetto_ruolo anagrafiche.vw_soggetti_ruoli_stato`):
> [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md), [gestione-ddt](../../guide/gestione-ddt.md),
> [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md) e la nota
> [_guard-di-ruolo](../../dbzero/anagrafiche/_guard-di-ruolo.md): **coerenti** (descrivono le due tabelle, i guard e
> il vettore e il PSP acceso), e **indietro** su ciò che il giro aggiunge: nessuna dice come nasce un vettore o un PSP,
> né dove si spegne. Si aggiornano nel giro (§31.3 punto 6, §31.4).

### 31.1 Che cosa c'è (struttura, 2026-11-29)

* **DB.** `anagrafiche.vettori` e `anagrafiche.psp` hanno la stessa forma: una riga per ruolo (`uq_*_ruolo`), `codice`
  generato (`trgfn_vettori_gen_codice`, `trgfn_psp_gen_codice`) e bloccato col ruolo (`trgfn_lock_columns`),
  `descrizione` NOT NULL, `attivo`, `meta`, storicizzate, `DELETE` bloccato. Il guard del ruolo giusto
  (`trgfn_vettori_guard_ruolo_vettore`, `trgfn_psp_guard_ruolo_psp`); il PSP con canali accesi non si spegne
  (`trgfn_psp_guard_enti_incasso_attivi`). **Nessuna madre**: il fornitore nasce da `anagrafiche.fn_crea_fornitore`
  (il ruolo `FO` con `get_or_create`, la riga, il contatto e gli indirizzi del ruolo); vettore e PSP no.
  ⚠️ Fra le due tabelle c'è un'asimmetria: `vettori` ha `trgfn_vettori_normalize` e l'indice trigram sul codice,
  `psp` no.
* **Backend.** Nessun repository, service o endpoint legge o scrive le due tabelle (letto sul codice applicativo,
  esclusi test e policy generate). Il vettore e il PSP entrano solo come `soggetto_ruolo_id` dal lookup dei ruoli.
* **Frontend.** Solo i due picker (il vettore della bolla, il PSP del canale d'incasso, §30).

**Il difetto, sul modello:** l'applicazione non sa far nascere né spegnere un vettore o un PSP. Su un'installazione
nuova il campo «Vettore» della bolla e il campo PSP del canale non hanno niente da proporre, e il PSP che smette non si
spegne. Un ruolo `VT` o `PSP` nato senza la sua riga non è acceso (D-QBE1-2) e non si sceglie.

### 31.2 Le decisioni (Tid, 2026-11-29)

* **D-T13-0 — la sede:** questo brief, come giro T13, e non un brief nuovo: è il tema del ruolo acceso, sugli stessi
  oggetti.
* **D-T13-1 — come nasce:** **(a)** si sceglie un soggetto **esistente** e gli si danno il ruolo e la riga della
  specializzazione in un colpo solo, come per il fornitore. Il soggetto nuovo nasce dalla sua schermata, come oggi.
* **D-T13-2 — dove stanno le schermate:** i vettori in Anagrafiche, accanto ai fornitori; i PSP in Pagamenti, accanto ai
  canali d'incasso che li usano (proposta del team BE/FE, nell'«ok» di Tid).

### 31.3 La richiesta alla sessione DB (prima: il BE/FE aspetta)

1. **Le due madri**, `anagrafiche.fn_crea_vettore` e `anagrafiche.fn_crea_psp`, sul modello di
   `fn_crea_fornitore`: il ruolo con `script.fn_get_or_create_soggetto_ruolo`, la riga accesa, le chiavi ammesse in
   `p_campi` (almeno `descrizione`; il codice lo genera il DB), `E_CAMPO_NON_AMMESSO` fuori elenco. Ritornano
   `(<specializzazione>_id, soggetto_ruolo_id)`.
   * Contatto e indirizzi del ruolo: li decide la sessione DB sul requisito del ruolo
     (`fn_indirizzi_obbligatori_ruolo` per `VT` e `PSP`), come per il fornitore. Se il requisito chiede indirizzi,
     la madre li prende, perché il ruolo non nasce incompleto.
   * La natura ammessa (`E_RUOLO_NATURA_NON_AMMESSA`) la dice già il DB alla nascita del ruolo: la madre non la
     ricopia.
   * Il soggetto che ha già la riga: rifiuto col codice del DB (`uq_*_ruolo` tradotto, o un codice dedicato). Lo
     decide la sessione DB, e il BE lo riceve.
   * Regola del 2: con queste le madri della stessa forma diventano tre. Se c'è un building block comune da estrarre,
     lo valuta la sessione DB.
2. **Le due liste configurabili**: il seed di `ui` (lista, colonne, preset) per `anagrafiche.vettori` e
   `anagrafiche.psp`. Colonne attese: codice, ragione sociale e id fiscale del soggetto, descrizione, stato; per il PSP
   anche i canali d'incasso accesi, se il catalogo li sa esporre. ⚠️ Le chiavi i18n delle intestazioni: l'ordine che
   non fa diventare rossa la PR è prima le chiavi nei `locales` (team BE/FE), poi il seed (la lezione di D-QBE1-7). La
   sessione DB elenca le chiavi nella richiesta.
3. **L'area funzionale e i permessi** delle due schermate (Anagrafiche e Pagamenti, D-T13-2): la voce d'area o di
   oggetto che serve al BE per la porta, se non c'è già.
4. **La simmetria delle due tabelle** (§31.1, il normalize e l'indice trigram di `vettori`): la sessione DB dice se
   l'asimmetria è voluta o si allinea nello stesso giro.
5. **Garanzie ritirate:** nessuna attesa. Il giro aggiunge una porta di scrittura sotto i guard che ci sono già.
6. **La doc:** le pagine `manual/` delle due madri; la guida `soggetti-e-ruoli-anagrafici` (come nasce un vettore o un
   PSP, e la sua madre nel «Vedi anche»); `gestione-ddt` e `gestione-dei-pagamenti` per il lato DB.

### 31.4 Poi il team BE/FE (quando §31.3 è applicato)

* Per ciascuno, sul modello dei fornitori (`fornitori_repository`, `views_fornitori`, `FornitoriView`): lista con
  `lista_codice` ed export, dettaglio, creazione dalla madre (il soggetto esistente scelto con un picker), PATCH di
  `descrizione` e `attivo`. Nessuna regola nel BE: i rifiuti arrivano dal DB (il PSP con canali accesi, il ruolo che
  non si sposta, il codice bloccato) e si traducono coi codici del catalogo.
* FE: `ListaConfigurabile` e un drawer per ciascuno, con `readonly` e il kebab delle azioni di riga.
* Le guide, lato applicativo: dove si gestiscono vettori e PSP (`gestione-ddt`, `gestione-dei-pagamenti`).
* Il collaudo di §30.3 non avrà più bisogno dell'SQL per spegnere un vettore o un PSP.

### 31.5 L'analisi della sessione DB (2026-11-29: letta sul catalogo di dbdev; decisioni prese da Tid come proposte, aspetta il via)

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.vettori anagrafiche.psp
anagrafiche.fn_crea_fornitore script.fn_get_or_create_soggetto_ruolo anagrafiche.fn_indirizzi_obbligatori_ruolo`):
oltre alle quattro della testata di §31, [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) e la nota
[_indirizzi-obbligatori](../../dbzero/anagrafiche/_indirizzi-obbligatori.md) sono **coerenti**: il requisito del ruolo
è generico, e una madre che passa gli indirizzi a `fn_crea_indirizzi_ruolo` lo rispetta senza ricopiarlo.
**Orfano:** `anagrafiche.fn_crea_fornitore`, che nessuna guida cita. È un concetto del dominio (come nasce una
specializzazione), quindi il giro lo mette nel «Vedi anche» di `soggetti-e-ruoli-anagrafici`, insieme alle due madri
nuove.

#### 31.5.1 Che cosa esiste già (struttura, 2026-11-29)

| Oggetto | Che cosa garantisce | Per T13 |
| --- | --- | --- |
| `fn_crea_fornitore(p_soggetto_id, p_campi, p_contatto, p_indirizzi)` | INVOKER; `E_SCRIPT_CHIAMATA_NON_VALIDA`; `script.fn_guard_campi_ammessi` (`E_CAMPO_NON_AMMESSO`); il ruolo con `script.fn_get_or_create_soggetto_ruolo`; la riga con `script.fn_scrivi_riga_da_jsonb` (assenti e null al DEFAULT); `fn_crea_contatto` se c'è; `fn_crea_indirizzi_ruolo`; «duplicati e FK escono dai vincoli» | il modello delle due madri. Ammette anche `codice` (il generatore riempie solo il vuoto) |
| `fn_crea_indirizzi_ruolo` | legge il requisito del ruolo **sulla natura**, oggi (`fn_indirizzi_obbligatori_ruolo`), e copia dal primo indirizzo i tipi obbligatori assenti; payload vuoto → niente | la madre gli passa gli indirizzi e non sa nulla del requisito |
| `config.tipi_ruolo_tipi_indirizzo` per `VT` e `PSP` | **nessuna riga** nel seed, quindi nessun tipo obbligatorio. `FO` ne ha quattro (`FATT` obbligatorio) | il requisito è **dato** di configurazione: la madre non lo legge e non ci si appoggia (regola zero) |
| `config.tipi_ruoli_nature_ammesse` | `VT` su PF e PG, `PSP` su PG; il rifiuto alla nascita del ruolo | la madre non lo ricopia (§31.3) |
| Trigger di `vettori` e `psp` | generatore del codice, maiuscolo, blocco di codice e ruolo, guard del ruolo, storico, `DELETE` bloccato, `tx_id`; il PSP con canali accesi non si spegne | invariati: la madre scrive sotto di loro |
| `trgfn_vettori_normalize` | **corpo vuoto** (`BEGIN RETURN NEW; END`), montato `BEFORE INSERT OR UPDATE` | è l'asimmetria di §31.3 punto 4: non fa niente |
| Indici | `ix_vettori_codice_trgm` e `ix_fornitori_codice_trgm` sì, `psp` no | §31.3 punto 4 |
| Colonne | `vettori.codice varchar(32)`, `descrizione varchar(120)`; `psp.codice varchar(50)`, `descrizione varchar(255)`; `descrizione` NOT NULL **senza default** in tutte e due | una madre senza `descrizione` muore sul NOT NULL |
| `config.tipi_ruoli` | `VT` con `entita_tabella` ed `entita_esistenza` = `anagrafiche.vettori`; **`PSP` con tutte e due NULL** | il PSP non esiste nella ricerca universale, il vettore sì |
| Lista dei fornitori (`ui.lista_definizione` 3) | `vista_sql = vw_fornitori_dettaglio` (la vista fa da sorgente e il guard del campo sorgente la verifica); sette colonne nel preset | il modello delle due liste. Primi id liberi: lista e preset **114**, colonna **1170** |
| Lista dei canali d'incasso (60) | area `pagamenti`, `vista_sql` NULL | — |
| `config.area_model_overrides` | `anagrafiche/fornitore` → area `anagrafiche` | le due righe nuove hanno bisogno di `app_label` e `model_name` del BE |
| GRANT dell'app | `SELECT, INSERT, UPDATE, DELETE` su `fornitori`, `vettori`, `psp`; `EXECUTE` su `fn_crea_fornitore` | `anagrafiche` non è ancora sul modello «una scrittura = un verbo» |

#### 31.5.2 Le decisioni — ✅ prese da Tid il 2026-11-29, tutte come proposte («ok come da proposta»)

Vale la **proposta** di ciascuna: D-T13-3 la firma del fornitore; D-T13-4 **(a)**; D-T13-5 **(a)**, il BB e le tre
madri involucro; D-T13-6 come il fornitore; D-T13-7 nei suoi tre punti; D-T13-8 sì; D-T13-9 le due viste e le due
liste; D-T13-10 con i nomi del BE; D-T13-11 **(a)**, fuori da T13. Il testo qui sotto resta quello della proposta.

* **D-T13-3 — la firma delle due madri.** Proposta: la stessa del fornitore,
  `(p_soggetto_id uuid, p_campi jsonb, p_contatto jsonb, p_indirizzi jsonb)`. Oggi il requisito di `VT` e `PSP` è
  vuoto, ma è configurazione. Una madre senza `p_indirizzi` farebbe nascere incompleto il ruolo nel giorno in cui
  qualcuno lo riempie. Chiavi ammesse in `p_campi`: `codice` (facoltativo, come il fornitore: il generatore riempie il
  vuoto) e `descrizione`.
* **D-T13-4 — la `descrizione` assente.** (a) **Obbligatoria**: il rifiuto esce dal NOT NULL, come ogni campo
  obbligatorio del fornitore. (b) Quando manca, la madre la prende dalla ragione sociale del soggetto, tagliata alla
  lunghezza della colonna. **Proposta (a)**: la (b) inventa un dato, e il taglio a 120 caratteri lo falsa.
* **D-T13-5 — la regola del 2: le madri della stessa forma sono tre.** (a) Un building block,
  `anagrafiche.fn_crea_specializzazione_ruolo(p_soggetto_id, p_cd_int_ruolo, p_tabella regclass, p_campi, p_ammesse
  text[], p_fissi jsonb, p_contatto, p_indirizzi)`, che fa i sei passi. Le tre madri diventano involucri, e quello del
  fornitore passa nello stesso giro: `p_fissi` porta lo stato `VE`. (b) Tre corpi gemelli. **Proposta (a)**, perché la
  copia è di **significato** («come nasce una specializzazione») e non solo di testo. Le firme pubbliche restano, così
  il BE dei fornitori non cambia. ⚠️ `fn_crea_fornitore` cambia corpo: i pgTAP che la chiamano entrano nella prova di
  regressione.
* **D-T13-6 — il doppione.** Il soggetto che ha già la riga cade su `uq_vettori_ruolo` o `uq_psp_ruolo`, come il
  fornitore su `uq_fornitori_soggetto_ruolo_id`. Proposta: **come il fornitore**, cioè il vincolo e la traduzione che
  il BE fa già dell'unicità. Un codice dedicato servirebbe per tutte e tre le specializzazioni, ed è il BB di D-T13-5
  che lo darebbe a tutte insieme: lo si decide lì, se Tid lo vuole.
* **D-T13-7 — la simmetria delle tabelle** (§31.3 punto 4). Proposta:
  * `trgfn_vettori_normalize` **si ritira**, trigger e funzione, perché un corpo vuoto non normalizza niente. Non si
    aggiunge al PSP;
  * `ix_psp_codice_trgm` **si aggiunge**, perché la lista cerca sul codice nello stesso modo di vettori e fornitori;
  * le lunghezze diverse (32/120 contro 50/255) **restano**: allinearle è un `ALTER` di colonna storicizzata senza un
    motivo di modello. Le si scrive come fatto.
* **D-T13-8 — il PSP nella ricerca universale.** Proposta: `PSP` prende `entita_tabella` ed `entita_esistenza` =
  `anagrafiche.psp`, come `VT`, con una riga del CSV `config/tipi_ruoli.csv`. Oggi la ricerca trova il vettore e non il
  PSP, e nulla nel modello giustifica la differenza. ⚠️ Prima di scriverla si rilegge il COMMENT di `entita_esistenza`
  e il lettore `script.fn_get_entita_ruolo_detail`.
* **D-T13-9 — le liste.** Proposta: due viste di dettaglio, `anagrafiche.vw_vettori_dettaglio` e
  `anagrafiche.vw_psp_dettaglio` (`security_invoker`, solo `SELECT` all'app, §19.3), come `vw_fornitori_dettaglio`:
  sono sorgente della lista e colonne verificate dal guard. La vista del PSP porta il **numero dei canali d'incasso
  accesi**, che è anche il motivo per cui un PSP non si spegne. Liste `anagrafiche.vettori` (area `anagrafiche`) e
  `pagamenti.psp` (area `pagamenti`, D-T13-2), id 114 e 115. Colonne: codice, ragione sociale, id fiscale,
  descrizione, stato (`attivo`), creazione, azioni; per il PSP anche i canali accesi.
  **Le chiavi i18n da mettere nei `locales` prima del seed** (team BE/FE, lezione di D-QBE1-7). ⚠️ Elenco superato:
  quello giusto (`col_attivo` e non `col_stato`, più `col_data_update`) è in §31.7:
  `anagrafiche.vettori.col_codice`, `…col_ragione_sociale`, `…col_id_fiscale`, `…col_descrizione`, `…col_stato`,
  `…col_data_insert`; `pagamenti.psp.col_codice`, `…col_ragione_sociale`, `…col_id_fiscale`, `…col_descrizione`,
  `…col_stato`, `…col_canali_attivi`, `…col_data_insert`; `common.col_azioni` c'è già.
* **D-T13-10 — area e permessi.** Due righe in `config.area_model_overrides`: il vettore in `anagrafiche` e il PSP in
  `pagamenti`. ⚠️ `app_label` e `model_name` li decide il BE (il fornitore è `anagrafiche/fornitore`): si chiedono al
  team BE/FE prima del giro. Proposta: `anagrafiche/vettore`, `pagamenti/psp`.
* **D-T13-11 — il modello «una scrittura = un verbo».** Le due tabelle sono scrivibili dall'app, come i fornitori.
  PROJECT_CONTEXT dice che un dominio passa al verbo «quando un cantiere tocca le sue scritture». (a) **Fuori da T13**:
  la madre aggiunge una porta di nascita ma non cambia chi scrive, e portare al verbo vettori e PSP senza fornitori e
  clienti lascerebbe `anagrafiche` a metà. (b) Dentro: un guard nelle madri e un verbo per descrizione e `attivo`, con
  la revoca della scrittura diretta. **Proposta (a)**, con la riga nel registro dei residui: «`anagrafiche` sul verbo,
  per tutte le specializzazioni insieme». ⚠️ Il registro tiene i residui dei brief **chiusi**: la voce ci entra
  all'archiviazione di questo brief, ed è scritta come debito in §11.

**Garanzie ritirate** (D-T13-7): `trgfn_vettori_normalize` non garantisce niente, perché il corpo è vuoto,
quindi nessun lettore perde nulla. Il resto del giro aggiunge porte e letture.

#### 31.5.3 Il piano del giro (via di Tid il 2026-11-29; D-T13-10 coi nomi proposti, D-T13-9 strada c; range `20261128-52 … -60`)

1. pgTAP rosso nuovo (`anagrafiche/test-crea-vettore-psp-v1.sql`): la nascita di ciascuno su un soggetto esistente,
   ruolo e riga in un colpo solo, il codice generato e quello dato, la chiave fuori elenco, la `descrizione` assente,
   il doppione, la natura non ammessa (PSP su PF), gli indirizzi passati (e quello copiato, con un requisito
   **costruito** nel test); per il fornitore, la regressione del BB.
2. `20_code/anagrafiche`: il BB di D-T13-5, le due madri, `fn_crea_fornitore` come involucro.
3. `20_code/anagrafiche`: il ritiro di `trgfn_vettori_normalize`; `00_schema`: `ix_psp_codice_trgm`.
4. `20_code/anagrafiche`: le due viste di dettaglio.
5. I CSV: `ui` (due liste, due preset, le colonne), `config/area_model_overrides`, `config/tipi_ruoli` (D-T13-8).
6. La doc: le pagine `manual/` del BB, delle madri e delle viste; `soggetti-e-ruoli-anagrafici` (come nasce una
   specializzazione, e il «Vedi anche» con le tre madri); `gestione-ddt` e `gestione-dei-pagamenti` lato DB.
7. Prova sullo scratch (`scripts/prova_changeset.py … --pgtap`, più la regressione dei pgTAP che chiamano
   `fn_crea_fornitore`); apply di Tid; baseline B-7.
8. La richiesta al team BE/FE: §31.4, più le chiavi i18n di D-T13-9 **prima** del seed, e la risposta su
   `app_label` e `model_name` (D-T13-10) prima del giro.

### 31.6 Che cosa è scritto (2026-11-29: provato sullo scratch, applicato da Tid, pgTAP verdi, doc rigenerata)

Range `20261128-52 … -60`, occupato coi segnaposto. Usati `-52 … -59`; **il `-60` è tolto** ed è libero.

| File | Che cosa |
| --- | --- |
| `00_schema/anagrafiche/20261128-52` | `ix_psp_codice_trgm`, GIN trigram sul codice del PSP (D-T13-7) |
| `20_code/anagrafiche/20261128-53` | il ritiro di `trg_vettori_norm_ins_upd` e `trgfn_vettori_normalize`, corpo vuoto (D-T13-7) |
| `20_code/anagrafiche/20261128-54` | il building block `anagrafiche.fn_crea_specializzazione_ruolo` (D-T13-5): forma, chiavi ammesse, ruolo, riga, contatto, indirizzi; gli errori della chiamata e delle chiavi nominano la porta (`p_porta`) |
| `20_code/anagrafiche/20261128-55` | `fn_crea_fornitore` diventa un involucro del BB: firma, errori e comportamento invariati, `ROWS 1` invece di 1000 (dichiarato) |
| `20_code/anagrafiche/20261128-56`, `-57` | le madri `fn_crea_vettore` e `fn_crea_psp`, con la firma del fornitore (D-T13-3); chiavi `codice` e `descrizione`; `descrizione` obbligatoria dal NOT NULL (D-T13-4); doppione dai vincoli (D-T13-6) |
| `20_code/anagrafiche/20261128-58`, `-59` | `vw_vettori_dettaglio` e `vw_psp_dettaglio` (`security_invoker`, `GRANT SELECT` all'app); la seconda con `canali_attivi` (D-T13-9) |
| `ui/lista_definizione.csv`, `lista_preset.csv` | le liste 114 `anagrafiche.vettori` e 115 `pagamenti.psp` (`schema_dati` `anagrafiche`), coi preset 114 e 115 |
| `ui/lista_colonna.csv`, `lista_preset_colonna.csv` | colonne 1170-1179 (vettori) e 1180-1190 (PSP); nel preset codice, ragione sociale, id fiscale, descrizione, attivo, (canali accesi), creazione, azioni |
| `config/area_model_overrides.csv` | `anagrafiche/vettore` → area 1, `pagamenti/psp` → area 7 (D-T13-10, coi nomi proposti) |
| `config/tipi_ruoli.csv` | `PSP`: `ricerca_visibile` `true`, `entita_tabella` ed `entita_esistenza` = `anagrafiche.psp`, come `VT` (D-T13-8) |
| `db/pgtap/anagrafiche/test-crea-vettore-psp-v1.sql` | nuovo, plan 22 |
| `db/pgtap/script/test-fn-guard-campi-ammessi-v1.sql` | il test 11 (le porte chiamano il guard): `fn_crea_fornitore` lascia il posto al BB, che chiama il guard a nome della madre |
| pagine `manual/` | nuove: `fn_crea_specializzazione_ruolo`, `fn_crea_vettore`, `fn_crea_psp`, `vw_vettori_dettaglio`, `vw_psp_dettaglio`; aggiornate: `fn_crea_fornitore`, `vettori`, `psp`, `trgfn_resellers_normalize` (il link alla sorella ritirata); **cancellata** `trgfn_vettori_normalize` (standard-guide: la pagina di un oggetto ritirato si cancella) |
| guide | `soggetti-e-ruoli-anagrafici` (§«Come nasce una specializzazione», «Vedi anche» con il BB e le tre madri, che chiude l'orfano `fn_crea_fornitore`), `gestione-ddt` e `gestione-dei-pagamenti` (come nasce il vettore e il PSP, la lista dei PSP) |

* **Scelte prese scrivendo.**
  * **D-T13-8 prende anche `ricerca_visibile`.** Senza, il PSP non sarebbe nel selettore della ricerca universale, e
    la decisione («la ricerca trova il PSP come il vettore») resterebbe a metà. Con `entita_esistenza` il PSP si
    comporta come il vettore: un ruolo `PSP` senza la sua riga non compare nella ricerca. I tre lettori
    (`script.fn_search_soggetti_universale`, `fn_get_entita_ruolo_detail`, `fn_predicato_soggetto_ruolo_visibile`)
    leggono le colonne in modo generico, senza un ramo per tipo: niente da adeguare lato DB.
  * **Le chiavi i18n dell'«attivo» sono `col_attivo`, non `col_stato`** come scritto in D-T13-9: la colonna è un
    booleano «Attivo», come nei canali d'incasso (`pagamenti.canali.col_attivo`). L'elenco giusto è in §31.7.
  * **`canali_attivi` conta i canali che chi legge vede**, perché `pagamenti.enti_incasso` è sotto RLS e la vista è
    `security_invoker`. Il guard di spegnimento li conta tutti, da DEFINER: un operatore con un perimetro stretto può
    leggere 0 e ricevere il rifiuto. È scritto nel COMMENT e nella pagina della vista. Il conteggio è una sottoquery
    raggruppata, letta una volta, non per riga sotto la policy.
  * **`ROWS 1`** sul BB, sulle due madri nuove e sul fornitore (linee-guida-sql §13.6): una riga sempre.
* **La prova** (`scripts/prova_changeset.py` sullo scratch, coi changeSet `-52 … -59`):
  * `test-crea-vettore-psp-v1`: senza, interrotto (le madri non ci sono); con, **22 ok su 22**;
  * regressione, identici senza e con: `test-fn-crea-fornitore-v1` (21), `test-indirizzi-obbligatori-mancanti-v1`
    (11), `test-fornitore-privato-indirizzi-v1` (24), `test-indirizzi-obbligatori-ripiego-e-cancellazione-v1` (27),
    `test-automazione-attivo-inclusioni-v1` (12), `test-indirizzo-obbligatorio-mancante-frase-v1` (10),
    `test-search-regola-unica-visibile-v1` (17), `test-vettori-gen-codice` (6), `test-ruolo-acceso-v1` (22),
    `rls/test-rls-viste-security-invoker` (7), `test-corpo-funzione-senza-commenti-v1` (15),
    `test-comment-al-presente-v1` (8). `test-fn-guard-campi-ammessi-v1`: senza, interrotto al test 11 (il BB non
    c'è); con, 13 su 13;
  * ⚠️ `dbops/test-viste-app-solo-select-v1` ha un rosso **nuovo solo nella prova**: le viste nascono coi privilegi
    di default dello schema (`zeroerp_app=arwd`), e le riporta a `SELECT` il loop dei grant (§11.8), che la prova non
    esegue. Con `90_end/ci_apply/20260205-41` in coda: identico senza e con (3 ok, 2 rossi già presenti senza il
    giro);
  * le preCondition di `-55 … -57` risultano false lette **prima** dell'estratto (il BB nasce in `-54`): sul database
    che le incontra, nell'ordine, sono vere;
  * guardrail dei changeSet (forme, COMMENT al presente, `runOnChange`, preCondition sul seed, DDL sui trigger
    dell'automazione, grant ai ruoli batch, v1), preambolo e testo di catalogo dei pgTAP: verdi. CSV: campi contati
    dopo l'ultima modifica (13, 12, 26, 5, 4, 12), nessun ritorno carrello;
  * ⚠️ **il caricamento dei CSV non si prova**: lo vede solo l'apply (le liste, le aree, la riga del PSP);
  * ⚠️ `scripts/check_i18n_keys.py` è **rosso** sulle 15 intestazioni nuove: il rosso accettato di D-T13-9 **c**, si
    chiude con le chiavi del team BE/FE (§31.7).
* **Guide verificate** (`scripts/guide_coinvolte.py` sui file del giro): le tre aggiornate sopra; `gestione-degli-indirizzi`,
  `configurazione-liste`, `architettura-permessi-e-autorizzazioni`, `automazione-db`, `pgtap-come-si-scrive-un-test`
  e le altre restituite (dai CSV di `ui` e `config`, che nominano molte tabelle) **coerenti**: il giro non introduce
  una forma nuova di lista, di area o di test.
* **Garanzie ritirate:** `trgfn_vettori_normalize` non garantiva niente (corpo vuoto). Il PSP nella ricerca universale
  cambia una lettura: un ruolo `PSP` senza la sua riga non si vede più nella ricerca. I lettori lato DB sono generici
  (sopra); il censimento applicativo è in §31.7.
* **Dopo l'apply** ✅ (Tid, 2026-11-29): `20261128-52 … -59` applicati su dbdev alle 23:29 (letti nel
  `databasechangelog`), pgTAP verdi, doc auto-generata rigenerata (le schede `funzioni/fn_crea_specializzazione_ruolo`,
  `fn_crea_vettore`, `fn_crea_psp`, `views/vw_vettori_dettaglio`, `vw_psp_dettaglio`). I CSV sono caricati: liste 114 e
  115 con 21 colonne, le due righe di `config.area_model_overrides`, il PSP con `entita_esistenza` `anagrafiche.psp`
  e `ricerca_visibile` vero.
  * ⚠️ **Le due viste nuove hanno ancora `zeroerp_app=arwd` su dbdev** (letto su `pg_class.relacl`;
    `vw_fornitori_dettaglio` e `vw_soggetti_ruoli_stato` hanno `r`). È lo stesso fatto della prova: le riporta a
    `SELECT` il loop dei grant `90_end/ci_apply/20260205-41`, che su dbdev è girato l'ultima volta alle 19:33 e non
    con questo migrate. ⚠️ Superato da §31.8: `ci_apply` è girato (23:40), ma il -41 era `runOnChange` e non è
    ripartito.
  * Il migrate è stato lungo, non bloccato: alle 23:2x la sessione JDBC era `idle in transaction` sul loader di
    `ui/lista_colonna.csv` (un `UPDATE` per riga), senza nessun `pg_blocking_pids`.
  * Baseline B-7 ✅ (Tid, 2026-11-30): fatta, nessuna riga da allineare (il giro non ha codici nuovi).

### 31.7 La richiesta al team BE/FE (aperta il 2026-11-29: il DB è applicato)

1. **Le chiavi i18n nei due `locales`**, che chiudono il rosso di `check_i18n_keys` (D-T13-9 c):
   `anagrafiche.vettori.col_codice`, `col_ragione_sociale`, `col_id_fiscale`, `col_descrizione`, `col_attivo`,
   `col_data_insert`, `col_data_update`; `pagamenti.psp.col_codice`, `col_ragione_sociale`, `col_id_fiscale`,
   `col_descrizione`, `col_attivo`, `col_canali_attivi`, `col_data_insert`, `col_data_update`. `common.col_azioni`,
   `common.codice_fiscale` e `common.partita_iva` ci sono già.
2. **I modelli dei permessi**: `anagrafiche/vettore` (area Anagrafiche) e `pagamenti/psp` (area Pagamenti) sono in
   `config.area_model_overrides` (D-T13-10): le due porte del BE usano questi nomi.
3. **Le due gestioni** (§31.4), sulle liste `anagrafiche.vettori` e `pagamenti.psp` (viste `vw_vettori_dettaglio`,
   `vw_psp_dettaglio`):
   * creazione da `anagrafiche.fn_crea_vettore(p_soggetto_id, p_campi, p_contatto, p_indirizzi)` e
     `anagrafiche.fn_crea_psp(…)`, `RETURNS TABLE (vettore_id | psp_id, soggetto_ruolo_id)`; in `p_campi` solo
     `codice` (facoltativo) e `descrizione` (obbligatoria);
   * PATCH di `descrizione` e `attivo` sulla tabella, come oggi per i fornitori;
   * i rifiuti da tradurre, nessuno ricopiato nel BE: `E_CAMPO_NON_AMMESSO`, `E_SCRIPT_CHIAMATA_NON_VALIDA`,
     `E_RUOLO_NATURA_NON_AMMESSA` (un PSP su una persona fisica), il NOT NULL della `descrizione` (23502), i vincoli
     `uq_vettori_ruolo`, `uq_vettori_codice`, `uq_psp_ruolo`, `uq_psp_codice` (tradotti per nome, come quelli del
     fornitore), `E_PSP_ENTI_INCASSO_ATTIVI`, `E_CODICE_NON_MODIFICABILE`, `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`;
   * la colonna «Canali accesi» conta i canali che l'operatore vede: il rifiuto dello spegnimento può arrivare anche
     con 0 a video (§31.6).
4. **La ricerca universale trova il PSP** (D-T13-8): censire i lettori applicativi che contano su «il tipo `PSP` non
   è nel selettore della ricerca» o su «un ruolo `PSP` si vede anche senza la sua riga» (attesi: nessuno), e
   verificare che il dettaglio del PSP dalla ricerca si mostri (`script.fn_get_entita_ruolo_detail` ora risponde con
   la riga di `anagrafiche.psp`).
5. **`fn_crea_fornitore`**: contratto invariato (firma, campi, errori); i test BE dei fornitori
   (`test_fornitori_service`, `test_clienti_fornitori_scrittura_db`, `test_regime_fiscale_spento_db`) restano la
   prova lato applicativo.
6. Le guide lato applicativo: dove si gestiscono vettori e PSP (`gestione-ddt`, `gestione-dei-pagamenti`).

### 31.8 Il loop dei grant torna `runAlways` (2026-11-29: scritto; provato da Tid con `ci-local` e sull'update di dbdev)

**Il fatto.** Dopo l'apply di T13 su dbdev, `vw_vettori_dettaglio` e `vw_psp_dettaglio` hanno `zeroerp_app=arwd`: i
privilegi di default dello schema `anagrafiche`. Su dbdev l'update del wrapper gira senza `--contexts`
(liquibase-setup-workflow §6.1) ed esegue anche `ci_apply`: alle 23:40 sono ripartiti `20260926-10` e `20260912-31`,
che sono `runAlways`, ma non `90_end/ci_apply/20260205-41`, che era `runOnChange` ed è ripartito l'ultima volta alle
19:33, quando il giro dello storico ne ha cambiato il corpo. La sua testata diceva «gira a ogni passata»: non era vero.
Su dbdev, quindi, ogni vista nuova restava aperta in scrittura all'app finché qualcuno non toccava il loop. In CI no:
il database è nuovo a ogni build e il -41 gira la prima volta. Sullo scratch nemmeno: `ci-local.sh` rilancia il
provisioning (`provision_db_roles.sql`, la terza sede della postura delle viste), e le due viste hanno `r`.

**La storia.** `runAlways: false` dal 2026-02-05 (`3b73a83e2`), `runOnChange: true` con `# runAlways: true` commentato
dal 2026-05-08 (`92aa1a26c6`, «Completato sviluppo db personalizzazioni liste»). Il motivo non è scritto in nessun
commit, nella testata né nei documenti di `work-done/` e `work-in-progress/`. Il `runAlways` tolto nel giro 1 dello
storico è un altro, `90_end/20260902-10` di `fn_grant_storico_shadows`: si è ritirato con la funzione, perché la sua
preCondition `HALT` la pretendeva (brief-db-storico-scrivibile-dall-app §5.1.1).

**La decisione** (Tid, 2026-11-29, strada 2): il -41 torna `runAlways`, come le altre reti di `ci_apply`. Scritto: nel
file `runOnChange: true` e il commento diventano `runAlways: true`, `validCheckSums: ANY` resta, la testata dice come
gira davvero. Il corpo non cambia. Il guardrail `runOnChange` è verde (nessun `dbms:`).

**La prova** (Tid: `scripts/ci-local.sh` chiede `sudo` per il provisioning, e dalla sessione non si dà):

1. `scripts/ci-local.sh --ci-apply` due volte di fila, incrementale. Atteso: le due corse finiscono pulite, e dopo
   ciascuna `databasechangelog` ha il -41 con `dateexecuted` nuovo (`RERAN`);
2. se c'è tempo, `scripts/ci-local.sh --fresh --ci-apply`, che è la forma della CI: serve a escludere l'errore che si
   ricorda sullo scratch, quello che non è scritto da nessuna parte;
3. `scripts/testpgtap.sh` su `db/pgtap/dbops/test-viste-app-solo-select-v1.sql` e
   `db/pgtap/dbops/test-registri-append-only-postura-v1.sql` sullo scratch: come prima;
4. su dbdev, l'update del wrapper da `db/`: il -41 riparte, e le due viste passano a `r`.

**Costo:** il loop gira a ogni update di dev e a ogni passata `ci_apply` (sullo scratch, alle 19:33, è durato tre
decimi di secondo, letto dal `databasechangelog`).

**L'esito** ✅ (Tid, 2026-11-29/30):

* `ci-local` sullo scratch: il -41 riparte (`RERAN` alle 23:58:55), corse pulite;
* l'update di dbdev: il -41 riparte (`RERAN` alle 23:55:55) e le due viste nuove passano a `zeroerp_app=r`, come
  `vw_fornitori_dettaglio` (letto su `pg_class.relacl` di tutti e due i database);
* `test-viste-app-solo-select-v1` e `test-registri-append-only-postura-v1`: verdi;
* ⚠️ un rosso emerso col runner, `dbops/test-storico-scope-policy-v1`, **non dipende da questo passaggio**: il trigger
  dello storico è riservato al proprietario dal giro 1 dello storico (`REVOKE` su dbdev dalle 19:33:14), e il test lo
  montava come app. Corretto e registrato in
  [brief-db-storico-scrivibile-dall-app](../work-done/2026/brief-db-storico-scrivibile-dall-app.md) §5.1.1 (2026-11-30).
* Resta da sapere se `scripts/ci-local.sh --fresh --ci-apply` (la forma della CI) è stato lanciato: se no, lo dice la
  CI della PR.

### 31.9 Il giro BE/FE di §31.7 (2026-11-30: fatto e provato su `dev/backend-tid`, da committare)

**Fatto.** §31.7 punto 1: le quindici chiavi `anagrafiche.vettori.col_*` e `pagamenti.psp.col_*` nei due `locales`;
`scripts/check_i18n_keys.py` è pulito (938 intestazioni tradotte, parità it/en). Il rosso accettato di D-T13-9 **c** è
chiuso.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sui sette oggetti del giro):
[soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md), [gestione-ddt](../../guide/gestione-ddt.md),
[gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md): **coerenti** sul DB (come nasce, il PSP che non si
spegne coi canali accesi), **indietro** sul lato applicativo (nessuna dice dove si gestiscono vettori e PSP): si
aggiornano in questo giro (§31.7 punto 6).

**La regola del 2: la proposta per Tid (D-BE-T13-1).** Con vettori e PSP le gestioni della stessa forma diventano tre,
come le madri lo sono diventate a DB (D-T13-5). La copia è di **significato** («come nasce una specializzazione», «una
specializzazione con `descrizione` e `attivo` si elenca, si apre, si spegne»), non solo di testo. Proposta (a):

* **BE.** Una configurazione per specializzazione (tabella, vista, madre, vincoli da tradurre, chiavi ammesse,
  colonne di ordinamento e di ricerca) e tre pezzi sopra di lei, in `apps/anagrafiche/`: il repository (la madre,
  la lista e il dettaglio sulla vista, la PATCH di `descrizione` e `attivo`), il service (le chiavi della creazione,
  contatto e indirizzi inline, la traduzione dei vincoli) e la factory delle view (lista e creazione, dettaglio e
  PATCH, export). Il vettore in `anagrafiche` (`/anagrafiche/vettori/`), il PSP in `pagamenti` (`/pagamenti/psp/`),
  con `model_permission` `anagrafiche/vettore` e `pagamenti/psp`. **Il fornitore passa dal service nello stesso
  giro per la sola nascita** (soggetto, contatto, indirizzi, madre, vincoli). Lista, dettaglio e PATCH del fornitore
  restano suoi: portano stato, pagamento, regime, e non sono la stessa cosa.
* **FE.** Un composable della nascita (il soggetto scelto, contatto e indirizzo inline col requisito del ruolo, la
  validazione, il pezzo di payload), montato anche da `FornitoreDrawer` nello stesso giro. Poi un drawer e una lista
  della specializzazione, configurati: soggetto, codice (se manuale), `descrizione`, `attivo` in modifica; lista
  configurabile con ricerca, export, kebab con «Disattiva»/«Riattiva» (`useAzioniAttivo`) e i sotto-drawer del ruolo.
  Due store da `createCrudStore`. `rottaListaTipoRuolo` porta `VT` e `PSP` alle loro liste (il dettaglio dalla
  ricerca universale, §31.7 punto 4).
* (b) In alternativa: BB fra vettore e PSP soltanto, col fornitore com'è. È più piccolo, ma lascia la nascita del
  fornitore come copia di quella che il BB porta.

**Decisione:** D-BE-T13-1 **(a)** (Tid, 2026-11-30, «ok (a), procedi»).

#### 31.9.1 Che cosa è scritto (2026-11-30: provato, da committare)

| Lato | File | Che cosa |
| --- | --- | --- |
| BE, BB | `apps/anagrafiche/db/specializzazioni_repository.py` | `SorgenteSpecializzazione` (tabella, madre, colonna dell'id, vista, lista, colonne extra) per fornitore, vettore, PSP; `SpecializzazioniRepository`: la madre, lista e dettaglio sulla vista, PATCH di `descrizione` e `attivo` |
| BE, BB | `apps/anagrafiche/services/specializzazioni_service.py` | `nasci_specializzazione` (soggetto, contatto, indirizzi, madre, vincoli per nome) e `SpecializzazioniService` (lista, dettaglio, nascita, PATCH) |
| BE, BB | `apps/anagrafiche/api/views_specializzazioni.py` | le **basi** delle view (lista e nascita, dettaglio e PATCH, export). Basi e non factory: i presidi leggono `lista_codice` letterale dal sorgente; `__init_subclass__` rifiuta all'import un letterale diverso dalla lista della sorgente |
| BE | `apps/anagrafiche/api/views_vettori.py`, `apps/pagamenti/api/views_psp.py`, le due `urls` | `/api/v1/anagrafiche/vettori/` (`anagrafiche/vettore`) e `/api/v1/pagamenti/psp/` (`pagamenti/psp`), con `…/export/` e `…/<id>/` |
| BE | `fornitori_service.py`, `fornitori_repository.py` | la nascita del fornitore passa da `nasci_specializzazione` (`SPEC_FORNITORE`, senza ripiego per il regime); `FornitoriRepository.crea_fornitore` ritirato. Contratto invariato |
| FE, BB | `anagrafiche/composables/useNascitaRuolo.js`, `NascitaSoggettoSezione.vue`, `NascitaRecapitiSezione.vue` | la nascita lato drawer: soggetto, contatto e indirizzo inline, validazione, payload. Montati da `FornitoreDrawer` e dal drawer delle specializzazioni |
| FE, BB | `SpecializzazioneDrawer.vue`, `SpecializzazioniSearchTable.vue`, `SpecializzazionePagina.vue`, `SottoDrawerRuolo.vue` | drawer, lista (ricerca, filtro «attivo», export, kebab con `useAzioniAttivo` e sotto-drawer del ruolo) e pagina, configurati dalle prop. `SottoDrawerRuolo` è estratto da `FornitoriView`, che lo monta |
| FE | `VettoriView.vue`, `PspView.vue`, store `vettori`/`psp`, client API, rotte, menu, icone (`NAV_ICONS.VETTORI` `pi-truck`, `NAV_ICONS.PSP` `pi-qrcode`), `READONLY_MODELS` e `TAB_ENTITIES`, i18n | le due schermate: Anagrafiche → Vettori, Pagamenti → PSP |
| FE | `core/navigation.js`, `SearchDrawer.vue`, `useSearchDetail.js` | la ricerca universale apre il drawer del vettore o del PSP: `rottaListaTipoRuolo` porta `VT` e `PSP` alle loro liste, e l'id arriva dal ramo generico di `script.fn_get_search_detail` (`entita_detail.entita_id`, copiato sulle righe) |
| Presidi | `test_liste_configurabili_seed`, `test_ricerca_full_seed`, `test_catalogo_oggetti_rotte` | le due liste (whitelist e ricerca dalla sorgente) e i due oggetti (perimetri `anagrafiche/vettori/` e `pagamenti/psp/`) |
| Doc | cataloghi BB BE e FE e indici rigenerati; `api_vettori.md`, `api_psp.md`, `api.md`; guide `gestione-ddt` e `gestione-dei-pagamenti` | |

**Le prove** (2026-11-30): test nuovi `test_specializzazioni_db` (4, sul DB vero: nascita, lista, PATCH, doppione,
descrizione assente, PSP su persona fisica rifiutato dal DB), `test_specializzazioni_service` (7),
`test_specializzazioni_api` (4 × 2 rotte); regressione verde su `test_fornitori_service` (23, adeguato: la nascita
si finge sul repository del BB), `test_clienti_fornitori_scrittura_db`, `test_regime_fiscale_spento_db`,
`test_creazioni_dalle_madri_db`, `test_contatto_predefinito_db`, `test_email_suggerita_db`, API dei fornitori, i
presidi di seed, export, perimetro e rotte, ricerca universale e API di Pagamenti. mypy a cricchetto: nessun rilievo
nuovo. FE: eslint pulito, vitest dei due domini (133) e degli spec nuovi o toccati (`useNascitaRuolo`,
`useSearchDetail`, `navigation`, `icone`, `i18n`), `vite build` verde, `check_i18n_keys` pulito.

**§31.7 punto per punto:** 1 chiavi i18n ✅; 2 modelli dei permessi ✅ (BE e `READONLY_MODELS`); 3 le due gestioni ✅;
4 la ricerca universale ✅: nessun lettore applicativo contava sul PSP assente (il selettore legge i tipi visibili dal
DB, il picker del canale legge i ruoli accesi), e il dettaglio dalla ricerca apre il drawer; 5 `fn_crea_fornitore`
✅, contratto invariato e test dei fornitori verdi; 6 guide ✅.

**Guide verificate** sui file del giro: `gestione-ddt` e `gestione-dei-pagamenti` **indietro**, aggiornate (dove si
gestiscono); `soggetti-e-ruoli-anagrafici` **coerente** (dice già dove stanno le due liste). **Orfani** (da
`guide_coinvolte.py`): i due endpoint `/api/v1/anagrafiche/vettori/` e `/api/v1/pagamenti/psp/` non li cita nessuna
guida, come oggi `/api/v1/pagamenti/canali-incasso/`; le pagine API li descrivono. Decide Tid se serve altro.

#### 31.9.2 Il collaudo a video (Tid)

1. Anagrafiche → **Vettori**: «Nuovo», scegliere una società col resolver, descrizione, salvare: il codice `VET-…`
   arriva generato, il drawer passa in modifica. Senza descrizione: l'errore sul campo.
2. Lo stesso soggetto una seconda volta: «Esiste già un vettore per questo soggetto».
3. Dal kebab «Disattiva» e «Riattiva»; la bolla nuova non propone il vettore spento.
4. Pagamenti → **PSP**: «Nuovo» su una società; su una persona fisica il rifiuto della natura.
5. Un PSP usato da un canale acceso: «Disattiva» rifiutato col messaggio del DB; spento il canale, il PSP si spegne.
6. Ricerca universale col tipo «Vettore» e poi «Payment service provider»: «imposta contesto» apre il drawer.
   Anche **dalla lista dei vettori stessa** (il drawer si apre) e dalla lista dei clienti cercando un vettore (si
   passa ai vettori): D-BE-T13-3, §31.9.4.
9. Il **chip di contesto** in topbar dopo «imposta contesto»: l'icona e il colore del ruolo (cliente azzurro col
   suo segno, fornitore arancio, vettore il camion), non più il segno generico grigio (§31.9.4).
12. «Nuovo» su clienti, fornitori, vettori, PSP, emittenti fiscali e operatori: si apre la sola ricerca del soggetto, senza il drawer di creazione che si
    intravede dietro; il drawer compare dopo la scelta. «Chiudi» senza scegliere chiude
    anche la creazione; scelto un soggetto, «Cambia» e poi «Chiudi» sulla ricerca lasciano il drawer aperto (§31.9.5).
10. Area Accessi → «Altri accessi»: da una veste cliente o fornitore «Apri scheda» apre il drawer, anche se la
    lista d'arrivo era già aperta in un'altra scheda (§31.9.4).
11. Il kebab di riga di clienti, fornitori, soggetti, vettori, PSP: le voci «Soggetto» (non in soggetti),
    «Contatti», «Indirizzi», «Conti bancari» come prima (§31.9.4).
7. **Fornitori**: «Nuovo» con contatto e indirizzo inline, come prima (la nascita è passata dal BB).
8. **Clienti**: dal kebab di riga «Contatti», «Indirizzi», «Conti bancari» di un cliente con istanza di servizio:
   si aprono sull'istanza come prima (la vista monta `SottoDrawerRuolo`, §31.9.3).

#### 31.9.3 La verifica (2026-11-30, `/verifica`, sessione nuova)

**Corretto:**

* **La ricerca universale non apriva mai il drawer di vettore e PSP.** `useSearchDetail` leggeva
  `entita_detail.entita_id`, che il DB non scrive: `script.fn_get_entita_ruolo_detail` dà
  `{tipo_ruolo, righe: [{…, entita_id}]}`, letto sul DB vero (vettore e PSP costruiti in transazione annullata).
  Lo spec era verde perché fingeva la forma supposta. Ora si legge `entita_detail.righe[].entita_id`, con una
  sola entità per il ruolo (vettore e PSP sono unici sul ruolo; con più righe l'id non si indovina). Lo spec finge
  la forma presa dal DB, e col codice di prima è rosso.
* **L'export scriveva «Sì»** nel filtro `attivo`, mentre le celle dicono «Si» (`format_bool` di
  `locale_formatters`, la sede delle etichette booleane). Ora passa dal BB; test nuovo
  `test_export_filtro_attivo` sulle due rotte (l'export non aveva test), rosso col letterale.
* **`ClientiView` teneva una copia dei quattro sotto-drawer** che `SottoDrawerRuolo` sostituisce: la differenza
  era l'istanza di servizio della riga. Il BB la porta (`istanza_utility_id`, assente → `null`, il default dei
  tre drawer) e la copia è ritirata. Spec nuovo `SottoDrawerRuolo.spec.js`, rosso senza l'istanza. Catalogo FE e
  indice aggiornati.
* `api_vettori.md`, `api_psp.md`: l'ordinamento senza `order_by` è `ragione_sociale_completa` (a parità `id`),
  non «quello di partenza del preset».

**Prove:** ruff pulito; BE 78 test verdi col DB vero (`ZEROERP_TEST_DB_E2E=1`: specializzazioni service, API, DB,
`test_fornitori_service`, i tre presidi); FE vitest di `anagrafiche`, `pagamenti`, `useSearchDetail`, `navigation`
(155), eslint, `check_i18n_keys`, `check_classi_morte`, `vite build` verdi.

**Guide verificate:** le stesse tre di §31.9.1, stesso esito (`guide_coinvolte.py --oggetti` sui sette oggetti
più `script.fn_get_search_detail` e `script.fn_get_entita_ruolo_detail`, che nessuna guida cita: dettaglio interno
della ricerca).

**Da decidere (Tid):**

* **D-BE-T13-2 — regola del 2, le quattro voci di kebab del ruolo.** «Soggetto», «Contatti», «Indirizzi»,
  «Conti bancari» (etichetta, icona, conto spento se `conto_bancario` è BLOCCATO) sono scritte uguali in
  `ClientiSearchTable`, `FornitoriSearchTable`, `SpecializzazioniSearchTable` (e tre su quattro in
  `SoggettiSearchTable`). Proposta: un BB accanto a `SottoDrawerRuolo` che dà le voci, coi quattro adottanti nello
  stesso giro. Oggi la lista di vettori e PSP usa l'etichetta `anagrafiche.fornitori.gestisci_soggetto`.
* **D-BE-T13-3 — «imposta contesto» da una lista di ruolo.** `SearchDrawer` non naviga quando la pagina corrente è
  in `CONTEXT_AWARE_ROUTES` (tutte le liste d'arrivo), ma le cinque viste aprono il drawer solo su
  `route.fullPath`, che non cambia. Effetto: dalla lista dei vettori un vettore cercato filtra la lista senza aprire
  il drawer, e un cliente cercato lascia l'operatore sui vettori. Difetto anteriore a T13, che lo estende a due
  pagine. Proposta: navigare quando la pagina corrente non è la lista d'arrivo del tipo, e un BB per il watcher del
  deep-link (oggi in `ClientiView`, `FornitoriView`, `SoggettiView`, `SpecializzazionePagina`) che reagisca anche a
  `ctx.entitaId`.

**Fuori perimetro, segnalato:** `TIPO_RUOLO_ICONS` e `TIPO_RUOLO_SEVERITY` (store `context`) hanno chiavi
`CLIENTE`, `VETTORE`…, ma il contesto porta il codice del DB (`CL`, `VT`, `PSP`): l'icona e il colore del chip di
contesto cadono sempre sul ripiego.

⚠️ D-BE-T13-2, D-BE-T13-3 e il chip: decisi e fatti in §31.9.4.

#### 31.9.4 D-BE-T13-2, D-BE-T13-3 e il chip (2026-11-30: «ok D-BE-T13-2 e D-BE-T13-3, correggi anche il chip»)

* **D-BE-T13-2.** BB nuovo `anagrafiche/composables/useAzioniSottoDrawerRuolo.js`
  (`useAzioniSottoDrawerRuolo(emit, { conSoggetto })` → `azioniSottoDrawer(riga)`): le quattro voci, l'evento
  col nome del tipo di `SottoDrawerRuolo`, il conto spento se `conto_bancario` è BLOCCATO. Le quattro copie
  ritirate (`ClientiSearchTable`, `FornitoriSearchTable`, `SoggettiSearchTable` con `conSoggetto: false`,
  `SpecializzazioniSearchTable`); l'etichetta «Soggetto» è `anagrafiche.soggetti.soggetto`, e le due chiavi
  `anagrafiche.clienti.gestisci_soggetto` e `anagrafiche.fornitori.gestisci_soggetto`, senza più lettori, tolte
  dai `locales`.
* **D-BE-T13-3.** Nessun BB nuovo per il watcher: c'era già `useIngressoDaQuery` (`?open=`), che regge la stessa
  rotta, KeepAlive e il deep-link ripetuto. `ingressoListaTipoRuolo` (`core/navigation.js`, accanto a
  `rottaListaTipoRuolo`) dà `{ name, query }` con `?search=` e `?open=` (l'entità del ruolo, o il soggetto sulla
  lista dei soggetti); la usano `SearchDrawer` (naviga **sempre**: `CONTEXT_AWARE_ROUTES` ritirato) e
  `useSchedaVeste`, che si appoggiava allo stesso watcher. Le cinque viste (`ClientiView`, `FornitoriView`,
  `SoggettiView`, `SpecializzazionePagina` per vettori e PSP) leggono `?open=` con `useIngressoDaQuery` e non il
  contesto. Il contesto resta per il chip; `ctx.entitaId` oggi non ha lettori.
* **Il chip.** `TIPO_RUOLO_ICONS` (`core/navigation.js`) e `TIPO_RUOLO_SEVERITY` (`stores/context.js`) indicizzati
  per `codice_interno` (`TIPO_RUOLO.*`), quello che il contesto porta; c'è anche il PSP (`NAV_ICONS.PSP`).
  Erano indicizzati per `codice` (`CLIENTE`, `DISTRIB`, `BANK`: letti da `config.tipi_ruoli` il 2026-11-30), e
  il chip cadeva sempre sul ripiego.
* **Doc:** catalogo FE (`rottaListaTipoRuolo` · `ingressoListaTipoRuolo`, `useIngressoDaQuery`,
  `TIPO_RUOLO_ICONS`, `useAzioniSottoDrawerRuolo`) e indice rigenerato; frontend-standards §«Ricerca universale →
  lista filtrata».
* **Prove:** spec nuovi o estesi `navigation.spec` (ingresso, icona dal codice interno), `stores/context.spec`
  (il chip), `useAzioniSottoDrawerRuolo.spec`, `useSchedaVeste.spec` (`apriSchedaVeste` con `?open=`): rossi col
  codice di prima (le chiavi `CLIENTE`, il push senza `open`), verdi col nuovo.

#### 31.9.5 Dal collaudo a video (2026-11-30)

* **Lo switch «Attivo» prendeva mezza riga** nel drawer di vettore e PSP: stava dentro `app-input-with-action`,
  che allarga il primo figlio (`flex: 1`). Ora è lo switch standard, da solo nel `form-field`, come nei drawer di
  magazzino; tolto l'`AttivoTag` accanto, che ripeteva lo switch.
* **«Dopo la creazione non mi faceva salvare»** (il PSP 401, `PSP-0000011`). Lo storico (`storico.psp`) dice che il
  PSP è nato al primo «Salva» (11:38:19), poi è stato spento (11:39:05) e riacceso (11:39:19). Dopo la nascita il
  drawer si riapre in modifica, e lì «Salva» si accendeva solo con una modifica (la PATCH vuota è un 400): sembrava
  che la creazione non fosse andata. Il drawer dei fornitori invece lo tiene sempre acceso.
  **D-BE-T13-4 (a)** (Tid, 2026-11-30): in modifica «Salva» sempre acceso, e senza modifiche chiude senza
  chiamare il backend. Spec nuovo `SpecializzazioneDrawer.spec.js`, rosso col codice di prima. Vale per vettore e
  PSP (stesso drawer).
* **Il doppio drawer della creazione.** «Nuovo» apriva un drawer col solo «Cerca soggetto», e il resolver era un
  secondo drawer. Nessuna decisione scritta: è la forma del resolver (`SoggettoResolver`, un drawer autonomo con
  sette consumatori) e del drawer di creazione, che senza soggetto non ha altro da mostrare.
  **D-BE-T13-5 (a)** (Tid, 2026-11-30): in creazione il resolver si apre da solo (`useNascitaRuolo.avvia()`), e
  annullato senza scelta chiude anche la creazione (`onAbbandono`); dopo «Cambia» si riapre dal pulsante e chiuderlo
  non abbandona. Vale per fornitori, vettori e PSP (il BB della nascita); cliente, emittente fiscale e operatore
  hanno drawer propri e restano col doppio passaggio, da allineare uno alla volta se Tid lo chiede. Spec esteso
  `useNascitaRuolo.spec.js` (3 casi, rosso senza l'abbandono).
  Seguito dal collaudo (Tid, 2026-11-30): col resolver aperto all'avvio il drawer di creazione si vedeva per un
  attimo col solo pulsante e poi spariva sotto la ricerca. Ora resta chiuso finché manca il soggetto
  (`useNascitaRuolo.inAttesa`) e si apre dopo la scelta; la ricerca è `SceltaSoggettoResolver`, montata accanto
  all'`AppDrawer` (dentro, a drawer chiuso, non si aprirebbe). Non si perde niente: «Cambia» riapre la ricerca dal
  pulsante col drawer aperto. Cliente: per ora non si tocca (Tid); emittente fiscale e operatore: non sono un
  problema per Tid. Spec: `useNascitaRuolo.spec.js` (8° caso) e `SpecializzazioneDrawer.spec.js` (creazione),
  rossi per mutazione.
  **Esteso a emittente fiscale e operatore** (ok Tid 2026-11-30, regola del 2 compresa): il meccanismo è
  estratto da `useNascitaRuolo` nel BB `useSceltaSoggetto` (soggetto, ricerca, `inAttesa`, `avvia`, `cambia`,
  `onAbbandono`, `onScelta`), che `useNascitaRuolo` compone con la stessa interfaccia; la ricerca montata accanto
  al drawer è `SceltaSoggettoResolver`. `EmittenteFiscaleDrawer` e `OperatoreDrawer` lo adottano: si vede la
  sola ricerca, il drawer si apre dopo la scelta; nell'operatore `onScelta` precompila l'email dell'accesso.
  Nessuna funzione persa: il soggetto era già obbligatorio in tutti e due. Spec: `useSceltaSoggetto.spec.js`
  (nuovo, i casi dell'avvio spostati da `useNascitaRuolo.spec.js`), `EmittenteFiscaleDrawer.spec.js` e
  `OperatoreDrawer.spec.js` (creazione: attesa, scelta, abbandono, email), rossi per mutazione. Resta col doppio
  passaggio il solo `ClienteDrawer`, per decisione di Tid (poi allineato anche lui, sotto).
  Guide verificate (`guide_coinvolte.py` sui due drawer e sul BB): `risorse-umane-e-accessi` **indietro** (il passo
  «Nuovo» dell'invito operatore non diceva la scelta della persona), aggiornata; `emittenti-fiscali` e le altre
  coerenti (citano le tabelle di configurazione dei drawer, non il flusso di creazione).
  **Esteso al cliente** (ok Tid 2026-11-30, dopo la verifica): `ClienteDrawer` aveva una **copia sua del BB della
  nascita**, rimasta fuori quando il BB è stato estratto da `FornitoreDrawer` (form inline di contatto e indirizzo,
  aggancio degli indirizzi al soggetto, validazione del contatto, pezzo di payload, fotografia, e le due sezioni
  «Soggetto» e «Contatto/Indirizzo» con lo stesso template): ritirata, il drawer usa `useNascitaRuolo`,
  `NascitaSoggettoSezione`, `NascitaRecapitiSezione` e `SceltaSoggettoResolver`. Restano suoi i campi del billing
  account (utility, punto, categoria, pagamento, garanzia), l'anteprima del ruolo e l'avviso sul contatto a metà.
  Flusso come gli altri: la sola ricerca, il drawer dopo la scelta. Spec nuovo `ClienteDrawer.spec.js` (4 casi:
  attesa e scelta, abbandono, payload con contatto e indirizzi solo se compilati, contatto a metà con l'avviso),
  rosso per mutazione. Guide (`guide_coinvolte.py` sul drawer): coerenti, nessuna descrive il flusso a video
  (`generazione-cliente` è il lato DB). Il resolver che segna «già registrato» resta com'è: per il cliente il segno
  è ancora meno decisivo, un soggetto ha un cliente per billing account.
* **Lasciato com'è (Tid, 2026-11-30):** il resolver propone anche un soggetto che ha già la specializzazione (lo
  segna in rosso, «già registrato», ma lo fa scegliere); il rifiuto arriva al salvataggio dal vincolo del DB. Il
  segno rosso dice «ha il ruolo», non «ha la riga»: un blocco giusto vorrebbe dal DB «la nascita di questo ruolo è
  ammessa», perché il ruolo senza riga si riusa e i clienti sono uno per billing account.

**Decisioni aperte di Tid:** nessuna su §31.9.

## 32. Residui dei giri chiusi (raccolti il 2026-11-30, allo spostamento in archivio; più quelli di T3, 2026-12-01)

Le sezioni §12-§16 e §18-§26 sono in [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md). Qui restano le voci che, in quelle
sezioni, erano ancora aperte il 2026-11-30, col rimando al paragrafo d'origine.

| Da | Che cosa | A chi |
| --- | --- | --- |
| §18.4 | Le pagine delle tre ombre di `storico` (`storico/manual/indirizzi.md`, `indirizzi_dettaglio.md`, `stradario.md`) sono nel formato vecchio e dicono cose non vere sullo storico (per esempio «il trigger logga l'eccezione senza bloccare»: la solleva) | la revisione dello schema `storico` |
| §20.6 | **S-T5-a**: `anagrafiche.fn_crea_operatore_v2` decide `E_CREDENZIALE_ALTRA_PERSONA` confrontando `id_fiscale_univoco_cf_piva` con il codice fiscale: per una persona con una ditta individuale l'identificativo è «CF P.IVA», e una veste sulla ditta conta come «un'altra persona». Il confronto va fatto sul codice fiscale | T9, [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md), o il tema dell'operatore: decide Tid |
| §22.7 | Debito residuo dei contatti: la cancellazione di un'istanza lascia la sua unità senza nessuno che la nomini; due contatti nati insieme in un contesto vuoto, in due transazioni, urtano l'indice del predefinito (23505) invece di nascere predefiniti tutti e due | T6 (il brief nuovo, §0 fase 6) |
| §22.7 | T6 tiene il contatto obbligatorio, `soggetti.default_contatto_id` e l'ultimo contatto cancellato; la cancellazione dell'ultimo contatto del soggetto arriva al client come `400 E_DATABASE` (`fk_contatti_anagrafiche`), e il BE aspetta il codice parlante di T6 | T6 |
| §24.8 | Le pagine fuori forma del giro 6 (§24.7) | T11 |
| §24.8 | I casi 4-7 di `test-fn-lookup-utilities-per-ba` dipendono dai dati della macchina | da decidere: un pgTAP che i casi li costruisce |
| §33.8 | `script.fn_codice_dominio` è `IMMUTABLE` e chiama una funzione `VOLATILE` che solleva: la volatilità è restata fuori da D-T3-7, che ha toccato solo `PARALLEL` | T11 |
| §33.7, §33.8 | Da §12.3 restano senza pgTAP il lucchetto del cliente e `fn_guard_campi_ammessi` su `fn_crea_cliente` | un giro di questa revisione: decide Tid |
| §33.8 | `DTEC` e `DISM` non li scrive nessun processo del database, e nessuno riporta un PDP in `ESE`: il guard di D-T3-3-bis presidia uno stato che si scrive a mano | lo sviluppo utility che porterà i processi della rete |
| §33.8 | `script.fn_subentro_cliente` e `fn_disdetta_cliente`: corretti dal periodo inclusivo, non toccati; il resto di S1 | [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md) §6 |
| §25.11 | Su dbdev 466 conti di prova stanno sulla filiale 6 «Banca Zero - Filiale Test pgTAP», con IBAN sintetici che non portano i codici della filiale: la filiale non potrà cambiare codici, né quei conti filiale | Tid: da togliere a mano, se vuole |

## 33. T3 — il cliente e il PDP (2026-11-30: analisi letta sul catalogo di dbdev, decisioni per Tid)

Via di Tid all'analisi: 2026-11-30. Le segnalazioni del tema (§17): S14, S16 (prima metà), S17, S34, S35, S36,
S37 (`vw_pdp`), e il ritiro di `vw_pdp` (R-BE1). S1 va in [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md) (§17.1).
Ogni fatto è letto sul catalogo di dbdev (`pg_get_functiondef`, `pg_get_triggerdef`, `pg_constraint`, privilegi)
il 2026-11-30. Nessun changeSet scritto: aspetta le decisioni e poi il via.

### 33.1 Dove va ciascuna segnalazione

| # | Esito sul catalogo | Dove va |
| --- | --- | --- |
| S1 | ✏️ **Ribaltata il 2026-11-30 (D-T3-9).** Il modello è la chiusura **inclusiva** (Tid): `fn_subentro_cliente` («attivazione nuova − 1») è giusta, i COMMENT M1 sono giusti, ed è sbagliato il corpo di `trgfn_clienti_set_periodo`, che esclude il giorno di chiusura. Il giorno senza cliente nasce da lì | Si corregge **in questo giro** (D-T3-9). [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md) §6 riallineato lo stesso giorno |
| S14 | Regge, ed è più larga: `pdp.cliente_id` non lo scrive **nessuno** (né il DB, né il BE, R-BE2) e non lo legge nessuno, salvo `vw_pdp`, che non ha lettori (R-BE1). Il COMMENT promette «timeline completa nello storico»: l'ombra `storico.pdp` è a `snapshot`, e lì il valore è sempre NULL | D-T3-1 |
| S14 (i due presidi) | Regge. `trg_pdp_a10_guard_upd` e `trg_pdp_a10_lock_columns_upd` bloccano tutti e due `pdp`; il guard parla per primo (per nome), quindi il lock non parla mai. **Nuovo:** `pdp.utility_id` non è bloccato da nessuno dei due, e la guida delle istanze dice «il PDP non cambia utility» | D-T3-2 |
| S16 (prima metà) | Regge, ridotta: `vw_istanze_dati_precontrattuali_dettaglio` espone la utility della riga (`istanza_dati_utility_id`, solo l'id) e chiama `utility_id`, `utility_codice`, `utility_descrizione` quelle del **PDP** (da `vw_istanze_utilities_dettaglio`). Un'istanza ha più utility (`uq_istanze_dati_precontrattuali_id_utility_id`), un PDP una | D-T3-10 |
| S17 (prima metà) | Regge: `istanze_utilities.pdp_id` non è bloccato e `trgfn_clienti_sync_pdp` copia solo alla scrittura del cliente | **Non qui:** è D-2 di [brief-db-catena-istanze-pdp](../work-done/2026/brief-db-catena-istanze-pdp.md) §3.3, aperto e con la stessa proposta. Decisione del 2026-11-23 (§17.1): la catena resta là |
| S17 (seconda metà) | Regge: `fn_crea_cliente` rifiuta la chiave estranea col BB `script.fn_guard_campi_ammessi` (`E_CAMPO_NON_AMMESSO`); `fn_update_cliente` la ignora | D-T3-6 |
| S34 | Regge in tutte e cinque le parti (sotto) | D-T3-5 … D-T3-9 |
| S35 (`parent_istanza_id` su sé stessa) | Regge: nessun `CHECK`; la FK lo ammette | **Non qui:** catena delle istanze, riportata in [brief-db-catena-istanze-pdp](../work-done/2026/brief-db-catena-istanze-pdp.md) (2026-11-30) |
| S35 (il resto) | Regge: il PDP con un cliente (anche chiuso) non si spegne, e il rifiuto è `E_ATTIVO_BLOCK_CHILDREN_EXIST` («togli le righe») su clienti che non si cancellano; `DISM` non lo legge nessuno; contesto con `column` e non `campo`; contesto di `E_CODICE` malformato (la chiave è il messaggio); uno stato `ATT` passato all'INSERT resta | D-T3-2, D-T3-3, D-T3-4 |
| S36 | Regge. Il blocco e la copia nel contratto sono nati insieme (`080f68685b`, 2026-01-21); il 2026-10-12 la scheda di fornitura è diventata **una regola sola** per contratto e offerta (D-5-bis di [brief-db-indirizzi-documento-seguono-il-cliente](../work-done/2026/brief-db-indirizzi-documento-seguono-il-cliente.md) §8.4), e il blocco è rimasto sul solo contratto | D-T3-11 |
| S37 | Il `security_invoker` è chiuso dal giro 2 (§19, voluto e presidiato). Resta `vw_pdp`: `LEFT JOIN clienti` che non espone né filtra niente, nessun `attivo`, nessun lettore | D-T3-1 |

### 33.2 Che cosa c'è già (struttura, 2026-11-30)

| Oggetto | Che cosa garantisce | Pgtap che lo prova |
| --- | --- | --- |
| `fk_clienti_ba_cliente` (`billing_account_id, soggetto_ruolo_id, utility_id` → `billing_account`) | Il ruolo del cliente **è** quello del suo BA | `vendite/test-esecutivi-ba-coppia-v1` |
| `trgfn_billing_account_guard_soggetto_coerenza_istanza` (rev 2026-10-09, D-7) | Il ruolo del BA è di tipo CLIENTE, dal BB `script.fn_guard_soggetto_ruolo` | `test-trgfn-billing-account-guard-soggetto-coerenza-istanza-v1` |
| `clienti.soggetto_ruolo_id NOT NULL`; `soggetti_ruoli.tipo_ruolo_id` bloccato (T5, S30) | Un ruolo non cambia tipo dopo la nascita | §20, in archivio |
| `trg_clienti_a10_lock_columns_upd` | Ruolo, BA, istanza e utility del cliente non cambiano | **nessuno** (`E_CLIENTE_FORNITURA_IMMUTABILE` non compare nei pgTAP): entra nel giro |
| `script.trgfn_lock_columns` | Blocco a coppie (colonna, codice), contesto con `campo`, porta di manutenzione `zeroerp.allow_lock_columns_override` | `catalogo/test-articoli-seed-uom-base-lock`, `config/test-seed-primo-impianto-installazione-v1` |
| `script.fn_guard_campi_ammessi` | La chiave estranea in un JSON di campi: `E_CAMPO_NON_AMMESSO` | sul BB, `test-fn-crea-fornitore-v1` e `test-fn-crea-contatto-v1`; su `fn_crea_cliente` **nessuno** |
| `dbops.trgfn_prevent_deactivate_if_children` | Il padre con figli non si spegne; col `obsoleto_dal` risponde `E_ATTIVO_BLOCK_SI_RITIRA` | `brief-db-block-attivo-e-validita` (chiuso il 2026-11-28: il block conta anche le figlie scadute) |
| `dbops.trgfn_child_requires_non_obsolete_parent`, `script.fn_e_obsoleto` | Su una voce ritirata non nasce niente di nuovo dalla data | T12 (§27), guida [uso-di-obsoleto](../../guide/uso-di-obsoleto.md) |
| `trgfn_clienti_sync_stato_pdp` + `fn_check_pdp_occupato` (C-8, 2026-10-14) | `DISP` ↔ `ATT` seguono l'occupazione per periodo; `DTEC` e `DISM` non si toccano | solo il ritorno a `DISP` (§12.3) |
| `chk_clienti_date_coerenti` (`data_chiusura >= data_attivazione`) e il guard delle date (`<`) | La chiusura non precede l'attivazione: l'uguaglianza passa | `test-cliente-manuale-chiave-unica-v1` (la chiusura prima dell'attivazione); l'uguaglianza non è provata |

Privilegi (2026-11-30): `zeroerp_app` ha `INSERT` e `UPDATE` su `pdp` e `INSERT` su `clienti`, anche se il BE non scrive
`pdp` (R-BE2). Il modello ammette quindi ogni scrittura su `pdp` dall'app: le regole sotto valgono per tutte.

### 33.3 Le guide (`scripts/guide_coinvolte.py --oggetti`, 16 oggetti, 2026-11-30)

| Guida | Esito |
| --- | --- |
| [generazione-cliente](../../guide/generazione-cliente.md) | Coerente col codice di oggi. **Guida indietro dopo il giro**: l'ordine dei trigger (righe 419, 466) perde `guard_ruolo_cliente` se passa D-T3-5; gli stati del PDP (riga 130) cambiano con D-T3-4; il periodo `[data_attivazione, data_chiusura)` (righe 262, 467) e l'avviso del giorno senza cliente (righe 515-521) si riscrivono con D-T3-9 |
| [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md) | Riga 225, «il PDP non cambia utility»: **oggi falsa** (`pdp.utility_id` non è bloccato), D-T3-2 la rende vera. Riga 252, «“staccato” e “dismesso” li governano processi loro»: coerente con D-T3-3 come deciso. Riga 21 («lo stato del PDP segue il cliente»): **contraddetta da D-T3-4 (a)**, decisa da Tid. Riga 388 («dalla data di chiusura la fornitura è libera»): con D-T3-9 è libera **dal giorno dopo** |
| [uso-di-obsoleto](../../guide/uso-di-obsoleto.md) | Coerente: D-T3-3 tiene `DISM`, il PDP non entra fra i casi di `obsoleto_dal` |
| [catasto-delle-istanze](../../guide/catasto-delle-istanze.md) | Coerente: la catena e il clone del catasto non li tocca T3 |
| `architettura-permessi-e-autorizzazioni`, `configurazione-liste`, `gestione-degli-indirizzi`, `gestione-dei-contatti`, `iva-risolutore-di-riga`, `pgtap-come-si-scrive-un-test`, `soggetti-e-ruoli-anagrafici` | Coerenti: citano `clienti` o `istanze_utilities` per aspetti che T3 non tocca (override di permesso, codici di lista, FK degli indirizzi, il BB di pgTAP, «una per billing account») |
| `anagrafiche/_emittente-del-billing-account.md` | Coerente: T3 non tocca l'azienda del BA |

**Nomi orfani** (lo script): `fn_get_evento_stato_corrente_cliente`, `istanze_dati_precontrattuali`, `trgfn_pdp_a10_guard`,
`trgfn_pdp_set_default_stato`, le due viste di dettaglio delle istanze, `vw_pdp`. I due trigger e `vw_pdp` escono con
D-T3-1/-2; la funzione e le viste sono dettagli interni. **`istanze_dati_precontrattuali` è un concetto del dominio**: la
guida delle istanze la nomina (righe 124, 134) senza averla nell'header «Vedi anche». Si aggiunge nel giro.

### 33.4 Le decisioni per Tid

| # | Domanda | Proposta | Sul caso di partenza |
| --- | --- | --- | --- |
| **D-T3-1** | `pdp.cliente_id` e `vw_pdp` (S14, S37, R-BE1) | ✅ **Decisa da Tid il 2026-11-30: (a).** Riaperta lo stesso giorno: il bisogno è vero (per le utility serve sapere a quale cliente è legato un PDP, e quali PDP sono liberi), e «nessuno la scrive» è una misura, non un motivo. La domanda è **dove sta il fatto**: nel modello il legame è `clienti.pdp_id` + `periodo`, con l'esclusione `ex_clienti_no_overlap_stesso_pdp`. Un PDP ha **N clienti nel tempo** (subentro), al più uno per giorno, con la storia; `pdp.cliente_id` ne terrebbe una copia «corrente», e «corrente» dipende dalla data, che una colonna non segue. **Si fa:** il legame resta sul cliente; «chi è il cliente del PDP in quel giorno» diventa una funzione di lettura sul periodo, che assorbe `fn_check_pdp_occupato` (occupato = c'è un cliente: regola del 2); si ritirano la colonna, `fk_pdp_clienti` e `vw_pdp`. Scartata (b): la colonna tenuta da un trigger su `clienti` | La colonna oggi vale sempre NULL, dopo non c'è; chi chiede «il cliente del PDP» chiama la funzione. I due pgTAP che la nominano all'INSERT (`test-create-pdp`, `test-trgfn-pdp-a10-guard`) si adeguano |
| **D-T3-2** | L'immutabilità del PDP (S14, S35, la utility) | ✅ **Decisa da Tid il 2026-11-30: la proposta.** **Una sede sola**, il BB: `trg_pdp_a10_lock_columns_upd` su `pdp` (`E_CODICE_NON_MODIFICABILE`), `indirizzo_dettaglio_id` e `utility_id` (`E_COLONNA_NON_MODIFICABILE`). `trgfn_pdp_a10_guard` si ritira (regola del 2): così arrivano anche `campo` e la porta di manutenzione | Oggi il cambio di `pdp` risponde `E_COLONNA_NON_MODIFICABILE` dal guard; dopo, `E_CODICE_NON_MODIFICABILE` dal lock, come il codice delle istanze. Cambia un codice al client: si dice al BE |
| **D-T3-3** | Il PDP che smette (S35: non si spegne, `DISM` non chiude niente) | ✅ **Decisa da Tid il 2026-11-30: `DISM` resta.** La dismissione non coincide col cliente (avviene anche su un PDP libero, quando lo decide la rete): è uno **stato**, come `DTEC`, e il software li tratta allo stesso modo. Scartata (a), `obsoleto_dal`. Con D-T3-4 (a) gli stati del PDP restano due, `DTEC` e `DISM`, e sono esattamente quelli che non vengono dai clienti. ✅ **D-T3-3-bis decisa da Tid il 2026-11-30, la proposta:** su un PDP in `DTEC` o `DISM` non nasce e non si attiva un cliente, né un'istanza (un guard sullo stato, codice nuovo; la riattivazione passa dal processo che riporta il PDP fuori da `DTEC`). `attivo` resta per il PDP creato per errore | Coerente con la riga 252 della guida delle istanze («staccato» e «dismesso» li governano processi loro): nessun cambio di modello. Sul caso: oggi su un PDP `DISM` nasce un cliente; dopo (D-T3-3-bis) il guard lo rifiuta. Resta il rimedio sbagliato del block su un PDP con clienti chiusi («togli le righe»): il rimedio giusto è lo stato `DISM`, e lo dice il COMMENT |
| **D-T3-4** | Lo stato del PDP: alla nascita (S35) e col passare dei giorni | ✅ **Decisa da Tid il 2026-11-30: (a).** **Alla nascita:** `ATT` e `DISP` sono **calcolati**, come il periodo del cliente: all'INSERT lo stato è `DISP` (un PDP nuovo non ha clienti) anche se arriva `ATT`; `DTEC` passato resta. Il contesto di `E_CODICE` si scrive con le chiavi giuste. **Col calendario** (verificato il 2026-11-30, già annotato nel giro 0a e mai portato a decisione): `trgfn_clienti_sync_stato_pdp` confronta il periodo con `fn_data_operativa()` **solo quando si scrive un cliente**, e nessun job lo rifà (dei sedici job pgAgent nessuno tocca `clienti` o `pdp`; `chiusura_scadenze_daily` accoda i processi del roster). È lo stesso difetto per cui D-T3-1 ha ritirato `cliente_id`: l'occupazione dipende dalla data. **(a) proposta, coerente con D-T3-1:** l'occupazione **non si memorizza**: `ATT`/`DISP` escono da `config.stati_pdp` e «libero/occupato in quel giorno» si legge dalla funzione di D-T3-1; lo stato del PDP resta per ciò che non viene dai clienti (`DTEC`, e `DISM` finché D-T3-3 non decide); il trigger di sincronia si ritira. ⚠️ Cambio di modello: la guida delle istanze dice «lo stato del PDP segue il cliente», e il BE legge lo stato (censimento in §33.6). **(b)** si tengono `ATT`/`DISP` memorizzati e si aggiunge un job giornaliero (sveglia e roster) che ricalcola i PDP i cui periodi cominciano o finiscono alla data operativa | Oggi un cliente con attivazione futura lascia il PDP `DISP` anche dal giorno dell'attivazione, e una chiusura con data futura lo lascia `ATT` dopo la chiusura, finché qualcuno non scrive un cliente su quel PDP. Con (a) la risposta è sempre quella del giorno chiesto; con (b) è giusta dal mattino dopo la corsa del job, e sbagliata nei giorni in cui la sveglia è spenta |
| **D-T3-5** | `trgfn_clienti_guard_ruolo_cliente` (S34) | ✅ **Decisa da Tid il 2026-11-30: la proposta.** **Si ritira**: «il ruolo è CLIENTE» lo garantiscono la FK composta col BA, il guard del BA e il tipo bloccato (§33.2). Anche il ruolo di un altro soggetto, che il trigger lascia passare, lo ferma la FK | Un INSERT diretto con un ruolo di fornitore: oggi `E_SOGGETTI_RUOLI`, dopo la FK (`23503`, `E_DATABASE` al client). Le strade dell'app (`fn_crea_cliente`, che prende il ruolo dal BA) non lo producono. Se Tid vuole il codice parlante anche lì, il trigger resta e si dice perché nel COMMENT |
| **D-T3-6** | `fn_update_cliente` (S17, S34) | ✅ **Decisa da Tid il 2026-11-30: la proposta.** Chi cambia per primo, dopo il censimento del BE. Il delta che non è un oggetto: `E_SCRIPT_CHIAMATA_NON_VALIDA`, come `fn_crea_cliente`; la chiave estranea: `script.fn_guard_campi_ammessi`, `E_CAMPO_NON_AMMESSO`; `categoria_aggiornata` vera solo se la categoria cambia (`IS DISTINCT FROM`) | **Chi cambia per primo**: il BE dice quali chiavi manda oggi (§33.6). Se ne manda di estranee, il DB le rifiuterebbe: va prima il BE, oppure il DB (sviluppo, rotture BE ammesse) col BE nello stesso giro |
| **D-T3-7** | `PARALLEL SAFE` su una funzione che chiama `fn_log_and_raise_error` (S34) | ✅ **Decisa da Tid il 2026-11-30: (a), tutte e sei.** **(a)** Le sei del catalogo in questo giro: `anagrafiche.fn_get_evento_stato_corrente_cliente`, `script.fn_search_stradario_generale`, `script.fn_search_stradario`, `script.fn_codice_dominio`, `script.fn_get_entita_ruolo_detail`, `script.fn_check_indirizzo_duplicato`. **(b)** La sola di `anagrafiche`, le cinque di `script` nel registro dei residui. La marcatura giusta (`RESTRICTED` o `UNSAFE`) si fissa nel giro, leggendo come scrive `fn_log_error_only` | Un rifiuto dentro un piano parallelo: oggi il log dell'errore fallisce nel worker invece di partire; dopo la funzione non entra nel piano parallelo |
| **D-T3-8** | In quali stati nasce un cliente (S34) | ✅ **Decisa da Tid il 2026-11-30: la proposta.** Tutti, con le loro date (è anche l'import di un rapporto già in corso), **tranne gli annullati** (`codice` `AN`: `AN` e `AG`): un cliente che nasce annullato non ha date, non occupa niente e prende per sempre l'unico posto del suo BA (`uq_clienti_billing_account`). Rifiuto con un codice nuovo | Oggi `fn_crea_cliente` con `stato_cliente_id` di `AN` crea il cliente; dopo, il codice nuovo |
| **D-T3-9** | La data di chiusura del cliente (S1, S34) | ❌ **Proposta respinta da Tid il 2026-11-30, e corretto il significato.** **La data di chiusura è inclusiva**: il cliente è attivo fino alle 23:59 di quel giorno. Chiusura uguale all'attivazione = un giorno di fornitura, e resta ammessa (`>=` invariato). In una sequenza di clienti sullo stesso PDP l'attivazione del successivo è **sempre successiva** alla chiusura del precedente. **Storia verificata il 2026-11-30:** il corpo di `trgfn_clienti_set_periodo` calcola `[attivazione, chiusura)` almeno dal 2026-08-09 (20260808-09) e il 2026-10-14 (20261014-16) l'ha solo ripulito; C-8 riallinea le definizioni di «attivo» **sul periodo**, non sceglie l'estremo. I COMMENT di `data_chiusura` («inclusiva») e `periodo` («`data_chiusura+1`») e `fn_subentro_cliente` («attivazione − 1») dicevano già il modello: **sbagliato è il corpo**. **Si fa:** `periodo = [data_attivazione, data_chiusura]` (estremo incluso; `daterange(..., '[]')`, che Postgres normalizza a `[a, c+1)`); l'esclusione `ex_clienti_no_overlap_stesso_pdp` rende automatica la regola «il successivo parte dopo»: lo stesso giorno su due clienti è sovrapposizione. Il periodo dei clienti già chiusi si ricalcola nello stesso changeSet | Oggi un cliente chiuso il 31 non copre il 31, il PDP risulta libero quel giorno, e col subentro («− 1») resta un giorno senza cliente (S1). Dopo: il 31 è del cedente, il subentrante parte l'1, nessun buco e nessuna sovrapposizione. Il chiuso il giorno dell'attivazione copre quel giorno. Lettori del DB: tutti passano dal `periodo` (`fn_clienti_stessa_chiave`, `fn_check_pdp_occupato`, l'esclusione), nessuno confronta `data_chiusura` a mano. Fatto datato (dbdev, 2026-11-30): nessuna coppia sullo stesso PDP con attivazione = chiusura del precedente, che il ricalcolo farebbe sovrapporre. Il BE: censimento in §33.6 |
| **D-T3-10** | Le utility nelle viste di dettaglio delle istanze (S16) | ✅ **Decisa da Tid il 2026-11-30: la proposta.** Il contratto delle viste cambia dopo il censimento del BE. In `vw_istanze_dati_precontrattuali_dettaglio`, `utility_*` diventa la utility **della riga**, e quella del PDP passa a `pdp_utility_*`; in `vw_istanze_utilities_dettaglio` `utility_*` diventa `pdp_utility_*` (l'istanza non ha una utility sua) | Cambia il contratto di due viste: prima il censimento dei lettori del BE (§33.6) |
| **D-T3-11** | Il blocco dei dati precontrattuali (S36) | ✅ **Decisa da Tid il 2026-11-30: (a).** **(a)** Si estende all'offerta, come la regola unica della scheda di fornitura (D-5-bis, 2026-10-12); il rifiuto della DELETE con un codice suo e `campo`; la porta di manutenzione dal BB, come il lock. **(b)** Si ritira: offerta e contratto hanno la loro copia, e l'anagrafica resta viva. È la revoca della scelta del 2026-01-21 | Oggi una riga nominata da un'offerta si modifica, e una nominata da un contratto no; dopo (a), nessuna delle due. La DELETE la ferma già la FK `RESTRICT` di tutte e due |

I pgTAP mancanti del tema (§12.3) entrano nel giro: `trgfn_clienti_set_periodo`, `fn_check_pdp_occupato`, e il passaggio
a `ATT` di `trgfn_clienti_sync_stato_pdp`. Ogni segnalazione entra con un caso costruito che la vede rossa (§17).

### 33.5 Il giro, se le proposte passano

Si scrive il piano a spunta dopo le decisioni. A grandi linee: un pgTAP rosso per D-T3-2 … -4, -6, -8, -9 (cedente e subentrante sullo stesso PDP, il giorno di mezzo), -11; i
changeSet in `20_code/anagrafiche` (lock del PDP e ritiro del guard; stato alla nascita; ritiro del trigger del ruolo;
`fn_update_cliente`; date del cliente; dati precontrattuali; le due viste; `vw_pdp`), in `00_schema` (via
`pdp.cliente_id`), il CSV di `config.stati_pdp` (via `ATT` e `DISP`, D-T3-4) e quelli dei codici nuovi; il periodo
inclusivo e il ricalcolo dei chiusi (D-T3-9); i COMMENT di `pdp` (M1 è già giusto); le pagine `manual/` e le tre guide di §33.3. Il numero dei
changeSet si prende con `scripts/prossimo_changeset.py` al via.

### 33.6 La richiesta al team BE/FE (da aprire con le decisioni, prima del giro)

1. **`fn_update_cliente`** (D-T3-6): quali chiavi manda oggi il BE in `p_cliente_fields`, e da dove (whitelist del service,
   payload intero del drawer). Censisci i chiamanti che contano su «una chiave estranea si ignora».
2. **Le due viste di dettaglio delle istanze** (D-T3-10): censisci i lettori di `utility_id`, `utility_codice`,
   `utility_descrizione`, `utility_codice_interno` di `vw_istanze_utilities_dettaglio` e
   `vw_istanze_dati_precontrattuali_dettaglio`, e se ciascuno vuole la utility del PDP o quella della riga.
3. **I codici che cambiano**: il cambio del codice PDP risponde `E_CODICE_NON_MODIFICABILE` (D-T3-2); i codici nuovi
   di D-T3-8, -11 e D-T3-3-bis (cliente su un PDP `DTEC`/`DISM`).
4. **La data di chiusura inclusiva** (D-T3-9): censisci chi confronta `data_chiusura` a mano invece di leggere
   `periodo` (filtri «attivo», liste, il subentro e la disdetta del BE), e con quale operatore.
5. **Lo stato del PDP** (D-T3-4): censisci chi legge o filtra `ATT`/`DISP` (`stato_pdp_id`, `codice_interno`): passa
   alla funzione di lettura sul periodo.
6. **`pdp.cliente_id` e `vw_pdp`** (D-T3-1): R-BE1 e R-BE2 dicono che nessuno li legge (2026-11-22). Conferma sul codice
   di oggi.

#### 33.6.1 Esito del censimento (letto dalla sessione DB su `backend/` e `frontend/src`, 2026-11-30, su richiesta di Tid)

Solo lettura del codice di oggi (`d3649ed7d`); nessun file BE/FE toccato.

| # | Esito | Chi cambia per primo |
| --- | --- | --- |
| 1 | Il BE manda a `fn_update_cliente` **solo** le cinque chiavi di `CLIENTE_UPDATE_ALLOWED` (`clienti_repository.py:73`), identiche alla whitelist della funzione, e dal 2026-09-26 rifiuta già le altre (`RuntimeError`, 400 dal service). Nessun chiamante conta su «la chiave estranea si ignora» | **Il DB**, senza attese. ⚠️ Le due whitelist restano due sedi dello stesso elenco (il commento del repository lo dice): dopo D-T3-6 il DB rifiuta con `E_CAMPO_NON_AMMESSO`, e la copia BE serve solo al 400 anticipato. Richiesta al BE, non bloccante: decidere se tenerla |
| 2 | Le due viste di dettaglio delle istanze **non hanno lettori** BE/FE (l'unica menzione è un commento di `pagamenti_repository.py:672`, che spiega perché non la usa) | **Il DB**: il rinomino non rompe nessuno |
| 3 | Nessun ramo BE/FE sui codici che cambiano (`E_COLONNA_NON_MODIFICABILE` del PDP, `E_SOGGETTI_RUOLI`); le occorrenze sono nei fallback e nelle policy generate | **Il DB**; poi il BE rigenera `error_policies_generated.py` e i fallback per i codici nuovi (D-T3-3-bis, -8, -11) |
| 4 | Nessun confronto a mano su `data_chiusura`: il BE la mostra (`clienti_repository.py:274, 334`), il FE la formatta (`ClientiSearchTable.vue`, `ClienteDrawer.vue`); `PraticheRepository.ha_ba_attivo` legge `periodo @> fn_data_operativa()` (`pratiche_repository.py:1611`), quindi segue il giro da solo | **Il DB** |
| 5 | Nessun lettore di `stato_pdp_id`, `config.stati_pdp`, `ATT`/`DISP`/`DTEC`/`DISM`. Del PDP il BE legge solo il codice `p.pdp` (`billing_account_repository.py`, `istanze_utility_repository.py`, `pagamenti_repository.py`) | **Il DB** |
| 6 | Nessun lettore di `pdp.cliente_id` né di `vw_pdp` (conferma di R-BE1/R-BE2 sul codice di oggi) | **Il DB** |

### 33.7 Il giro: piano a spunta (scritto il 2026-11-30; via di Tid lo stesso giorno; giro chiuso lato DB il 2026-12-01)

✅ **D-T3-4-bis decisa da Tid il 2026-11-30: (a), stato neutro `ESE`; via al giro lo stesso giorno.** Con `ATT` e `DISP` fuori dagli stati, i 68 PDP di dbdev (67 `DISP`, 1 `ATT`:
fatto datato) e ogni PDP nuovo non hanno uno stato tecnico, e `stato_pdp_id` è `NOT NULL`. **(a) proposta:** uno stato
neutro, `ESE` «in esercizio», che `trgfn_pdp_set_default_stato` dà alla nascita (il BB c'è già) e da cui i processi
portano a `DTEC`/`DISM`; i filtri restano «stato = X». **(b)** `stato_pdp_id` diventa nullable e NULL vuol dire «nessuno
stato tecnico»: un NULL con un significato, e il default trigger si ritira.

* [x] **0. Prima di scrivere**: `scripts/prossimo_changeset.py` (rilanciato prima di ogni file); `scripts/guide_coinvolte.py`
  sui file del giro prima del commit.
* [x] **1. pgTAP rossi** (ognuno vede il difetto prima della correzione, §17), con `scripts/prova_changeset.py --pgtap`:
  * [x] D-T3-2: l'UPDATE di `pdp.utility_id` passa
  * [x] D-T3-3-bis: un cliente e un'istanza nascono su un PDP `DISM` e su uno `DTEC`
  * [x] D-T3-4: la funzione di lettura risponde «occupato» il giorno dell'attivazione futura, senza scritture
  * [x] D-T3-6: `fn_update_cliente` con una chiave estranea e con un delta che non è un oggetto
  * [x] D-T3-8: `fn_crea_cliente` in stato `AN`
  * [x] D-T3-9: cedente e subentrante sullo stesso PDP, il giorno di mezzo coperto e nessuna sovrapposizione; chiusura
    = attivazione copre un giorno
  * [x] D-T3-11: l'UPDATE di una riga precontrattuale nominata da un'offerta passa
  * [x] da §12.3, fatti: `set_periodo` (il periodo), la funzione di lettura del PDP
  * [ ] da §12.3, **non fatti in questo giro**: il lock del cliente; `fn_guard_campi_ammessi`
    su `fn_crea_cliente`
* [x] **2. Il legame PDP-cliente** (D-T3-1, D-T3-4): funzione di lettura `anagrafiche` «il cliente del PDP in quel giorno»
  sul `periodo`, che assorbe `fn_check_pdp_occupato`; ritiro di `trgfn_clienti_sync_stato_pdp` e del suo trigger; via
  `vw_pdp`; via `pdp.cliente_id` e `fk_pdp_clienti` (`00_schema`, con la colonna dell'ombra `storico.pdp`)
* [x] **3. Gli stati del PDP** (D-T3-4, -4-bis): CSV di `config.stati_pdp` (via `ATT`/`DISP`, bonifica dei PDP che li
  portano e riancoraggio); `trgfn_pdp_set_default_stato` secondo D-T3-4-bis; contesto di `E_CODICE` corretto
* [x] **4. Il PDP immutabile** (D-T3-2): `trg_pdp_a10_lock_columns_upd` su `pdp`, `indirizzo_dettaglio_id`, `utility_id`;
  ritiro di `trgfn_pdp_a10_guard` e del suo trigger
* [x] **5. PDP tecnico** (D-T3-3-bis): guard su `clienti` (nascita, cambio di `pdp_id`, passaggio ad `AT`) e su
  `istanze_utilities` (nascita, cambio di `pdp_id`); codice nuovo in `config.messaggi_errore`
* [x] **6. Il cliente**: ritiro di `trgfn_clienti_guard_ruolo_cliente` (D-T3-5); `fn_update_cliente` (D-T3-6); nascita non
  annullata in `fn_crea_cliente`, codice nuovo (D-T3-8)
* [x] **7. Il periodo inclusivo** (D-T3-9): `trgfn_clienti_set_periodo` con `'[]'`; ricalcolo del periodo dei clienti
  chiusi nello stesso changeSet (sull'id, rete dell'esclusione)
* [x] **8. `PARALLEL`** (D-T3-7): le sei funzioni, marcatura fissata leggendo `fn_log_error_only`
* [x] **9. Precontrattuali** (D-T3-10, -11): le due viste con `pdp_utility_*`; il blocco esteso all'offerta, la DELETE
  col suo codice e `campo`, la porta di manutenzione
* [x] **10. Documentazione** (2026-11-30; doc auto-generata rigenerata da Tid il 2026-12-01): COMMENT di `pdp`, `stati_pdp`, `clienti.periodo` (M1 è giusto: verifica); pagine `manual/`;
  guide: [generazione-cliente](../../guide/generazione-cliente.md) (righe 130, 262, 419, 466-467, 515-521),
  [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md) (righe 21, 225, 388); doc
  auto-generata rigenerata
* [x] **11. Verifica**: `/verifica-db` in una sessione nuova; i pgTAP li lancia Tid (2026-12-01; commit `c252dffb4`, PR #315)
* [x] **12. Al BE** (dopo l'apply): rigenerare policy e fallback dei codici nuovi; la whitelist doppia di `fn_update_cliente`
  (§33.6.1, riga 1), non bloccante
  * [x] policy rigenerate (`genera_error_policies`, `--check` pulito): +5 voci, tutte `CONFLITTO_STATO`, nessuna classe
    cambiata né codice ritirato; i cinque ripieghi senza segnaposto in `error_messages_fallback.py`; i test di
    policy, divergenza col DB e codici dichiarati verdi (34, con `ZEROERP_TEST_DB_E2E=1`) (2026-12-01)
  * [x] la whitelist doppia (2026-12-01): Tid sceglie **(a)**, si ritira la copia BE. Il motivo per cui era nata
    (2026-09-26: la fn scartava in silenzio le chiavi estranee) è caduto con D-T3-6. Fatto: via `CLIENTE_UPDATE_ALLOWED`
    dal repository e `_UPDATE_CLIENTE_KEYS` dal service; una chiave estranea arriva alla fn e risponde
    `E_CAMPO_NON_AMMESSO` (400) invece di `E_ANAG_VALIDAZIONE`. La nascita tiene `_CREATE_KEYS_CLIENTE`: lì il service
    legge e ricompone ogni chiave, l'elenco è suo. Il FE manda solo i cinque campi (`ClienteDrawer.vue`
    `buildEditablePayload`): nessun lettore contava sul 400 anticipato. Lo schema OpenAPI della PATCH aveva perso
    `servizio_da_fatturare` e `ba_categoria_cliente_id`: rimessi. Test: il rifiuto provato sul DB vero
    (`test_clienti_fornitori_scrittura_db`, caso 4: la categoria spedita insieme non si scrive), unitari di service e
    repository riscritti; 51 verdi con `ZEROERP_TEST_DB_E2E=1`, ruff e mypy puliti. `api_clienti.md` §PATCH aggiornato.
    Guide: `generazione-cliente` coerente (non descrive la copia BE)
  * [x] `/verifica` del giro BE (2026-12-01): nella PATCH, e in nascita, `modalita_pagamento_id`,
    `termine_pagamento_id` e `garanzia_importo` passavano crudi ai cast della fn madre: `"abc"`, `1.5`, un id oltre
    integer erano `DataError` → `E_DATABASE` (codice tecnico, log d'errore, nessun campo). Ora li legge il service con
    `PayloadValidator` (`_LETTURA_CAMPI_CLIENTE`, una lettura per nascita e PATCH; non è una whitelist: le chiavi le
    giudica ancora la fn) e rispondono `E_ANAG_VALIDAZIONE` col campo; la stringa vuota resta «azzera». Test: tre unitari
    nuovi (rossi col codice di prima, provato), il test DB della PATCH scrive un importo `Decimal` attraverso la fn;
    51 verdi con `ZEROERP_TEST_DB_E2E=1`, ruff e mypy puliti. `api_clienti.md` allineato
  * [x] `garanzia_tipo`, la sola FORMA (2026-12-01, ok di Tid): stringa, un carattere, maiuscolo, nella stessa
    `_LETTURA_CAMPI_CLIENTE` (`optional_string(max_len=1)` più maiuscolo, la regola di `optional_upper`). `"XY"` e un
    numero erano `E_DATABASE`; in nascita un non-stringa si SCARTAVA in silenzio (`optional_str`); `"f"` era il CHECK,
    ora è `F`. I valori ammessi NON si copiano nel BE: sarebbe la terza copia dopo il CHECK e `ClienteDrawer.vue`. Test
    rossi con la lettura di prima (provato), 51 verdi, ruff e mypy puliti
  * [ ] **R-DB-T3-2, alla sessione DB** (scelta **2** di Tid, 2026-12-01): un valore fuori elenco di
    `anagrafiche.clienti.garanzia_tipo` (`"X"`) viola `chk_clienti_garanzia_tipo` (`IN ('D','F')`) senza codice: 23514 →
    `E_DATABASE`, codice tecnico, nessun campo (provato sul DB vero, 2026-12-01). Oggi l'elenco sta in due sedi: il CHECK
    e le opzioni cablate di `ClienteDrawer.vue` (`garanziaTipoOptions`, `D` deposito, `F` fidejussione). Si chiede:
    * una **tabella di codici** codice/descrizione per i tipi di garanzia (`D`, `F`), con la FK di `clienti.garanzia_tipo`
      al posto del CHECK: l'elenco ha una sede sola, e un tipo nuovo è una riga, non un changeSet più il FE;
    * un **codice di catalogo** per il rifiuto (`DATO_ERRATO`, campo `garanzia_tipo`, VARIADIC il valore), detto da un
      guard prima della FK: la FK da sola risponderebbe 23503, cioè ancora un errore grezzo;
    * il default `'D'` della colonna resta una scelta del modello: dire se resta o se passa alla tabella (un flag di
      predefinito).
    Ricaduta **BE/FE**, dopo l'apply: il drawer legge le opzioni dalla tabella (`lookupCodici`, whitelist delle
    tabelle di codici) e ritira `garanziaTipoOptions` e le due chiavi i18n `opt_garanzia_*`; policy e ripiego del codice
    nuovo. Il BE non cambia: legge già la sola forma. Chi cambia per primo: il DB; il FE resta valido nell'attesa
  * [ ] **R-BE-T3-1, alla sessione DB**: il corpo di `anagrafiche.fn_update_cliente` dice «Le chiavi del backend
    (CLIENTE_UPDATE_ALLOWED)» sopra `c_ammesse`: il nome è ritirato, e l'elenco ora sta solo lì. Non bloccante: si
    corregge col prossimo changeSet che tocca la funzione (il -25 è applicato e non si tocca)

### 33.8 Il giro scritto (2026-11-30, sessione DB; applicato da Tid, pgTAP verdi, 2026-12-01)

**ChangeSet**, nell'ordine in cui girano da zero (§11.14):

| Fase | ChangeSet | Che cosa |
| --- | --- | --- |
| `00_schema` | `20261129-16-alter-pdp-drop-cliente-id` | via `vw_pdp`, `fk_pdp_clienti`, `pdp.cliente_id` (D-T3-1) |
| `20_code` | `20261129-17-pdp-occupazione-letta-dal-periodo` | nasce `fn_cliente_del_pdp`; via `trgfn_clienti_sync_stato_pdp`; il PDP nasce `ESE`; COMMENT di `pdp` (D-T3-1, -4, -4-bis) |
| `20_code` | `20261129-18-drop-trgfn-pdp-a10-guard` | via il guard scritto a mano (D-T3-2) |
| `20_code` | `20261129-19-create-guard-pdp-in-servizio` | `fn_guard_pdp_in_servizio` e i due trigger z20 su clienti e istanze (D-T3-3-bis) |
| `20_code` | `20261129-23-update-trgfn-clienti-set-periodo-chiusura-inclusiva` | periodo `[attivazione, chiusura]` e ricalcolo dei chiusi coi trigger sospesi (D-T3-9) |
| `20_code` | `20261129-24-update-guard-clienti-nascita-e-ruolo` | `E_CLIENTE_NASCE_ANNULLATO`; via il trigger del ruolo (D-T3-8, -5) |
| `20_code` | `20261129-25-update-fn-update-cliente-campi-ammessi` | `fn_guard_campi_ammessi`, categoria aggiornata solo se cambia (D-T3-6) |
| `20_code` | `20261129-26-recreate-viste-istanze-utility-del-pdp` | `pdp_utility_*` nelle due viste (D-T3-10) |
| `20_code` | `20261129-27-update-blocco-dati-precontrattuali-nominati` | il blocco anche sull'offerta, lettura DEFINER, due codici, porta (D-T3-11) |
| `20_code` | `20261129-28-alter-funzioni-che-sollevano-parallel-unsafe` | sei funzioni `PARALLEL UNSAFE` (D-T3-7) |
| `20_code` | `20261129-29-update-blocco-dati-precontrattuali-porta-solo-update` | la porta solo sull'UPDATE (§33.9, 2026-12-01) |
| `80_data` | `20261129-20-mirror-config-stati-pdp` | il catalogo degli stati diventa seed CSV, con `ESE` |
| `80_data` | `20261129-21-delete-stati-pdp-occupazione` | i PDP `ATT`/`DISP` passano a `ESE`, le due righe cadono |
| `90_end` | `20261129-22-provision-lock-pdp-punto` | il runner monta il lucchetto del PDP su codice, civico, utility |

CSV: `config/stati_pdp.csv` (riscritto: era un'istantanea senza caricatore), `dbops/automation_lock_columns.csv` (+2),
`config/codici_errore.csv` e `config/messaggi_errore.csv` (+5 codici: `E_PDP_PUNTO_IMMUTABILE`, `E_PDP_FUORI_SERVIZIO`,
`E_CLIENTE_NASCE_ANNULLATO`, `E_DATI_PRECONTRATTUALI_NOMINATI`, `E_DATI_PRECONTRATTUALI_NOMINATI_DELETE`; id 1576-1580).

**pgTAP nuovi**: `anagrafiche/test-pdp-in-servizio-e-occupazione-v1` (16), `anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1`
(12), `anagrafiche/test-dati-precontrattuali-nominati-v1` (9), `script/test-parallel-safe-non-solleva-v1` (1, presidio:
conta i cattivi). **Adeguati**: `test-create-pdp`, `test-trgfn-pdp-a10-guard`, `rls/test-rls-clienti` (4),
`script/test-fn-disdetta-cliente` (T01, T09, T10), `test-cliente-manuale-chiave-unica-v1` (7, 14: il caso 7 nasce `PR` e
si annulla dal grafo; il 14 chiude ieri), `test-istanza-cliente-chain` (il cliente annullato nasce `PR`),
`test-fn-update-cliente-v1` (+3).

**La prova** (`scripts/prova_changeset.py`, scratch `zeroerp_ruoli`, mirror simulati da YAML nello scratchpad, 2026-11-30):
l'estratto gira per intero; i quattro pgTAP nuovi sono rossi senza il giro e verdi con; regressione su 22 pgTAP che
scrivono clienti, PDP o stati e sui 17 presidi trasversali (commenti al presente, riferimenti morti, `SECURITY DEFINER`
e `search_path`, catalogo dei messaggi, motivi nominati, bersagli, storico, stati-check, viste `security_invoker`…):
tutti verdi. Tre rossi preesistenti, identici prima e dopo: `magazzino/test-blocco-manuale-e-porta-lotto3-v1`,
`magazzino/test-movimenti-attesi-forma-v1`, `vendite/test-esecutivi-ba-coppia-v1` (uno ciascuno, non toccati dal giro).
Attributi delle funzioni ricreate (§13.7): tutti di default prima e dopo.

**Dove il giro si scosta dalla decisione, e perché** (da guardare):

* **D-T3-1, la funzione che «assorbe» `fn_check_pdp_occupato`**: restano due funzioni, perché rispondono con due perimetri.
  «Occupato» è globale (`SECURITY DEFINER`: il PDP è fisico, e il cliente di un'altra azienda lo occupa); «quale cliente»
  risponde sotto la RLS di chi chiede (`fn_cliente_del_pdp`, `SECURITY INVOKER`). Il predicato in comune è una riga.
* **D-T3-2, il codice di civico e utility**: `E_PDP_PUNTO_IMMUTABILE`, nuovo, invece del generico
  `E_COLONNA_NON_MODIFICABILE`: la colonna d'identità porta un codice col suo rimedio («se ne crea uno nuovo»), come
  `E_CLIENTE_FORNITURA_IMMUTABILE` (linee-guida-trigger).
* **D-T3-3-bis, chi nasce chiuso**: un cliente che nasce chiuso o annullato su un PDP fuori servizio passa (l'import di un
  rapporto passato); il guard parla sulla nascita in uno stato che occupa, sul cambio di PDP e su «verso `AT`» da uno
  stato diverso da `AT` e `RS`.
* **D-T3-5, l'effetto**: non è la FK a rispondere. Senza il trigger del ruolo, il ruolo lo copia dal BA
  `script.fn_cliente_dal_billing_account`, come la utility: un ruolo mancante lo scrive la copia, un ruolo diverso
  risponde `E_DOC_CLIENTE_DIVERSO_DA_BA` col campo (pgTAP 11-12). Meglio di quanto scritto in §33.4.
* **D-T3-7, l'etichetta**: `UNSAFE`, non `RESTRICTED`: il log scrive su `dbops.error_log` via dblink, e chi lo chiama non è
  più sicuro di lui. Il prezzo: le due ricerche dello stradario non prendono più un piano parallelo.
* **D-T3-11, l'UPDATE a valori uguali**: passa (prima ogni UPDATE si fermava); il campo del contesto è la prima colonna che
  cambia davvero. La lettura dei documenti è `SECURITY DEFINER`: il blocco di prima la faceva sotto la RLS di chi scrive.

**Residui nuovi** (portati nel §32 il 2026-12-01, alla chiusura del giro):

* `script.fn_codice_dominio` è `IMMUTABLE` e chiama una funzione `VOLATILE` che solleva: la volatilità resta fuori da D-T3-7;
* da §12.3 restano senza pgTAP il lock del cliente e `fn_guard_campi_ammessi` su `fn_crea_cliente`;
* ~~il blocco dei dati precontrattuali provato solo con l'offerta~~ **chiuso il 2026-12-01** (§33.9);
* `DTEC` e `DISM` non li scrive oggi nessun processo del database, e nessuno riporta un PDP in `ESE`: il guard di
  D-T3-3-bis presidia uno stato che si scrive a mano, finché lo sviluppo utility non porta i processi della rete;
* `script.fn_subentro_cliente`, `fn_disdetta_cliente`: corretti dal periodo, non toccati; il resto di S1 è di
  [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md) §6.

**Per Tid, all'apply** (tutti fatti il 2026-12-01; commit `c252dffb4`, PR #315):

1. migrate (il lucchetto del PDP lo monta `90_end/20261129-22`: niente `db-ci-apply` per questo);
2. i pgTAP nuovi e adeguati sopra, poi la baseline;
3. la doc auto-generata si rigenera dopo l'apply: le pagine `funzioni/` e `views/` di `trgfn_clienti_guard_ruolo_cliente`,
   `trgfn_clienti_sync_stato_pdp`, `trgfn_pdp_a10_guard`, `vw_pdp` includono pagine `manual/` che il giro ha cancellato,
   e `index.ci.md` le elenca ancora;
4. `/verifica-db` in una sessione nuova.

**Al team BE/FE** (dopo l'apply, non bloccante): rigenerare policy e fallback dei cinque codici nuovi; decidere se tenere la
copia BE della whitelist di `fn_update_cliente` (§33.6.1, riga 1).

### 33.9 Il blocco dei dati precontrattuali: i casi senza pgTAP e la porta sulla DELETE (2026-12-01)

Tid ha applicato il giro e lanciato i pgTAP (verdi), poi ha dato il via ai tre casi rimasti del §33.8 e a togliere la
porta dalla DELETE («togliela come consigliato», 2026-12-01).

* [x] **ChangeSet** `20_code/anagrafiche/20261129-29-update-blocco-dati-precontrattuali-porta-solo-update` (2026-12-01): la
  porta `zeroerp.allow_dati_precontrattuali_override` vale solo per l'UPDATE. Sulla DELETE prometteva un'apertura che la
  FK `RESTRICT` del documento negava, e lasciava nel diario un passaggio mai avvenuto. Ora la DELETE di una riga nominata
  risponde sempre `E_DATI_PRECONTRATTUALI_NOMINATI_DELETE`. Il -27 è applicato e non si tocca.
* [x] **Il contratto** (2026-12-01): `vendite/test-contratti-utilities-snapshot`, che ha già il contratto nato dalla madre,
  asserisce il messaggio di `E_DATI_PRECONTRATTUALI_NOMINATI` al posto del solo `P0001`, più `CONTRATTO` dalla funzione e la
  DELETE con `E_DATI_PRECONTRATTUALI_NOMINATI_DELETE` (plan 12 → 14).
* [x] **Il documento di un'altra azienda** (2026-12-01): con dati coerenti il caso non si costruisce. Documento, riga e BA
  stanno sulla stessa coppia (istanza, utility), quindi nello stesso emittente, e un operatore che vede la riga vede anche il
  documento; chi non vede il documento non vede nemmeno la riga, e la sua scrittura tocca zero righe. Il `SECURITY DEFINER`
  resta una difesa (linee-guida-trigger), e si presidia la forma: `test-dati-precontrattuali-nominati-v1` caso 10
  (`prosecdef` e `search_path` della funzione).
* [x] **La porta** (2026-12-01): `test-dati-precontrattuali-nominati-v1` casi 11-13 (plan 9 → 13). L'esito atteso lo
  chiede a `dbops.fn_sessione_del_migratore`: dal runner owner l'UPDATE passa e lascia la riga nel diario, dall'app si
  ferma e non la lascia; la DELETE si ferma sempre.
* [x] **Prova** (`prova_changeset.py`, scratch, 2026-12-01): `test-dati-precontrattuali-nominati-v1` senza il -29 12 ok e 1
  not ok (il 13: la FK, `fk_offerte_utilities_istanza_dati_precontrattuali`), con il -29 13 ok;
  `test-contratti-utilities-snapshot` 14 ok prima e dopo (il ramo del contratto c'era già, mancava l'asserzione). Cancelli
  statici del changeSet e dei due pgTAP verdi.
* [x] **Tid** (2026-12-01): migrate del -29, i due pgTAP verdi, doc auto-generata rigenerata.

### 33.10 Il lettore mancato: il debito RLS del PDP è estinto (2026-12-01)

Trovato dalla suite pgTAP intera che Tid ha lanciato per chiudere `brief-db-storico-scrivibile-dall-app`:
`rls/test-rls-perimetro-scoperto`, test 2, `DEBITO_ESTINTO FIGLIA_DI_TABELLA_PROTETTA anagrafiche.pdp`.

Il registro del debito RLS (`dbops.rls_perimetro_debito`, riga 54, del 2026-09-10) dichiarava un buco: `pdp` era
figlia di `clienti`, che è protetta, attraverso `pdp.cliente_id`, nullable, e non era protetta a sua volta. Il
`20261129-16` di questo giro toglie `pdp.cliente_id` (D-T3-1): il buco non c'è più, e il presidio chiede di togliere
la dichiarazione. Il censimento del §33.6 aveva cercato i lettori della colonna nei corpi, nelle viste e nei pgTAP, non
nei registri del debito, che la nominano solo nel testo della `ragione`.

* [x] Il via e il numero, `-46` (Tid, 2026-12-01).
* [x] **ChangeSet** `80_data/changelog/20261129-46-delete-debito-rls-pdp`: `DELETE` della riga per id e coordinate, come
  `20261108-08`; il rollback la rimette dal CSV. La riga esce anche da `80_data/sql/dbops/rls_perimetro_debito.csv`.
* [x] **Prova** (`prova_changeset.py`, scratch con il T3 già applicato, 2026-12-01): `rls/test-rls-perimetro-scoperto`
  senza il -46 7 ok e 1 not ok (il test 2), con il -46 8 ok. Guardrail del changeSet verdi.
* [x] **Tid** (2026-12-01): migrate del -46 su dbdev; `rls/test-rls-perimetro-scoperto` verde, 8/8 (`testpgtap.sh`).
* [x] Commit (2026-12-01).

## 34. T10 — i titoli IVA (⚠️ spostato il 2026-12-01 in un brief suo)

> Analisi, decisioni D-T10-1 … -8 e -3-bis (prese da Tid il 2026-12-01, tutte come proposte) e piano del giro stanno in
> [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md), con la numerazione §1-§7 al
> posto di §34.1-§34.7. Tid lo ha deciso il 2026-12-01 («apri il brief nuovo e sposta il §34»), e la decisione revoca il
> «qui» del §17.1 per il solo T10. T10 completa P4, una decisione di modello, e ha un giro BE/FE suo: questa revisione non
> lo aspetta per chiudersi.
