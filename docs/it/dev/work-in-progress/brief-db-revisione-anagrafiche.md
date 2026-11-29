# Brief DB — Revisione dello schema `anagrafiche`: la documentazione, le segnalazioni di codice, i metadati

## ⏭️ Chi riparte — aggiornato al 2026-11-30

**Riparte: Tid** con push e PR del giro T13 (applicato, pgTAP verdi, doc rigenerata, baseline B-7, committato il
2026-11-30, §31.6; il loop dei grant tornato `runAlways` e provato, §31.8). Poi **il team BE/FE** con §31.7: le chiavi i18n (il
rosso accettato di `check_i18n_keys`), i modelli dei permessi, le due gestioni. Per Tid restano anche il
collaudo a video di §30.3 (il giro BE/FE di §30 è committato, `f698949ec`), la baseline B-7 di Q-BE-4 se vuole
confermarla (§29.4), e poi T3, T10, T11, ciascuno col via. Q-BE-3 e R-BE6 sono passate a
[brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6.6 (Tid, 2026-11-29). Tid, quando vuole: il
collaudo a video del ritiro (§27.8.3).
Lo stato di ogni giro sta nel piano a spunta del §0 e nella sua sezione: qui solo chi e dove.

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
| 6-septies-ter | Tid | T13: ✅ apply, pgTAP verdi, doc auto-generata rigenerata (2026-11-29); ✅ il -41 `runAlways` provato, le due viste a `r`; ✅ baseline B-7; ✅ commit (2026-11-30). Push e PR | §31.6, §31.8 | — |
| 6-septies | team BE/FE | T13: le chiavi i18n nei `locales` (chiudono il rosso accettato, D-T13-9 c), i modelli `anagrafiche/vettore` e `pagamenti/psp`, il censimento della ricerca | §31.7 | 6-septies-ter |
| 6-octies | team BE/FE | T13: le due gestioni (lista e drawer), sul modello dei fornitori | §31.4, §31.7 | 6-septies-ter |
| 7 | sessione DB | Il brief nuovo di T6 (con l'ultimo contatto del soggetto, §22.7); S1 in `sviluppo-gestione-clienti-v2` | §0 fase 6; §17.1 | — |
| 8 | sessione DB | Il giro dei metadati, per ciò che i giri di codice non hanno già riscritto | §8 | 2-bis |
| 9 | sessione DB | L'archiviazione in `work-done/`, col debito dei temi spostati nei loro brief | §11 | 2 … 8 |

**Decisioni aperte di Tid:** nessuna su T13 (D-T13-0 … -2, §31.2, e D-T13-3 … -11, §31.5.2, decise il 2026-11-29; via lo stesso giorno). Nessuna su Q-BE-4 (D-QBE4-1 … -3 come proposte, 2026-11-29). Nessuna sul giro del §28: D-QBE1-1 … -6 come proposte, D-QBE1-7 **c** (rosso i18n
temporaneo accettato), 2026-11-29. Nessuna su T12 (D-T12-0 … -6 e D-U-14 decise il
2026-11-29, §27.4); D-T12-6 prende D-T8a-6 e va con Q-BE-1, in §28. D-T8a-12 è passata a
[brief-db-block-attivo-e-validita](../work-done/2026/brief-db-block-attivo-e-validita.md) (chiuso il 2026-11-28: il modello resta, il ritiro del conto in
[brief-db-ritiro-conto-bancario](../work-done/2026/brief-db-ritiro-conto-bancario.md)), D-T8a-6 a T12.
**Da committare:** niente. Il giro T13, il loop dei grant `runAlways` e la correzione dei due pgTAP dello storico
sono nel commit «DB: anagrafiche giro T13, la nascita di vettori e PSP» (2026-11-30), da pushare. Il giro BE/FE di §30 è in `f698949ec`. Il giro di Q-BE-4 è
nel commit «DB: anagrafiche, il requisito degli indirizzi della natura (Q-BE-4)» (2026-11-29), il §5.6.6 degli accessi
(Q-BE-3) in `aa2064bb2`.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Il dettaglio sta nella sezione indicata.

* **Fase 1 — Il censimento in sola lettura** (§3-§9)
  * [x] La forma delle 195 pagine, il contenuto falso e stantio per area, gli oggetti senza pagina, le guide, le
    segnalazioni di codice, i metadati (2026-11-22)
* **Fase 2 — Le decisioni Q1-Q8** (§10)
  * [x] Q1-Q8 decise da Tid; Q7 riaperta e decisa di nuovo, strada (b), estesa a `config.stradario` (2026-11-22)
  * [x] R-BE1 … R-BE5, le risposte del team BE/FE (§9.1, 2026-11-22)
* **Fase 3 — Il giro 0, la documentazione, un'area per sessione** (§12-§16)
  * [x] 0a, area C (§12) · [x] 0b, area A (§13) · [x] 0c, area B (§14) · [x] 0d, area D (§15) · [x] 0e, area E
    (§16), tutte scritte e committate il 2026-11-22
  * [x] La doc auto-generata rigenerata da Tid dopo ogni area (2026-11-22)
* **Fase 4 — Il passo A: il brief riallineato e il vaglio preparato** (2026-11-23)
  * [x] La testata e questo piano; §2, §9 e §15.4 riallineati; il §4 marcato come censimento di partenza
  * [x] S31 riletta sul corpo dopo il giro 8b di `ui`: resta aperta (§12.3). Le otto pagine `manual/` toccate dai
    changeSet del 2026-11-23 riallineate (§12.5)
  * [x] I metadati trovati nei giri 0a-0e raccolti in §8.1
  * [x] Il vaglio per temi, con una proposta per tema (§17)
  * [x] La correzione del giro 0a riportata in `brief-db-catena-istanze-pdp` (§2.1 e §5)
  * [x] Commit (Tid, 2026-11-23, `a35a6636dc`, insieme al giro 1)
* **Fase 5 — Il giro 1: Q7, lo storico continuo di indirizzi, civici e stradario** (§18)
  * [x] ChangeSet e pgTAP scritti, provati sullo scratch con `scripts/prova_changeset.py` (2026-11-23,
    `20261123-38` … `-42`; la prova ha trovato `storico.indirizzi` che non accettava versioni, §18.2)
  * [x] Le pagine `manual/` e le guide allineate al comportamento nuovo (2026-11-23)
  * [x] Apply e pgTAP (Tid, 2026-11-23: applicato, test verdi)
  * [x] Doc auto-generata rigenerata (Tid, 2026-11-23): le schede di `indirizzi`, `indirizzi_dettaglio`,
    `config.stradario` e `storico.indirizzi` hanno il default e la forma nuovi
  * [x] Commit (Tid, 2026-11-23, `a35a6636dc`)
* **Fase 6 — Il vaglio per temi** (Tid, §17)
  * [x] Per ogni tema: qui, nel brief vicino o in un brief nuovo; l'ordine dei giri (Tid, 2026-11-23, §17.1)
  * [x] S4: la chiave è la coppia CF e P.IVA. S53: tema proprio (T12). S64 e S67 vanno nel brief degli accessi (T9)
    (Tid, 2026-11-23)
  * [x] Il brief nuovo di T9: [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md), aperto il 2026-11-25
  * [ ] Il brief nuovo di T6; S1 scritta in `sviluppo-gestione-clienti-v2`
* **Fase 7 — Le ricadute sul backend** (team BE/FE)
  * [x] R-BE6: le due scritture del portale su credenziale e veste (§16.3). La veste è chiusa (accessi 3c); la
    credenziale, con Q-BE-3, è passata a [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6.6
    (Tid, 2026-11-29)
  * [x] `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md`, riga 90: nomina
    `trgfn_emittenti_fiscali_guard_attivo`, che non esiste (§15.2)
  * [x] `docs/it/backend/core/manual/api_tracciamento.md`: la data va dopo lo Scopo, o l'indice la prende come
    descrizione (§12.4). Entrambe già a posto (team BE/FE, 2026-11-27, §26.1)
* **Fase 8 — I giri di codice dei temi che restano qui** (uno per tema, nell'ordine deciso in fase 6)
  * [x] Giro 2: T2, i permessi delle viste: analisi sul catalogo (2026-11-23, §19). Dentro `anagrafiche` niente da
    cambiare; S40 e `security_invoker` voluti
  * [x] Giro 2: la postura delle viste in tutto il database, decisa da Tid: l'app solo `SELECT` sulle viste
    (2026-11-23, §19.3)
  * [x] La postura delle viste passata a `brief-db-porte-aperte-dalla-sola-guc` §5, con la richiesta al BE unita a
    quella delle porte (2026-11-23, §19.3). Il BE ha risposto «nessuna scrittura su una vista» lo stesso giorno: il
    lavoro è tutto di quel brief, e il giro 2 di qui è chiuso
  * [x] Giro 3: T5, analisi sul catalogo e sul ramo BE (2026-11-23, §20)
  * [x] Giro 3: le decisioni D-T5-1 … D-T5-6, tutte le proposte (Tid, 2026-11-23, §20.2)
  * [x] Giro 3: pgTAP rosso, changeSet, CSV, note, guida e linee guida scritti e provati sullo scratch (2026-11-24, §20.4-§20.5)
  * [x] Giro 3: applicato da Tid su scratch e dbdev (2026-11-24, 01:26)
  * [x] Giro 3: pgTAP come app verdi (Tid, 2026-11-24; il resto dei rossi era già rosso prima), committato
  * [x] Giro 3: apply di -64, i COMMENT al presente (Tid, 2026-11-24)
  * [x] Giro 3: D-T5-6 decisa di nuovo, **b** (Tid, 2026-11-24, §20.6)
  * [x] Giro 3: la porta dei lucchetti riletta sul catalogo: è già chiusa per l'app dal 2026-11-17, niente da registrare (2026-11-24, §20.6)
  * [x] Giro 3-bis: D-T5-6 b, il tipo di contatto proposto: analisi, changeSet `20261123-68 … -73`, pgTAP, manual e guide, provati sullo scratch (2026-11-24, §20.8)
  * [x] Giro 3-bis: applicato, pgTAP verdi (Tid, 2026-11-24); doc auto-generata rigenerata (2026-11-24)
  * [x] Giro 3-bis: committato (Tid, 2026-11-24, `f9b1049de3`)
  * [x] Giro 3: il passaggio al BE (§20.7): fatto e committato il 2026-11-26 (PR #257)
  * [x] Giro 4: T7 diviso in T7a (indirizzi) e T7b (contatti e catasto) (Tid, 2026-11-24)
  * [x] Giro 4: T7a, analisi sul catalogo e guide verificate (2026-11-24, §21)
  * [x] Giro 4: T7a, D-T7a-3 … -7 decise come proposte (Tid, 2026-11-24, §21.2)
  * [x] Giro 4: T7a, D-T7a-1 e D-T7a-2 nella forma nuova, decise (Tid, 2026-11-24, §21.2)
  * [x] Giro 4: T7a, pgTAP rosso: due file, 28 rossi sui loro motivi (2026-11-24, §21.4)
  * [x] Giro 4: T7a, changeSet `20261123-74 … -94`, CSV, pgTAP adeguati, guida e note, provati sullo scratch (2026-11-24, §21.5)
  * [x] Giro 4: T7a, apply e pgTAP verdi come app (Tid); doc auto-generata rigenerata (2026-11-24)
  * [x] Giro 4: T7a, il passaggio al BE (§21.7): fatto e committato il 2026-11-26 (PR #257); un rosso DB già presente da vagliare
  * [x] Giro 5: T7b, il confine con T6 (Tid, 2026-11-25, §22) e l'analisi sul catalogo, guide verificate (2026-11-25, §22.1)
  * [x] Giro 5: T7b, le decisioni D-T7b-1 … -7 (Tid, 2026-11-25, §22.2: tutte come proposte)
  * [x] Giro 5: T7b, pgTAP rosso, changeSet `20261125-36 … -46`, guida e note, provati sullo scratch (2026-11-25, §22.4)
  * [x] Giro 5: T7b, apply e pgTAP (Tid); doc auto-generata rigenerata (2026-11-25)
  * [x] Giro 5: T7b, committato (Tid, `7f8d9506d`, PR #249)
  * [x] Giro 5: T7b, il passaggio al BE (§22.6): le otto voci fatte o censite senza modifiche, committato (2026-11-26)
  * [x] Giro 5-bis: il titolo IVA che chiede la partita IVA, anticipato da T10; analisi e decisioni D-T10a-1 … -3 (Tid, 2026-11-26, §23)
  * [x] Giro 5-bis: ⚠️ ritirato da Tid dopo la prova sullo scratch: il controllo esiste già nella matrice e nel guard
    del titolo, file tolti, numeri `20261125-77 … -80` liberi (2026-11-26, §23.4)
  * [x] Giro 6: T4, analisi sul catalogo, guide verificate, ciò che esiste già (2026-11-26, §24.1)
  * [x] Giro 6: T4, le decisioni (Tid, 2026-11-26, §24.5)
  * [x] Giro 6: T4, pgTAP rosso, changeSet `20261126-26 … -41`, doc, prova sullo scratch (2026-11-26, §24.7)
  * [x] Giro 6: T4, apply su scratch e dbdev e pgTAP verdi col runner (Tid, 2026-11-26)
  * [x] Giro 6: T4, commit (2026-11-26, «DB: anagrafiche giro 6 (T4)»)
  * [x] Giro 6: T4, il passaggio al BE (§24.5): le policy dei sette codici fatte (`8e0ced5b2`), il censimento applicativo fatto, la scheda in consultazione (team BE/FE, 2026-11-27, §26.1, D-BE-3)
  * [x] Giro 6: il rosso del rubinetto sul `-39`, codice nuovo `E_BILLING_ACCOUNT_NOT_FOUND`: `-42`, CSV, pgTAP, baseline, doc, prova sullo scratch (2026-11-27, §24.9)
  * [x] Giro 6: `-42`, apply su scratch e dbdev, pgTAP verde col runner, rubinetto senza accumuli (Tid, 2026-11-27)
  * [x] Giro 6: `-42`, commit (2026-11-27)
  * [x] Giro 6: la richiesta al BE di §24.9: evasa (`8e0ced5b2`, 2026-11-27)
  * [x] T8: analisi sul catalogo, guide verificate, ciò che esiste già; proposta di dividerlo in T8a, T8b, T8c (2026-11-26, §25)
  * [x] T8: D-T8-0, tre giri, nell'ordine T8c, T8b, T8a (Tid, 2026-11-27, §25.5)
  * [x] T8c: il reseller tolto e portato in [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27)
  * [x] T8c: le decisioni D-T8c-1 (solo PSP), -5, -7, -8, come proposte; -6 spostata nell'analisi degli ordini d'acquisto (Tid, 2026-11-27, §25.5)
  * [x] T8c: verifica critica dell'analisi sul catalogo e sulle guide, prima del giro (2026-11-27, §25.7)
  * [x] T8c: le cinque decisioni nuove di §25.7, D-T8c-9 … -13 (Tid, 2026-11-27)
  * [x] T8c: via di Tid (2026-11-27); range occupato `20261126-64 … -76` (il prossimo libero, da
    `scripts/prossimo_changeset.py`)
  * [x] T8c: pgTAP rosso, changeSet `20261126-64 … -74`, CSV, pgTAP adeguati, guide e note, provati sullo scratch (2026-11-27, §25.8)
  * [x] T8c: apply di `-64 … -74` su scratch e dbdev (Tid, 2026-11-27); il pgTAP nuovo verde sul giro applicato
  * [x] T8c: D-T8c-14 decisa **b** (Tid, 2026-11-27); `20261126-75` scritto e provato sullo scratch (§25.8.2)
  * [x] T8c: apply di `-75` su dbdev e scratch, pgTAP verdi (Tid, 2026-11-27); doc auto-generata rigenerata
  * [x] T8c: commit (2026-11-27, «DB: anagrafiche giro T8c, i ruoli d'impresa»)
  * [x] T8c: la richiesta al BE (§25.8.3): censita (team BE/FE, 2026-11-27, §26.1); il picker resta su Q-BE-1 (§26.3)
  * [x] T8b: l'analisi riverificata sul catalogo dopo il giro 6 e T8c: regge, quattro precisazioni (2026-11-27, §25.3)
  * [x] T8b: le decisioni D-T8b-1 … -4, tutte come proposte; S15 (`trgfn_emittenti_fiscali_normalize`) resta a T11
    (Tid, 2026-11-27, §25.5)
  * [x] T8b: via di Tid (2026-11-27); range occupato `20261126-83 … -90` (da `scripts/prossimo_changeset.py`)
  * [x] T8b: pgTAP rosso, changeSet `20261126-83 … -89`, CSV, pgTAP adeguati, guide e note, provati sullo scratch
    (2026-11-27, §25.9)
  * [x] T8b: apply di `20261126-83 … -89`, pgTAP verdi (Tid, 2026-11-27)
  * [x] T8b: baseline B-7 sulle righe del giro, confronto verde (2026-11-27, §25.9)
  * [x] T8b: doc auto-generata rigenerata (Tid, 2026-11-27)
  * [x] T8b: commit (2026-11-27, «DB: anagrafiche giro T8b, l'emittente»)
  * [x] T8b: la richiesta al BE (§25.9.2): censita (team BE/FE, 2026-11-27, §26.1)
  * [x] T8a: le decisioni D-T8a-1 … -12, tutte come proposte; D-T8a-4 senza lock della filiale, D-T8a-10 col paese
    del soggetto della banca (Tid, 2026-11-27, §25.5)
  * [x] T8a: l'analisi riverificata sul catalogo dopo T8c e T8b (2026-11-27, §25.10)
  * [x] T8a: le decisioni di §25.10 come proposte: D-T8a-6 a T12, D-T8a-12 nel brief del BLOCK, D-T8a-11 a, D-T8a-13
    (Tid, 2026-11-27)
  * [x] T8a: D-T8a-4 bis, `istanza_utility_id` bloccata; via di Tid (2026-11-27)
  * [x] T8a: range `20261127-11 … -30` (da `scripts/prossimo_changeset.py`, occupato coi segnaposto)
  * [x] T8a: pgTAP nuovo, changeSet, CSV, pgTAP adeguati, guide e pagine, provati sullo scratch (2026-11-27, §25.11)
  * [x] T8a: apply di `20261127-11 … -30` su scratch e dbdev, pgTAP verdi, i due test di RLS compresi (Tid, 2026-11-27)
  * [x] T8a: doc auto-generata rigenerata (Tid, 2026-11-27)
  * [x] T8a: baseline B-7 sulle righe del giro, confronto verde su scratch e dbdev (2026-11-27, §25.11)
  * [x] T8a: commit (2026-11-27, «DB: anagrafiche giro T8a, i conti bancari»)
  * [x] T8a: la richiesta al BE (§25.11.3): fatta e committata (team BE/FE, `e3b39de2b`, 2026-11-27, §26.1)
  * [x] T8a: D-T8a-14 a, colonne `text`, in questo giro (Tid, 2026-11-27): `-12`, e i file `-12 … -29` rinumerati `-13 … -30`
  * [ ] Poi un giro per tema nell'ordine di §17.1: T12, T3, T10, T11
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
  * [x] Q-BE-2 e Q-BE-5: analisi e proposte D-QBE2, D-QBE5 a, accettate da Tid (2026-11-28, §26.4)
  * [x] Q-BE-2 e Q-BE-5: pgTAP rosso, changeSet `20261128-05` e `-06`, pagine `manual/`, provati sullo scratch (2026-11-28, §26.4.1)
  * [x] Q-BE-2 e Q-BE-5: apply di `20261128-05` e `-06`, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-11-28)
  * [x] Q-BE-2 e Q-BE-5: baseline B-7, la riga di `E_EMITTENTE_DEFAULT_SINGLETON` tolta (rientrato, 2026-11-29, §26.4.1)
  * [x] Q-BE-2 e Q-BE-5: commit (2026-11-28, «DB: anagrafiche, le risposte a Q-BE-2 e Q-BE-5»)
  * [x] Q-BE-2 e Q-BE-5: la richiesta al BE (§26.4.2): evasa e committata (team BE/FE, 2026-11-29, §27.8)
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
  * [ ] T13: la richiesta al BE (§31.7) e le due gestioni (§31.4), team BE/FE
* **Fase 9 — Il giro dei metadati** (§8)
  * [ ] I COMMENT, i commenti nei corpi e le note di seed che i giri di codice non hanno già riscritto
* **Fase 10 — L'archiviazione** (§11)
  * [ ] I criteri di §11; il brief in `work-done/`, il debito spostato nei brief dei temi

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-22. **A chi:** Tid e team DB.
> **Origine:** revisione della documentazione dello schema `anagrafiche` chiesta da Tid: cercare le parti stantie e
> quelle che non descrivono lo sviluppo di oggi. Metodo dei brief di revisione di `catalogo`, `dbops`, `documenti`,
> `maintenance` e `ui` ([brief-db-revisione-ui](../work-done/2026/brief-db-revisione-ui.md)).
> **Brief vicini verificati:**
> [brief-db-catena-istanze-pdp](brief-db-catena-istanze-pdp.md) ha già i rami irraggiungibili di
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
[brief-db-catena-istanze-pdp](brief-db-catena-istanze-pdp.md).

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
* **Debito da portare nel registro dei residui** (con la riga in PROJECT_CONTEXT): «`anagrafiche` sul verbo, per tutte
  le specializzazioni insieme». Fornitori, vettori, PSP e le altre specializzazioni oggi sono scrivibili dall'app;
  T13 non le porta al modello «una scrittura = un verbo» (D-T13-11 a, Tid, 2026-11-29, §31.5.2).

## 12. Giro 0a — l'area C, 2026-11-22 (scritto, committato)

L'ha scritto la sessione DB col via di Tid, con cinque agenti per gruppi di oggetti (clienti e categorie; la chiave
unica del cliente manuale; il billing account; l'azienda del billing account; istanze, PDP e dati precontrattuali) e
uno per le guide. Le pagine sono lette dai corpi del catalogo di dbdev (`pg_get_functiondef`, `pg_get_triggerdef`,
`pg_get_constraintdef`, `pg_policy`), dalle schede auto-generate e dai pgTAP. Descrivono il comportamento di oggi:
ogni difetto sta al presente nella sezione «⚠️ Che cosa oggi non copre» della pagina, senza numeri né nomi di brief.

### 12.1 Che cosa è scritto

* **Le 57 pagine esistenti dell'area C**, tutte nella cornice. Riscritte dal corpo quelle che §4.1 dava da
  riscrivere, e altre che erano nel formato vecchio pur reggendo nel contenuto (`trgfn_billing_account_guard_admin_globale`,
  `trgfn_billing_account_link_ef`, `trgfn_istanze_utilities_require_utility_dichiarata`, `categorie_clienti`).
* **Sei pagine nuove:** `fn_check_pdp_occupato` e le cinque della chiave unica (`fn_guard_clienti_chiave_unica_di`,
  `fn_guard_clienti_chiave_unica_gestore_globale`, `trgfn_clienti_guard_chiave_unica`, `trgfn_efba_guard_clienti_chiave`,
  `trgfn_istanze_utilities_guard_clienti_chiave`). Ogni oggetto dell'area C ha ora la sua pagina.
* **Due blocchi comuni** (Q2): `anagrafiche/_chiave-unica-cliente.md` (la regola, chi occupa la chiave, le quattro
  strade che la toccano, il controllo al COMMIT; incluso in 7 pagine) e `anagrafiche/_emittente-del-billing-account.md`
  (i tre livelli, i quattro movimenti del collegamento, la storia come documento numerato; incluso in 17 pagine).
* **`guide/generazione-cliente.md`**, riscritta per intero: la creazione in una chiamata con `fn_crea_cliente`, l'ordine
  vero dei trigger, lo stato del PDP per occupazione, un cliente per billing account, la storia dell'azienda, S1 al
  presente nel subentro.
* **`guide/gestione-delle-istanze-utility.md`**, nei soli punti di §6 più due link a `manual/` che puntavano alla pagina
  invece che alla scheda.

### 12.2 Che cosa ha corretto o aggiunto al censimento

* **S14** è precisato in §7: nessuna funzione del DB scrive `pdp.cliente_id`, e il presidio muto è il lock, non il guard.
* **Il ruolo del cliente non si copia mai dal billing account.** `trg_clienti_guard_ruolo_cliente_ins_upd` viene per nome
  prima di `trg_clienti_sync_utility_from_ba_ins_upd` e rifiuta il ruolo NULL: il «scrive se manca» del COMMENT vale
  solo per la utility.
* **I rami «senza data» e «annullato» di `trgfn_clienti_set_parent_istanza` sono irraggiungibili anche in INSERT**: la
  `WHEN` del trigger si valuta dopo `trgfn_clienti_set_periodo`, che all'annullato toglie le date. Ricavato dalla
  semantica dei trigger, non provato con un caso. Smentisce il §2.1 di [brief-db-catena-istanze-pdp](brief-db-catena-istanze-pdp.md)
  («li raggiunge solo un INSERT»), e il suo §5 è vecchio: `trgfn_clienti_sync_stato_pdp` segue l'occupazione, non AT/CH.
  Da riportare in quel brief quando si riprende (non toccato da qui).
* **Lo stato del PDP non si aggiorna col calendario**: si ricalcola solo quando si scrive un cliente, e nessun job lo
  rifà. Una chiusura con data futura libera il PDP alla scrittura successiva.
* **Nessuna funzione del DB crea un'istanza vera** (con PDP): `fn_crea_billing_account` crea solo la fittizia; le altre
  scritture su `istanze_utilities` sono UPDATE (la catena, il clone del catasto).
* `E_ISTANZA_UTILITY_SENZA_UTILITY` è in `config.messaggi_errore` e nessuna funzione lo solleva.
* `categorie_clienti` non è mai stata «backfillata a STANDARD»: `billing_account.categoria_cliente_id` è NOT NULL e
  senza default.
* Le policy di `clienti` e `billing_account` misurano la stessa azienda e lo stesso ruolo: la differenza «LEFT JOIN /
  JOIN interno» che le pagine di `vw_clienti_codice_ba` e `vw_clienti_lista` descrivevano non esiste.
* **§8**: M9 più largo, e tre metadati nuovi (M9-bis, M19, M20, M21): in §8.1.

### 12.3 Segnalazioni di codice nuove

Lette sui corpi dagli agenti del giro, non provate con un caso. Si vagliano con le altre di §7, nei giri di codice.

| # | Dove | Che cosa |
| --- | --- | --- |
| S24 | `fn_check_ba_coppia_emittente_omogenea` | Risolve l'azienda con `fn_get_emittente_fiscale_id`, che passa dal livello «azienda di chi agisce». Quando un operatore in sessione toglie un collegamento, il BA rimasto si confronta con l'azienda dell'operatore e non con la predefinita su cui ricade: il passo passa anche se l'albero o l'istanza diventano misti per l'installazione, ed è respinto anche se restano omogenei. `test-istanza-ba-gestore-globale-v1.sql` (test 1 e 5) tratta il primo caso come lecito |
| S25 | `trgfn_efba_guard_albero_emittente`, `trgfn_efba_guard_storia_emittente` | Una modifica che trasforma la riga predefinita in un collegamento, o il contrario, non chiama il controllo sui BA senza collegamento (il gemello dell'istanza sì). Il caso è possibile perché il singleton è differito. Sostituire la predefinita cancellandola e reinserendola è respinto alla cancellazione quando un BA senza collegamento ha storia, anche se la riga nuova riporta la stessa azienda |
| S26 | I due guard sullo spostamento della predefinita | Guardano lo stato dopo, non la differenza: una coppia mista che c'era già ferma ogni spostamento che non vada sull'azienda dell'altro BA |
| S27 | `vendite.fatture` | Non ha `script.trgfn_doc_guard_emittente_ba`, che hanno ordini, DDT, commesse e resi: una fattura in bozza resta all'azienda di prima quando il BA cambia azienda |
| S28 | L'albero dei billing account | Nessun limite di profondità e nessun controllo dei cicli: è rifiutato solo «parent = sé stesso». Spostare un BA da un parent a un altro con attività da fatturare non è controllato (solo togliere il parent) |
| S29 | `billing_account.valuta_id` | Senza FK a `config.valute` (`fornitori` e `gestori` l'hanno) |
| S30 | `soggetti_ruoli.tipo_ruolo_id` | Non è bloccato: un ruolo `CL` può cambiare tipo dopo che il suo BA esiste |
| S31 ✔︎ | `trgfn_billing_account_guard_admin_globale`, `trgfn_billing_account_link_ef` | Un `app.current_user_id` che non è un numero è trattato come «nessun utente», e i due trigger lasciano passare la riga. ⚠️ **Riletta il 2026-11-23 sul corpo vivo**, dopo `20261123-19` (giro 8b di [brief-db-revisione-ui](../work-done/2026/brief-db-revisione-ui.md)): i due trigger leggono l'utente da `script.fn_utente_di_sessione`, che un valore illeggibile lo rifiuta, ma la chiamata è dentro `EXCEPTION WHEN OTHERS THEN v_user_id := NULL`: il BB solleva, i trigger ingoiano. **Resta aperta**; la correzione è togliere il blocco, come in `fn_id_fiscale_bloccato`, che dallo stesso changeSet lascia salire il rifiuto |
| S32 | `fn_lookup_utilities_per_ba` | Non confronta il codice del ruolo con il ruolo del BA; un id che non corrisponde a nessun BA non è rifiutato |
| S33 | `fn_crea_billing_account` | Senza sessione, i guard dell'azienda girano prima del collegamento che la funzione scrive. Con `usa_sequenza` spento il codice manca e il rifiuto è un NOT NULL, non un codice di dominio |
| S34 | I clienti | `trgfn_clienti_guard_ruolo_cliente` ripete un controllo che il BA fa già. In `fn_update_cliente` un delta che non è un oggetto dà l'errore tecnico di PostgreSQL, e `categoria_aggiornata` vale vero anche se la categoria non cambia. `fn_get_evento_stato_corrente_cliente` è STABLE PARALLEL SAFE e sui rifiuti chiama `fn_log_and_raise_error`, che non lo è. Il modello non dice in quali stati un cliente può nascere. Un cliente chiuso il giorno stesso dell'attivazione ha un periodo vuoto |
| S35 | `pdp` | `parent_istanza_id` di un'istanza può puntare alla riga stessa. Un PDP che ha avuto un cliente non si disattiva più (conta qualunque cliente). `DISM` non chiude niente. Nel contesto d'errore di `trgfn_pdp_a10_guard` la chiave è `column` invece di `campo`, quindi il form non evidenzia il campo; il contesto di `E_CODICE` in `trgfn_pdp_set_default_stato` è malformato, e uno stato passato all'INSERT non si giudica |
| S36 | `istanze_dati_precontrattuali` | Il blocco dopo il contratto guarda `vendite.contratti_utilities` e non `vendite.offerte_commerciali_utilities`, che pure nomina la riga; la DELETE risponde `E_COLONNA_NON_MODIFICABILE` senza campo; non c'è una porta di manutenzione |
| S37 | `vw_istanze_utilities_dettaglio`, `vw_pdp` | La prima non è `security_invoker` (oggi innocuo: le sue tabelle non hanno RLS). In `vw_pdp` il `LEFT JOIN clienti` non espone né filtra nulla, e la vista non espone `attivo` |

pgTAP mancanti, trovati scrivendo la sezione «Test»: nessun test proprio per `trgfn_clienti_guard_ruolo_cliente`,
`trgfn_clienti_set_periodo`, `fn_check_pdp_occupato`, `trgfn_billing_account_gen_codice`; il rifiuto per storia di
`fn_guard_ba_gestore_globale_storia` e il rifiuto all'INSERT di `trgfn_billing_account_guard_istanza_emittente` non
sono provati direttamente; di `trgfn_clienti_sync_stato_pdp` è provato solo il ritorno a DISP.

### 12.4 Le verifiche

* Il controllo meccanico rilanciato dalla sessione che coordina sulle 63 pagine dell'area: tutte nella cornice, data 22
  novembre 2026, nessun blocco di codice, nessun marcatore fuori dalle Note di migrazione, nessun link a `manual/` né
  morto. Gli unici nomi che il catalogo non conosce sono nomi di prima citati di proposito nelle Note di migrazione
  (`uq_clienti_istanza_utility`, `trgfn_pdp_protect_cols`, `trg_pdp_protect_cols_upd`). I due blocchi non contengono il
  tag include letterale.
* Le due guide: link e nomi verificati sul catalogo. L'avviso di markdownlint su `#area-tecnica-esempi` è un falso
  positivo (zensical toglie la lineetta e collassa i trattini).
* **La doc auto-generata è rigenerata da Tid il 2026-11-22** (passo 4): le sei schede delle pagine nuove le
  includono, e nell'indice dello schema nessun oggetto dell'area C porta più un marcatore come descrizione (i 92 che
  restano sono delle aree A, B, D, E). La rigenerazione ha cambiato anche `docs/it/backend/core/index.md`, che non è
  di questo lavoro e resta fuori dal commit: la descrizione di `api_tracciamento` diventa «Ultimo aggiornamento**: 22
  novembre 2026», segno che la pagina BE ha la data prima dello scopo (al team BE/FE).
* La build della doc non è lanciata.
* `billing_account.md` è di 178 righe: la tabella ha quattro policy, tre chiavi composte e i lock da spiegare.
* Residui fuori dai punti assegnati, da chiudere col giro della guida: in `gestione-delle-istanze-utility` restano due
  frasi di cronaca («Fino al 2026-10-08…», «decisione di Tid del…»).

### 12.5 Le pagine invecchiate dai changeSet del 2026-11-23

Le pagine del giro 0 sono scritte dal catalogo del 22. Il giorno dopo due cantieri vicini hanno riscritto otto
funzioni dello schema, senza toccarne le pagine. Riallineate dal passo A (2026-11-23), lette dal corpo vivo di dbdev:

* `20261123-03` ([brief-db-magazzino-tutte-le-scritture-dal-verbo](../work-done/2026/brief-db-magazzino-tutte-le-scritture-dal-verbo.md),
  P-5a) porta `fn_crea_emittente_fiscale`, `fn_crea_fornitore`, `fn_crea_cliente`, `fn_crea_billing_account`,
  `fn_crea_contatto` e `fn_indirizzo_elemento` a `script.fn_guard_campi_ammessi`. Il comportamento non cambia (stesso
  codice, stessa frase, `context.campo`): le sei pagine prendono il BB nel «Vedi anche».
* `20261123-19` ([brief-db-revisione-ui](../work-done/2026/brief-db-revisione-ui.md), giro 8b) porta `fn_id_fiscale_bloccato` e i due
  trigger del BA a `script.fn_utente_di_sessione`. La pagina di `fn_id_fiscale_bloccato` regge (dice «l'utente della
  richiesta», senza dire come si legge). Le due pagine dei trigger prendono il BB nel «Vedi anche» e, in «Che cosa
  oggi non copre», il blocco che ingoia l'errore (S31, §12.3).

⚠️ La lezione per i giri di codice: prima di toccare un oggetto si guarda se ha un changeSet più recente della sua
pagina. Le pagine di questo brief invecchiano anche coi cantieri degli altri.

## 13. Giro 0b — l'area A, 2026-11-22 (scritto, committato)

Stesso metodo del giro 0a: quattro agenti per gruppi di oggetti (il soggetto; il cambio di natura e i ruoli; i dati
societari; i titoli IVA) e uno per la guida, dai corpi del catalogo di dbdev, dalle schede e dai pgTAP.

### 13.1 Che cosa è scritto

* **Le 31 pagine esistenti dell'area A**, tutte nella cornice. Riscritte dal corpo `soggetti`, `soggetti_ruoli`,
  `dati_societari`, `trgfn_soggetti_normalize`, `fn_crea_soggetto_pf`, `fn_crea_soggetto_pg`, `soggetti_titoli_iva`,
  `soggetti_titoli_iva_ambiti`, `soggetti_titoli_iva_movimenti`; le altre allo standard, col contenuto riverificato.
* **21 pagine nuove**, tutte quelle di §5 per l'area A: la famiglia del cambio di natura (6), le regole per natura sul
  soggetto (4), i verbi dei dati societari (5), il titolo IVA ammesso dalla natura (6). Ogni oggetto dell'area A ha
  ora la sua pagina.
* **Quattro blocchi comuni**: `_identificativo-fiscale.md` (incluso in 4 pagine), `_cambio-di-natura.md` (6),
  `_dati-societari.md` (6), `_titolo-iva-per-natura.md` (7).
* **`guide/soggetti-e-ruoli-anagrafici.md`**, riscritta quasi per intero: i due verbi di nascita, la natura e le sue
  regole, l'identificativo bloccato, il cambio di natura, i dati societari coi verbi, i titoli IVA per natura; i ruoli
  con le specializzazioni vere (`RE` è il reseller, nessun referente); «Il soggetto non ha un emittente fiscale» al
  posto di §5a-bis; «Subito o al COMMIT» al posto dell'elenco dei trigger; due ER piccoli, veri colonna per colonna.
  Il titolo di §5b è rimasto identico perché due pagine di `script` lo linkano per anchor.

### 13.2 Che cosa ha corretto o aggiunto al censimento

* **S4, S20, S21, S30 reggono**, riverificate sui corpi. S4 si precisa: un doppione esatto (stesso CF, stessa P.IVA)
  lo ferma l'indice unico con l'errore tecnico, non un `E_ADMIN_*`; in `fn_crea_soggetto_pf` c'è l'asimmetria
  opposta (il pre-controllo ferma una ditta col CF di un privato, che l'indice ammetterebbe). S20 si precisa: la
  stringa vuota per un soggetto italiano la ferma il validatore del formato; fuori dall'Italia, o come P.IVA di un
  privato, passa e resta bloccata come valore scritto.
* **S21 è più largo**: `zeroerp_app` ha `arwd` su tutte le 19 viste di `anagrafiche`, non solo su
  `vw_risorse_umane_dettaglio`. E `trg_soggetti_a10_guard_obbligatori_ruoli_upd` è differito ma porta la fascia
  `a10` (gli altri differiti hanno `def`).
* **§6, «i guard dei dati societari sono immediati»**: vale per i guard delle regole (tipo soggetto, forma, canale:
  `BEFORE ROW`, non differibili). Sono differiti, su `dati_societari`, i due trigger generici del padre attivo, e su
  `soggetti` il guard «required» e quello della forma rispetto alla natura.
* **I motivi del cambio di natura sono 10 codici**, non 9 (§5 univa cliente PA e split payment). I «due rifiuti
  mancanti» di `soggetti_titoli_iva` (§4.2) sono `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI` e
  `E_DATO_FISCALE_SENZA_TIPO_SOGGETTO` sulla natura tolta.
* Il codice del lock di `trgfn_soggetti_gen_codice` è `E_CODICE_NON_MODIFICABILE` (§4.2 e la pagina vecchia dicevano
  `CODICE_NON_MODIFICABILE`, che resta in `config.messaggi_errore` come dice S21). Con la sequenza spenta funzione e
  trigger si tolgono, non restituiscono NULL.
* Il codice mancante di `trgfn_dati_societari_guard_tipo_soggetto` (§4.2) è `E_DATI_SOCIETARI_SOGGETTO_NON_TROVATO`.
* `anagrafiche.soggetti` è in `config.storico_set_storicizza`: il suo storico è continuo, a differenza di S9. La
  tabella non ha RLS.
* La RLS dei tre titoli IVA concede le righe solo al ruolo `OPERATORE` col perimetro d'emittente: portale, shop e
  API non vedono nessun titolo.
* La matrice natura ↔ ruolo è «aperta» solo per un ruolo senza nessuna riga: basta una riga, anche spenta, a
  vincolarlo.
* Su `soggetti_ruoli` l'unica FK `RESTRICT` verso il ruolo è quella da `risorse_umane`; `fk_tipi_ruoli_config` è
  `NO ACTION`, `fk_soggetti_anagrafiche` è `CASCADE`.
* **§8**: la correzione di M16, M15-bis e M22 in §8.1.

### 13.3 Segnalazioni di codice nuove

Lette sui corpi dagli agenti del giro, non provate con un caso; ✔︎ = riletta sul catalogo dalla sessione che coordina.

| # | Dove | Che cosa |
| --- | --- | --- |
| S38 ✔︎ | `fn_check_cambio_natura_soggetto` | **Il passaggio per la natura vuota aggira i due motivi definitivi.** Con la natura nuova NULL si guardano solo i titoli IVA; i controlli di macro-tipologia e documenti girano solo se la natura vecchia c'è. X → NULL → Y, anche nella stessa transazione, porta una società a privato, o una ditta con documenti a privato. Nessun guard di `soggetti` rifiuta la natura NULL. Anche la natura ammessa dei ruoli non si ricontrolla al cambio di natura |
| S39 | Lo spegnimento del soggetto | **Un soggetto non si spegne.** Al COMMIT deve avere un contatto (`trgfn_soggetti_guard_soggetto_contatti`), e delle nove figlie che bloccano la disattivazione solo `risorse_umane` e `soggetti_titoli_iva` hanno `attivo`: le altre bloccano finché esistono. Una società di capitali non può togliere i dati societari; un ruolo nominato da un documento non si cancella. Da leggere come un tema solo |
| S40 | I permessi | `fn_soggetto_primo_documento` e `fn_titoli_iva_non_ammessi_conta` sono `SECURITY DEFINER` con EXECUTE a `PUBLIC`. `vw_soggetti_ruoli_dettaglio` non è `security_invoker` (oggi innocuo). Il DML sulle viste è in 13.2 (S21) |
| S41 | I dati societari | Una DELETE diretta non guarda la natura (la pretesa la tiene solo il verbo). Due prime scritture concorrenti in `fn_scrivi_dati_societari` urtano `uq_ds_soggetto` con l'errore grezzo. Una società di capitali creata senza forma riceve il `NOT NULL` (23502) senza codice. Il codice SDI di 6 o 7 caratteri vale per chiunque. Un cambio di `soggetti.stato_id` o delle policy della forma non rilegge le righe scritte. `trgfn_dati_societari_guard_tipo_soggetto` non ha fascia, parla dopo i guard di forma e canale e gira a ogni UPDATE (niente `OF`) |
| S42 | La natura ammessa dei ruoli | I messaggi di `E_RUOLO_NATURA_NON_AMMESSA` e `E_RUOLO_NATURA_TIPO_DET_NULL` mostrano gli id; il contesto non ha `campo`; una riga di matrice spenta non tocca i ruoli che esistono |
| S43 | Il soggetto | `trgfn_soggetti_normalize` scatta anche in modifica: un UPDATE che porta `stato_id` a NULL riceve lo stato proposto. Il dispatch del CF/P.IVA non ha `UPDATE OF`: un soggetto con un CF che il validatore non accetta non si modifica in nessun campo; con una natura inesistente va in errore tecnico (`INTO STRICT`) prima della FK; uno stato senza validatore passa. Il DB non normalizza CF e P.IVA (maiuscole); `stato_id`, metà della chiave fiscale, non è bloccato; la stringa vuota conta come «scritta». `ragione_sociale_completa` è NULL se manca nome o cognome; `codice` ammette NULL. Nei due verbi di nascita il tipo di contatto di ripiego è «il primo per id» |
| S44 | I titoli IVA | Nessuno verifica che il titolo di un movimento di fattura sia del cliente e dell'emittente della fattura. Un titolo spento si ferma solo al COMMIT. Nessuna funzione scrive i movimenti `NOTA_CREDITO`, e niente impedisce di restituire più di quanto la fattura aveva consumato. Un titolo sfondato non lo segnala nessuno. `imponibile_utilizzato` si aggiorna direttamente e resta fino al movimento successivo. La regola «un titolo per tutto non ha ambiti» è in due sedi (`trgfn_soggetti_titoli_iva_guard_coerenza` e `fn_check_titolo_iva_ambito`). Il rifiuto di `trgfn_soggetti_titoli_iva_guard_ambito` indica sempre `valido_al` |

pgTAP mancanti, trovati scrivendo la sezione «Test»: nessun test proprio per `trgfn_soggetti_gen_codice`,
`trgfn_soggetti_normalize`, `fn_regime_pa_campo_non_ammesso`, `trgfn_soggetti_guard_forma_giuridica_natura` (provato
solo per comportamento), `vw_soggetti_ruoli_dettaglio`.

### 13.4 Le verifiche

* Il controllo meccanico rilanciato dalla sessione che coordina sulle 52 pagine dell'area: tutte nella cornice, data
  22 novembre 2026, nessun blocco di codice, nessun marcatore fuori dalle Note di migrazione, nessun link a `manual/`
  né morto. I nomi che il catalogo non conosce stanno tutti nelle Note di migrazione (`fn_consuma_plafond_titolo_iva`,
  `trgfn_soggetti_guard_titoli_iva_ammessi`, `clienti.iva_id`). I quattro blocchi non hanno `##` né il tag include.
* La guida: link tutti vivi, nessun link a `manual/`, a brief o col prefisso `/it`, blocchi solo `mermaid`.
* **La doc auto-generata è rigenerata da Tid il 2026-11-22** (passo 4): le 21 schede delle pagine nuove le
  includono; nell'indice restano 57 marcatori, delle aree B, D, E.
* Misura: `soggetti` (196 righe), `soggetti_titoli_iva` (199), `soggetti_titoli_iva_movimenti` (191) passano il
  tetto di 150; una trentina di righe a testa sono del «Vedi anche».
* La build della doc non è lanciata.

## 14. Giro 0c — l'area B, 2026-11-22 (scritto, committato)

Stesso metodo: sei agenti per gruppi di oggetti (i contatti, con la loro guida; il catasto; l'indirizzo, lo stradario
e le viste risolte; il tipo d'indirizzo ammesso; gli indirizzi obbligatori; i verbi di creazione e di copia) e uno
per la guida degli indirizzi.

### 14.1 Che cosa è scritto

* **Le 37 pagine d'oggetto dell'area B**, tutte nella cornice; riscritte dal corpo quelle che §4.3 dava da
  riscrivere.
* **28 pagine nuove**, tutte quelle di §5 per l'area B: il tipo d'indirizzo ammesso e il picker (10), gli indirizzi
  obbligatori (11), la copia di un indirizzo (7). Ogni oggetto dell'area B ha ora la sua pagina.
* **Q3 applicata**: `manual/catasto-architettura.md` è diventata la guida `guide/catasto-delle-istanze.md`,
  registrata nella nav di `mkdocs.yml` e `mkdocs.zensical.yml` e in `docs/it/readme.md`; i link delle quattro pagine
  del catasto e di `generazione-cliente` puntano lì. La pagina di `manual/` è tolta.
* **Cinque blocchi comuni**: `_contatto-predefinito.md` (incluso in 3 pagine), `_indirizzo-libero-o-dettaglio.md` (5),
  `_tipo-indirizzo-ammesso.md` (12), `_indirizzi-obbligatori.md` (11), `_copia-indirizzo.md` (5).
* **Le guide**: `gestione-dei-contatti` riallineata per intero (la chiave del predefinito, il guard del contesto, il
  verbo, l'ordine di `script.fn_get_contatti`, gli ER rifatti, gli esempi col verbo); `gestione-degli-indirizzi`
  corretta nei punti di §6 (lo storico, `proc_bump_indirizzi_dettaglio`, le colonne, l'esempio di indirizzo
  normalizzato, i due guard mancanti nella tabella), più in R9 il titolare che non si cambia e il titolare che resta
  bloccato da un requisito nuovo.

### 14.2 Che cosa ha corretto o aggiunto al censimento

* **S3, S8, S10, S11, S16, S19 reggono**, riverificate sui corpi. S3 è più larga: la colonna `cap` di un libero è il
  CAP di una via del comune (quello della riga è `cap_codice`), e in un comune senza vie `cap` e `provincia` restano
  vuoti. S10 è più larga: palazzina, scala, piano e interno si confrontano grezzi come l'estensione; l'errore senza
  criteri non ha codice; `p_limit` negativo dà l'errore tecnico; `%` e `_` fanno da jolly; la ricerca per testo non
  usa l'indice trigram. S19: per comune e CAP il rifiuto arriva dal giudizio della forma, non dalla FK; per uno stato
  tolto il normalize scrive lo stato proposto, e un indirizzo estero cambia stato senza che nessuno lo dica.
* **S9 è più largo nel perimetro e nella cancellazione.** Lo storico a richiesta vale anche per `config.stradario`.
  `indirizzi_soggetti` invece ha lo storico continuo (`storicizza` nasce `true`, la tabella è nel registro), come
  `catasto_unita_immobiliari`. E una **DELETE** su una tabella a richiesta lascia traccia solo se il flag *salvato*
  sulla riga è acceso: dopo ogni modifica il trigger lo rimette a `false`, quindi cancellare un indirizzo di ruolo,
  un civico o una via lascia traccia solo se la riga è stata scritta con `true` e non più modificata. Da aggiungere a
  R-BE5 e da vagliare: la decisione Q7 riguarda le modifiche, non è detto che copra le cancellazioni. Il COMMENT di
  `indirizzi_dettaglio.storicizza` è M23 (§8.1). La guida sbagliava anche il tipo di operazione
  dello storico (1/2/3, non A/U/D).
* **`contatti`**: la FK del ruolo è `ON UPDATE CASCADE` senza azione in cancellazione (lo è solo quella del soggetto).
  Il falso più grosso della pagina di `fn_crea_contatto` era «il primo contatto di un ruolo diventa default».
* **Il catasto**: `CATASTO_SOURCE_NOT_FOUND` non è più nemmeno in `config.messaggi_errore`. Il trigger del cliente che
  aggancia il parent è `BEFORE INSERT OR UPDATE OF pdp_id, data_attivazione`. Le tabelle del catasto non hanno né
  azienda né RLS. **`db/pgtap/anagrafiche/test-catasto-unita-immobiliare.sql` prova la colonna `istanza_utility_id` e
  la sua FK, che non esistono più**: era nelle baseline dei rossi come `ERRORE_FIXTURE`. **Ritirato** (Tid, 2026-11-22): file tolto, le sue tre righe
  tolte dalle baseline, le sezioni «Test» delle pagine aggiornate; il catasto resta provato da `test-simula-subentro.sql`.
* **Il cambio di titolare di un indirizzo** si raggiunge solo dalla porta di manutenzione: prima scattano i lock
  (`E_INDIRIZZO_*_TITOLARE_IMMUTABILE`). I guard degli obbligatori su `indirizzi` e `indirizzi_soggetti` sono
  differiti solo su UPDATE e DELETE; alla nascita li pretendono quelli su `soggetti` e `soggetti_ruoli`.
* **La fascia dei trigger differiti** (13.2): «i differiti hanno `def`» vale per `soggetti`; su `indirizzi` e
  `indirizzi_soggetti` tutti i differiti hanno `a10`. Non è un difetto di quelle due tabelle.
* `proc_bump_indirizzi_dettaglio` ha un chiamante: `maintenance.proc_bump_toponomastica`. Nessun oggetto del DB
  chiama `fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli` (lettura del BE), che a differenza delle gemelle non
  prende `p_oggi`. Il terzo ripiego di `indirizzo_display` in `vw_indirizzi_resolved_base` non si raggiunge mai: il
  display di un libero è via e numero, senza il luogo. Il registro `config.azioni_riga` tiene `COPIA_INDIRIZZO_RUOLO`
  spenta, e punta a due oggetti ritirati: voluto.
* Su `soggetti`, `soggetti_ruoli`, `indirizzi`, `indirizzi_soggetti`, `contatti` la RLS è spenta: i guard e le check
  `SECURITY INVOKER` vedono tutto, e il COMMENT di `fn_check_tipo_indirizzo_soggetto` («i tipi che chi chiama vede»)
  promette un filtro che non c'è.
* **§8**: M17 confermato e più largo, M17-bis, M24, M25 in §8.1.
* Fuori da `anagrafiche`: `config.tipi_ruolo_tipi_indirizzo` ha due FK uguali su `tipo_ruolo_id`
  (`fk_tipi_ruoli_tipi_indirizzo_ruolo`, `fk_tipi_ruolo_tipi_indirizzo_tipo_ruolo`).

### 14.3 Segnalazioni di codice nuove

Lette sui corpi dagli agenti del giro, non provate con un caso salvo dove detto.

| # | Dove | Che cosa |
| --- | --- | --- |
| S45 | Il contatto obbligatorio | Cancellare l'ultimo contatto passa (il guard scatta solo sulle scritture del soggetto), e dopo ogni modifica del soggetto è rifiutata qualunque cosa cambi. `soggetti.default_contatto_id` non si svuota mai; cancellare il contatto puntato è rifiutato al COMMIT dalla FK differita. Ogni scrittura del predefinito del contesto `soggetto` riscrive il soggetto e ne fa scattare tutti i trigger. Da leggere con S39 |
| S46 | `fn_crea_contatto` | Il doppione per tipo dà l'errore grezzo `23505`; un `tipo_contatto_id` non numerico dà un errore di conversione invece di `E_CONTATTO_INCOMPLETO`; `default_context` è fra le chiavi ammesse ma il valore è sostituito |
| S47 | Il catasto | Il clone si fa una volta: un cambio di catena dopo il clone, o un'unità comparsa dopo sulla precedente, non arrivano; un'istanza inserita con la precedente già scritta non riceve il clone (il trigger è solo su UPDATE). La ponte non si pulisce al cambio di civico o di unità, e col blocco ATTIVO quel civico non si spegne più. Un'unità lasciata da un'istanza resta orfana |
| S48 | Gli indirizzi obbligatori | **Un requisito nuovo blocca chi esiste.** Una riga di matrice che diventa obbligatoria non rigiudica nessuno, ma i due trigger dei titolari scattano a ogni UPDATE (niente `OF` né `WHEN`): la prossima scrittura del soggetto o del ruolo, su qualunque colonna, è rifiutata. Il ripiego del livello soggetto non si confronta con la natura, e il rifiuto può proporre un ripiego che il guard del tipo non lascia scrivere. I due trigger sugli indirizzi chiamano il guard senza `tx_id`. `fn_indirizzi_con_obbligatori` ignora il ripiego: con il ripiego nell'elenco nasce comunque la copia del tipo. «Obbligatorio per la natura» è calcolato in quattro sedi (i due picker, `fn_indirizzi_obbligatori_mancanti_soggetto`, `fn_crea_indirizzi_soggetto`); sul ruolo in una sola |
| S49 | Il tipo d'indirizzo | Il cambio del tipo di ruolo (S30) non rigiudica gli indirizzi che il ruolo ha. `fn_indirizzo_elemento` non verifica il tipo per id (provato con una chiamata in sola lettura: l'id 999999 torna senza errore; con id e codice vale l'id e il codice non si confronta): il rifiuto arriva dalla FK, non da `E_TIPO_INDIRIZZO_NON_TROVATO`. `fn_tipo_indirizzo_ammesso_per_ruolo` prende il tipo di ruolo `bigint`, `fn_check_tipo_indirizzo_ruolo_su_contesto` `integer` |
| S50 | La normalizzazione | Con una via non risolta, un INSERT diretto o la modifica di un civico falliscono sul NOT NULL di `via_norm` senza codice (solo il «trova o crea» dà `E_INDIRIZZO_VIA_NON_RISOLTA`). Un elemento senza forma, anche un libero col testo vuoto, finisce sui NOT NULL dello stradario e non arriva al guard della forma libera. ~~La porta `zeroerp.maintenance_indirizzi_dettaglio` è un parametro di sessione che chiunque scriva accende.~~ ⚠️ Questo pezzo esce da T7 (Tid, 2026-11-23, D-D): lo chiude il giro 1 di [brief-db-porte-aperte-dalla-sola-guc](../work-done/2026/brief-db-porte-aperte-dalla-sola-guc.md), con la porta della toponomastica. `geoloc` è una copia presa alla scrittura e non segue `civic_geoloc` |
| S51 | I permessi | Come S21 e 13.2: `zeroerp_app` ha il DML sulle cinque viste degli indirizzi, che non sono aggiornabili; non sono `security_invoker` (oggi innocuo: le tabelle sotto non hanno RLS) → Chiusa il 2026-11-23: postura di tutto il database, decisa da Tid, lavoro di `brief-db-porte-aperte-dalla-sola-guc` §5 (§19.3) |

pgTAP mancanti: nessun test proprio per `trgfn_soggetti_guard_soggetto_contatti`, né per il passaggio del segno fra
due contatti dello stesso contesto; l'intestazione di `test-contatti-soggetto-cliente.sql` parla di un «tipo_contatto
NULL» che il NOT NULL non ammette. Il pgTAP del catasto è in 14.2.

### 14.4 Le verifiche

* Il controllo meccanico rilanciato dalla sessione che coordina sulle 65 pagine d'oggetto dell'area: tutte nella
  cornice, data 22 novembre 2026, nessun blocco di codice, nessun marcatore fuori dalle Note di migrazione, nessun
  link a `manual/` né morto, nessun nome che il catalogo non conosce. I cinque blocchi non hanno `##` né il tag
  include.
* Le tre guide: link tutti vivi, nessun link a `manual/`, a brief o col prefisso `/it`.
* **La doc auto-generata è rigenerata da Tid il 2026-11-22** (passo 4): le 28 schede nuove includono le pagine,
  `index.ci.md` non nomina più `manual/catasto-architettura`, e nell'indice restano 36 marcatori, delle aree D ed E.
* `indirizzi_dettaglio.md` è di 154 righe. La build della doc non è lanciata.

## 15. Giro 0d — l'area D, 2026-11-22 (scritto, committato)

Stesso metodo: quattro agenti per gruppi (le banche e i conti, con la loro guida; l'emittente fiscale; fornitori e
vettori, che hanno scritto il blocco dei guard di ruolo; gestori, reseller e PSP).

### 15.1 Che cosa è scritto

* **Le 45 pagine esistenti dell'area D**, tutte nella cornice; riscritte dal corpo quelle che §4.4 dava da riscrivere,
  più `fornitori`, `vettori`, i due `gen_codice`, `vw_fornitori_dettaglio`, `emittenti_fiscali` ed
  `emittenti_fiscali_utilities`.
* **Una pagina nuova**, `trgfn_emittenti_fiscali_guard_codice_forma`: ogni oggetto dell'area D ha la sua pagina.
* **Q4 applicata**: la pagina di `trgfn_emittenti_fiscali_guard_attivo` è tolta, e «dove vive oggi la regola» (i
  trigger `prevent_deactivate` generati dalle FK) sta nella pagina `emittenti_fiscali`.
* **Il blocco comune `_guard-di-ruolo.md`**, incluso negli **otto** guard di ruolo: i sette dell'area D e quello del
  cliente (`trgfn_clienti_guard_ruolo_cliente`, area C, a cui la sessione che coordina ha aggiunto l'include).
* **`guide/gestione-conti-bancari.md`**, riscritta sul modello di `gestione-dei-contatti`: i cinque punti di §6, più
  le filiali, i canali d'incasso e «Che cosa il database non tiene».

### 15.2 Che cosa ha corretto o aggiunto al censimento

* **I guard di ruolo sono otto, non sette** (c'è anche il cliente, `CL`). I corpi sono identici salvo il codice del
  ruolo; tre commenti nel corpo dicono ancora «nuovo o esistente». Il codice del lock su fornitori e vettori è
  `E_CODICE_NON_MODIFICABILE`.
* **S12, S15, S18 reggono.** **S13 si corregge**: `psp.attivo` qualcosa ferma, perché
  `pagamenti.trgfn_enti_incasso_guard_psp` vuole un PSP attivo perché un ente d'incasso PSP nasca o si modifichi; il
  difetto è solo il verso opposto (lo spegnimento o la cancellazione di un PSP con enti attivi).
* **L'esclusione del legame del ruolo** (`ex_src_…`) vieta lo stesso conto d'incasso su due **ruoli**, anche dello
  stesso soggetto, non su due soggetti come diceva §4.4. Le due esclusioni (soggetto e ruolo) non si incrociano, ed
  è voluto (COMMENT di `ex_scb_…`).
* La sigla dell'emittente entra anche nel codice delle distinte d'incasso (`DIS-<sigla>-…`), non solo delle commesse.
  Il `varchar(10)` del corpo di `trgfn_emittenti_fiscali_guard_codice_forma` e del suo pgTAP è M27 (§8.1).
* `vendite.fn_build_fattura_key` prende il reseller del BA con `ORDER BY rb.id LIMIT 1`, senza guardare il periodo:
  un legame chiuso vale come uno aperto (va con S12).
* Le quattro tabelle dei conti, `resellers` e `psp` sono in `config.storico_set_storicizza`: storico continuo. Nessuna
  tabella dell'area ha RLS. `config.utilities` non ha `attivo`.
* `db/pgtap/anagrafiche/create-soggetto-gestori.sql`, l'unico che prova il secondo gestore, è nelle baseline dei
  rossi: il suo test 4 si aspetta un P0001 generico senza codice.
* **Ricaduta BE**: `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md` (riga 90) nomina
  `trgfn_emittenti_fiscali_guard_attivo`, che non esiste: da correggere dal team BE (testo, non link).
* **§8**: M5, M6, M12 confermati; M14-bis, M26 in §8.1.

### 15.3 Segnalazioni di codice nuove

Lette sui corpi dagli agenti del giro, non provate con un caso.

| # | Dove | Che cosa |
| --- | --- | --- |
| S52 | Gli otto guard di ruolo | Il cambio di `soggetti_ruoli.tipo_ruolo_id` (S30) non fa scattare i guard: un ruolo `FO` portato a `VT` lascia la riga di `fornitori` su un ruolo vettore. Vale per tutte le specializzazioni. Nessun pgTAP prova il rifiuto `E_SOGGETTI_RUOLI` |
| S53 | Lo spegnimento dell'emittente | Fatture, commesse, registri, listini, lotti, distinte, sistemazioni e `dbops.coda_lavori` puntano a `soggetti_ruoli` e non fermano lo spegnimento: un emittente con fatture si spegne, uno con un ordine no. Un primo emittente nato spento è respinto al COMMIT con `E_ATTIVO_PADRE_NON_ATTIVO`. `emittenti_fiscali.valuta_id` è senza FK (con S29). → Tema proprio T12, con la regola di Tid (§17.1); la FK della valuta va con S29 in T4 |
| S54 | Le letture dell'emittente | `fn_get_emittente_fiscale_id` e `_pk` danno un'azienda a un id di BA che non esiste; `fn_parametri_importo_utility` non rifiuta un ruolo che non è un emittente. Il maiuscolo della sigla si fa due volte (`a05` e `a15`) |
| S55 | I conti | L'IBAN si modifica sotto i legami. `uso` del legame del ruolo non è bloccato: un canale d'incasso resta appeso a un legame che non è più `INCASSO`. Il soggetto del ruolo non deve essere attivo (il gemello sul soggetto lo pretende). Un predefinito a scadenza non è programmabile: l'indice del predefinito ignora la validità. Il normalize toglie solo gli spazi (un trattino resta e il CHECK rifiuta). Il BIC non si normalizza; filiale e IBAN non si confrontano; la stessa coppia ABI/CAB è ammessa su due banche. `iban_snapshot` del mandato SEPA non si confronta col conto |
| S56 | Fornitori e vettori | `fornitori.soggetto_ruolo_id` non è bloccato (un fornitore si sposta su un altro soggetto). `vendite.ddt.vettore_soggetto_ruolo_id` ha la sola FK su `soggetti_ruoli`: nessuno chiede che sia `VT`, che abbia una riga in `vettori`, che sia attivo. «Fornitore attivo» sta in due corpi (`fn_check_fornitore_attivo`, `fn_guard_fornitore_attivo`), che nessun oggetto del DB chiama; `E_FORNITORE_BLOCCATO` riempie il segnaposto dell'id con una frase |
| S57 | Gestori e reseller | Il gestore unico è una lettura, non un vincolo: due inserimenti concorrenti passano. La P.IVA del gestore si giudica solo quando si scrive il gestore. Nessun oggetto legge `gestori_utilities`. `resellers_billing_account` non ha guard di ruolo; il guard attivo dei reseller conta anche i legami chiusi, quindi un reseller che ha avuto clienti non si spegne senza cancellarne la storia |
| S58 | I permessi | Come S21: `zeroerp_app` ha il DML su `vw_fornitori_dettaglio` e `vw_conti_bancari_per_ruolo`, viste non aggiornabili; la prima non è `security_invoker` → Chiusa il 2026-11-23: come S51 (§19.3) |

pgTAP mancanti: nessun test prova `E_CONTO_BANCARIO` su un conto spento, la normalizzazione dei conti, il guard SEPA,
il rifiuto di un ruolo non `BANK_B` o non `EF`, `E_EMITTENTE_DEFAULT_SINGLETON` al COMMIT, né gli oggetti di gestori,
reseller e PSP salvo il gestore unico (rosso).

### 15.4 Le verifiche

* Il controllo meccanico rilanciato dalla sessione che coordina sulle 46 pagine dell'area e su quella del cliente:
  tutte nella cornice, data 22 novembre 2026, nessun blocco di codice, nessun marcatore fuori dalle Note di migrazione,
  nessun link a `manual/` né morto. I nomi che il catalogo non conosce stanno nelle Note di migrazione
  (`trgfn_emittenti_fiscali_guard_attivo`, `uq_gestori_singleton`) o sono una sequenza (`vettori_codice_seq`). Il
  blocco non ha `##` né il tag include. La guida: link vivi, nessun link a `manual/` o a brief.
* ~~La doc auto-generata è da rigenerare~~ ✅ rigenerata da Tid il 2026-11-22, prima del giro 0e.
* `emittenti_fiscali.md` è di 176 righe (21 trigger di spegnimento da spiegare). La build della doc non è lanciata.
* **Ritirato anche il pgTAP del catasto** (14.2), nello stesso albero: ✅ committato con questo giro.

## 16. Giro 0e — l'area E, 2026-11-22 (scritto, committato)

Stesso metodo: quattro agenti per gruppi (la sincronizzazione dell'accesso e la veste; la risorsa umana, l'ultimo
SUPER_ADMIN, il reparto e le viste degli accessi; i verbi; le due guide). Le pagine sono lette dai corpi del catalogo di
dbdev. Con questo giro il giro 0 è finito: tutte e cinque le aree sono scritte.

### 16.1 Che cosa è scritto

* **Le 23 pagine dell'area E**, tutte nella cornice; riscritte dal corpo quelle che §4.5 dava da riscrivere
  (`risorse_umane`, `trgfn_identita_digitali_sync_auth_user_active`, `fn_sync_auth_user_expired`,
  `fn_crea_risorsa_umana_v2`), più `identita_digitali` (ritocco largo, M4) e le pagine dei verbi.
* **Due blocchi comuni** (Q2, le due famiglie già documentate di §5): `_sincronizzazione-accesso.md` (la regola «la
  credenziale è accesa se almeno una veste è utilizzabile», le tre strade che la tengono allineata, il job orario, ciò
  che nessun trigger copre), incluso nelle quattro pagine della famiglia; `_ultimo-super-admin.md` (le quattro sedi del
  guard, in `anagrafiche` e in `config`, e le check di `script`), incluso nei due guard di `anagrafiche`.
* **S7 chiusa sulla documentazione**: pagine e guide dicono «ogni ora al minuto 10»; il nome del job resta.
* **`guide/risorse-umane-e-accessi.md`** rivista per intero: `DISABILITATO` non è più una veste viva (il valore resta
  nel tipo, la tabella lo rifiuta con `E_RUOLO_APPLICATIVO_RITIRATO` e il CHECK `chk_identita_digitali_ruolo_non_ritirato`);
  l'assunzione è una tabella «caso → verbo»; le colonne vere dei trigger di sync; il nome del trigger del reparto;
  nuove le sezioni «persona o macchina», lo stato della veste, le liste degli accessi; tolto il modello del ponte.
* **`guide/architettura-multi-face-auth.md`**, solo §3.1 (la veste nasce spenta quando passa dall'invito: l'operatore
  sempre, il portale può nascere acceso, l'utente tecnico nasce acceso), §3.3 (la veste `OPERATORE` tecnica), §6.4 (un
  rimando che puntava a una guida che non ne parla), §9 (il trigger su `risorse_umane` fra chi chiama la sync).

### 16.2 Che cosa ha corretto o aggiunto al censimento

* **S5 si corregge.** Il terzo caso (lo spegnimento del soggetto) oggi non si raggiunge: il blocco dello spegnimento
  dai figli su `soggetti` conta ogni riga di `soggetti_ruoli`, che non ha `attivo`, e una veste ha sempre un ruolo. Il
  primo caso (il cambio di `auth_user_id`) il batch lo riallinea solo se alla credenziale di prima resta un'altra veste:
  vedi S59. Si aggiungono il cambio di `soggetto_ruolo_id` e di `tecnica` della veste, e la nascita del rapporto dopo
  la veste (S60).
* **Le colonne dei trigger di sync**: quello della veste scatta su `attivo`, `valido_dal`, `valido_al`,
  `ruolo_applicativo`, `auth_user_id`, senza `WHEN` (anche a valore uguale); quello del rapporto su `attivo`,
  `valido_dal`, `valido_al`, solo se cambiano. «Cinque colonne» di §6 vale per il primo.
* **`trgfn_risorse_umane_guard_ruolo` non è un guard di ruolo come gli altri otto**: rifiuta anche un `soggetto_id`
  diverso da quello del ruolo (`E_RISORSA_UMANA_SOGGETTO_MISMATCH`), quindi non include `_guard-di-ruolo.md`.
* **`trgfn_identita_digitali_guard_natura_credenziale` non reggeva** sulla forma: era fuori cornice.
* **Il profilo SUPER_ADMIN non ha un id scritto**: lo risolve `config.fn_profilo_super_admin_id`; il legame lo
  scrive `fn_crea_risorsa_umana_v2`, poi lo mettono e lo tolgono `config.fn_lega_profilo_identita` e `_slega_`.
* **`risorse_umane` ha più trigger di quelli censiti**: quattro blocchi di spegnimento dai figli (commesse, pratiche,
  flussi, competenze sui flussi), tre controlli differiti sui padri accesi (soggetto, qualifica, reparto), lo storico.
* **I chiamanti dei verbi dentro il DB**: `fn_crea_risorsa_umana_v2` solo da `fn_crea_operatore_v2`; questa dal
  provisioning e dalla fixture `dbops.fn_pgtap_crea_operatore_umano`; `fn_crea_veste_portale` solo dal provisioning;
  `fn_provisiona_dati_di_sviluppo` da nessuno. Nessun pgTAP chiama `fn_accendi_veste` direttamente.
* Nella guida: la tabella dei guard citava un blocco di spegnimento per i binding di profilo, che non esiste (c'è solo
  per quelli di scope), e chiamava «trigger» `script.fn_check_user_emittente_scope`, che è una funzione booleana.
* **§8**: M4, M11, M18 confermati; M28 … M32 (compreso il `jobdesc` del job) e gli oggetti senza COMMENT in §8.1.

### 16.3 Segnalazioni di codice nuove

Lette sui corpi dagli agenti del giro, non provate.

| # | Dove | Che cosa |
| --- | --- | --- |
| S59 | La credenziale senza vesti | Nessun trigger segue la cancellazione di una veste (`zeroerp_app` ha il DELETE su `identita_digitali`) né lo spostamento della sua `auth_user_id`; se era l'ultima veste della credenziale, la credenziale resta accesa per sempre, perché `fn_sync_auth_user_expired` guarda solo le credenziali che hanno vesti. Lo stesso per una credenziale creata da `fn_crea_auth_user` (nasce accesa) e mai vestita. Si vede solo nel presidio `vw_credenziali_da_sanare` (`NESSUNA_VESTE`). In compenso `fn_sync_auth_user_is_active`, chiamata su una credenziale senza vesti, la spegne |
| S60 | La sync, i casi lasciati al batch | Il cambio di `soggetto_ruolo_id` o di `tecnica` della veste non fa scattare la sync; il trigger del rapporto non scatta sull'INSERT, quindi un rapporto nato dopo la veste la rende utilizzabile senza sync. Li riallinea il job entro l'ora |
| S61 | L'ultimo SUPER_ADMIN | Il guard della veste guarda solo `attivo` e le date: spostare la veste dell'ultimo amministratore su un'altra credenziale (anche bloccata), su un ruolo col rapporto chiuso, o farla diventare non OPERATORE, non passa da nessun guard. Un profilo SUPER_ADMIN si porta a un altro `tipo` senza guard. Con la porta di manutenzione aperta si cancella il rapporto dell'ultimo amministratore: il guard del rapporto scatta solo sull'UPDATE |
| S62 | `trgfn_risorse_umane_guard_identita_attiva` | Cerca la veste su `NEW.soggetto_ruolo_id`: uno spegnimento che nella stessa modifica sposta il ruolo passa, con la veste accesa sul ruolo di prima |
| S63 | La veste tecnica | `trgfn_identita_digitali_guard_coerenza` legge `tecnica` solo nel ramo OPERATORE: una veste di portale o di shop con `tecnica = true` passa. Nessun controllo impedisce il SUPER_ADMIN su un'identità tecnica, contro il COMMENT della colonna; `script.fn_is_super_admin_account` non esclude `tecnica` |
| S64 | `script.fn_stato_veste` | `ATTIVO` vuol dire «accesa», non «utilizzabile»: una veste accesa e scaduta, o col rapporto chiuso, è `ATTIVO` in `vw_accessi_altri`. Il COMMENT lo dichiara come scelta: da dire se resta. → Si decide nel brief degli accessi (T9, §17.1) |
| S65 | `fn_crea_risorsa_umana_v2` | Oltre a S6: con `p_valido_dal` passato nullo l'INSERT del rapporto fallisce sul NOT NULL (23502, senza codice del catalogo), e il ripiego sul giorno operativo scritto per la veste non si raggiunge; chiamata da sola, non controlla che la credenziale abbia già una veste OPERATORE spenta (gli indici unici valgono per le vesti accese) |
| S66 | `fn_provisiona_dati_di_sviluppo` | Al rilancio riaccende le vesti ma non rimette il SUPER_ADMIN di `dev.smoke`, né le date, il rapporto o il soggetto: un utente di prova scaduto resta senza accesso |
| S67 | La veste dello shop | Il COMMENT di `fn_crea_veste_portale` la fa nascere accesa; `architettura-multi-face-auth` §8.2 la disegna spenta, accesa dalla verifica dell'email. Lo shop self-service non c'è ancora: da decidere quale dei due vale. → Si decide nel brief degli accessi (T9, §17.1) |
| S68 | I permessi delle viste | Come S21 e S58: `zeroerp_app` ha il DML anche su `vw_accessi_altri` e `vw_accessi_sistema`; `vw_risorse_umane_dettaglio` non è `security_invoker` (sotto non c'è RLS) → Chiusa il 2026-11-23: come S51 (§19.3) |

pgTAP mancanti: nessun test prova la cancellazione o lo spostamento dell'ultima veste rispetto a `is_active`, il batch
che lascia fuori le credenziali senza vesti e la sua seconda chiamata a vuoto, i casi di S61, i due rifiuti di
`trgfn_risorse_umane_guard_ruolo`, `fn_accendi_veste` direttamente, gli indirizzi e le date di `fn_crea_operatore_v2`,
`vw_risorse_umane_dettaglio`. Quattro test della famiglia sono rossi in baseline: `test-sync-auth-user-is-active-multi-role`
(in tutte e tre; il suo caso 3 si aspetta «nessuna modifica» su una credenziale senza vesti, vero solo se è già spenta),
`test-fn-sync-auth-user-is-active-or`, `test-identita-digitali-unique-multi-veste`, `test-identita-digitali-guard-coerenza`
(scratch e CI).

**Al team BE/FE, da verificare** (R-BE6; l'agente dei verbi ha letto `backend/`, fuori dal perimetro di una sessione DB:
le due righe sono domande, non fatti): `PortaleRepository.create_auth_user_portale` scrive `django.auth_user` senza
passare da `fn_crea_auth_user`, e salta il controllo dell'email in minuscolo? `PortaleRepository.disattiva_identita`
spegne la veste con un UPDATE scritto a mano invece che da un verbo? Va con S59: una veste spenta o cancellata dal BE
decide se la credenziale resta accesa.

### 16.4 Le verifiche

* Il controllo meccanico rilanciato dalla sessione che coordina sulle 23 pagine: tutte nella cornice, data 22 novembre
  2026, firma in fondo, nessun blocco di codice, nessun marcatore fuori dalle Note di migrazione, nessun link a
  `manual/` né morto. I nomi che il catalogo non conosce (`fn_crea_admin`, `fn_crea_operatore`,
  `fn_crea_risorsa_umana`, `risorse_umane_auth_user`) stanno nelle Note di migrazione. I due blocchi non hanno `##`.
* Le due guide: link vivi, nessun link a brief; i blocchi `json`, `bash`, `ini` stanno nell'«Area tecnica — esempi».
  Non snellite le sezioni di sistema (GUC, pgbouncer, secondo fattore), che sono del backend.
* **La doc auto-generata è rigenerata** (Tid, 2026-11-22): le schede prendono le pagine nuove, l'indice le descrizioni.
  La build della doc non è lanciata.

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
| **T3** Il cliente e il PDP | S1, S14, S16 (prima metà), S17, S34, S35, S36, S37 (`vw_pdp`); il ritiro di `vw_pdp` (R-BE1) | S1: il subentro lascia un giorno senza cliente sul PDP | **S1 in [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md)** (Q1). Il resto qui. La catena delle istanze resta in [brief-db-catena-istanze-pdp](brief-db-catena-istanze-pdp.md) |
| **T4** L'azienda del billing account | S2 ✔︎, S24, S25, S26, S27, S28, S29, S31 ✔︎, S32, S33 | S2: due definizioni di «storia» fanno scegliere i BA sbagliati da controllare | Qui. S27 monta su `vendite.fatture` il guard che ordini, DDT, commesse e resi hanno già: poggia su un pezzo comune già fatto, quindi il fermo allentato del 2026-10-25 lo ammette |
| **T5** Il soggetto: natura, identificativo, ruoli | S4, S20, S30, S38 ✔︎, S41, S42, S43, S52 | S38: passando dalla natura vuota si aggirano i due divieti definitivi del cambio di natura | Qui. Bloccare `soggetti_ruoli.tipo_ruolo_id` (S30) chiude anche S52 e metà di S49 |
| **T6** Lo spegnimento del soggetto e il contatto obbligatorio | S39, S45 | Un soggetto non si spegne: delle nove figlie che bloccano, sette non hanno `attivo` | **Brief nuovo**: è una decisione di modello («che cosa vuol dire spegnere un soggetto»), non una correzione |
| **T7** Indirizzi e contatti | S3 ✔︎, S8, S10, S11, S16 (seconda metà), S19, S46, S47, S48, S49, S50 | S3: un indirizzo libero esce una volta per ogni via del comune. S48: un requisito nuovo blocca la prossima scrittura di chi esiste già | Qui. ⚠️ 2026-11-23: la porta di S50 (`zeroerp.maintenance_indirizzi_dettaglio`) è la **porta 14** di `brief-db-porte-aperte-dalla-sola-guc`: ~~la regola si decide lì (D-C), e D-D propone di applicarla qui, in T7~~ ⚠️ decise da Tid il 2026-11-23: D-C **b**, D-D **a**, la porta la chiude il giro 1 di quel brief, non T7. T7 non tocca `trgfn_indirizzi_dettaglio_protect_update` |
| **T8** Ruoli d'impresa, conti, emittente | S12 ✔︎, S13, S15 (parte), S18, S53, S54, S55, S56, S57; il ritiro di `fn_check_fornitore_attivo` e `fn_guard_fornitore_attivo` (R-BE3); «un predefinito non si blocca» al DB (R-BE4) | S12: `resellers.codice` è NOT NULL e nessuno lo genera. S53: un emittente con fatture si spegne | Qui, salvo S53, che tocca tutte le tabelle di documento che puntano a `soggetti_ruoli`: ~~da decidere se è un tema proprio~~ → lo è, T12 (§17.1) |
| **T9** Gli accessi | S5, S6, S22 (⚠️ tutta, §17.1), S59-S67, R-BE6 | S59: una credenziale rimasta senza vesti resta accesa per sempre. S61: l'ultimo SUPER_ADMIN si sposta senza passare da un guard | **Brief DB nuovo sugli accessi**, che porti anche **R-4** di [piano-be-fe-accessi-credenziale-e-vesti](../work-done/2026/piano-be-fe-accessi-credenziale-e-vesti.md) (la veste revocata), che aspetta un brief DB mai scritto. S67 (lo shop nasce acceso o spento) è la stessa materia di R-4 |
| **T10** I titoli IVA | S44 | Nessuna funzione scrive i movimenti `NOTA_CREDITO`, e niente impedisce di restituire più di quanto la fattura aveva consumato | Qui, oppure col cantiere che porterà le note di credito: ~~da decidere~~ → qui (§17.1) |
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
* **T10, i titoli IVA: qui**, come giro di questa revisione e non col cantiere delle note di credito.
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

Decisione: Q7 riaperta, strada (b), estesa a `config.stradario` (Tid, 2026-11-22, §10). Via allo sviluppo: Tid,
2026-11-23. **Guide verificate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.indirizzi
anagrafiche.indirizzi_dettaglio config.stradario config.storico_set_storicizza script.trgfn_storico_generic`):

| Guida o nota | Esito |
| --- | --- |
| `gestione-degli-indirizzi` | Guida indietro dopo il giro: riscritta §Storicizzazione (una regola sola per le quattro tabelle) e il passo 3 dell'import massivo |
| `riclassificazione-vie` | Prima del giro il codice la smentiva («Storico garantito», punto 4): ora è vera, ed è precisata insieme al punto della rinormalizzazione |
| `storicizzazione-tabelle` | Coerente: consigliava già di registrare le tabelle anagrafiche |
| `catasto-delle-istanze`, `generazione-cliente`, `gestione-delle-istanze-utility`, `audit-e-tracciabilita`, `automazione-db` | Coerenti: non dicono niente dello storico di queste tre tabelle, o lo dicono del trigger in generale |
| `storico/_tabelle-storico`, `anagrafiche/_indirizzo-libero-o-dettaglio`, `_indirizzi-obbligatori`, `_tipo-indirizzo-ammesso` | Coerenti |

### 18.1 Che cosa è scritto

| ChangeSet | Che cosa |
| --- | --- |
| `00_schema/anagrafiche/20261123-38` | `indirizzi` e `indirizzi_dettaglio`: `storicizza` DEFAULT `true`, righe esistenti accese con i trigger della tabella sospesi (tranne audit e `tx_id`, cercati per funzione), COMMENT della colonna (chiude M23) |
| `00_schema/config/20261123-39` | `config.stradario`: DEFAULT `true` e COMMENT. Le righe no: vedi -40 |
| `00_schema/storico/20261123-42` | `storico.indirizzi`: `change_type` DEFAULT `'A'` e `indirizzi_id` `bigint`, come le altre ombre (18.2) |
| `80_data/changelog/20261123-40` | Le vie che esistono si accendono, con lo storico sospeso, **dopo** il mirror dello stradario |
| `80_data/changelog/20261123-41` | Le tre tabelle in `config.storico_set_storicizza`, con `insert_manuale = true` (una decisione, che la sync settimanale non pota) |
| `80_data/changelog/20250814-03` e `80_data/sql/config/stradario.csv` | La colonna `storicizza` esce dal CSV e dal mirror: il valore giusto è il default della tabella (`linee-guida-sql.md` §11.2). Le 4.278 righe hanno ora 11 campi |

**Perché le vie si accendono in `80_data` e non in `00_schema`.** Il mirror `20250814-03` è `runOnChange`, e
toglierne una colonna lo fa ripassare al migrate successivo su dbdev, al suo numero, cioè prima di ogni file di
`80_data` datato oggi. Il ripasso è un `UPDATE` su ogni via, e `script.trgfn_storico_generic` non salta le modifiche
a vuoto: con le righe già accese avrebbe scritto due versioni per ogni via. Così il mirror ripassa su righe ancora
spente, e -40 le accende dopo, con lo storico sospeso. Da zero il mirror inserisce le vie col default, e -40 non
trova niente.

**pgTAP nuovo:** `db/pgtap/anagrafiche/test-storico-indirizzi-continuo-v1.sql`, 16 asserzioni: il default sulle tre
tabelle, il registro, e per via, civico e indirizzo di ruolo fabbricati dal test la riga che nasce accesa, due
modifiche che lasciano partenza e due versioni, il flag che resta acceso, la cancellazione che lascia la sua (via e
civico), una scrittura che spegne il flag e non lascia traccia. La cancellazione dell'indirizzo di ruolo non si prova:
se il tipo è obbligatorio per il ruolo il guard la rifiuta, e la fixture non sceglie il tipo.

**pgTAP corretto:** `db/pgtap/config/test-stradario-riclassificazione-unico.sql`, test 13. Chiedeva lo snapshot «a
`now()`» dentro la transazione: tutte le versioni nascono a quell'istante, e la via vecchia tornava solo perché il
cambio di nome, sotto lo storico a richiesta, non lasciava traccia. Ora chiede l'istante prima della transazione.

**Pagine e guide:** `manual/indirizzi.md`, `manual/indirizzi_dettaglio.md` (la sezione «Lo storico è continuo» al
posto di «a richiesta», tolti i punti di «Che cosa oggi non copre», il test nuovo), `config/manual/stradario.md`
(solo il punto dello storico: la pagina è fuori da questa revisione e resta nel formato vecchio), le due guide sopra.

### 18.2 Che cosa ha trovato la prova

* ⭐ **`storico.indirizzi` non accettava nessuna versione.** È un'ombra della prima generazione: `change_type` è
  `NOT NULL` senza default, e il trigger generico non lo scrive. Ogni modifica o cancellazione di un indirizzo di
  ruolo col flag acceso falliva con `E_SNAPSHOT_INIT_INSERT_ERROR` (23502), e con lei la scrittura. Nessuno lo vedeva
  perché nessuna scrittura accendeva il flag: l'ombra è vuota su dbdev e sullo scratch. Con lo storico continuo
  **ogni** modifica di un indirizzo di ruolo dall'app si sarebbe fermata lì. L'ha trovato il pgTAP del giro prima
  dell'apply; il censimento sul catalogo dice che è l'unica ombra con una colonna obbligatoria che il trigger non
  scrive. Corretto da -42, che quindi va applicato **insieme** a -38.
* `storico.indirizzi_dettaglio` è vuota e `storico.stradario` ha poche righe (dbdev, 2026-11-23): fatto datato, che
  conferma S9 e R-BE5.
* **Conseguenza dichiarata, voluta dalla guida delle vie:** `maintenance.proc_bump_indirizzi_dettaglio` riscrive ogni
  civico di una via con un aggiornamento neutro, e ora ognuno lascia una versione anche quando il testo non cambia.
  Gira a mano, su una via sola; nessun job la chiama.
* **Fatto per il team BE/FE, non una richiesta:** la PUT dell'indirizzo del ruolo (`soggetti_service.replace_indirizzo_ruolo`,
  R-BE5 riga 3) è una DELETE più una INSERT. Ora la DELETE lascia la sua versione, ma la riga nuova ha un altro id:
  la storia di «quell'indirizzo» si spezza su due id. Se si vuole una storia sola, la PUT diventa un UPDATE: lo decide
  il team BE/FE.

### 18.3 La prova

`scripts/prova_changeset.py` sui cinque changeSet, sullo scratch, in `ROLLBACK`, con 30 pgTAP che scrivono le tre
tabelle (censiti per `UPDATE`/`DELETE` diretti, madri, verbi di copia, «trova o crea», bump e fusione):

* il test nuovo: senza i changeSet 1 ok e 15 rossi (la regola che manca), con i changeSet 16 ok;
* 28 test invariati, verdi nelle due corse;
* `test-stradario-riclassificazione-unico`: 13 ok senza, 12 ok e 1 rosso con i changeSet prima della correzione del
  test 13, 13 ok dopo;
* `config/test-toponomastica-stradario-generale.sql` **non provato**: comincia con una pulizia fuori transazione
  (voluta, spiegata in testa al file), e lo script non lancia un file che non comincia con `BEGIN;`. Non scrive
  `config.stradario`.

I presidi statici (`guardrail_comment_al_presente`, `_ddl_su_trigger_automazione`, `_forme_changeset`,
`_grant_ruolo_batch`, `_pgtap_preambolo`, `_precondition_seed`, `_run_on_change`, `_sql_letterali`,
`_timestamp_senza_fuso`) sono verdi.

### 18.4 Che cosa resta

* ✅ **Apply e pgTAP: Tid, 2026-11-23**, applicato con i test verdi. Prima dell'apply i due blocchi `DO` di -38 e
  -40 sono stati portati a `%TYPE` (gli array dei trigger sospesi ancorati a `pg_catalog.pg_trigger.tgname` e
  `tgenabled`, `linee-guida-sql.md` §5g; `regclass` resta esplicito col motivo) e riprovati sullo scratch.
* ✅ Doc auto-generata rigenerata da Tid e **commit** `a35a6636dc` (2026-11-23), insieme al passo A. Il giro 1 è
  chiuso.
* Le pagine delle tre ombre (`storico/manual/indirizzi.md`, `indirizzi_dettaglio.md`, `stradario.md`) sono nel
  formato vecchio e dicono cose non vere sullo storico (per esempio «il trigger logga l'eccezione senza bloccare»: la
  solleva). Sono dello schema `storico`, fuori da questa revisione: debito per la revisione di quello schema.

## 19. Giro 2 — T2, i permessi delle viste e delle funzioni (2026-11-23, analisi letta sul catalogo)

Via: Tid, 2026-11-23. Il giro parte dalle segnalazioni S21 (il DML), S37, S40, S51, S58, S68. Le letture sono sul
catalogo di dbdev il 2026-11-23, e sono letture di **struttura** (ACL, `reloptions`, `prosecdef`, aggiornabilità):
nessun conteggio di righe decide qualcosa. **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sulle due
funzioni e sulle otto viste del giro):

| Guida o nota | Esito |
| --- | --- |
| `anagrafiche/_titolo-iva-per-natura` §«Perché due lettori girano sopra la RLS», `anagrafiche/_cambio-di-natura` §«Chi vede che cosa» | Coerenti: descrivono già le due DEFINER di S40 come scelta, con ciò che possono rispondere |
| `risorse-umane-e-accessi`, `gestione-commesse`, `gestione-conti-bancari`, `gestione-degli-indirizzi` | Coerenti: nominano le viste per ciò che espongono, non per i privilegi |

Orfani: `vw_fornitori_dettaglio`, `vw_istanze_utilities_dettaglio`, `vw_soggetti_ruoli_dettaglio`. Sono proiezioni per
le liste, non concetti del dominio: nessuna guida da scrivere.

### 19.1 Che cosa dice il catalogo

* **Le DEFINER di S40 sono il pattern del progetto, non un difetto.** `fn_soggetto_primo_documento` e
  `fn_titoli_iva_non_ammessi_conta` leggono sopra la RLS perché il cambio di natura deve vedere i documenti e i titoli
  di tutte le aziende. È l'invariante di `linee-guida-sql.md` §10.5 («un guard che legge tabelle sotto policy non può
  essere INVOKER»), e le due funzioni rispettano la sua condizione: rispondono solo un codice di tipo o un numero, mai
  una riga. L'`EXECUTE` all'app serve, perché le chiama `fn_check_cambio_natura_soggetto`, che è INVOKER. L'`EXECUTE`
  a `PUBLIC` non allarga niente: sullo schema `anagrafiche` hanno `USAGE` solo `zeroerp_owner` e `zeroerp_app`
  (`nspacl`). Lo stesso vale per le altre 17 DEFINER dello schema con `=X`.
* **`security_invoker` assente non è un difetto.** La regola vuole il flag sulle viste che arrivano a dati sotto RLS, e
  la presidia **a criterio** `rls/test-rls-viste-security-invoker`, transitivo e attraverso le funzioni: una vista
  senza flag oggi lecita diventa rossa lì il giorno in cui una sua tabella va sotto policy. Le viste di S37, S40, S51,
  S58 e S68 senza flag non arrivano a tabelle con RLS.
* **Il DML dell'app sulle viste non è di `anagrafiche`: è di tutto il database.** Il loop dei grant
  (`90_end/ci_apply/20260205-41`) e la fase `post` del provisioning danno `SELECT, INSERT, UPDATE, DELETE` «on all
  tables», e le viste ci rientrano: l'app ha il DML su ogni vista di ogni schema, tranne `maintenance`. Nelle 19 viste
  di `anagrafiche` è inerte: nessuna è aggiornabile (`pg_relation_is_updatable` = 0), e non ci sono trigger
  `INSTEAD OF` né regole.
* ⚠️ **Il buco che il DML lascia aperto è un altro, e non è di questo schema.** Una vista **aggiornabile** e **senza**
  `security_invoker` controlla i permessi sulla tabella sotto come il suo proprietario. Con il DML sulla vista, l'app
  scrive la tabella sotto anche quando la tabella è in sola lettura per lei: la vista aggira la postura «una scrittura =
  un verbo». Oggi le viste così sono sei, su otto tabelle, in `catalogo`, `dbops` e `script` (fra cui
  `dbops.vw_emittenti_regime_non_confermato` su `anagrafiche.emittenti_fiscali`), e su tutte le tabelle sotto l'app ha
  già il DML: oggi non c'è niente che si apre in più. Il modello però lo ammette, e nessun presidio lo guarda:
  basta una vista semplice su una tabella di `magazzino`, che dal 2026-11-23 è tutta in sola lettura per l'app.

### 19.2 L'esito delle segnalazioni

| # | Esito |
| --- | --- |
| S40 (le due DEFINER) | Voluta, scritta nelle due note di dominio. Le pagine `manual/` delle due funzioni la dicono già (COMMENT e Scopo) |
| S37, S40, S51, S58, S68 (`security_invoker`) | Voluta e presidiata a criterio. Le pagine delle viste lo dicono nel giro dei metadati, una riga |
| S21, S51, S58, S68 (il DML sulle viste) | Inerte in questo schema. È una postura di tutto il database: ✅ decisa da Tid il 2026-11-23 (sotto), il lavoro è di `brief-db-porte-aperte-dalla-sola-guc` §5. Chiuse qui |

### 19.3 La decisione per Tid

> ✅ **Decisa da Tid il 2026-11-23: la proposta.** L'app riceve solo `SELECT` sulle viste, in tutto il database. La
> richiesta al BE e il lavoro DB (le tre sedi di §11.8, il pgTAP di postura, e prima il verbo di ogni scrittura che il
> censimento trova) stanno in [brief-db-porte-aperte-dalla-sola-guc](../work-done/2026/brief-db-porte-aperte-dalla-sola-guc.md): §5 la
> famiglia delle viste, §4.1 la richiesta unica al BE, unita a quella delle porte. Lì, non qui. L'alternativa più
> stretta è scartata.
>
> **Esito, 2026-11-23.** Il BE ha risposto «nessuno»: in `backend/` e `frontend/` nessun punto scrive su una vista, e
> non serve nessun verbo nuovo; il DB ha verificato i due limiti della ricerca sul catalogo (dettaglio in
> `brief-db-porte-aperte-dalla-sola-guc` §5.1). La revoca la fa quel brief, nel suo giro 3, senza aspettare il BE.
> Per `anagrafiche` non cambia niente: le sue 19 viste non sono aggiornabili. S21, S51, S58 e S68 sono chiuse qui.

Il giro 2 non ha niente da cambiare dentro `anagrafiche`. Resta la postura delle viste, che è un tema di **tutti gli
schemi**, e per questo vuole l'ok esplicito di Tid (regola «un tema, un brief»). La proposta:

* **l'app riceve solo `SELECT` sulle viste**, dichiarato nel loop dei grant come eccezione per `relkind = 'v'`, nelle
  tre sedi di §11.8 (il changeSet `90_end` che revoca subito, il loop, la fase `post` del provisioning);
* un **pgTAP di postura a criterio**: nessuna vista dà all'app più di `SELECT`, e i casi costruiti (una vista
  aggiornabile senza flag su una tabella in sola lettura) rispondono `42501`;
* **prima**, una richiesta al team BE/FE: **censire ogni scrittura dell'app che passa da una vista** (`INSERT`,
  `UPDATE`, `DELETE` il cui bersaglio è un `vw_*`, anche costruito per nome, e il pannello generico). Il DB cambia dopo
  la risposta: una scrittura trovata vuole prima il suo verbo.

L'alternativa più stretta: lasciare il DML e togliere solo il buco, con un presidio che rifiuta una vista aggiornabile
senza `security_invoker`. Costa meno, ma lascia all'app un privilegio che nessun oggetto del DB usa. Se lo usa il BE, lo dice il censimento.

#### ~~R-BE7 — Il testo per il team BE/FE (2026-11-23)~~

> ⚠️ **Superata il 2026-11-23, prima di partire**: unita alla richiesta delle porte, in
> `brief-db-porte-aperte-dalla-sola-guc` §4.1 (Parte B). Il testo sotto resta come storia.

**Le scritture dell'app che passano da una vista.** Oggi `zeroerp_app` ha `INSERT`, `UPDATE` e `DELETE` su tutte le
viste di ogni schema (tranne `maintenance`), perché il loop dei grant le conta fra le tabelle. Il DB toglierà quel
permesso: sulle viste l'app avrà solo `SELECT`. Il motivo: una vista aggiornabile senza `security_invoker` scrive la
tabella sotto coi permessi del suo proprietario, e aggira la sola lettura dell'app («una scrittura = un verbo»).

Una scrittura su una vista non aggiornabile fallisce già oggi. Quelle che riescono possono passare solo da queste
quindici viste, le uniche aggiornabili (catalogo di dbdev, 2026-11-23):

| Schema | Viste |
| --- | --- |
| `catalogo` | `vw_causali_onere_assegnabili` |
| `config` | `vw_codici_errore_identita`, `vw_email_in_coda` |
| `dbops` | `vw_af_senza_giro`, `vw_coda_lavori_da_guardare`, `vw_email_da_guardare`, `vw_emittenti_regime_non_confermato`, `vw_fatture_stampa_coda_da_guardare`, `vw_liste_multi_emittente_non_certificate`, `vw_magazzino_movimenti_senza_costo`, `vw_processi_dominio_su_pgagent` |
| `documenti` | `vw_template_asset_utilizzabili` |
| `script` | `vw_audit_sources`, `vw_stati_estesi` |
| `vendite` | `vw_preventivi_righe_smistabili_ordine` |

Chiediamo un **elenco chiuso** di ogni punto di `backend/` e `frontend/` dove l'app scrive (`INSERT`, `UPDATE`,
`DELETE`, `MERGE`, `COPY … FROM`) su una vista. I punti da guardare:

1. l'SQL scritto a mano (`cursor.execute`, `raw`), anche col nome della vista costruito a runtime;
2. i modelli Django `managed = False` con `db_table` su una vista, e le loro `save`, `create`, `update`, `delete`,
   `bulk_*`, anche dall'admin;
3. il pannello generico e le liste in modifica, quando la sorgente o la destinazione è una vista;
4. i test e le fixture del BE che scrivono su una vista con la connessione dell'app.

Per ogni punto: `file:riga`, la vista, l'operazione, il dato di dominio che vuole cambiare. Se il punto ha già un
verbo DB che fa la stessa cosa, il nome del verbo. «Nessuno» è una risposta valida, se dice come si è cercato.

**Chi cambia per primo.** Nessuna urgenza: il DB non cambia finché non arriva la risposta. Se l'elenco è vuoto, il DB
revoca. Se ci sono scritture, il DB scrive prima i verbi che mancano, poi il BE passa ai verbi, e solo dopo il DB
revoca. Il BE non deve cambiare niente finché non riceve i verbi.

## 20. Giro 3 — T5, il soggetto: natura, identificativo, ruoli (2026-11-23, decise da Tid; applicato, pgTAP verdi, committato il 2026-11-24)

Via di Tid il 2026-11-23. Segnalazioni: S4, S20, S30, S38 ✔︎, S41, S42, S43, S52 (e metà di S49, che si chiude con
S30). Letti sul catalogo di dbdev i corpi di `fn_crea_soggetto_pf`/`_pg`, dei guard di `soggetti`, `soggetti_ruoli` e
`dati_societari`, di `fn_check_cambio_natura_soggetto`, `script.fn_validate_cf_piva_it`, `fn_scrivi_dati_societari`;
i trigger delle tre tabelle; il registro `dbops.automation_lock_columns`. Letto il ramo `origin/dev/backend-tid`
(`f1b8f9df7a`, sola lettura) per gli scrittori delle colonne toccate. Nessun changeSet scritto.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sugli oggetti del tema):

| Guida o nota | Esito |
| --- | --- |
| [_identificativo-fiscale](../../dbzero/anagrafiche/_identificativo-fiscale.md) | **coerente** con S4 deciso (la coppia). La sezione «⚠️ Che cosa la regola oggi non copre» (normalizzazione, stato non bloccato, stringa vuota) è la lista di D-T5-2 e D-T5-3: si riscrive col giro |
| [_cambio-di-natura](../../dbzero/anagrafiche/_cambio-di-natura.md) | **contraddetta** da D-T5-1: «Da una natura a nessuna natura: ammesso solo se il soggetto non ha titoli IVA vigenti» è il varco di S38. Cambio di modello: decide Tid |
| [_guard-di-ruolo](../../dbzero/anagrafiche/_guard-di-ruolo.md) | **coerente**: «⚠️ Il ruolo che cambia tipo» descrive il buco di S30/S52 come buco, non come scelta; con D-T5-4 la sezione si toglie |
| [_dati-societari](../../dbzero/anagrafiche/_dati-societari.md) | **coerente**: l'app ha solo `SELECT` sulla tabella (verificato), quindi «la DELETE diretta non guarda la natura» (S41) è solo del proprietario |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **coerente** oggi; **indietro** su ciò che il giro cambia: «La natura sul soggetto può mancare» (D-T5-1), «Il soggetto di un ruolo non si cambia» (si aggiunge il tipo, D-T5-4), lo stato (D-T5-3) |
| [linee-guida-trigger](../../linee-guida-trigger.md) §«La fase» | **contraddetta** da D-T5-2 a: non c'è una zona per una normalizzazione che i guard leggono. Decide Tid |
| `gestione-dei-contatti`, `risorse-umane-e-accessi`, `generazione-cliente`, `gestione-pratiche`, `gestione-delle-istanze-utility`, `messaggi-audit`, `Messaggi-di-Errore-e-Generazione-Log`, note `_contatto-predefinito`, `_sincronizzazione-accesso`, `_indirizzi-obbligatori`, `_tipo-indirizzo-ammesso`, `_titolo-iva-per-natura` | nominano `soggetti`/`soggetti_ruoli` per altro: **coerenti**, il giro non tocca ciò che descrivono |

Orfani: `trgfn_soggetti_normalize`, `trgfn_soggetti_valida_cf_piva_dispatch` (dettagli interni dei guard; la nota
dell'identificativo li nominerà col giro).

### 20.1 Che cosa dice il catalogo, segnalazione per segnalazione

**Il fatto che regge tutto il tema: l'app ha `INSERT`, `UPDATE` e `DELETE` su `soggetti` e `soggetti_ruoli`**, non
su `dati_societari`. Una regola che sta solo in `fn_crea_soggetto_*` è muta sull'`UPDATE` diretto, che il BE fa
(`soggetti_repository.update_soggetto`, BB `execute_dynamic_update`, colonne `SOGGETTO_UPDATE_COLS`: CF, P.IVA,
natura, nomi, flag PA; **non** `stato_id`). Il BE non scrive mai `soggetti_ruoli` con un `UPDATE` (né a DB).

| # | Esito sul corpo | Che cosa si fa |
| --- | --- | --- |
| **S4** | **Difetto confermato**, con un caso in più: il pre-controllo cerca `id_fiscale_univoco_cf_piva = CF`, l'indice guarda la coppia. Una ditta individuale (CF + P.IVA) di una persona che è già un privato (stesso CF, niente P.IVA) è **rifiutata** dal pre-controllo, mentre il modello (la nota, e la decisione di Tid) la ammette. Il doppione vero (stessa coppia) sfugge al pre-controllo e arriva all'indice come `23505` senza codice. In `fn_crea_soggetto_pg` lo stesso, sui due campi separati | Il pre-controllo si ritira: la regola è l'indice, una sede sola. Il verbo traduce la violazione **di quell'indice** (per nome del vincolo, `GET STACKED DIAGNOSTICS`) in `E_ADMIN_CF_DUPLICATO`, coi due valori; anche la corsa fra due creazioni ha così il suo codice. Il messaggio dice «identificativo fiscale», non «codice fiscale» |
| **S20** | **Difetto**: `'' IS NULL` è falso, la stringa vuota passa la presenza. Il BE la toglie da sé (`_NULLABLE` in `update_soggetto`), una scrittura diretta no | Con D-T5-2 |
| **S30** | **Difetto**: `tipo_ruolo_id` non è bloccato; nessuno scrittore lo cambia (né DB né BE) | D-T5-4 |
| **S38** ✔︎ | **Difetto**, riletto: con la natura nuova `NULL` la regola guarda solo i titoli IVA, e X → `NULL` → Y salta macro-tipologia e documenti. Lo stesso varco salta la matrice natura ↔ ruolo, che è per macro-tipologia | D-T5-1 |
| **S41** | Sei punti, esiti diversi: (1) la `DELETE` diretta che non guarda la natura è solo del proprietario: **scelta**, si dichiara; (2) due prime scritture concorrenti in `fn_scrivi_dati_societari` urtano `uq_ds_soggetto` grezzo: **difetto**; (3) una natura `REQUIRED` senza forma riceve `23502` senza codice: **difetto**; (4) il codice SDI di 6 o 7 caratteri vale per chiunque: **da decidere** (D-T5-5); (5) un cambio di `stato_id` non rilegge la forma dello Stato: **difetto**, si chiude con D-T5-3; il cambio delle policy della forma in `config` non rilegge le righe: **scelta** (la configurazione vale alla scrittura, come la matrice dei ruoli e i requisiti degli indirizzi di S48); (6) `trgfn_dati_societari_guard_tipo_soggetto` senza fase parla dopo forma e canale (alfabeto) e gira a ogni `UPDATE`: **difetto** di ordine | (2) il verbo prende la riga del soggetto `FOR NO KEY UPDATE` prima dell'`UPDATE`/`INSERT` (l'upsert no: linee-guida-trigger, «un `BEFORE INSERT` giudica la riga proposta»); (3) il verbo rifiuta la forma mancante con un codice e `campo`; (5) il guard differito della forma per natura scatta anche al cambio di `stato_id`; (6) il guard diventa `a05` (il «non ammessi» parla prima di forma e canale) e `BEFORE INSERT`, e `dati_societari.soggetto_id` entra nel registro dei lucchetti (FK di appartenenza: linee-guida-trigger §`UPDATE OF`) |
| **S42** | **Difetto** di forma: i messaggi di `E_RUOLO_NATURA_NON_AMMESSA` e `E_RUOLO_NATURA_TIPO_DET_NULL` mostrano id (anche lo `uuid` del soggetto), il contesto non ha `campo`. Una riga di matrice spenta non tocca i ruoli che esistono: **scelta**, come S41 (5) | I messaggi con le descrizioni (natura, ruolo), il contesto con `campo`. Lo stesso per `E_PIVA_OBBLIGATORIA` e `E_CF_OBBLIGATORIO`, stesso guard di S20 («Soggetto_id %s») |
| **S43** | Nove punti: (1) `trgfn_soggetti_normalize` in modifica rimette lo stato proposto su un `stato_id` portato a `NULL`: **difetto**, cambia in silenzio metà della chiave; (2) il dispatch del formato gira a ogni `UPDATE`: un soggetto con un CF che il validatore non accetta non si modifica più in nessun campo, e il CF lo corregge solo il SUPER_ADMIN: **difetto**; (3) con una natura inesistente `INTO STRICT` dà un errore tecnico prima della FK: **difetto**; (4) uno stato senza validatore passa: **scelta**, la guida lo dice («le regole scritte oggi sono quelle italiane»); (5) il DB non normalizza CF e P.IVA: D-T5-2; (6) `stato_id` non è bloccato: D-T5-3; (7) la stringa vuota: D-T5-2; (8) `ragione_sociale_completa` è `NULL` se manca nome o cognome: **difetto** (la scrittura diretta lo permette); (9) `codice` ammette `NULL`: il trigger lo genera sempre, la colonna non lo dice: **difetto di forma**; (10) il tipo di contatto di ripiego «il primo per id»: un ripiego silenzioso, come quello dello stato ritirato il 2026-10-18: D-T5-6 | (1) il default dello stato solo all'`INSERT`; (2) il dispatch scatta all'`UPDATE` solo `WHEN` CF, P.IVA, P.IVA di gruppo, stato o natura cambiano (non `OF`: `trgfn_soggetti_normalize` scrive `stato_id`); (3) natura inesistente → il validatore tace e parla la FK, come fa già `fn_check_cambio_natura_soggetto`; (8) la colonna generata con `concat_ws` (`ALTER COLUMN … SET EXPRESSION`); (9) `NOT NULL` su `codice` |
| **S52** | **Difetto**, stessa radice di S30; e nessun pgTAP prova il rifiuto `E_SOGGETTI_RUOLI` | Si chiude con D-T5-4; il pgTAP del rifiuto entra col giro |
| S49 (metà) | Il cambio del tipo di ruolo non rigiudica gli indirizzi del ruolo | Si chiude con D-T5-4; l'altra metà (il tipo per id in `fn_indirizzo_elemento`, i tipi `bigint`/`integer`) resta in T7 |

### 20.2 Le decisioni per Tid

> ✅ **Decise da Tid il 2026-11-23: tutte le proposte** (D-T5-1 a, D-T5-2 a, D-T5-3 a, D-T5-4 a, D-T5-5 b, D-T5-6 a se
> il BE passa sempre il tipo di contatto, altrimenti b). La nota `_cambio-di-natura` e le linee guida dei trigger
> cambiano nello stesso giro.

| # | Domanda | Strade | Proposta |
| --- | --- | --- | --- |
| **D-T5-1** (S38) | Una natura scritta si può svuotare? | **a** no: «una natura scritta non si svuota», per tutti (il SUPER_ADMIN non ha eccezioni sul cambio di natura); un soggetto senza natura la riceve una volta, come oggi · **b** sì, ma il passaggio successivo da `NULL` si giudica sull'ultima natura avuta (serve una memoria della natura) | ⭐ **a**: è la regola dell'identificativo applicata alla natura, sta nella stessa `fn_check_cambio_natura_soggetto` (un motivo nuovo, che legge anche il picker), e chiude S38 senza memoria. **Cambia il modello** della nota `_cambio-di-natura` |
| **D-T5-2** (S20, S43) | CF e P.IVA: il DB li normalizza o rifiuta ciò che non è normalizzato? | **a** normalizza (maiuscole, spazi tolti, vuoto → `NULL`) in un trigger che gira **prima** dei guard, con una zona nuova nelle linee guida dei trigger («la normalizzazione che i guard leggono») · **b** rifiuta, con un guard `a10` della forma (vuoto, spazi, minuscole): normalizzano i verbi, come oggi, e il BE per il suo `UPDATE` | ⭐ **a**: una regola sola per ogni strada, il BE può ritirare la sua copia (`_NULLABLE` per CF e P.IVA); il prezzo è la zona nuova, che è una regola delle linee guida, e la si scrive lì. Con **a** un valore digitato in minuscolo urta l'indice come quello in maiuscolo |
| **D-T5-3** (S43, S41) | `stato_id` è metà dell'identificativo: si blocca? | **a** sì, con la regola dell'identificativo (lo cambia solo il SUPER_ADMIN), nella stessa `fn_id_fiscale_bloccato` e nel form · **b** sì, per tutti · **c** no, resta libero e si dichiara | ⭐ **a**: il BE non lo scrive mai (non è in `SOGGETTO_UPDATE_COLS`); lo stato è parte della chiave, e la correzione dell'errore resta a chi corregge CF e P.IVA. Col blocco, il guard differito della forma giuridica rilegge la forma quando il SUPER_ADMIN cambia lo stato (S41-5) |
| **D-T5-4** (S30, S52, S49) | `soggetti_ruoli.tipo_ruolo_id` si blocca? | **a** sì: lucchetto generato (`dbops.automation_lock_columns`), codice suo · **b** no, e i guard di ruolo e degli indirizzi si rigiudicano al cambio | ⭐ **a**: un ruolo è «questo soggetto, questo tipo», come il soggetto che già non si cambia; nessuno scrittore lo cambia oggi. Un tipo sbagliato si corregge togliendo il ruolo e mettendo quello giusto |
| **D-T5-5** (S41-4) | Il codice SDI di 6 caratteri (ufficio della PA) e di 7 (privati) si lega al flag `cliente_pa`? | **a** sì: 6 solo con `cliente_pa = 'S'`, 7 solo con `'N'`, giudicato anche al cambio del flag · **b** no, si dichiara: il codice dell'ufficio PA è per ufficio, e la sua sede vera è il destinatario della fattura, non il soggetto | ⭐ **b**: la PA ha più uffici, e un codice per soggetto è già una semplificazione; il legame col flag si giudica dove si sceglie l'ufficio, nella fatturazione |
| **D-T5-6** (S43-10) | Il tipo di contatto «il primo per id» quando il chiamante non lo passa | **a** si ritira: il tipo è obbligatorio (`E_ADMIN_VALIDAZIONE`, come gli altri parametri) · **b** un tipo proposto dichiarato in `config` (come lo stato proposto) | ⭐ **a**, se il BE lo passa sempre (lo dice il percorso BE, da leggere prima di scrivere); altrimenti **b** |

### 20.3 Il piano del giro, dopo le decisioni

1. I **pgTAP rossi prima** (§17, «ogni segnalazione non ✔︎ entra col suo caso»): S4 (la ditta del privato rifiutata;
   il doppione come `23505`), S20, S30/S52, S41 (2, 3, 6), S42, S43 (1, 2, 3, 8), costruiti come **app**.
2. I changeSet di `20_code` (verbi e guard), il CSV dei messaggi e dei codici nuovi, le righe del registro dei
   lucchetti, `ALTER COLUMN` per `codice` e `ragione_sociale_completa`. Prova con `scripts/prova_changeset.py`.
3. Le note `_identificativo-fiscale`, `_cambio-di-natura`, `_guard-di-ruolo`, `_dati-societari`, la guida
   `soggetti-e-ruoli-anagrafici` e, con D-T5-2 a, `linee-guida-trigger` §«La fase», nello stesso giro.
4. **Al BE, un passaggio solo** a giro chiuso: con D-T5-2 a, ritirare la normalizzazione di CF e P.IVA in
   `update_soggetto`; i codici nuovi (blocco della natura, del tipo di ruolo, dello stato; forma mancante); con
   D-T5-6 a, il tipo di contatto obbligatorio. Prima di scrivere, il percorso BE di ognuno si legge sul ramo.

### 20.4 Che cosa è scritto (2026-11-24, provato sullo scratch; applicato da Tid su scratch e dbdev alle 01:26)

Il «via» del 2026-11-24: l'altra sessione DB è ferma, i numeri `20261123-48 … -63` li ha dati
`scripts/prossimo_changeset.py` e sono occupati per intero. Nessun commit.

| ChangeSet | Che cosa fa | Segnalazione |
| --- | --- | --- |
| `00_schema/anagrafiche/…-61` | `soggetti.codice` `NOT NULL`; `ragione_sociale_completa` generata anche con il solo cognome o il solo nome (`SET EXPRESSION`, `btrim` e `\|\|`: `concat_ws` è `STABLE` e una colonna generata vuole `IMMUTABLE`) | S43-8, S43-9 |
| `20_code/anagrafiche/…-48` | `trgfn_soggetti_normalize` in fase **`a01`**: CF, P.IVA e P.IVA di gruppo in maiuscolo, senza spazi, vuoto → `NULL`; lo stato proposto solo all'`INSERT` | D-T5-2 a, S20, S43-1 |
| `20_code/anagrafiche/…-49` | il formato in fase `a10`: `_ins` all'`INSERT`, `_upd` all'`UPDATE` con `WHEN` (CF, P.IVA, P.IVA di gruppo, stato, natura) | S43-2 |
| `20_code/script/…-50` | `fn_validate_cf_piva_it`: natura inesistente → tace, parla la FK | S43-3 |
| `20_code/anagrafiche/…-51` | lo stato sotto la regola dell'identificativo (guard `OF … stato_id`, `fn_soggetto_id_fiscale_bloccato` con la colonna `stato_id`); il guard passa in **`a05`** | D-T5-3 a |
| `80_data/changelog/…-52` | la riga di `stato_id` in `dbops.lock_columns_conditional`; riscritte le descrizioni di CF e P.IVA, che nominano il guard | D-T5-3 a |
| `20_code/anagrafiche/…-53` | il guard al COMMIT della forma giuridica giudica anche il paese, e scatta `OF stato_id` | S41-5 |
| `20_code/anagrafiche/…-54` | `fn_check_cambio_natura_soggetto`: natura scritta → nessuna, motivo `E_CAMBIO_NATURA_VERSO_NESSUNA`, da solo, per tutti | D-T5-1 a, S38 |
| `20_code/anagrafiche/…-55`, `-56` | le due porte di creazione: via i pre-controlli; la violazione di `uq_soggetto_idstato_id_fiscale_univoco`, per nome, diventa `E_ADMIN_CF_DUPLICATO` col campo; via le copie `UPPER(TRIM(…))` | S4 |
| `20_code/anagrafiche/…-57` | `E_PIVA_OBBLIGATORIA`, `E_CF_OBBLIGATORIO`: la natura per descrizione, senza id | S42 |
| `20_code/anagrafiche/…-58` | `E_RUOLO_NATURA_*`: ruolo e natura per descrizione, `campo`; il guard solo `BEFORE INSERT` | S42, D-T5-4 a |
| `20_code/anagrafiche/…-59` | `fn_scrivi_dati_societari` prende la riga del soggetto `FOR NO KEY UPDATE` | S41-2 |
| `20_code/anagrafiche/…-60` | dati societari: tipo soggetto in `a05`, solo `BEFORE INSERT`, natura nella frase; la forma mancante la rifiuta il guard della forma (`E_DATI_SOCIETARI_FORMA_GIURIDICA_OBBLIGATORIA`); quel guard non è più `OF soggetto_id` | S41-3, S41-6 |
| `80_data/changelog/…-63` | bonifica una tantum di CF, P.IVA e P.IVA di gruppo già scritti, coi trigger sospesi (tranne audit e `tx_id`). Il 2026-11-24 su dbdev non c'è nessuna riga da toccare su 884: la bonifica c'è perché il modello vale per ogni database | D-T5-2 a |
| `20_code/anagrafiche/…-64` | i `COMMENT` dei 17 oggetti del giro **al presente** (linee-guida-sql §5d): quelli di -48 … -61 portavano la cronaca (il brief, «rev», id di changeSet), e li ha fermati `guardrail_comment_al_presente.py` al commit, a file già applicati. I tredici file dichiarano l'eccezione in testa (riga `#`, fuori dal checksum) e rimandano qui. Applicato da Tid il 2026-11-24 | §5d |
| `90_end/…-62` | il runner dei lucchetti: `soggetti_ruoli.tipo_ruolo_id` (`E_SOGGETTO_RUOLO_TIPO_IMMUTABILE`) e `dati_societari.soggetto_id` (`E_DATI_SOCIETARI_SOGGETTO_IMMUTABILE`) | D-T5-4 a, S41-6 |

I CSV: in `config/codici_errore.csv` ci sono quattro codici nuovi, `E_ADMIN_PIVA_DUPLICATA` è obsoleto dal 2026-11-24
(lo sollevava solo il pre-controllo di `_pg`), e cambiano le note di `E_ADMIN_CF_DUPLICATO`,
`E_SOGGETTO_ID_FISCALE_IMMUTABILE` ed `E_DATO_FISCALE_SENZA_TIPO_SOGGETTO`. In `config/messaggi_errore.csv` ci sono le
quattro frasi nuove (id 1533-1536) e sette frasi riscritte, senza id e coi segnaposto contati sul chiamante unico di
ogni codice. In `dbops/automation_lock_columns.csv` ci sono due righe nuove. La frase di `E_ADMIN_CF_DUPLICATO` resta
«%s.», perché la usa anche `fn_crea_operatore_v2`.

Il pgTAP nuovo è `anagrafiche/test-soggetto-natura-identificativo-ruoli-v1.sql`, con 32 asserzioni costruite come
**app**, un operatore e un SUPER_ADMIN.

Ho adeguato sette pgTAP: in ognuno la riga che cambia è una decisione del giro, ed è scritta nel test.
* `test-soggetti-id-fiscale-immutabile-v1`: il guard è anche `OF stato_id`, e la fixture passa B a una copia
  della sua natura invece di svuotarla.
* `test-billing-account-guard-cf-confrontabile-v1`: stessa fixture, sui due soggetti.
* `test-fornitore-privato-indirizzi-v1` (23): il cambio verso il privato lo fa il SUPER_ADMIN, perché lo
  svuotamento della P.IVA parla in `a05`.
* `test-dati-societari-alla-nascita-v1` (16) e `test-fn-scrivi-dati-societari-v1` (15): il codice al posto del
  `23502`.
* `test-dati-societari-policy` (9): la frase nuova.
* `test-fn-crea-soggetto-pf` (5) e `test-fn-crea-operatore` (10): «identificativo fiscale».
* `test-soggetti-ruoli-guard-natura-ammessa`: ho cambiato solo il nome del trigger nell'intestazione.

Note, guide e linee guida aggiornate nello stesso giro:
* le note `_identificativo-fiscale`, `_cambio-di-natura` (cambio di modello, D-T5-1), `_guard-di-ruolo` (via
  «⚠️ Il ruolo che cambia tipo») e `_dati-societari`;
* la guida `soggetti-e-ruoli-anagrafici`;
* `linee-guida-trigger` §«La fase», con la zona `a01` e la sua regola.

### 20.5 Che cosa ha trovato la prova

* **dev ≠ zero sui nomi dei trigger** (⛔, è una regola che c'era già e ho saltato: linee-guida-trigger
  §«Il nome del trigger», «Un trigger si rimonta per funzione, non per nome»). Su un database costruito da zero tre
  dei trigger da rimontare hanno un altro nome: `trg_soggetti_ins_upd_clean_fields` (normalize),
  `trg_soggetti_ins_upd_valida_cf_piva_dispatch` e `trg_dati_societari_ins_upd_check_tipo_soggetto`. La rinomina
  `20251119-01` ha rinominato le funzioni, non quei trigger. Col `DROP` per nome il trigger vecchio restava acceso
  accanto al nuovo, e il pgTAP (21) l'ha visto. Ora i sei changeSet che rimontano tolgono i trigger per
  `tgfoid`.
* **La presenza parlava prima dell'immutabilità.** In `a10` l'alfabeto metteva `guard_cf_piva_obbligatori` prima di
  `guard_id_fiscale_immutabile`. Con la stringa vuota fatta `NULL`, a chi svuota una P.IVA scritta il database
  avrebbe risposto «è obbligatoria» invece di «non si cambia». Il guard dell'identificativo è passato in `a05`,
  come dicono le linee guida.
* **La forma mancante nel verbo parlava prima della natura.** Al privato con la sezione dei dati societari il
  verbo diceva «manca la forma» invece di «questo tipo soggetto non ha dati societari», e se ne è accorto
  `test-dati-societari-alla-nascita-v1` (17). La regola è passata nel guard della forma.
* **`concat_ws` non è `IMMUTABLE`**: l'espressione della colonna generata usa `btrim` e `||`.

**La prova** (`scripts/prova_changeset.py`, sullo scratch `zeroerp_ruoli`, come owner). Il catalogo errori e i
lucchetti li ha simulati un seed d'appoggio nello scratchpad, perché il loader dei CSV non ha SQL da estrarre: la
prova del loader è il migrate. Il test nuovo dà 32 ok su 32 con l'estratto, ed è rosso senza. Per la regressione
ho lanciato i pgTAP di `anagrafiche`, i presidi del catalogo errori e dei lucchetti, e i vicini in `script`,
`config`, `dbops` e `rls`, 135 file in tutto. Nella prima corsa ci sono otto rossi nuovi, tutti spiegati: sono i
sette test adeguati in §20.4 e il difetto della forma nel verbo. Nella seconda corsa, ripetuta dopo le
correzioni, 111 file sono verdi. Gli ultimi 22 si sono interrotti perché Tid ha applicato il giro sullo scratch a
metà corsa (lo script: «il catalogo è cambiato»), e vanno ripresi dalla corsa di Tid. Dopo l'apply ogni funzione ha
un solo montaggio col nome nuovo, su dbdev come sullo scratch. Tre cose restano da provare.
* Due file non li lancia lo script, perché hanno più di una riga `BEGIN;`:
  `test-soggetti-indirizzi-required` e `test-soggetti-ruoli-indirizzi-required`.
* `test-identita-digitali-guard-coerenza` si interrompe con e senza l'estratto: è un rosso che c'era già.
* L'esito come app l'ha dato la corsa di Tid (2026-11-24): **verdi**. Il solo rosso del giro era nella fixture di
  `test-billing-account-guard-cf-confrontabile-v1`, dove il codice interno della natura copiata superava i 10
  caratteri di `codice_interno`; è corretto. Il resto dei rossi era già rosso prima.

⛔ **Non provato**: S41-2, le due prime scritture concorrenti, perché serve una seconda sessione. Il lucchetto si
legge nel corpo.

### 20.6 Che cosa resta

* ✅ **D-T5-6 decisa: b** (Tid, 2026-11-24): il giro 3-bis è il §20.8, con i lettori del tipo di oggi. Perché non
  **a**: il BE passa sempre il tipo di contatto (`richiedi_contatto_valido` pretende un contatto `VALID`, ramo
  `f1b8f9df7a`), ma i chiamanti nel DB no (`fn_crea_operatore_v2`, `fn_provisiona_dati_di_sviluppo`,
  `dbops.fn_pgtap_crea_soggetto_pf`, circa 80 chiamate dirette nei pgTAP): con **a** ognuno sceglierebbe un tipo da
  solo, la stessa scelta ricopiata.
* **Segnalazione nuova, S-T5-a** (fuori dal tema, va a T9 o al tema dell'operatore).
  `anagrafiche.fn_crea_operatore_v2`, per decidere `E_CREDENZIALE_ALTRA_PERSONA`, confronta
  `id_fiscale_univoco_cf_piva` con `UPPER(TRIM(p_codice_fiscale))`. Per una persona che ha anche una ditta individuale
  l'identificativo della ditta è «CF P.IVA», quindi una veste sulla ditta conta come «un'altra persona». È la radice
  di S4, in un'altra sede. Il confronto va fatto sul codice fiscale, che il DB ora normalizza.
* ⚠️ **Superato il 2026-11-24, riletto sul catalogo dello scratch: la porta è già chiusa per l'app.** Dal 2026-11-17
  (`20261117-07`, brief archiviato `brief-db-seed-primo-impianto-non-si-riscrive`) `script.trgfn_lock_columns` chiede
  `script.fn_porta_manutenzione_aperta`. Con la GUC accesa la porta si apre solo alla sessione del migratore e lascia
  una riga in `dbops.porte_manutenzione_passaggi`; per l'app resta chiusa. Il censimento del brief delle porte la
  lascia fuori a ragione, perché cerca i trigger che leggono la GUC da soli. L'unico altro oggetto che nomina la GUC
  è un commento in `script.trgfn_righe_natura_vendita`. Lì si scrive una riga, perché nessuno rifaccia la stessa
  lettura. Il testo di prima, sbagliato: ~~la porta dei lucchetti di colonna (`script.trgfn_lock_columns`, GUC
  `zeroerp.allow_lock_columns_override`, senza chiedere il proprietario) non è fra le porte censite da
  [brief-db-porte-aperte-dalla-sola-guc](../work-done/2026/brief-db-porte-aperte-dalla-sola-guc.md). I due lucchetti nuovi valgono
  quanto lei. È da registrare lì.~~
* **La doc auto-generata** degli oggetti del giro è rigenerata (Tid, 2026-11-24), e di nuovo, coi COMMENT di -64,
  insieme al giro 3-bis (§20.8).
* La chiave i18n `anagrafiche.soggetti.cambio_natura_blocco.verso_nessuna`: ✅ nei locales (§20.7, voce 3).
* **Il passaggio al BE**, uno solo, è §20.7.

### 20.7 Il passaggio al BE (✅ fatto, 2026-11-26, PR #257)

Letto sul ramo `origin/dev/backend-tid` (`f1b8f9df7a`). Chi cambia per primo: il DB, perché nessuna voce rompe ciò
che il BE fa oggi. L'elenco è chiuso.

1. **CF e P.IVA li normalizza il database** (maiuscole, senza spazi, vuoto → `NULL`), da ogni strada.
   `backend/apps/anagrafiche/db/soggetti_repository.py`, `update_soggetto`: `codice_fiscale` e `partita_iva` si
   possono togliere da `_NULLABLE` (riga 571). Gli altri campi restano.
2. **Il doppione dell'identificativo** arriva dalle due porte come `E_ADMIN_CF_DUPLICATO` (`P0001`), col campo:
   `codice_fiscale` per `fn_crea_soggetto_pf`, `partita_iva` (o `codice_fiscale`) per `_pg`. Non arriva più come
   `23505` su `uq_soggetto_idstato_id_fiscale_univoco`.
   * `backend/apps/anagrafiche/services/soggetti_service.py`, `_create_pf` e `_create_pg`: la voce
     `uq_soggetto_idstato_id_fiscale_univoco` di `create_with_constraint_mapping` non scatta più in creazione,
     mentre `_MSG_PF_CF_DUPLICATO` e `_MSG_PG_CF_PIVA_DUPLICATA` restano per la modifica diretta.
   * Con la modifica la ditta individuale di chi è già privato nasce: prima il database la rifiutava.
   * `backend/apps/core/services/error_messages_fallback.py`: `E_ADMIN_PIVA_DUPLICATA` è obsoleto, perché il
     database non lo solleva più.
3. **Codici nuovi**, tutti col campo nel contesto tranne il primo, che è un motivo del cambio di natura:
   * `E_CAMBIO_NATURA_VERSO_NESSUNA`: una natura scritta non si svuota. È un motivo del cambio di natura, con
     reason `VERSO_NESSUNA` e reason_key `anagrafiche.soggetti.cambio_natura_blocco.verso_nessuna`, da aggiungere in
     `frontend/src/locales/it.json` ed `en.json` (riga ~6383). La chiave
     `senza_natura_con_titoli_iva` non la emette più nessuno.
     ✅ **La chiave nuova è nei due locales** (sessione BE/FE, 2026-11-24, brief-be-fe-BB-audit §7.9):
     `check_i18n_keys.py` è pulito. `senza_natura_con_titoli_iva`, che non citava più nessuno, è
     tolta dai due locales (ok Tid, 2026-11-24).
   * `E_SOGGETTO_RUOLO_TIPO_IMMUTABILE` (`tipo_ruolo_id`) ed `E_DATI_SOCIETARI_SOGGETTO_IMMUTABILE` (`soggetto_id`):
     sono lucchetti. Il BE non scrive nessuna delle due colonne.
   * `E_DATI_SOCIETARI_FORMA_GIURIDICA_OBBLIGATORIA` (`forma_giuridica_id`): prima era un `23502`.
4. **Lo stato del soggetto** lo cambia solo il SUPER_ADMIN, e `dbops.fn_non_editable_fields` lo spegne per gli altri.
   Il BE non scrive `stato_id` in modifica (`SOGGETTO_UPDATE_COLS`), quindi non c'è niente da cambiare, salvo un form
   che lo mostrasse modificabile.
5. Le frasi di `E_PIVA_OBBLIGATORIA`, `E_CF_OBBLIGATORIO`, `E_RUOLO_NATURA_NON_AMMESSA`,
   `E_RUOLO_NATURA_TIPO_DET_NULL` ed `E_DATI_SOCIETARI_TIPO_SOGGETTO_NON_AMMESSO` non mostrano più id e hanno un
   segnaposto in meno. Un override del BE che le ricopiasse va riletto.
6. **Il tipo di contatto proposto** (D-T5-6 b, §20.8). Il BE passa sempre il tipo, quindi non cambia niente nel
   comportamento. `E_DEFAULT_CONTATTO_MISSING` è obsoleto, perché non lo solleva più nessuno:
   `backend/apps/core/services/error_messages_fallback.py` (riga 384) ha la sua voce, che si può togliere.
   `error_policies_generated.py` lo segue da solo, alla rigenerazione.

**Esito del passaggio (sessione BE/FE, `dev/backend-tid`, 2026-11-26; da committare).** Tutte le voci fatte o
censite:

* **1** fatta: `codice_fiscale` e `partita_iva` tolti da `_NULLABLE` di `update_soggetto`.
* **2** fatta: la voce del vincolo tolta da `_create_pf` e `_create_pg`. ⚠️ **Correzione al testo sopra**:
  `_MSG_PF_CF_DUPLICATO` e `_MSG_PG_CF_PIVA_DUPLICATA` non servivano alla modifica diretta (che ha il messaggio suo in
  `update_with_dedup`), ma solo da ripiego della creazione, dove dicevano «CF duplicato» per ogni unicità non
  riconosciuta. Sostituiti da un ripiego neutro, `_MSG_SOGGETTO_DUPLICATO` (ok Tid, 2026-11-26).
  `E_ADMIN_PIVA_DUPLICATA` tolto dai ripieghi.
* **3** e **4**: niente da cambiare (la chiave i18n era già fatta il 2026-11-24).
* **5**: nessun override ricopia quelle frasi: i ripieghi non hanno id né segnaposto, gli override sono solo gesti.
* **6** fatta: `E_DEFAULT_CONTATTO_MISSING` tolto dai ripieghi.
* Presidio nuovo sul DB vero: `test_soggetti_identificativo_doppio_db`. Prova il doppione del privato sul CF, la PG
  sulla P.IVA, la ditta individuale di chi è già privato che nasce, e la normalizzazione in modifica. Il test
  simulato che accendeva `codice_fiscale` da un `23505` ora prova il ripiego neutro senza campo.

### 20.8 Giro 3-bis — D-T5-6 b, il tipo di contatto proposto (2026-11-24, al via di Tid)

**La decisione** (Tid, 2026-11-24): quando chi crea un soggetto non dice il tipo del contatto di default, il database
scrive il **tipo proposto**. È un parametro di `config`, letto da un BB come lo stato proposto: lo stesso modello
(cascata degli override, nessun ripiego, errore se manca).

**Che cosa dice il catalogo** (dbdev, 2026-11-24, dopo l'apply di -64). Chi sceglie il tipo quando nessuno lo dice
lo fa in tre modi diversi:

| Lettore | Come sceglie oggi |
| --- | --- |
| `anagrafiche.fn_crea_soggetto_pf`, `_pg` | il primo per id (`ORDER BY id LIMIT 1`); se la tabella è vuota, `E_ADMIN_VALIDAZIONE` |
| `script.fn_crea_utente_tecnico` | `codice_interno = 'PRINCIPALE'`, scritto nel corpo; se manca, `NULL` in silenzio, e lo rifiuta poi `fn_crea_contatto` come contatto incompleto |
| `dbops.fn_pgtap_crea_soggetto_pg` | il primo per id, e lo passa alla porta |

Ci sono anche due fatti che il giro tocca.
* `script.fn_get_tipo_contatto_id(codice)`, un BB «dal codice interno all'id», non lo chiama nessuno: né a DB
  (`pg_proc`), né sul ramo del BE (`origin/dev/backend-tid`, sola lettura). È un'altra copia della stessa ricerca,
  con un suo codice (`E_DEFAULT_CONTATTO_MISSING`, che il BE ha solo nel fallback dei messaggi) e con una
  scrittura dentro una funzione `STABLE` (genera un `tx_id`).
* L'ordine da zero regge. Il parametro nasce dal mirror `20250715-01`, che gira prima del seed di
  `config.tipi_contatti` (`20250813-03`) e prima dei seed che creano gli utenti tecnici (`20260904-27`, `-39`).
  `STATO_PROPOSTO_ISO2` sta nello stesso mirror, e lo stesso `fn_crea_utente_tecnico` lo legge già.

**Che cosa si fa:**

| # | Oggetto | Che cosa cambia |
| --- | --- | --- |
| 1 | `config.parameters` (CSV, riga 64) | `TIPO_CONTATTO_PROPOSTO`, valore `PRINCIPALE` (il `codice_interno`), `ammette_override = true`, `TESTO` |
| 2 | `config.parameter_fk_surrogate` (CSV, riga 9) | il valore e ogni override devono essere un `codice_interno` di `config.tipi_contatti` (`EXACT`) |
| 3 | `script.fn_tipo_contatto_proposto_id(p_chi)`, nuovo | il BB: legge il parametro con `script.fn_get_parameter_di_sessione`; vuoto `E_CONFIG_MANCANTE`, codice senza tipo `E_DEFAULT_ERRATO`. `codice_interno` è unico, quindi non c'è il caso «ambiguo» dello stato |
| 4 | `fn_crea_soggetto_pf`, `_pg` | `COALESCE(p_tipo_contatto_id, script.fn_tipo_contatto_proposto_id(…))`; esce il ramo «nessun tipo in tabella» |
| 5 | `script.fn_crea_utente_tecnico` | il BB al posto di `'PRINCIPALE'`; il `COMMENT` si riscrive al presente (§5d: quello di oggi è una cronaca di «Rev») |
| 6 | `dbops.fn_pgtap_crea_soggetto_pg` | non sceglie più il tipo: lo propone la porta |
| 7 | `script.fn_get_tipo_contatto_id` | si ritira (`DROP`), nello stesso giro, per la regola del 2. `E_DEFAULT_CONTATTO_MISSING` diventa obsoleto dal 2026-11-24 |

Sono sei changeSet (3 … 7), più i due CSV e la riga di `codici_errore.csv`. Il BE non cambia niente, salvo la voce 6 di
§20.7.

**La prova sul controesempio.** Un tipo con id 0, cioè minore di tutti, è quello che oggi «il primo per id» prende.
Col giro le due porte e il builder pgTAP scrivono il tipo proposto. Un override per funzione cambia la proposta, e
l'utente tecnico la segue: oggi resta `PRINCIPALE`.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 2026-11-24):

| Guida o nota | Esito |
| --- | --- |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md) | **indietro**: «Nominativo e tipo di contatto sono obbligatori» è vero, ma non dice che alla nascita del soggetto il tipo non detto è quello proposto. Si aggiunge col giro |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro** sullo stesso punto: «il verbo crea il contatto del soggetto» non dice con quale tipo. Si aggiunge col giro |
| [processi-automatici-classe-e-identita](../../guide/processi-automatici-classe-e-identita.md), [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **coerenti**: nominano `fn_crea_utente_tecnico` per l'identità, non per il tipo del contatto |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **coerente**: nomina `fn_crea_operatore_v2` per le vesti |
| [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md), nota `_indirizzo-libero-o-dettaglio` | **coerenti**: lo stato proposto è il modello del giro, e non cambia |
| [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md) | **coerente**: il builder PF non cambia firma |
| nota `_identificativo-fiscale` | **coerente**: il giro non tocca l'identificativo |

Orfano: `anagrafiche.fn_provisiona_dati_di_sviluppo`, uno strumento di sviluppo che non è un concetto del dominio.
Nessuna guida da scrivere.

**I pgTAP.** Uno nuovo, `anagrafiche/test-tipo-contatto-proposto-v1.sql`, costruito come app (l'app ha `INSERT`,
`UPDATE` e `DELETE` su `config.parameters`, `parameter_overrides` e `tipi_contatti`, catalogo di dbdev del
2026-11-24). L'utente tecnico si prova in `script/test-fn-crea-utente-tecnico.sql`, che gira da owner, con un caso in
più (14).

**La documentazione nello stesso giro:**
* le pagine `manual/` di `fn_crea_soggetto_pf` e `_pg`: via la riga «⚠️ Il tipo di contatto di ripiego è il primo per
  id»;
* le pagine di `fn_crea_utente_tecnico` e `dbops.fn_pgtap_crea_soggetto_pg`;
* una pagina nuova per il BB, sul modello di `fn_stato_proposto_id`;
* la pagina di `fn_get_tipo_contatto_id` si toglie con la funzione;
* `config/manual/tipi_contatti` è stantia: nomina `cod_int_tipo_contatto` e due trigger con un nome che non esiste
  più. Si riallinea, col tipo proposto;
* le due guide indietro (sopra).

**Scritto (2026-11-24, numeri dal primo libero, al via di Tid):**

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/script/20261123-68-create-fn-tipo-contatto-proposto-id` | il BB (voce 3) |
| `20_code/anagrafiche/20261123-69-update-fn-crea-soggetto-pf-tipo-contatto-proposto` | la porta PF (voce 4) |
| `20_code/anagrafiche/20261123-70-update-fn-crea-soggetto-pg-tipo-contatto-proposto` | la porta PG (voce 4) |
| `20_code/script/20261123-71-update-fn-crea-utente-tecnico-tipo-contatto-proposto` | l'utente tecnico, firma ri-ancorata con `%TYPE`, `COMMENT` al presente (voce 5) |
| `20_code/dbops/20261123-72-update-fn-pgtap-crea-soggetto-pg-tipo-contatto-proposto` | il builder pgTAP (voce 6) |
| `20_code/script/20261123-73-drop-fn-get-tipo-contatto-id` | il ritiro (voce 7) |

Con le tre righe dei CSV, il pgTAP nuovo e il caso 14. Corpi dai sorgenti verificati uguali al catalogo di dbdev;
`COMMENT` delle porte e del builder dal catalogo (al presente da -64), cambia solo la frase del tipo. Manual: le
porte, l'utente tecnico, il builder, `tipi_contatti` riallineata, il gemello nello stato proposto, la pagina nuova
del BB; quella di `fn_get_tipo_contatto_id` è tolta. Le due guide indietro aggiornate.

**La prova** (`scripts/prova_changeset.py`, scratch `zeroerp_ruoli` completo, ricostruito alle 14:33):
* `test-tipo-contatto-proposto-v1`: con i sei changeSet 12/12; senza, si ferma al BB che manca. Il controesempio
  con il solo -68 (porte di prima): il caso 4 si ferma su `fn_crea_contatto`, perché la porta ha preso il tipo con
  id 0;
* `test-fn-crea-utente-tecnico`: con 14/14, senza rosso il solo caso 14;
* `test-fn-pgtap-crea-soggetto-pg-v1`: 4/4 prima e dopo.

Corse da owner (lo script): il pgTAP nuovo è scritto per girare come app, e la corsa come app è di Tid.

**Chiusura** (2026-11-24): applicato da Tid su scratch e dbdev, pgTAP verdi. Doc auto-generata rigenerata
(`scripts/gen_db_docs.py`): la pagina nuova del BB, quella di `fn_get_tipo_contatto_id` tolta come orfana, le due
porte, l'utente tecnico, il builder, gli indici di `config` e `script`. Il giro 3-bis non porta chiavi i18n nuove
(quella del giro 3: §20.7, voce 3).

⚠️ **Resta fuori, da segnalare**: `dbops.fn_pgtap_crea_soggetto_pg` ha `p_tipo_soggetto_dettaglio_id integer`,
un'eccezione dichiarata nel corpo (la colonna è `bigint`, ancorarla cambia l'identità della firma: `DROP`, `GRANT`
di nuovo, il gemello PF ha già `bigint`). Non è del giro 3-bis: un giro a sé, se Tid lo vuole.

## 21. Giro 4 — T7a, gli indirizzi (2026-11-24: decisioni prese, applicato, pgTAP verdi)

T7 si divide in due giri (Tid, 2026-11-24): **T7a, gli indirizzi** (S3, S10, S16 seconda metà, S19, S48, S49 metà,
S50 senza la porta) e **T7b, i contatti e il catasto** (S8, S46, S11, S47, col pgTAP `create-soggetto-gestori.sql`).
Questa sezione è l'analisi di T7a, letta sul catalogo di dbdev il 2026-11-24 dopo l'apply del giro 3-bis. I
changeSet sono in §21.5. Sul ramo `origin/dev/backend-tid` si è guardato solo chi chiama gli oggetti, in sola lettura.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 26 oggetti, 2026-11-24):

| Guida o nota | Esito |
| --- | --- |
| [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) | **contraddetta su due punti**, decide Tid. R9 descrive come comportamento il blocco del titolare a cui la matrice nuova chiede un indirizzo («non si modifica più»): è la S48, D-T7a-1. R7 dice che con una via incompleta (un comune senza provincia) il «trova o crea» si ferma: è la S50, D-T7a-2. Per il resto è **indietro** dove il giro corregge: R3 (la forma di un elemento vuoto), R8 (la posizione) |
| nota `_indirizzi-obbligatori` | **contraddetta** con R9 (D-T7a-1): la tabella «Le strade» dichiara «INSERT e ogni UPDATE». È **indietro** sul livello del soggetto: «il ripiego vale come è scritto nella riga» non dice che il ripiego può essere un tipo che la natura vieta |
| nota `_indirizzo-libero-o-dettaglio` | **indietro**: dice che col dettaglio «comune, CAP, provincia e posizione li dice la via», e insieme che `trgfn_indirizzi_sync_geoloc` copia la posizione nella riga. Le due frasi non stanno insieme (S50, D-T7a-3) |
| nota `_tipo-indirizzo-ammesso` | **coerente**. Il suo «Quando cambia una matrice: nessuno rigiudica gli indirizzi già scritti» è il modello su cui la D-T7a-1 propone di allineare gli obbligatori |
| nota `_cambio-di-natura` | **coerente**: il cambio di natura rigiudica i ruoli, e il giro non lo tocca |
| [catasto-delle-istanze](../../guide/catasto-delle-istanze.md), [generazione-cliente](../../guide/generazione-cliente.md), [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md), [riclassificazione-vie](../../guide/riclassificazione-vie.md) | **coerenti**: nominano `indirizzi_dettaglio` per il legame col civico, che il giro non cambia |

Quattro orfani: `fn_indirizzi_con_obbligatori`, `fn_indirizzo_elemento`, `fn_search_indirizzi_dettaglio`,
`script.vw_indirizzo_completo`. Sono dettagli interni, non concetti del dominio: nessuna guida da scrivere. Il primo
e il terzo cambiano col giro (D-T7a-4, D-T7a-6).

### 21.1 Che cosa dice il catalogo, segnalazione per segnalazione

| # | Esito | Che cosa dice il catalogo |
| --- | --- | --- |
| S3 | **difetto, e più largo** | `vw_indirizzi_resolved_base` fa `LEFT JOIN script.vw_indirizzo_completo ic ON ic.id_comune = b.comune_id`, e la vista ha una riga per via. Un indirizzo libero della forma del catalogo esce una volta per ogni via del suo comune. C'è anche un secondo difetto: `cap` è `COALESCE(vidd.cap, ic.codice_postale)`, cioè il CAP di una via a caso del comune e non quello scelto (`b.codice_postale_id`). In un comune con più CAP la vista ne mostra uno sbagliato. Il join non serve a niente: comune, provincia e CAP sono già in `co_ai`, `pr_ai` e `cp_ai`. La correzione non cambia le colonne: si toglie `ic`, `cap` diventa `cp_ai.codice` e `provincia` diventa `pr_ai.sigla`. Le viste figlie (`_all`, `_ruolo`, `_soggetto`) e `script.fn_get_indirizzo` e `_by_ruolo` la seguono da sole |
| S16 (2ª metà) | **difetto** | `vw_indirizzi_dettaglio` fa un join interno con `script.vw_indirizzo_completo`, che a sua volta lo fa interno con `config.province`, e `config.comuni.provincia_id` è nullable. Il civico di una via di un comune senza provincia sparisce dalla vista, e con lui l'indirizzo che lo usa sparisce da `vw_indirizzi_resolved_base`, la cui riga resta senza testo. È la stessa radice di S50, D-T7a-2 |
| S50 (via) | **difetto, la radice è il modello** | `fn_build_indirizzo_normalizzato` legge `via_norm` da `vw_indirizzo_completo`. Quella vista chiede la provincia e il CAP, che per la via non servono: `via_norm` è toponimo più nome. Da `config.stradario` a `stradario_generale` e `toponomastica` le colonne sono tutte `NOT NULL`. Col comune senza provincia `via_norm` resta `NULL`, e dal «trova o crea» arriva `E_INDIRIZZO_VIA_NON_RISOLTA`. Da un INSERT diretto, o modificando il civico, arriva il `23502` grezzo. D-T7a-2 |
| S50 (forma) | **difetto** | `fn_indirizzo_elemento_dettaglio` decide la forma dal solo testo: con `indirizzo_libero` vuoto o assente, e senza `indirizzo_dettaglio_id`, chiama `fn_create_indirizzo` con tutto `NULL`. Questa scrive `config.stradario_generale` con `toponomastica_id NULL`, e la scrittura cade sul `NOT NULL` di una tabella di configurazione. Così non si arriva mai al guard della forma libera, che darebbe `E_INDIRIZZO_LIBERO_INCOMPLETO` sul campo giusto. Il COMMENT dice «non valida i campi di una via nuova: pre-check del backend», cioè una regola lasciata al BE. D-T7a-5 |
| S50 (posizione) | **difetto di modello** | Su `indirizzi` e `indirizzi_soggetti`, `trgfn_indirizzi_base_normalize` svuota la posizione quando c'è il dettaglio, e subito dopo `trgfn_indirizzi_sync_geoloc` ci ricopia `civic_geoloc`. La copia non segue il civico: se `civic_geoloc` cambia, la riga resta con quella vecchia. Il lettore la usa solo come ultimo ripiego (`COALESCE(vidd.civic_geoloc, vidd.street_geoloc, b.geoloc)`), quindi la copia è una seconda sede della posizione che nessuno legge per prima. Nella storia non c'è una decisione (`refactor-indirizzi-conti-utility`: «verifica sola»). D-T7a-3 |
| S48 (requisito nuovo) | **comportamento dichiarato, cambio di modello** | I due trigger dei titolari (`trg_soggetti_def_guard_indirizzi_required_aft_ins_upd`, `trg_soggetti_ruoli_def_guard_indirizzi_required_aft_ins_upd`) sono `AFTER INSERT OR UPDATE`, senza `OF` né `WHEN`. Quando una riga di matrice diventa obbligatoria, chi esiste già non si scrive più su nessuna colonna. Lo stesso vale dal lato degli indirizzi: i due guard di `indirizzi` e `indirizzi_soggetti` rigiudicano **tutto** il titolare, quindi su un titolare incompleto da prima non si cancella nemmeno un indirizzo che nessuno chiede. Il tipo di ruolo e il soggetto del ruolo sono bloccati dal giro 3, quindi per il ruolo non resta nessuna colonna che cambi il requisito. D-T7a-1 |
| S48 (ripiego del soggetto) | **difetto** | `fn_indirizzi_obbligatori_mancanti_soggetto` conta il ripiego senza chiedersi se la natura lo ammette (sul ruolo `fn_indirizzi_obbligatori_ruolo` lo fa). Il rifiuto può quindi proporre un ripiego che il guard del tipo non lascia scrivere |
| S48 (copia degli obbligatori) | **difetto** | `fn_indirizzi_con_obbligatori` cerca nell'elenco solo il tipo e ignora il ripiego. Se l'elenco ha il ripiego, nasce comunque la copia del tipo, cioè un indirizzo che nessuno ha chiesto. Le due madri plurali scartano poi solo i tipi già sul titolare, non i ripieghi. D-T7a-4 |
| S48 (le sedi) | **difetto, regola del 2** | Sul soggetto «obbligatorio per la natura» si calcola in sette posti, con tre varianti. In `fn_crea_indirizzi_soggetto`, `fn_indirizzi_obbligatori_mancanti_soggetto` e i due picker (`_natura`, `_soggetto`) si usa `obbligatorio` più il predicato con la finestra. In `dbops.fn_pgtap_crea_soggetto_pf`, `_pg` e `fn_provisiona_dati_di_sviluppo` si usa `attivo AND obbligatorio`, cioè senza la finestra e senza il predicato. Il ruolo ha la sua sede (`fn_tipo_indirizzo_obbligatorio_per_ruolo`); il soggetto no. D-T7a-4 |
| S48 (`tx_id`) | **difetto minore** | `trgfn_indirizzi_guard_obbligatori_ruolo` e `trgfn_indirizzi_soggetti_guard_obbligatori_soggetto` passano `NULL::uuid` al guard: il rifiuto si logga senza la transazione. Va passato `OLD.tx_id`. Le due funzioni guardano dal corpo se il tipo o il titolare sono cambiati: un `WHEN` sul trigger eviterebbe l'evento differito a ogni UPDATE. Il `WHEN` è DDL su un trigger, e si scrive in `00_schema` |
| S49 (tipo per id) | **difetto** | `fn_indirizzo_elemento` prende `tipo_indirizzo_id` così com'è. Un id che non esiste passa, e lo rifiuta poi la FK (⚠️ corretto dalla prova, §21.4: lo rifiuta il guard del tipo, col motivo sbagliato `E_TIPO_INDIRIZZO_TIPO_SOGGETTO_NON_PERMESSO`). Con id e codice insieme vince l'id e il codice non si confronta. Un id non numerico dà il `22P02` del cast. Tutti e tre i casi devono dare `E_TIPO_INDIRIZZO_NON_TROVATO` sul campo |
| S49 (`bigint`/`integer`) | **difetto, la radice è una colonna** | `config.tipi_ruolo_tipi_indirizzo.tipo_ruolo_id` è `bigint` e punta a `config.tipi_ruoli.id`, che è `integer`. Le firme la seguono: `fn_tipo_indirizzo_ammesso_per_ruolo(bigint, …)`, mentre `fn_check_tipo_indirizzo_ruolo_su_contesto`, `fn_indirizzi_obbligatori_ruolo` e gli altri hanno `integer`. Fatto nuovo: la stessa tabella ha **due FK identiche** su `tipo_ruolo_id` (`fk_tipi_ruoli_tipi_indirizzo_ruolo`, `fk_tipi_ruolo_tipi_indirizzo_tipo_ruolo`). Nel catalogo di `anagrafiche` e `config` è l'unico doppione. D-T7a-7 |
| S19 | **difetto** | Le FK di `indirizzi` verso `config.comuni`, `codici_postali` e `stati` sono `ON DELETE SET NULL`, quelle di `indirizzi_soggetti` non hanno azione. Non è solo una divergenza fra gemelle: il `SET NULL` è un UPDATE che passa dai trigger della riga. Togliere il comune fa rifiutare la cancellazione dal guard della forma, con un errore che parla dell'indirizzo; togliere lo stato fa scrivere a `trgfn_indirizzi_base_normalize` lo **stato proposto**, e l'indirizzo cambia paese senza che nessuno l'abbia chiesto. ⚠️ Precisato dalla prova (§21.4): col proposto di oggi la cancellazione è rifiutata dal guard della forma; il cambio silenzioso avviene con un proposto senza catalogo. Proposta: nessuna azione anche su `indirizzi`, come la gemella. Un comune in uso non si cancella, si spegne |
| S10 | **la funzione non ha chiamanti** | `fn_search_indirizzi_dettaglio` non la chiama nessuno, né a DB (`pg_proc`) né sul ramo del BE, che cerca i civici leggendo `vw_indirizzi_dettaglio` (`indirizzi_repository.py`, righe 85 e 108). I difetti letti ci sono: estensione, palazzina, scala, piano e interno si confrontano grezzi con valori salvati in maiuscolo e col `/`, c'è un `RAISE` diretto e `p_limit` non ha tetto. Ma una ricerca che nessuno usa, accanto a quella del BE, è una copia. D-T7a-6 |

**Fatto nuovo, S-T7a-a.** `anagrafiche.fn_create_indirizzo`, chiamata anche dal BE (`indirizzi_repository.py`, riga
191), sul ramo «via nuova» scrive lo stradario con `ON CONFLICT … DO UPDATE SET comune_id = EXCLUDED.comune_id`
anche quando la via esiste già. Dal giro 1 (Q7) lo storico di `config.stradario` è continuo, e
`script.trgfn_storico_generic` non scarta un UPDATE che non cambia niente. Ritrovare una via esistente lascia quindi
una versione di storico della via a ogni indirizzo creato. Lo stesso `ON CONFLICT` su `stradario_generale` riscrive
`descrizione` col suo valore. Correzione: `DO NOTHING` più la rilettura per chiave, oppure prima la ricerca e poi
l'INSERT, come il «trova o crea» del civico. Si prova col pgTAP: la seconda chiamata con la stessa via non aggiunge
versioni.

### 21.2 Le decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-T7a-1 | **Un requisito nuovo blocca chi esiste?** Oggi sì: ogni scrittura del titolare rigiudica tutto (R9). È un cambio di modello: la guida e la nota lo dichiarano | **No, come per i tipi ammessi**: una matrice che cambia vale per le scritture che toccano il requisito, non per tutte. (a) Il soggetto si giudica all'INSERT e al cambio di natura (`UPDATE OF tipo_soggetto_dettaglio_id` più `WHEN`); il ruolo all'INSERT, perché tipo e soggetto sono bloccati. (b) Dal lato degli indirizzi si giudica solo la riga che esce: chi cancella un indirizzo, o ne cambia il tipo, non può togliere il **solo** indirizzo che soddisfa una riga obbligatoria. Un titolare incompleto per una matrice nuova resta modificabile, e il form lo vede da `fn_indirizzi_obbligatori_mancanti_*`, che c'è già. Argomento sul modello: la stessa matrice ha due regole, «ammesso» e «obbligatorio», che oggi rispondono in modo diverso allo stesso cambio. Si riscrivono R9 e la nota |
| D-T7a-2 | **Una via di un comune senza provincia si usa?** Oggi no, e la guida lo dice (R7). Il modello però ammette `comuni.provincia_id NULL` | **Sì**: `via_norm` si legge da stradario, stradario generale e toponomastica, tutte colonne `NOT NULL`, e non più da `vw_indirizzo_completo`. `vw_indirizzi_dettaglio` va in `LEFT JOIN` sulla provincia. Una via c'è finché c'è la sua riga: «via non risolta» resta solo per uno `stradario_id` che non esiste, e lo dice già il «trova o crea» (`E_CODICE`). `E_INDIRIZZO_VIA_NON_RISOLTA` diventa obsoleto (⚠️ superato: decisa nella forma nuova, «Esito» qui sotto). Con **no**, invece, la regola va nel guard del civico (`trgfn_indirizzi_dettaglio_guard_chiave`), su ogni strada, e la vista va comunque in `LEFT JOIN`, perché una provincia si può togliere dopo |
| D-T7a-3 | **La posizione di un indirizzo col dettaglio** | Resta `NULL`, come comune e CAP: la dice il civico. Si ritira `trgfn_indirizzi_sync_geoloc`, con i suoi due trigger, e le righe di oggi si portano a `NULL` nello stesso giro. I lettori leggono già il civico per primo |
| D-T7a-4 | **Gli obbligatori del soggetto: una sede** | Un BB `anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(natura, tipo, giorno)`, gemello di quello del ruolo, letto dalle sette sedi, comprese le tre degli strumenti di sviluppo e pgTAP. Il ripiego del soggetto conta solo se la natura lo ammette. `fn_indirizzi_con_obbligatori` riceve, oltre al tipo, il ripiego di ciascuna riga, e non copia un tipo il cui ripiego è già nell'elenco o sul titolare. Le copie si ritirano nello stesso giro |
| D-T7a-5 | **Un elemento senza forma** | La forma la decide il DB dalle chiavi: un elemento senza dettaglio e senza via è libero, e lo giudica il guard della forma (`E_INDIRIZZO_LIBERO_INCOMPLETO`, campo `indirizzo_libero`). Una via nuova incompleta (manca la toponomastica, la descrizione, il comune o il CAP) ha un codice, con il campo che manca. Il «pre-check del backend» esce dal COMMENT, perché una regola del dato non si lascia al BE |
| D-T7a-6 | **`fn_search_indirizzi_dettaglio`** | Si ritira (`DROP`), con la sua pagina `manual/`: non la chiama nessuno, e la ricerca vive nel BE. Se Tid la vuole come sede della ricerca dei civici, l'alternativa è correggerla (confronto sui valori normalizzati da `fn_build_indirizzo_normalizzato`, `fn_log_and_raise_error`, un tetto a `p_limit`) e chiedere al BE di passarci. Quella però è una richiesta di sviluppo, non una correzione |
| D-T7a-7 | **Il tipo di ruolo `bigint`** | `config.tipi_ruolo_tipi_indirizzo.tipo_ruolo_id` diventa `integer`, come la colonna a cui punta, e la FK doppia si toglie. `fn_tipo_indirizzo_ammesso_per_ruolo` cambia firma (§5f di `linee-guida-sql`: `DROP`, `CREATE`, `GRANT`, e i chiamanti `BEGIN ATOMIC` da ricreare). Il BE non la chiama. In alternativa va in T11, la forma |

**Esito del 2026-11-24.** Tutte decise da Tid: D-T7a-3 … D-T7a-7 come proposte, D-T7a-1 come proposta, D-T7a-2 nella forma nuova qui sotto. Su D-T7a-1 e D-T7a-2 Tid ha chiesto chi
ha ragione, la guida o la correzione. La risposta l'ha data la storia delle decisioni:

* **D-T7a-1: la guida fotografa il codice, non registra una decisione.** I due montaggi `AFTER INSERT OR UPDATE`
  nascono il 2025-12-21 (`a860ccc7d8`, i primi indirizzi del soggetto). `brief-db-fornitore-privato-indirizzi`
  (2026-11-16) li ha lasciati com'erano («nessun DDL sui montaggi»), e la frase di R9 «non si modifica più» l'ha
  scritta il giro 0c (2026-11-22) leggendo il corpo. Nessuno ha mai scelto che il blocco scatti su qualunque
  colonna. La proposta resta, e non revoca nessuna decisione. È però una **garanzia ritirata**, e il giro avrà la sua
  sezione: oggi la garanzia è solo apparente, perché un titolare che nessuno riscrive resta incompleto lo stesso.
* **D-T7a-2: la guida ha ragione, e la proposta si ritira.** R7 registra la **D4 di Tid del 2026-10-25**
  ([brief-db-unicita-civico-indirizzi-dettaglio](../work-done/2026/brief-db-unicita-civico-indirizzi-dettaglio.md)
  §D4): su una via che non si risolve si dà un errore. Quel brief ha anche trovato che
  `config.trgfn_comuni_protect_update` blocca il cambio di provincia di un comune che lo stradario usa. Quindi una
  via non perde la provincia dopo che ha dei civici, e S16 (il civico che sparisce dalla vista) non si produce con le
  scritture che passano dai trigger. Resta il solo difetto vero di S50: il codice arriva dal «trova o crea», mentre
  un INSERT diretto, o la modifica di un civico, danno il `23502`. **Proposta nuova:** il controllo «via non risolta»
  va nel guard del civico (`trgfn_indirizzi_dettaglio_guard_chiave`), su ogni strada, con lo stesso codice
  `E_INDIRIZZO_VIA_NON_RISOLTA`. `vw_indirizzi_dettaglio` non cambia, e S16 seconda metà si chiude come «non si
  costruisce senza saltare i trigger». Argomento sul modello: lo stradario è il catalogo italiano (gli indirizzi
  esteri usano la forma libera estera), e un indirizzo italiano senza la sigla della provincia non è completo per i
  documenti.

S3, S19, S49 (tipo per id), il `tx_id` di S48 e S-T7a-a sono correzioni senza scelta: entrano nel giro qualunque
cosa decida Tid sul resto.

### 21.3 Il piano del giro, dopo le decisioni

* **pgTAP rosso prima**, uno per caso costruito, come app dove si può:
  * l'indirizzo libero di catalogo in un comune con due vie e due CAP (S3);
  * il comune senza provincia: il civico, la vista e l'indirizzo (S16, S50);
  * l'elemento vuoto (S50);
  * la posizione del civico che cambia (S50);
  * la matrice che diventa obbligatoria su un titolare che esiste, che poi si scrive su un'altra colonna e da cui si
    cancella un indirizzo non richiesto (S48);
  * il ripiego vietato dalla natura e il ripiego nell'elenco (S48);
  * id inesistente, non numerico, e id e codice discordi (S49);
  * il comune e lo stato cancellati sotto un indirizzo di ruolo (S19);
  * la via ritrovata due volte, senza versioni nuove (S-T7a-a).
* **Le letture da fare prima di scrivere**: `linee-guida-trigger.md` per intero; di `linee-guida-sql` le §5, 5c, 5f,
  5g, 6, 7f e 11.5, e la §8.7 per la FK tolta.
* **Ricadute sul BE**: in un passaggio solo, a giro applicato, §21.7 (la garanzia ritirata: §21.6).

### 21.4 Il pgTAP rosso (2026-11-24, prima dei changeSet)

Due file nuovi in `db/pgtap/anagrafiche/`, scritti per girare come app. Si costruiscono il mondo: comune, CAP, vie,
stato, tipi d'indirizzo e righe di matrice nascono nel test (le tabelle di `config` hanno id identity e l'app le
scrive). Dal seed si leggono solo una provincia, una toponomastica, la natura `PR` e il tipo di ruolo `CL` dei builder.

| File | Esito senza il giro | I verdi, e perché sono verdi |
| --- | --- | --- |
| `test-indirizzi-viste-forma-e-vincoli-v1` (25) | 20 rossi | 10 (il «trova o crea» dà già il codice), 11 (la premessa di S16), 16 (la vista legge già il civico per primo), 20 (il solo codice), 23 (la seconda chiamata passa già): sono controlli |
| `test-indirizzi-obbligatori-requisito-nuovo-v1` (11) | 8 rossi | 5 (l'unico indirizzo obbligatorio non si cancella), 10 e 11 (la copia scrive il ripiego e copia il tipo il cui ripiego è vietato): sono controlli |

Corsa: `scripts/prova_changeset.py` sullo scratch, da owner e in `ROLLBACK`. Il changeSet `20261123-68`, già
applicato e idempotente, fa solo da veicolo: le corse con e senza sono uguali, e sono lo stato di oggi. Il verde
della corsa come app è di Tid, dopo l'apply.

**Ogni rosso è sul suo motivo**, letto asserzione per asserzione:
* S3: due righe per l'indirizzo, coi CAP `T7A1…` e `T7A2…`;
* S50: `23502` sull'INSERT diretto del civico, sull'elemento vuoto, su quello col solo tipo e sulla via senza
  toponomastica; la posizione copiata nella riga;
* S49: il `22P02` sull'id non numerico; id e codice discordi passano, e scrivono il tipo dell'id;
* S19: i tre `confdeltype = n` (`SET NULL`);
* S-T7a-a: la via riscritta (il `ctid` cambia) e **due** versioni di storico per una sola chiamata, la versione
  iniziale e quella finale;
* D-T7a-1: `E_INDIRIZZO_OBBLIGATORIO_MANCANTE_TIPO_SOGGETTO` sulla scrittura del soggetto e sulla cancellazione di un
  indirizzo non chiesto; `E_INDIRIZZO_OBBLIGATORIO_MANCANTE` sulle stesse due strade del ruolo;
* D-T7a-4: il ripiego vietato proposto (l'id di `tf`), la copia del tipo con il ripiego già nell'elenco, e le sette
  sedi elencate per nome.

**Due correzioni all'analisi di §21.1, trovate dalla prova:**
* **S49, l'id che non esiste.** Non lo rifiuta la FK: lo rifiuta prima il guard del tipo, con
  `E_TIPO_INDIRIZZO_TIPO_SOGGETTO_NON_PERMESSO`, perché un tipo che non c'è non è nella matrice. L'errore è quindi un
  motivo sbagliato («la natura non lo ammette»), non un errore tecnico. La correzione non cambia.
* **S19, lo stato cancellato.** Con lo stato proposto di oggi (l'Italia, col catalogo) il `SET NULL` non cambia paese
  in silenzio. `trgfn_indirizzi_base_normalize` scrive l'Italia, il guard della forma chiede il comune, e la
  cancellazione è rifiutata con `E_INDIRIZZO_LIBERO_INCOMPLETO`, un errore che parla dell'indirizzo. Il cambio
  silenzioso avviene quando lo stato proposto ammette la forma della riga, cioè un proposto senza catalogo, che il
  parametro consente. La correzione non cambia.

**Le scelte fatte scrivendo** (da confermare col changeSet): due codici nuovi, `DATO_ERRATO`, entrambi col campo nel
contesto. `E_INDIRIZZO_VIA_NUOVA_INCOMPLETA` è la via nuova a cui manca la toponomastica, la descrizione, il comune o
il CAP (D-T7a-5). `E_TIPO_INDIRIZZO_DISCORDE` è il caso in cui id e codice dicono due tipi (S49).

**I pgTAP esistenti che il giro tocca**, da adeguare con i changeSet:
* `create-gestore-indirizzo-res-domfisc.sql` chiama `fn_search_indirizzi_dettaglio` (righe 191-222): esce
  l'asserzione, o la ritrova con `fn_get_or_create_indirizzo_dettaglio`;
* `test-check-tipo-indirizzo-v1`, `test-fornitore-privato-indirizzi-v1`: `fn_tipo_indirizzo_ammesso_per_ruolo` cambia
  firma;
* `test-indirizzi-obbligatori-ripiego-e-cancellazione-v1`, asserzione 3, legge gli eventi dei constraint trigger;
  `create-cliente.sql` e `test-indirizzo-obbligatorio-mancante-frase-v1` nominano i guard dei titolari;
* `test-indirizzi-singolare-e-plurale-v1`: `fn_indirizzi_con_obbligatori` cambia firma;
* sei file nominano `tipi_ruolo_tipi_indirizzo.tipo_ruolo_id` (`test-fn-crea-fornitore-v1`,
  `test-tipi-indirizzo-proponibili-v1`, `test-check-tipo-indirizzo-v1`, `test-fn-crea-indirizzi-ruolo-v1`,
  `test-fornitore-privato-indirizzi-v1`, `test-indirizzo-obbligatorio-mancante-frase-v1`): si rileggono per i cast.

### 21.5 Che cosa è scritto (2026-11-24: provato sullo scratch, applicato, pgTAP verdi come app)

| ChangeSet | Che cosa | Decisione |
| --- | --- | --- |
| `00_schema/config/20261123-74-alter-tipi-ruolo-tipi-indirizzo-tipo-ruolo-integer` | la catena `BEGIN ATOMIC` tolta, la FK doppia tolta, `tipo_ruolo_id` integer | D-T7a-7 |
| `00_schema/anagrafiche/20261123-75-update-fk-indirizzi-geografiche-senza-azione` | le tre FK di `indirizzi` senza `SET NULL` | S19 |
| `20_code/anagrafiche/20261123-76-recreate-catena-tipo-indirizzo-ruolo-tipo-integer` | le sette funzioni della catena, coi corpi di prima | D-T7a-7 |
| `20_code/anagrafiche/20261123-77-create-fn-tipo-indirizzo-obbligatorio-per-natura` | la sede unica di «obbligatorio per la natura» | D-T7a-4 |
| `-78` `fn_indirizzi_obbligatori_mancanti_soggetto` | la sede, e il ripiego solo se la natura lo ammette | D-T7a-4 |
| `-79` i picker `fn_tipi_indirizzo_proponibili_natura` e `_soggetto` | la colonna obbligatorio dalla sede | D-T7a-4 |
| `-80` `fn_crea_indirizzi_soggetto`, `-81` `fn_crea_indirizzi_ruolo` | si copiano solo gli obbligatori che mancano, non un tipo il cui ripiego c'è già | D-T7a-4 |
| `20_code/dbops/-82`, `-83` i builder pgTAP PF e PG; `-84` `fn_provisiona_dati_di_sviluppo` | la sede, con la finestra di validità | D-T7a-4 |
| `-85` i due guard degli obbligatori e i due trigger degli indirizzi | il tipo che esce, in coda (`DEFAULT NULL`); `OLD.tx_id` al log | D-T7a-1, S48 |
| `-86` i trigger dei titolari | soggetto all'`INSERT` e al cambio di natura (`WHEN`), ruolo all'`INSERT` | D-T7a-1 |
| `-87` `trgfn_indirizzi_dettaglio_guard_chiave` | `E_INDIRIZZO_VIA_NON_RISOLTA` su ogni strada | D-T7a-2 |
| `-88` `fn_indirizzo_elemento` | il tipo per id verificato; id e codice discordi `E_TIPO_INDIRIZZO_DISCORDE` | S49 |
| `-89` `fn_indirizzo_elemento_dettaglio` | senza chiavi di una via l'elemento è libero | D-T7a-5 |
| `-90` `fn_create_indirizzo` | la via nuova validata (`E_INDIRIZZO_VIA_NUOVA_INCOMPLETA`); la via esistente ritrovata senza riscriverla; firma ri-ancorata con `%TYPE` | D-T7a-5, S-T7a-a |
| `-91` `vw_indirizzi_resolved_base` | senza il join per via: una riga, col CAP scelto | S3 |
| `-92` ritiro di `fn_search_indirizzi_dettaglio` | | D-T7a-6 |
| `-93` ritiro di `trgfn_indirizzi_sync_geoloc` e dei suoi montaggi | | D-T7a-3 |
| `80_data/changelog/20261123-94-bonifica-indirizzi-geoloc-col-dettaglio` | la posizione copiata tolta dalle righe col dettaglio, a trigger sospesi | D-T7a-3 |

Con due righe nuove in `codici_errore.csv` e `messaggi_errore.csv` (id 1537, 1538) e la nota di
`E_INDIRIZZO_VIA_NON_RISOLTA` aggiornata.

**Le scelte fatte scrivendo:**
* il `CHECK` di rete «col dettaglio, niente posizione» non c'è. Su un database esistente partirebbe prima che -93
  tolga la copia, e la regola la tiene già `trgfn_indirizzi_base_normalize`. La prova è il pgTAP (15);
* in -90 `descrizione_breve` (varchar 50) prende i primi 50 caratteri della descrizione: prima la prendeva intera, e
  una via nuova dal nome lungo cadeva su un `22001`;
* ⚠️ -74 toglie le funzioni con le firme a tipi nudi. È applicato su dbdev dalle 19:14, e ancorarlo ora ne
  cambierebbe il checksum. Le firme sono quelle esatte del catalogo: resta così.

**La prova** (`scripts/prova_changeset.py`, scratch `zeroerp_ruoli`, i 21 changeSet insieme, da owner):
* `test-indirizzi-viste-forma-e-vincoli-v1`: 25/25 (senza: 5); `test-indirizzi-obbligatori-requisito-nuovo-v1`:
  11/11 (senza: 3);
* i 96 file che nominano gli oggetti del giro, più `dbops/test-riferimenti-morti-v1`, in due corse (la prima si è
  fermata su `script/test-fn-disdetta-cliente`): uguali prima e dopo, salvo i cinque adeguati qui sotto, ora verdi;
* `script/test-catalogo-messaggi-errore-completo` (2) è rosso nella prova, perché i due codici nuovi stanno nei CSV,
  che la prova non carica. Si rilegge dopo l'apply;
* non provati dallo strumento: `test-soggetti-indirizzi-required` e `test-soggetti-ruoli-indirizzi-required` (più
  transazioni nello stesso file) e `script/test-fn-disdetta-cliente` (non apre con `BEGIN;`, un difetto suo). I
  primi due provano l'`INSERT`, che resta giudicato. La corsa come app è di Tid.

**I pgTAP adeguati** (scritti sul contratto di prima):
* `test-fornitore-privato-indirizzi-v1` (2) e `test-check-tipo-indirizzo-v1` (4): le plurali leggono le sedi (il
  requisito, i mancanti), non più il building block per riga;
* `test-indirizzi-obbligatori-mancanti-v1` e `test-indirizzi-obbligatori-ripiego-e-cancellazione-v1`: la firma a tre
  argomenti dei guard;
* `test-indirizzo-obbligatorio-mancante-frase-v1`: chiamava il guard con un `UPDATE` che riscriveva lo stesso valore,
  cioè il comportamento che D-T7a-1 ritira. Ora chiama il guard, la sede della frase;
* `create-gestore-indirizzo-res-domfisc`: il civico si ritrova col «trova o crea» e dalla vista della ricerca.

**Guide verificate dopo il giro** (`scripts/guide_coinvolte.py` sui file del giro, 2026-11-24):
* aggiornate nello stesso giro: [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) (R3, R7, R8, R9,
  la tabella dei trigger, i test), le note `_indirizzi-obbligatori` (le strade, il ripiego del soggetto, la sede
  della natura) e `_indirizzo-libero-o-dettaglio` (la posizione, la forma dell'elemento, la via non risolta);
* **coerenti**: [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) (al COMMIT si giudicano
  gli obbligatori del soggetto nato, che resta vero), le note `_cambio-di-natura` (il cambio di natura resta
  giudicato) e `_tipo-indirizzo-ammesso` (il modello su cui D-T7a-1 si allinea);
* le altre 33 nominano oggetti che il giro cita solo nei corpi ricopiati (provisioning, builder): nessun
  comportamento che descrivono cambia.

**La documentazione** (2026-11-24): 25 pagine `manual/` aggiornate, una nuova
(`fn_tipo_indirizzo_obbligatorio_per_natura`), due tolte (`fn_search_indirizzi_dettaglio`,
`trgfn_indirizzi_sync_geoloc`). La doc auto-generata è rigenerata da Tid dopo l'apply (2026-11-24): le schede
delle due funzioni tolte non ci sono più, e c'è quella della funzione nuova. Restano fuori standard, toccate al minimo, `script/manual/fn_search_stradario` e
`config/manual/tipi_ruolo_tipi_indirizzo` (pagine vecchio stile): sono del giro dei metadati (§8).

### 21.6 Garanzie ritirate

| Oggetto | La proprietà che i lettori davano per scontata | I lettori lato DB |
| --- | --- | --- |
| I trigger dei titolari (-86) | «Un titolare scritto ha i suoi indirizzi obbligatori» | `script.fn_snapshot_indirizzo` e `_soggetto` ricevono l'id dell'indirizzo e rifiutano da sé quello che manca: non ne dipendono. `script.fn_get_search_detail` ha il suo ripiego (`COALESCE`): non ne dipende. Il test della frase ne dipendeva, ed è adeguato (§21.5). La proprietà non valeva nemmeno prima per un titolare nato prima della riga e mai riscritto |
| `trgfn_indirizzi_sync_geoloc` (-93) | «Una riga col dettaglio ha in `geoloc` la posizione del civico» | nessun lettore legge la colonna: `vw_indirizzi_resolved_base` e da lei `script.fn_get_indirizzo` e `_by_ruolo` leggono il civico per primo, e il ripiego sulla riga resta per la forma libera |

### 21.7 Il passaggio al BE (✅ fatto, 2026-11-26, PR #257; esito: §26.1)

Letto sul ramo `origin/dev/backend-tid` in sola lettura. Chi cambia per primo: il DB. Nessuna voce rompe ciò che il BE
fa oggi, salvo dove è detto.

1. **Censire i lettori di `anagrafiche.soggetti` e `anagrafiche.soggetti_ruoli` che contano su «un titolare scritto
   ha i suoi indirizzi obbligatori»** (§21.6). Da oggi un titolare a cui una riga di matrice nata dopo chiede un
   indirizzo resta scrivibile, e il rifiuto `E_INDIRIZZO_OBBLIGATORIO_MANCANTE*` arriva solo alla nascita, al
   cambio di natura e quando esce l'unico indirizzo che una riga chiedeva. Il form può mostrare i mancanti da
   `fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli`, che il BE legge già per il cambio di natura.
2. **Codici nuovi**, col campo nel contesto: `E_INDIRIZZO_VIA_NUOVA_INCOMPLETA` (campo `toponomastica_id`,
   `descrizione_via`, `comune_id` o `codice_postale_id`) e `E_TIPO_INDIRIZZO_DISCORDE` (campo
   `tipo_indirizzo_codice_interno`). `E_TIPO_INDIRIZZO_NON_TROVATO` può arrivare ora anche col campo
   `tipo_indirizzo_id`.
3. **`anagrafiche.fn_create_indirizzo`** (`backend/apps/anagrafiche/db/indirizzi_repository.py`, riga 191) valida la
   via nuova da sé. Il «controllo preventivo del service», se c'è, è ora una seconda sede della stessa regola: si
   può togliere. Censire i pre-check della via nuova nel service.
4. **Un elemento d'indirizzo senza via e senza testo** ora arriva come `E_INDIRIZZO_LIBERO_INCOMPLETO` sul campo
   `indirizzo_libero`, non più come errore tecnico.
5. **`anagrafiche.fn_search_indirizzi_dettaglio` non c'è più**. Il BE non la chiama: niente da cambiare.
6. **La colonna `geoloc`** di `indirizzi` e `indirizzi_soggetti` è `NULL` per un indirizzo col dettaglio. Il BE non la
   legge (nessun `geoloc` in `backend/` né in `frontend/src`): niente da cambiare.

**Esito del passaggio (sessione BE/FE, `dev/backend-tid`, 2026-11-26; da committare).**

* **1** censita: nel BE i mancanti li leggono solo `soggetti_repository` e `soggetti_service`, per il cambio di
  natura. Nessun lettore dà per scontato che un titolare scritto abbia i suoi indirizzi obbligatori. Il
  censimento è fatto per nome (`fn_indirizzi_obbligatori_mancanti*`, `indirizzi_obbligatori`).
* **2** e **4**: i codici sono già dichiarati, con policy e ripiego; nessun pre-check del BE li anticipava.
* **3** fatta: `richiedi_via` di `geo_service` era la seconda sede della via nuova, senza il campo. Decideva anche
  «via nuova» dove il DB decide «indirizzo libero» (un elemento senza via e senza testo). Ora è
  `richiedi_id_via_positivi` e tiene il solo contratto degli id: `stradario_id`, `toponomastica_id`, `comune_id` e
  `codice_postale_id`, se ci sono, sono interi positivi, perché un id ≤ 0 arriverebbe al DB come FK violata (ok Tid,
  2026-11-26). Lo chiamano `crea_dettaglio_indirizzo` e `indirizzo_per_madre`. Il catalogo BB è aggiornato, l'indice
  rigenerato. Presidio nuovo sul DB vero: `test_indirizzo_via_nuova_db` (il campo che manca, uno per volta).
* **5** e **6**: niente da cambiare.
* Verifica (`/verifica`, 2026-11-26): erano rimasti alla regola di prima i manuali
  `anagrafiche/manual/api_indirizzi.md` (errori del POST: la via nuova incompleta come `E_ANAG_VALIDAZIONE`) e
  `api_indirizzi_ruolo.md` (errori e nota sulla forma: «senza libero né dettaglio vale la via da risolvere», dove il DB
  decide «libero»), e il commento di `GeoService.create_indirizzo`. Allineati. **Guide verificate**:
  `gestione-degli-indirizzi` R3 **coerente** col codice.
* Rosso già presente, che il giro non tocca: `test_creazioni_dalle_madri_db.test_gli_obbligatori_copiati_dal_primo`
  (`FATT` non copiato) è rosso anche su HEAD `7a61ed514`, provato in un worktree separato il 2026-11-26. Da
  vagliare lato DB: la copia degli obbligatori della madre plurale.

  **Vaglio del DB (2026-11-27): il DB è giusto, il test è rimasto indietro rispetto a D-T7a-4.** La natura PF
  privato (`tipo_soggetto_dettaglio` 1) chiede `RES`, `DOMFISC` e `FATT`, e `FATT` ha come ripiego `DOMFISC` (seed
  `tipi_soggetto_dettaglio_tipi_indirizzo`). Il test scrive il primo obbligatorio in ordine di codice, cioè `DOMFISC`, e
  si aspetta tutti e tre. Dal giro 4 (`20261123-80`, D-T7a-4) `fn_crea_indirizzi_soggetto` non copia un obbligatorio
  il cui ripiego è già nell'elenco: nascono `DOMFISC` e `RES`, e il guard differito è soddisfatto perché `DOMFISC`
  copre `FATT`. [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) §R9 («la copia degli
  obbligatori … non un tipo di cui il titolare, o l'elenco che si sta salvando, ha già il ripiego»): **coerente** col
  codice. Corretto nello stesso giro il `manual/` di `fn_indirizzi_con_obbligatori`, che diceva ancora «il ripiego non
  ferma la copia».

  **Richiesta al team BE/FE** (non aspetta niente dal DB): `test_gli_obbligatori_copiati_dal_primo` in
  `backend/apps/anagrafiche/tests/db/test_creazioni_dalle_madri_db.py` si aspetta gli obbligatori **meno quelli
  coperti dal ripiego dell'elenco**. Il ripiego si legge dalla matrice (`fallback_tipo_indirizzo_id` di
  `config.tipi_soggetto_dettaglio_tipi_indirizzo`, insieme a `obbligatorio` nella query di `_tipo_pf_con_obbligatori`),
  non si scrive a mano: un seed diverso cambierebbe il primo e il ripiego. Un secondo caso utile, con un primo che non è
  il ripiego di nessuno, prova che la copia c'è ancora. Gli altri test della classe che costruiscono l'atteso dagli
  obbligatori senza il ripiego li trova la ricerca (`grep -rn "_tipo_pf_con_obbligatori\|obbligatorio" backend/apps/anagrafiche/tests`),
  non questo elenco.

## 22. Giro 5 — T7b, i contatti e il catasto (2026-11-25: decisioni prese, scritto e provato sullo scratch)

Il perimetro è S8, S46, S11, S47 e il pgTAP `create-soggetto-gestori.sql` (§21, testa). **Il confine con T6** è
quello proposto e accettato da Tid il 2026-11-25: T7b tiene la regola del contatto predefinito e la lettura;
restano a T6 il contatto obbligatorio (`trgfn_soggetti_guard_soggetto_contatti`, «almeno un contatto», S45 e la
riga di S8 che lo nomina), il puntatore `soggetti.default_contatto_id` (che non si svuota mai e che a ogni scrittura
riscrive il soggetto) e l'ultimo contatto cancellato. I numeri dei changeSet partono da `20261125-36` (Tid,
2026-11-25). Analisi letta sul catalogo di dbdev il 2026-11-25; sul ramo `origin/dev/backend-tid` si è guardato
solo chi chiama, in sola lettura.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 15 oggetti, 2026-11-25; nessun orfano):

| Guida o nota | Esito |
| --- | --- |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md) | **contraddetta su tre punti**, decide Tid: «la chiave è il soggetto più il contesto» (D-T7b-1), «che cosa la regola non fa» (D-T7b-2), il contatto con l'istanza senza ruolo ammesso (D-T7b-3). **Indietro** su `fn_get_contatti` senza reparto (D-T7b-4) e sull'ordine di `fn_get_contatto_default` fra tipi diversi |
| nota `_contatto-predefinito` | **contraddetta** con D-T7b-1 e D-T7b-2: è la stessa regola della guida, scritta dal giro 0c leggendo il corpo |
| [catasto-delle-istanze](../../guide/catasto-delle-istanze.md) | **contraddetta** nel §«Che cosa oggi non copre» (S11, D-T7b-6, D-T7b-7): li descrive come limiti, non come scelte. **Coerente** sull'idempotenza del clone, che il brief vicino della catena tiene (§22.1, S47) |
| [generazione-cliente](../../guide/generazione-cliente.md), [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md) | **coerenti**: nominano il clone al subentro e il legame istanza-unità, che il giro non cambia nella sostanza; da rileggere a giro fatto per il trigger su INSERT (D-T7b-6) |
| [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md), [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md), [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **coerenti**: nominano `contatti` o `istanze_utilities` per altro (la nascita del primo contatto, il luogo dell'istanza) |

**La storia delle decisioni.** La chiave «soggetto più contesto» del predefinito nasce il 2025-06-23 (`748ee6b95c`,
«Fix Function per aggiunta contatti context»), senza un brief. Il refactor del 2026-03-25
([refactor-istanza-indirizzi-conti-contatti](../work-done/2026/refactor-istanza-indirizzi-conti-contatti.md) §7) ha
solo rinominato il contesto `utility` in `istanza`. Lo stesso refactor, per il **conto bancario** predefinito, ha
scritto la chiave «ruolo, istanza, uso» con due indici unici parziali. Le frasi della guida e della nota sono del
giro 0c (2026-11-22), lette sul corpo. **Nessuno ha mai scelto che due ruoli condividano un predefinito**: come per
D-T7a-1, la guida fotografa il codice. Il catasto nasce il 2025-12-16 (`1b18c56b64`); «un'istanza, un'unità» è il
modello dichiarato dalla guida, e nessun vincolo lo scrive. Sul clone e sulla catena c'è il §4 di
[brief-db-catena-istanze-pdp](brief-db-catena-istanze-pdp.md) (aperto, cinque decisioni di Tid): un'istanza che ha già
l'unità la tiene anche se il padre cambia, «sullo stesso PDP l'immobile è lo stesso».

### 22.1 Che cosa dice il catalogo, segnalazione per segnalazione

| # | Esito | Che cosa dice il catalogo |
| --- | --- | --- |
| S8 (la chiave) | **cambio di modello** | `trgfn_contatti_set_default_contatto` toglie il segno a ogni altro predefinito con lo stesso `soggetto_id` e lo stesso `default_context`. Il cliente e il fornitore dello stesso soggetto condividono un predefinito: il primo contatto del fornitore non nasce predefinito, perché il contesto `ruolo` ne ha già uno (quello del cliente), e marcare il contatto del fornitore toglie il segno a quello del cliente. Il lettore vero ne dipende: `PortaleRepository.get_email_contatto_suggerita` (BE) sceglie fra i contatti del ruolo «il principale, poi quello `is_default`». La cascata di `fn_get_contatti` è per ruolo, il conto bancario predefinito è per ruolo e istanza. D-T7b-1 |
| S8 (nessun vincolo) | **difetto** | La regola «al più un predefinito» sta solo nel trigger: nessun indice unico la scrive. Due contatti nati insieme in due transazioni in un contesto vuoto contano zero predefiniti tutti e due, e nascono predefiniti tutti e due. Va con D-T7b-1, che dice su quale chiave |
| S8 (il segno tolto) | **difetto: dipende da una scrittura incidentale** | Il ramo «nessun predefinito nel contesto» scatta anche su UPDATE. Togliere il segno all'unico predefinito lo lascia senza; la prossima modifica di **qualunque** contatto del contesto (anche una correzione del telefono) lo fa tornare predefinito, scelto da quale contatto si è scritto per primo. Cancellare il predefinito non promuove nessuno. È la regola di `linee-guida-trigger` §«La fase» a dire la forma: un default che propone un valore mancante vale all'INSERT, e in modifica un valore tolto si rifiuta, non si rimpiazza. D-T7b-2 |
| S8 (istanza senza ruolo) | **difetto di modello** | Un contatto con l'istanza e senza il ruolo è ammesso, e nessuno dei tre indici unici lo copre. In `fn_get_contatti`, chiesto un ruolo, il suo livello è il 3, come un contatto del soggetto. Il BE crea i contatti d'istanza solo dal ruolo (`create_contatto_ruolo`): la forma la produce solo una scrittura diretta. L'istanza non ha un ruolo suo (`istanze_utilities` porta il soggetto). D-T7b-3 |
| S8 (`fn_get_contatti` senza reparto) | **difetto** | Il filtro `c.unita_organizzativa_id IS NULL OR … IS NOT DISTINCT FROM p_unita_organizzativa_id` con il parametro `NULL` scarta ogni contatto che ha un reparto. Il reparto è facoltativo e dice dove sta il referente: un soggetto il cui solo contatto amministrativo è nel reparto «amministrazione» non ha contatti per chi non chiede il reparto (il portale non lo chiede). D-T7b-4 |
| S8 (`fn_get_contatto_default` fra tipi) | **difetto** | Fra i candidati (uno per tipo) possono esserci più predefiniti, di contesti diversi: oggi vince l'id più basso, cioè l'ordine di nascita e non il contesto. Il più specifico (istanza, poi ruolo, poi soggetto) è la stessa regola della cascata. Correzione senza scelta |
| S46 (il doppione) | **difetto** | Il secondo contatto dello stesso tipo nello stesso contesto arriva dal verbo come `23505` grezzo. Il BE lo traduce per nome del vincolo (`VINCOLI_CONTATTO`, `create_with_constraint_mapping`), su creazione e modifica; le madri del DB che chiamano il verbo (`fn_crea_cliente`, `fn_crea_fornitore`, `fn_crea_soggetto_pf`/`_pg`, `fn_crea_utente_tecnico`) no. Il precedente è del giro 3 (S4): il verbo traduce la violazione del **suo** indice, per nome, in un codice col campo. D-T7b-5 |
| S46 (il tipo) | **difetto** | `(v_campi ->> 'tipo_contatto_id')::integer` dà il `22P02` del cast con un tipo non numerico; un tipo che non esiste arriva come `23503` della FK. Sono i casi di S49 per il tipo d'indirizzo (giro 4, `E_TIPO_INDIRIZZO_NON_TROVATO`). Correzione senza scelta: il non numerico è `E_CONTATTO_INCOMPLETO` sul campo, l'inesistente un codice nuovo sul campo |
| S46 (`default_context`) | **difetto** | È fra le chiavi ammesse, e il trigger lo sostituisce sempre. Nessun chiamante lo passa (né il DB né il BE): esce dall'elenco, e chi lo passa ha `E_CAMPO_NON_AMMESSO` |
| S11 | **difetto** | Nessun vincolo unico su `istanze_utilities.catasto_unita_immobiliare_id`: un'istanza agganciata a mano all'unità di un'altra la condivide, contro il modello che la guida dichiara («mai condivisa»). La colonna non ha nemmeno un indice. Si chiude con un indice unico (i `NULL` restano liberi: un'istanza senza unità è ammessa). Correzione senza scelta |
| S47 (INSERT con la precedente) | **difetto** | `trg_iu_z50_clone_catasto_from_parent_aft_upd` è solo `AFTER UPDATE OF parent_istanza_id`: un'istanza che nasce con la precedente già scritta non riceve il clone. La colonna è scrivibile all'INSERT. D-T7b-6 |
| S47 (la scrittura incidentale) | **difetto: dipende da una scrittura incidentale** | `UPDATE OF` scatta anche a valore uguale (`linee-guida-trigger` §«Che cosa fa davvero `UPDATE OF`»), e il ramo delle istanze fittizie di `trgfn_clienti_set_parent_istanza` riscrive `parent_istanza_id` senza confronto. Un'unità comparsa sulla precedente dopo il subentro arriva quindi alla prossima scrittura del cliente fittizio, e non arriva mai per un PDP. D-T7b-6 |
| S47 (la catena che cambia dopo il clone) | **coerente col brief vicino** | L'istanza che ha già l'unità la tiene: è il §4 di `brief-db-catena-istanze-pdp`, che lo motiva sul modello. Si scrive nella guida come scelta, non come limite. Se quel brief decide diversamente, cambia lì |
| S47 (la ponte non si pulisce) | **difetto** | `trgfn_iu_sync_catasto_unita_indirizzo` aggiunge la coppia (unità, civico) a ogni cambio dell'una o dell'altro e non toglie la vecchia. La coppia lasciata tiene acceso il guard ATTIVO del civico, che non si spegne più. La ponte è scrivibile dall'app (`INSERT`, `UPDATE`, `DELETE`): il modello ammette coppie scritte a mano, molti a molti. D-T7b-7 |
| S47 (l'unità orfana) | **difetto** | Un'istanza che passa a un'altra unità lascia la prima senza nessuno che la nomini: nessuna FK vi arriva da altrove, e la si raggiunge solo dallo storico. Con S11 un'unità è di una istanza sola. D-T7b-7 |
| `create-soggetto-gestori.sql` | **da diagnosticare con la prova** | È nelle due baseline come `ASSERZIONE`. Il giro 0d ha letto che il test 4 accetta qualunque `P0001`, mentre il guard solleva `E_GESTORE_SINGLETON_VIOLATO`: va asserito il codice (`throws_like` o il controllo del codice). Quale asserzione è rossa oggi, e se lo è ancora dopo il giro 4 che ha toccato gli indirizzi obbligatori, lo dice la prima prova sullo scratch (`prova_changeset.py --pgtap`) |

**Fatti datati, non motivi** (dbdev, 2026-11-25): nessun contatto con l'istanza e senza ruolo; sei soggetti con un
predefinito di contesto `ruolo`; nessun soggetto con contatti su due ruoli diversi; nessuna unità catastale nominata
da due istanze. Servono a sapere se la migrazione ha righe da sistemare, non a decidere la regola.

### 22.2 Le decisioni (Tid, 2026-11-25: tutte come proposte)

| # | Domanda | Proposta |
| --- | --- | --- |
| D-T7b-1 | **Di che cosa è predefinito un contatto?** Oggi del soggetto più il contesto: due ruoli dello stesso soggetto ne condividono uno | **Della riga di contesto**: soggetto, ruolo e istanza, come il conto bancario predefinito. Un indice unico parziale `NULLS NOT DISTINCT (soggetto_id, soggetto_ruolo_id, istanza_utility_id) WHERE is_default` scrive la regola, e il trigger la segue. `default_context` resta, come etichetta del livello. Le righe di oggi: in ogni contesto con contatti e senza predefinito diventa predefinito il primo nato, che è la regola della nascita applicata all'indietro. Si riscrivono guida e nota |
| D-T7b-2 | **Il segno tolto e il predefinito cancellato** | **Un contesto con contatti ha sempre il suo predefinito, e chi lo cambia lo dice.** Il primo nasce predefinito (solo all'INSERT); si cambia marcando un altro. Togliere il segno all'unico predefinito è rifiutato (codice nuovo, campo `is_default`); cancellare il predefinito di un contesto che ha altri contatti è rifiutato (codice nuovo: «marca prima un altro»); cancellare l'ultimo contatto del contesto passa. Nessuna promozione automatica, che sceglierebbe per id. ⚠️ **Ricaduta BE**: oggi il BE non scrive `is_default` (né in creazione né in `CONTATTO_UPDATE_COLS`), quindi l'operatore non potrebbe cancellare un predefinito che ha accanto altri contatti. Il BE deve esporre «rendi predefinito». In alternativa (b): cancellare il predefinito lascia il contesto senza, e il primo contatto che nasce dopo lo diventa; il segno tolto lascia il contesto senza, e nessuna modifica lo rimette |
| D-T7b-3 | **Un contatto d'istanza senza ruolo** | **Non si scrive**: `CHECK (istanza_utility_id IS NULL OR soggetto_ruolo_id IS NOT NULL)`. Il contatto d'istanza è il referente di quel ruolo per quell'istanza; i tre indici unici e la cascata coprono così ogni forma. L'alternativa è un quarto indice e un livello suo nella cascata, per un referente dell'istanza «in qualunque ruolo» |
| D-T7b-4 | **`fn_get_contatti` senza reparto** | Senza reparto contano **tutti** i contatti; col reparto contano quelli del reparto e quelli senza, e vince il reparto, come oggi. Il portale e ogni lettore che non chiede il reparto trovano così il referente che oggi sparisce |
| D-T7b-5 | **Il doppione per tipo** | **Il verbo lo traduce**, come S4 al giro 3: `fn_crea_contatto` prende la violazione dei tre indici per nome (`GET STACKED DIAGNOSTICS`) e solleva un codice nuovo col campo `tipo_contatto_id` e il livello. La modifica diretta del BE resta tradotta dal BE (non è un verbo, e questo giro non ne scrive uno): per la creazione la traduzione del BE diventa una seconda sede e si può togliere |
| D-T7b-6 | **Quando si clona il catasto** | **Quando nasce il legame con la precedente**: `AFTER INSERT OR UPDATE`, `WHEN` con `OLD.parent_istanza_id IS DISTINCT FROM NEW.parent_istanza_id` (all'INSERT basta la precedente scritta), sempre con unità vuota e civico presente. Un'unità che compare dopo sulla precedente non arriva: il clone copia ciò che la precedente ha quando il legame nasce, e la rettifica dell'istanza nuova si fa su di lei. Si scrive nella guida come scelta |
| D-T7b-7 | **La ponte e l'unità lasciata** | (a) Quando l'istanza cambia civico o unità, la coppia (unità di prima, civico di prima) esce dalla ponte, se nessun'altra istanza ha la stessa coppia: è la coppia che l'istanza aveva portato, e con S11 l'unità era sua. Le coppie scritte a mano con altri civici restano. (b) Un'unità che nessuna istanza nomina più si cancella nello stesso momento: lo storico continuo di `catasto_unita_immobiliari` tiene la versione, la ponte la segue in cascata. L'alternativa a (b) è lasciarla e darle un lettore (le unità senza istanza), ma un'unità senza istanza non ha nessuno che la corregga |

S8 (`fn_get_contatto_default` fra tipi), S46 (il tipo, `default_context`) e S11 sono correzioni senza scelta: entrano
nel giro qualunque cosa decida Tid sul resto.

### 22.3 Il piano del giro, dopo le decisioni

* **pgTAP rosso prima**, come app dove si può, uno per caso costruito:
  * due ruoli dello stesso soggetto, ciascuno col suo primo contatto: tutti e due predefiniti; marcare il secondo
    contatto del fornitore non tocca il cliente (D-T7b-1);
  * il segno tolto all'unico predefinito, la modifica di un altro contatto dopo, la cancellazione del predefinito
    con un altro accanto e quella dell'ultimo (D-T7b-2);
  * il contatto d'istanza senza ruolo (D-T7b-3);
  * `fn_get_contatti` senza reparto con un solo contatto in un reparto (D-T7b-4);
  * `fn_get_contatto_default` con il predefinito del ruolo nato dopo quello del soggetto;
  * `fn_crea_contatto`: il doppione, il tipo non numerico, il tipo inesistente, `default_context` passato (S46);
  * due istanze sulla stessa unità (S11);
  * l'istanza che nasce con la precedente; la riscrittura della precedente uguale dopo un'unità comparsa (D-T7b-6);
  * il cambio di civico e quello di unità, la coppia e l'unità di prima, e lo spegnimento del civico di prima
    (D-T7b-7);
  * `create-soggetto-gestori.sql`: la prova dice che cosa è rosso; il test 4 asserisce il codice.
* **Le letture prima di scrivere**: `linee-guida-trigger.md` letta per intero il 2026-11-25; di `linee-guida-sql` le
  §5, 5d, 5f, 5g, 7f, 8.4, 8.4-bis e 11.5 (la ponte e `istanze_utilities` hanno trigger generati: niente DDL su di
  loro). Prima di toccare `trgfn_contatti_set_default_contatto` si cercano i suoi pgTAP (`test-contatti-soggetto-
  cliente`, `test-fn-crea-contatto-v1`, `soggetti-con-contatti`, `create-soggetto-bank-branches`,
  `test-istanza-dello-stesso-soggetto-v1`) e i seed di `80_data` che scrivono `contatti` (`20260107-12`, `-13`).
* **Forma**: il trigger del predefinito non ha fase nel nome (`trg_contatti_set_default_contatto_ins_upd`, T11). Se
  il giro lo rimonta, lo rimonta per funzione con la fase (`linee-guida-trigger` §«Il nome del trigger»), e la voce
  esce da T11.
* **Ricadute sul BE**: in un passaggio solo, a giro applicato, §22.6 (la garanzia ritirata: §22.5).

### 22.4 Che cosa è scritto (2026-11-25: provato sullo scratch, applicato, pgTAP verdi, doc rigenerata)

Decisioni: §22.2. Intervallo riservato `20261125-36 … -60` (Tid): `-36 … -46` scritti; `-47 … -60` erano
segnaposto vuoti, tolti a giro chiuso (§22.7).

| ChangeSet | Che cosa | Decisione |
| --- | --- | --- |
| `20_code/anagrafiche/20261125-36-create-trgfn-contatti-guard-predefinito` | il guard nuovo, `BEFORE UPDATE OR DELETE`, fase a10: il segno tolto `E_CONTATTO_PREDEFINITO_OBBLIGATORIO`, il predefinito cancellato o spostato con altri accanto `E_CONTATTO_PREDEFINITO_DA_SOSTITUIRE` | D-T7b-2 |
| `-37` `trgfn_contatti_set_default_contatto` | il contesto è la terna (soggetto, ruolo, istanza); il segno lo propone solo chi entra nel contesto; rimontato per funzione come `trg_contatti_a20_set_default_contatto_ins_upd` (esce da T11) | D-T7b-1, D-T7b-2 |
| `20_code/script/-38` `fn_get_contatti` | senza reparto contano tutti i contatti | D-T7b-4 |
| `20_code/script/-39` `fn_get_contatto_default` | fra i predefiniti vince il contesto più specifico | S8, senza scelta |
| `-40` `fn_crea_contatto` | tipo non numerico `E_CONTATTO_INCOMPLETO`, inesistente `E_TIPO_CONTATTO_NON_TROVATO`, doppione `E_CONTATTO_TIPO_DUPLICATO` per nome del vincolo, `default_context` fuori dalle chiavi | D-T7b-5, S46 |
| `-41` `trgfn_iu_sync_catasto_unita_indirizzo` | la coppia di prima esce dalla ponte, l'unità che nessuno nomina si cancella | D-T7b-7 |
| `-42` i trigger del catasto su `istanze_utilities` | clone `_ins` e `_upd` (col `WHEN` sul cambio), ponte `_ins` e `_upd`; rimontati per funzione col nome della tabella intera | D-T7b-6, D-T7b-7 |
| `00_schema/anagrafiche/-43` | `COMMENT` di `is_default` e `default_context` (che nominava ancora `utility`) | D-T7b-1 |
| `80_data/changelog/-44` | un predefinito per riga di contesto (il primo marcato, o il primo nato), a trigger sospesi tranne audit e `tx_id` | D-T7b-1 |
| `90_end/-45` | `uq_contatti_predefinito_contesto` (`NULLS NOT DISTINCT`, `WHERE is_default`) e `chk_contatti_istanza_con_ruolo` | D-T7b-1, D-T7b-3 |
| `90_end/-46` | `uq_istanze_utilities_catasto_unita_immobiliare`, parziale sulle righe con l'unità | S11 |

Con quattro righe nuove in `codici_errore.csv` e `messaggi_errore.csv` (id 1540 … 1543).

**Le scelte fatte scrivendo:**
* il segno tolto dal trigger quando un altro contatto diventa predefinito passa dal guard perché lo scrive un
  trigger (`pg_trigger_depth() > 1`), come in `vendite.trgfn_doc_righe_lock_fuori_bozza`. La riga nuova non è
  ancora scritta quando il segno si toglie alla vecchia, e il guard vedrebbe il contesto restare senza. Lo stesso
  criterio lascia passare la cascata della cancellazione del soggetto;
* il cambio di contesto è un'entrata: il contatto spostato è predefinito se il contesto nuovo non ne ha, e il
  segno che porta da quello di prima non conta come richiesta. Dal contesto di prima esce come una cancellazione;
* `soggetti.default_contatto_id` si scrive quando un contatto diventa il predefinito del soggetto, non più a ogni
  scrittura del contatto. Il puntatore resta di T6, che non si svuota;
* la cancellazione dell'istanza non cancella la sua unità: D-T7b-7 parla del cambio di civico o di unità, e
  `istanze_utilities` ha sei FK in entrata; resta nel §22.7;
* l'indice del predefinito e il `CHECK` stanno in `90_end` (§11.14), dopo la bonifica di `80_data`. Una riga che il
  `CHECK` rifiuta, o due istanze sulla stessa unità, fermano il migrate col nome del vincolo: su dbdev non ce ne
  sono (fatti del 2026-11-25, §22.1).

**La prova** (`scripts/prova_changeset.py`, scratch `zeroerp_ruoli`, gli undici changeSet insieme, da owner):
* `test-contatto-predefinito-per-contesto-v1`: 19/20 (senza: 5). Il 16 asserisce la frase del codice nuovo, che
  sta nel CSV e la prova non carica. Dopo l'apply è verde (Tid, 2026-11-25);
* `test-catasto-unita-della-sua-istanza-v1`: 10/10 (senza: 2);
* i 60 file che nominano contatti, catasto, `is_default` o `default_context`: uguali prima e dopo. Non provato
  dallo strumento `test-soggetti-indirizzi-required` (quattro `BEGIN;`), che non tocca il predefinito;
* `create-soggetto-gestori.sql`, diagnosticato: il test 3 contava il gestore della macchina, e su un database
  ricostruito dai changelog `anagrafiche.gestori` è vuota. Il test 4 creava il «secondo» gestore, che era il primo,
  e passava. Ora il gestore lo prende o lo costruisce `dbops.fn_pgtap_crea_gestore`, e il test 4 asserisce
  `E_GESTORE_SINGLETON_VIOLATO`. 5/5 su scratch e su dbdev, in `ROLLBACK`; tolto dalle due baseline;
* `script/test-catalogo-messaggi-errore-completo`: verde dopo l'apply (Tid, 2026-11-25).

**Applicato** da Tid il 2026-11-25: pgTAP verdi, doc auto-generata rigenerata (c'è la scheda di
`trgfn_contatti_guard_predefinito`, e il suo link dalle guide non è più rotto).

**Guide verificate dopo il giro:**
* aggiornate nello stesso giro: [gestione-dei-contatti](../../guide/gestione-dei-contatti.md) (il contesto, la
  chiave, che cosa è rifiutato, la lettura, gli esempi), la nota `_contatto-predefinito` (riscritta),
  [catasto-delle-istanze](../../guide/catasto-delle-istanze.md) (l'indice, il clone quando nasce il legame, la ponte e
  l'unità al cambio; «Che cosa oggi non copre» tiene solo la cancellazione dell'istanza e la catena svuotata);
* indietro, aggiornata: [generazione-cliente](../../guide/generazione-cliente.md) (la tabella dei trigger
  dell'istanza, l'indice dell'unità);
* **coerenti**: [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md),
  [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) (rimanda ai contatti per il
  predefinito), [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) (il primo contatto dell'utente
  tecnico, del soggetto); le altre 16 di `guide_coinvolte.py` nominano solo `fn_log_and_raise_error`,
  `soggetti` o il `tx_id`;
* le pagine `manual/` degli oggetti del giro, e quella nuova di `trgfn_contatti_guard_predefinito`.

### 22.5 Garanzie ritirate

| Oggetto | La proprietà che i lettori davano per scontata | I lettori lato DB |
| --- | --- | --- |
| Il predefinito (-37, -45) | «Il livello `ruolo` (o `istanza`) di un soggetto ha al più un predefinito»: ora ogni ruolo, e ogni ruolo su un'istanza, ha il suo | `trgfn_soggetti_guard_soggetto_contatti` cerca «almeno un predefinito o un recapito»: con più predefiniti è solo più facile da soddisfare. `fn_get_contatti` e `fn_get_contatto_default` scelgono per contesto. I verbi che passano `is_default` (`fn_crea_soggetto_pf`, `_pg`, `script.fn_crea_utente_tecnico`) scrivono il contatto del soggetto, il cui contesto non cambia. Nessun lettore ne dipende |
| `fn_get_contatti` senza reparto (-38) | «Chi non chiede il reparto non vede i contatti che ne hanno uno» | `fn_get_contatto_default` la chiama col reparto che riceve. Nessun lettore DB ne dipendeva |

### 22.6 Il passaggio al BE (✅ fatto, 2026-11-26)

Letto sul ramo `origin/dev/backend-tid` in sola lettura. Chi cambia per primo: il DB. Il percorso censito: creazione
(`contatti_service.crea_contatto_validato`), modifica (`SoggettiRepository.update_contatto`, `CONTATTO_UPDATE_COLS`),
cancellazione (`views_contatti_ruolo.py` riga 165, `SoggettiRepository.delete_contatto`), lettura del portale
(`PortaleRepository.get_email_contatto_suggerita`), form `frontend/src/anagrafiche/components/ContattoForm.vue`.

1. **«Rendi predefinito».** Il BE oggi non scrive `is_default`: non è in `CONTATTO_UPDATE_COLS` né fra i campi della
   creazione. Da oggi il predefinito non si cancella finché nel suo contesto ci sono altri contatti
   (`E_CONTATTO_PREDEFINITO_DA_SOSTITUIRE`), e il segno non si toglie (`E_CONTATTO_PREDEFINITO_OBBLIGATORIO`): senza
   un'azione che marca un contatto, l'operatore non può più cancellare un predefinito che ha accanto altri contatti.
   Serve l'azione «rendi predefinito», che scrive `is_default = true` sul contatto scelto: il vecchio perde il segno
   da solo. Il segno non si scrive mai a `false`.
2. **I due codici del predefinito**, campo `is_default`, sulla cancellazione e sulla modifica dei contatti, del
   soggetto e del ruolo.
3. **Il doppione dalla creazione** arriva come `E_CONTATTO_TIPO_DUPLICATO`, campo `tipo_contatto_id`, con il tipo e
   il livello nella frase. In `crea_contatto_validato` la traduzione per nome (`VINCOLI_CONTATTO`) è ora una seconda
   sede per la creazione: si può togliere lì. Resta per la modifica diretta, che non passa da un verbo.
4. **I codici del tipo**: un tipo non numerico è `E_CONTATTO_INCOMPLETO` sul campo `tipo_contatto_id`, un tipo che
   non esiste `E_TIPO_CONTATTO_NON_TROVATO` sullo stesso campo. `default_context` passato a `fn_crea_contatto` è
   `E_CAMPO_NON_AMMESSO`: il BE non lo passa.
5. **`script.fn_get_contatti` senza reparto** restituisce ora anche i contatti che hanno un reparto.
   `PortaleRepository.get_email_contatto_suggerita` la chiama senza reparto: può trovare un'email che prima non
   vedeva. È il comportamento voluto; censire gli altri lettori che contavano sul filtro.
6. **Garanzia ritirata** (§22.5): «il livello `ruolo` di un soggetto ha al più un predefinito» diventa «ogni ruolo
   ha il suo». Censire i lettori di `contatti.is_default` e `default_context` che contano su quella proprietà.
   `get_email_contatto_suggerita` legge i contatti del ruolo e ne prende il predefinito: con la regola nuova trova
   quello del suo ruolo, non quello di un altro.
7. **Un contatto d'istanza ha il ruolo** (`chk_contatti_istanza_con_ruolo`, 23514). Il BE crea i contatti d'istanza
   solo dal ruolo (`create_contatto_ruolo`): niente da cambiare, salvo scritture dirette che il censimento trovi.
8. **Il catasto**: un'istanza agganciata all'unità di un'altra è rifiutata dall'indice
   `uq_istanze_utilities_catasto_unita_immobiliare` (23505). Al cambio di civico o di unità di un'istanza la ponte
   la segue, e l'unità lasciata si cancella. Censire le scritture BE di `catasto_unita_immobiliare_id` e della
   ponte.

**Esito del passaggio (BE, 2026-11-26).**

* **1-4, fatte.** «Rendi predefinito» come azione `POST …/contatti/{id}/predefinito/` (soggetto e ruolo), che
  scrive solo `is_default = true`; i due codici del predefinito e quelli del tipo risalgono dalla loro policy;
  `VINCOLI_CONTATTO` resta alla sola modifica diretta. Le rotte del soggetto toccano i soli contatti senza ruolo.
  Doc: `api_soggetti` §6, `api_contatti_ruolo` §5. Il FE mostra il segno con il BB `PredefinitoSegno`.
* **7, niente da cambiare**: il BE crea i contatti d'istanza solo dal ruolo.

* **5 e 6, chiuse insieme.** Il censimento dei lettori di `is_default` e `default_context` nel BE trova un solo
  punto che sceglie per il segno: `PortaleRepository.get_email_contatto_suggerita`. Prendeva il predefinito con
  l'id più basso fra quelli della cascata, cioè di solito quello del **soggetto** anche quando il ruolo ha il suo.
  Ora, dopo il PRINCIPALE, legge il BB `script.fn_get_contatto_default` (vince il contesto più specifico). Se quel
  predefinito non ha email non si suggerisce niente, senza ripiegare su un contesto meno specifico (Tid,
  2026-11-26). Test sul DB vero: `portale/tests/db/test_email_suggerita_db.py`, caso 2. Gli altri lettori
  (`views_contatti_ruolo`, `get_soggetto_contatti`, il drawer dei contatti) mostrano il segno senza sceglierci
  sopra.
* **8, chiusa senza modifiche.** Nel BE non c'è nessuna scrittura di `catasto_unita_immobiliare_id` né della ponte.

### 22.7 Che cosa resta

* ✅ apply di `-36 … -46`, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-11-25);
* ✅ il passaggio al BE (§22.6), fatto il 2026-11-26;
* ✅ i segnaposto `-47 … -60` tolti e `changelog-autogen.yaml` rigenerato (2026-11-25). Erano `databaseChangeLog: []`:
  su dbdev e sullo scratch nessuna riga di `databasechangelog` li nomina. Il prossimo numero libero è `-47`;
* **debito residuo**: la cancellazione di un'istanza lascia la sua unità senza nessuno che la nomini (§22.4). Due
  contatti nati insieme in un contesto vuoto, in due transazioni, urtano ora l'indice del predefinito (23505) invece
  di nascere predefiniti tutti e due: il secondo va riprovato;
* T6 tiene il contatto obbligatorio, il puntatore `soggetti.default_contatto_id` e l'ultimo contatto cancellato;
  **richiesta dal BE** (verifica del passaggio §22.6, 2026-11-26): la cancellazione dell'ultimo contatto del
  contesto del soggetto (`DELETE /soggetti/{id}/contatti/{contatto_id}/`) urta `fk_contatti_anagrafiche` e
  arriva al client come `400 E_DATABASE` senza frase né campo; il BE non la traduce per nome della FK (sarebbe una
  seconda sede della regola), aspetta il codice parlante di T6;
* la voce di T11 sul montaggio senza fase del predefinito è chiusa da -37.

## 23. Giro 5-bis — il titolo IVA che chiede la partita IVA (2026-11-26: ⚠️ RITIRATO da Tid lo stesso giorno, §23.4)

> ⚠️ **Ritirato** (Tid, 2026-11-26): il giro replicava un'informazione che il modello ha già. §23.1-§23.3 restano come
> vicolo cieco; l'esito e la verifica di ciò che esiste stanno in §23.4.

**La regola chiesta da Tid** (2026-11-26): un soggetto senza partita IVA non può avere un titolo IVA da soggetto IVA.
Nasce dentro T10 (i titoli IVA, §17.1) e Tid lo **anticipa prima di T4**. Il resto di T10 (S44) resta al suo posto.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 6 oggetti, 2026-11-26; nessun orfano):

| Guida o nota | Esito |
| --- | --- |
| nota [_titolo-iva-per-natura](../../dbzero/anagrafiche/_titolo-iva-per-natura.md) | **coerente**; con il giro resta **indietro**: la tabella «Le strade che toccano la regola» prende le strade nuove, nello stesso giro |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) §«I titoli IVA ammessi dalla natura» | **coerente**; prende la frase della regola nuova nello stesso giro |
| [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) | **coerente**: legge i titoli, il giro non ne cambia la lettura |
| `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `risorse-umane-e-accessi`, note `_contatto-predefinito`, `_sincronizzazione-accesso` | **coerenti**: nominano `soggetti` per altro |

### 23.1 Che cosa dice il contratto (letto sul seed e sul corpo, 2026-11-26)

* La matrice `config.tipi_titolo_iva_tipi_soggetto_dettaglio` ammette `INTENTO` e `USO_INDUSTRIALE` solo per nature con
  `piva_obbligatoria = t` (DI, SP, SC, ENC); la presenza della P.IVA la garantisce
  `anagrafiche.trgfn_soggetti_guard_cf_piva_obbligatori`. **La regola oggi regge per composizione di due dati di
  configurazione, e nessuna sede la dice**: una riga di matrice `INTENTO → PR`, o `piva_obbligatoria` spenta su una
  natura che ha titoli in matrice, fa entrare nel risolutore un titolo da soggetto IVA su chi ha il solo CF.
* **Il controesempio alla regola larga**: `AGEVOLATA_104` è ammessa **solo** per il privato (PR), cioè per chi ha il
  solo CF, ed è giusto sul modello (l'agevolazione è della persona). La regola è **per tipo di titolo**, non per tutti.
* `COOPERATIVA` non ha righe di matrice: nessuna natura la ammette. Resta D-4 del registro dei residui
  (`brief-db-dati-fiscali-e-societari-del-soggetto`), fuori da questo giro.

### 23.2 Le decisioni (Tid, 2026-11-26; ⚠️ revocate lo stesso giorno, §23.4)

| # | Domanda | Decisione |
| --- | --- | --- |
| D-T10a-1 | Dove sta la regola | **a**: un flag `richiede_partita_iva` sul tipo di titolo (`config.tipi_titolo_iva`), controllato dove si configura. ~~b, il controllo sulla `partita_iva` del soggetto nel guard del titolo~~: ripete la regola della natura in una seconda sede e apre le strade del cambio di P.IVA e di natura |
| D-T10a-2 | Quali tipi la chiedono | `INTENTO` e `USO_INDUSTRIALE` sì; `AGEVOLATA_104` no; `COOPERATIVA` no (D-4 resta aperta) |
| D-T10a-3 | Quando | Prima di T4; poi si prosegue con T4 |

### 23.3 Il piano del giro (⚠️ superato: §23.4)

> Lo stato di questi passi lo tiene il piano a spunta del §0, fase 8: qui resta il contenuto del piano.

Le strade che possono rompere la coerenza «titolo che chiede la P.IVA ⇒ natura con P.IVA obbligatoria» sono tre, e
ognuna ha il suo guard; la domanda «c'è una coppia incoerente?» ha una sede sola, letta dai tre:

1. una riga di matrice attiva nasce, si riattiva o si sposta su una coppia incoerente;
2. una natura spegne `piva_obbligatoria` con titoli in matrice che la chiedono;
3. un tipo di titolo accende `richiede_partita_iva` con righe di matrice attive su nature senza P.IVA obbligatoria.

* pgTAP rosso che costruisce le tre strade
* changeSet: la colonna, il CSV, la funzione-sede, i tre guard, i codici d'errore
* provati sullo scratch con `scripts/prova_changeset.py`
* pagine `manual/`, la nota `_titolo-iva-per-natura`, la guida
* apply e pgTAP (Tid); doc auto-generata rigenerata
* commit (Tid)

### 23.4 Il ritiro, e che cosa esiste già (2026-11-26)

**Ritirato da Tid il 2026-11-26.** Il giro era scritto e provato sullo scratch (`20261125-77 … -80`: la colonna
`config.tipi_titolo_iva.richiede_partita_iva`, la funzione `config.fn_titolo_iva_partita_iva_incoerenza`, un guard
montato su matrice, tipo e natura, il codice `E_TITOLO_IVA_RICHIEDE_PARTITA_IVA`, il pgTAP
`config/test-titolo-iva-richiede-partita-iva-v1.sql`, verde 17/17). Niente è stato applicato né committato: i file
sono tolti, i CSV ripristinati, i numeri `20261125-77 … -80` tornano liberi.

**Perché, sul modello: il riconoscimento «partita IVA sì o no» c'è già, ed è della natura.**
`config.tipi_soggetto_dettaglio` lo porta in due colonne tenute coerenti da un `CHECK`
(`chk_tipi_soggetto_dettaglio_piva_obbl_vs_formato`): `piva_obbligatoria` e `formato_piva`. `formato_piva =
NON_APPLICABILE` vuol dire «chi ha questa natura ha il solo codice fiscale» (oggi il privato, PR); `cf_obbligatorio` è
acceso su tutte le nature e non distingue niente. Un flag sul tipo di titolo diceva di nuovo, da un'altra tabella, una
cosa che la matrice titoli × natura dice già riga per riga: una seconda sede della stessa regola.

**Il controllo «un titolo da soggetto IVA non si usa su chi ha il solo CF» esiste ed è completo** (letto sul corpo,
2026-11-26). Ogni strada che può far diventare vigente un titolo su una natura che non lo ammette è chiusa:

| Strada | Chi la chiude | Rifiuto |
| --- | --- | --- |
| si scrive o si riaccende un titolo, o se ne cambia tipo o titolare | `anagrafiche.trgfn_soggetti_titoli_iva_guard_tipo_soggetto`, che legge la matrice con `anagrafiche.fn_titolo_iva_ammesso` | `E_TITOLO_IVA_NON_AMMESSO_PER_TIPO_SOGGETTO`; senza natura `E_DATO_FISCALE_SENZA_TIPO_SOGGETTO` |
| il soggetto cambia natura (una ditta diventa privato) | `anagrafiche.fn_check_cambio_natura_soggetto` | `E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI`, `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI` |
| una riga della matrice smette di ammettere | `config.trgfn_tipi_titolo_iva_tipi_soggetto_dettaglio_guard_ritiro` | `E_TITOLO_IVA_AMMISSIONE_IN_USO` |
| la natura ha la P.IVA obbligatoria ma il soggetto non la scrive | `anagrafiche.trgfn_soggetti_guard_cf_piva_obbligatori` | `E_PIVA_OBBLIGATORIA` |

Lo prova già `anagrafiche/test-soggetti-titoli-iva-tipo-soggetto-v1.sql`: il test 16 rifiuta un `INTENTO` su un
privato, il 18 il cambio di natura con un titolo vigente che la natura nuova non ammette. La matrice di seed abbina `INTENTO` e `USO_INDUSTRIALE` solo
a DI, SP, SC ed ENC, cioè a nature con la partita IVA.

**Dove sta quindi la regola**: nella matrice, che è configurazione. Una riga che abbina un titolo da soggetto IVA a una
natura con `formato_piva = NON_APPLICABILE` non deve esistere; chi configura la matrice (CSV o pannello) ne risponde.
Un controllo di coerenza fra matrice e natura non c'è: era il giro ritirato.

**L'eccezione voluta**: `AGEVOLATA_104` è ammessa **solo** al privato, cioè a chi ha il solo CF: l'agevolazione è
della persona. Una regola «nessun titolo su chi ha il solo CF» la renderebbe inutilizzabile.

**Il vicolo cieco, perché non si riprovi**: la proposta è partita da «nessuna sede dice la regola» senza leggere
prima che cosa del modello la diceva già (le colonne della natura, la matrice, il guard del titolo). Il giro è stato
costruito e provato prima di accorgersene.

## 24. Giro 6 — T4, l'azienda del billing account (2026-11-26: decisioni prese, applicato, pgTAP verdi, committato; il passaggio al BE fatto, §26.1)

Il perimetro è S2, S24, S25, S26, S27, S28, S29, S31, S32, S33 (§17) e la FK di `emittenti_fiscali.valuta_id` portata da
S53 (§17.1). Corpi letti sul catalogo dello scratch (`zeroerp_ruoli`) il 2026-11-26; sul backend si è guardato solo
chi chiama, in sola lettura.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 18 oggetti, 2026-11-26):

| Guida o nota | Esito |
| --- | --- |
| nota [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md) | **coerente** sui tre livelli, i quattro movimenti e la storia («una bozza non blocca»). Con D-T4-1 e D-T4-2 resta **indietro**: «i controlli che guardano lo spostamento della predefinita chiedono l'azienda per l'installazione» varrà per tutti i cancelli. ⚠️ Nomina i cancelli senza schema, e lo script li dà orfani (`fn_guard_ba_gestore_globale_storia`, i tre `trgfn_efba_guard_*`, `fn_check_ba_coppia_emittente_omogenea`, `fn_ba_ha_storia_emittente`, `script.fn_check_ba_cambio_emittente`): l'header «Vedi anche» è incompleto, si completa nello stesso giro |
| pagina `manual/billing_account` §«Che cosa non fa» | **coerente** con il codice di oggi: descrive come limiti S28 («la gerarchia non ha un limite di livelli», «cambiare il padre non è giudicato come toglierlo»). È la fotografia del giro 0a, non una decisione: con D-T4-5 si riscrive |
| `anagrafiche/test-istanza-ba-gestore-globale-v1.sql`, test 1 e 5 | **contraddetto** da D-T4-2: trattano come lecito il passo che S24 segnala. Si riscrivono nello stesso giro, con la ragione |
| [generazione-cliente](../../guide/generazione-cliente.md) | **coerente** (l'albero sullo stesso emittente; la tabella dei trigger del BA). Con D-T4-5 la riga di `trgfn_billing_account_guard_normalize` resta indietro |
| [fatturazione](../../guide/fatturazione.md) | **coerente**; con D-T4-4 dice che la fattura passa dal guard dell'azienda del cliente come gli altri documenti |
| [gestione-commesse](../../guide/gestione-commesse.md), [gestione-ordini](../../guide/gestione-ordini.md), [gestione-ddt](../../guide/gestione-ddt.md) | **coerenti**: descrivono `script.trgfn_doc_guard_emittente_ba` sul loro documento |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md), [emittenti-fiscali](../../guide/emittenti-fiscali.md), [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md), nota `_chiave-unica-cliente` | **coerenti**: nominano il collegamento e la creazione per altro |
| `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `automazione-db`, `configurazione-e-gestione-parametri`, `contratto-guc-app`, `gestione-dei-pagamenti`, `integrazione-ai`, `iva-risolutore-di-riga`, `pgtap-come-si-scrive-un-test` | **coerenti**: nominano `vendite.fatture` o `emittenti_fiscali` per altro |

**La storia delle decisioni.** I tre cancelli (storia, albero, istanza) e la «storia = documento numerato di qualunque
famiglia» sono del cantiere del 31 agosto. La **D-5 del 2026-10-10**
([brief-db-istanza-nasce-col-ba-residui](../work-done/2026/brief-db-istanza-nasce-col-ba-residui.md), `20261010-57 …
-59`) ha introdotto `script.fn_get_ba_emittente_sr_id_installazione` e ci ha portato i soli guard della predefinita,
perché «con il risolutore di sessione un utente con un'azienda vedeva il BA scollegato restare alla SUA azienda, e lo
spostamento passava». I guard sul singolo BA sono rimasti al risolutore di sessione: S24 è lo stesso difetto, sull'altro
ramo.

### 24.1 Che cosa esiste già, segnalazione per segnalazione

| # | Che cosa dice il corpo | Che cosa esiste già e si riusa | Esito |
| --- | --- | --- | --- |
| **S2** | `fn_guard_ba_gestore_globale_storia` sceglie il primo BA scollegato con «ha fatture o commesse» (anche in bozza) e delega a `fn_guard_ba_cambio_emittente`, che decide con `anagrafiche.fn_ba_ha_storia_emittente` (documento numerato di qualunque famiglia attiva). Un BA con soli ordini o DDT numerati non è scelto; un BA con una fattura in bozza è scelto, la delegata tace, gli altri non si guardano | `anagrafiche.fn_ba_ha_storia_emittente`: è la definizione di storia, già sede unica per il ramo del singolo BA | **Difetto**: due definizioni della stessa regola. La scelta si fa col BB |
| **S24** | `fn_check_ba_coppia_emittente_omogenea` (chiamata da `fn_guard_albero_ba_emittente` e `fn_guard_istanza_ba_emittente`, nessun chiamante nel backend) risolve con `fn_get_emittente_fiscale_id`, il risolutore di sessione: un BA appena scollegato si confronta con l'azienda dell'operatore, non con la predefinita su cui ricade | `script.fn_get_ba_emittente_sr_id_installazione` (D-5). Alla nascita del BA il collegamento lo scrive `trg_billing_account_z90_link_ef_ins` prima dei guard `z95`, quindi anche lì l'azienda d'installazione è quella giusta | **Difetto**; la correzione completa D-5 |
| **S25** | Un `UPDATE` che porta la riga da collegamento a predefinita, o il contrario, passa dai guard di storia e di albero solo sul singolo BA (il gemello dell'istanza chiama anche quello della predefinita). Sostituire la predefinita con `DELETE` + `INSERT` è rifiutato alla `DELETE` (`dopo = NULL`) se un BA scollegato ha storia, anche se la riga nuova riporta la stessa azienda | Il ramo dell'istanza, `trgfn_efba_guard_istanza_emittente`, è già la forma giusta | **Difetto** il primo; il secondo è una scelta da dichiarare (D-T4-3) |
| **S26** | I due guard della predefinita guardano lo stato dopo (esiste una coppia mista?), non la differenza | — | **Scelta**: l'invariante è globale; una coppia mista che c'è già nasce solo da S24, e chiusa S24 è un difetto di dati che si corregge a mano. Si scrive nella nota |
| **S27** | `script.trgfn_doc_guard_emittente_ba` è montato su ordini, DDT, resi, commesse, contratti, offerte, preventivi e seriali; non su `vendite.fatture`, che ha `billing_account_id` ed `emittente_soggetto_ruolo_id` come `vendite.commesse` | Il BB, con i suoi argomenti (etichetta, colonna che identifica, colonna dell'emittente, codice). Il fermo dei temi trasversali lo ammette: poggia su un pezzo comune già fatto (§17) | **Difetto** il montaggio mancante. ⚠️ La seconda metà («una bozza resta all'azienda di prima quando il BA cambia azienda») vale per **tutte** le famiglie, non per la sola fattura: il guard giudica il documento quando lo si scrive, non quando il BA si sposta |
| **S28** | `trgfn_billing_account_guard_normalize` rifiuta solo il padre uguale a sé: nessun limite di livelli, nessun controllo dei cicli; il blocco per attività non fatturate scatta solo se il padre diventa vuoto, non se cambia | Il blocco dello stacco c'è già (`E_DISSOCIAZIONE_PARENT_CON_ATTIVITA`): basta giudicarci anche il cambio | **Difetto** il ciclo e il cambio di padre; il limite di livelli è una decisione di modello (D-T4-5) |
| **S29** | `billing_account.valuta_id` ed `emittenti_fiscali.valuta_id` (`integer`, nullable) senza FK; `fornitori` e `gestori` l'hanno verso `config.valute(id)` (`integer`) | Le FK gemelle di `fornitori` e `gestori` | **Difetto** |
| **S31** | `trgfn_billing_account_guard_admin_globale` e `trgfn_billing_account_link_ef` leggono l'utente con `script.fn_utente_di_sessione` dentro `EXCEPTION WHEN OTHERS THEN v_user_id := NULL`: un utente illeggibile diventa «nessun utente» e la riga passa | `fn_id_fiscale_bloccato` lascia già salire il rifiuto | **Difetto**: si toglie il blocco; `v_user_id integer` e `v_existing bigint` si ancorano |
| **S32** | `fn_lookup_utilities_per_ba(p_billing_account_id, p_ruolo_codice_soggetto)` non legge il BA: il ruolo arriva dal chiamante e non si confronta con `billing_account.soggetto_ruolo_id`; un id che non è un BA ricade sulla predefinita e risponde | Il ruolo vero sta sul BA. Chiamanti: `backend/apps/core/db/lookup_repository.py` e il pgTAP `test-fn-lookup-utilities-per-ba.sql` | **Difetto**; firma invariata (§5f) |
| **S33** (prima metà) | Senza sessione `fn_crea_billing_account` scrive il BA, i guard `z95` di albero e istanza lo giudicano sulla predefinita, e solo dopo la funzione scrive il collegamento con l'azienda chiesta: un figlio di un padre di un'altra azienda è rifiutato anche se la coppia finale è omogenea | — | **Difetto** (D-T4-9) |
| **S33** (seconda metà) | Con `usa_sequenza` spento `script.fn_generate_codice` restituisce `NULL` per contratto, e il rifiuto è il `NOT NULL` (23502) | Il generatore è un BB con 12 chiamanti: lo stesso caso vale per ogni tabella col codice generato | **Forma**, di tutta la famiglia: proposta in T11 (D-T4-10) |

### 24.2 Le decisioni per Tid

⚠️ **Riletto il 2026-11-26, su domanda di Tid**: di T4 era già deciso (§17.1, 2026-11-23) che si fa qui e che S27
monta il guard su `vendite.fatture` (D-T4-4 nella sua prima parte). Le altre righe sono **difetti** che si correggono
riusando pezzi esistenti (§24.1) e seguono la proposta, come nei giri 3-5. Restano a Tid **due scelte vere**: D-T4-5
(i livelli dell'albero) e D-T4-3 (b) (la predefinita si sostituisce con `UPDATE`); e la conferma dei due rinvii (la
bozza di ogni famiglia nel registro dei residui, D-T4-4; il codice con la sequenza spenta in T11, D-T4-10).

| # | Domanda | Proposta |
| --- | --- | --- |
| D-T4-1 | S2: la predefinita sceglie i BA da controllare con `fn_ba_ha_storia_emittente` | **Sì**. Effetto: un BA con soli ordini o DDT numerati blocca lo spostamento della predefinita; una fattura in bozza no, come dice la nota |
| D-T4-2 | S24: i guard sul singolo BA (albero e istanza) chiedono l'azienda per l'installazione, come quelli della predefinita | **Sì**, completa D-5. Il risolutore di sessione resta per gli altri lettori. I test 1 e 5 di `test-istanza-ba-gestore-globale-v1` si riscrivono |
| D-T4-3 | S25: (a) il trasformarsi di una riga da collegamento a predefinita, o il contrario, passa anche dai guard della predefinita; (b) la predefinita si sostituisce con `UPDATE` | **(a) sì**, come fa già il ramo dell'istanza. **(b) scelta dichiarata**: `DELETE` + `INSERT` resta rifiutato quando un BA scollegato ha storia, e la nota lo dice. L'alternativa, un giudizio differito a fine transazione, costa un trigger differito per un percorso che ha già una strada |
| D-T4-4 | S27: `vendite.fatture` monta `script.trgfn_doc_guard_emittente_ba('Fattura', 'numero', 'emittente_soggetto_ruolo_id', <codice>)` | **Già deciso** (Tid, 2026-11-23, §17.1), con `E_DOC_EMITTENTE_BA_INCOERENTE` come ordini e DDT. Prima del montaggio, il pgTAP della pipeline di fatturazione prova che il motore scrive sempre l'azienda del BA. La bozza di ogni famiglia che resta all'azienda di prima **non** entra in T4: tocca tutti i documenti di vendita (serve l'ok di Tid) e va nel registro dei residui |
| D-T4-5 | S28: quanti livelli ha l'albero dei BA | **a**: uno solo (un padre non ha padre, un figlio non fa da padre), che chiude anche i cicli; «la fattura va al padre diretto» resta vero senza ambiguità. **b**: più livelli, rifiutando i soli cicli. In tutti e due i casi il cambio di padre con attività non fatturate è rifiutato come lo stacco |
| D-T4-6 | S29: FK `valuta_id` → `config.valute(id)` su `billing_account` ed `emittenti_fiscali` | **Sì**, `ON UPDATE CASCADE` come le gemelle; prima si leggono gli orfani, che impedirebbero il vincolo |
| D-T4-7 | S31: via il blocco `EXCEPTION` dai due trigger | **Sì** |
| D-T4-8 | S32: il lookup rifiuta un BA che non c'è e un ruolo che non è quello del BA | **Sì**, firma invariata; i codici si cercano a catalogo prima di coniarne uno |
| D-T4-9 | S33: come si giudica l'albero e l'istanza di un BA nato senza sessione con l'azienda chiesta | **a**: i due guard sulla nascita del BA (`z95` albero e istanza) diventano differiti a fine transazione, quando il collegamento c'è. ⚠️ I pgTAP girano `IMMEDIATE`: il caso si prova con `SET CONSTRAINTS … DEFERRED` nel test. **b**: la funzione scrive il BA e il collegamento in un'istruzione sola (non si può: la FK va dal collegamento al BA) |
| D-T4-10 | S33: il codice mancante con la sequenza spenta | **In T11**: il caso è del generatore e dei suoi 12 chiamanti, non del BA |

### 24.3 Il piano del giro (⚠️ superato da §24.6, dopo le decisioni del 2026-11-26)

> Lo stato di questi passi lo tiene il piano a spunta del §0, fase 8: qui resta il contenuto del piano.

* Analisi sul catalogo, guide verificate, ciò che esiste già (2026-11-26, §24.1)
* Le due scelte D-T4-5 e D-T4-3 (b), e i due rinvii (Tid); il resto segue la proposta
* pgTAP rosso, un caso costruito per segnalazione
* changeSet (il range lo dà Tid), prova sullo scratch con `scripts/prova_changeset.py`
* la nota `_emittente-del-billing-account` (con il «Vedi anche» completo), `manual/billing_account`, le guide indietro
* apply e pgTAP (Tid); doc auto-generata rigenerata; commit

### 24.4 Le risposte di Tid (2026-11-26) e la storia che toccano

* **D-T4-3, la predefinita (Tid): «un BA non può cambiare emittente»; la predefinita non deve spostare i clienti.**
  L'idea di Tid: prima di togliere il flag alla predefinita, i BA senza collegamento si collegano tutti alla
  predefinita di oggi; solo dopo il flag si sposta. ⚠️ **È un cambio di modello**: revoca il ripiego «senza
  collegamento il BA segue la predefinita» (il movimento 4, «raggio N», di
  [brief-db-billing-account-cambio-emittente](../work-done/2026/brief-db-billing-account-cambio-emittente.md) §6.2,
  2026-08-26) e la nota `_emittente-del-billing-account` (terzo livello, quarto movimento). La forma decisa
  («un BA ha sempre il suo collegamento») è in §24.5. ⚠️ Ricadute da censire prima di costruire: il
  backend «sposta» un cliente cancellando il collegamento e creandone uno nuovo (§2.2 di quel brief), e la
  cancellazione lascerebbe un BA senza collegamento; i guard della predefinita sull'albero e sull'istanza
  (`fn_guard_*_gestore_globale`) non avrebbero più niente da cercare, e si ritirerebbero.
* **D-T4-4, le bozze (Tid): «se ci sono documenti il cliente non può cambiare azienda»; chi ha sbagliato cancella i
  documenti.** Qualunque documento di qualunque famiglia, **anche in bozza**, chiude il cambio d'azienda del BA.
  ⚠️ **Revoca** «conta solo il documento numerato, una bozza non blocca»
  ([brief-db-registri-di-numerazione-emittente-e-trasloco](../work-done/2026/brief-db-registri-di-numerazione-emittente-e-trasloco.md),
  2026-08-30) e **completa** D-1 **b** di brief-db-billing-account-cambio-emittente (2026-08-26): la finestra di
  correzione resta, ma solo finché il BA non ha nessun documento. Con questa regola la seconda metà di S27 (la bozza
  rimasta all'azienda di prima) non può più nascere: il rinvio al registro dei residui non serve. La sede della regola
  resta una, `anagrafiche.fn_ba_ha_storia_emittente`, che smette di chiedere il numero.
* **D-T4-10, il codice con la sequenza spenta (Tid): da correggere.** Sede proposta: T11, per tutti i 12 chiamanti
  del generatore.
* **D-T4-5, i livelli dell'albero: Tid chiede come nasce un padre di un padre**, e propone un solo padre per partita
  IVA o codice fiscale, forse con un flag «padre». La spiegazione e la proposta sono in chat (2026-11-26); ⚠️ la
  decisione esistente da rispettare o revocare:
  [analisi-critiche-modello-clienti-utilities-catasto](../work-done/2026/analisi-critiche-modello-clienti-utilities-catasto.md)
  §2.2 ha scartato un flag `fattura_aggregata` perché «creerebbe ridondanza e uno stato incoerente»: la semantica sta
  già in `parent_account_id`. Il motore di fatturazione legge un livello solo (`COALESCE(ba.parent_account_id, ba.id)`
  in `fn_build_fattura_key`, `fn_resolve_registro_documento`, `fn_resolve_termini_pagamento`).

### 24.5 Decise da Tid (2026-11-26)

| # | Decisione |
| --- | --- |
| D-T4-5 | **Un livello solo, senza flag**: chi ha un padre non fa da padre, chi fa da padre non ha un padre (i cicli diventano impossibili); **un solo padre per cliente e per azienda** (stessa identità fiscale, stesso emittente). Il cambio di padre con attività non fatturate è rifiutato come lo stacco. Rispetta la decisione di `analisi-critiche-modello-clienti-utilities-catasto` §2.2 (nessun flag: la semantica sta in `parent_account_id`) |
| D-T4-3 | **Ogni BA ha sempre il suo collegamento a un'azienda.** Nasce collegato all'azienda di chi lo crea, o alla predefinita se non c'è sessione; i BA esistenti senza collegamento si collegano una volta alla predefinita di oggi. La predefinita decide solo l'azienda dei BA che nasceranno: spostarla non cambia nessun cliente. Revoca il ripiego «senza collegamento segue la predefinita» (brief-db-billing-account-cambio-emittente §6.2, 2026-08-26) |
| D-T4-3 bis | **Un BA cambia azienda solo se non ha documenti** (Tid: «solo con documenti» è il divieto). La forma **b** di D-1 (2026-08-26) resta: la finestra di correzione c'è finché il BA non ha nessun documento |
| D-T4-4 | **Qualunque documento, anche in bozza, chiude il cambio d'azienda** (§24.4). S27: il guard dell'azienda montato su `vendite.fatture` (deciso il 2026-11-23) |
| D-T4-10 | Il codice con la sequenza spenta si corregge, in T11 (§24.4) |
| il resto | S2, S24, S25 (a), S29, S31, S32, S33 seguono la proposta di §24.2 |

**Che cosa ne segue sul modello** (letto sui corpi, 2026-11-26):

* Con ogni BA collegato il risolutore trova sempre il collegamento al primo livello: **S24 si chiude per costruzione**
  (sessione e installazione danno la stessa risposta), e così S26. I tre guard della predefinita (storia, albero,
  istanza, «raggio N») non hanno più niente da cercare: **si ritirano nello stesso giro**, coi rami del movimento 4
  dei tre trigger di `emittenti_fiscali_billing_account`. S2 si chiude con loro.
* Un BA senza collegamento diventa uno stato che il modello non ammette: lo presidia un controllo **a fine
  transazione** (il BA nasce, il collegamento arriva subito dopo), su `billing_account` e sulla cancellazione o lo
  spostamento di un collegamento. S25 (a) si chiude per costruzione: un collegamento non diventa più la predefinita.
* Lo spostamento di un BA fra due aziende (ammesso senza documenti) si fa **modificando** il collegamento, non
  cancellandolo: la cancellazione da sola lascerebbe il BA scollegato.
* `fn_crea_billing_account` con l'azienda chiesta trova già il collegamento scritto alla nascita (di chi agisce o della
  predefinita) e lo **corregge** se diverso, invece di rifiutare (§24.1, S33).
* La «storia» diventa «qualunque documento»: `anagrafiche.fn_ba_ha_storia_emittente` e
  `anagrafiche.fn_get_storia_emittente_ba` smettono di chiedere il numero; la sede resta una.

**Richiesta al team BE/FE** (✅ girata dopo l'apply; esito in §26.1 e D-BE-3). Il censimento: «censisci chi scrive o
cancella `anagrafiche.emittenti_fiscali_billing_account` e chi conta sul BA senza collegamento, o sulla cancellazione
di un BA». I file già noti:

* `backend/apps/anagrafiche/db/emittenti_fiscali_repository.py`, `create_mapping` e `delete_mapping` (righe 470-500 al
  2026-11-26): lo spostamento di un cliente diventa un `UPDATE` di `emittente_soggetto_ruolo_id` sul collegamento; la
  cancellazione di un collegamento di un BA è rifiutata; la frase del blocco per storia nomina anche le bozze;
* la lista dei collegamenti senza cestino (`script.fn_check_ba_cambio_emittente` col ramo «billing account NULL»
  resta finché la lista lo legge); il drawer «Gestisci billing account» non toglie più collegamenti;
* le pagine API in `docs/it/backend/` che descrivono la cancellazione di un collegamento;
* `emittenti_fiscali_service.py` riga 311 (nomina il guard ritirato);
* le policy dei sette codici nuovi (fatte, `8e0ced5b2`, 2026-11-27).

### 24.6 Il piano del giro, dopo le decisioni

> Lo stato di questi passi lo tiene il piano a spunta del §0, fase 8: qui resta il contenuto del piano.

* Le decisioni (§24.5)
* pgTAP rosso: un caso costruito per ogni regola (§24.7) (la nascita senza sessione collegata alla predefinita; il BA senza
  collegamento rifiutato a fine transazione; la predefinita che si sposta senza toccare nessuno; la bozza che blocca;
  lo spostamento per modifica; il padre di un padre, il ciclo, il secondo padre per cliente e azienda, il cambio di
  padre con attività; la fattura con l'azienda sbagliata; la valuta inesistente; l'utente illeggibile; il lookup con
  BA o ruolo sbagliati; la creazione senza sessione con l'azienda chiesta)
* changeSet (range da Tid, `20261126-26 … -41`), prova sullo scratch; i pgTAP che il ritiro dei guard della predefinita rompe,
  riscritti nello stesso changeSet (`test-istanza-ba-gestore-globale-v1` e i gemelli)
* la nota `_emittente-del-billing-account` riscritta (due livelli, tre movimenti, «Vedi anche» completo),
  `manual/billing_account`, le pagine delle funzioni ritirate, le guide indietro
* apply e pgTAP (Tid); commit («DB: anagrafiche giro 6 (T4)», PR #259)
* doc auto-generata rigenerata, nello stesso commit: la scheda di `fn_check_ba_padre` c'è, quelle degli oggetti
  ritirati no, `index.ci.md` non linka più le pagine ritirate
* la richiesta al BE (§24.5)

### 24.7 Che cosa è scritto (giro 6: chiuso lato DB il 2026-11-26)

Range dei changeSet: `20261126-26 … -40` (Tid, 2026-11-26: «il primo progressivo libero, altri cantieri fermi»),
occupato per intero con segnaposto lo stesso giorno. Il giro si costruisce in due blocchi: **A** i difetti
indipendenti (S28, S31, S29, S32, S27), **B** il modello «ogni BA ha sempre il suo collegamento».

* ✅ **S28, l'albero a un livello** (`-37`, 2026-11-26): `anagrafiche.fn_check_ba_padre` (SECURITY DEFINER, i motivi
  `E_PARENT_CON_PADRE`, `E_PARENT_HA_FIGLI`, `E_PARENT_SECONDO_PADRE`) chiamata da
  `trgfn_billing_account_guard_normalize` quando il padre nasce o cambia; lo stacco con attività non fatturate vale
  anche per il cambio. Codici in coda ai due cataloghi (messaggi `1550 … 1552`), la frase di
  `E_DISSOCIAZIONE_PARENT_CON_ATTIVITA` riscritta. pgTAP nuovo `anagrafiche/test-billing-account-albero-un-livello-v1`:
  senza 1 ok / 5 rossi, con 6/6; `test-billing-account-guard-parent` e `test-guard-albero-ba-omogeneo-v1` invariati.
  Prova sullo scratch col seed dei codici simulato (lo script non carica i CSV: il caricatore lo prova l'apply).
  Fatto del 2026-11-26: su scratch e dbdev nessun albero fuori dalla regola nuova.
* ✅ **S31, l'utente illeggibile** (`-28`, 2026-11-26): `trgfn_billing_account_guard_admin_globale` senza il blocco
  `EXCEPTION`, `v_user_id` ancorata. pgTAP nuovo `anagrafiche/test-billing-account-utente-illeggibile-v1`: il test 1
  (il BA con `app.current_user_id` illeggibile è rifiutato) rosso senza, verde con; il test 2 (nessun `EXCEPTION WHEN
  OTHERS` nei due trigger) resta rosso finché `-27` non riscrive `trgfn_billing_account_link_ef`.
  `test-billing-account-auto-link-ef` invariato.
* ✅ **S29, la valuta** (`-38`, 2026-11-26): `fk_billing_account_valute` e `fk_emittenti_fiscali_valute` verso
  `config.valute(id)`, `ON UPDATE CASCADE`; nella politica degli indici `SENZA_INDICE` per le due e per la gemella
  `fk_fornitori_valute`, che era `DA_DECIDERE` (stesso significato). Fatto del 2026-11-26: nessun orfano su scratch e
  dbdev. pgTAP nuovo `anagrafiche/test-valuta-fk-billing-account-emittente-v1`: senza 0/3, con 3/3.
* ✅ **S32, il lookup** (`-39`, 2026-11-26): `fn_lookup_utilities_per_ba` legge il ruolo del BA e rifiuta un id che non
  è un BA e un ruolo che non è il suo (`E_PARAMETRO_INVALIDO`); firma invariata. pgTAP nuovo
  `anagrafiche/test-fn-lookup-utilities-per-ba-legge-il-ba-v1`: senza 1/3, con 3/3; il vecchio
  `test-fn-lookup-utilities-per-ba` invariato (7/7). ⚠️ Debito di quel test, non di questo giro: i casi 4-7 dipendono
  dai dati della macchina e degradano a «soft-pass» (regola zero, corollario sui test).
* ✅ **S27, la fattura** (`-36`, 2026-11-26): `script.trgfn_doc_guard_emittente_ba` montato su `vendite.fatture`
  (`'Fattura', 'numero', 'emittente_soggetto_ruolo_id', 'E_DOC_EMITTENTE_BA_INCOERENTE'`). pgTAP nuovo
  `vendite/test-fatture-guard-emittente-ba-v1`: senza 0/3, con 3/3; invariati `test-chiave-fattura-tre-specchi-v1`,
  `test-lotto-rilancio-emittente-del-lotto-v1`, `test-registri-per-emittente-v1`,
  `test-ricalcola-totali-fattura-arrotondamento` (il motore scrive l'azienda del BA).
* ⚠️ *Superato: il blocco B è scritto, provato e applicato più sotto («Blocco B scritto», «Blocco B provato»,
  «Applicato»).* ⏳ **Blocco B**, il modello «ogni BA ha sempre il suo collegamento» (`-26`, `-27`, `-29 … -35`): da scrivere.

#### 24.7.1 Il blocco B, letto prima di scrivere (2026-11-26): tre fatti che ne cambiano la portata

D-T4-11 decisa da Tid il 2026-11-26: **a**, un BA nasce solo se esiste almeno un'azienda (senza, la nascita è
rifiutata per la predefinita mancante); lo scenario «0 emittenti» di `script.fn_check_user_can_create_ba`
(2026-04-08) non vale più per la nascita di un BA.

1. **La FK del collegamento non ha `ON DELETE`** (`fk_emittenti_fiscali_billing_account_ba`): oggi per cancellare un
   BA se ne cancella prima il collegamento. Vietare la cancellazione del collegamento di un BA vivo bloccherebbe anche
   la cancellazione del BA. Forma: la FK diventa `ON DELETE CASCADE` (`-40`, in `00_schema`), e un guard immediato
   vieta di cancellare il collegamento di un BA che esiste ancora o di spostarlo su un altro conto. Il controllo a fine
   transazione non serve più.
2. **La lista dei collegamenti del backend spegne il cestino con il motivo letto dal DB**
   (`backend/apps/anagrafiche/db/emittenti_fiscali_repository.py`, `sql_lateral_primo_motivo` su
   `script.fn_check_ba_cambio_emittente`, righe 382-421 al 2026-11-26). Con la regola nuova il collegamento di un BA
   non si cancella **mai**: il motivo del cestino è un altro, e va in una `fn_check_*` che il guard e la lista leggono
   insieme (linee-guida-sql §12.5.2). Richiesta al BE: la lista legge la check nuova.
3. **I guard della predefinita sono quattro, non tre**: c'è anche `anagrafiche.fn_guard_clienti_chiave_unica_gestore_globale`
   (la chiave del cliente manuale contiene l'azienda del BA), chiamata da `trgfn_efba_guard_clienti_chiave` per la riga
   di default. Si ritira con gli altri. `backend/apps/anagrafiche/services/emittenti_fiscali_service.py` nomina
   `fn_guard_ba_gestore_globale_storia` (riga 311 al 2026-11-26): da censire nella richiesta al BE.

**S33, un fatto nuovo su D-T4-9**: rendere differiti i guard di nascita sposta l'errore al COMMIT anche per l'app che
crea un BA con un padre di un'altra azienda (un errore ordinario di chi compila). Decide Tid: differire, oppure tenere
i guard immediati e dichiarare il limite della creazione senza sessione con un'azienda chiesta diversa dalla
predefinita e un padre su quell'azienda.

**Risposte di Tid sui tre fatti (2026-11-26)**

* **1. Il billing account non si cancella** (Tid: «il cliente è giusto che sia non cancellabile, c'è la possibilità di
  mettere lo stato ad annullato, usiamo quello»). Letto sul catalogo: `billing_account` non ha uno stato (solo
  `valido_dal`, `valido_al`); lo stato è del cliente (`clienti.stato_cliente_id` → `config.stati_cliente`, fra cui
  `AN` «annulla servizio»), e un BA ha un solo cliente. Nessuna funzione del DB e nessun punto del backend cancellano un
  BA; lo fanno tre pgTAP (`test-billing-account-guard-parent`, `test-istanza-nasce-col-ba-v1`,
  `test-fn-disdetta-cliente`). Ne segue: **niente `ON DELETE CASCADE`** (il punto 1 di §24.7.1 è superato); un guard
  rifiuta la cancellazione di un BA, e il collegamento di un BA non si cancella e non si sposta su un altro conto. Il
  `-40` resta per il guard sulla cancellazione del BA.
* **2. Il cestino della lista dei collegamenti** (Tid: «allinearsi al cambio stato»): da confermare la lettura, in chat. ⚠️ Chiuso da D-BE-3 (§26.2): la scheda è in consultazione.
* **3. Il quarto guard della predefinita** (chiave unica del cliente manuale): Tid ha chiesto una spiegazione, in chat.
  Non è una decisione: con ogni BA collegato quel guard non ha più niente da cercare e si ritira con gli altri tre.
* **4. S33: b** (Tid). I guard di nascita restano immediati; il limite (creazione senza sessione, con un'azienda chiesta
  diversa dalla predefinita e un padre su quell'azienda) si scrive nella pagina di `fn_crea_billing_account` e nella
  nota. Il `-35` torna libero come riserva.

**Verifica degli YAML scritti (su richiesta di Tid, 2026-11-26)**, su `-26`, `-28`, `-36`, `-37`, `-38`, `-39`:
`guardrail_forme_changeset` aveva un solo rilievo, il `RETURNS TABLE` del `-39` coi tipi sciolti dal catalogo
(`id-senza-type` su `utility_id`). Lì il tipo resta esplicito con la ragione scritta: è la firma che il backend
legge, e i valori sono cast (`u.id::bigint` su un `integer`) o uscite di funzione, non il riflesso di una colonna
(§5f, §5g). Ogni altro tipo nudo ha la ragione sulla riga sopra (motivi, esiti, conteggi, il giorno operativo, la
riga di una SELECT statica). `guardrail_comment_al_presente` e `guardrail_run_on_change`: puliti. Tutti gli YAML si
leggono. Il `-39` riprovato dopo il ritocco: invariato (3/3).

* ✅ **D-T4-4, la storia è qualunque documento** (`-26`, 2026-11-26): `fn_ba_ha_storia_emittente` e
  `fn_get_storia_emittente_ba` non chiedono più il numero; firma e `RETURNS TABLE` ri-ancorati. La frase e la causa di
  `E_BA_EMITTENTE_CON_STORIA` dicono «documenti», non «documenti numerati». Il pgTAP
  `test-ba-storia-solo-numerati-v1` asseriva la regola revocata: riscritto (test 2 e 3: la bozza fa storia, il cambio
  è respinto) e rinominato `test-ba-storia-qualunque-documento-v1` (`git mv`): senza 5/7, con 7/7.
  `test-ba-cambio-emittente-storia-v1` invariato (14/14). ⚠️ Tre pagine `manual/` citano il nome vecchio e la regola
  vecchia (`fn_guard_ba_cambio_emittente`, `fn_ba_ha_storia_emittente`, `fn_get_storia_emittente_ba`): si correggono
  nel giro della documentazione.
* ✅ **Blocco B scritto** (2026-11-26; ⚠️ il «da adeguare» e il «fatto nuovo per Tid» qui sotto sono superati da
  «Blocco B provato» e da D-T4-12, più sotto): `-27` (la nascita sempre collegata: azienda di chi agisce, o predefinita senza
  sessione; senza aziende `E_EMITTENTE_DEFAULT_MISSING`; senza il blocco `EXCEPTION`, la seconda metà di S31), `-29`
  (i BA scollegati collegati alla predefinita di oggi), `-30` e `-31` (il collegamento non si cancella e non passa a un
  altro conto: il building block «rifiuta sempre», `E_BA_COLLEGAMENTO_NON_SI_TOGLIE`, `E_BA_COLLEGAMENTO_NON_SI_SPOSTA`),
  `-32` (i quattro trigger del collegamento senza i rami della predefinita), `-33` (ritiro dei quattro guard della
  predefinita), `-34` (`fn_crea_billing_account` senza sessione modifica il collegamento nato; il limite di S33 nel
  COMMENT), `-40` (il BA non si cancella: «rifiuta sempre», `E_BA_NON_SI_CANCELLA`). Codici in coda ai cataloghi
  (messaggi `1553 … 1555`). Il `-35` resta di riserva. Prova sullo scratch, coi codici simulati: il pgTAP nuovo
  `anagrafiche/test-billing-account-sempre-collegato-v1` senza 3/9, con 9/9; verdi con l'estratto
  `test-billing-account-auto-link-ef` (il test 1 adeguato: senza sessione il BA nasce collegato alla predefinita),
  `test-billing-account-utente-illeggibile-v1` (2/2), `test-ba-storia-qualunque-documento-v1`,
  `test-ba-cambio-emittente-storia-v1`.
  **Da adeguare, perché descrivono la regola di prima**: `test-istanza-ba-gestore-globale-v1` (prova i guard ritirati:
  si ritira, il caso utile lo coprono i test 7-8 del nuovo), `test-guard-albero-ba-omogeneo-v1` (test 5, la
  cancellazione del collegamento), `test-istanza-nasce-col-ba-v1` (test 3-4, la cancellazione del BA),
  `test-cliente-manuale-chiave-unica-v1`, `test-emittenti-fiscali`, `test-billing-account-guard-parent` (si
  interrompono), `test-fn-disdetta-cliente` (lo script non lo corre: la prima istruzione non è `BEGIN`).
  ⚠️ **Fatto nuovo per Tid**: col BA che non si cancella, `trg_billing_account_z90_require_istanza_ha_ba_dlt` (un'istanza
  non resta senza BA, `E_ISTANZA_SENZA_BA`), che scatta solo alla cancellazione di un BA, non ha più un caso: da
  decidere se ritirarlo in questo giro.
* ✅ **Blocco B provato** (2026-11-26, sullo scratch, tutti i changeSet del giro insieme, coi codici simulati). La
  prova ha trovato un difetto del `-34`, corretto: l'`UPDATE` del collegamento scriveva `billing_account_id` senza
  alias, ambiguo con la colonna omonima del `RETURNS TABLE` (42702). **pgTAP adeguati al contratto nuovo**, con la
  ragione scritta sopra: `test-billing-account-auto-link-ef` (1), `test-cliente-manuale-chiave-unica-v1` (25a, 25: la
  predefinita non cambia la chiave di nessuno), `test-guard-albero-ba-omogeneo-v1` (5: la cancellazione del
  collegamento è rifiutata; 10-11: la predefinita si sposta senza toccare l'albero), `test-emittenti-fiscali` (8, 9,
  12, 13: il BA nasce collegato, il cambio d'azienda si fa modificando il collegamento), `test-istanza-nasce-col-ba-v1`
  (3, 4: `E_BA_NON_SI_CANCELLA`), `test-fn-crea-cliente-v1` (6: senza sessione il legame è alla predefinita),
  `rls/test-rls-clienti` (il secondo BA del mondo A si porta all'azienda di A modificandone il collegamento),
  `test-billing-account-guard-parent` e `script/test-fn-disdetta-cliente` (tolte le cancellazioni di BA e collegamenti:
  la seconda era una pulizia in autocommit prima del `BEGIN`). **Ritirato** `test-istanza-ba-gestore-globale-v1` (`git
  rm`): provava i quattro guard ritirati. Esito: verdi con l'estratto tutti i pgTAP del censimento (una
  quarantina, §24.7); i rossi che restano (`test-cliente-manuale-chiave-unica-v1` 1,
  `test-billing-account-guard-cf-confrontabile-v1` 1, `test-distinta-numerazione-registro-v1` 2,
  `test-rls-billing-account-returning-secondo-emittente` 1) ci sono uguali senza l'estratto: da owner, non del giro.
* ⚠️ *Superato: la documentazione, D-T4-12, apply e pgTAP sono fatti più sotto; resta solo il passaggio al BE (§24.8).*
  **Restava del giro 6**: la documentazione, la decisione di Tid su
  `trg_billing_account_z90_require_istanza_ha_ba_dlt`, il passaggio al BE (§24.5), apply e pgTAP (Tid).
* ✅ **Applicato** `-26 … -40` su scratch e dbdev (letto sul `databasechangelog`, 2026-11-26). Correzioni dei pgTAP
  trovate da Tid col runner: `test-cliente-manuale-chiave-unica-v1` 25a (il BA va sulla terza azienda *dopo* la nascita
  del cliente, dentro la finestra differita: prima, come operatore, la RLS non glielo faceva più vedere, `E_CODICE`
  da `trgfn_clienti_sync_utility_from_ba`; la prova da owner non lo vede), `test-valuta-fk-billing-account-emittente-v1`
  1 (la tabella puntata per OID: `regclass::text` dipende dal `search_path`). ✅ Verdi col runner (Tid, 2026-11-26).
* ✅ **D-T4-12, il guard della cancellazione del BA sull'istanza: ritirato** (Tid, 2026-11-26), `-35`:
  `trg_billing_account_z90_require_istanza_ha_ba_dlt` e la sua funzione; restano `fn_guard_istanza_ha_ba` ed
  `E_ISTANZA_SENZA_BA` (la nascita dell'istanza). La nota di `automation_lock_columns.csv` (le due righe della coppia
  del BA) nomina ora il rifiuto della cancellazione del BA.
* ✅ **La documentazione** (2026-11-26, 51 file sotto `docs/it`, letta a campione): riscritta la nota
  `_emittente-del-billing-account`, aggiornata `_chiave-unica-cliente`, 41 pagine `manual/` (anagrafiche, script,
  vendite), creata `manual/fn_check_ba_padre`, tolte con `git rm` le cinque pagine degli oggetti ritirati, cinque guide
  (`generazione-cliente`, `emittenti-fiscali`, `soggetti-e-ruoli-anagrafici`, `gestione-delle-istanze-utility`,
  `fatturazione`). Nelle righe aggiunte nessun brief, id di changeSet o cronaca datata. Intestazioni dei pgTAP
  allineate (`test-billing-account-albero-un-livello-v1`, `test-istanza-nasce-col-ba-v1`).
* ✅ **`-41`** (scritto e provato il 2026-11-26; applicato da Tid, test verdi, lo stesso giorno): i COMMENT al presente di `fn_guard_istanza_ha_ba`,
  `fn_guard_istanza_ba_emittente`, `script.fn_get_ba_emittente_sr_id_installazione`,
  `script.fn_check_ba_cambio_emittente`, e il commento del ramo NULL nel corpo di `fn_ba_ha_storia_emittente`
  (rimandavano agli oggetti ritirati o alla regola del documento numerato).
* **Debito residuo, letto dalla revisione della doc** (non del giro): `script/manual/fn_check_user_can_create_ba.md` e
  `fn_get_ba_emittente_sr_id.md` fuori standard di forma (titoli, cronaca), `famiglie_documento.md` col «Vedi anche»
  malformato: vanno con T11 (§24.8).
* Il passaggio al BE: §24.5.
* ✅ **Confermato da Tid** (2026-11-26): «il cliente si chiude annullandolo» vale come scritto nelle guide. Nel
  percorso degli stati `AN` si raggiunge solo da pre-contrattuale e attivo; un cliente sospeso o chiuso, se è stato una
  fornitura, si chiude col suo ciclo di vita.

### 24.8 Che cosa resta del giro 6 (2026-11-26)

* ✅ DB: `20261126-26 … -41` applicati su scratch e dbdev, pgTAP verdi col runner (Tid). Il range si chiude a `-41`
  (`-40` e `-41` usati: il guard della cancellazione del BA e i COMMENT al presente); nessun segnaposto avanzato.
* ✅ Commit (2026-11-26, «DB: anagrafiche giro 6 (T4)»).
* ✅ Il passaggio al BE (§24.5): policy dei sette codici (`8e0ced5b2`) e censimento applicativo fatti (team BE/FE,
  2026-11-27, §26.1); la scheda «Billing account» in consultazione (D-BE-3, §26.2).
* Debito residuo, non del giro: le pagine fuori forma (§24.7), con T11; i casi 4-7 di
  `test-fn-lookup-utilities-per-ba` che dipendono dai dati della macchina.
* ✅ Il rosso del rubinetto degli accumulatori sul `-39`: chiuso col `-42` (2026-11-27, §24.9); la sua richiesta al BE è evasa (`8e0ced5b2`, 2026-11-27, esito in coda a §24.9).

### 24.9 Il rosso del rubinetto: il billing account che non c'è ha il suo codice (2026-11-27)

**Il fatto.** In CI (`scripts/codici-errore-baseline.sh`, il passo B-7) il giro 6 è rosso:
`E_PARAMETRO_INVALIDO` ha acquistato la famiglia `NOT_FOUND`. Il punto è il ramo `IF NOT FOUND` che il `-39` (S32) ha
messo in `anagrafiche.fn_lookup_utilities_per_ba`: un id ben formato che non è un billing account, o che chi chiama
non vede (la funzione è INVOKER), sollevava `E_PARAMETRO_INVALIDO`. Quel codice (`DATO_ERRATO`) copre la forma dei
parametri (NULL, `<= 0`, vuoto, fuori elenco); «la cosa indicata non esiste» è la classe `NON_TROVATO` (api.md
§Tassonomia errori). Nel catalogo non c'era un codice per il billing account non trovato. Il secondo ramo del `-39`
(il ruolo che non è quello del BA) resta `E_PARAMETRO_INVALIDO`: è un valore sbagliato del chiamante.

**Decisione di Tid** (2026-11-27): codice nuovo, non baseline allargata.

**Guide verificate** (`guide_coinvolte.py` sul `-42` e sul pgTAP, 2026-11-27): 21 guide, raccolte dagli oggetti che il
corpo nomina; nessuna descrive il lookup delle utility né i suoi rifiuti (`emittenti-fiscali`, `generazione-cliente`,
`soggetti-e-ruoli-anagrafici`, `pgtap-come-si-scrive-un-test` lette sul punto): **coerenti**. La funzione resta orfana
di guida, come al `-39`: è un dettaglio del lookup, non un concetto del dominio.

**Che cosa è scritto** (2026-11-27; applicato da Tid su scratch e dbdev, pgTAP verde col runner, `codici-errore-baseline.sh`
sullo scratch senza accumuli né rientrati, doc auto-generata rigenerata, lo stesso giorno):

* `20261126-42-update-fn-lookup-utilities-per-ba-ba-non-trovato`: il corpo vivo del catalogo (uguale al `-39`), cambiano
  il ramo `IF NOT FOUND` (`E_BILLING_ACCOUNT_NOT_FOUND`, l'id nel VARIADIC) e il COMMENT; attributi vivi invariati
  (STABLE, INVOKER, `COST 100`, `ROWS 1000`, nessuna `SET`). Firma invariata.
* `E_BILLING_ACCOUNT_NOT_FOUND` (`NON_TROVATO`) in `codici_errore.csv`, il messaggio in `messaggi_errore.csv` (id 1556).
* pgTAP `test-fn-lookup-utilities-per-ba-legge-il-ba-v1`: i test 1 e 2 asseriscono il **codice** con
  `dbops.fn_pgtap_codice_errore` (prima il testo). Prova sullo scratch (`prova_changeset.py`, con la riga del codice
  seminata nella stessa transazione): senza 2/3, con 3/3; catalogo identico dopo il `ROLLBACK`. Gli altri due pgTAP che
  nominano la funzione (`test-fn-lookup-utilities-per-ba`, `vendite/test-parametri-importo-utility-v1`) non asseriscono il
  ramo cambiato.
* `manual/fn_lookup_utilities_per_ba`: il codice nuovo nei rifiuti e nei codici errore.
* Baseline B-7 (`db/baseline-codici-errore-famiglie.tsv`), solo le righe di questo giro: `E_PARAMETRO_INVALIDO` torna
  a `ENUM,PARAMETRO,VALORE_ATTESO` (270 punti, misurati: 271 sullo scratch col `-39`, meno il ramo spostato);
  `E_BILLING_ACCOUNT_NOT_FOUND NOT_FOUND 1` aggiunta; tolte `E_ALBERO_EMITTENTE_MISTO` ed `E_ISTANZA_EMITTENTI_DIVERSI`,
  i due blu dello stesso rosso: il giro 6 ha riscritto `fn_guard_albero_ba_emittente` e `fn_guard_istanza_ba_emittente`,
  e i loro punti stanno ora sotto guardie che la misura legge IGNOTO (escono dallo scatto). Le altre differenze fra la
  baseline e lo scatto dello scratch (codici nuovi di altri cantieri, conteggi) non sono di questo giro e restano.
  ⚠️ Il confronto torna verde solo con il `-42` applicato: finché non lo è, sullo scratch il rosso resta.

**Richiesta al team BE/FE** (dopo l'apply del `-42`):

* rigenerare `error_policies_generated.py` (`./manage-env.sh genera_error_policies`): il codice nuovo è `NON_TROVATO`;
* il lookup delle utility di un BA (`GET` delle utility del billing account, `BillingAccountUtilitiesView`,
  `backend/apps/core/db/lookup_repository.py`) su un BA inesistente o fuori perimetro risponde ora **404**
  `E_BILLING_ACCOUNT_NOT_FOUND`, non più 400 `E_PARAMETRO_INVALIDO`. **Censisci chi chiama
  `anagrafiche.fn_lookup_utilities_per_ba` e chi conta su quel 400** (test, mock, rami del frontend sull'esito); i due
  file citati sono quelli noti, non l'elenco chiuso;
* `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md` (la sezione del lookup): il 404 fra le risposte.

**Risposta del BE** (2026-11-27). ✅ Policy rigenerate, ripiego senza `%s`, manuale del lookup: commit `8e0ced5b2`. Per
decisione di Tid lo stesso codice vale per **ogni** punto del BE che risponde «il billing account non risulta»
(inesistente o fuori perimetro, che la RLS non distingue):

* `BillingAccountService.list_utilities_for_ba`, `get_lookup_by_id` e il BB `categoria_cliente_da_query`
  (`/parameters/settings/`, `/pricing/limiti-utente/`): prima `E_ANAG_NOT_FOUND` (`8e0ced5b2`);
* i cinque form-defaults di `vendite_form_defaults_service` (contratto, offerta, ordine, DDT, preventivo): prima
  `E_VENDITE_NOT_FOUND`, ognuno con la sua copia del controllo; ora passano dal BB `get_lookup_by_id`;
* `PricingDiagnoseService.diagnose` (prima `E_VENDITE_NOT_FOUND`) e il BA indicato nella creazione di un cliente
  (`ClientiService._validate_billing_account`, prima `E_ANAG_NOT_FOUND`).

Il controllo sta in un posto solo, il BB `richiedi_billing_account_trovato` (`billing_account_service.py`, regola del
2, ok Tid 2026-11-27): i cinque punti erano cinque copie con tre codici.

Restano col loro codice, perché sono un altro caso: il BA **scritto in un payload** di pratica, commessa e preventivo
(BB `istanza_del_billing_account`, 400 sul campo col codice di validazione del dominio) e la FK
`fk_offerte_commerciali_billing_account` tradotta in `E_VENDITE_FK`. Nessun ramo del frontend legge i codici vecchi.

## 25. T8 — ruoli d'impresa, conti, emittente (2026-11-26: analisi letta sul catalogo; 2026-11-27: tre giri, decisi, applicati, committati)

Il perimetro è S12, S13, S15 (la parte che serve), S18, S54, S55, S56, S57, R-BE3 e R-BE4 (§17). S53 resta a T12. Corpi,
trigger, vincoli e COMMENT letti sul catalogo dello scratch (`zeroerp_ruoli`) il 2026-11-26, confrontati con dbdev dove
serviva; sul backend solo chi chiama, in sola lettura. Nessuna misura sui dati entra come motivo.

**La forma: T8 si divide in tre giri** (D-T8-0, §25.5), come T7. Le tre famiglie non condividono oggetti e
ognuna ha le sue decisioni: **T8a** i conti bancari (S18, S55, R-BE4), **T8b** l'emittente (S54, e il §15.2
dell'emittente), **T8c** i ruoli d'impresa (S12, S13, S56, S57, R-BE3). Perché l'ordine T8c, T8b, T8a: T8c porta il fatto di
§25.1 e tocca gli stessi ruoli di T12; T8b è il più piccolo; T8a il più largo.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 20 oggetti, 2026-11-26):

| Guida o nota | Esito |
| --- | --- |
| [gestione-conti-bancari](../../guide/gestione-conti-bancari.md) | **coerente** col codice di oggi: i limiti di §«Che cosa il database non tiene» sono la fotografia del giro 0d (2026-11-22), non decisioni. **Indietro** per ogni proposta accettata di T8a (§«Il registro degli IBAN», §«I due legami», §«Che cosa si spegne», §«I mandati SEPA»). Se D-T8a-7 è **b**, «la validità non conta» per il predefinito diventa una decisione da scrivere |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) §1 | **sbagliata**: dice che `fn_get_emittente_fiscale_pk` e `_id` passano da una chiave all'altra dell'emittente; prendono tutte e due un `billing_account_id`. Si riscrive in T8b. §«Il codice» coerente |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **coerente** (SR contro PK, conti, «ogni specializzazione controlla il tipo»). **Indietro** con S56a (il soggetto della specializzazione non si sposta, non lo dice) e §5b («punta alla specializzazione quando conta il tipo», con D-T8c-3). Il legame reseller–BA non è descritto: manca. ⚠️ D-T8c-3 e il legame reseller–BA sono passati a [brief-db-reseller](brief-db-reseller.md); per T8c §5b va letto con D-T8c-9 (§25.7) |
| [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md) | **coerente** sul verso diretto di PSP e canali d'incasso; **indietro** dopo S13 (un PSP con enti attivi non si spegne né si cancella) e D-T8a-5 (il verso del legame) |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) §«Soggetto gestore» | **coerente** («singleton»): è il codice a tenerlo debole (S57a) |
| [automazione-db](../../guide/automazione-db.md) | **coerente**: §4.8 (`CODICE_MAIUSCOLO`, base di S54c) e la riga della FK verso una UNIQUE non-PK che genera il `require_attivo` (base di D-T8c-3 e S56b) |
| nota [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md) | **coerente**; non dice cosa fa il risolutore con un id che non è un BA (con D-T8b-1 **a** si aggiunge). ⚠️ Indietro i **COMMENT** di `script.fn_get_ba_emittente_sr_id` e `fn_get_emittente_fiscale_id` («un BA che resta senza legame», «BA esistente ma non mappato»): il `-41` del giro 6 non li ha ripresi |
| `configurazione-e-gestione-parametri`, `iva-risolutore-di-riga`, `contratto-guc-app`, `pgtap-come-si-scrive-un-test` | nessuna frase sul perimetro: **coerenti** per assenza |

**Orfani**: `resellers_billing_account` è un concetto di dominio (il reseller di una fornitura nel tempo) senza guida:
va in `soggetti-e-ruoli-anagrafici`. `vendite.fn_build_fattura_key` va nel «Vedi anche» di `fatturazione`.
`gestori_utilities` e le due funzioni del fornitore dipendono da D-T8c-8 e D-T8c-6 (⚠️ le due funzioni ora da D-18 di
[analisi-simmetria-ordini-acquisto](analisi-simmetria-ordini-acquisto.md), §25.5); `trgfn_resellers_guard_attivo` è
un dettaglio interno, che si ritira se D-T8c-3 è la FK. ⚠️ Il reseller, i suoi orfani e la riga di
`soggetti-e-ruoli-anagrafici` sul legame reseller–BA sono passati a [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27).

### 25.1 Un fatto nuovo, fuori elenco: il guard di ruolo montato due volte su un database ricostruito

Riletto sul catalogo il 2026-11-26. Sullo **scratch** sei specializzazioni (`clienti`, `emittenti_fiscali`, `fornitori`,
`gestori`, `resellers`, `vettori`) hanno due trigger sulla stessa funzione di guard: `trg_<t>_guard_ruolo_<r>_ins_upd`
e il vecchio `trg_<t>_ins_upd_check_ruolo_<r>`. Su **dbdev** solo il primo. Causa: `20251205-03` fa `DROP TRIGGER IF
EXISTS trg_<t>_check_ruolo_<r>_ins_upd`, ma il nome nato dalla prima generazione è `trg_<t>_ins_upd_check_ruolo_<r>`.
Effetto: in CI e su ogni installazione nuova il guard gira due volte (innocuo, ma è una divergenza fra dev e CI, e
un pgTAP che conta i trigger di una tabella vede numeri diversi). Correzione: un changeSet in `20_code` con i sei `DROP
TRIGGER IF EXISTS` del nome vero; nessuna decisione, ma tocca clienti ed emittenti, fuori da T8: si propone nel primo
giro di T8 (T8c).

### 25.2 T8a — i conti bancari (S18, S55, R-BE4)

Esiste già: `trgfn_conti_bancari_normalize`, `uq_conti_bancari_iban`, i CHECK di IBAN, BIC e paese; su ognuno dei due
legami il guard «conto attivo» (`E_CONTO_BANCARIO`, immediato) e il REQUIRE dell'automazione ATTIVO (differito).
Nessuna delle quattro tabelle ha lock di colonna; nessuna è in `tabelle_gestibili`. pgTAP: `test-conto-incasso-un-solo-soggetto`,
`test_fn_get_conto_bancario_predefinito`, `test-conti-bancari-istanza-cascata`, `test_vw_conti_bancari_per_ruolo_gestore`,
`create-soggetto-bank-branches`; nessuno prova `E_CONTO_BANCARIO`, la normalizzazione, il guard SEPA, `uso`, il paese,
il predefinito bloccato.

| # | Il catalogo oggi | Natura | Proposta |
| --- | --- | --- | --- |
| S18a «conto attivo» in due sedi | regge: guard `BEFORE` e REQUIRE differito dicono la stessa cosa, il differito non parla mai | doppione | **D-T8a-1**: (a) una sede, l'automazione (errore al COMMIT), i due guard si ritirano; (b) restano i guard immediati e si toglie il REQUIRE. Proposta **a** |
| S18b / R-BE4 predefinito bloccato | regge: a DB niente; nel BE `ContiBancariService._guard_predefinito_bloccato`, `E_ANAG_VALIDAZIONE` | regola di dominio fuori dal DB | **D-T8a-2**: CHECK `NOT (predefinito AND bloccato)` sui due legami, codice suo. Cambia prima il DB, poi il BE ritira il guard |
| S18c `paese` | regge: il normalize lo ricava solo se NULL | difetto (derivato dell'IBAN) | **D-T8a-3**: (a) sempre ricalcolato dall'IBAN; (b) rifiutato se diverge. Proposta **a** |
| S18d `utility_id` | regge: `emittenti_fiscali_utilities.utility_id` `bigint` contro `config.utilities.id` `integer` | difetto di tipo | `ALTER … TYPE integer`; stesso difetto su `pdp.utility_id` (T3) |
| S55a IBAN sotto i legami | regge: nessun lock | difetto («un IBAN esiste una volta») | **D-T8a-4**: lock di `iban` (e `bank_branch_id`?), con quello di `conto_bancario_id` e del soggetto/ruolo sui legami |
| S55b `uso` del legame del ruolo | regge: il guard guarda solo dal lato del canale; il BE ammette `uso` in modifica | difetto (garanzia di un solo verso) | **D-T8a-5**: (a) lock di `uso` sui due legami; (b) guard solo se il legame è citato. Proposta **a**; il BE toglie `uso` dalle colonne modificabili |
| S55c soggetto del ruolo attivo | regge: il legame del soggetto ha REQUIRE e BLOCK, quello del ruolo no | asimmetria non scritta | **D-T8a-6**: righe ATTIVO REQUIRE e BLOCK fra `soggetti_ruoli` e `soggetti_ruoli_conti_bancari` (da leggere con T12) |
| S55d predefinito a scadenza | regge: gli indici del predefinito ignorano la validità | difetto di modello | **D-T8a-7**: (a) EXCLUDE sul periodo dove `predefinito`, e il lettore prende il predefinito valido oggi; (b) voluto, e si scrive |
| S55e normalize | regge: toglie solo gli spazi; il BE ricopia la normalizzazione | difetto + logica duplicata | **D-T8a-8**: via tutto ciò che non è alfanumerico da IBAN e BIC (anche delle filiali); il BE ritira la copia |
| S55f BIC | non regge alla lettera (maiuscolo e senza spazi), resta come S55e | parziale | con D-T8a-8 |
| S55g filiale e IBAN | regge: ABI e CAB di un IBAN `IT` non si confrontano con la filiale | difetto | **D-T8a-9**: guard per i paesi con la coppia nell'IBAN, oppure limite dichiarato |
| S55h ABI/CAB su due banche | regge: UNIQUE per ruolo banca | da decidere (`bank_code` è generico) | **D-T8a-10**: UNIQUE `(bank_code, branch_code)` (per paese), oppure voluto |
| S55i `iban_snapshot` del SEPA | regge: normalizzato, non confrontato col conto | voluto per lo storico, nascita non garantita | **D-T8a-11**: alla nascita e al cambio del legame vale l'IBAN del conto o NULL. Tocca `pagamenti` |
| fuori elenco: il BLOCK dello spegnimento del conto | conta anche i legami chiusi: un conto con storia non si spegne | come S57e | **D-T8a-12**: il BLOCK guarda solo i legami validi oggi o dopo |

Ricadute BE (chi cambia): `conti_bancari_service.py` (guard del predefinito, copia della normalizzazione, `uso`),
`conti_bancari_repository.py` (colonne modificabili, normalizzazione), i codici d'errore; `pagamenti` per lo snapshot.

### 25.3 T8b — l'emittente (S54, §15.2)

| # | Il catalogo oggi | Natura | Proposta |
| --- | --- | --- | --- |
| S54a `fn_get_emittente_fiscale_id` e `_pk` su un id che non è un BA | regge **anche dopo il giro 6**, provato in una transazione in sola lettura: un id inesistente riceve la predefinita | difetto, più netto col «BA sempre collegato»: i livelli 2 e 3 servono solo nell'istante del RETURNING e per l'id sbagliato. Precedente: S32 nel giro 6 | **D-T8b-1**: (a) i due involucri rifiutano un id che non è un BA (`E_PARAMETRO_INVALIDO`; ⚠️ il codice è corretto in §25.5), con una `fn_check_*` DEFINER perché sono INVOKER e `billing_account` ha la RLS; (b) com'è. ⛔ Non nel lettore `script.fn_get_ba_emittente_sr_id`, che le policy `ef_whitelist` chiamano |
| S54b `fn_parametri_importo_utility` con un ruolo non `EF` | regge: LEFT JOIN, ripiego silenzioso sui valori di sistema | difetto | **D-T8b-2**: (a) rifiuto; (b) zero righe; (c) com'è. Proposta **a**. Chiamanti: `fn_ricalcola_totali_fattura`, `fn_lookup_utilities_per_ba`; nessuno nel BE |
| S54c il maiuscolo due volte (`a05`, `a15`) | regge, ma tutti e due chiamano `script.fn_codice_normalizzato`; `a05` deve giudicare il valore normalizzato prima del CHECK, `a15` è l'automazione | **voluto** | **D-T8b-3**: si chiude come voluto, la ragione nel commento del corpo di `a05` |
| §15.2 `varchar(10)` | regge: commento del corpo di `guard_codice_forma` e test 9 del suo pgTAP; la colonna è `varchar(32)`, il limite lo tiene il CHECK | metadato stantio | si correggono commento e ragione del test |
| §15.2 `E_EMITTENTE_DEFAULT_SINGLETON` | il guard differito parla solo per «zero predefinite»; nessun pgTAP; frase e causa NULL nel catalogo | manca test e testo | **D-T8b-4**: pgTAP costruito + frase e causa |
| §15.2 il ruolo non `EF` | nessun pgTAP del rifiuto `E_SOGGETTI_RUOLI` | manca test | con D-T8b-4 |
| S15 `trgfn_emittenti_fiscali_normalize` | `RETURN NEW` | forma | resta a T11, o si anticipa il ritiro |

Chiamanti BE di `_pk` (l'id può arrivare da una richiesta): `billing_account_repository.py`, `valuta_resolver.py`,
`billing_account_service.py`, `pratiche_repository.py`, `pipeline_repository.py`, `preventivi_repository.py`,
`contratti_repository.py`; di `_id`: `commesse_repository.py`. Con D-T8b-1 **a** cambia prima il DB.

**Riverificato sullo scratch il 2026-11-27, prima delle decisioni** (dopo il `-42` del giro 6 e T8c): la tabella regge.
Corpi, vincoli, seed e chiamanti letti sul catalogo; nessuna misura sui dati. Quattro precisazioni.

* **D-T8b-1: il NULL di `_id` resta il default, ed è portante.** `vendite.fn_get_or_create_lotto` →
  `fn_resolve_lotto_utility_emittente` chiama `_id` con un BA che può essere NULL (un lotto non ne ha uno): il ripiego
  sul default di `_id` è la sola strada di quel giro. La strada **a** rifiuta quindi un id **non NULL** che non è un BA;
  `_pk` rifiuta già NULL e `<= 0`. I chiamanti DB sono una ventina, non solo quelli del BE: fra loro quattro funzioni di
  insieme (`fn_list_{consumi,ddt,ordini,preventivi}_da_pushare`, `fn_select_attivita_fatturabili`,
  `fn_contratti_addebiti_maturati_con_provenienza`) che chiamano `_id` riga per riga con un BA preso da una FK: il
  controllo costa una lettura per indice per riga, e non deve fare altro. Dal giro 6 un BA nato ha sempre il suo
  collegamento (nota `_emittente-del-billing-account`): fuori dal RETURNING dell'INSERT, i livelli 2 e 3 del lettore
  rispondono **solo** a un id che non è un BA, cioè a un errore del chiamante.
* **D-T8b-2: un chiamante in più, e la ragione per cui il caso è raggiungibile.** Oltre a `fn_ricalcola_totali_fattura`
  e `fn_lookup_utilities_per_ba` c'è `vendite.fn_parametri_importo_riga`, chiamata dal trigger
  `trgfn_fatture_righe_importo`; nel BE un test (`apps/vendite/tests/db/test_group_attivita_parametri_importo_db.py`).
  Il ruolo non `EF` arriva perché `vendite.fatture.emittente_soggetto_ruolo_id` (e altre dieci colonne di `vendite`)
  ha la FK su `soggetti_ruoli`, non su `emittenti_fiscali`: è il disegno di T12. Con T12 le fatture non lo porteranno
  più, ma la funzione resta chiamabile con qualunque `bigint`, e il rifiuto è il contratto del lettore. **b** non
  regge: con zero righe `fn_ricalcola_totali_fattura` risponde `E_CONFIG_MANCANTE` «utility mancante o sconosciuta»,
  cioè la causa sbagliata. Resta **a**. La funzione è `BEGIN ATOMIC`: il rifiuto passa da una funzione che solleva, e
  le zero righe sull'utility che manca restano (è il segnale che `fn_ricalcola_totali_fattura` legge).
* **D-T8b-3: la ragione di `a05` regge anche a `varchar(32)`.** In maiuscolo la sigla si allunga (ß → SS): 32 `ß`
  danno 64 caratteri, quindi giudicare prima di assegnare serve ancora. Cambia solo il numero, nel corpo, nel COMMENT
  («oltre varchar(10)») e nel pgTAP `test-emittenti-fiscali-codice-forma.sql` (righe 26 e 148).
* **D-T8b-4: frase, causa e soluzione ci sono, mancano `note` e `causa_fallimento`** (⚠️ `causa_fallimento` corretta in §25.9). In `config.messaggi_errore` il
  codice ha `messaggio`, `causa`, `soluzione` (scritte per chi sviluppa: «Verificare che un solo emittente abbia
  is_default=true…»); in `config.codici_errore` sono vuote `note` e `causa_fallimento`. Il guard differito sta su
  `emittenti_fiscali_billing_account` (`trg_emittenti_fiscali_ba_a10_default_guard_ins_upd_dlt`); la riga del
  default non si cancella (`a05_block_delete`) e non si sposta (`a05_block_sposta`), e `uq_emittenti_fiscali_ba_default`
  ferma il secondo: le zero predefinite si raggiungono solo dalla via di servizio, e il pgTAP costruito passa da lì.
  Il corpo non ha lo `Scopo` e passa `TG_NAME` come nome della funzione. Nessun pgTAP prova il rifiuto di un ruolo non
  `EF` (`E_SOGGETTI_RUOLI`) su `emittenti_fiscali`.

Guide (`scripts/guide_coinvolte.py`, 8 oggetti, 2026-11-27): `emittenti-fiscali` §«Due chiavi per la stessa azienda»
resta **sbagliata** (dice che i due involucri passano da una chiave all'altra: prendono tutti e due un BA), e il
«Vedi anche» di riga 28 lo ripete; si riscrive nel giro. `soggetti-e-ruoli-anagrafici` e `pgtap-come-si-scrive-un-test`
li nominano per altro: **coerenti**. Nota `_emittente-del-billing-account`: **coerente**, **indietro** con D-T8b-1 **a**.
Orfani: `trgfn_emittenti_fiscali_normalize` (dettaglio interno, va con S15) e `vendite.fn_parametri_importo_riga`
(dettaglio interno della fattura).

### 25.4 T8c — i ruoli d'impresa (S13, S56, S57, R-BE3; S12 spostata)

⚠️ **Il reseller esce da T8c** (Tid, 2026-11-27): S12a-S12d, S57d, S57e, `trgfn_resellers_normalize` e il COMMENT della
tabella vanno in [brief-db-reseller](brief-db-reseller.md), aperto, non iniziato. D-T8c-2, -3, -4 si spostano lì
(D-R-2, -3, -4); D-T8c-1 resta per il solo PSP. Il guard di ruolo doppio di `resellers` (§25.1) resta qui.

Già chiuso dal giro 3: S52 (`soggetti_ruoli.tipo_ruolo_id` e `soggetto_id` bloccati). `create-soggetto-gestori.sql`
non è più nelle baseline dei rossi: la nota di §15.2 è superata.

| # | Il catalogo oggi | Natura | Proposta |
| --- | --- | --- | --- |
| ~~S12a `resellers.codice`~~ | ~~regge: NOT NULL, nessuna riga in `config.sistema_codici`, nessun generatore~~ | spostata | → [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27). Resta qui la metà del PSP: **D-T8c-1**, il generatore del codice del PSP e il suo prefisso |
| ~~S12b legame reseller–BA sul periodo~~ | ~~regge: `validita` in nessun vincolo~~ | spostata | → [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27) |
| ~~S12c `vendite.fn_build_fattura_key`~~ | ~~regge: `ORDER BY rb.id LIMIT 1` senza periodo~~ | spostata | ~~D-T8c-2~~ → [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27) |
| ~~S12d / S57d il ruolo del legame e il verso opposto~~ | ~~regge: FK su `soggetti_ruoli`, nessun guard di ruolo~~ | spostata | ~~D-T8c-3~~ → [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27) |
| ~~S57e lo spegnimento del reseller~~ | ~~regge: conta anche i legami chiusi~~ | spostata | ~~D-T8c-4~~ → [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27) |
| S13 `psp` | regge: fuori da `automation_delete_block`, codice non bloccato, nessun generatore, nessun verso opposto verso gli enti d'incasso | difetto | delete block e lock del codice; **D-T8c-5**: guard su `psp.attivo` contro gli enti `PSP` attivi (la FK non si può: `enti_incasso.soggetto_ruolo_id` è polimorfica), oppure una colonna PSP dedicata con FK |
| S56a `soggetto_ruolo_id` delle specializzazioni | regge, **più largo**: non bloccato in nessuna specializzazione | difetto | lock su tutte; il BE non lo scrive in modifica |
| S56b `vendite.ddt.vettore_soggetto_ruolo_id` | regge: sola FK su `soggetti_ruoli` | difetto | FK verso `vettori(soggetto_ruolo_id)` (verificare prima che generi il `require_attivo`). Stesso disegno di T12 |
| ~~S56c / R-BE3 le due funzioni del fornitore~~ → [analisi-simmetria-ordini-acquisto](analisi-simmetria-ordini-acquisto.md) §4.10 (Tid, 2026-11-27) | regge: nessuno le chiama, e sono le sole lettrici di `config.stati_fornitore.blocca_ordini` | regola senza verbo, non codice morto | **D-T8c-6**: (a) ritirarle e la regola passa al cantiere acquisti; (b) farle chiamare dal guard degli ordini d'acquisto, correggendo il segnaposto di `E_FORNITORE_BLOCCATO` |
| S57a il gestore unico | regge: lettura con `LIMIT 1`, due inserimenti concorrenti passano; `v_existing_id integer` | difetto | indice UNIQUE su `((1))` |
| S57b la P.IVA del gestore | regge ristretta: dal giro 3 la cambia solo il SUPER_ADMIN | residuo | **D-T8c-7**: guard sul soggetto, oppure limite dichiarato |
| S57c `gestori_utilities` | regge: nessun lettore; COMMENT e nomi dei vincoli di un rinomino; `utility_id integer` | tabella senza consumatore | **D-T8c-8**: ritirarla, oppure scriverne il significato |
| S15 `vettori_normalize` | `RETURN NEW` | forma | a T11; `resellers_normalize` → [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27) |
| COMMENT di §15.2 | ancora stantii (`RES` contro `RE` sui vettori, `rating`, i normalize) | metadati | changeSet di COMMENT al presente nel giro; quello della tabella `resellers` → [brief-db-reseller](brief-db-reseller.md) (Tid, 2026-11-27) |

**Riverificato sullo scratch il 2026-11-27**, prima delle decisioni: la tabella regge. Due fatti in più. Per D-T8c-1, in
`config.sistema_codici` le righe di `anagrafiche` non hanno una forma comune: `SGT-`, `VET-`, `IFO-` con il trattino,
`BAC/` con la barra, `FORN` senza separatore, tutte a 7 cifre; il COMMENT della tabella nomina il ruolo «RES». Per
D-T8c-3 il precedente c'è ed è montato: `emittenti_fiscali_billing_account` punta a `emittenti_fiscali(soggetto_ruolo_id)`
e ha il require differito e il block sul padre (nomi con l'hash), come dice §4.2 di `automazione-db`. `psp` è la sola
specializzazione senza il guard di ruolo doppio di §25.1.

Ricadute BE: `ddt_service.py`, `ddt_repository.py`, `_schema_da_contratto.py` (il vettore del DDT: codice d'errore
nuovo); `invito_portale_service.py` (commento che nomina `fn_guard_fornitore_attivo`); i codici `E_FORNITORE_*`
se D-T8c-6 è **a**. Reseller, PSP e i due legami: nessuno li scrive dal BE. ⚠️ Superato da §25.7: il portale e i
codici `E_FORNITORE_*` escono da T8c con D-18; si aggiungono le colonne modificabili delle specializzazioni (S56a).

### 25.5 Le decisioni per Tid

* ✅ **D-T8-0** (Tid, 2026-11-27): tre giri, nell'ordine **T8c** (ruoli d'impresa, con il fatto di §25.1), **T8b**
  (emittente), **T8a** (conti bancari). Ogni giro ha le sue decisioni e il suo range di changeSet, e parte al via di Tid.
* ✅ Il reseller esce da T8c (§25.4).
* ✅ **T8c, tutte come proposte** (Tid, 2026-11-27):
  * **D-T8c-1**: il codice del PSP lo genera il database, riga in `config.sistema_codici` e trigger `gen_codice`
    come vettori e fornitori, forma `PSP-` + 7 cifre;
  * **D-T8c-5**: un guard su `psp.attivo` rifiuta lo spegnimento finché un ente d'incasso `PSP` attivo lo nomina
    (la FK non si può: `enti_incasso.soggetto_ruolo_id` è polimorfica);
  * ~~**D-T8c-6 b**: le due funzioni del fornitore le chiama il guard degli ordini d'acquisto~~. ⚠️ **Riaperta e
    spostata** (Tid, 2026-11-27): il guard degli ordini d'acquisto non esiste. `acquisti.ordini.soggetto_ruolo_id`
    ha la sola FK su `soggetti_ruoli`, nessun trigger guarda il fornitore, `acquisti` non ha verbi, e le due
    funzioni prendono `fornitori.id`, non il ruolo. Tid: «prematuro, non siamo allineati con le tabelle». Va in
    [analisi-simmetria-ordini-acquisto](analisi-simmetria-ordini-acquisto.md) §4.10, D-18, con il segnaposto di
    `E_FORNITORE_BLOCCATO`. In T8c le due funzioni non si toccano, e R-BE3 (il ritiro) aspetta D-18;
  * **D-T8c-7**: la P.IVA del soggetto del gestore resta giudicata solo alla scrittura del gestore; il limite si
    scrive (pagina di `gestori`, guida `risorse-umane-e-accessi` §«Soggetto gestore»), nessun guard sul soggetto;
  * **D-T8c-8**: `gestori_utilities` si ritira. **Verificato prima, come chiesto da Tid** (2026-11-27): nessuna guida,
    nessun brief, nessuna decisione ne scrive lo scopo. La sola frase è quella della pagina `manual/` riscritta dal
    giro 0d (2026-11-22), che descrive le colonne («quali servizi il gestore gestisce») e dice che nessun oggetto la
    legge. Nessuna funzione, vista, pgTAP, file del backend o del frontend la nomina (catalogo dello scratch e
    `grep`, 2026-11-27). La storia: nasce nella prima generazione (2025-05) come `gestori_utilities_ruoli`,
    scritta dalla factory `dbops.fn_create_gestore` insieme a un «ruolo funzionale»; il 2025-08-01 (`20250801-11`)
    perde il ruolo e prende il nome di oggi; la factory non esiste più, e la tabella resta senza chi la scrive. Il
    servizio per azienda oggi lo porta `emittenti_fiscali_utilities`. Il ritiro toglie anche la pagina `manual/`, le
    righe dei CSV di `dbops` che la nominano (`fk_index_policy.csv`, `_defaults_backup_usercols.csv`: da vagliare nel
    giro, sono seed) e il rimando dalla pagina di `gestori`.
    ⚠️ **Il ricordo di Tid** (2026-11-27): in origine il gestore era l'azienda che gestiva il software, e la tabella
    diceva quali utility erano attive, cioè funzionanti, sul sistema. Oggi quella domanda ha una risposta a livello di
    sistema: `config.utilities_tipi_ruolo`, la matrice delle utility ammesse per tipo di ruolo (aperta se un'utility
    non ha righe), letta dal guard `script.fn_guard_utility_tipo_ruolo` e dal lookup `fn_lookup_utilities_per_ba`.
    **Per emittente non esiste**, e per decisione: `emittenti_fiscali_utilities` porta solo i parametri d'importo
    che un'azienda vuole diversi dal sistema, non dice quali utility l'azienda gestisce («politica ibrida C»,
    [refactor-operatore-emittenti](../work-done/2026/refactor-operatore-emittenti.md) §3.2, che ne scrive anche il
    limite: l'admin di un emittente non può togliere un'utility se non dalla matrice globale). Il ritiro di
    `gestori_utilities` non tocca questa decisione. Un elenco delle utility gestite da ciascun emittente sarebbe un
    cambio di modello che la revoca: tema a parte, non di T8c. ✅ Tid, 2026-11-27: `gestori_utilities` si ritira, e
    l'analisi va in [brief-db-utility-gestite-dall-emittente](../work-done/2026/brief-db-utility-gestite-dall-emittente.md), aperto, non iniziato.
* ✅ **T8b, tutte come proposte** (Tid, 2026-11-27), con le precisazioni della riverifica di §25.3; S15 resta a T11.
  ⚠️ **Il codice di D-T8b-1 non è `E_PARAMETRO_INVALIDO`**: la proposta (2026-11-26) è più vecchia della decisione
  di §24.9 (Tid, 2026-11-27), per cui «un id ben formato che non è un billing account» è `E_BILLING_ACCOUNT_NOT_FOUND`
  (`NON_TROVATO`). Il giro applica quella decisione. `E_PARAMETRO_INVALIDO` resta a D-T8b-2 (il ruolo che non è un
  emittente), come §24.9 lo tiene per «il ruolo che non è quello del BA».
* ✅ **T8a, tutte come proposte** (Tid, 2026-11-27), le proposte della tabella di §25.2, con le scelte aperte chiuse così:
  * **D-T8a-1 a**: «conto attivo» in una sede, l'automazione (errore al COMMIT); i due guard immediati si ritirano;
  * **D-T8a-3 a**: `paese` sempre ricalcolato dall'IBAN;
  * **D-T8a-4**: lock di `iban` sul conto, di `conto_bancario_id` e del soggetto/ruolo sui due legami;
    **`bank_branch_id` resta modificabile** (una filiale sbagliata si corregge; la coerenza con l'IBAN la tiene D-T8a-9);
  * **D-T8a-5 a**: lock di `uso` sui due legami; il BE lo toglie dalle colonne modificabili;
  * **D-T8a-7 a**: un solo predefinito per periodo (EXCLUDE sulla validità dove `predefinito`); il lettore prende il
    predefinito valido oggi;
  * **D-T8a-9**: guard per i paesi in cui l'IBAN porta banca e filiale, per ora `IT` e `SM` (stessa struttura: CIN,
    ABI, CAB); per gli altri paesi un limite dichiarato nella guida `gestione-conti-bancari`;
  * **D-T8a-10**: unicità di `(bank_code, branch_code)` per paese, e **il paese si legge dal soggetto della banca**
    (`bank_branches` non ha una colonna sua, e non la prende). Da verificare nel giro: quale attributo del soggetto
    porta il paese, e la forma — con il paese in un'altra tabella non è un vincolo UNIQUE ma un guard;
  * D-T8a-2, -6 (da leggere con T12), -8 (con S55f), -11, -12 come scritte; S18d (`utility_id` a `integer`) non chiede decisioni.
  Prima del giro l'analisi si riverifica sul catalogo, come per T8b (§25.3). Il fatto di §25.1 non chiede decisioni.

### 25.6 Il piano di T8 (dopo le decisioni)

> ⚠️ Il piano a spunta di T8 sta nel §0, fase 8: una seconda copia qui divergeva. Per ogni giro: pgTAP rosso,
> changeSet (range da Tid), prova sullo scratch, documentazione, apply e pgTAP (Tid), commit, la richiesta al BE.

### 25.7 Verifica critica di T8c prima del giro (2026-11-27)

Riletta sul catalogo dello scratch (`zeroerp_ruoli`) e sulle guide, prima del via di Tid. Nessuna misura sui dati
entra come motivo: tutto ciò che segue è struttura (trigger, vincoli, corpi, seed).

**Correzioni dell'analisi di §25.4.**

* **S56a è più stretta di come è scritta.** `soggetto_ruolo_id` è già bloccato in `clienti`
  (`E_CLIENTE_FORNITURA_IMMUTABILE`) e in `emittenti_fiscali` (`E_EMITTENTE_SOGGETTO_IMMUTABILE`), righe di
  `dbops.automation_lock_columns`. Manca nelle specializzazioni con `UNIQUE (soggetto_ruolo_id)` `fornitori`,
  `vettori`, `gestori`, `psp`, `risorse_umane` (e `resellers`, che va col suo brief). Il lavoro è una riga per tabella
  in `automation_lock_columns`, generata da `LOCK_COLUMNS`; va deciso il codice (uno per tabella, come i due
  precedenti, o uno comune) e se `risorse_umane`, dell'area E, sta in T8c.
* **S56b ha una conseguenza che l'analisi non dice, e chiede una decisione** (proposta **D-T8c-9**). La FK di
  `vendite.ddt.vettore_soggetto_ruolo_id` verso `vettori(soggetto_ruolo_id)` fa nascere dall'automazione ATTIVO
  anche il BLOCK sul padre; `vendite.ddt` non ha `attivo`, quindi il BLOCK parla con `E_ATTIVO_BLOCK_CHILDREN_EXIST`:
  **un vettore che ha portato una bolla non si spegne più**. È lo stesso difetto che §25.2 (D-T8a-12) e il brief del
  reseller (S57e) chiamano difetto. Strade: (a) la FK con una riga in `dbops.automazione_attivo_eccezioni` («la bolla
  è storia», come le note e le stampe), e il «vettore acceso alla scelta» in un guard del DDT; (b) la FK e il BLOCK
  voluti, e si scrive; (c) niente FK, un guard sul tipo e sull'acceso. Prima dell'`ALTER` serve anche sapere che le
  bolle esistenti lo reggono (è il controesempio che la FK troverebbe; `NOT VALID` se no). ⚠️ È la stessa domanda
  di D-18 (a) di [analisi-simmetria-ordini-acquisto](analisi-simmetria-ordini-acquisto.md) §4.10 per il fornitore
  dell'ordine: una decisione per i due domini, non due. Quel §4.10 scrive che la FK «dà tipo, esistenza e acceso»:
  il BLOCK manca anche lì.
* **D-T8c-1: il generatore non si scrive a mano.** `config.sistema_codici` ha il trigger
  `script.trgfn_config_sistema_codici_sync_gen_codice`: una riga con `schema_tabella`, `nome_tabella`,
  `nome_colonna` crea da sé `anagrafiche.trgfn_psp_gen_codice` e `trg_psp_a10_gen_codice_ins_upd` (è come sono nati
  quelli di vettori e fornitori). Il giro è una riga del seed; un trigger scritto nel changeSet sarebbe un doppione.
* **D-T8c-5: il BLOCK c'è già come building block.** `dbops.trgfn_prevent_deactivate_if_children('pagamenti',
  'enti_incasso', 'soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')`, scritto a mano su `psp` `BEFORE UPDATE OF
  attivo`, dice la regola senza una funzione nuova (precedente della colonna non-PK: il BLOCK di
  `emittenti_fiscali_billing_account` su `emittenti_fiscali`). Non serve filtrare `tipo = 'PSP'`: il ruolo è PSP, e
  ogni ente che lo nomina è un ente di quel PSP. Letto che sopravvive a `ci_apply`: il riconciliatore toglie solo i
  trigger delle FK che percorre, e `fn_trigger_attivo_orfani` guarda solo tabelle e colonne mancanti. Resta da
  decidere il codice: quello generico (`E_ATTIVO_BLOCK_CHILDREN_ACTIVE`) o uno di dominio.
* **Il verso opposto di D-T8c-5 è difettoso, fuori elenco** (in `pagamenti`). `trgfn_enti_incasso_guard_psp` gira su
  ogni `UPDATE` dell'ente, anche spento, e su un PSP spento risponde `E_ENTE_INCASSO_PSP_NON_CENSITO` («non
  censito»). Con D-T8c-5 un PSP si spegne solo dopo i suoi enti, e da quel momento quegli enti spenti non si possono
  più modificare, con un messaggio che non dice la causa. Proposta: il controllo dell'acceso solo quando l'ente è
  acceso o cambia ruolo, con un codice per «spento» distinto da «non censito»; dentro T8c o in coda, decide Tid.
* **S57a: con l'indice, la regola del singleton ha due sedi.** Il passo 2 di `trgfn_gestori_guard` (`LIMIT 1`,
  `E_GESTORE_SINGLETON_VIOLATO`) e l'indice UNIQUE su `((1))` dicono la stessa cosa: va scritto quale parla (il
  guard per il codice di dominio, l'indice per la concorrenza) o se il passo si ritira. `v_existing_id integer`
  contro `gestori.id bigint`: `%TYPE`.
* **D-T8c-7: il limite da scrivere è più piccolo.** `trgfn_soggetti_guard_cf_piva_obbligatori` già impedisce di
  togliere la P.IVA ai soggetti il cui dettaglio ha `piva_obbligatoria` (nel seed SP e SC). Il buco resta solo per un
  gestore con un dettaglio PG che non la chiede: la frase della pagina e della guida va scritta così.
* **D-T8c-8: per le righe dei CSV c'è il precedente.** `fk_index_policy.csv` è un mirror dormiente (⚠️ non lo è: correzione in §25.8)
  (linee-guida-sql §11.2): la riga resta nel file e la toglie un `DELETE` per coordinate in `80_data`, come
  `20260915-12`. `apply_fk_index_policy` non si rompe su una FK sparita (salta la riga), quindi è pulizia e non
  urgenza. `gestori_utilities` non ha trigger ATTIVO (non ha `attivo`) né storico: il `DROP TABLE` porta via
  sequenza e FK.
* **§25.1, la causa precisa.** `20251205-01` rinomina le sette funzioni (il trigger vecchio resta agganciato alla
  funzione nuova); `20251205-03` fa cinque `DROP` del nome sbagliato (clienti, emittenti, fornitori, resellers,
  vettori) e **nessuno** per `gestori`. Il rimedio non cambia (sei `DROP TRIGGER IF EXISTS` del nome
  `trg_<t>_ins_upd_check_ruolo_<r>`); perché dbdev ne abbia uno solo non è scritto in nessun changeSet: una
  correzione a mano su una sola macchina (§11.9), da dire nell'intestazione.

**Guide che §25 non ha censito** (`scripts/guide_coinvolte.py`, 11 oggetti, 2026-11-27):

| Guida | Esito |
| --- | --- |
| [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) §2.1 e la tabella di §3 | **indietro** con D-T8c-1: «Chi lo usa, oggi … Dieci voci» e la riga «Cliente, soggetto, fornitore, vettore…» non hanno il PSP. Si aggiorna nel giro |
| [gestione-ddt](../../guide/gestione-ddt.md) | **coerente** oggi («vettore opzionale»); **indietro** con D-T8c-9 se il vettore deve essere un vettore acceso |
| [linee-guida-sql](../../linee-guida-sql.md) §naming, riga dell'esempio `gestori_utilities_ruoli` | **indietro**: l'esempio nomina una tabella rinominata nel 2025 e che D-T8c-8 ritira |
| `iva-risolutore-di-riga`, `architettura-permessi`, `catasto-delle-istanze`, `configurazione-liste`, `generazione-cliente`, `gestione-delle-istanze-utility`, `database-che-resta-veloce`, `fatturazione`, `statistiche-del-planner`, `storicizzazione-tabelle` | nominano `clienti` o `vendite.ddt` per altro: nessuna frase sul perimetro di T8c, **coerenti** per assenza |

Lo spostamento di D-T8c-6 e del reseller è segnato con ⚠️ nelle righe di §25 che toccava. Delle «Ricadute BE» di
§25.4 restano `ddt_service.py`, `ddt_repository.py`, `_schema_da_contratto.py` (con D-T8c-9) e, nuove, le colonne
modificabili delle specializzazioni con S56a.

**Cinque decisioni nuove, ✅ decise da Tid il 2026-11-27, tutte come proposte:**

* **D-T8c-9 a**: la FK di `vendite.ddt.vettore_soggetto_ruolo_id` verso `vettori(soggetto_ruolo_id)`, con la riga in
  `dbops.automazione_attivo_eccezioni` («la bolla è storia»): il vettore usato si spegne. «Una bolla nuova o un
  vettore cambiato vuole un vettore acceso» lo dice un guard del DDT. Prima dell'`ALTER` il giro verifica che le bolle
  esistenti reggano la FK. La stessa strada è la proposta per D-18 (a) del fornitore dell'ordine, che resta da
  decidere nel suo cantiere;
* **D-T8c-10**: S56a con **un codice comune** per «il soggetto di una specializzazione non si cambia», su `fornitori`,
  `vettori`, `gestori`, `psp` e **`risorse_umane`** (dentro T8c). Clienti ed emittenti tengono i loro codici;
* **D-T8c-11**: il BLOCK di D-T8c-5 parla con un **codice di dominio** («il PSP ha canali d'incasso attivi»);
* **D-T8c-12**: il verso degli enti d'incasso si corregge **in T8c**: `trgfn_enti_incasso_guard_psp` controlla
  l'acceso del PSP solo quando l'ente è acceso o cambia ruolo, e un PSP spento ha un codice suo, distinto da «non
  censito». Tocca `pagamenti`;
* **D-T8c-13 a**: per il gestore unico restano **le due sedi**, ciascuna col suo mestiere: il guard per il codice di
  dominio, l'indice UNIQUE per i due inserimenti concorrenti. Lo dice il commento del corpo; `v_existing_id` prende
  il `%TYPE`.

**La documentazione si allinea in due tempi.** Subito (2026-11-27), ciò che era già falso: le righe superate di §25
(marcate ⚠️), l'esempio di `linee-guida-sql` §naming, la riga di T8 e la versione di PostgreSQL di
`PROJECT_CONTEXT.md`, il §4.10 dell'analisi degli ordini d'acquisto. **Nel giro**, insieme al codice, perché una
guida descrive lo stato attuale: `numerazione-documenti-e-codici` (il PSP), `gestione-ddt` (il vettore acceso),
`soggetti-e-ruoli-anagrafici` (il soggetto della specializzazione non si sposta), `gestione-dei-pagamenti` (il PSP
che non si spegne, il verso degli enti), `risorse-umane-e-accessi` §«Soggetto gestore» (il limite della P.IVA, nella
forma di §25.7), le pagine `manual/` toccate, i COMMENT di §15.2.

### 25.8 Giro T8c — che cosa è scritto (2026-11-27: applicato, pgTAP verdi, committato)

Al via di Tid (2026-11-27), range `20261126-64 … -76`: usati `-64 … -75` (il `-75` con D-T8c-14 b, §25.8.2), **il
`-76` resta libero**. `-64 … -75` applicati da Tid su scratch e dbdev il 2026-11-27, pgTAP verdi, doc auto-generata
rigenerata, committato lo stesso giorno. ⚠️ Un rosso solo apparente, da non ripetere: la baseline sullo scratch
(`PGTAP_ENV_FILE=db/internal.ruoli.env`) dava `test-fn-genera-ddt-riconsegna-eredita-v1` rosso mentre
`testpgtap.sh` era verde. I due giravano su due database: il `-75` era applicato su dbdev e non ancora sullo
scratch, e il caso 18 si fermava sul rifiuto del corpo vecchio. Dopo l'apply sullo scratch, verde. La baseline non
si tocca. Gli `id`
dei messaggi `1557 … 1560` (`messaggi_errore.csv`) e quelli dei CSV `sistema_codici` (20) e
`automation_delete_block_ruoli` (11) sono di questo giro: un'altra sessione che appende ai due CSV parte dopo.

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/anagrafiche/20261126-64` | i sei `DROP TRIGGER IF EXISTS` del guard di ruolo col nome storico (§25.1) |
| `00_schema/anagrafiche/20261126-65` | `DROP TABLE anagrafiche.gestori_utilities` (D-T8c-8) |
| `00_schema/anagrafiche/20261126-66` | `uq_gestori_singleton` su `((true))` (D-T8c-13 a) |
| `20_code/anagrafiche/20261126-67` | `trgfn_gestori_guard`: tipi ancorati, le due sedi del singleton e il limite della P.IVA nel commento (D-T8c-7); nessun predicato cambia |
| `20_code/anagrafiche/20261126-68` | `anagrafiche.trgfn_psp_guard_enti_incasso_attivi`, `SECURITY DEFINER` (i canali sono sotto RLS), e `trg_psp_a10_guard_enti_incasso_attivi_upd`: `E_PSP_ENTI_INCASSO_ATTIVI` (D-T8c-5, -11) |
| `20_code/pagamenti/20261126-69` | `pagamenti.trgfn_enti_incasso_guard_psp`: l'acceso del PSP solo per un canale acceso, `E_ENTE_INCASSO_PSP_SPENTO` (D-T8c-12) |
| `00_schema/vendite/20261126-70` | la FK `fk_ddt_vendita_vettore_ruolo` verso `anagrafiche.vettori(soggetto_ruolo_id)`, stesso nome (D-T8c-9 a) |
| `20_code/vendite/20261126-71` | `vendite.trgfn_ddt_guard_vettore_attivo` e `trg_ddt_a10_guard_vettore_attivo_ins_upd`: `E_DDT_VETTORE_NON_ATTIVO` |
| `20_code/anagrafiche/20261126-72` | i COMMENT al presente di vettori, PSP, gestore, fornitori, risorse umane (M di §15.2 per questi oggetti) |
| `80_data/changelog/20261126-73` | `setval` della sequenza dei codici PSP, come i vettori (`20260821-06`) |
| `80_data/changelog/20261126-74` | `DELETE` della riga di `gestori_utilities` in `dbops.fk_index_policy` |

CSV (append, i loro mirror sono `runOnChange`): `config/sistema_codici.csv` (riga 20, `PSP-` + 7 cifre: sequenza,
funzione e trigger li crea il sync del catalogo, D-T8c-1), `dbops/automation_lock_columns.csv` (codice del PSP;
`soggetto_ruolo_id` di psp, fornitori, vettori, gestori, risorse_umane con `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`,
D-T8c-10), `dbops/automation_delete_block_ruoli.csv` (psp), `dbops/automazione_attivo_eccezioni.csv` (`vendite.ddt.
vettore_soggetto_ruolo_id`), `config/codici_errore.csv` e `config/messaggi_errore.csv` (i quattro codici nuovi). Tolta
da `dbops/fk_index_policy.csv` la riga di `gestori_utilities`: ⚠️ correzione di §25.7, quel CSV **non** è dormiente,
lo carica il mirror vivo `20261110-51`, e la riga lasciata nel file tornerebbe al primo risveglio.

pgTAP: nuovo `db/pgtap/anagrafiche/test-ruoli-impresa-psp-vettore-gestore-v1.sql` (22). Adeguati
`pagamenti/test-enti-incasso-psp.sql` (cancellava il PSP della fixture: il PSP non si cancella più) e
`vendite/test-fn-genera-ddt-riconsegna-eredita-v1.sql` (il vettore era un ruolo VT senza riga in `vettori`: la FK
nuova lo rifiuta, la fixture costruiva un caso che il modello non ammette).

**Prova sullo scratch** (`scripts/prova_changeset.py`, 2026-11-27, con un estratto in più che simula i CSV e la
convergenza di lock, delete block e ATTIVO): il test nuovo 18 rossi su 22 senza, 22 su 22 con; verdi senza e con i
due adeguati, `create-soggetto-gestori`, `test-risorse-umane`, `test-vettori-gen-codice`,
`test-automazione-attivo-eccezioni-v1`. Catalogo identico prima e dopo. La `preCondition` del `-73` è rossa sullo
scratch di oggi perché la sequenza nasce dal CSV, che la prova non carica: sul database la crea il mirror
`20250813-05`, che gira prima. Guardrail dei changeSet, `COMMENT` al presente, licenze: puliti.
⚠️ Non provato: il risveglio dei mirror sui CSV toccati con l'upsert di tutte le righe (§11.2, «la verifica che le
prende entrambe»); i quattro mirror di registro non hanno guard sulle righe, quello di `sistema_codici` ripassa dal
sync come col vettore il 2026-08-21.

**Documentazione allineata nel giro**: guide `soggetti-e-ruoli-anagrafici` (il ruolo della specializzazione non si
sposta, la bolla punta al vettore, «Vedi anche»), `numerazione-documenti-e-codici` (il PSP), `gestione-dei-pagamenti`
(i due versi PSP–canale), `gestione-ddt` (il vettore acceso, la bolla è storia), `risorse-umane-e-accessi` (il gestore
uno solo, il limite della P.IVA), `automazione-db` §4.2 (la riga dell'eccezione); nota `_ultimo-super-admin`; pagine
`manual/` di `psp`, `vettori`, `gestori`, `fornitori`, `risorse_umane`, `enti_incasso`,
`trgfn_enti_incasso_guard_psp`, `ddt`, e le due nuove `trgfn_psp_guard_enti_incasso_attivi`,
`trgfn_ddt_guard_vettore_attivo`; tolta `manual/gestori_utilities.md`. Doc auto-generata rigenerata dopo
l'apply (Tid, 2026-11-27): `tabelle/gestori_utilities.md` non include più la pagina tolta.
`guide_coinvolte.py` sugli oggetti del giro: in più `gestione-commesse`, `processi-pgagent-funzionali`,
`presidi-e-registri-del-debito`, nota `_note-partizioni`, **coerenti** per assenza (non parlano del ruolo della
risorsa né delle eccezioni toccate); `_ultimo-super-admin` **indietro**, aggiornata. Orfani:
`trgfn_gestori_guard`, `trgfn_enti_incasso_guard_psp`, dettagli interni.

⚠️ **Un ordine da sapere.** Su `risorse_umane` i guard si chiamano `a10_guard_*` e vengono prima del lucchetto
generato (`a10_lock_columns`): un ruolo d'altro tipo parla con `E_SOGGETTI_RUOLI`, e per l'ultimo SUPER_ADMIN parla
il suo guard, prima di `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`. Sulle altre quattro il lucchetto parla per primo.
Lo dicono la nota del registro e la pagina dell'ultimo SUPER_ADMIN.

#### 25.8.1 Garanzie ritirate

* **«Un canale d'incasso PSP, anche spento, ha il suo PSP acceso»** (`pagamenti.enti_incasso`, D-T8c-12): vale ora
  per i soli canali accesi. Lettori lato DB: la distinta (`pagamenti.vendite_contabili.ente_incasso_id`) nasce su un
  canale acceso, per il suo require ATTIVO: non ne dipende; nessuna funzione né vista legge `anagrafiche.psp`
  passando da un canale (letto sul catalogo, 2026-11-27).
* `anagrafiche.gestori_utilities`: nessun lettore, né DB né `backend/`/`frontend/` (§25.5).

#### 25.8.2 Da decidere (Tid)

* **D-T8c-14 — la riconsegna col vettore spento.** `vendite.fn_genera_ddt_riconsegna` copia il vettore della bolla
  d'origine nella bolla di riconsegna. Se quel vettore è stato spento, la riconsegna **è rifiutata** con
  `E_DDT_VETTORE_NON_ATTIVO`, e l'operatore non ha modo di scegliere prima un altro vettore. Strade: (a) com'è
  scritto, il rifiuto; (b) il verbo eredita il vettore solo se è acceso, altrimenti lo lascia vuoto, e l'operatore
  lo sceglie sulla bozza. Proposta **b**: la riconsegna nasce in bozza, e il vettore lo si sceglie lì.
* ✅ **Decisa b** (Tid, 2026-11-27). `20_code/vendite/20261126-75`: il vettore passa da un `LEFT JOIN` su
  `anagrafiche.vettori` filtrato su `attivo`, come causale, aspetto e modalità di addebito già facevano (la regola era
  scritta nel COMMENT della funzione: il vettore era la sola eredità senza filtro). Corpo dal `20261124-11`,
  verificato identico al catalogo. pgTAP `vendite/test-fn-genera-ddt-riconsegna-eredita-v1.sql`, caso 18 (plan 19):
  senza il changeSet il file si ferma sul rifiuto, con il changeSet 19 su 19. Pagine `manual/` di
  `fn_genera_ddt_riconsegna`, `vettori`, `trgfn_ddt_guard_vettore_attivo` allineate; in
  `fn_genera_ddt_riconsegna` corretta anche una frase superata (il vettore «modificabile in qualunque stato»: dopo
  l'emissione lo blocca il lucchetto della testata).
  ⚠️ **Da sapere**: la stampa rende il vettore vuoto come «Mezzo proprio» (`template-ddt-vendita.html`). Una
  riconsegna emessa senza scegliere il vettore afferma quindi che la merce viaggia col mezzo del venditore. Il
  passo al BE: la bozza col vettore vuoto lo chiede all'operatore prima di emettere (§25.8.3, punto 1).

#### 25.8.3 La richiesta al team BE/FE (✅ censita, 2026-11-27: §26.1)

Censisci, oltre ai file noti, **ogni lettore e scrittore** delle colonne qui sotto che conta sul comportamento di
prima:

1. **Il vettore della bolla** (`vendite.ddt.vettore_soggetto_ruolo_id`), file noti: `ddt_service.py`,
   `ddt_repository.py`, `_schema_da_contratto.py`. Il picker propone solo i vettori accesi di `anagrafiche.vettori`
   (il ruolo, `soggetto_ruolo_id`); due rifiuti nuovi: `E_DDT_VETTORE_NON_ATTIVO`, e `23503` su
   `fk_ddt_vendita_vettore_ruolo` quando il ruolo non è un vettore. Censisci chi conta su «il vettore è un ruolo
   qualunque». La bolla di riconsegna può nascere col vettore vuoto (il vettore d'origine è spento, D-T8c-14 b):
   la bozza lo chiede prima di emettere, perché la stampa rende il vuoto «Mezzo proprio».
2. **Il soggetto delle specializzazioni** (`soggetto_ruolo_id` di `fornitori`, `vettori`, `gestori`, `psp`,
   `risorse_umane`): non si cambia, `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`; `dbops.vw_non_editable_fields` lo
   elenca. Censisci gli scrittori in modifica (form, repository, servizi) e togli la colonna da quelle modificabili.
3. **Il PSP** (`anagrafiche.psp`): il codice lo genera il database e non si cambia; il PSP non si cancella; lo
   spegnimento coi canali accesi risponde `E_PSP_ENTI_INCASSO_ATTIVI`. Secondo §25.4 nessuno lo scrive dal BE:
   conferma.
4. **I canali d'incasso** (`pagamenti.enti_incasso`): codice nuovo `E_ENTE_INCASSO_PSP_SPENTO` (riaccendere un canale
   col PSP spento); un canale spento si modifica anche col PSP spento. Censisci chi conta su «canale PSP ⇒ PSP
   acceso» anche per i canali spenti.
5. I quattro codici nuovi nella tassonomia degli errori del BE e nelle chiavi i18n, se il BE li mappa.
6. Conferma che `anagrafiche.gestori_utilities` non ha lettori nel backend (il `grep` del 2026-11-27 dice di no).

### 25.9 Giro T8b — l'emittente: che cosa è scritto (2026-11-27: applicato, pgTAP verdi, committato)

Al via di Tid (2026-11-27), decisioni tutte come proposte (§25.5), con le precisazioni della riverifica di §25.3 e
il codice di D-T8b-1 preso dalla decisione di §24.9. Range `20261126-83 … -90`: usati `-83 … -89`, **il `-90` resta
libero**. Il `-76` del giro T8c resta libero anche lui: `scripts/prossimo_changeset.py` dà il primo numero dopo il
massimo. S15 (`trgfn_emittenti_fiscali_normalize`) resta a T11. **`-83 … -89` applicati da Tid, pgTAP verdi col
runner (2026-11-27)**: compresi i casi che la prova da owner non poteva dire (il BA fuori dal perimetro, test 11 di
`_pk` e 7 di `_id`). Doc auto-generata rigenerata da Tid, committato lo stesso giorno.

**Baseline B-7** (2026-11-27): fotografia come app in sola lettura (`scripts/sql/codici_errore_famiglie_snapshot.sql`),
uguale su scratch e dbdev. Toccate le **sole due righe del giro**, senza riordinare: `E_BILLING_ACCOUNT_NOT_FOUND`
`NOT_FOUND` 1 → 3 (i due risolutori), `E_PARAMETRO_INVALIDO` 270 → 271 (il ramo `<= 0` di `_id`); famiglie invariate.
⚠️ Il rifiuto di `fn_parametri_importo_utility` non è nella misura, per costruzione: `dbops.vw_codici_errore_forme_condizione`
legge solo le funzioni plpgsql, e quella è `sql` `BEGIN ATOMIC`. Previsti +2 e misurato +1: si scrive il misurato.
Confronto (`codici-errore-baseline.sh` sullo scratch): 213 codici, zero accumuli, zero ristretti, zero rientrati.
Le altre differenze fra la baseline e la fotografia (una cinquantina di righe, codici nuovi e conteggi di altri
cantieri, fra cui `E_SCRIPT_CHIAMATA_NON_VALIDA`, `E_TRIGGER_ARGOMENTI_INVALIDI`, `E_LOTTO_NON_TROVATO`, i codici
della veste e della sorgente) non sono di questo giro e restano.

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/anagrafiche/20261126-83` | `anagrafiche.fn_check_billing_account_esiste`, nuova: «l'id è un billing account?», `SECURITY DEFINER`, `BEGIN ATOMIC`, NULL → NULL (D-T8b-1) |
| `20_code/anagrafiche/20261126-84` | `fn_get_emittente_fiscale_id`: `<= 0` → `E_PARAMETRO_INVALIDO`, un id che non è un BA → `E_BILLING_ACCOUNT_NOT_FOUND`; NULL resta la predefinita (il lotto); COMMENT al presente |
| `20_code/anagrafiche/20261126-85` | `fn_get_emittente_fiscale_pk`: un id che non è un BA → `E_BILLING_ACCOUNT_NOT_FOUND`; COMMENT al presente |
| `20_code/script/20261126-86` | solo il COMMENT di `script.fn_get_ba_emittente_sr_id`, al presente (il BA ha sempre il collegamento; il lettore non solleva, rifiutano gli involucri) |
| `20_code/anagrafiche/20261126-87` | `fn_parametri_importo_utility`: un ruolo che non è un emittente, o NULL, → `E_PARAMETRO_INVALIDO`; resta `BEGIN ATOMIC`, il rifiuto è la prima istruzione (D-T8b-2) |
| `20_code/anagrafiche/20261126-88` | `trgfn_emittenti_fiscali_guard_codice_forma`: solo commenti e COMMENT (la colonna è `varchar(32)`; il maiuscolo due volte è voluto, con la ragione) (D-T8b-3, §15.2) |
| `20_code/anagrafiche/20261126-89` | `trgfn_emittenti_fiscali_default_guard`: Scopo, nome della funzione nel log al posto di `TG_NAME`, conteggi `bigint`, COMMENT; nessun predicato (D-T8b-4) |

Attributi vivi invariati su ogni funzione toccata (`_id` resta `VOLATILE`, `_pk` e i parametri `STABLE`, nessuna
`SET`); firme invariate, ri-ancorate con `%TYPE`. L'`EXECUTE` della funzione nuova lo danno i privilegi di default.

CSV (i mirror sono `runOnChange`): `codici_errore.csv`, la nota di `E_EMITTENTE_DEFAULT_SINGLETON` (era `NULL`) e
quella di `E_BILLING_ACCOUNT_NOT_FOUND` (nominava il solo lookup); `messaggi_errore.csv`, frase, causa e soluzione
di `E_EMITTENTE_DEFAULT_SINGLETON` riscritte per chi usa il programma. ⚠️ **Correzione di D-T8b-4**:
`causa_fallimento` resta `NULL` **di proposito** (il suo COMMENT: «decide il processo»; un valore solo su 1297
codici): non era un vuoto da riempire.

pgTAP: nuovi `anagrafiche/test-fn-get-emittente-fiscale-id-v1.sql` (7) e
`anagrafiche/test-emittenti-fiscali-default-singleton-v1.sql` (4, **runner owner**: la via di servizio spegne il
rifiuto della cancellazione, con `lock_timeout`). Adeguati `anagrafiche/test-fn-get-emittente-fiscale-pk.sql` (i
test 6-9 provavano proprio i livelli di riserva su un id inventato: ora è `E_BILLING_ACCOUNT_NOT_FOUND`; nuovo 11, il
BA fuori perimetro; plan 11), `vendite/test-parametri-importo-utility-v1.sql` (13, 14; plan 14),
`anagrafiche/test-emittenti-fiscali.sql` (15, `E_SOGGETTI_RUOLI`; plan 15), `anagrafiche/test-emittenti-fiscali-codice-forma.sql`
(solo la ragione del 9).

**Prova sullo scratch** (`scripts/prova_changeset.py`, i sette changeSet, 2026-11-27; gira da owner):

| pgTAP | senza | con |
| --- | --- | --- |
| `test-fn-get-emittente-fiscale-id-v1` | 4/7 (rossi 4, 5, 6: il contratto nuovo) | 7/7 |
| `test-fn-get-emittente-fiscale-pk` | 9/11 (rossi 6, 7) | 11/11 |
| `test-parametri-importo-utility-v1` | 12/14 (rossi 13, 14) | 14/14 |
| `test-emittenti-fiscali`, `-default-singleton-v1`, `-codice-forma` | verdi (provano guard che c'erano) | verdi |
| `test-fn-lookup-utilities-per-ba`, `-legge-il-ba-v1`, `script/test-ba-emittente-risoluzione-v1`, `test-guard-albero-ba-omogeneo-v1`, `test-ba-cambio-emittente-storia-v1`, `vendite/test-fn-list-ddt-da-pushare-v1`, `-genera-pratica-da-preventivo-v1`, `-commesse-core-functions-v1`, `-fn-create-contratto-v1`, `dbops/test-fn-pgtap-crea-fattura-v1` | verdi | verdi, uguali |
| `rls/test-rls-billing-account-returning-secondo-emittente` | 9/10 | 9/10, lo stesso rosso: da owner il test di perimetro lo è per costruzione |

Catalogo identico prima e dopo ogni prova. Guardrail dei changeSet (forme, `COMMENT` al presente, `runOnChange`):
puliti. ⚠️ **Non provato**: `vendite/test-documenti-numerazione-trasloco-v1.sql` (non comincia con `BEGIN`, lo
script non lo lancia); col runner dell'app il test 11 di `_pk` e il 7 di `_id` (il BA fuori dal perimetro: da owner
la RLS non c'è, ed è quello il caso che prova la DEFINER); il risveglio dei mirror sui due CSV. I backfill di
`80_data` che chiamano `_pk` (`20260501-17`, `20260526-07`, `20260601-24`) passano il BA di un documento, che ha la
FK: non dipendono dal ramo nuovo. ⚠️ Baseline B-7 da riallineare dopo l'apply, sulle sole righe del giro: punti
nuovi per `E_BILLING_ACCOUNT_NOT_FOUND` (+2) ed `E_PARAMETRO_INVALIDO` (+2, `_id` e i parametri), da misurare.
⚠️ Superato: misurata e riallineata dopo l'apply, in testa a questa sezione.

**Documentazione allineata nel giro**: guida `emittenti-fiscali` (§«Due chiavi per la stessa azienda» riscritta, la
riga del «Vedi anche», la tabella dei rifiuti: il secondo gestore globale lo ferma l'indice, più i due rifiuti
nuovi); nota `_emittente-del-billing-account` (i risolutori per chi scrive, il «Vedi anche»); pagine `manual/` di
`fn_get_emittente_fiscale_id`, `fn_get_emittente_fiscale_pk`, `fn_parametri_importo_utility`,
`trgfn_emittenti_fiscali_guard_codice_forma`, `trgfn_emittenti_fiscali_default_guard`, `script/fn_get_ba_emittente_sr_id`,
e nuova `fn_check_billing_account_esiste`. `soggetti-e-ruoli-anagrafici` e `pgtap-come-si-scrive-un-test`:
**coerenti**. Doc auto-generata rigenerata da Tid dopo l'apply (2026-11-27).

#### 25.9.1 Garanzie ritirate

* **«`fn_get_emittente_fiscale_id` e `_pk` rispondono sempre un'azienda a un id positivo»**: un id che non è un BA
  ora solleva. Lettori lato DB (§25.3, una ventina): passano tutti il BA di una riga con la FK (documenti, commesse,
  attività, contratti), o di un parametro già validato dal chiamante, o NULL (il lotto, che resta com'era). ⚠️ I
  normalizzatori `BEFORE` di DDT e reso: su un BA inesistente prima parlava la FK (`23503`) dopo di loro, ora parla
  `E_BILLING_ACCOUNT_NOT_FOUND`. Nessun lettore DB conta sulla risposta di riserva (provato sui pgTAP vicini).
* **«`fn_parametri_importo_utility` risponde sempre qualcosa per un'utility che esiste»**: per un ruolo non `EF` ora
  solleva. Lettori: `fn_ricalcola_totali_fattura` e `fn_parametri_importo_riga` (l'emittente della fattura),
  `fn_lookup_utilities_per_ba` (da `_pk`, sempre un emittente): non ne dipendono finché le fatture portano un
  emittente vero; la FK della fattura su `emittenti_fiscali` è T12.

#### 25.9.2 La richiesta al team BE/FE (✅ censita, 2026-11-27: §26.1)

Censisci, oltre ai file noti, **ogni chiamante** delle funzioni qui sotto che conta sul comportamento di prima:

1. **`anagrafiche.fn_get_emittente_fiscale_pk` e `fn_get_emittente_fiscale_id`**, file noti:
   `billing_account_repository.py`, `valuta_resolver.py`, `billing_account_service.py`, `pratiche_repository.py`,
   `pipeline_repository.py`, `preventivi_repository.py`, `contratti_repository.py`, `commesse_repository.py`. Un id
   che non è un billing account risponde ora **`E_BILLING_ACCOUNT_NOT_FOUND`** (`NON_TROVATO`, 404 come per il
   lookup di §24.9), non più l'azienda di chi agisce o la predefinita; `_id` con un id `<= 0` risponde
   `E_PARAMETRO_INVALIDO`. Censisci chi conta su «un id qualunque riceve un'azienda» (test, mock, rami con un id
   inventato) e chi dovrebbe passare dal BB `richiedi_billing_account_trovato` prima di chiamare.
2. **DDT e resi con un billing account inesistente**: il rifiuto arriva ora da `E_BILLING_ACCOUNT_NOT_FOUND`, prima
   dalla FK della testata (`23503`). Censisci chi traduce quella FK in un errore di campo.
3. **`anagrafiche.fn_parametri_importo_utility`**: un ruolo che non è un emittente, o NULL, risponde
   `E_PARAMETRO_INVALIDO`. File noto: `apps/vendite/tests/db/test_group_attivita_parametri_importo_db.py`.
4. Nessun codice nuovo: `error_policies_generated.py` non cambia. Conferma.

### 25.10 Verifica critica di T8a prima del giro (2026-11-27)

Riletta sul catalogo dello scratch (`zeroerp_ruoli`) e sulle guide dopo T8c e T8b, prima del via di Tid. Nessuna
misura sui dati entra come motivo: tutto ciò che segue è struttura (colonne, vincoli, trigger, corpi, registri).
Le decisioni di §25.5 restano; qui ciò che il catalogo dice di diverso, e quattro scelte nuove.

**Due decisioni non si scrivono come sono scritte.**

* **D-T8a-6 non ha dove poggiare: `soggetti_ruoli` non ha `attivo`.** Le sue colonne sono `id`, `soggetto_id`,
  `tipo_ruolo_id`, `meta` e l'audit: nessuna riga ATTIVO può legare il ruolo al suo legame, perché il motore lega un
  `attivo` del padre a quello del figlio, e qui il padre non ne ha. L'«acceso» di un ruolo sta nelle
  specializzazioni (`clienti.attivo`, `fornitori.attivo`…), cioè in una tabella diversa per ogni tipo. L'asimmetria
  di S55c resta vera, ma il rimedio è un'altra cosa. Strade: (a) un guard sul legame del ruolo, «il **soggetto** del
  ruolo è acceso», scritto a mano (due passi: il BB `trgfn_child_requires_active_parent` vuole una FK diretta), più
  il verso opposto su `soggetti`; (b) **D-T8a-6 esce da T8a e va a T12**, che decide che cosa vuol dire «un ruolo
  acceso»; (c) l'asimmetria è voluta e si scrive. Proposta **b**: è la domanda di T12, e un guard scritto ora sul
  soggetto andrebbe rifatto quando T12 dà l'acceso al ruolo.
* **D-T8a-12 si scontra con D-T8a-1 a, e il BLOCK non si riscrive.** Il BLOCK dello spegnimento del conto è un
  trigger dell'automazione ATTIVO (`dbops.trgfn_prevent_deactivate_if_children`, montato da `ci_apply`): un DDL su di
  lui è vietato (linee-guida-sql §11.5), e il BB non conosce la validità (conta le figlie, o le figlie attive se la
  figlia ha `attivo`; i legami non l'hanno). Le strade sono due, e nessuna è quella scritta:
  * una riga in `dbops.automazione_attivo_eccezioni` per `conto_bancario_id` dei due legami, e un BLOCK scritto a
    mano che conta i legami validi oggi o dopo. Ma l'eccezione è **per FK** e toglie anche il REQUIRE: «conto
    attivo» perde la sede che D-T8a-1 **a** gli dà, e torna ai guard immediati, cioè D-T8a-1 **b**;
  * il BB impara la validità: «se la figlia ha `valido_al`, contano solo le figlie valide nel giorno operativo o
    dopo». È un cambio di **modello dell'automazione**: le coppie BLOCK con una figlia che ha `valido_al` sono una
    trentina (letto sul catalogo il 2026-11-27: billing account, contratti, listini, titoli IVA, risorse umane,
    override degli utenti…), e per ognuna il comportamento cambia. È anche la sola strada che corregge il gemello
    che D-T8a-12 non nomina: `trg_soggetti_a10_soggetti_conti_bancari_block_deact_upd`, per cui **un soggetto con un
    conto storico non si spegne**. Ed è lo stesso difetto di S57e (brief del reseller) e di D-T8c-9: tre casi, una
    regola, che per la regola del 2 vuole una sede sola.
  Proposta: la seconda, come **tema a sé** fuori da T8a (tocca la guida `automazione-db` §4.2 e tutte le coppie);
  in T8a D-T8a-12 resta in attesa, e D-T8a-1 **a** regge com'è.
* **Con D-T8a-12 e D-T8a-1 a insieme si apre un buco, qualunque strada si prenda.** Oggi un conto spento non ha
  legami (il BLOCK lo impedisce) e il guard immediato rifiuta ogni `UPDATE` di un legame su un conto spento. Se un
  conto con soli legami chiusi si può spegnere, e i guard immediati si ritirano, un legame chiuso su un conto spento
  si **riapre** allungando `valido_al`: il REQUIRE scatta solo su `INSERT` o `UPDATE OF conto_bancario_id`, e non
  parla. Chi fa D-T8a-12 deve anche far guardare «legame valido ⇒ conto attivo» al cambio delle date. La vista e la
  funzione del predefinito filtrano `cb.attivo`, quindi la scelta del conto non sbaglia; sbaglia la proprietà.

**Correzioni dell'analisi di §25.2.**

* **D-T8a-2 e D-T8a-7: un vincolo non porta un codice di dominio.** Un CHECK risponde `23514`, un EXCLUDE `23P01`,
  col nome del vincolo nel campo `CONSTRAINT`: il contratto dei codici vale solo su `P0001`
  (Messaggi-di-Errore §«Cosa esce dall'eccezione, oltre al testo»). «CHECK, codice suo» si scrive come il precedente di
  `E_DATA_CHIUSURA`: un guard `BEFORE ROW` che parla col codice, e il vincolo dietro, come rete. Per D-T8a-7 vale lo
  stesso: oggi il doppio predefinito risponde `23505` dall'indice, e il BE non ha un codice da mostrare.
* **D-T8a-7: il lettore c'è già.** `vw_conti_bancari_per_ruolo` tiene solo i legami validi nel giorno operativo, e
  `fn_get_conto_bancario_predefinito` legge la vista: «il lettore prende il predefinito valido oggi» è già vero, e il
  giro non tocca né vista né funzione. Il lavoro è sostituire i tre indici unici del predefinito
  (`ix_soggetti_conti_bancari_predef_per_uso`, `uq_src_bancari_predefinito_istanza`, `…_no_istanza`) con tre
  EXCLUDE sul periodo `daterange(valido_dal, valido_al, '[]')`: l'istanza NULL vuole il suo EXCLUDE con `WHERE`, come
  oggi l'indice, perché `NULL = NULL` non esclude. L'EXCLUDE è più largo dell'indice unico che sostituisce: le righe
  di oggi lo reggono per costruzione, senza `NOT VALID`. Indietro l'esempio «sostituzione programmata» della guida.
* **D-T8a-4: il lock dell'IBAN vede l'IBAN prima della normalizzazione.** I trigger `BEFORE` girano in ordine di
  nome: `trg_conti_bancari_a10_lock_columns_upd` precede `trg_conti_bancari_ins_upd_normalize`. Un `UPDATE` che
  riscrive lo stesso IBAN nella forma stampata («IT60 X054…») è rifiutato come un cambio. Il normalize, riscritto da
  D-T8a-8, prende un nome che lo mette prima (`a05_`, come `trg_soggetti_a05_guard_id_fiscale_immutabile_upd`), e il
  BE toglie `iban` dalle colonne modificabili.
* **D-T8a-4: `istanza_utility_id` del legame del ruolo non è nominata.** Il lock prende conto, soggetto o ruolo e
  (D-T8a-5) `uso`; l'istanza resta modificabile, e spostare un legame da «tutto il ruolo» a «una fornitura» cambia
  il gradino della cascata e il perimetro dei mandati che lo nominano. Va detto se si blocca anche lei.
* **D-T8a-11 con D-T8a-4: lo snapshot diventa una copia.** Con l'IBAN bloccato sul conto e il conto bloccato sul
  legame, «l'IBAN del conto alla nascita e al cambio del legame» vale sempre l'IBAN del conto del legame di oggi:
  `iban_snapshot` è un derivato, e la sua ragione nella guida («resta anche se il conto cambia») non c'è più, perché
  il conto non cambia. Strade: (a) lo scrive il trigger, sempre, e il BE non lo manda; (b) la colonna si ritira e si
  legge dal conto. `intestatario_snapshot` non è toccato da D-T8a-11: resta un dato libero, e va detto.
* **D-T8a-8: tre copie della normalizzazione, una mancante.** IBAN e BIC si normalizzano in
  `trgfn_conti_bancari_normalize`, l'IBAN anche in `trgfn_sepa_mandati_guard` (`iban_snapshot`); `bank_branches.bic_swift`
  non si normalizza affatto (nessun trigger, solo il CHECK). Con D-T8a-8 le regole hanno due consumatori: per la
  regola del 2 vanno in una funzione `IMMUTABLE` di `script` (una per l'IBAN, una per il BIC), registrata nel
  catalogo, e i trigger la chiamano. Se D-T8a-11 è **a**, l'IBAN del mandato non si normalizza più (lo copia dal
  conto) e la copia del guard SEPA si ritira. Nella stessa funzione delle filiali vanno `bank_code` e `branch_code`
  (via spazi e separatori, maiuscolo, gli zeri restano): D-T8a-9 li confronta con l'IBAN e D-T8a-10 li rende unici,
  e «03069» con uno spazio sarebbe un'altra filiale.
* **D-T8a-9: due versi, e la lista dei paesi è un dato.** Il guard sul conto (`INSERT OR UPDATE OF iban,
  bank_branch_id`) non basta: `bank_code` e `branch_code` della filiale non hanno lock, e correggerli rende
  incoerenti i conti che ci stanno. Serve il verso della filiale. «Per ora `IT` e `SM`» scritto nel corpo è un
  elenco a codice; la sede naturale è `config.stati` (ha `codice_iso2`), con le posizioni di banca e filiale
  nell'IBAN: IT e SM entrano dal seed, e un paese nuovo (FR, ES hanno la loro struttura) è una riga, non un
  changeSet. Proposta da decidere: **D-T8a-13**.
* **D-T8a-10: il paese è `soggetti.stato_id`, a due passi, e cambia.** Il soggetto della banca porta lo stato in
  `stato_id` (NOT NULL, FK su `config.stati`); la filiale ci arriva da `soggetto_ruolo_id` → `soggetti_ruoli.soggetto_id`
  (bloccato) → `soggetti.stato_id`, modificabile finché l'identificativo fiscale non è bloccato
  (`trgfn_soggetti_guard_id_fiscale_immutabile`). Quindi è un guard, come §25.5 prevedeva, con **tre** obblighi: il
  verso della filiale (`INSERT OR UPDATE OF bank_code, branch_code, soggetto_ruolo_id`), il verso del soggetto
  (`UPDATE OF stato_id` di un soggetto che ha filiali), e la concorrenza (due filiali nate insieme non si vedono:
  un `pg_advisory_xact_lock` sulla coppia normalizzata).
* **D-T8a-1 a: il codice si ritira.** `E_CONTO_BANCARIO` lo sollevano solo i due guard che si ritirano: va
  `obsoleto_dal` nel catalogo dei codici, e via le due righe di `db/pgtap/dbops/test-punti-canale-campo-v1.sql`.
  Il BE riceve, al COMMIT, `E_ATTIVO_PADRE_NON_ATTIVO`.
* **D-T8a-3 a con il lock: resta un caso solo.** Con l'IBAN bloccato il paese si ricalcola uguale a ogni `UPDATE`;
  il ricalcolo conta all'`INSERT` e quando qualcuno scrive un paese diverso, che il normalize sovrascrive in
  silenzio. Il BE smette di mandarlo.
* **S18d regge.** `emittenti_fiscali_utilities.utility_id` è `bigint` contro `config.utilities.id` `integer`, con FK;
  nessuna vista dipende dalla colonna: l'`ALTER … TYPE integer` passa.

**Guide** (`scripts/guide_coinvolte.py`, 7 oggetti, 2026-11-27): le cinque di §25 più nessuna nuova.

| Guida | Esito |
| --- | --- |
| [gestione-conti-bancari](../../guide/gestione-conti-bancari.md) | **coerente** oggi; **indietro** nel giro: §«Il registro degli IBAN» (normalizzazione, paese, IBAN bloccato), §«Le banche e le filiali» (unicità per paese, coerenza con l'IBAN), §«I due legami» (predefinito per periodo, non bloccato, colonne bloccate), §«Che cosa si spegne» (un solo `E_*`, al COMMIT), §«I mandati SEPA» (D-T8a-11), §«Che cosa il database non tiene» (svuotata), l'esempio della sostituzione programmata |
| [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md) | **indietro** con D-T8a-5 (l'`uso` del legame d'incasso non cambia) e D-T8a-11 |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **coerente**; se D-T8a-6 va a T12, nessuna frase in T8a |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md), [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md) | nominano `emittenti_fiscali_utilities` e `bank_branches` per altro: **coerenti** per assenza |

Le altre correzioni (il guard davanti al CHECK e all'EXCLUDE, il nome del normalize, la funzione di normalizzazione,
i versi di D-T8a-9 e D-T8a-10, il codice ritirato) seguono dalle decisioni prese e non ne chiedono di nuove.

**Cinque decisioni nuove, ✅ decise da Tid il 2026-11-27, tutte come proposte.** Le strade scartate: per D-T8a-6 un
guard sul soggetto del ruolo subito, o «voluta»; per D-T8a-12 un'eccezione per FK e BLOCK a mano, con D-T8a-1 a
**b**; per D-T8a-11 il ritiro della colonna.

* **D-T8a-6 b**: esce da T8a e va a **T12**, che decide che cosa vuol dire «un ruolo acceso». In T8a l'asimmetria di
  S55c non si tocca;
* **D-T8a-12**: tema a sé, in [brief-db-block-attivo-e-validita](../work-done/2026/brief-db-block-attivo-e-validita.md) (⚠️ chiuso il
  2026-11-28 con D-BV-0 **A**: il BB non impara la validità, il conto chiuso si ritira; un tempo aperto, non
  iniziato): il BB dell'automazione che impara la validità, per tutte le coppie, con S57e (D-R-4 del reseller) e il
  gemello del soggetto. **In T8a il BLOCK del conto resta com'è**, e D-T8a-1 **a** regge: senza D-T8a-12 un conto
  spento non ha legami, e il buco delle date non si apre. Il guard sulle date del legame va in quel brief;
* **D-T8a-11 a**: `iban_snapshot` lo scrive sempre il trigger, dall'IBAN del conto del legame, alla nascita e al
  cambio del legame; il BE non lo manda. La normalizzazione dell'IBAN nel guard SEPA si ritira;
  `intestatario_snapshot` resta un dato libero, e la guida lo dice;
* **D-T8a-13**: le posizioni di banca e filiale nell'IBAN stanno su `config.stati`; IT e SM entrano dal seed, e il
  guard di D-T8a-9 le legge da lì.
* **D-T8a-4 bis**: `istanza_utility_id` del legame del ruolo **si blocca** (Tid, 2026-11-27, sulla proposta scritta in
  chat): spostare un legame fra «tutto il ruolo» e una fornitura ne cambia il gradino nella cascata e il perimetro dei
  mandati; una correzione chiude il legame e ne apre uno nuovo.

### 25.11 Giro T8a — che cosa è scritto (2026-11-27: applicato, pgTAP verdi, doc rigenerata)

**Applicato** da Tid su scratch e dbdev il 2026-11-27 (16:54-16:55, tutti e venti `EXECUTED` nel `databasechangelog`), pgTAP verdi, doc auto-generata rigenerata.

Al via di Tid (2026-11-27), range da `scripts/prossimo_changeset.py`, occupato subito con i segnaposto: `20261127-11 …
-30` (gli ultimi presi uno alla volta quando la prova li ha resi necessari). Tutti usati. ⚠️ Con D-T8a-14 (Tid,
2026-11-27, prima di ogni apply) i file `-12 … -29` sono stati **rinumerati** `-13 … -30`: il cambio di tipo delle
colonne doveva venire prima delle funzioni che le ancorano con `%TYPE` (00_schema e 20_code girano mescolati per
numero, linee-guida-sql §11.14), e niente era applicato né committato.
Gli `id` dei messaggi `1562 … 1568` (`messaggi_errore.csv`) sono di questo giro.

| ChangeSet | Che cosa |
| --- | --- |
| `00_schema/config/20261127-11` | `config.stati.iban_pos_banca`, `iban_len_banca`, `iban_pos_filiale`, `iban_len_filiale`, tutte o nessuna (D-T8a-13) |
| `00_schema/anagrafiche/20261127-12` | IBAN, BIC e codici di banca e filiale in `text` (D-T8a-14); i codici prendono il CHECK di forma che il tipo dava come lunghezza |
| `00_schema/anagrafiche/20261127-13` | `emittenti_fiscali_utilities.utility_id` a `integer` (S18d); toglie prima le due `BEGIN ATOMIC` che la leggono e il guard generato `…_guard_utility_tipo_r_cd07ac` (`DROP TRIGGER IF EXISTS`, §11.5) |
| `00_schema/anagrafiche/20261127-14` | i tre indici unici del predefinito diventano tre EXCLUDE sul periodo (D-T8a-7 a) |
| `00_schema/anagrafiche/20261127-15` | `CHECK NOT (predefinito AND bloccato)` sui due legami (D-T8a-2) |
| `20_code/script/20261127-16` | `script.fn_normalizza_codice_bancario`, il BB della forma di IBAN, BIC e codici (D-T8a-8) |
| `20_code/anagrafiche/20261127-17` | `trgfn_conti_bancari_normalize` col BB e il paese sempre dall'IBAN; rimontato **per funzione** in `a01` (D-T8a-3 a) |
| `20_code/anagrafiche/20261127-18` | `trgfn_bank_branches_normalize`, nuovo, in `a01` |
| `20_code/anagrafiche/20261127-19` | ritirati i due guard immediati «conto attivo» e i loro montaggi (D-T8a-1 a) |
| `20_code/anagrafiche/20261127-20` | `trgfn_conti_legami_guard_predefinito`, una funzione per i due legami, in `a12`: `E_CONTO_PREDEFINITO_BLOCCATO`, `E_CONTO_PREDEFINITO_SOVRAPPOSTO` |
| `20_code/anagrafiche/20261127-21` | `fn_iban_coerente_con_filiale` (`BEGIN ATOMIC`) e i due guard, conto e filiale, in `a12`: `E_CONTO_IBAN_FILIALE_INCOERENTE`, `E_FILIALE_CODICI_CONTI_INCOERENTI` (D-T8a-9) |
| `20_code/anagrafiche/20261127-22` | `fn_filiale_stessi_codici` (`BEGIN ATOMIC`) e i due guard, filiale e soggetto, in `a12`, col lock consultivo: `E_FILIALE_DUPLICATA` (D-T8a-10) |
| `20_code/anagrafiche/20261127-23` | `trgfn_sepa_mandati_guard`: `iban_snapshot` sempre dall'IBAN del conto del legame (D-T8a-11 a) |
| `20_code/anagrafiche/20261127-24` | i COMMENT al presente di conti, filiali, legami e mandati |
| `80_data/changelog/20261127-25` | la bonifica delle righe di oggi (forma, paese, snapshot), coi trigger sospesi |
| `90_end/20261127-26` | il runner dei lock su `anagrafiche` (D-T8a-4, -4 bis, -5): su dbdev il job dei lock è serale |
| `20_code/anagrafiche/20261127-27` | ricreate `fn_parametri_importo_utility` e `fn_parametri_importo_riga`, corpo invariato (dagli ultimi YAML, verificati col vivo); COMMENT della seconda riscritto al presente |
| `90_end/20261127-28` | il runner GUARD_UTILITY rimonta il guard tolto da `-13` |
| `20_code/dbops/20261127-29` | `dbops.fn_pgtap_crea_filiale_bancaria` dà un codice filiale libero nel paese; nuovo `dbops.fn_pgtap_iban` |
| `20_code/anagrafiche/20261127-30` | sul legame del ruolo il guard dell'istanza passa in `a12`, dopo il lucchetto dell'istanza |

CSV (append, i mirror sono `runOnChange`): `config/stati.csv` (le quattro colonne in coda; Italia e San Marino `6,5,11,5`;
⚠️ San Marino aveva `codice_iso2` vuoto: ora `SM`/`SMR`, perché il guard trova lo stato dall'IBAN), il mirror
`20250716-03` con le quattro colonne `NUMERIC`; `dbops/automation_lock_columns.csv` (8 righe);
`config/codici_errore.csv` e `config/messaggi_errore.csv` (sette codici nuovi; `E_CONTO_BANCARIO` con `obsoleto_dal`
2026-11-27). Campi contati dopo l'ultima scrittura: nessuna riga storta.

**Due regole delle fasi, applicate nel giro.** La normalizzazione va in `a01` e non in `a05`: la fase dei valori che
guard e lucchetti confrontano (linee-guida-trigger). I guard che possono rifiutare la stessa riga del lucchetto
generato (`a10_lock_columns`) stanno in `a12`, un numero libero della zona dei guard, perché fra due rifiuti parli
prima l'immutabilità. Per lo stesso motivo il guard dell'istanza del legame del ruolo, che era `a10_guard_istanza`
e ordinava prima del lucchetto, è passato in `a12` (`-30`).

**`%TYPE`.** Parametri, ritorni e variabili delle funzioni nuove sono ancorati alle colonne (IBAN, codici, id,
`function_name`). Il BB `fn_normalizza_codice_bancario` resta in `text` di proposito, e lo dice: serve quattro
colonne di lunghezze diverse. Il builder della filiale riprende i `%TYPE` dello YAML di nascita, che il corpo vivo
non porta.

pgTAP: nuovo `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` (26), interrotto senza il giro, 26 su 26
con. Adeguati, perché costruivano casi che il modello ora rifiuta: tredici fixture con IBAN letterali o filiali dai
codici di lunghezza variabile (`dbops.fn_pgtap_iban`, codici di 5 cifre), `test-conti-bancari-istanza-cascata` (test
8: il codice di dominio al posto del `23505`), `test-istanza-dello-stesso-soggetto-v1` (test 3, il nome `a12`; test
12, l'`UPDATE` dell'istanza lo ferma il lucchetto), `test-punti-canale-campo-v1` (tolti i due guard ritirati).

**Prova sullo scratch** (`scripts/prova_changeset.py`, 2026-11-27, con un estratto in più nello scratchpad che simula
i CSV): l'estratto gira per intero, catalogo identico prima e dopo. Dei 59 pgTAP che nominano gli oggetti del giro,
54 verdi col giro. ⚠️ Due rossi **da proprietario**: `rls/test-rls-pagamenti-perimetro` (9) e
`pagamenti/test-distinta-numerazione-registro-v1` (2) sono asserzioni di visibilità sotto RLS, e la prova gira da
proprietario. La versione di `HEAD`, senza il giro, lanciata da proprietario dà gli stessi rossi uno per uno; come
applicazione è verde. Non è una regressione, ma la prova non lo dimostra: vanno guardati **dopo l'apply**, come app.
✅ Dopo l'apply (Tid, 2026-11-27) i pgTAP sono verdi, questi due compresi.
Tre test la prova non li lancia (non transazionali o con più `BEGIN`): `test-soggetti-indirizzi-required`,
`test-soggetti-ruoli-indirizzi-required`, `test-toponomastica-stradario-generale`. Guardrail dei changeSet, `COMMENT` al
presente, `%TYPE` (`guardrail_forme_changeset`), letterali, timestamp: puliti.
⚠️ Non provati: le `preCondition` di `-25` e `-26` (la prova le legge sul database di prima: lì sono rosse per
costruzione); il caricamento vero dei CSV e il risveglio dei mirror (simulati); il verso del soggetto di D-T8a-10 come
caso costruito (nessuna natura del seed costruisce una banca PG estera: il test 16 è un presidio di forma, dichiarato).

**Documentazione allineata nel giro**: guide `gestione-conti-bancari` (registro, filiali, legami, che cosa si spegne,
mandati, i limiti rimasti, l'esempio della sostituzione programmata, «Vedi anche»), `gestione-dei-pagamenti` (il legame
d'incasso non si sposta), `pgtap-come-si-scrive-un-test` (`fn_pgtap_iban`); pagine `manual/` di `conti_bancari`,
`soggetti_conti_bancari`, `soggetti_ruoli_conti_bancari`, `trgfn_sepa_mandati_guard`; tolte le pagine dei due guard
ritirati. `guide_coinvolte.py` sugli oggetti del giro: in più `soggetti-e-ruoli-anagrafici`, `emittenti-fiscali`,
`gestione-degli-indirizzi`, `configurazione-e-gestione-parametri`, `generazione-cliente`, `gestione-dei-contatti`,
`gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `risorse-umane-e-accessi`: **coerenti** per
assenza (nominano soggetti, stati o istanze per altro). ✅ Doc auto-generata rigenerata dopo l'apply (Tid, 2026-11-27).

**Baseline B-7** (2026-11-27): fotografia come app in sola lettura su scratch e dbdev, uguali. Un solo accumulo, del
giro: `E_DBOPS_CHIAMATA_NON_VALIDA` prende `NOT_FOUND` da `dbops.fn_pgtap_iban` (una filiale che non c'è). È un
uso legittimo: la nota del catalogo definisce il codice anche per «un id assente». Aggiornata la sola sua riga, al
valore misurato (`NOT_FOUND,PARAMETRO`, 18 punti, che può contare punti di altri cantieri), senza riordinare il
file; le altre righe che la fotografia vede diverse sono di altri cantieri e restano. Confronto: zero accumuli su
entrambi.

#### 25.11.1 Garanzie ritirate

* **«Un legame su un conto spento è rifiutato subito»** (D-T8a-1 a): ora al COMMIT. Lettori lato DB: nessuno conta
  sul momento del rifiuto; la vista e la funzione del predefinito filtrano `cb.attivo`.
* **«Un predefinito per soggetto (o ruolo, istanza) e uso, per sempre»** (D-T8a-7 a): ora per giorno. Lettori lato DB:
  `vw_conti_bancari_per_ruolo` e `fn_get_conto_bancario_predefinito` filtrano la validità e prendono il primo del
  gradino; `pagamenti.trgfn_enti_incasso_guard_conto_incasso` legge solo `uso`; `script.fn_resolve_emittente_*`
  seguono il legame per id. Nessuno conta su un predefinito unico fuori dalla data (catalogo dello scratch,
  2026-11-27).
* **«`iban_snapshot` è quello che scrive chi crea il mandato»** (D-T8a-11 a): ora derivato. Nessun lettore lato DB.

#### 25.11.2 Da decidere (Tid)

* ✅ **D-T8a-14 a** (Tid, 2026-11-27: colonne `text`, **in questo giro**, `20261127-12`). La domanda era:
  **la lunghezza si giudica prima della normalizzazione.** PostgreSQL controlla `varchar(n)` prima dei
  trigger: un BIC di 11 caratteri scritto a gruppi («BPPI IT RR XXX», 14) e un IBAN di 34 scritto a gruppi sono
  rifiutati prima che la normalizzazione li veda. «Si scrive come lo si legge» regge solo dentro la lunghezza. Strade:
  (a) colonne in `text` (il CHECK di formato tiene già la lunghezza vera), con le colonne gemelle di `storico`; (b)
  limite dichiarato. Proposta **a**, in un giro suo; Tid l'ha voluta qui, prima dell'apply.
* **Un dato di dbdev, non un difetto del codice** (controesempio letto il 2026-11-27): su dbdev 466 conti stanno tutti
  sulla filiale 6 «Banca Zero - Filiale Test pgTAP» (03069/01234), con IBAN sintetici di 28 caratteri che non portano
  quei codici. Il guard giudica solo le scritture nuove, quindi l'apply passa; ma la filiale non potrà cambiare
  codici, né quei conti filiale. Sono residui di test: da togliere a mano, se Tid vuole.

#### 25.11.3 La richiesta al team BE/FE (✅ fatta, `e3b39de2b`, 2026-11-27: §26.1)

Censisci, oltre ai file noti (`conti_bancari_service.py`, `conti_bancari_repository.py`, il lato `pagamenti` dei
mandati), **ogni chiamante** che conta sul comportamento di prima:

1. **Normalizzazione**: IBAN, BIC, codici di banca e filiale li normalizza il database (ogni separatore, maiuscolo).
   Ritira la copia della normalizzazione nel BE; censisci chi confronta un IBAN digitato con quello salvato.
2. **`paese` del conto** è sempre derivato dall'IBAN: il BE non lo manda.
3. **Colonne non modificabili**: `conti_bancari.iban`; dei legami `conto_bancario_id`, `uso`, `soggetto_id` /
   `soggetto_ruolo_id`, `istanza_utility_id`. Toglile dalle colonne modificabili; censisci chi le aggiorna (un
   «correggi IBAN», un cambio d'uso). `dbops.vw_non_editable_fields` le espone dopo il runner.
4. **Predefinito bloccato**: `E_CONTO_PREDEFINITO_BLOCCATO` dal DB; ritira `ContiBancariService._guard_predefinito_bloccato`
   (`E_ANAG_VALIDAZIONE`).
5. **Predefinito per periodo**: `E_CONTO_PREDEFINITO_SOVRAPPOSTO` (era `23505` dall'indice). Un cambio programmato
   ora marca il nuovo legame dal suo primo giorno: censisci chi «toglie il segno al vecchio, poi lo mette al nuovo».
6. **Conto spento**: `E_CONTO_BANCARIO` è ritirato; il rifiuto arriva al COMMIT con `E_ATTIVO_PADRE_NON_ATTIVO`.
7. **Filiali**: `E_CONTO_IBAN_FILIALE_INCOERENTE`, `E_FILIALE_CODICI_CONTI_INCOERENTI`, `E_FILIALE_DUPLICATA` (anche
   su un cambio di stato del soggetto della banca).
8. **Mandati SEPA**: `iban_snapshot` lo scrive il DB; il BE non lo manda.
8-bis. **Tipi**: IBAN, BIC, `bank_code`, `branch_code` e `iban_snapshot` sono `text` (erano `varchar`): un valore
   scritto con gli spazi oltre la lunghezza vecchia ora passa e si normalizza. Censisci chi limita la lunghezza nel
   form o nei serializer sulla lunghezza del tipo (il limite vero è il formato).
9. **Codici nuovi** (sette): `error_policies_generated.py` da rigenerare; conferma.

## 26. Il ritorno del team BE/FE (2026-11-27)

Le richieste dei giri T7a, 6, T8a, T8b, T8c e della fase 7 girate dal team BE/FE su `dev/backend-tid`. Qui l'esito
di ognuna, le decisioni prese da Tid sul ritorno e le domande al team DB. T8a è committato (`e3b39de2b`); il resto
è nel working tree, da committare.

### 26.1 L'esito, richiesta per richiesta

| Richiesta | Esito |
| --- | --- |
| §21.7, `test_gli_obbligatori_copiati_dal_primo` | **Fatto.** L'atteso del test leggeva la matrice a mano (`attivo AND obbligatorio`, senza finestra né ripiego): è una delle copie che D-T7a-4 ha ritirato. Ora la legge dalle sedi del DB: `fn_tipo_indirizzo_obbligatorio_per_natura` e `_ammesso_per_natura` per il soggetto, `fn_indirizzi_obbligatori_ruolo` per il ruolo. Nuovo il caso col ripiego nell'elenco (il tipo coperto non si copia). Adeguati anche i tre test del ruolo, che avevano lo stesso oracolo ed erano verdi solo per il seed di FO. 17 verdi sul DB vero, nessuno saltato |
| §25.11.3, T8a | **Fatto e committato** (`e3b39de2b`). |
| §25.9.2, T8b | **Censito.** Nessun chiamante BE conta su «un id qualunque riceve un'azienda»: passano il BA di una riga con FK (pratiche, pipeline, preventivi) o un BA già trovato da `BillingAccountService.get_lookup_by_id` (i cinque form-defaults). Corretti sei commenti che descrivevano il ripiego sulla predefinita. ⚠️ Il controllo di esistenza in `BillingAccountService.list_utilities_for_ba` **resta**: `fn_check_billing_account_esiste` è DEFINER e vede i BA fuori perimetro, e senza il controllo (che passa dalla RLS) un BA di un'altra azienda risponderebbe 403, cioè «esiste». Policy invariate: confermato. Punto 2 (la FK di DDT e resi): vedi D-BE-4. Punto 3: vedi la domanda Q-BE-2 |
| §25.8.3, T8c | **Censito**, punto 1 aperto. Nessuno scrive dal BE il soggetto di una specializzazione (fornitori lo esclude dalle chiavi, le UPDATE di `risorse_umane` toccano unità, date e `attivo`), né il PSP; `gestori_utilities` non ha lettori. `E_DDT_VETTORE_NON_ATTIVO` ed `E_ENTE_INCASSO_PSP_SPENTO` accendono il campo che il DB nomina (`highlight_form_fields`; il vettore nel form della bolla, `attivo` nel canale). Il picker del vettore propone **qualunque ruolo**, e quello del PSP anche i PSP spenti: vedi Q-BE-1. La riconsegna col vettore vuoto: vedi D-BE-2 |
| §24.8, giro 6 | **Censito.** Lo scrive solo `EmittentiFiscaliBillingAccountRepository` (`create_mapping`, `delete_mapping`), dalla scheda «Billing account» dell'emittente (`EmittenteFiscaleBillingAccountTab.vue`). Con D-T4-3 l'aggiunta di un BA urta il vincolo unico (il BA ha già il collegamento) e la rimozione la rifiuta il DB: la scheda va ridisegnata, in attesa di Tid (D-BE-3) |
| Fase 7, R-BE6 | `disattiva_identita` non esiste più (le vesti si cambiano dai verbi, accessi 3c). `PortaleRepository.create_auth_user_portale` scrive ancora `django.auth_user` a mano; l'email già usata la controlla prima il service senza distinguere maiuscole (`script.fn_get_auth_user_id_for_email`), ma l'INSERT è una copia della madre senza i suoi guard. Il passaggio alla madre è stato provato e **non si può**: vedi Q-BE-3 |
| Fase 7, `api_emittenti_fiscali.md` riga 90 | **Già a posto**: la riga nomina `dbops.trgfn_prevent_deactivate_if_children` e cita `trgfn_emittenti_fiscali_guard_attivo` solo come droppato il 2026-08-20 |
| Fase 7, `api_tracciamento.md` | **Già a posto**: `scripts/gen_bk_docs.py` legge prima la sezione Scopo, e l'indice committato ha la descrizione giusta (la data in testa è la forma di tutte e 31 le pagine `core`). La descrizione sbagliata vista al §12.4 era del 2026-11-22, corretta il 2026-11-24 (`b179d1bce`) |

### 26.2 Le decisioni di Tid sul ritorno (2026-11-27)

| # | Decisione |
| --- | --- |
| D-BE-1 | Il picker del vettore e del PSP propone **solo i ruoli con la specializzazione accesa**, letti da una sede del DB (non da una mappa «tipo di ruolo → tabella» scritta nel BE). Il BE la legge dal lookup che c'è (`SoggettoRuoloLookup`, un parametro). Prerequisito: Q-BE-1 |
| D-BE-2 | La bolla di riconsegna col vettore vuoto (D-T8c-14 b): all'emissione, se il vettore manca, una conferma chiede «spedisci col mezzo proprio?». Lavoro BE/FE, niente dal DB. ✅ Fatto il 2026-11-27: l'avviso nel dialog di emissione (`DdtEmissioneDialog`), per ogni bolla senza vettore; Annulla riporta alla bozza |
| D-BE-3 | La scheda «Billing account» dell'emittente **in sola consultazione**. L'unico gesto è «rendi predefinita»: la riga della predefinita si **sposta** sull'emittente (`UPDATE`), perché il DB rifiuta la cancellazione di ogni collegamento (`E_BA_COLLEGAMENTO_NON_SI_TOGLIE`). Ritirati il `POST` con `billing_account_id`, il `DELETE` del collegamento, `can_remove` e il motivo per riga (la `LATERAL` su `fn_check_ba_cambio_emittente`, che resta viva nei guard). Fatto il 2026-11-27, provato sul DB vero (`test_emittente_predefinita_db`). Senza INSERT di ripiego: la predefinita c'è appena esiste un emittente (bootstrap e guard al COMMIT), e se mancasse il BE risponde `E_EMITTENTE_DEFAULT_MISSING` invece di ricrearla (revisione, 2026-11-27). La scheda **resta del SUPER_ADMIN**, che vede tutti gli emittenti (Tid, 2026-11-27): l'operatore vede i clienti delle sue aziende, nel perimetro dell'emittente in uso, da Anagrafiche → Clienti (`ClientiView`), e una seconda lista degli stessi clienti sarebbe un doppione |
| D-BE-4 | Un BA inesistente su contratto, offerta, ordine, DDT o reso risponde `E_BILLING_ACCOUNT_NOT_FOUND` (404, senza campo) dal guard e dai normalizzatori, prima della FK: **si accetta**. Il BA arriva da un picker; le traduzioni della FK nei service restano per la cancellazione concorrente. Niente dal DB |

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 5 oggetti, revisione del 2026-11-27): `emittenti-fiscali` (guida indietro: nominava «Crea default globale», aggiornata), `generazione-cliente`, `gestione-delle-istanze-utility`, `soggetti-e-ruoli-anagrafici`, le note `_emittente-del-billing-account` e `_chiave-unica-cliente`: coerenti. `vendite.trgfn_ddt_guard_vettore_attivo` e `pagamenti.trgfn_enti_incasso_guard_psp` non hanno guida.

### 26.3 Le domande al team DB

* **Q-BE-1 — Una sede per «il ruolo si può scegliere: la sua specializzazione è accesa»** (D-BE-1). La bolla
  nomina il vettore col ruolo (`vendite.ddt.vettore_soggetto_ruolo_id`) e il guard legge `anagrafiche.vettori.attivo`;
  il canale PSP nomina il prestatore col ruolo e il guard legge `anagrafiche.psp.attivo`. Il lookup del BE
  (`SoggettiRepository.search_ruoli_lookup`) filtra oggi solo per tipo di ruolo, e propone ruoli che il DB poi
  rifiuta. Serve, dal DB, una funzione o una vista che risponda per un `soggetto_ruolo_id` (o elenchi, per tipo di
  ruolo) se la sua specializzazione è accesa, per **tutte** le specializzazioni con `attivo` (fornitori, vettori,
  gestori, PSP, risorse umane, e le altre del guard di ruolo dove ha senso), non solo le due di oggi. La forma la
  sceglie il DB; il BE la legge in un punto. Chi cambia per primo: il DB.
* **Q-BE-2 — `vendite.fn_parametri_importo_riga` con l'emittente NULL.** Il gruppo delle attività fatturabili
  (`pipeline_repository.py`, `_GROUP_ATTIVITA_SELECT`) la chiama con l'emittente di
  `fn_resolve_registro_documento`, che è NULL quando il BA della riga non è visibile sotto RLS (lo dice il suo
  COMMENT). Dal giro T8b (`20261126-87`) `fn_parametri_importo_utility(NULL, …)` solleva `E_PARAMETRO_INVALIDO`, e
  la riga la chiama nel `LEFT JOIN LATERAL` senza guardare: l'intera lettura batch del gruppo si ferma, **anche
  quando l'articolo ha regole sue**, che prima bastavano (`COALESCE` sulle regole). Prima il BE riceveva NULL e
  rispondeva `E_CONFIG_MANCANTE` per la sola attività. È voluto? Se no: la riga non chiama i parametri
  dell'emittente quando l'emittente è NULL. §25.9.1 censiva il lettore senza questo caso.
* ⚠️ **Spostata** a [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6.6 (Tid, 2026-11-29), con
  R-BE6: la si risponde lì, col giro dell'iscrizione. **Q-BE-3 — La credenziale dell'invito del portale (R-BE6).** `PortaleRepository.create_auth_user_portale` fa
  un `INSERT INTO django.auth_user` scritto a mano: copia di `anagrafiche.fn_crea_auth_user` senza il TRIM e senza i
  suoi guard (`E_ADMIN_USERNAME_DUPLICATO`, `E_ADMIN_EMAIL_DUPLICATA` senza distinguere maiuscole; oggi una corsa
  fra due inviti arriva come `23505` anonimo). Il BE ha provato a chiamare la madre: il ruolo dell'app **non ha
  `EXECUTE`** («permesso negato per la funzione fn_crea_auth_user»), dopo il ritiro del wrapper BE del
  2026-11-26. Serve il permesso, oppure una madre del portale. Il BE resta com'è finché il DB non risponde. Va con
  S59 (la veste spenta decide se la credenziale resta accesa).
* **Q-BE-4 — Il requisito della natura, gemello di quello del ruolo.** Il ruolo ha
  `anagrafiche.fn_indirizzi_obbligatori_ruolo(tipo_ruolo, natura, giorno)`, che dà gli obbligatori **col ripiego
  ammesso**. Il soggetto no: il ripiego ammesso è scritto dentro `fn_indirizzi_obbligatori_mancanti_soggetto` (il
  `CASE` sul `fallback_tipo_indirizzo_id`), e il test BE di §21.7 ha dovuto ricomporlo dalle due sedi
  (`_obbligatorio_per_natura`, `_ammesso_per_natura`). È la seconda occorrenza: una
  `fn_indirizzi_obbligatori_natura(natura, giorno)` gemella, letta dai mancanti e dal test, la toglierebbe.
* **Q-BE-5 — Le due `reason_key` di `script.fn_check_ba_cambio_emittente` non hanno più lettori** (revisione BE/FE,
  2026-11-27; Tid: ritirarle). `amministrazione.emittenti_fiscali.ba_blocco.con_storia` e `.default_singleton`
  servivano al tooltip del cestino della scheda «Billing account», che legge la check riga per riga: con D-BE-3 la
  scheda è in consultazione e la lettura per riga è ritirata. Il rifiuto (`fn_guard_ba_cambio_emittente` →
  `fn_raise_primo_motivo_se_presente`) porta la frase a catalogo del codice, e nessuno legge le chiavi in
  `context.motivi`. Si chiede di togliere la `reason_key` dai due motivi (e di valutare il ramo della riga
  predefinita, che il COMMENT dice esistere «per chi legge la check riga per riga»). Chi cambia per primo: il DB,
  perché il controllo i18n esige che ogni chiave emessa dal DB si risolva; il team BE/FE toglie le due chiavi dai
  `locales` nel giro successivo. Nell'attesa il testo è corretto (non parla più di «togliere il mapping»).

### 26.4 Le risposte del team DB (2026-11-28: Q-BE-2 e Q-BE-5 decise da Tid come proposte, D-QBE5 **a**; scritte e provate sullo scratch)

**Q-BE-2 — non è voluto: è un difetto di `vendite.fn_parametri_importo_riga`, non di `fn_parametri_importo_utility`.**

* **Che cosa è deciso.** D-T8b-2 (§25.9, 2026-11-27) ha stabilito che `fn_parametri_importo_utility` rifiuta un ruolo
  che non è un emittente, o NULL: «i valori di sistema sono quelli di un'azienda senza personalizzazioni, non la
  risposta per chi azienda non è». La decisione regge, e qui non si tocca.
* **Dov'è il difetto.** Il COMMENT della riga promette «sempre una riga; NULL solo senza regole dell'articolo e senza
  utility», e la regola dell'articolo vince. Ma il corpo chiama i parametri dell'emittente nel `LEFT JOIN LATERAL`
  **sempre**, anche quando non servono. Le due colonne di `vendite.articolo_regole_fatturazione`
  (`arrotondamento_importi_dec`, `metodo_arrotondamento_importi`) sono `NOT NULL`: se la riga dell'articolo c'è,
  l'emittente non serve a niente. Dal `-87` il rifiuto parte comunque, e ferma la lettura anche quando la risposta
  c'era già. §25.9.1 ha censito il lettore senza questo caso: è il censimento saltato.
* **Il secondo caso: niente regola dell'articolo ed emittente NULL.** L'emittente NULL non è «un ruolo che non è un
  emittente», è «non lo so»: `vendite.fn_resolve_registro_documento` dà NULL quando il BA non è visibile sotto RLS
  (il suo COMMENT: «"Non lo so" è una risposta»). Per la riga, «non lo so» deve dare valori NULL, che i lettori già
  traducono in `E_CONFIG_MANCANTE` (il BE per la sola attività, `trgfn_fatture_righe_importo` per la riga di
  fattura). Un ruolo che non è un emittente continua a essere rifiutato: lì l'errore è del chiamante.
* **Lettori DB della riga (censiti sul catalogo).** `vendite.trgfn_fatture_righe_importo`: legge l'emittente da
  `vendite.fatture.emittente_soggetto_ruolo_id`, che è `NOT NULL`, quindi non arriva mai col NULL: il comportamento
  **non cambia**. Il gruppo delle attività fatturabili del BE: torna a ricevere i valori quando c'è la regola
  dell'articolo, e NULL senza regola e senza emittente. Gli altri lettori di `fn_parametri_importo_utility`
  (`fn_ricalcola_totali_fattura`, `fn_lookup_utilities_per_ba`, `fn_utilities_emittente`, `dbops.fn_pgtap_crea_fattura`)
  non passano dalla riga: invariati.
* **Proposta D-QBE2.** Un changeSet in `20_code/vendite` riscrive `fn_parametri_importo_riga` (resta `BEGIN ATOMIC`):
  i parametri dell'emittente si chiamano solo se manca la regola dell'articolo **e** l'emittente non è NULL. COMMENT
  al presente: «NULL senza regole dell'articolo, e senza utility o senza emittente». Un pgTAP con i tre casi
  costruiti: regola dell'articolo + emittente NULL → i valori della regola; niente regola + emittente NULL → NULL;
  niente regola + ruolo che non è un emittente → `E_PARAMETRO_INVALIDO`. Guida
  [emittenti-fiscali](../../guide/emittenti-fiscali.md): **coerente** (descrive solo `fn_parametri_importo_utility`,
  che non cambia). La riga non è citata da nessuna guida (`scripts/guide_coinvolte.py`): è un dettaglio interno della
  fattura, non un concetto del dominio. Richiesta al BE: nessun cambiamento di codice, il test
  `test_group_attivita_parametri_importo_db.py` può prendere i due casi col NULL.

**Q-BE-5 — fattibile, ma non è meccanica: tocca la forma standard delle `fn_check_*`.**

* **Che cosa c'è.** `script.fn_check_ba_cambio_emittente` restituisce motivi nella forma di linee-guida-sql §12.5.1
  (`{codice, reason, reason_key, dettaglio, valori}`). La chiama solo `anagrafiche.fn_guard_ba_cambio_emittente`,
  dal trigger `trgfn_efba_guard_storia_emittente`, e solo con `UPDATE` e `NEW.billing_account_id IS NOT NULL`.
  `script.fn_raise_primo_motivo_se_presente` copia `reason` e `reason_key` del primo motivo nel contesto dell'errore.
* **Il ramo della riga predefinita (`billing_account_id` NULL) è morto.** Il guard non lo chiama mai con il NULL, e il
  rifiuto del singleton lo dà `trgfn_emittenti_fiscali_default_guard`. Serviva solo alla lettura per riga, ritirata
  con D-BE-3: si toglie, insieme alla sua `reason_key`.
* **La `reason_key` di `con_storia`.** Toglierla fa uscire questa check dalla forma di §12.5.1, che vale per tutte le
  `fn_check_*`. Proposta **D-QBE5**: (a) la si toglie, e il COMMENT dice che la check non ha una lettura per riga
  (oggi è l'unico caso); (b) si lascia, e il BE tiene le due voci dei `locales`, che non costano niente ma non le
  legge nessuno. Proposta **a**: una chiave che non ha lettori è un indirizzo che non porta da nessuna parte, e la
  regola del §12.3 esiste perché le chiavi emesse siano lette.

#### 26.4.1 Che cosa è scritto (2026-11-28: applicato da Tid, pgTAP verdi, doc auto-generata rigenerata, committato)

| File | Che cosa |
| --- | --- |
| `20_code/vendite/20261128-05` | `vendite.fn_parametri_importo_riga`: i parametri dell'emittente stanno nel secondo argomento di un `COALESCE`, dentro un `CASE` sull'emittente noto; COMMENT al presente (D-QBE2) |
| `20_code/script/20261128-06` | `script.fn_check_ba_cambio_emittente`: senza billing account `[]` esplicito, il motivo della storia senza `reason_key`; COMMENT al presente (D-QBE5 a) |
| `db/pgtap/vendite/test-parametri-importo-utility-v1.sql` | plan 20 → 24: i quattro casi della riga (21-24) |
| `db/pgtap/anagrafiche/test-ba-cambio-emittente-storia-v1.sql` | plan 14 → 15: il 14 riscritto (senza billing account nessun motivo), il 15 nuovo (nessuna `reason_key`) |
| pagine `manual/` | `vendite/fn_parametri_importo_riga`, `anagrafiche/fn_parametri_importo_utility`, `anagrafiche/fn_guard_ba_cambio_emittente`, `script/fn_check_ba_cambio_emittente` |

* **⚠️ Due vicoli ciechi per `-05`, provati sullo scratch.** Il filtro nel `WHERE` di una subquery `LEFT JOIN
  LATERAL`, sia con `r.articolo_id IS NULL` sia con un `NOT EXISTS` sugli argomenti, non impedisce la chiamata: la
  funzione è una `BEGIN ATOMIC` di una sola SELECT, il planner la incorpora nella query di chi la chiama, gli
  argomenti diventano colonne del chiamante, e la funzione dell'emittente parte lo stesso (test 24 rosso tutte e
  due le volte). `COALESCE` e `CASE` valutano un argomento solo quando serve: è una garanzia dell'esecutore. Senza la
  regola la funzione dell'emittente si chiama due volte, una per valore.
* **Le prove** (`scripts/prova_changeset.py`, sullo scratch): `test-parametri-importo-utility-v1` senza 20 ok
  (interrotto al 21) → con 24/24; `test-articolo-regole-fatturazione` 6/6 → 6/6; `test-ba-cambio-emittente-storia-v1`
  senza 13 ok e 2 rossi (14 e 15, attesi) → con 15/15; `test-ba-storia-qualunque-documento-v1` 7/7 → 7/7;
  `dbops/test-vw-codici-errore-motivo-nominato` 10/10 → 10/10. Guardrail di forma, COMMENT al presente,
  `runOnChange`, trigger dell'automazione e testo di catalogo dei pgTAP: verdi.
* **Baseline B-7.** `dbops.vw_codici_errore_forme_condizione` conta oggi `E_EMITTENTE_DEFAULT_SINGLETON` in due
  funzioni (famiglie `IGNOTO`, `PARAMETRO`); con `-06` la check non lo nomina più e la riga cambia. È una riga del
  giro, da confrontare dopo l'apply.
  ✅ **Allineata il 2026-11-29**: il confronto di Tid su dbdev l'ha dato «rientrato» (era `PARAMETRO`), e la
  riga si è tolta a mano, la sola; sullo scratch zero rientrati (§27.6 H2).
* **Guide verificate** (`scripts/guide_coinvolte.py` sui due changeSet): [emittenti-fiscali](../../guide/emittenti-fiscali.md)
  **coerente** (descrive `fn_parametri_importo_utility`, che non cambia, e il rifiuto del cambio d'azienda, che
  resta). Nota [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md)
  **coerente** (nomina la check come la regola del cambio d'azienda). Le altre guide restituite nominano le tabelle
  (`billing_account`, `fatture`, `emittenti_fiscali`) per altro: **coerenti**. Indietro erano le quattro pagine
  `manual/`, allineate in questo giro.
* **Garanzie ritirate.** «La riga predefinita riceve un motivo dalla check»: nessun lettore DB (il trigger non la
  passa); lato BE il lettore per riga è ritirato (D-BE-3). «Il contesto dell'errore porta una `reason_key`»: dopo
  `-06` è NULL per `E_BA_EMITTENTE_CON_STORIA`; il BE ha detto che nessuno la legge (Q-BE-5).

#### 26.4.2 La richiesta al team BE/FE (aperta il 2026-11-28)

1. **Q-BE-2:** nessun cambiamento di codice. Il gruppo delle attività fatturabili riceve i valori della regola
   dell'articolo anche con l'emittente NULL, e NULL (quindi `E_CONFIG_MANCANTE` per la sola attività) senza regola.
   Se serve, `test_group_attivita_parametri_importo_db.py` prende i due casi con l'emittente NULL.
2. **Q-BE-5:** togliere dai `locales` `amministrazione.emittenti_fiscali.ba_blocco.con_storia` e
   `.default_singleton`, e censire i lettori del contesto di `E_BA_EMITTENTE_CON_STORIA` che contano su
   `reason_key` (attesi: nessuno).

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
  [brief-db-storico-scrivibile-dall-app](brief-db-storico-scrivibile-dall-app.md) §5.1.1 (2026-11-30).
* Resta da sapere se `scripts/ci-local.sh --fresh --ci-apply` (la forma della CI) è stato lanciato: se no, lo dice la
  CI della PR.

