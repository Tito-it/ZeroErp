# Brief DB — Revisione dello schema `pagamenti`: archivio dei giri chiusi

> **Ultima revisione: 2026-12-18** (il documento vivo è archiviato anche lui, qui accanto; il collaudo a video resta nel
> [copione](../../work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md)). Archivio del brief di revisione dello
> schema `pagamenti`, aperto il 2026-12-12. Il [documento vivo](brief-db-revisione-pagamenti.md) tiene il senso del cantiere e
> il resto dei giri: le ricadute BE/FE del giro 4a, i giri 4b e 5, i metadati, i presidi, la chiusura.
>
> Qui, con la **numerazione originale** (§0-§17), perché le testate dei changeSet, i pgTAP e gli altri documenti citano i
> paragrafi: il censimento (§1-§7), le decisioni Q1 … Q20 (§8, §10.3), il giro 0 (§9), il censimento BE/FE (§10), la
> rilettura (§12), i giri 1 (§13), 2a e 2b (§14), 3 (§15), la rilettura del giro 4 (§16) e il giro 4a (§17). Il documento
> vivo numera **dal §18**: un rimando «§n» fino a 17 è qui, da 18 in su è là.
>
> Spostato il 2026-12-16 (Tid), senza riscrivere il contenuto: i numeri dentro sono fatti datati. Aggiunti solo i ⚠️ che
> dicono dove continua ciò che è ancora aperto, e il §17.8 con la chiusura del giro 4a. I link relativi sono ricalcolati
> sulla cartella nuova.

## La testata com'era al 2026-12-16, prima dell'apply del giro 4a

⚠️ Non dice chi riparte oggi: il cantiere è archiviato il 2026-12-18, e il collaudo che resta lo dice il [copione](../../work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md).

**Riparte: Tid**, col giro 4a (i saldi): il 2026-12-15 ha dato il via, ed è costruito e provato sullo scratch
(`20261214-91 … -97` e una riga CSV, §17); `/verifica-db` è eseguita il 2026-12-16 (§17.7). Aspetta l'apply, i pgTAP come
app e la doc rigenerata (§17.5). Dopo l'apply il team BE/FE ha **R-G4a-1 … R-G4a-4** (§17.4), e la sessione DB riparte col giro 4b (gli atti, §16.4).

Prima: il team BE/FE ha fatto **R-G3-1 … R-G3-10** il 2026-12-15 (§15.10): le righe si
scrivono dai cinque verbi, e le scritture dirette sono finite. Il giro 3, le righe sui verbi (`20261214-70 … -90`), è **chiuso
il 2026-12-15**: deciso Q28 (a), costruito, `/verifica-db` eseguita con **D-G3-1 (a)** e **D-G3-2 (a)** costruite (§15.9),
applicato su dbdev e scratch, pgTAP verdi come app, doc rigenerata (Tid, §15.8). Del giro 4 la rilettura critica è
fatta (§16), D-G4-1 (a) e D-G4-2 (a) sono decise. Il team BE/FE ha
fatto **R-V-2** il 2026-12-15 (§14.19-bis). **R-DB-3** e la sede unica della
regola della capienza (`20261214-56 … -62`, §14.20 … §14.23) sono chiusi il 2026-12-15: applicati su dbdev e scratch,
pgTAP verdi come app, doc rigenerata. Il team
BE/FE ha fatto **R-V-1** (il contatore «Abbinate») e **R-G2b-6** (l'elenco degli incassi da risolvere) il 2026-12-15,
committati in `f0189516b` (§14.19): le due chiavi i18n che tenevano rosso `check_i18n_keys.py` ci sono. I contatori delle distinte sul filo si chiamano ora `righe_abbinate` e
`totale_abbinate`.

Prima, il giro 2b è **chiuso**:
costruito e provato sullo scratch, applicato su dbdev (`20261214-01 … -26`, con D-G2b-1 (a), §14.13), pgTAP come
app come previsto, compreso il caso 14a di `test-fondi-fattura`, `/verifica-db` eseguita, doc rigenerata (Tid,
2026-12-14, §14.11 … §14.13). Q27 (§14.9.10) è chiusa da Q28 (a). Il giro 2a (la
testata della distinta sui verbi) è chiuso: applicato, pgTAP verdi come app, `/verifica-db` eseguita con D-G2a-1 (a)
costruita, doc rigenerata (Tid, 2026-12-14, §14.7, §14.8).

**In parallelo, il team BE/FE** con le ricadute del giro 1, R-G1-1 … R-G1-5 (§13.4), e, applicato il 2a, con
R-G2a-1 … R-G2a-7 (§14.6): la creazione dell'atto dal
verbo `fn_crea_sistemazione` (fino ad allora la maschera riceve 42501), il livello `TUTTO` sugli endpoint delle
sistemazioni, il permesso `registra_distinta` in `test_rate_lista_db.py`.

**Dove siamo.** Giro 0 (la documentazione) e giro 1 (la porta: tre verbi, otto tabelle in sola lettura,
`vendite_contabili` senza cancellazione, due fixture pgTAP) chiusi: il giro 1 è applicato, verde come app, passato da
`/verifica-db`, con la doc auto-generata rigenerata (Tid, 2026-12-14, §13). Decise: Q1 … Q18 (§8.1 … §8.3), Q20 (a)
(§10.3), l'ordine dei giri del §12.3 ritoccato dal §10.3; ciò che il DB decide il BE lo ritira (Tid, 2026-12-13).

Le segnalazioni di codice sono 59 (§6): 58 del censimento, una ritirata nel giro 0
(S-G12), più S-B16 della rilettura (§12); le più gravi sono riverificate sul catalogo dalla sessione che coordina.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Il censimento: forma, contenuto per area, pagine mancanti, guide, segnalazioni di codice, metadati (2026-12-12) | §2-§7 | — |
| 2 | ✅ Tid | Il via al giro 0 e Q19 (a), la guida riscritta (2026-12-12) | §8 | 1 |
| 3 | ✅ sessione DB | Giro 0: la documentazione (pagine, pagine nuove, pagine fuori schema, guide), senza changeSet (2026-12-12) | §9 | 2 |
| 3-bis | ✅ Tid | Le decisioni Q1 … Q18, la sede della policy di Q17 (qui), l'ordine dei giri (§12.3) (2026-12-13) | §8, §12.3 | 1 |
| 4 | ✅ Tid | Rigenerazione della doc auto-generata dopo il giro 0 (2026-12-13) | — | 3 |
| 4-bis | ✅ sessione DB | Rilettura critica del brief: fatti indietro corretti, Q1 e i giri riletti (2026-12-12) | §12 | 3 |
| 5-pre | ✅ sessione DB | Rilettura critica della risposta BE/FE sul catalogo; giro 1 ristretto (Tid: «il percorso migliore»); il BE ritira la logica che passa al DB (2026-12-13) | §10.3 | 6 |
| 5-bis | ✅ Tid | Q20 (a): sotto una `CHIUSA` nessuna riga si tocca, ogni ripensamento è una distinta nuova (2026-12-13) | §10.3 | 5-pre |
| 5 | ✅ sessione DB | Disegno e costruzione del giro 1 (la porta), con le segnalazioni 1 e 2 del §10.2 e il §10.3: provato sullo scratch (2026-12-14) | §13 | 4, 3-bis, 6 |
| 5-ter | ✅ Tid | Giro 1 applicato, pgTAP verdi come app, `/verifica-db` eseguita, doc rigenerata (2026-12-14) | §13.5 | 5 |
| 5-quater | ✅ team BE/FE | R-G1-1 … R-G1-5: la creazione dell'atto dal verbo, il livello `TUTTO` sugli endpoint, il permesso nel test Django (2026-12-14) | §13.4, §14.14 | 5-ter |
| 6 | ✅ team BE/FE | R-1, il censimento delle scritture dirette sulle tabelle di `pagamenti`, e R-3, i lettori di fattura e cliente del movimento, in un passaggio solo (2026-12-13) | §10.2 | — |
| 6-bis | ✅ team BE/FE | La verifica delle otto frasi applicative della guida riscritta (richiesta R-2): sette vere, la 8 corretta nella guida (2026-12-13) | §10.2 | 3 |
| 7-pre | ✅ sessione DB | Disegno del giro 2, la proposta di dividerlo in 2a e 2b, Q21 … Q24 (2026-12-14) | §14 | 5-ter |
| 7-bis | ✅ Tid | Q21 … Q24, tutte (a) come raccomandato (2026-12-14) | §14.4 | 7-pre |
| 7-a | ✅ sessione DB | Giro 2a costruito e provato sullo scratch: tre verbi, quattro guard, sette lucchetti, sync e correzione con la porta, testata e legami in sola lettura, una fixture, 32 casi pgTAP nuovi (28, più quattro da `/verifica-db`) (2026-12-14) | §14.5 … §14.8 | 7-bis |
| 7-b | ✅ Tid | Giro 2a applicato, pgTAP verdi come app, `/verifica-db` eseguita con D-G2a-1 (a), doc rigenerata (2026-12-14) | §14.7, §14.8 | 7-a |
| 7-c | ✅ team BE/FE | R-G2a-1 … R-G2a-7: la distinta dai tre verbi, il livello `TUTTO`, i test Django sulle fixture (2026-12-14) | §14.6, §14.14 | 7-b |
| 7-d | ✅ sessione DB | Disegno di dettaglio del giro 2b, letto sul catalogo; Q25, Q26 (2026-12-14) | §14.9 | 7-b |
| 7-e | ✅ Tid | Q25 (a) e Q26 (a), il via alla costruzione, il range `20261214-01 … -26` (2026-12-14) | §14.9.8 | 7-d |
| 7-f | ✅ sessione DB | Giro 2b costruito e provato sullo scratch: registrazione dichiarata che chiude sempre, movimento da attribuire e immutabile, ripensamento, scartata chiusa, elenco; tardiva e correzione ritirate; 44 casi pgTAP nuovi (40, uno da `/verifica-db`, tre da D-G2b-1); `/verifica-db` eseguita; D-G2b-1 (a) costruita (2026-12-14) | §14.9.9 … §14.13 | 7-e |
| 7-g | ✅ Tid | Giro 2b applicato, pgTAP come app come previsto (caso 14a di `test-fondi-fattura` compreso), `/verifica-db` eseguita, doc rigenerata (2026-12-14) | §14.11, §14.13 | 7-f |
| 7-h | ✅ team BE/FE | R-G2b-1 … R-G2b-12: la dichiarazione in due coppie, tardiva e correzione ritirate, ripensamento, scartata chiusa, la superficie delle azioni per riga (2026-12-14); R-G2b-6 (l'elenco) alla 7-l | §14.10, §14.14 | 7-g |
| 7-i | ✅ sessione DB | R-DB-1: la lista `pagamenti.incassi_da_risolvere` su `pagamenti.vw_incassi_da_risolvere`, provata sullo scratch (2026-12-14); l'apply con 7-m-bis | §14.17 | 7-h |
| 7-l | ✅ team BE/FE | R-G2b-6: l'endpoint, la pagina e la voce di menu dell'elenco degli incassi da risolvere (2026-12-15) | §14.14, §14.17, §14.19 | 7-m-bis |
| 7-m | ✅ sessione DB | R-DB-2 (la colonna «Abbinate») e R-DB-4 (la descrizione di `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO`): costruiti e provati sullo scratch (2026-12-14) | §14.16 | — |
| 7-m-bis | ✅ Tid | L'apply di `20261214-49` e dei CSV di R-DB-2, R-DB-4 e R-DB-1, con la correzione della CI da zero (§14.18); `/verifica-db` eseguita (per R-DB-1 l'esito è al §14.17), pgTAP verdi, doc rigenerata (2026-12-14) | §14.16 … §14.18 | 7-m, 7-i |
| 7-m-ter | ✅ sessione DB | R-DB-3: la lettura che nomina le destinazioni senza spazio, e gli storni prima delle destinazioni; costruito e provato sullo scratch (2026-12-15) | §14.20, §14.21 | — |
| 7-m-quater | ✅ Tid | `/verifica-db` (§14.22), l'apply di `20261214-56 … -62`, i pgTAP verdi come app, la doc rigenerata (2026-12-15) | §14.21 … §14.23 | 7-m-ter |
| 7-n | ✅ team BE/FE | R-V-1: il rename del contatore e la chiave i18n (2026-12-15) | §14.15, §14.16, §14.19 | 7-m-bis |
| 7-n-bis | ✅ team BE/FE | R-V-2: la forzatura sulla sola destinazione rifiutata, con l'endpoint sulla lettura (2026-12-15) | §14.15, §14.19-bis, §14.21 | 7-m-quater |
| 7-o | ✅ sessione DB | Disegno del giro 3, le righe sui verbi; Q28 (2026-12-15) | §15 | 7-g |
| 7-p | ✅ Tid | Q28 (a) e il via alla costruzione (2026-12-15) | §15.5 | 7-o |
| 7-q | ✅ sessione DB | Giro 3: costruito e provato sullo scratch (2026-12-15) | §15.7, §15.8 | 7-p |
| 7-q-bis | ✅ sessione DB | `/verifica-db` del giro 3: corretto il codice di tre verbi, tre casi pgTAP nuovi e due rafforzati (2026-12-15) | §15.9 | 7-q |
| 7-q-ter | ✅ Tid, sessione DB | D-G3-1 (a) e D-G3-2 (a) decise, costruite e provate sullo scratch: la check di «correggi» (2026-12-15) | §15.9 | 7-q-bis |
| 7-r | ✅ Tid | L'apply di `20261214-70 … -90` coi CSV, i pgTAP verdi come app, la doc rigenerata (2026-12-15) | §15.8, §15.9 | 7-q-ter |
| 7-s | ✅ team BE/FE | Le righe sui verbi, R-G3-1 … R-G3-10 (2026-12-15) | §15.6, §15.10 | 7-r |
| 7-t | ✅ sessione DB | Rilettura critica del giro 4 sul codice di oggi: tre correzioni proposte al §6.4 non bastano (2026-12-15) | §16 | 7-r |
| 7-u | ✅ Tid | Il via al giro 4, con la divisione in 4a e 4b (D-G4-1 (a) e D-G4-2 (a) decise) (2026-12-15) | §16.3, §16.4 | 7-t |
| 7-v | ✅ sessione DB | Giro 4a, i saldi: costruito e provato sullo scratch, 27 casi pgTAP nuovi (2026-12-15) | §17 | 7-u |
| 7-v-ter | ✅ sessione DB | `/verifica-db` del giro 4a: nessun difetto nelle formule, corretti due `COMMENT` e quattro pagine (2026-12-16) | §17.7 | 7-v |
| 7-v-bis | **Tid** ⏭️ | L'apply di `20261214-91 … -97` col CSV, i pgTAP come app, la doc rigenerata | §17.5 | 7-v-ter |
| 7-w | team BE/FE | R-G4a-1 … R-G4a-4: la posizione netta, i documenti a totale zero, la colonna nuova, i commenti | §17.4 | 7-v-bis |
| 7 | sessione DB | Giri 4b e 5 di codice, uno per tema: il prossimo è il 4b, gli atti | §9, §12.3, §16.4, §17.6 | 7-v-bis |
| 8 | sessione DB | Il giro dei metadati (COMMENT) | §7, §9 | 7 |
| 9 | team BE/FE | Le ricadute dei giri di codice | §10 | 7 |

**Decisioni aperte di Tid:** nessuna. Decise: il via al giro 4, in 4a e 4b, il 2026-12-15 (§16.4), D-G4-2 (a), il credito riportato può superare il totale della destinazione e la numerazione confronta la natura con `totale_doc`, il 2026-12-15 (§16.3), D-G4-1 (a), si riporta solo su una fattura ancora modificabile, il 2026-12-15 (§16.3), D-G3-1 (a), «Correggi» ha la sua check e le sue colonne, e D-G3-2 (a), i fatti di una riga arrivata da un file non si correggono, il 2026-12-15 (§15.9), Q28 (a), le righe di una distinta generata non si lavorano a mano, che chiude anche Q27, il 2026-12-15 (§15.5), D-R3-3 (a), una sede sola per la regola della capienza, il 2026-12-15 (§14.23), D-R3-1 (a) e D-R3-2 (a), la forma di R-DB-3, il 2026-12-15 (§14.20), D-V-1 (c) «Abbinate» e D-V-2 (b) la sola destinazione rifiutata, il 2026-12-14 (§14.15, R-DB-2, R-DB-3), il caso 14a di `test-fondi-fattura` (confermato coi pgTAP come app, 2026-12-14), D-G2b-1 (a) il 2026-12-14 (§14.12, costruita al §14.13), Q25, Q26 il 2026-12-14 (§14.9.8), Q21 … Q24 (§14.4), D-G2a-1 (§14.8).
**Da committare:** il giro 4a (§17), con le correzioni di `/verifica-db` (§17.7) (`dev/db-tid`). Il lavoro BE/FE su R-G3-1 … R-G3-10 (§15.10) e la sua `/verifica` (§15.11) sono nel commit «Revisione pagamenti, giro 3 BE/FE: le righe contabili passano dai verbi» del 2026-12-15 (`dev/backend-tid`). La rilettura del giro 4 (§16) è in `0a238dfff` (`dev/db-tid`). Il giro 3 (§15) è nel commit «Revisione pagamenti, giro 3: le righe contabili si scrivono dai verbi» del 2026-12-15 (`dev/db-tid`). R-V-2 (§14.19-bis) è nel commit «Revisione pagamenti, R-V-2: si forza la sola destinazione senza spazio» del 2026-12-15 (`dev/backend-tid`). R-DB-3, D-R3-3 e la correzione di `test-porta-reset-lotto-e-fondo-v1` (§14.20 … §14.24) sono nel commit «Revisione pagamenti, R-DB-3: la capienza del ripensamento e la sua regola in una sede sola» del 2026-12-15 (`dev/db-tid`). R-V-1 e R-G2b-6 sono in `f0189516b` (2026-12-15). R-DB-1, R-DB-2, R-DB-4 e la correzione della CI da zero (§14.16 … §14.18) sono nel commit «Revisione pagamenti: R-DB-1, R-DB-2, R-DB-4 e la CI da zero» del 2026-12-14 (`dev/db-tid`). Il giro 2b è nel commit `4295838f0`, il lavoro BE/FE dei giri 1, 2a e 2b in `e45938e6d` (merge #464). Il disegno del giro 2 e il giro 2a sono nel commit «Revisione pagamenti, giro 2a» del
2026-12-14 (`dev/db-tid`). Il giro 1 col §10.3 e il §13 è nel commit «Revisione pagamenti, giro 1» del
2026-12-14 (`dev/db-tid`). Il giro 0 è nel commit `654ebda46`, la rilettura e le decisioni in `d39b954bf`, la
risposta del team BE/FE in `3e6e50486`.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-12. **A chi:** Tid e team DB.
> **Origine:** richiesta di Tid, 2026-12-12: una revisione dello schema `pagamenti` sullo stile di
> [brief-db-revisione-magazzino](brief-db-revisione-magazzino.md). Prima si verifica la documentazione esistente,
> poi se è tutto documentato correttamente, poi se lo sviluppo coincide davvero.
> **Brief vicini verificati:**
> [brief-incassi-riconciliazione-rate-promemoria](../../work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md), il brief del
> cantiere «contabili di pagamento», sede delle decisioni D1 … D20 (§2-bis) e delle domande aperte D4, D6, D8 (§4-bis).
> È lavoro di sviluppo, non una revisione: questo brief cita le sue decisioni dove una segnalazione le tocca, dice se
> le completa, le contraddice o le revoca, e non riapre D4 (abbinamento automatico) né D6 (import del flusso).
> [collaudo-in-app-incassi-distinte-e-sistemazioni](../../work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md) e
> [piano-be-fe-distinta-ricerca-rate](../../work-in-progress/piano-be-fe-distinta-ricerca-rate.md): il collaudo a video e il piano BE/FE
> del picker delle rate. Nessun punto in comune, restano lì.
> [registro-residui-aperti](../../work-in-progress/registro-residui-aperti.md): tre voci toccano il perimetro e **non si riaprono qui**.
> La scala di `vendite_contabili_righe.importo` (P-8, decisa da Tid il 2026-09-18, strada A) entra nel giro 3
> (S-C8). Le altre due si citano soltanto: su quale documento si può registrare un incasso (Q-4, decisa il
> 2026-09-18: si aspetta SDI) e la distinta del fondo fattura fuori lotto.
> [brief-db-immutabilita-parla-per-prima](brief-db-immutabilita-parla-per-prima.md) (archiviato)
> ha diviso `trgfn_sistemazioni_guard_transizione` e scritto `trgfn_sistemazioni_guard_atto_terminale`, e ha il
> presidio dell'ordine dei lucchetti: i lucchetti di colonna nuovi (S-B4, S-A5) si dichiarano a quel presidio.
> Nessun altro brief aperto è una revisione della documentazione di `pagamenti`.
> **Guide verificate:** §5.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dalla doc auto-generata (`docs/it/dbzero/pagamenti/…`,
rigenerata il 2026-12-08), non dagli YAML. Dopo quella data il solo changeSet sul dominio è `20261209-08` (le
policy): policy e GRANT si leggono dal catalogo.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Il dettaglio sta nella sezione indicata.

* **Fase 1 — Il censimento in sola lettura** (§2-§7)
  * [x] La forma delle 41 pagine e delle 9 fuori schema contro `standard-guide.md` (2026-12-12)
  * [x] Il contenuto, quattro aree lette per intero contro scheda e catalogo (2026-12-12)
  * [x] Le guide, con l'esito (2026-12-12)
  * [x] Le segnalazioni di codice, le più gravi riverificate sul catalogo (2026-12-12)
  * [x] I metadati (2026-12-12)
* **Fase 2 — Le decisioni** (§8)
  * [x] Il via al giro 0 prima delle altre decisioni, e Q19 (a) (Tid, 2026-12-12)
  * [x] Q1, la porta: (a) (Tid, 2026-12-13)
  * [x] Q3 … Q7, Q9 … Q18 come raccomandato, Q14 dalla rata più vecchia (Tid, 2026-12-13, §8.1)
  * [x] Q2: solo il SUPER_ADMIN (Tid, 2026-12-13, §8.2)
  * [x] Q8: la strada (d) di Tid, con (d1); le scartate fuori ma segnalate (Tid, 2026-12-13, §8.3)
  * [x] La policy di Q17 si scrive in questo brief, al giro 4 (Tid, 2026-12-13)
  * [x] L'ordine dei giri: quello del §12.3 (Tid, 2026-12-13)
  * [x] Rilettura critica del brief (2026-12-12, §12)
  * [x] Rilettura della risposta BE/FE, giro 1 ristretto, il BE ritira ciò che passa al DB (Tid, 2026-12-13, §10.3)
  * [x] Q20 (a): sotto una `CHIUSA` nessuna riga si tocca, si rimedia con una distinta nuova (Tid, 2026-12-13, §10.3)
* **Fase 3 — Il giro 0, la documentazione** (§9)
  * [x] Area A: 8 pagine (2026-12-12). Due correzioni al censimento: `richiede_abbinamento` ha un solo lettore (§3.1, M9), S-G12 è ritirata (§6.5)
  * [x] Area B: 8 pagine, 4 pagine nuove, 4 pagine fuori schema (2026-12-12). Non toccate, perché reggono: `guard_transizione`, `guard_ente_centro`, `guard_validazione`, `lotti_guard_sistemazione`. Le 4 pagine nuove entrano nelle schede alla rigenerazione. In `fn_check_contabile_validabile` restano nel corpo espressioni di cantiere («collaudo»): vanno al giro dei metadati
  * [x] Area C: 7 pagine, 3 pagine fuori schema (2026-12-12). La frase sulla `POSTATA` di `fn_check_riga_contabile_eliminabile_su_distinta` sta nel COMMENT, non nella pagina: resta a M8
  * [x] Area D: 12 pagine (le 11 del §3.4 più `trgfn_sistemazioni_guard_transizione`, che regge e ora dichiara il ramo `UPDATE` irraggiungibile), 2 pagine fuori schema (2026-12-12). `vendite/manual/fatture_scadenze` riportata anche alla cornice (data in testa allo Scopo, SQL nel corpo, date nei titoli, firma mancante), perché una pagina datata oggi passa la verifica
  * [x] La guida `gestione-dei-pagamenti` riscritta (Q19 (a)), da 1.493 a 785 righe sull'indice del §9.1 (2026-12-12, §9.3)
  * [x] Le tre guide vicine ritoccate (`termini-di-pagamento`, `fatturazione`, `numerazione-documenti-e-codici`), `gestione-conti-bancari` §«I mandati SEPA» (2026-12-12, §9.2)
  * [x] Controllo di forma e `guide_coinvolte.py` sul giro (2026-12-12): i sei controlli passano sulle 48 pagine `manual/` toccate, tutti i link `/dbzero/` e `/guide/` esistono, i 45 oggetti dello schema sono citati da una guida; orfano solo `script.fn_scope_ef_whitelist_via_contabile`, che non chiama nessuno
  * [x] Rigenerazione della doc (Tid, 2026-12-13)
* **Fase 4 — I giri di codice** (§6, §9): uno per tema, nell'ordine deciso
  * [x] Giro 1, la porta: tre verbi, otto tabelle in sola lettura, `vendite_contabili` senza cancellazione, S-B13
    ritirata, due fixture pgTAP, 19 pgTAP adeguati, guide e pagine (sessione DB, 2026-12-14, §13)
  * [x] Giro 1 applicato, pgTAP verdi come app, `/verifica-db` eseguita, doc rigenerata (Tid, 2026-12-14, §13.5)
  * [x] Le ricadute BE/FE del giro 1, R-G1-1 … R-G1-5 (team BE/FE, 2026-12-14, §13.4, §14.14)
  * [x] Disegno del giro 2, con la proposta di dividerlo in 2a e 2b e le domande Q21 … Q24 (sessione DB, 2026-12-14, §14)
  * [x] Q21 … Q24, tutte (a) (Tid, 2026-12-14, §14.4)
  * [x] Giro 2a, la testata sui verbi: costruito e provato sullo scratch (sessione DB, 2026-12-14, §14.5 … §14.7)
  * [x] Giro 2a applicato, pgTAP verdi come app, `/verifica-db` eseguita, doc rigenerata (Tid, 2026-12-14, §14.7)
  * [x] Le ricadute BE/FE del giro 2a, R-G2a-1 … R-G2a-7 (team BE/FE, 2026-12-14, §14.6, §14.14)
  * [x] Giro 2b, il disegno di dettaglio sul catalogo, con Q25 e Q26 (sessione DB, 2026-12-14, §14.9)
  * [x] Q25 (a), Q26 (a), il range `20261214-01 … -26` (Tid, 2026-12-14, §14.9.8)
  * [x] Giro 2b, la costruzione: registrazione, movimento, ripensamento, scartata chiusa, elenco; provato sullo
    scratch, guide e pagine riallineate (sessione DB, 2026-12-14, §14.9.9 … §14.11)
  * [x] `/verifica-db` del giro 2b (sessione DB, 2026-12-14, §14.12)
  * [x] D-G2b-1 (a): le due check delle azioni per riga, la superficie, l'elenco sulle check (Tid decide, sessione DB
    costruisce e prova, 2026-12-14, §14.13)
  * [x] Giro 2b applicato su dbdev, `20261214-01 … -26` (Tid, 2026-12-14, §14.13)
  * [x] pgTAP come app come previsto, caso 14a di `test-fondi-fattura` confermato, `/verifica-db` eseguita, doc
    rigenerata (Tid, 2026-12-14, §14.11)
  * [x] Le ricadute BE/FE del giro 2b, R-G2b-1 … R-G2b-12 (team BE/FE, 2026-12-15, §14.10, §14.14, §14.19)
  * [x] Giro 3, il disegno delle righe sui verbi, con Q28 (sessione DB, 2026-12-15, §15)
  * [x] Q28 (a) e il via al giro 3 (Tid, 2026-12-15, §15.5)
  * [x] Giro 3, la costruzione: 21 changeSet, CSV, pgTAP, guide e pagine, provati sullo scratch (sessione DB,
    2026-12-15, §15.7, §15.8)
  * [x] Giro 3: `/verifica-db`, apply, pgTAP verdi come app, doc rigenerata (Tid, 2026-12-15, §15.8, §15.9)
  * [x] Le ricadute BE/FE del giro 3, R-G3-1 … R-G3-10 (team BE/FE, 2026-12-15, §15.10)
  * [x] Giro 4, la rilettura critica sul codice di oggi (sessione DB, 2026-12-15, §16)
  * [x] D-G4-1 (a) (Tid, 2026-12-15, §16.3)
  * [x] D-G4-2 (a) (Tid, 2026-12-15, §16.3)
  * [x] Il via al giro 4, con la divisione in 4a e 4b (Tid, 2026-12-15, §16.4)
  * [x] Giro 4a, i saldi e l'eccedenza: costruito e provato sullo scratch (2026-12-15, §17)
  * [x] Giro 4a: `/verifica-db` (2026-12-16, §17.7)
  * [x] Giro 4a: apply, pgTAP verdi, doc rigenerata (Tid, 2026-12-16, §17.8)
  * Le voci ancora aperte, fasi 5-7 comprese, continuano nel piano del documento vivo
* **Fase 5 — Il giro dei metadati** (§7)
* **Fase 6 — Le ricadute BE/FE** (§10)
* **Fase 7 — Chiusura**: suite pgTAP intera, residui nel registro, archiviazione

## 1. Il perimetro

Lo schema `pagamenti` ha 12 tabelle, 3 viste e 30 funzioni (catalogo di dbdev, 2026-12-12; coincide con la doc
auto-generata). La documentazione scritta a mano che lo descrive è:

* **41 pagine** in `docs/it/dbzero/pagamenti/manual/` (5.603 righe);
* **nessuna nota di dominio** (`_*.md`);
* **una guida**, [gestione-dei-pagamenti](/guide/gestione-dei-pagamenti) (1.493 righe al censimento, 785 dopo
  la riscrittura del giro 0). Lo toccano di lato
  `termini-di-pagamento`, `gestione-conti-bancari`, `uso-di-obsoleto`, `fatturazione`,
  `numerazione-documenti-e-codici`, `architettura-permessi-e-autorizzazioni`.

Rientrano anche gli oggetti di altri schemi che fanno parte del dominio: `script.fn_check_contabile_validabile`,
`script.fn_check_riga_contabile_eliminabile`, `script.fn_check_riga_contabile_eliminabile_su_distinta`,
`script.fn_check_scadenza_di_fattura`, `script.fn_get_contabile_stato_origine`,
`script.fn_get_sistemazione_di_contabile`, `script.fn_scope_ef_whitelist_via_contabile`,
`vendite.fn_sync_contabili_fondo_fattura` e, per la parte che i pagamenti leggono (lo stato della rata),
`vendite.fatture_scadenze`. Due nomi trovati cercando **non** sono del dominio:
`script.fn_check_legame_distinta_chiudibile` (la distinta dei kit) e `script.fn_stato_scadenza_id` (la scadenza dei
preventivi).

Il censimento è diviso in quattro aree, più le guide:

| Area | Contenuto | Pagine |
| --- | --- | --- |
| **A** | Anagrafiche (centri, canali, mandati SEPA), i loro guard, i cataloghi degli stati e le due matrici | 9 |
| **B** | La distinta (testata), i legami coi lotti, la registrazione, i movimenti | 12 (+4 mancanti) |
| **C** | Le righe della distinta e l'abbinamento alla rata | 7 |
| **D** | I saldi, le viste, le sistemazioni | 13 |
| **G** | Le guide del dominio | — |

**Come è fatto.** Due passate. La prima è meccanica: su ogni pagina i sei controlli di `standard-guide.md`
§«Verifica di una pagina `manual/`», più i link. La seconda è di contenuto: cinque agenti, uno per area e uno per le
guide, hanno letto ogni pagina per intero contro la scheda auto-generata e contro il catalogo di dbdev
(`pg_get_functiondef`, `pg_policies`, `pg_trigger`, GRANT), in sola lettura. Le segnalazioni marcate ✔︎ hanno il corpo
riletto dal catalogo. Quelle marcate ✔︎✔︎ sono riverificate anche dalla sessione che coordina: S-B1, S-C1 nella
premessa, S-D1, S-D2 nel tratto della conferma, e i GRANT e la sicurezza delle funzioni di S-A2, S-B5, S-B6, S-B12,
S-D3, S-D4. Tutte sono **ragionate sul corpo**: prima di scriverne la correzione si provano con un caso costruito.
Ogni fatto si regge sul **modello**: nessun conteggio di righe entra come motivo, e i numeri del brief contano pagine
e oggetti.

## 2. La forma: allo standard nello schema, no fuori

⚠️ **§2, §3 e §5 sono la fotografia di prima del giro 0.** Le pagine e le guide che descrivono come false sono
corrette dal giro 0 (2026-12-12, §0 fase 3, §9.2, §9.3, commit `654ebda46`). Restano come registro di che cosa era
falso e perché; le segnalazioni di codice del §6 restano aperte.

Censimento meccanico del 2026-12-12 sulle 41 pagine di `pagamenti/manual/`, contro `standard-guide.md`:

| Controllo | Esito |
| --- | --- |
| Titolo nella cornice, un solo `##`, nessun `#` | ✅ tutte |
| `### 🎯 Scopo Principale` presente, primo paragrafo senza marcatori | ✅ tutte |
| «Vedi anche» in una citazione unica, link alle schede e non a `manual/` | ✅ tutte |
| Riga «Ultimo aggiornamento» | ✅ tutte (dal 3 novembre all'8 dicembre 2026) |
| Marcatori nel corpo (nomi di brief, «Lotto N», id di changeSet) | ✅ nessuno fuori da «Note di migrazione» |
| Firma `signature-core.md` | ✅ tutte |
| Blocchi di codice diversi da `text` e `mermaid` | ✅ nessuno |
| Link `/dbzero/…` e `/guide/…` a file che esistono | ✅ tutti |

Le **9 pagine fuori schema** del perimetro non sono allo standard:

* 8 su 9 non hanno la riga «Ultimo aggiornamento» (tutte tranne `fn_get_contabile_stato_origine`; riletto sul
  commit precedente al giro 0 il 2026-12-12: il censimento contava 7 perché metteva fra le 9 anche
  `fn_check_legame_distinta_chiudibile`, che è fuori perimetro, e lasciava fuori `vendite/manual/fatture_scadenze`);
* i titoli di `fn_check_contabile_validabile()`, `fn_check_riga_contabile_eliminabile()` e
  `fn_check_riga_contabile_eliminabile_su_distinta()` portano le `()`;
* tre pagine non hanno il blocco «Vedi anche»: `fn_check_scadenza_di_fattura`, `fn_get_sistemazione_di_contabile`
  e `fn_scope_ef_whitelist_via_contabile`.

Fuori perimetro, `script.fn_stato_scadenza_id` non ha né Scopo né firma e porta `(regclass)` nel titolo. Si segnala
alla revisione di `script`.

## 3. Il contenuto: che cosa è falso o stantio, per area

⚠️ Fotografia di prima del giro 0: vedi l'avviso in testa al §2.

Una riga per pagina che non regge; le pagine non elencate reggono. Il rimando `S-…` porta alla segnalazione di
codice in §6, quando la frase falsa nasce da lì.

### 3.1 Area A — anagrafiche e vocabolari

Regge: `trgfn_enti_incasso_guard_psp`.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `centri_riscossione` | ritocco di sostanza | «I centri si seminano, non si inseriscono a mano; il dato si cambia dal CSV»: la tabella è nel pannello, nascita compresa, con `is_fondo_fattura`, `is_compensazione`, `codice_interno` e `attivo` scrivibili (S-A1), e l'app ha DML diretto (S-A2). «Non si disattiva finché distinte **attive** lo usano»: `vendite_contabili` non ha `attivo`, una distinta qualsiasi lo blocca per sempre (S-A4). Il «Vedi anche» omette metà dei lettori delle bandiere (`fn_get_saldi_rate`, `trgfn_sistemazioni_guard_dati`, `fn_conferma_sistemazione`, `fn_posta_contabile`) |
| `enti_incasso` | ritocco di sostanza | Mancano: il trigger del conto ritirato (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`), il centro facoltativo ma preteso dalla distinta (S-A8), lo spegnimento impossibile dopo la prima distinta (S-A4), conto e centro senza lucchetto (S-A5), il codice unico su tutto il database sotto una RLS per azienda (S-A10), l'assenza di storico (S-A14), la sezione «Codici errore», che la policy apre alla sola veste `OPERATORE`. «Si fallisce alla configurazione» non regge per un legame `INCASSO` di un soggetto che non è emittente (S-A6) |
| `sepa_mandati` | ritocco di sostanza | «L'IBAN viene ripulito e portato in maiuscolo»: `iban_snapshot` è **sovrascritto** a ogni scrittura con l'IBAN del legame corrente. «Lo snapshot fotografa il conto al momento del mandato»: segue il legame (S-A12). «Nessun file pgTAP presidia la tabella»: la presidiano `test-conti-bancari-forma-e-legami-v1` e `test-conto-bancario-ritirato-v1`. Mancano le coerenze che il DB non tiene (S-A13) |
| `trgfn_enti_incasso_guard_conto_incasso` | ritocco | «Se il conto non esiste tace: la chiave esterna lo rifiuta»: prima parla `a09_padri_esistenti`, con `E_PADRE_INESISTENTE`. Manca il caso che il guard non vede (S-A6) |
| `vendite_contabili_stati` | ritocco | «I valori si cambiano nel CSV, mai con un UPDATE»: il pannello scrive le bandiere e crea righe (S-A1, S-A2). Fra i test manca `test-stati-contabili-vocabolario` |
| `vendite_contabili_righe_stati` | ritocco di sostanza | «Chi scrive risolve sempre per `codice_interno`»: `codice_interno` non è unico, il loader ha per chiave `codice` (S-A3). «Ritirata, non spenta»: nessun guard impedisce di far nascere una riga in `STORNATA` (S-A11). Il «Vedi anche» omette sei lettori di `is_postabile`. Di `richiede_abbinamento` l'unico lettore è `guard_stato_dati`: `guard_distinta_finale` e `vendite.fn_sync_contabili_fondo_fattura` la nominano solo in un commento (corretto dall'area A del giro 0, riverificato su `pg_get_functiondef`) |
| `transizioni_stati_contabile` | ritocco | La matrice è scrivibile dall'app senza verbo né permesso (S-A2). «Una distinta può nascere in uno stato qualunque» è presentato col solo caso dei fondi: comprende la nascita in `CHIUSA` o `ANNULLATA` (S-A11) |
| `transizioni_stati_contabile_riga` | ritocco | Come la gemella; comprende la nascita in `POSTATA` senza movimento (S-A11, S-C1). Il test elencato verifica il contenuto della matrice, nessuno il rifiuto del guard |

### 3.2 Area B — la distinta, la registrazione, i movimenti

Reggono: `trgfn_vendite_contabili_guard_transizione`, `trgfn_vendite_contabili_guard_ente_centro`,
`trgfn_vendite_contabili_guard_validazione`, `trgfn_vendite_contabili_lotti_guard_sistemazione`,
`script.fn_check_contabile_validabile`.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `vendite_contabili` | ritocco di sostanza | «Una distinta non si cancella»: l'app ha `DELETE` e nessun guard la ferma (S-B12). «Il codice fornito è per le fixture»: anche l'app ha `INSERT` (S-B11). Dopo la nascita codice, registro, anno, data, emittente, origine e `data_conferma` si riscrivono, anche da `CHIUSA` (S-B4). Manca che la chiave di riuso cattura la distinta di correzione (S-B1) |
| `vendite_contabili_lotti` | ritocco | Nessuno controlla che lotto e distinta abbiano lo stesso emittente: la propria distinta si lega al lotto di un'altra azienda (S-B9) |
| `vendite_movimenti` | ritocco di sostanza | «I movimenti li scrivono `fn_posta_contabile` e `fn_posta_riga_tardiva`»: l'app ha `INSERT/UPDATE/DELETE` e nessun guard rende il fatto immutabile (S-B5). «Chi passa un riferimento diverso dalla riga è rifiutato»: falso per un `UPDATE` della sola `scadenza_id`, e `importo` non è mai confrontato. La frase sull'istante in cui il perimetro non si risolve è stantia dopo `20261209-08` |
| `fn_get_or_create_vendite_contabile` | ritocco di sostanza | «È l'unica strada che il progetto ammette»: correzione e sistemazione fanno `INSERT` diretto, e l'app ha `INSERT`. Mancano: la chiave che non esclude le correzioni (S-B1), il lotto non confrontato con l'emittente (S-B9), la nascita in qualunque stato (S-B10), `AUTOMATICA` accettata ma impossibile (S-G6). Fra i test manca `test-fn-get-or-create-vendite-contabile` |
| `fn_posta_contabile` | ritocco di sostanza | «Rifiuta prima di scrivere qualsiasi cosa»: falso in concorrenza, i controlli e l'`INSERT … SELECT` leggono due istantanee (S-B3). La data del movimento è la data d'apertura della bozza, non quella della registrazione (S-B15). «È la strada dei processi automatici»: nessun processo la chiama. Manca che il DB non chiede `registra_distinta` (S-B6) e che la dichiarazione è facoltativa (S-G9) |
| `fn_posta_riga_tardiva` | ritocco | «La distinta porta la data della prima registrazione»: quella data è `data_conferma` (S-B15). Manca che su una distinta già corretta crea un movimento che nessuna correzione guidata potrà correggere (S-B2) |
| `trgfn_vendite_contabili_guard_chiusura` | ritocco | «Il database lascia chiudere solo quando è vero»: una `VALIDATA` senza righe pronte si chiude a mano senza conferma, e le sue `SOSPESA` restano senza strada (S-B7). Legge il letterale `'CHIUSA'`, mentre posting e validazione leggono le bandiere |
| `trgfn_vendite_movimenti_sync_contabile_from_riga` | ritocco | «Alla fine i valori sono quelli della riga»: non su un `UPDATE` della sola `scadenza_id`, né sull'`importo`, né mettendo `contabile_riga_id` a NULL (S-B5) |
| `script.fn_scope_ef_whitelist_via_contabile` | riscrivere o ritirare | «La usano le policy delle righe e della testata»: nessuna policy, vista o funzione la chiama (S-B13) |
| `script.fn_get_contabile_stato_origine` | ritocco | «Non allarga niente»: è DEFINER ed eseguibile dall'app, e risponde per qualunque id (S-B14) |
| `vendite.fn_sync_contabili_fondo_fattura` | ritocco di sostanza | Manca che la distinta nasce `VALIDATA` e `GENERATA` legata al lotto, e che senza lotto l'emittente lo decide la sessione (S-B8). «Si logga e non si solleva»: solleva `E_CONFIG_MANCANTE`, `E_PARAMETRO_INVALIDO` e i codici della sede unica. Il ramo `UPDATE` può spostare la riga in un'altra distinta |

### 3.3 Area C — le righe e l'abbinamento alla rata

Reggono: `script.fn_check_riga_contabile_eliminabile_su_distinta` e `script.fn_check_scadenza_di_fattura`, salvo la
frase della prima sulla `POSTATA` (S-C2).

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `vendite_contabili_righe` | ritocco di sostanza | Una riga anche `POSTATA` può **uscire** da una `CHIUSA`, e fattura, rata e cliente si cambiano separandosi dal movimento (S-C2). `POSTATA` non è garantita da un movimento (S-C1). `importo` senza scala, P-8 deciso e non applicato (S-C8). Il guard sui dati pretende la presenza di fattura e cliente, non la coerenza (S-C7). Manca chi scrive: l'app ha DML diretto, e i quattro scrittori DB non sono nominati. `fondo_source_id` è libero (S-C10) |
| `trgfn_vendite_contabili_righe_guard_rata` | ritocco di sostanza | «Il posting non lo incontra, il movimento è escluso dal conto»: falso, il guard tace perché `POSTATA` non è postabile. Mancano: nessun lucchetto (S-C5), la forzatura che sopravvive a un cambio di rata (S-C3), nessuna capienza senza rata (S-C6), le righe miste perse da `in_lavorazione` (S-C4), il buco dichiarato Q-4 (S-C12) |
| `trgfn_vendite_contabili_righe_guard_contenuto` | ritocco | «Sotto una chiusa l'importo resta modificabile» è incompleto: si cambiano anche la distinta, la fattura, la rata e il cliente di una `POSTATA` (S-C2). La porta 1 risponde `E_RIGA_CONTABILE_NON_TROVATA` a chi vede la riga dalla fattura (S-C11) |
| `trgfn_vendite_contabili_righe_guard_distinta_finale` | ritocco | Non dice che lo spostamento **fuori** da una `CHIUSA` passa (S-C2) |
| `trgfn_vendite_contabili_righe_guard_stato_dati` | ritocco | Controlla che fattura e cliente ci siano, non che il cliente sia quello della fattura (S-C7) |
| `trgfn_vendite_contabili_righe_guard_transizione` | ritocco | «Il giro dei fondi crea le righe in `ABBINATA`, che non è raggiungibile per transizione»: falso, `DA_ABBINARE → ABBINATA` e `SOSPESA → ABBINATA` sono in matrice. «`POSTATA` è l'unico stato dopo il quale esiste il movimento»: il DB non lo garantisce (S-C1) |
| `trgfn_vendite_contabili_righe_marca_fondo_eseguito` | ritocco | Elenca la correzione a mano fra le strade verso `POSTATA` (S-C1). Il caso silenzioso sotto RLS è dato per teorico ed è raggiungibile (S-C9). Manca che `fondo_source_id` lo scrive chiunque (S-C10) |
| `script.fn_check_riga_contabile_eliminabile` | ritocco | «Chi vede la riga vede la testata per la stessa catena di scope»: la policy ha una seconda strada, la fattura; e la funzione citata (`via_contabile`) non la usa nessuno (S-B13). «Una `POSTATA` sta per costruzione sotto una `CHIUSA`» è falso finché resta S-C2 |

### 3.4 Area D — i saldi e le sistemazioni

Reggono: `trgfn_sistemazioni_guard_transizione` (il ramo `UPDATE` è irraggiungibile, si scrive),
`vw_rate_fuori_capienza`, `script.fn_get_sistemazione_di_contabile`.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `fn_get_saldi_rate` | ritocco di sostanza | «La somma dei saldi delle rate è uguale al saldo del documento, sempre»: falso per un documento a totale zero, che non ha rate (S-D8). «Non solleva mai»: le policy che legge chiamano funzioni che sollevano (S-D12). Il numero è falso per una sessione `CLIENTE` (S-D11). `has_movimenti` non coincide con quello del documento (S-D9) |
| `fn_get_saldo_fattura` | ritocco | Non dice che la formula è una copia parallela di quella del nucleo (S-D9). Manca il lettore `fn_conferma_sistemazione`; il perimetro `CLIENTE` non è dichiarato (S-D11) |
| `fn_get_saldo_fattura_contabili` | ritocco di sostanza | «È la sede unica di questo numero»: il nucleo riscrive lo stesso predicato, e `vendite.fn_saldo_sorgente_fondo` ne scrive una terza copia senza il filtro sulla distinta non finale (S-D9) |
| `fn_get_saldo_rata` | ritocco | «La stessa distinzione che a livello di fattura vive in due funzioni»: stantio, `fn_get_saldo_fattura` porta `in_lavorazione`. «Una rata sovra-incassata ha `saldo < 0`»: su una nota di credito è lo stato normale; sovra-incassata vuol dire saldo di segno opposto all'importo |
| `vw_saldi_rate` | ritocco | «Solo aperte» = saldo diverso da zero include le sovra-incassate: «aperta» è `saldo <> 0` con lo stesso segno dell'importo. Perimetro `CLIENTE` (S-D11) |
| `vw_eccedenze_da_sistemare` | ritocco di sostanza | `eccedenza_cliente` somma i valori assoluti mescolando i due versi (S-D7); i documenti a totale zero restano fuori (S-D8); il costo per riga non è dichiarato (S-D10) |
| `sistemazioni` | ritocco | Il segno di `importo` non conta, ogni lettore usa `abs()` (S-D13). «`user_esecuzione` vuota fuori da `CONFERMATA`»: nessun `CHECK`, la svuota solo il verbo. Il diagramma non disegna il varco del riporto. Manca la porta larga: `DELETE` e `UPDATE` all'app, nessun guard sul `DELETE` (S-D3) |
| `fn_conferma_sistemazione` | ritocco di sostanza | «Un'altra sistemazione può aver consumato lo stesso credito»: il controllo non vede gli atti confermati e non ancora registrati (S-D1). «Il segno si ricava dal saldo»: non per il riporto (S-D2). Non dice che è INVOKER, eseguibile da tutti e senza controllo di livello (S-D4). La compensazione non controlla la destinazione (S-D5) |
| `fn_annulla_sistemazione` | ritocco | `E_SISTEMAZIONE_IMMUTABILE` ed `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` li solleva `guard_atto_terminale` (`a05`), non il guard di transizione. «Un annullo col fondo ancora vivo non è raggiungibile»: solo dal verbo (S-D3) |
| `trgfn_sistemazioni_guard_atto_terminale` | ritocco | «Il riporto ha già consumato l'eccedenza»: non finché il fondo non è eseguito (S-D1). Il varco si apre anche da un `UPDATE` diretto (S-D3) |
| `trgfn_sistemazioni_guard_dati` | ritocco | «Parlano prima i guard di scope (`a10`) e di transizione (`a15`)»: stantio, dall'8 dicembre la transizione è `a10` e l'atto terminale `a05`. Non controlla verso e capienza della destinazione (S-D5) |
| `vendite.fatture_scadenze` (la parte dei pagamenti) | ritocco di sostanza | «Nessuna FK incasso → rata» e «lo stato pagato/scaduto non è derivabile»: falsi, le FK ci sono sulla riga e sul movimento e lo stato si deriva dal nucleo. «Base zero o negativa: zero rate»: la nota di credito ha una rata |

## 4. Le pagine che mancano

| Oggetto | Che cosa deve dire la pagina |
| --- | --- |
| `pagamenti.fn_crea_distinta_correzione` | La correzione guidata: si corregge solo una `CHIUSA`, una correzione per distinta (`uq_vendite_contabili_correzione`), copia le sole `POSTATA` a segno opposto con fattura, rata e riferimento, in `DA_ABBINARE`; le altre in `righe_saltate`. Esiti `CREATA` e `NULLA_DA_CORREGGERE`. Nasce `BOZZA` `MANUALE` sul canale e sull'emittente dell'originale, numerata sul registro; il lucchetto sull'originale; i codici; il test. I limiti: S-B1, S-B2 |
| `pagamenti.fn_get_emittente_distinta` | La sede unica dell'emittente della distinta: dal dato, dal canale (letto dal risolutore DEFINER, senza ricadere sulla sessione), dalla sessione, altrimenti il rifiuto; i codici; i due chiamanti |
| `pagamenti.trgfn_vendite_contabili_emittente` | All'`INSERT` i livelli della sede unica; all'`UPDATE` la sola coerenza col canale; l'ordine dei `BEFORE` per nome; che cosa non ferma (il cambio d'emittente di una distinta numerata, S-B4) |
| `pagamenti.trgfn_vendite_contabili_gen_codice` | La famiglia `DISTINTA_INCASSO`, il codice `DIS-<sigla>-<anno>-<7>`, l'anno dalla data contabile, registro, anno e codice scritti insieme; il no-op sul codice fornito (S-B11) e l'assenza di rinumero all'`UPDATE` (S-B4); il pregresso `VC_…` non si rinumera |

## 5. Le guide e le note di dominio

⚠️ Esiti del censimento, prima del giro 0 (vedi l'avviso in testa al §2). Dopo il giro 0 `gestione-dei-pagamenti`
è riscritta e dichiara il dominio «a metà» (§9.3); le quattro guide vicine sono corrette (§9.2). Restano vere le
contraddizioni col **codice**, che la guida ora dichiara nei suoi «⚠️ Che cosa oggi non copre».

Esiti di `scripts/guide_coinvolte.py` sui 58 oggetti cercati (2026-12-12): i 45 dello schema, i 9 di dominio fuori
schema (§1), le due funzioni che generano le rate (lette per le sole guide) e i due nomi che si sono rivelati fuori
dominio. Alle guide trovate si aggiunge `architettura-permessi-e-autorizzazioni`, che il dominio tocca senza esserne nominato:

| Guida o nota | Esito |
| --- | --- |
| `gestione-dei-pagamenti` | **il codice la contraddice** in 15 sezioni, **guida indietro** in 9, coerente in 9 (tabella completa in §5.1). Nella forma viola lo standard in 27 sezioni più l'header: changelog nei titoli e nel corpo (circa 30 «dal <data>»), testo barrato, due link a brief, il contratto ricopiato (10 tabelle di colonne, firme, «logica di calcolo»), più posti per la stessa regola, dati del DB come fatti, l'import del flusso descritto come vivo. Il «Vedi anche» non nomina 12 oggetti dello schema e una decina fuori. → **Q19**, riscrittura |
| `architettura-permessi-e-autorizzazioni` §7.4 | **guida indietro, e il dominio non la rispetta.** `pagamenti` è un dominio **a metà**: `fn_posta_riga_tardiva` e `fn_annulla_sistemazione` sono verbi DEFINER con guard, ma l'app scrive direttamente tutte e 12 le tabelle. §7.4 vuole che la guida del dominio lo dichiari, con l'elenco delle tabelle aperte; `gestione-dei-pagamenti` non lo fa. → **Q1** |
| `architettura-permessi-e-autorizzazioni` §7.5 | **il codice la contraddice**: centri e i due cataloghi di stato sono nel pannello con le bandiere che il codice interpreta (S-A1, Q2), come lo erano le causali del magazzino |
| `gestione-conti-bancari` | **il codice la contraddice** in §«I mandati SEPA»: «il conto del legame non cambia, resta quello con cui il mandato è nato» (S-A12, Q7). Coerente sul conto chiuso che si ritira |
| `uso-di-obsoleto` | **coerente** sui montaggi per `enti_incasso` e `sepa_mandati`. Q3 la tocca, se Tid sceglie il ritiro del canale |
| `termini-di-pagamento` | **il codice la contraddice**: §5 «totale negativo → nessuna rata» (nasce una rata unica di credito, con `W_SCADENZE_TOTALE_NEGATIVO`); §9 «non dice ancora se è stata pagata» (esistono l'aggancio alla rata e i saldi). **Guida indietro** sull'header e sul «Vedi anche»; §2 ricopia il seed |
| `fatturazione` (rate e fondi) | **guida indietro**: le condizioni della numerazione sono sette, non sei, e la 3 e la 4 sono cambiate; «sui dati veri la nota di credito non si numera, piano rate assente» è falso e porta una misura come argomento. Coerente sul reset dei fondi |
| `numerazione-documenti-e-codici` (la distinta) | **il codice la contraddice** in §4: «un controllo automatico pretende che codice e colonne coincidano» copre solo la commessa, e il DB accetta un codice fornito con registro e anno vuoti (S-B11). **Guida indietro**: «cinque famiglie» (sono sei), nessun «Vedi anche», link ai brief |
| `Messaggi-di-Errore-e-Generazione-Log` | **coerente**: cita `fn_get_or_create_vendite_contabile` come esempio di messaggio che nomina il dato |
| `distinta-dei-kit` | fuori perimetro: la trova `script.fn_check_legame_distinta_chiudibile`, che è dei kit |

**Nomi che nessuna guida cita.** 22 dei 58. Quasi tutti sono guard interni; quelli di dominio sono
`fn_get_emittente_distinta`, `fn_sync_contabili_fondo_fattura`, le funzioni di generazione delle rate. Il rimedio è
il «Vedi anche» completo della guida riscritta, non una guida nuova. **Note di dominio**: nessuna, e non ne
servono finché la guida tiene il modello (§5.1).

### 5.1 La guida `gestione-dei-pagamenti` — sezione per sezione

| Sezione | Esito | Frase e fatto |
| --- | --- | --- |
| Introduzione | il codice la contraddice | «La scrittura diretta in `vendite_movimenti` è un'eccezione tecnica» è una convenzione: l'app ha DML (S-B5). Il flusso bancario importato non esiste (D6 aperta) |
| Il modello in sintesi | indietro | Gli stati non mostrano `is_registrabile`, `righe_lavorabili`, `lavorata`. «`sepa_mandati` oggi vuota» è un dato |
| Il piano rate, l'aggancio alla rata, che cosa si può chiedere | coerente | La forma no (date nei titoli) |
| Le due domande che il database tiene separate | coerente, incompleta | La capienza tace senza rata (S-C6) |
| Il punto cieco della rata | coerente, incompleta | Gli importi negativi senza rata vanno tutti alla prima rata (S-D6); «la somma delle rate è sempre il documento» non vale a totale zero (S-D8) |
| Due avvertenze | coerente | In coda un link a un brief |
| Centri di riscossione | coerente | «Un solo centro può averlo attivo»: l'indice vale con o senza `attivo`. Il pannello scrive le bandiere (S-A1) |
| Enti di incasso | il codice la contraddice | «Ogni ente appartiene a un centro»: la colonna è nullable (S-A8). Manca lo spegnimento impossibile (S-A4) |
| Testata contabile | indietro | `origine` ha tre valori, non due; mancano i due `CHECK` sul dichiarato; l'elenco dei trigger è incompleto |
| Righe contabili | coerente, incompleta | Manca il congelamento sotto una `ANNULLATA` |
| Movimenti effettivi | indietro | Il sync copia anche la rata; «creato solo dopo il posting» non ha presidio (S-B5) |
| Stati testata | il codice la contraddice | «`is_final`: la testata non può più essere modificata» (S-B4); una `CHIUSA` si ottiene senza conferma (S-B7); `IMPORTATA` non ha uscite |
| Le due matrici | indietro | Il guard di validazione porta tre regole, non due; manca la regola della chiusura |
| Stati riga | indietro | «`ABBINATA` ha fattura **e rata**»: la rata è facoltativa |
| Le sistemazioni | il codice la contraddice | «Annullare si può finché non si è confermato»: il riporto confermato si annulla. «Un collega può aver già usato lo stesso credito»: il controllo non lo vede (S-D1). «Il riporto va sull'altra fattura come sconto»: il fondo nasce positivo, un addebito (S-D2) |
| Fondi fattura | indietro | Il reset ha quattro esiti, non due; non nomina `fn_sync_contabili_fondo_fattura` |
| Chi decide su un fondo | coerente | — |
| `fn_get_or_create_vendite_contabile` | il codice la contraddice | Il default è `fn_data_operativa()`, la chiave comprende emittente, origine e operatore, nessun flusso di import la usa, `AUTOMATICA` è impossibile (S-G6) |
| Saldi delle fatture, conferma e annullo | coerente, incompleta | La conferma non ha il controllo di livello che ha l'annullo (S-D4) |
| `fn_posta_contabile` | il codice la contraddice | «La chiusura è una conseguenza»: con `NULLA_DA_POSTARE` resta `VALIDATA` (S-B7); la dichiarazione è facoltativa (S-G9) |
| Saldi: tre domande, una formula | il codice la contraddice | Le formule sono due, copiate (S-D9); manca il perimetro `CLIENTE` (S-D11) |
| Chi vede che cosa | il codice la contraddice | «Una riga senza fattura né canale la vedono tutti»: quel ramo della policy non c'è più. «In questo sistema sono due» è un dato |
| Trigger di guardia | indietro | Mancano `E_ENTE_INCASSO_SENZA_CENTRO` e la rata nel sync |
| Gli altri guard, in breve | il codice la contraddice | `guard_chiusura` non impedisce di riaprire (lo fa la matrice), impedisce di chiudere con righe pronte; `guard_stato_dati` non blocca importi e date (lo fa `guard_contenuto`), pretende fattura e cliente |
| Flusso logico | il codice la contraddice | «Il saldo mostra le righe in lavorazione da validata»: le conta da `BOZZA` (D16). Il diagramma ha un import che non esiste |
| Il giro operativo | il codice la contraddice | «Il codice lo assegna il registro, non il client» (S-B11); la dichiarazione «pretesa» è facoltativa (S-G9); `registra_distinta` non chiesto dal DB (S-B6) |
| La correzione guidata | coerente | Il buco con la tardiva (S-B2) |
| Chi resta indietro | coerente | Non dice che rifiuta una `CHIUSA` senza conferma |
| Regole di dominio | il codice la contraddice | La regola 1 non ha presidio (S-B5); la 6 senza la scala (S-C8); la 7 senza l'eccezione della tardiva |
| Best practice | il codice la contraddice | «Usare sempre `fn_get_or_create`»: le distinte nascono da tre funzioni. «Righe postabili solo dopo la validazione»: contraddice D16 |
| Dashboard | non è modello | Stato del frontend «al 20-09» |
| Diagrammi ER | indietro | Mancano la colonna del conto sul canale, le bandiere degli stati, `fondo_source_id` |

## 6. Le segnalazioni di codice

⚠️ Il testo è del censimento (2026-12-12). Quelle ancora aperte, rilette sul catalogo il 2026-12-16, sono nel documento
vivo: area A al §20, S-D1, S-D2, S-D5 e S-D13 al §19, i presidi al §22. Le altre sono chiuse dai giri 1-4a.

Per ognuna: il fatto, perché il modello non lo regge, chi sbaglia e la correzione proposta. ✔︎ = corpo riletto sul
catalogo; ✔︎✔︎ = riverificato anche dalla sessione che coordina. Quelle che sono domande di modello rimandano a §8.

**Un fatto che le regge quasi tutte** (✔︎✔︎, catalogo del 2026-12-12). `zeroerp_app` ha
`INSERT/UPDATE/DELETE` su **tutte e 12** le tabelle, matrici e cataloghi compresi, e `automation_lock_columns`
non ha nessuna riga di `pagamenti`. Fra le funzioni, solo `fn_posta_riga_tardiva` (`fn_guard_azione`) e
`fn_annulla_sistemazione` (`fn_guard_livello_area`) sono verbi DEFINER con guard. Le altre nove, registrazione e
conferma comprese, sono INVOKER eseguibili da `PUBLIC`. Molte segnalazioni qui sotto sono la stessa porta vista da
un oggetto diverso: si curano insieme con **Q1**.

### 6.1 Area A — anagrafiche e vocabolari

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-A1 ✔︎ | `centri_riscossione`, `vendite_contabili_stati`, `vendite_contabili_righe_stati` sono nel pannello con nascita (`ammette_righe_nuove`), e bandiere e `codice_interno` scrivibili | Guida permessi §7.5. Ragionato sui corpi: `is_registrabile` acceso su `BOZZA` registra senza validare; `lavorata` su `DA_ABBINARE` svuota la validazione; spostare `is_fondo_fattura` riscrive l'incassato all'indietro | → **Q2** |
| S-A2 ✔︎✔︎ | L'app ha DML diretto sulle due matrici, sui due cataloghi e sui centri | Un `INSERT` `CHIUSA → BOZZA` riapre il registro senza passare nemmeno dal pannello | **Codice**: in sola lettura per l'app (loop dei grant, linee-guida-sql §11.8) → **Q1** |
| S-A3 ✔︎ | `vendite_contabili_righe_stati.codice_interno` senza indice unico (la gemella ce l'ha); il loader ha per chiave `codice`; `fn_sync_contabili_fondo_fattura` risolve `ABBINATA` con `LIMIT 1` | Un `codice` rinominato più un ricaricamento del CSV danno due stati con lo stesso codice interno | **Codice**: `UNIQUE (codice_interno)`, loader per `codice_interno` |
| S-A4 ✔︎ | `prevent_deactivate_if_children` conta ogni distinta (non ha `attivo`); canali e centri senza `obsoleto_dal` | Un canale usato una volta non si spegne né si ritira; di conseguenza nemmeno il suo PSP | → **Q3** |
| S-A5 ✔︎ | Nessun lucchetto su conto, centro e tipo del canale; la coerenza canale↔distinta si giudica solo scrivendo la distinta | Spostando un canale usato sul conto di un'altra azienda, le distinte già scritte cambiano perimetro. È D-T8a-4 (2026-11-27, «il legame è la sua identità») non applicata al canale | → **Q4** |
| S-A6 ✔︎ | Il guard del conto controlla solo l'uso `INCASSO`, non che il legame sia di un emittente | Un utente in modalità «tutti» crea un canale di nessuno, e ogni sua distinta fallisce poi con `E_CONFIG_MANCANTE`. D5 (2026-08-09) chiede di fallire alla configurazione | **Codice**: il guard pretende l'emittente risolto dal legame; completa D5 |
| S-A7 ✔︎ | `enti_incasso` senza `trgfn_guard_emittente_scope`: fuori perimetro risponde solo il `WITH CHECK` | La guida («Due presidi») vuole un errore di dominio, non un 42501 | **Codice**: il guard di scope sul legame del conto |
| S-A8 ✔︎ | `enti_incasso.centro_riscossione_id` nullable (riletto su `pg_attribute`, 2026-12-12), rifiutato solo all'uso; nessun divieto dei centri interni sul canale. (La parte sul ramo `num_nulls` della policy è ritirata: vedi S-G12) | «Ogni ente appartiene a un centro»; i centri interni sono della macchina | **Codice**: `NOT NULL`, rifiuto dei centri interni |
| S-A9 | Il canale `BANCA` porta una filiale, e il suo conto porta già la sua | Due sedi dello stesso fatto: l'argomento dell'addendum D5 (2026-08-27) | → **Q5** |
| S-A10 | `uq_enti_incasso_codice` vale su tutto il database, la RLS separa per azienda | Il rifiuto rivela un codice di un'altra azienda | → **Q5** |
| S-A11 | Nessun vincolo sullo stato di nascita di distinta e riga; nessun controllo di ritiro sugli stati | Una distinta nasce `CHIUSA` o `ANNULLATA`, una riga `POSTATA` senza movimento o in `STORNATA` ritirata. Gli altri domini hanno lo stato iniziale (`script.trgfn_doc_stato_iniziale`) | → **Q6** |
| S-A12 ✔︎ | `sepa_mandati.soggetto_ruolo_conto_id` senza lucchetto, e `iban_snapshot` riscritto dal legame corrente | COMMENT, guard e guida dei conti promettono l'IBAN della firma | → **Q7** |
| S-A13 ✔︎ | Su `sepa_mandati` mancano l'uso del legame, l'appartenenza al cliente, l'unicità dell'UMR, il confronto firma ≤ revoca senza attivazione | Regole del dominio SDD (brief incassi §3.5). ⚠️ «Non ha ancora scrittori» vale per le funzioni, non per il modello: l'app ha `INSERT/UPDATE` sulla tabella (rilettura, §12.1) | **Doc** ora; **codice**: con Q1 (a) la tabella è in sola lettura e i controlli nascono col verbo del cantiere SDD; con Q1 (b) o (c) i controlli entrano in un giro di questo brief, perché la scrittura è possibile oggi |
| S-A14 | `enti_incasso` senza storico (`centri_riscossione` e `sepa_mandati` ce l'hanno) | Il conto del canale decide il perimetro, e chi lo ha spostato non resta scritto | **Codice** (gravità bassa): si storicizza |
| S-A15 | `enti_incasso.soggetto_ruolo_id` sui tipi diversi da `PSP` senza regola, ma blocca lo spegnimento del PSP nominato | Un canale `BANCA` impedisce di spegnere un PSP | → **Q5** |

### 6.2 Area B — la distinta, la registrazione, i movimenti

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-B1 ✔︎✔︎ | La correzione nasce `BOZZA` `MANUALE` dell'operatore, con le date di oggi e il canale dell'originale: è la chiave di riuso di `fn_get_or_create`, che non esclude `contabile_corretta_id` e prende `ORDER BY id DESC` | Il primo incasso a mano dell'operatore, quel giorno e su quel canale, finisce **dentro la correzione**. Rompe D12-a («riaprire con gli stessi dati ridà quella di prima») | **Codice**: la chiave esclude le correzioni e le distinte nate da un atto; pgTAP costruito |
| S-B2 ✔︎ | La tardiva blocca la sola riga e non chiede se la distinta è già corretta; la correzione copia le `POSTATA` della sua istantanea, e ce n'è una sola (C-4) | Una `SOSPESA` registrata dopo la correzione produce un movimento che la correzione guidata non potrà mai stornare | → **Q8** |
| S-B3 ✔︎ | In `fn_posta_contabile` quadratura e dichiarazione contano su un'istantanea, l'`INSERT … SELECT` su un'altra; il `FOR UPDATE` della testata non blocca l'`UPDATE` di una riga esistente | Si registra una riga diventata pronta dopo il controllo (contro D13), o la riga va `POSTATA` col nuovo importo e il movimento col vecchio | **Codice**: `FOR UPDATE` sulle righe della distinta prima dei conteggi |
| S-B4 ✔︎✔︎ | Nessun lucchetto sulla testata: codice, registro, anno, data, emittente, origine, `data_conferma`, `contabile_corretta_id` si riscrivono in ogni stato | Una `CHIUSA` si riscrive (contro D9-c e la guida); `origine` da `GENERATA` a `MANUALE` aggira l'annullo riservato alla manuale (D-4); `data_conferma` a mano apre la tardiva; il codice `DIS-<sigla A>` resta sul registro sbagliato | **Codice**: immutabili dopo la nascita le colonne d'identità; in uno stato finale si muove solo ciò che scrive il posting. Coordinato col presidio dei lucchetti (`a03`) |
| S-B5 ✔︎✔︎ | `vendite_movimenti`: DML all'app, nessuna immutabilità, `attivo` scrivibile; il mirror non scatta su `UPDATE OF scadenza_id` e non confronta `importo` | «Il movimento è il fatto, irreversibile» (D3-d, regola 1 della guida) non ha presidio: un incasso si riscrive, si sposta di rata, si cancella | → **Q1**. Subito, in ogni strada: `scadenza_id` e `importo` nel mirror |
| S-B6 ✔︎✔︎ | `fn_posta_contabile` INVOKER, nessun `fn_guard_azione`, `EXECUTE` a `PUBLIC`; la gemella tardiva è DEFINER e chiede `registra_distinta` | La registrazione intera è meno presidiata di quella di una riga | → **Q1** |
| S-B7 ✔︎ | `VALIDATA → CHIUSA` è in matrice; `guard_chiusura` passa a zero righe pronte; `fn_posta_contabile` su `NULLA_DA_POSTARE` non chiude | Nasce una `CHIUSA` senza conferma: la tardiva la rifiuta, la correzione non ha niente, le `SOSPESA` restano per sempre. È il buco che D20-b aveva chiuso | → **Q10** |
| S-B8 ✔︎ | `fn_sync_contabili_fondo_fattura` non passa l'emittente: senza lotto decide la sessione | La distinta del fondo va all'azienda di chi ricalcola; un amministratore «tutti» fa fallire la pipeline che «non solleva». Contro D4 | **Codice**: l'emittente della fattura figlia. Tocca la voce del registro «La distinta del fondo fattura fuori lotto», che qui non si riapre: la si chiude, se Tid lo conferma |
| S-B9 ✔︎ | Nessun controllo lotto ↔ distinta sull'emittente; con emittente e lotto insieme il ramo STRICT si salta | La distinta di A si lega al lotto di B, anche invisibile | **Codice**: un guard su `vendite_contabili_lotti`, letto fuori RLS |
| S-B10 ✔︎ | `get_or_create` accetta qualunque stato e origine | Una distinta nasce `CHIUSA` o `ANNULLATA`; una manuale nasce `GENERATA` | → **Q6** |
| S-B11 ✔︎ | `gen_codice` rispetta un codice fornito, e l'app ha `INSERT` e `UPDATE` sul codice | Un `DIS-…` scritto a mano pianta il numeratore (23505 al successivo). Completa D5 del brief della distinta numerata, che lo voleva per le sole fixture | **Codice**: il codice fornito solo dal proprietario; il codice nel lucchetto di S-B4 |
| S-B12 ✔︎✔︎ | L'app ha `DELETE` sulla testata, nessun guard; le FK fermano solo una distinta con figli | Una bozza vuota o una `CHIUSA` senza righe sparisce dal registro. Il gesto del modello è `ANNULLATA` (D9-c) | → **Q1**; in ogni strada la tabella va fra quelle senza `DELETE` |
| S-B13 ✔︎ | `script.fn_scope_ef_whitelist_via_contabile` non ha chiamanti | Building block morto che COMMENT e pagina dicono vivo | **Codice e doc**: si ritira nello stesso giro |
| S-B14 ✔︎ | `EXECUTE` all'app su building block interni (`fn_get_emittente_distinta`, `via_contabile`, `vendite.fn_sync_contabili_fondo_fattura`); `fn_get_contabile_stato_origine` DEFINER risponde per id fuori perimetro | L'app esegue solo i verbi (§7.4) | **Codice** (gravità bassa): in `v_fn_riservate` ciò che non serve; l'oracolo si accetta e si scrive, oppure cade con Q1 |
| S-B15 ✔︎ | Il movimento del posting porta la data d'apertura della bozza (o della fattura sorgente, per il fondo); quello della tardiva il giorno operativo; la testata non registra la sua data | Le gemelle danno alla stessa colonna due significati | → **Q9** |
| S-B16 ✔︎ | `fn_crea_distinta_correzione` è INVOKER, `EXECUTE` all'app, nessun guard di permesso (scheda auto-generata e `pg_proc`, 2026-12-12). Aggiunta dalla rilettura del §12 | Apre una distinta con le righe di segno opposto di una registrazione: è un gesto di processo come la registrazione, e oggi lo fa chiunque veda l'originale | → **Q1**: diventa un verbo col suo `fn_guard_azione` (quale azione, `registra_distinta` o una propria, si decide nel disegno del giro 1) |

### 6.3 Area C — le righe e l'abbinamento

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-C1 ✔︎✔︎ | `ABBINATA → POSTATA` è in matrice e l'app ha `UPDATE` su `stato_id`; il guard di transizione è solo `UPDATE OF stato_id`, quindi l'`INSERT` nasce in qualunque stato; nessun guard lega `POSTATA` a un movimento; `marca_fondo_eseguito` scatta anche lì | Una `POSTATA` senza movimento esce dal saldo, il posting la salta, il fondo diventa `ESEGUITO` senza denaro | **Codice**: entrare in `POSTATA` pretende il movimento attivo della riga (il posting scrive prima il movimento). Si somma a Q1 e Q6 |
| S-C2 ✔︎ | Una riga, anche `POSTATA`, si sposta da una `CHIUSA` a una distinta non finale; sulla `POSTATA` restano libere fattura, rata e cliente; il movimento non si riallinea | Rompe «la `POSTATA` sta sotto una `CHIUSA`», su cui reggono la check e il blocco della disattivazione. Allarga il residuo R-16.1 (2026-09-15), che parlava dei soli fatti | → **Q11** |
| S-C3 ✔︎ | `guard_rata` esce su `forzata`: una riga forzata cambia rata, fattura o importo senza controllo. «Motivo solo con forzatura» vive solo nel BE | Q-H (2026-09-15): la forzatura conferma **questa** scrittura | **Codice**: la forzatura vale solo se dichiarata nella scrittura (o si azzera al cambio di destinazione o importo); `CHECK (motivo_forzatura IS NULL OR forzata)` |
| S-C4 ✔︎ | Il nucleo dei saldi legge lo stato della distinta in `lav` sotto RLS: una riga mista (distinta di un'altra azienda, fattura mia) sparisce da `in_lavorazione` | La capienza concede uno spazio che non c'è. È il difetto corretto nei guard il 2026-11-03, non portato nel nucleo | **Codice**: `script.fn_get_contabile_stato_origine` nel nucleo |
| S-C5 ✔︎ | Nessun lucchetto fra la lettura dello spazio e la scrittura (corpo di `guard_rata` riletto, 2026-12-12: nessun `FOR UPDATE` né advisory) | Due abbinamenti concorrenti sulla stessa rata passano entrambi, senza forzatura | **Codice** (gravità bassa): lucchetto advisory per fattura |
| S-C6 ✔︎ | Senza rata il guard esce: una riga sulla sola fattura non ha capienza (anche S-G1) | D14-b e D14-c (2026-08-21): «a tutti e due i livelli, rata e fattura». Oggi D14-c è scritta a metà | **Codice**, completa D14-c: senza rata la stessa formula sul residuo del documento, la stessa forzatura; esenti le righe del fondo |
| S-C7 ✔︎ | Nessun guard lega il cliente della riga al cliente della fattura; il mirror lo copia sul movimento (anche S-G11) | Il saldo per cliente diventa falso | → **Q12** |
| S-C8 | `importo` senza scala | P-8, decisa da Tid il 2026-09-18 (strada A): `CHECK (importo = round(importo, 2))`. Non applicata | **Codice**: il changeSet già deciso |
| S-C9 ✔︎ | `marca_fondo_eseguito` e `fn_posta_contabile` INVOKER: l'`UPDATE` del fondo scrive zero righe se l'atto è fuori dal perimetro di chi registra | L'atto resta `ASSEGNATO` con la riga `POSTATA`: si rompe in silenzio l'invariante di `fn_saldo_sorgente_fondo` | **Codice**: fail-closed, oppure l'`UPDATE` da una primitiva DEFINER |
| S-C10 ✔︎ | `fondo_source_id` scrivibile su qualunque riga e distinta | Una riga manuale etichettata porta l'atto a `ESEGUITO`; la cancellazione del fondo la cancella fisicamente | **Codice**: solo su una distinta `GENERATA` del centro fondi, coerente con la fattura dell'atto, immutabile |
| S-C11 ✔︎ | A chi vede la riga solo dalla fattura la check risponde `E_RIGA_CONTABILE_NON_TROVATA` | Il rifiuto è giusto, il messaggio è falso | **Doc**; poi **codice** (gravità bassa), un motivo proprio |
| S-C12 | `guard_rata` non chiede lo stato del documento: la rata di una bozza si abbina | Buco dichiarato, Q-4 decisa il 2026-09-18 (si aspetta SDI) | **Doc**: si cita nella pagina del guard. Non si riapre |

### 6.4 Area D — i saldi e le sistemazioni

⚠️ Le correzioni di S-D1, S-D2 e S-D5 sono superate: valgono quelle del §16.

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-D1 ✔︎✔︎ | `fn_conferma_sistemazione` misura l'eccedenza sul solo `saldo` registrato; il rimborso o la compensazione già confermati sono righe in lavorazione, il riporto confermato è un fondo `ASSEGNATO`; il lucchetto è solo sull'atto | Due atti da 50 su un'eccedenza di 50 si confermano tutti e due: doppio rimborso. Contro la guida e D15-d; asimmetria con la capienza della rata, che usa `saldo - in_lavorazione` | **Codice**: eccedenza disponibile = saldo meno in lavorazione meno i fondi manuali non eseguiti; `FOR UPDATE` sulla fattura d'origine |
| S-D2 ✔︎✔︎ | Il fondo del riporto nasce con `abs(importo)`, mentre nella convenzione dei fondi il negativo è il credito riportato | Ragionato: riportare 50 di credito **addebita** 50 al cliente sulla destinazione. Il tratto a valle, nell'area dei fondi, va confermato con un caso costruito | **Codice**: `sign(saldo) * abs(importo)`, come le righe; pgTAP del riporto fino all'emissione della figlia |
| S-D3 ✔︎✔︎ | `sistemazioni`: DML all'app, policy `FOR ALL`, nessun trigger sul `DELETE`; un `UPDATE` diretto porta `BOZZA → CONFERMATA` senza eccedenza né documento, e il varco del riporto lascia il fondo vivo | «Annullare non è cancellare», «l'atto è un fatto alla conferma» valgono solo passando dai verbi | → **Q1** |
| S-D4 ✔︎✔︎ | `fn_conferma_sistemazione` INVOKER, `EXECUTE` a `PUBLIC`, nessun guard; la gemella `fn_annulla_sistemazione` è DEFINER col livello `TUTTO` sull'area | Il verbo che muove denaro ha la porta più debole della coppia (anche S-G7) | → **Q1** |
| S-D5 ✔︎ | Compensazione: la riga sulla destinazione non ha rata, e il guard non controlla né il verso né il residuo della destinazione | Si compensa su un documento già saldato o su una nota di credito, senza segnale | **Codice**: alla conferma il verso e lo spazio della destinazione; rifiuto con un codice nuovo (decisione interna, non un fatto del mondo: niente forzatura) |
| S-D6 ✔︎ | Le righe della sistemazione non hanno rata, e il nucleo manda il non imputato di verso contrario tutto alla prima rata | Fattura 100 su rate 30 e 70, rata 2 pagata due volte, rimborso di 40: rata 1 «movimento contrario», rata 2 «sovra-incassata», per sempre, su un documento corretto | → **Q14** |
| S-D7 ✔︎ | `eccedenza_cliente` somma i valori assoluti | Un cliente a credito 50 su una fattura e a debito 30 su una nota risulta a 80; la compensazione ha bisogno del netto, 20 | → **Q15** |
| S-D8 ✔︎ | Un documento a totale zero non ha rate, nessun guard impedisce una riga su di lui, la vista lo esclude, la conferma vede eccedenza zero | Denaro entrato su un documento coperto da acconti: un'eccedenza vera che nessun elenco mostra e nessun atto chiude | **Codice**: a totale zero ogni saldo è eccedenza, il verso dal segno del saldo; la stessa regola in vista e conferma |
| S-D9 ✔︎ | «Una formula» sono due formule copiate (documento e nucleo delle rate) più una terza copia del dichiarato in `fn_saldo_sorgente_fondo`, senza il filtro sulla distinta finale; già divergono su `has_movimenti`, sull'arrotondamento, sul totale zero | Le pagine dichiarano una sede unica che non c'è | → **Q16** |
| S-D10 ✔︎ | `vw_eccedenze` chiama `fn_get_saldo_fattura` (plpgsql VOLATILE) per ogni documento candidato | Il costo N × letture che la pagina del nucleo rifiuta per lo scadenzario | Si risolve con Q16 (a) |
| S-D11 ✔︎ | Dopo `20261209-08`, fatture e rate hanno una policy `CLIENTE`, movimenti e righe solo `OPERATORE`; i saldi sono INVOKER eseguibili da tutti | Una sessione `CLIENTE` (il portale scadenze è un consumatore previsto, brief incassi §3.3) riceve `saldo = importo` su ogni rata: un numero **falso**, non zero righe | → **Q17** |
| S-D12 ✔︎ | Le pagine dei saldi motivano il «non `STABLE`» con il ramo d'errore che scrive nel registro; ma funzioni `STABLE` che sollevano con `fn_log_and_raise_error` esistono e il nucleo le esegue (`fn_utente_di_sessione`, `fn_resolve_emittente_fiscale_id`) | La regola di volatilità è applicata in due modi opposti. Fatto già provato il 2026-12-06 (giro 3-bis dell'immutabilità): una `STABLE` non impedisce la scrittura della `VOLATILE` che chiama | → **Q18** |
| S-D13 ✔︎ | `sistemazioni.importo` accetta i due segni, ogni lettore usa `abs()`; nessun indice su `fattura_destinazione_id` (FK) | Due scritture per lo stesso atto | **Codice** (minore): `CHECK (importo > 0)`; l'indice, da verificare contro `apply_fk_index_policy` |

### 6.5 Le guide portano le stesse segnalazioni, più tre

La lettura delle guide ha ritrovato dal suo lato S-C6 (S-G1), S-B4 (S-G2), S-B5 (S-G3), S-B6 (S-G4), S-B7 (S-G5),
S-D4 (S-G7), S-B11 (S-G8), S-B2 (S-G10), S-C7 (S-G11) e S-A8 (S-G12). Dove la raccomandazione diverge, la domanda
del §8 porta tutte e due le strade; S-G12 è ritirata. Sono nuove:

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-G6 ✔︎ | `fn_get_or_create` accetta `AUTOMATICA`, ma non scrive `importo_dichiarato`, e il `CHECK` lo pretende: l'`INSERT` fallisce sempre. Accetta `IMPORTATA`, che non ha uscite (D12-f) | Un vocabolario ammesso con una strada impossibile; D12-e vuole l'import come atto unico, che non esiste (D6) | **Codice**: `AUTOMATICA` e `IMPORTATA` rifiutate finché non arriva D6; dentro **Q6** |
| S-G9 ✔︎ | La dichiarazione di `fn_posta_contabile` (righe e totale attesi) è facoltativa: assenti tutte e due, il controllo salta | D13: «chi chiama passa ciò che ha visto» | → **Q13** |
| S-G12 ritirata | Il ramo `num_nulls(soggetto_ruolo_conto_bancario_id) = 1` della policy degli enti è su una colonna `NOT NULL` | **Ritirata il 2026-12-12** (contestazione dell'area A, riletta sul catalogo): il `WITH CHECK` si valuta prima dei vincoli e il guard BEFORE `guard_conto_incasso` lascia passare il conto vuoto, quindi senza il ramo un canale senza conto darebbe l'errore di permesso al posto del 23502. Il ramo fa parlare il `NOT NULL`. Si conferma con un caso eseguito come `zeroerp_app` al giro 5 | Nessuna correzione |

### 6.6 Presidi

I codici che nessun pgTAP asserisce **per codice**: sono provati solo con `throws_ok(…, 'P0001', NULL)` o con la
frase, che passerebbero con un altro errore di dominio. Lo strumento esiste:
`dbops.fn_pgtap_codice_errore`.

* **A**: `E_ENTE_INCASSO_PSP_SOGGETTO_RUOLO_OBBLIGATORIO`, `E_ENTE_INCASSO_PSP_RUOLO_NON_PSP`,
  `E_ENTE_INCASSO_PSP_NON_CENSITO`, `E_ENTE_INCASSO_CONTO_NON_DI_INCASSO`; `E_DATA_ERRATA` di `sepa_mandati`
  senza prova di comportamento.
* **B**: `E_CONTABILE_NON_REGISTRABILE`, `E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE`,
  `E_CONTABILE_CORREZIONE_NON_REGISTRATA`, `E_CONTABILE_GIA_CORRETTA`, `E_CONTABILE_RIAPERTURA_NON_MANUALE`,
  `E_CONTABILE_SISTEMAZIONE_CON_LOTTO`, `E_CONTABILE_DATI_OBBLIGATORI`, `E_CONTABILE_STATO_NON_CONFIGURATO`,
  `E_MOVIMENTO_RIFERIMENTO_INCOERENTE`; `E_CONTABILE_NON_TROVATA` solo dalla check di validazione.
* **C**: `E_RIGA_CONTABILE_RATA_INCOERENTE` (solo frase), `E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO`,
  `E_RIGA_CONTABILE_TRANSIZIONE_NON_AMMESSA` (nessun test del rifiuto: si prova solo il contenuto della matrice),
  `E_RIGA_CONTABILE_SENZA_ABBINAMENTO`; `E_RIGA_CONTABILE_CAPIENZA_SUPERATA` per codice solo nella tardiva.
* **D**: `E_FATTURA_NON_TROVATA`, `E_PAGAMENTI_CHIAMATA_NON_VALIDA`, `E_SISTEMAZIONE_NON_CONFERMABILE`,
  `E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE`, `E_SISTEMAZIONE_DOCUMENTI_INCOERENTI`,
  `E_SISTEMAZIONE_MOTIVO_OBBLIGATORIO`, `E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA`. **Mai asseriti**:
  `E_SISTEMAZIONE_RIPORTO_NON_POSSIBILE`, `E_CONFIG_MANCANTE` nella conferma, `E_SISTEMAZIONE_NON_TROVATA` dalla
  conferma, `E_RATA_NON_TROVATA` su una rata invisibile.

Le regole senza test sono quelle delle segnalazioni di codice: ognuna entra nel giro che la corregge con un caso
**costruito** (regola zero, corollario sui test). Senza segnalazione: il blocco dello spegnimento di canali e centri,
`chk_sepa_mandati_date`, il lucchetto di `codice_interno` sui due cataloghi.

## 7. I metadati

⚠️ Fotografia del 2026-12-12. Che cosa resta, riletto sul catalogo il 2026-12-16, è al §21 del documento vivo.

Stato dei COMMENT al 2026-12-12 (catalogo di dbdev). Si riscrivono interi, secondo `linee-guida-sql.md` §5d, nel
giro dei metadati, dopo i giri di codice.

**Senza COMMENT.** Nessuna funzione, tabella o vista. Colonne: le quattro d'audit su tutte le tabelle;
`sistemazioni.user_esecuzione`; `id`, `stato_da_id`, `stato_a_id`, `attivo` delle due matrici.

**Con marcatori** (nomi di brief, sigle D-n, P-n, Q-n, «lotto N», «§», date): **20 funzioni su 30** (tutte tranne
`fn_annulla_sistemazione`, `fn_posta_contabile`, `fn_posta_riga_tardiva`, i due guard degli enti, i due guard di
sistemazione `atto_terminale` e `transizione`, e tre guard di riga), le tabelle `sistemazioni` e le due matrici, le
tre viste, l'indice `uq_centri_riscossione_compensazione` e 21 colonne. Le più fitte sono `vendite_contabili` (7
colonne), `sistemazioni` (4) e `vendite_contabili_righe` (4). L'elenco si rigenera dal catalogo (`obj_description` e
`col_description` contro le forme dei marcatori) all'inizio del giro dei metadati.

**Dicono il falso.**

| # | Dove | Che cosa |
| --- | --- | --- |
| M1 | `vendite_contabili.codice` | «`VC_` + istante, lo compone il DEFAULT»: è il numero di registro `DIS-…` |
| M2 | `trgfn_vendite_contabili_lotti_guard_sistemazione` | «La distinta di una compensazione è interna, visibile a tutti»; «tutte e tre le destinazioni»: il riporto non genera distinta |
| M3 | `script.fn_scope_ef_whitelist_via_contabile`, `script.fn_check_riga_contabile_eliminabile` | «Serve alle policy dei satelliti», «stessa catena di scope»: nessuno la chiama (S-B13) |
| M4 | `vendite_movimenti.scadenza_id`, `trgfn_vendite_movimenti_sync_contabile_from_riga` | «Lo stesso rifiuto se il chiamante passa una rata diversa»; «un movimento senza riga sbatte sul NOT NULL» (S-B5) |
| M5 | `fn_posta_contabile` | «Porterebbe a `POSTATA` una riga aggiunta nel frattempo» (il rischio vero è S-B3); «la strada dei processi automatici» |
| M6 | `trgfn_vendite_contabili_righe_marca_fondo_eseguito` (COMMENT e corpo) | «Quella tabella non ha RLS»: ce l'ha dal 2026-08-31 (S-C9) |
| M7 | `trgfn_vendite_contabili_righe_guard_rata` | «Il suo movimento è già scritto ed è escluso dal conto»: tace perché `POSTATA` non è postabile |
| M8 | `script.fn_check_riga_contabile_eliminabile_su_distinta` | «La `POSTATA` sta sotto una `CHIUSA` per costruzione» (S-C2) |
| M9 | `trgfn_vendite_contabili_righe_guard_stato_dati`, `vendite_contabili_righe_stati.richiede_abbinamento` | «Quando arriverà `scadenza_id` (slice 2)»: c'è. Il lettore vivo di `richiede_abbinamento` è il guard solo: le altre due funzioni che la nominano lo fanno in un commento |
| M10 | `fn_annulla_sistemazione` (COMMENT e corpo) | Attribuisce al guard di transizione ciò che fa `guard_atto_terminale` |
| M11 | `vw_eccedenze_da_sistemare` | «Un atto confermato sparisce da solo»: la riga sparisce a distinta registrata o fondo eseguito |
| M12 | `sistemazioni.stato` | «Da lì non si torna indietro»: c'è il varco del riporto |
| M13 | `fn_get_saldi_rate`, `fn_get_saldo_rata`, `fn_get_saldo_fattura` | «Σ rate = documento SEMPRE», «non solleva mai» (S-D8, S-D12); «due funzioni a livello di fattura», stantio; «sede del dichiarato» (S-D9) |
| M14 | `transizioni_stati_contabile_riga`, `transizioni_stati_contabile` e i loro `meta` | `ABBINATA → DA_ABBINARE` è spenta; le uscite da `IMPORTATA` non ci sono; «il frontend di pagamenti non esiste» |
| M15 | `sepa_mandati.iban_snapshot`, `anagrafiche.trgfn_sepa_mandati_guard` | «Resta quello con cui il mandato è nato» (S-A12) |
| M16 | `trgfn_vendite_contabili_righe_guard_contenuto` | «Sotto una CHIUSA l'importo resta modificabile»: sotto una registrata ogni `UPDATE` di riga si rifiuta |
| M17 | `vendite.fn_genera_scadenze_fattura` | «Una riga contabile senza rata non incontra nessuna capienza (il guard esce su `scadenza_id IS NULL`)»: dalla `20261214-76` si misura sul documento |

## 8. Le decisioni di Tid

Le domande di modello. Per ognuna la raccomandazione della sessione DB e, dove c'è, la decisione esistente che
tocca. Indicazione di Tid valida per tutte (memoria del progetto): nello sviluppo si sceglie la soluzione migliore,
senza riguardo per i dati, e una rottura del BE è accettabile.

| # | Domanda | Strade | Raccomandazione |
| --- | --- | --- | --- |
| **Q1** ✅ decisa da Tid, 2026-12-13: **(a)** | **La porta.** Chi scrive nelle tabelle di `pagamenti` (S-A2, S-B4, S-B5, S-B6, S-B12, S-B14, S-C1, S-C2, S-C10, S-D3, S-D4)? | (a) il dominio passa **intero** al modello «una scrittura = un verbo» (guida permessi §7.4): le 12 tabelle in sola lettura per l'app; distinta, righe, validazione, annullo, registrazione, correzione, legami, sistemazioni diventano verbi DEFINER col guard in prima riga (`fn_guard_azione` per i gesti di processo, `fn_guard_livello` per crea/modifica); niente `DELETE` di testata, movimento, atto; (b) **a metà**, dichiarato nella guida: subito in sola lettura i fatti e il vocabolario (movimenti, matrici, cataloghi, sistemazioni, legami coi lotti) e verbi per registrare e confermare; testata e righe restano scrivibili, con lucchetti, immutabilità degli stati finali e divieto di `DELETE`; (c) com'è, coi soli guard sulle tabelle | **(a)**, in due giri: prima le tabelle dei fatti e del vocabolario e i due verbi che muovono denaro (la registrazione e la conferma, oggi più deboli delle gemelle); poi testata e righe. È il modello con cui sono nati magazzino e acquisti, e cura alla radice una decina di segnalazioni che (b) e (c) curano una per una. Prima del disegno serve il censimento delle scritture dirette del BE (R-1, §10). ⚠️ Con (a) il perimetro si sposta dalla RLS al verbo (§12.2): coerente con la guida permessi §7.4, ma va scritto come garanzia spostata |
| **Q2** ✅ decisa da Tid, 2026-12-13: **le tre tabelle le scrive solo il SUPER_ADMIN** (§8.2) | Le tre tabelle di sistema nel pannello (S-A1) | (a) escono dal pannello; (b) restano con le sole colonne di presentazione (descrizione, ordine), senza nascita, col primo impianto per colonna; (c) com'è | **(b) per i centri** (un centro neutro nuovo è legittimo, le bandiere restano del seed); **(a) per i due cataloghi di stato**, perché ogni loro colonna la legge il codice. È la decisione Q5/Q22 del magazzino (2026-12-06, 2026-12-10) applicata qui |
| **Q3** ✅ decisa da Tid, 2026-12-13: **(a)** | Spegnere un canale che ha una storia (S-A4) | (a) il canale si **ritira** (`obsoleto_dal`, guida uso-di-obsoleto), e il ritiro chiede nessuna distinta non finale; il guard del PSP conta i canali non ritirati; (b) lo spegnimento conta solo le distinte non finali; (c) com'è, dichiarato | **(a)** per `enti_incasso`: un registro non perde il padre (Q1 del magazzino). Per `centri_riscossione` (c), scritto nella pagina: è un catalogo di sistema |
| **Q4** ✅ decisa da Tid, 2026-12-13: **(b)** | Il canale si sposta su un altro conto o centro (S-A5) | (a) lucchetto su conto e centro; (b) cambio ammesso finché nessuna distinta nomina il canale; (c) cambio ammesso nello stesso emittente | **(b)**: conserva lo spostamento che la guida dei conti ammette e lo chiude dove c'è storia; applica D-T8a-4 al canale |
| **Q5** ✅ decisa da Tid, 2026-12-13: **(a) derivata dal conto, (b) per emittente, (c) nullo fuori da `PSP`** | La forma del canale: (a) la filiale (S-A9); (b) l'unicità del codice (S-A10); (c) il ruolo fuori dal PSP (S-A15) | (a) filiale derivata dal conto, oppure un guard di coerenza, oppure libera e motivata; (b) codice unico per emittente, oppure globale e motivato; (c) ruolo nullo fuori da `PSP` (`CHECK`), oppure libero e motivato | (a) **derivata dal conto** (addendum D5, 2026-08-27: una sede sola); (b) **per emittente** (Q6 del magazzino, deciso); (c) **nullo fuori da `PSP`** |
| **Q6** ✅ decisa da Tid, 2026-12-13: **(a)** | Lo stato di nascita di distinta e riga (S-A11, S-B10, S-G6) | (a) una bandiera `nascita_ammessa` nei due cataloghi (distinta: `BOZZA`, `VALIDATA` solo per `GENERATA`; riga: `DA_ABBINARE`, `ABBINATA`), un guard `BEFORE INSERT`, il controllo di ritiro sugli stati; `AUTOMATICA` e `IMPORTATA` rifiutate finché non arriva l'import (D6); (b) uno stato iniziale per origine; (c) com'è, dichiarato | **(a)**: più stati di nascita sono legittimi (D16), lo stato iniziale unico degli altri domini qui non basta. Con Q1 (a) i verbi lo garantiscono già; la bandiera resta come regola della tabella. Con Q1 (b) o (c) la bandiera e il guard sono l'**unico** presidio, quindi la raccomandazione non cambia |
| **Q7** ✅ decisa da Tid, 2026-12-13: **(b)** | Il mandato SEPA cambia conto (S-A12) | (a) lucchetto: conto diverso, mandato nuovo; (b) lo spostamento è ammesso (l'«amendment» SEPA, stesso UMR) e la storia la tiene lo storico, e la doc smette di promettere l'IBAN della firma; (c) spostamento solo prima dell'attivazione | **(b)**: il rulebook SEPA ammette il cambio di conto con lo stesso UMR. Nessuna funzione scrive il mandato: con (b) basta correggere doc e COMMENT (fatto per la guida dei conti nel giro 0). La scrittura diretta dell'app resta un tema di Q1, non di Q7 |
| **Q8** ✅ decisa da Tid, 2026-12-13: **(d), con (d1)**: una strada nuova, la correzione per riga con storno e correzione, le sospese registrate come incasso da attribuire (§8.3) | La riga registrata in ritardo dopo la correzione (S-B2, S-G10) | (a) la tardiva rifiuta su una distinta già corretta, con un codice suo, e prende il lucchetto sulla testata; (b) la correzione diventa **per riga**: l'unicità passa da «una correzione per distinta» a «una per riga corretta», e una seconda correzione raccoglie le righe registrate dopo; (c) la correzione salta anche le `SOSPESA` e lo dice | **(b)**: una `SOSPESA` registrata in ritardo è un incasso vero, e (a) la costringerebbe su un'altra distinta; con (b) ogni movimento resta correggibile con un atto di segno opposto (D3-d). ⚠️ (b) **revoca** C-4 («una correzione sola», brief incassi); l'area B raccomandava (a) per non toccarla. Decide Tid. Con (b) cambiano anche `uq_vendite_contabili_correzione` e la chiave di riuso di S-B1, che deve escludere **ogni** correzione della distinta, non la sola prima |
| **Q9** ✅ decisa da Tid, 2026-12-13: **(a)** | La data del movimento (S-B15) | (a) il movimento porta il giorno operativo della registrazione anche nel posting; la testata tiene la sua data di lavoro; (b) il posting riscrive la data della testata; (c) com'è, documentato | **(a)**: il movimento è il fatto registrato quel giorno, e la `CHIUSA` resta immutabile (S-B4) |
| **Q10** ✅ decisa da Tid, 2026-12-13: **(a)** | Chiudere senza registrare (S-B7, S-G5) | (a) si chiude solo dentro `fn_posta_contabile` (la transizione `→ CHIUSA` dietro la porta del verbo), che chiude con conferma anche quando non c'è niente da registrare, e `guard_chiusura` pretende `data_conferma` entrando in uno stato finale non annullato; (b) vietare la chiusura senza movimenti; (c) la tardiva lavora anche su una `CHIUSA` senza conferma | **(a)**: è D13 («la chiusura è una conseguenza della registrazione») scritta nel DB; il guard legge le bandiere e non il letterale. ⚠️ (a) presuppone Q1 (a) o (b) (la chiusura dietro la porta del verbo). Con Q1 (c) resta la sola metà del guard: entrare in uno stato finale non annullato pretende `data_conferma`, e `fn_posta_contabile` chiude anche con `NULLA_DA_POSTARE` |
| **Q11** ✅ decisa da Tid, 2026-12-13: **(a)** | La riga in stato finale (S-C2) | (a) una riga `POSTATA` non accetta nessun `UPDATE` (salvo ciò che scrive il posting), come sotto una distinta annullata; (b) si vieta solo lo spostamento fuori da una distinta finale; (c) com'è, dichiarato | **(a)**: la riga finale congela come la distinta finale; sotto una `CHIUSA` le righe non registrate (`SOSPESA`, `SCARTATA`) restano lavorabili. Completa R-16.1 (2026-09-15) |
| **Q12** ✅ decisa da Tid, 2026-12-13: **(a)** | Chi è il cliente della riga (S-C7, S-G11) | (a) il titolare della fattura: guard di coerenza, o cliente derivato dalla fattura quando c'è; (b) il pagatore (l'inferenza di D12-d), scritto come tale | **(a)**: i lettori trattano `vendite_movimenti.billing_account_id` come il cliente del documento; il pagatore, se servirà, è un dato suo. ⚠️ (a) **revoca** la parte di D12-d (brief incassi) che ricava il cliente della riga dal pagatore: va marcata là alla chiusura (§11) |
| **Q13** ✅ decisa da Tid, 2026-12-13: **(a)** | La dichiarazione della registrazione (S-G9) | (a) obbligatoria: righe e totale attesi sempre; (b) facoltativa, scritta come tale | **(a)**: il gesto è irreversibile e il costo è un parametro. D13 diceva «la firma si decide adesso» |
| **Q14** ✅ decisa da Tid, 2026-12-13: **(b), ma dalla rata più vecchia** (non dall'ultima) | Dove va un incasso di verso contrario senza rata (S-D6) | (a) la conferma della sistemazione scrive la rata sulle sue righe, una riga per rata in eccesso; (b) il nucleo imputa il contrario prima alle rate oltre lo zero, dall'ultima, e solo il resto alla prima; (c) com'è, documentato | **(b)**: resta derivato e nessuno scrive. Tocca la regola del nucleo del 2026-09-17 (Q-A/γ) e la **completa** |
| **Q15** ✅ decisa da Tid, 2026-12-13: **(a)** | L'eccedenza del cliente (S-D7) | (a) somma col segno, la posizione netta; (b) due colonne, una per verso; (c) la partizione anche per verso | **(a)**, con (b) accanto se il cruscotto la vuole |
| **Q16** ✅ decisa da Tid, 2026-12-13: **(a)** | Una formula dei saldi (S-D9, S-D10) | (a) un nucleo per documento, per insiemi, che condivide le CTE col nucleo delle rate, da cui leggono `fn_get_saldo_fattura`, la vista delle eccedenze e `fn_saldo_sorgente_fondo`; (b) le copie restano, con un pgTAP di quadratura documento = Σ rate sui casi costruiti (totale zero, nota di credito) | **(a)**: la regola del 2 (AGENTS.md) applicata; chiude anche il costo di S-D10 |
| **Q17** ✅ decisa da Tid, 2026-12-13: **(a)** | I saldi visti da una sessione `CLIENTE` (S-D11) | (a) una policy `CLIENTE` sui movimenti, per billing account della fattura (le righe in lavorazione restano interne); (b) una porta DEFINER filtrata per billing account; (c) saldi negati al cliente (zero righe) | **(a)**: i movimenti sono fatti suoi, e il saldo torna vero. Tocca [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md), archiviato: la policy si scrive **qui**, al giro 4 (Tid, 2026-12-13) |
| **Q18** ✅ decisa da Tid, 2026-12-13: **(b)** | La volatilità dei saldi (S-D12) | (a) la regola «chi può sollevare non è `STABLE`» vale, e le `STABLE` che sollevano diventano `VOLATILE`; (b) non vale: i saldi diventano `STABLE` e le pagine smettono di motivare il contrario | **(b)**: `STABLE` non impedisce la scrittura della funzione `VOLATILE` chiamata (provato il 2026-12-06), quindi il ramo d'errore che scrive non è un argomento; `STABLE` dà al pianificatore il piano migliore per la vista delle eccedenze |
| **Q19** ✅ decisa da Tid, 2026-12-12: **(a)** | La guida `gestione-dei-pagamenti` (§5) | (a) **riscritta** nel giro 0 sull'indice proposto (§9.1), al presente sul codice di oggi, coi difetti in un «⚠️ Che cosa oggi non copre» che si toglie quando il giro che li corregge è applicato; ritoccata a ogni giro; (b) ritoccata ora, riscritta dopo i giri di codice, come la guida del magazzino (Tid, 2026-12-05) | **(a)**: a differenza del magazzino la guida esiste, è dichiarata anche per gli operatori, e oggi dice il falso in 15 sezioni. Il 40% del testo è contratto ricopiato o storia di cantiere, e un ritocco lo lascerebbe |

### 8.1 Le decisioni del 2026-12-13

Tid ha deciso come raccomandato Q1, Q3, Q4, Q5, Q6, Q7, Q9, Q10, Q11, Q12, Q13, Q15, Q16, Q17, Q18. Q14 è (b) con
una variante: l'incasso di verso contrario senza rata si toglie prima dalle rate pagate in eccesso partendo dalla
**più vecchia** (lo stesso verso in cui il nucleo imputa gli incassi senza rata, per scadenza), e solo il resto va
alla prima rata. Su Q2 e Q8 Tid ha chiesto più dettagli, poi ha deciso Q2 (§8.2) e proposto una strada nuova per Q8 (§8.3). Restano da dire la sede della policy di Q17 e l'ordine dei
giri.

Le decisioni che toccano decisioni precedenti, da marcare nel brief incassi alla chiusura (§11): Q12 (a) revoca la
parte di D12-d sul cliente della riga; Q14 completa la regola del nucleo del 2026-09-17 (Q-A/γ); Q11 (a) completa
R-16.1 (2026-09-15).

### 8.2 Q2 — solo il SUPER_ADMIN (Tid, 2026-12-13)

Centri di riscossione e i due cataloghi di stato li scrive solo il SUPER_ADMIN; l'operatore li legge. Il precedente
c'è: profili e override (guida permessi, §«Chi scrive i profili», §«Chi scrive gli override») sono in sola lettura
per l'app e li scrivono verbi che chiedono `fn_guard_super_admin` in prima riga. Il come si decide nel disegno del
giro 5. La proposta della sessione DB: una bandiera su `config.tabelle_gestibili` che fa chiedere a
`config.fn_pannello_scrivi` il SUPER_ADMIN, così si tiene la schermata del pannello e il guard è uno solo, da
riusare per gli altri cataloghi di sistema (`config.termini_pagamento`, §9.2). Il lucchetto di `codice_interno`
resta anche per il SUPER_ADMIN: è la chiave che il codice legge. ⚠️ Una bandiera cambiata dal SUPER_ADMIN cambia il
comportamento anche all'indietro (per esempio `is_fondo_fattura` ricalcola l'incassato già scritto): la pagina lo
dichiara.

### 8.3 Q8 — la strada (d) di Tid (proposta e confermata il 2026-12-13)

**Come l'ha letta la sessione DB.**

1. **Una riga registrata non si modifica mai** (è Q11 (a)).
2. **La correzione è per riga, e porta due movimenti.** La riga da correggere finisce in una distinta nuova, con un
   movimento di storno (segno opposto all'originale) e uno di correzione (quello giusto). Oggi la correzione guidata
   copia i soli storni, in `DA_ABBINARE`, e l'importo giusto lo riscrive l'operatore.
3. **Anche la `SOSPESA` si registra, come incasso non ancora attribuito.** I soldi sono arrivati in banca, quindi
   alla registrazione della distinta diventano un movimento «in sospeso», senza cliente. Quando si scopre di chi
   sono, la riga passa in una distinta nuova con due movimenti: lo storno del sospeso e l'addebito sul cliente
   giusto. È lo stesso gesto della correzione del punto 2.
4. Non resta niente di «non registrato» sotto una `CHIUSA`, e la registrazione tardiva non serve più.

**Che cosa cambia nel modello.** Q8 (d) è un cambio di modello e **revoca** tre decisioni:

* **C-4** (2026-08-28, `work-done/2026/brief-db-posting-e-abbinamento-rata.md`), «una correzione per distinta»: la
  correzione diventa per riga;
* **D20-b** (2026-09-18, brief incassi): la registrazione tardiva per riga (`fn_posta_riga_tardiva`). D20-b scartava
  «ricreare la riga in una distinta di recupero» perché raddoppia l'euro. Con (d) non lo raddoppia, perché la
  distinta nuova porta storno più addebito e il suo totale netto è zero. L'obiezione di allora cade, ed è da scrivere
  là;
* **D3-a** (brief incassi), «registra tutto il pronto, lascia lì il resto»: anche il resto si registra, come sospeso.

**Che cosa il modello oggi non ammette.** `vendite_movimenti.fattura_id` e `billing_account_id` sono `NOT NULL`
(catalogo, 2026-12-13), e `SOSPESA` non è postabile. Un movimento senza cliente richiede una di queste strade:

* (d1) le due colonne diventano nullable per il solo movimento in sospeso, con un `CHECK` sullo stato della riga.
  Saldi e interessi lo escludono da soli, perché non ha fattura. Ma la policy dei movimenti oggi trova l'azienda
  dalla fattura, e qui deve trovarla dalla distinta;
* (d2) un cliente tecnico «incassi da attribuire» per emittente, con una fattura tecnica. Non cambia nessun vincolo,
  ma la fattura tecnica entra in ogni elenco e ogni lettore la deve escludere.

La sessione DB raccomanda (d1): un movimento senza cliente dice il vero, una fattura finta no.

**Confermato da Tid, 2026-12-13.** La lettura dei punti 1-4 è giusta. La strada è **(d1)**. `SCARTATA` («non è
nostra») resta fuori dalla registrazione, ma **va segnalata**: è denaro arrivato che non è un nostro incasso, e
qualcuno deve occuparsene (restituirlo o spiegarlo). La sessione DB propone, da fissare nel disegno del giro 2, che
l'esito della registrazione conti le scartate e che un elenco delle scartate sotto le distinte registrate le mostri
finché qualcuno non le chiude, sulla forma di `vw_eccedenze_da_sistemare`.

**Garanzie ritirate.** (d1) toglie il `NOT NULL` a `vendite_movimenti.fattura_id` e `billing_account_id`. La
proprietà che i lettori davano per scontata è «ogni movimento ha una fattura e un cliente». Il primo elenco dei
lettori DB, preso dalla doc auto-generata, è `fn_get_saldi_rate`, `fn_get_saldo_fattura`, `fn_posta_contabile`,
`fn_posta_riga_tardiva` (si ritira), `trgfn_vendite_movimenti_sync_contabile_from_riga`, `vw_eccedenze_da_sistemare`,
`vw_rate_fuori_capienza`, `vendite.fn_saldo_sorgente_fondo`, più la policy dei movimenti, che trova l'azienda dalla
fattura. Va completato al disegno del giro 2 con `pg_depend`, i corpi (`prosrc`) e i pgTAP, e ognuno riceve l'esito
(si adegua, oppure non ne dipende, e perché). Al team BE/FE va la richiesta «censisci i lettori di
`vendite_movimenti.fattura_id` e `billing_account_id` che contano su un valore sempre presente» (§10).

**Che cosa cambia nei giri.** Il giro 2 porta Q8 (d): la correzione per riga, il movimento in sospeso, il ritiro di
`fn_posta_riga_tardiva` e della sua porta (GUC). S-B2 si chiude per costruzione. Il giro 3 lo segue: Q11 (a), la
riga registrata che non si modifica, è la metà di (d). La guida `gestione-dei-pagamenti` (§«Dopo la
registrazione») e la frase 6 di R-2 («Abbina e registra è la tardiva») cambiano al giro 2.

Senza decisione (correzioni del codice): S-A3, S-A6, S-A7, S-A8, S-A14, S-B1, S-B3, S-B8, S-B9, S-B11,
S-B13, S-B14, S-C1, S-C3, S-C4, S-C5, S-C6 (completa D14-c), S-C8 (P-8, già decisa), S-C9, S-C10, S-D1, S-D2 (dopo
il caso costruito), S-D5, S-D8, S-D13. Solo documentazione: S-A13 (fino al cantiere SDD), S-C11, S-C12.

## 9. I giri — proposta

⚠️ Proposta del censimento, **superata**: l'ordine deciso da Tid il 2026-12-13 è quello del §12.3 (giri 1-3 e giro 5
diversi). Il contenuto per tema resta valido.

| Giro | Contenuto | Perché in quest'ordine |
| --- | --- | --- |
| 0 | **La documentazione**: le 34 pagine del §3 al presente, le quattro pagine nuove, le nove fuori schema riportate alla cornice, la guida (Q19), le tre guide vicine, e in `gestione-dei-pagamenti` la dichiarazione del dominio «a metà» con l'elenco delle tabelle aperte (§7.4), finché Q1 non lo chiude. Un difetto di codice si scrive nella pagina in «⚠️ Che cosa oggi non copre». Nessun changeSet | Le pagine e la guida dicono oggi cose false a chi legge |
| 1 | **La porta** (Q1): sola lettura dei fatti e del vocabolario, i verbi della registrazione e della conferma, S-A2, S-B6, S-B12, S-B13, S-B14, S-D3, S-D4; poi testata e righe sui verbi | Ogni guard dei giri dopo si scrive sapendo chi scrive. Dipende da R-1 (§10) |
| 2 | **La distinta e il registro**: S-B1, S-B3, S-B4, S-B5, S-B7 (Q10), S-B8, S-B9, S-B10 (Q6), S-B11, S-B15 (Q9), S-B2 (Q8), S-G6, S-G9 (Q13) | Difetti del documento da cui passa ogni incasso |
| 3 | **Le righe e la capienza**: S-C1, S-C2 (Q11), S-C3, S-C4, S-C5, S-C6, S-C7 (Q12), S-C8, S-C9, S-C10, S-C11 | Dopo la testata: la riga eredita la sua immutabilità |
| 4 | **I saldi e le sistemazioni**: S-D1, S-D2, S-D5, S-D6 (Q14), S-D7 (Q15), S-D8, S-D9 e S-D10 (Q16), S-D11 (Q17), S-D12 (Q18), S-D13 | Il nucleo unico (Q16) si scrive una volta, dopo che righe e movimenti sono fermi |
| 5 | **Le anagrafiche**: S-A1 (Q2), S-A3, S-A4 (Q3), S-A5 (Q4), S-A6, S-A7, S-A8, Q5, S-A12 (Q7), S-A14 | Indipendenti; i lucchetti nuovi si dichiarano al presidio dell'immutabilità |
| 6 | **I metadati** (§7) | Si riscrivono una volta sola, dopo i giri di codice |

**Garanzie ritirate.** Il censimento non ne ritira nessuna. Il giro 1 ne **aggiunge** molte (sola lettura, verbi), e
qualcuna può fermare un lettore applicativo che oggi scrive direttamente: è R-1. ⚠️ Il giro 1 però **sposta** una
garanzia, e va trattato come un ritiro (rilettura del 2026-12-12, §12.2): il perimetro dell'emittente sulle scritture,
che oggi tengono le policy, dentro un verbo DEFINER lo tiene solo il verbo. Ogni giro che allenta qualcosa (per
esempio Q4 (b), Q7 (b)) avrà la sua sezione «Garanzie ritirate».

### 9.1 La guida riscritta — l'indice proposto (Q19)

Titoli che dicono la regola:

1. Il denaro entra da una distinta e diventa movimento solo registrandola
2. Il centro dice da dove viene il denaro; due centri non sono cassa
3. Il canale dice su quale conto atterra il denaro, e il conto dice di chi è
4. La distinta: tre specie, il codice del registro, bozza → validata → chiusa, validare non è registrare, registrare è irreversibile
5. La riga: metà fatto e metà decisione, il suo percorso, eliminare non è scartare, sotto un'annullata si legge soltanto
6. La rata: l'incasso si aggancia alla rata e il piano non si tocca; la coerenza si rifiuta, la capienza si segnala e si forza; gli incassi senza rata si imputano per scadenza
7. I saldi: tre numeri, una formula (`incassato` non è `saldo`)
8. Dopo la registrazione: si corregge con un atto di segno opposto; chi resta indietro si registra da solo
9. Le eccedenze: un elenco e un registro, le tre strade, la conferma, l'annullo
10. Il fondo fattura visto dagli incassi (soglie e reset restano in Fatturazione, con rimando)
11. Chi vede che cosa, e chi scrive (la porta di Q1)
12. ⛔ Che cosa non si fa

Si **tiene** ciò che racconta il modello: le due domande coerenza e capienza, l'imputazione derivata, `incassato`
contro `saldo`, validare non è registrare, fatti e decisioni nella riga, correzione e tardiva, elenco e registro delle
sistemazioni, il perimetro dal conto, `ESEGUITO` contro `ANNULLATO`. Si **toglie**: ogni «dal <data>», i blocchi
«aggiunta/riscritta», il testo barrato, i racconti di provenienza, i due link ai brief, «Stato al 20-09», le tabelle
di colonne e parametri, «Strategia di ricerca», «Logica di calcolo», gli elenchi di trigger e vincoli (diventano link
alle schede), la sezione Dashboard. La provenienza che serve va nelle «Note di migrazione» delle pagine `manual/`
(il nome vecchio di `guard_sistemazione`, `fondo_source_id` prima nel `meta`, il codice `VC_…` diventato `DIS-`). Il
«Vedi anche» elenca **tutti** gli oggetti del dominio, perché `guide_coinvolte.py` porti alla guida ogni sviluppo.

### 9.2 Il giro 0 — le guide vicine, fatto il 2026-12-12

Corretto sul corpo vivo (`pg_get_functiondef`, catalogo), solo le parti del dominio:

* `termini-di-pagamento`: header allo standard col «Vedi anche» completo (risolutore, generazione delle rate,
  saldo della rata); §5, il totale negativo dà **una rata unica di credito** con l'avviso nel registro della
  fattura; §7 al presente, e il termine nuovo nasce dal pannello; §9 riscritto: l'incasso si aggancia alla rata. Il
  quarto livello del risolutore («unica rata», `TP_1RATA`) è nel corpo: la guida era giusta, la lettura del
  censimento no.
* `fatturazione`: le condizioni della numerazione sono **sette** (la 3 e la 4 col segno, la 7 sul segno contro la
  natura), la nota sulla nota di credito «senza piano rate» riscritta al presente; tre funzioni nel «Vedi anche».
* `numerazione-documenti-e-codici`: la distinta senza «dal 2026-09-15»; detto che per la distinta il controllo
  automatico codice ↔ colonne **non c'è** e che un codice fornito lascia registro e anno vuoti (S-B11); «cinque
  documenti» corretto; il link alla pagina `manual/` sostituito dalla scheda di `fn_get_emittente_distinta`.
* `gestione-conti-bancari` §«I mandati SEPA»: il mandato si sposta di legame e il suo IBAN segue (S-A12), lo
  storico conserva i valori precedenti.

**Fuori perimetro, trovato lavorando** (si dice qui, decide Tid se e dove aprirlo):

* `config.termini_pagamento` è nel pannello con nascita, e tutte le colonne di calcolo (rate, giorni, intervallo,
  fine mese) sono scrivibili anche su un termine già usato da clienti, preventivi e ordini; il lucchetto copre solo
  `codice_interno`. La guida dice «un termine in uso non si modifica»: ora lo dichiara come regola che tiene chi
  lavora, in un «⚠️ Che cosa oggi non copre». È la stessa domanda di Q2, per un catalogo di `config`.
* Il COMMENT di `vendite.fn_genera_scadenze_fattura` si contraddice: dice «base negativa = zero rate» e più avanti
  «una rata», con nomi di brief e date. Va al giro dei metadati di `vendite`.
* `numerazione-documenti-e-codici` non è allo standard nella forma: niente blocco «Vedi anche», un §10 di link ai
  brief, «il perché sta nei brief» nell'header. Non è del dominio: va alla prossima revisione delle guide.

### 9.3 Il giro 0 — la guida riscritta, fatto il 2026-12-12

La guida segue l'indice del §9.1, con poche variazioni di titolo, e ha in più la sezione «Chi vede che cosa, e chi
scrive». Lì il dominio si dichiara «a metà», come chiede la guida dei permessi al §7.4: i verbi con guard sono due,
`fn_posta_riga_tardiva` e `fn_annulla_sistemazione`, e le 12 tabelle aperte all'app sono elencate per nome. Ogni
sezione apre con la regola, segue «Per chi sviluppa» coi link alle schede e, dove serve, «⚠️ Che cosa oggi non
copre»; questi blocchi sono 15 e riportano al presente le segnalazioni del §6. Tolti dalla guida:
* le tabelle di colonne, le firme e gli elenchi di trigger e vincoli, sostituiti dai link alle schede;
* la storia di cantiere, i link ai brief e i dati del DB usati come fatti;
* la Dashboard;
* l'import del flusso descritto come vivo, che ora sta in un «non copre».

**Debito trovato:** la guida `fatturazione` non contiene le soglie del minimo dei fondi. La guida dei pagamenti ci
rimanda insieme alla scheda di `vendite.fatture_fondi_fattura_source`, che oggi è l'unica a portarle. Va aggiunta a
`fatturazione` alla prossima revisione delle guide di `vendite`.

## 10. Ricadute su BE e FE

La sessione DB non legge `backend/` né `frontend/`: ciò che segue è la richiesta, non il censimento.

* **R-1 (subito, serve al disegno del giro 1; la richiesta completa è nel §10.1).** «Censisci i lettori e gli scrittori diretti delle tabelle di
  `pagamenti` (`vendite_contabili`, `vendite_contabili_righe`, `vendite_contabili_lotti`, `vendite_movimenti`,
  `sistemazioni`, i cataloghi e le matrici, `centri_riscossione`, `enti_incasso`, `sepa_mandati`): ogni
  `INSERT/UPDATE/DELETE` che non passa da una funzione DB, con il file e il gesto dell'utente che lo provoca.» I file
  noti dai brief di settembre sono `pagamenti_service` e `pagamenti_repository` (creazione delle righe, righe da rate,
  `run_fan_out`). L'elenco **non** è chiuso: si cerca ovunque. Dal censimento il giro 1 ricava i verbi.
* **Q2**: le colonne del pannello per i tre cataloghi cambiano; i form del pannello le leggono dalla sede unica.
* **Q17**: il portale scadenze, quando nascerà, legge i saldi come cliente.
* **R-2, la verifica delle frasi applicative della guida riscritta** (dopo il giro 0). La guida
  `gestione-dei-pagamenti` dice al presente otto cose del BE/FE che la sessione DB non può verificare: «controllate
  ciascuna sul codice; se una è falsa, correggete la frase nella guida»:
  1. la riga manuale nasce già abbinata; con «non riesco ad associarlo» nasce `DA_ABBINARE`; senza fattura e senza
     quella dichiarazione il salvataggio è spento;
  2. il cestino a video si spegne leggendo la stessa regola del DB (`fn_check_riga_contabile_eliminabile`);
  3. il pulsante «valida» è spento col motivo letto da `fn_check_contabile_validabile`;
  4. il picker delle rate mostra i numeri del nucleo dei saldi;
  5. l'endpoint della registrazione chiede il permesso `registra_distinta`;
  6. «Riprendi» porta una riga scartata a sospesa; «Abbina e registra» è la tardiva;
  7. la «prossima rata» si calcola nel frontend;
  8. lo scadenzario si costruisce su `vw_saldi_rate` più `vw_fatture_scadenze_lista`.

  Dalla guida sono usciti i nomi delle schermate dell'area Incassi, il menu Pagamenti → PSP e «Fondi da decidere»:
  se servono, vanno nella doc del backend o nella guida dei cruscotti.
* **R-3, Q8 (d) (subito, insieme a R-1; la richiesta completa è nel §10.1).** «Censisci i lettori di `vendite_movimenti.fattura_id` e `billing_account_id`
  che contano su un valore sempre presente: dal giro 2 un movimento in sospeso non ha né fattura né cliente.» Con
  lui cambiano il gesto «Abbina e registra» (la tardiva si ritira: la sospesa si attribuisce con una distinta nuova,
  storno più addebito) e la correzione guidata, che diventa per riga e porta anche il movimento giusto. L'elenco dei
  file **non** è chiuso.
* **Codici d'errore nuovi** (giri 2-5): ognuno con la sua chiave i18n, elencati nella richiesta del giro che li crea.

### 10.1 La richiesta al team BE/FE — R-1 e R-3 (2026-12-13)

> **Da:** sessione DB (`dev/db-tid`). **A:** team BE/FE (`dev/backend-tid`). **Quando:** subito, in un passaggio solo.
> **Si risponde:** nel §10.2 di questo brief. **Non si cambia codice:** è un censimento. Le modifiche arrivano dopo,
> con la richiesta di ciascun giro.

**Perché.** Tid ha deciso il 2026-12-13 (§8.1 … §8.3) tre cose che cambiano il modo in cui il backend parla con lo
schema `pagamenti`:

* **Q1 (a), una scrittura = un verbo.** Le 12 tabelle del dominio diventano in sola lettura per l'applicazione. Ogni
  scrittura passa da una funzione DB (`SECURITY DEFINER`) che chiede il permesso nella prima riga. È il modello di
  `magazzino` e `acquisti` (guida permessi §7.4). Un `INSERT`, `UPDATE` o `DELETE` del backend su queste tabelle
  smetterà di funzionare;
* **Q8 (d), una riga registrata non si modifica mai.** La correzione è per riga e porta due movimenti: lo storno e
  quello giusto. Anche le righe `SOSPESA` si registrano, come incasso da attribuire, e si attribuiscono dopo con lo
  stesso gesto. La registrazione tardiva (`fn_posta_riga_tardiva`) si ritira. Le `SCARTATA` restano fuori dalla
  registrazione, ma vengono segnalate;
* **Q8 (d1).** Un movimento da attribuire **non ha fattura né cliente**: `vendite_movimenti.fattura_id` e
  `billing_account_id` non saranno più sempre valorizzati.

Per disegnare i verbi del giro 1 e il movimento in sospeso del giro 2, la sessione DB deve sapere che cosa il backend
fa oggi. La sessione DB non legge `backend/` né `frontend/`: il censimento lo può fare solo il team BE/FE.

**R-1 — chi scrive direttamente nelle tabelle di `pagamenti`.**

Le tabelle sono queste 12, elenco **chiuso** (catalogo, 2026-12-13): `vendite_contabili`,
`vendite_contabili_righe`, `vendite_contabili_lotti`, `vendite_movimenti`, `sistemazioni`, `centri_riscossione`,
`enti_incasso`, `sepa_mandati`, `vendite_contabili_stati`, `vendite_contabili_righe_stati`,
`transizioni_stati_contabile`, `transizioni_stati_contabile_riga`.

Si censisce ogni `INSERT`, `UPDATE` o `DELETE` su una di queste tabelle che **non** passa da una funzione DB: ORM
Django, SQL scritto nel codice, fixture e command compresi. I file noti dai brief di settembre sono
`pagamenti_service` e `pagamenti_repository` (creazione delle righe, righe da rate, `run_fan_out`). L'elenco dei file
**non** è chiuso: si cerca in tutto `backend/`, anche fuori dall'app `pagamenti` (per esempio `vendite`, il pannello
di configurazione, i test che costruiscono i dati).

Per ogni scrittura serve una riga:

| Tabella | Operazione e colonne | File e funzione | Gesto dell'utente o processo che la provoca | Note |
| --- | --- | --- | --- | --- |

Le scritture dei test vanno in un elenco a parte: dicono quali fixture dovranno passare dai verbi o nascere come
proprietario.

**R-3 — chi conta su fattura e cliente sempre presenti nel movimento.**

Si censisce ogni lettura di `pagamenti.vendite_movimenti.fattura_id` o `billing_account_id`, diretta o attraverso una
vista o una funzione che li restituisce, che **conta su un valore sempre presente**: un join interno, un
raggruppamento, un'etichetta a video, un calcolo per cliente, un export. La domanda non è «chi legge la colonna», è
«chi si rompe o sbaglia se la trova vuota». Anche qui l'elenco dei file **non** è chiuso.

Per ogni lettore serve una riga:

| File e funzione | Che cosa legge | Che cosa succede con un movimento senza fattura né cliente | Va adeguato? |
| --- | --- | --- | --- |

«Non va adeguato» si scrive col motivo. Senza motivo è un lettore non censito (AGENTS.md, §«Una garanzia ritirata si
censisce in tutti i lettori»).

**Insieme a R-3, i due gesti che cambiano.** Per ognuno: endpoint, service, schermata e test che lo toccano.

* **«Abbina e registra»**, cioè la registrazione tardiva: si ritira. La riga sospesa si attribuirà con una distinta
  nuova che porta storno e addebito;
* **la correzione guidata** (`fn_crea_distinta_correzione`): diventa per riga e porta anche il movimento giusto.

**Se è ancora aperta, R-2 nello stesso passaggio.** Si verificano le otto frasi applicative della guida (sopra).
La frase 6 («Abbina e registra è la tardiva») cambierà al giro 2: si verifica com'è oggi.

### 10.2 La risposta del team BE/FE (2026-12-13)

> **Da:** team BE/FE (`dev/backend-tid`), 2026-12-13. **A:** sessione DB, per il disegno del giro 1.
> **Come:** ricerca in tutto `backend/` e `frontend/`, test compresi, delle scritture e delle letture per nome di
> tabella (`INSERT`/`UPDATE`/`DELETE`, ORM, helper dinamici), più il codice del repository, dei service e delle view
> letto gesto per gesto. Nessun codice cambiato, salvo una frase della guida (R-2, frase 8) e due commenti del
> frontend (R-2, frase 7).

**R-1 — le scritture dirette.** Il backend scrive direttamente **4 tabelle su 12**, tutte da
`backend/apps/pagamenti/db/pagamenti_repository.py`:

| Tabella | Operazione e colonne | File e funzione | Gesto dell'utente o processo che la provoca | Note |
| --- | --- | --- | --- | --- |
| `vendite_contabili` | nascita con `fn_get_or_create_vendite_contabile`, poi `UPDATE importo_dichiarato` | `pagamenti_service.crea_distinta` → `get_or_create_distinta`, `update_distinta` · `ApiDistinteList` POST | «Apri distinta» | **Due scritture** in un `transaction.atomic()`: il verbo deve prendere il dichiarato come parametro. Origine `MANUALE`, stato `BOZZA` dal service |
| `vendite_contabili` | `UPDATE` di `data_contabile`, `data_registrazione`, `ente_incasso_id`, `importo_dichiarato`, `meta` | `aggiorna_distinta` → `update_distinta` · `ApiDistintaDetail` PATCH | Compilazione della testata | La whitelist è `_COLONNE_DISTINTA_AGGIORNABILI`. Con Q9 (a) va riletto il senso di `data_registrazione`; il canale tocca Q4 |
| `vendite_contabili` | `UPDATE stato_id` verso `VALIDATA`, `BOZZA`, `ANNULLATA` | `cambia_stato_distinta` → `set_stato_distinta` · `ApiDistintaStato` | Valida, riapri, annulla | `CHIUSA` è già esclusa dagli stati richiedibili: coerente con Q10 (a). Le transizioni le giudicano i guard del DB |
| `vendite_contabili_righe` | `INSERT` con i fatti, la destinazione (fattura, cliente, rata, forzatura) e lo stato | `crea_riga` → `create_riga` (`_RIGA_INSERT`) · `ApiDistintaRighe` POST | Nuovo incasso | Lo stato lo sceglie il service: `ABBINATA` con fattura, altrimenti `DA_ABBINARE`. Il cliente, se manca, il service lo ricava dalla fattura (Q12) |
| `vendite_contabili_righe` | `INSERT` ripetuto, un savepoint per riga (`run_fan_out`) | `crea_righe_da_rate` → `create_riga` · `ApiDistintaRigheDaRate` | Righe create dalle rate scelte nel picker | Va bene con un verbo per riga, purché il rifiuto sollevi: il savepoint annulla la sola riga |
| `vendite_contabili_righe` | `UPDATE` di 12 colonne: i fatti, la destinazione, `forzata`, `motivo_forzatura`, `motivo_sospeso`, `meta` | `aggiorna_riga` → `update_riga` · `ApiRigaDetail` PATCH | Modifica della riga | La whitelist è `_COLONNE_RIGA_AGGIORNABILI`. Comprende fattura, cliente e rata, che Q11 (a) congela sulla `POSTATA` |
| `vendite_contabili_righe` | `UPDATE motivo_sospeso`, poi `UPDATE stato_id` | `cambia_stato_riga` → `update_riga`, `set_stato_riga` · `ApiRigaStato` | Sospendi, scarta, riprendi, riporta da abbinare | **Due scritture** quando si sospende: diventano un verbo solo |
| `vendite_contabili_righe` | un `UPDATE` di fattura, cliente, rata, `forzata`, `motivo_forzatura`, stato | `abbina_riga` → `abbina_riga` · `ApiRigaAbbina` | Abbina, con il secondo tempo della forzatura | È già un gesto solo, cioè la forma del verbo |
| `vendite_contabili_righe` | `UPDATE attivo = false` | `elimina_riga` → `disattiva_riga` · `ApiRigaDetail` DELETE | Elimina (cestino) | Nessun `DELETE` fisico |
| `sistemazioni` | `INSERT` di destinazione, importo, fattura d'origine e di destinazione, cliente, emittente, motivo, `meta` | `sistemazioni_service.crea_sistemazione` → `create_sistemazione` · `ApiSistemazioni` POST | Nuovo atto di sistemazione | ⚠️ Vedi la segnalazione 1 qui sotto |
| `enti_incasso` | `INSERT` (`execute_dynamic_insert`) e `UPDATE` di 11 colonne, `attivo` compreso | `enti_incasso_service.crea_ente_incasso`, `aggiorna_ente_incasso` · `ApiEntiIncasso`, `ApiEnteIncassoDetail` | Gestione dei canali | Giro 5 |

Le scritture che passano già da una funzione DB sono:

* `fn_posta_contabile`, `fn_posta_riga_tardiva`, `fn_crea_distinta_correzione` per la registrazione, la tardiva e la
  correzione: chiedono tutte e tre `registra_distinta` all'endpoint;
* `fn_conferma_sistemazione` e `fn_annulla_sistemazione`, i cui endpoint chiedono la sola area.

**Nessuna scrittura diretta** su `vendite_movimenti`, `vendite_contabili_lotti`, `sepa_mandati`, sulle due matrici e
sui due cataloghi. Centri e cataloghi si scrivono dal pannello attraverso `config.fn_pannello_scrivi`, che è
DEFINER: togliere il DML all'app non lo ferma, e Q2 ne cambia la regola. Nessun command né fixture fuori dai test.

**Le scritture dei test**, cioè le fixture che dovranno passare dai verbi o nascere come proprietario. Tutte in
`backend/apps/pagamenti/tests/db/`:

* `test_validata_e_tardiva_db.py`: `INSERT` di righe; `UPDATE vendite_contabili SET origine = 'GENERATA'` (S-B4);
* `test_rate_lista_db.py`: `INSERT` di righe; `UPDATE vendite_contabili` dello stato;
* `test_riga_elimina_e_transizioni_db.py`: `INSERT` di testate e righe; `UPDATE vendite_contabili`.

**R-3 — i lettori di fattura e cliente del movimento.** Nel backend e nel frontend **nessun lettore diretto** di
`pagamenti.vendite_movimenti`: l'unica menzione è un commento in `frontend/src/core/composables/useScadenzeSintesi.js`.
Ogni lettura passa da oggetti DB, quindi il censimento è tutto della sessione DB:

| File e funzione | Che cosa legge | Che cosa succede con un movimento senza fattura né cliente | Va adeguato? |
| --- | --- | --- | --- |
| `pagamenti_repository` (saldi, rate, picker, scadenzario) | `fn_get_saldi_rate`, `fn_get_saldo_fattura`, `fn_get_saldo_rata` | Dipende dal corpo delle funzioni: il backend riceve numeri per fattura o per rata, e un movimento senza fattura non entra in nessuna chiave | No, lato BE: il backend non legge le due colonne. Le funzioni vanno censite dal DB |
| `pagamenti_repository.list_eccedenze`, `list_rate_fuori_capienza` | `vw_eccedenze_da_sistemare`, `vw_rate_fuori_capienza` | Come sopra | No, lato BE: stesso motivo |
| `pagamenti_repository.list_rate_paginata` | `vendite.vw_fatture_scadenze_lista` più `fn_get_saldi_rate` | Come sopra | No, lato BE: stesso motivo |

All'elenco dei lettori DB del §8.3 mancano `fn_get_saldo_rata` e `fn_get_saldo_fattura_contabili`, e va
verificata `vendite.vw_fatture_scadenze_lista`. Il movimento in sospeso porta invece **una lettura nuova**:
l'elenco degli incassi da attribuire e quello delle scartate. Non c'è niente da adeguare, c'è da costruire, con
la richiesta del giro 2.

**I due gesti che cambiano.**

* **«Abbina e registra»** (la tardiva):
  * endpoint `ApiRigaRegistra` (`POST righe/<id>/registra/`), service `registra_riga_tardiva`, repository
    `posta_riga_tardiva`;
  * a video `CodaRigheSearchTable.vue`, `DistintaDrawer.vue`, `useAzioniRigaContabile.js`, `vocabolari.js`, e il
    testo di `ValidaDistintaDialog.vue` («le sospese hanno un futuro: la tardiva»);
  * test in `test_validata_e_tardiva_db.py`.
* **La correzione guidata**:
  * endpoint `ApiDistintaCorreggi` (`POST distinte/<id>/correggi/`), service `correggi_distinta`, repository
    `crea_distinta_correzione`;
  * a video `CorreggiDistintaDialog.vue`.

**R-2 — le otto frasi della guida.**

| # | Frase | Esito |
| --- | --- | --- |
| 1 | La riga manuale nasce abbinata; con «non riesco ad associarlo» nasce `DA_ABBINARE`; senza fattura e senza quella dichiarazione il salvataggio è spento | ✅ vera (`crea_riga`; `DistintaRigaForm.vue`, `canSave`) |
| 2 | Il cestino si spegne con la regola del DB | ✅ vera: `elimina_blocco_*` dalla check, chiamata sulla testata (`_su_distinta`) |
| 3 | «Valida» è spento col motivo di `fn_check_contabile_validabile` | ✅ vera (`can_validare`, `validazione_blocco_*`) |
| 4 | Il picker delle rate mostra i numeri del nucleo | ✅ vera (`GET rate/` → `fn_get_saldi_rate`) |
| 5 | L'endpoint della registrazione chiede `registra_distinta` | ✅ vera; lo chiedono anche la correzione e la tardiva |
| 6 | «Riprendi» porta una scartata a sospesa; «Abbina e registra» è la tardiva | ✅ vera oggi; cambia al giro 2 |
| 7 | La «prossima rata» si calcola nel frontend | ✅ vera (`useScadenzeSintesi`), ma è la prossima **per data**. Il commento in testa al composable diceva il falso («non esiste una FK incasso → scadenza», «il residuo si conosce solo per fattura»), e così il suo rimando in `FatturaDrawer.vue`: **corretti** il 2026-12-13 |
| 8 | Lo scadenzario si costruisce su `vw_saldi_rate` più `vw_fatture_scadenze_lista` | ❌ falsa: legge `vw_fatture_scadenze_lista` e chiede al nucleo `fn_get_saldi_rate` i saldi delle sole rate che filtra. **Corretta nella guida** (§«I saldi», 2026-12-13) |

**Le segnalazioni per il disegno del giro 1.**

1. **Al giro 1 manca un verbo.** Il §12.3 mette `sistemazioni` in sola lettura già al giro 1, ma porta solo i verbi
   di registrazione, conferma e correzione. Il backend crea l'atto con un `INSERT` diretto: senza un verbo «crea
   sistemazione» nello stesso giro, il gesto si rompe.
2. **Chi scrive attraverso le funzioni INVOKER.** R-1 vede le scritture del backend, non quelle delle funzioni DB che
   girano coi privilegi di chi le chiama. Secondo la doc auto-generata:
   * `fn_get_or_create_vendite_contabile` (INVOKER) scrive testata e **legami coi lotti**;
   * `vendite.fn_sync_contabili_fondo_fattura` (INVOKER) scrive le righe e chiama la nascita della distinta del fondo.
     La chiama `fn_ricalcola_totali_fattura`, cioè la pipeline di fatturazione.

   Se il giro 1 mette in sola lettura i legami coi lotti senza rendere DEFINER (o primitive) queste due nello stesso
   giro, si ferma la pipeline dei fondi, anche per il ruolo batch. Il censimento delle scritture va completato per
   ruolo che scrive, non per file.
3. **I gesti a due scritture** (la nascita col dichiarato, la sospensione col motivo) diventano un verbo solo con un
   parametro in più; `run_fan_out` resta compatibile.
4. **Q12 (a).** Oggi backend e frontend mandano `billing_account_id` alla nascita e all'abbinamento, e il backend lo
   ricava dalla fattura quando manca. Il verbo del giro 3 lo deve ricavare lui, o rifiutare un cliente diverso: è
   una ricaduta BE/FE del giro 3.
5. **Q13 (a).** `righe_attese` e `totale_atteso` sono facoltativi nella view (`ApiDistintaRegistra`) e in
   `frontend/src/pagamenti/api/pagamenti.js`. Il giro 2 li rende obbligatori: va nella richiesta di quel giro.
6. **S-B16, l'azione della correzione.** L'endpoint chiede già `registra_distinta`. Se il verbo chiede la stessa
   azione, DB e backend coincidono senza un'azione nuova da seminare.
7. **S-D4, il livello della conferma.** Gli endpoint di conferma e annullo delle sistemazioni chiedono la sola area,
   mentre il DB chiede all'annullo il livello `TUTTO`. Il livello che il giro 1 dà alla conferma si riporta sui due
   endpoint nella richiesta del giro.

**Che cosa ne segue.** Delle tabelle che il giro 1 mette in sola lettura, il backend scrive solo `sistemazioni`
(segnalazione 1). Il giro 2 non ha lettori applicativi da adeguare. Nessuna risposta del BE ferma il disegno del
giro 1.

### 10.3 La risposta riletta dalla sessione DB (2026-12-13)

Riletta sul catalogo di dbdev (corpi in `pg_proc`, `pg_depend`, GRANT, matrice delle righe), come `zeroerp_app`.

**Regge.** Il BE scrive 4 tabelle su 12; `config.fn_pannello_scrivi` è DEFINER, quindi la sola lettura del giro 1
chiude il DML diretto sui cataloghi (S-A2) ma **non** il pannello: S-A1 resta aperta fino al giro 5 (Q2). La
segnalazione 1 (il verbo che crea la sistemazione) è giusta; il verbo ricava emittente e cliente dalla fattura
d'origine, non li riceve (la stessa regola di Q12). La segnalazione 2 è giusta e si restringe: fra le funzioni che
scrivono le 12 tabelle, il solo `INSERT` in `vendite_contabili_lotti` è di `fn_get_or_create_vendite_contabile`, con
`p_lotto_id`, e glielo passa solo `vendite.fn_sync_contabili_fondo_fattura`. `fn_conferma_sistemazione` scrive la
sua distinta da sé (nomina `get_or_create` solo in un commento).

**Da correggere nella risposta.**

* «Anche per il ruolo batch»: `zeroerp_job` oggi non ha DML su nessuna delle 12 tabelle, solo `zeroerp_app` ce l'ha.
  La pipeline dei fondi gira come app; se un job raggiunge `fn_ricalcola_totali_fattura` fallisce già oggi. Si
  verifica nel disegno del giro 1, non è un effetto suo.
* I lettori diretti di `vendite_movimenti` (corpi e `pg_depend`) sono esattamente quelli del §8.3.
  `fn_get_saldo_rata` e `fn_get_saldo_fattura_contabili` non lo leggono, `vendite.vw_fatture_scadenze_lista` non ne
  dipende: entrano nel censimento del giro 2 come lettori indiretti, con l'esito «segue il nucleo».
* «Il giro 2 non ha lettori applicativi da adeguare» vale per R-3; di **gesti** da adeguare ne ha molti (la
  tardiva ritirata, la correzione, Q13, il testo di `ValidaDistintaDialog`, l'esito della registrazione che conta
  sospese e scartate).

**Il BE ritira ciò che passa al DB** (Tid, 2026-12-13: nessun duplicato fra i livelli). Oggi il service decide lo
stato di nascita della riga (`ABBINATA`/`DA_ABBINARE`), ricava il cliente dalla fattura, tiene «motivo solo con
forzatura» (S-C3). Con Q6, Q12 e S-C3 la regola sta nel DB: la richiesta dei giri 2-3 chiede di **toglierle** dal
service, non solo di adeguare la chiamata. Lo stesso per `meta`, oggi nella whitelist del PATCH di testata e riga
(sovrascrive `meta.sistemazione_id`, una delle due strade dall'atto alla sua distinta): il verbo non riceve `meta`
intero.

**Il giro 1 si restringe** (Tid, 2026-12-13: «il percorso migliore»), perché non scriva due volte ciò che il giro 2
riscrive:

* `fn_crea_distinta_correzione` (S-B16) passa al **giro 2**, dove Q8 (d) la riscrive per riga: scrive testata e
  righe, che al giro 1 restano aperte, quindi non serve DEFINER prima;
* la sola lettura di `vendite_contabili_lotti` passa al **giro 2**, col verbo della testata: il legame nasce con
  lei, e `fn_get_or_create_vendite_contabile` non diventa DEFINER due volte;
* `fn_posta_contabile` resta al giro 1 (i movimenti diventano in sola lettura), con la sola porta: DEFINER, guard,
  perimetro; il corpo lo riscrive il giro 2;
* entrano nella sola lettura del giro 1 anche `sepa_mandati` e `centri_riscossione`: nessuno li scrive
  direttamente (§10.2), i centri passano dal pannello. `enti_incasso` resta al giro 5: il BE lo scrive.

**Da censire nel disegno del giro 1, lato DB.** 13 file pgTAP scrivono direttamente le tabelle che il giro 1 chiude
(fra gli altri `test-sistemazioni-giro-completo`, `test-sistemazione-annullo-riporto`,
`test-vendite-movimenti-contabile-riga`, `test-fondo-fattura-eseguito`, `test-centri-riscossione-vincoli-ruolo`):
si rompono quelli che scrivono come `zeroerp_app` e non come proprietario. Le tre fixture Django del §10.2 toccano
testata e righe: arrivano ai giri 2-3.

**Q20 — «Riprendi» sotto una `CHIUSA`** ✅ decisa da Tid, 2026-12-13: **(a)**. Oggi sotto una `CHIUSA` si sospende, si scarta e
si riprende (`SCARTATA → SOSPESA`): nessuna delle tre ha un movimento. Con Q8 (d) la `SOSPESA` registrata ha il suo
movimento in sospeso e la `SCARTATA` no, quindi cambiare idea sposta denaro: una scartata che si scopre nostra chiede
un incasso nuovo; una sospesa registrata che si scopre non nostra chiede lo storno; una sospesa attribuita chiede
storno più addebito (§8.3). Un cambio di stato sul posto lascia un movimento mancante o di troppo. Manca anche lo
stato di una sospesa **registrata**.

* (a) sotto una `CHIUSA` nessuna riga si tocca, in nessuno stato; ogni ripensamento è una distinta nuova che
  richiama la riga originale, con un movimento (incasso), uno storno, o storno più addebito. È il gesto della
  correzione per riga;
* (b) «Riprendi» resta un cambio di stato e il DB crea o storna il movimento in quel momento: è la tardiva ritirata
  da Q8 (d), sotto un altro nome;
* (c) sotto una `CHIUSA` non si riprende niente, si inserisce un incasso nuovo altrove: perde il legame con la riga e
  lascia la scartata aperta nell'elenco per sempre.

Raccomandazione: **(a)**. Un gesto per tre casi, nessun movimento nasce o sparisce da un cambio di stato; estende Q11
(a) da «la `POSTATA` non si modifica» a «nessuna riga sotto una `CHIUSA` si modifica». L'elenco delle scartate (§8.3)
si chiude quando la riga è ripresa da una distinta nuova o segnata come gestita (restituita, spiegata): la forma al
giro 2. Non ferma il giro 1.

**Che cosa cambia con (a), al giro 2.** Cambia il comportamento scritto in
`trgfn_vendite_contabili_righe_guard_distinta_finale` (oggi sotto una `CHIUSA` «sospendere, scartare, riprendere o
correggere il motivo resta possibile»): sotto una `CHIUSA` ogni `UPDATE` di riga si rifiuta, come sotto
un'`ANNULLATA`, salvo ciò che scrive il verbo. È Q11 (a) estesa a ogni stato; la sua sezione «Garanzie ritirate» non
serve, perché la regola stringe. Cambiano con lei la guida `gestione-dei-pagamenti` (§«Dopo la registrazione»), la
frase 6 di R-2 (anche «Riprendi», non solo la tardiva) e, al team BE/FE, i gesti sospendi, scarta e riprendi su una
riga di una distinta chiusa: vanno nella richiesta del giro 2, coi due gesti del §10.2.

## 11. Alla chiusura

⚠️ L'elenco che vale è al §23 del documento vivo.

* La suite pgTAP intera, una volta (AGENTS.md, «I test si lanciano sul blocco di attività»).
* I residui in un brief nuovo in `work-in-progress/`, con un rimando breve nel registro.
* Il [brief del cantiere incassi](../../work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md): le decisioni che questo brief
  completa o revoca (D14-c, R-16.1, la Q-A/γ del nucleo; revocate da Q8 (d): C-4, D20-b, D3-a; da Q12 (a): una parte di D12-d) si marcano là con il rimando. La domanda
  D8 di §4-bis è stantia: la nota di credito ha una rata dal 2026-09-17, i rimborsi esistono dal 2026-08-22. La
  chiude Tid.
* `.codex/PROJECT_CONTEXT.md`: la voce del cantiere si toglie.

## 12. Rilettura critica del brief (2026-12-12)

Riletto da una sessione DB dopo il giro 0, sul repo (commit `654ebda46`) e sul catalogo di dbdev letto come
`zeroerp_app`. Le correzioni di fatto sono già applicate nelle sezioni indicate; le proposte aspettano Tid.

### 12.1 Fatti corretti

* Testata: il giro 0 non era «da committare» (commit `654ebda46`); R-1 aspettava il passo 2 invece di Q1.
* §1, §2, §3, §5 marcati come fotografia di prima del giro 0.
* §2: le pagine fuori schema senza «Ultimo aggiornamento» erano 8 su 9, non 7.
* §0: l'area D del giro 0 ha toccato 12 pagine, non 11 (`trgfn_sistemazioni_guard_transizione`).
* S-A8 e S-C5 riverificate (✔︎): `centro_riscossione_id` è nullable; `guard_rata` non prende lucchetti.
* S-B16 aggiunta: `fn_crea_distinta_correzione` è INVOKER, eseguibile dall'app, senza permesso.
* S-A13 e Q7: «nessuno scrittore» vale per le funzioni, non per il modello (l'app ha DML su `sepa_mandati`).
  Il rinvio dei controlli al cantiere SDD ora dipende da Q1.
* Q12 (a) revoca una parte di D12-d; Q8 (b) cambia anche l'indice delle correzioni e la chiave di S-B1; Q10 (a)
  presuppone Q1 (a) o (b). Scritto nelle righe del §8.

### 12.2 Q1 (a) sposta il perimetro dalla RLS al verbo

Catalogo del 2026-12-12: le 12 tabelle sono di `zeroerp_owner`, nessuna ha `FORCE ROW LEVEL SECURITY`, e
`zeroerp_owner` non ha `BYPASSRLS` ma, come proprietario, alla RLS non è soggetto. Un verbo DEFINER, e ogni trigger
che scatta sotto di lui, legge e scrive **senza policy**. È il modello della guida permessi §7.4 («il perimetro che la
RLS non applica più lo rimette il verbo o il guard di ambito»), già seguito da `fn_posta_riga_tardiva` e
`fn_annulla_sistemazione`. Conseguenze per questo brief:

* ogni verbo del giro 1 rimette il perimetro sull'oggetto padre (`fn_check_user_emittente_scope`), come i due che
  esistono. È una garanzia spostata, e va nella sezione «Garanzie ritirate» del giro 1;
* tre segnalazioni cambiano natura sotto un verbo DEFINER e vanno rilette nel disegno del giro 1, prima di entrare
  nei giri 2-3: **S-C9** (l'`UPDATE` del fondo che sotto RLS scrive zero righe: dentro il verbo le scrive tutte),
  **S-C4** (la riga mista che il nucleo perde sotto RLS: dentro il verbo la vede), **S-B9** (il lotto di un'altra
  azienda: dentro il verbo nessuna policy lo nasconde, il guard è l'unico presidio);
* **S-D11** non cambia: i saldi restano letture INVOKER dell'app, e lì la RLS vale.

### 12.3 L'ordine dei giri — deciso da Tid il 2026-12-13

Nel §9 il giro 1 mette testata e righe sui verbi **prima** di Q6, Q8, Q10, Q11, Q13, che decidono che cosa quei
verbi fanno (stato di nascita, tardiva, chiusura, riga finale, dichiarazione). I verbi si scriverebbero due volte.

| Giro | Contenuto |
| --- | --- |
| 1 | Solo la prima metà: sola lettura di fatti e vocabolario (movimenti, matrici, cataloghi, sistemazioni, legami coi lotti); verbi della registrazione, della conferma e della correzione (S-B16); S-A2, S-B6, S-B12, S-B13, S-B14, S-D3, S-D4. ⚠️ La risposta del BE (§10.2, 2026-12-13) aggiunge il verbo che crea la sistemazione e le due funzioni INVOKER che scrivono testata, righe e legami (`fn_get_or_create_vendite_contabile`, `vendite.fn_sync_contabili_fondo_fattura`). ⚠️ Ristretto il 2026-12-13 (§10.3): la correzione (S-B16) e i legami coi lotti passano al giro 2; entrano `sepa_mandati` e `centri_riscossione`; `fn_posta_contabile` ha la sola porta |
| 2 | La distinta, con il **verbo della testata** scritto qui, sulle risposte a Q6, Q8, Q9, Q10, Q13; dal §10.3 anche la correzione per riga (S-B16), la sola lettura dei legami coi lotti e Q20 |
| 3 | Le righe, con il **verbo delle righe** scritto qui, sulle risposte a Q11 e Q12 |
| 4 | Saldi e sistemazioni, invariato |
| 5 | Le anagrafiche: indipendenti da Q1 salvo S-A2 (già nel giro 1), si possono fare **prima** o in parallelo ai giri 2-4 |
| 6 | I metadati, invariato |

R-1 si chiede subito (§10): serve alla sessione DB per disegnare il giro 1. Il giro 2 porta anche Q8 (d) (§8.3) e
aspetta R-3; il giro 4 porta la policy `CLIENTE` dei movimenti di Q17, che si scrive qui e non nel brief dell'area
clienti (Tid, 2026-12-13).

## 13. Il giro 1 — la porta: disegno e costruzione (2026-12-14) ✅

Via di Tid il 2026-12-14 («iniziamo lo sviluppo»). Il contenuto è il §12.3 ristretto dal §10.3. Guide coinvolte
(`guide_coinvolte.py` sugli oggetti del giro): `gestione-dei-pagamenti` (guida indietro: §«Chi vede che cosa, e chi
scrive» dichiara il dominio «a metà» coi due verbi di oggi, si aggiorna in questo giro), `gestione-conti-bancari` e
`uso-di-obsoleto` (coerenti: il mandato e il suo ritiro non cambiano, cambia solo chi lo può scrivere). Orfano
`script.fn_scope_ef_whitelist_via_contabile`, che questo giro ritira (S-B13).

### 13.1 Che cosa fa

* **Sola lettura per l'app** (`v_tabelle_sola_lettura_app`): `vendite_movimenti`, `sistemazioni`,
  `transizioni_stati_contabile`, `transizioni_stati_contabile_riga`, `vendite_contabili_stati`,
  `vendite_contabili_righe_stati`, `centri_riscossione`, `sepa_mandati`. Scrittori che restano, tutti del
  proprietario: i verbi qui sotto, `fn_posta_riga_tardiva` e `fn_annulla_sistemazione` (già DEFINER),
  `config.fn_pannello_scrivi` (centri e cataloghi, fino a Q2 al giro 5), il seed (matrici, cataloghi), e le due
  fixture DEFINER dei pgTAP (§13.3). ⚠️ I pgTAP girano come **app** (runner di default), non come proprietario:
  dodici file scrivevano direttamente le tabelle chiuse e sono stati adeguati.
* **Senza `DELETE`** (`v_tabelle_senza_delete`): `vendite_contabili` (S-B12). Il BE non cancella testate (§10.2).
* **`fn_posta_contabile` diventa verbo** (S-B6): DEFINER, `fn_guard_azione(utente, 'registra_distinta')` in prima
  riga (la stessa azione dell'endpoint e della tardiva), le GUC delle porte spente all'ingresso, il perimetro sulla
  distinta dopo il lucchetto con la risposta di «non trovata» (`E_CONTABILE_NON_TROVATA`, no-leak). Il corpo
  resta: lo riscrive il giro 2 (Q8 (d), Q9, Q10, Q13).
* **`fn_conferma_sistemazione` diventa verbo** (S-D4): DEFINER, `fn_guard_livello_area(utente, 'pagamenti',
  'TUTTO')`, lo stesso della gemella `fn_annulla_sistemazione`; GUC spente; perimetro sull'atto
  (`E_SISTEMAZIONE_NON_TROVATA`, la risposta di oggi). Il controllo dell'eccedenza resta: lo corregge il giro 4
  (S-D1, S-D2).
* **`fn_crea_sistemazione`, verbo nuovo** (segnalazione 1 del §10.2): DEFINER, stesso guard d'area; riceve fattura
  d'origine, destinazione, importo, fattura di destinazione e motivo. Emittente e cliente li **ricava** dalla
  fattura d'origine (`script.fn_get_fattura_intestazione`), non li riceve: è la regola che `guard_dati` già
  pretende. Niente `meta`. La fattura d'origine fuori perimetro risponde come inesistente
  (`E_FATTURA_NON_TROVATA`). Nasce `BOZZA`; il resto lo dicono i guard della tabella.
* **S-B13**: `script.fn_scope_ef_whitelist_via_contabile` si ritira (nessun chiamante in `pg_depend`, nei corpi,
  nelle policy; solo un commento in un pgTAP).

**Restano fuori, e perché.** S-B14 (l'`EXECUTE` dei building block interni): `fn_get_emittente_distinta` e
`fn_get_contabile_stato_origine` le chiamano trigger e funzioni INVOKER che girano come app, e
`vendite.fn_sync_contabili_fondo_fattura` la chiama `fn_ricalcola_totali_fattura`, INVOKER: revocarle oggi rompe
quei chiamanti. Si revocano al giro in cui il chiamante diventa verbo (giro 2 per la testata, giro 3 per le righe).
S-B16 e i legami coi lotti: giro 2 (§10.3). S-A2 è chiusa per il DML diretto; il pannello resta aperto fino a Q2.

### 13.2 Garanzie spostate

Il perimetro dell'emittente su registrazione e conferma lo tenevano le policy, perché le due funzioni giravano come
app. Da DEFINER lo tiene il verbo (§12.2). I lettori che cambiano risposta sotto il proprietario, dentro i due verbi:

| Lettore | Sotto l'app | Sotto il verbo | Esito |
| --- | --- | --- | --- |
| La lettura della distinta e delle sue righe (`fn_posta_contabile`) | la policy della testata | tutte | il perimetro sulla distinta lo rimette il verbo; le righe seguono la distinta (la policy delle righe ha la distinta come prima strada) |
| `trgfn_vendite_contabili_righe_marca_fondo_eseguito` (S-C9) | l'`UPDATE` del fondo fuori perimetro scrive zero righe | le scrive tutte | **migliora**: il caso silenzioso sparisce dentro il verbo. S-C9 resta per la strada INVOKER fino al giro 3 |
| `fn_get_saldo_fattura` dentro la conferma (S-C4) | perde la riga mista | la vede | **migliora**: l'eccedenza è misurata sul denaro vero |
| `trgfn_vendite_movimenti_sync_contabile_from_riga` | legge la riga sotto policy | la legge comunque | non ne dipende: la riga è già nel perimetro della distinta |
| `script.trgfn_guard_emittente_scope` su righe, movimenti, sistemazioni | GUC dell'utente | GUC dell'utente | non ne dipende: resta la rete sotto il verbo |
| La lettura dell'atto e delle fatture (`fn_conferma_sistemazione`) | la policy di `sistemazioni` e di `fatture` | tutte | il perimetro sull'atto lo rimette il verbo; le fatture sono quelle dell'atto, che `guard_dati` ha già legato al suo emittente |
| Il canale del rimborso (`p_ente_incasso_id`) | la policy dei canali | tutti | non ne dipende: `trgfn_vendite_contabili_emittente` rifiuta un canale incoerente con l'emittente dell'atto |

**Porte «GUC + proprietario».** Dentro un DEFINER `current_user` è il proprietario, quindi una GUC accesa dal
chiamante aprirebbe la porta. La registrazione e la conferma spengono all'ingresso `app.registrazione_tardiva_riga_id`,
`zeroerp.allow_contabile_riga_delete_override`, `zeroerp.maintenance_reset_lotto_draft`, come `fn_annulla_sistemazione`.
`fn_crea_sistemazione` non le spegne: scrive solo `sistemazioni`, e nessun trigger di quella tabella legge una GUC
di porta (censito dal catalogo in `/verifica-db`, 2026-12-14). Se un giro le darà un trigger con porta, il verbo
spegnerà la GUC nello stesso giro.

### 13.3 Le sedi e i presidi

* `20_code/pagamenti`: i tre verbi; `20_code/script`: il ritiro di S-B13.
* Postura, le tre sedi di linee-guida-sql §11.8: un forward `90_end`, il loop `90_end/ci_apply/20260205-41`, il blocco
  in `scripts/sql/provision_zeroerp.sql`; presidio `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql`
  (catalogo e comportamento come app).
* pgTAP dei verbi: il rifiuto senza permesso e fuori perimetro, per codice, in `test-porta-pagamenti-verbi-v1.sql`;
  nello stesso file (12, 13, aggiunti da `/verifica-db` il 2026-12-14) le tre GUC di porta accese dal chiamante
  davanti a una registrazione e a una conferma **riuscite** sono spente dopo. Provato per mutazione sullo scratch:
  senza le righe `set_config` i due casi sono rossi.
* I pgTAP che chiamano la registrazione con un operatore costruito ricevono l'azione `registra_distinta`
  (`dbops.fn_pgtap_concedi_azione`): `vendite/test-nc-rata-unica-v1`, `pagamenti/test-fn-posta-contabile`,
  `test-fn-get-saldi-rate-v1`, `test-righe-contabili-eliminazione-v1`, `test-abbinamento-rata`,
  `test-fn-get-saldo-fattura-tre-numeri`, `test-fn-crea-distinta-correzione`, `test-porta-registrazione-tardiva-v1`
  (qui l'azione si concede per la fixture e si toglie subito con `dbops.fn_pgtap_nega_azione`, perché il caso 4 è
  «senza permesso»). I due della conferma (`giro-completo`, `annullo-riporto`) avevano già il livello.
* **Due fixture DEFINER** per le righe che nessun verbo crea, sullo stampo di `dbops.fn_pgtap_inserisci_veste`
  (cancello dei dati di sviluppo, elenco chiuso delle tabelle, nessun guard di permesso):
  `20_code/dbops/20261213-02` `dbops.fn_pgtap_scrivi_pagamenti(tabella, dati, dove)` (inserisce o modifica, dalla
  primitiva `script.fn_scrivi_riga_da_jsonb`) e `-03` `dbops.fn_pgtap_cancella_pagamenti(tabella, filtro)`
  (`to_jsonb(riga) @> filtro`, filtro vuoto rifiutato). Il guard di perimetro le giudica come ogni scrittura: dentro
  un DEFINER `trgfn_guard_emittente_scope` continua a chiedere il perimetro della sessione. L'`EXECUTE` all'app lo dà
  il loop come a ogni funzione non riservata.
* **I dodici file che scrivevano le tabelle chiuse**, adeguati: gli atti normali nascono dal verbo
  `fn_crea_sistemazione` (`giro-completo`, `annullo-riporto`); le righe a mano (un movimento, un centro, un catalogo
  di riserva, un mandato, un atto che il guard deve rifiutare) e le pulizie passano dalle fixture
  (`anagrafiche/test-conti-bancari-forma-e-legami-v1`, `test-conto-bancario-ritirato-v1`,
  `test-ruoli-impresa-psp-vettore-gestore-v1`, `pagamenti/test-abbinamento-rata` caso 10,
  `test-centri-riscossione-vincoli-ruolo`, `test-enti-incasso-psp`, `test-fn-get-or-create-vendite-contabile`,
  `test-sistemazione-annullo-riporto`, `test-sistemazioni-giro-completo`, `test-sistemazioni-registro`,
  `test-vendite-movimenti-contabile-riga`, `vendite/test-porta-reset-lotto-e-fondo-v1`). In
  `test-vendite-movimenti-contabile-riga` la riga e il suo movimento passano da una a due istruzioni: una riga nata
  nella stessa istruzione la fixture non la vedrebbe. `vendite/test-fondi-fattura` e `test-fondo-fattura-eseguito`
  girano già da proprietario e non cambiano.

### 13.4 La richiesta al team BE/FE del giro 1

* **R-G1-1** `sistemazioni_service.crea_sistemazione` chiama `pagamenti.fn_crea_sistemazione(p_fattura_origine_id,
  p_destinazione, p_importo, p_fattura_destinazione_id, p_motivo)` al posto dell'`INSERT`; emittente, cliente e
  `meta` non si passano più. Se il service ricava emittente e cliente, quel codice si **ritira** (§10.3).
* **R-G1-2** Gli endpoint di creazione, conferma e annullo delle sistemazioni chiedono il livello `TUTTO` sull'area
  `pagamenti`, lo stesso del DB (segnalazione 7 del §10.2): oggi chiedono la sola area.
* **R-G1-3** Nessun cambio di firma per la registrazione; i codici `E_PERMESSO_NEGATO` e `E_CONTABILE_NON_TROVATA`
  esistono già. Le fixture Django che scrivono direttamente le tabelle del giro (nessuna, §10.2) restano come sono.
* **R-G1-4** Censisci i lettori applicativi che contavano sul DML diretto delle otto tabelle (§13.1): dal §10.2 non
  ce ne sono; si conferma all'arrivo del giro.
* **R-G1-5** `backend/apps/pagamenti/tests/db/test_rate_lista_db.py` chiama `pagamenti.fn_posta_contabile` (righe 147
  e 494) con un operatore costruito senza l'azione: riceve `E_PERMESSO_NEGATO`. Il test concede
  `registra_distinta` prima di registrare, come fa già `test_validata_e_tardiva_db.py`
  (`dbops.fn_pgtap_concedi_azione`). Se un test Django ha bisogno di una riga che nessun verbo crea su una delle otto
  tabelle, usa `dbops.fn_pgtap_scrivi_pagamenti` / `dbops.fn_pgtap_cancella_pagamenti`.
* **Chi cambia per primo:** il DB. Fra l'applicazione del giro e R-G1-1, la creazione di un atto dalla maschera
  riceve 42501 (l'`INSERT` diretto non c'è più): è il costo accettato di «rotture BE ok» in sviluppo.

### 13.5 La prova, e ciò che resta a Tid (2026-12-14)

**Provato sullo scratch** (`scripts/prova_changeset.py`, i sette changeSet in testa, `ROLLBACK`, catalogo identico
prima e dopo), che gira **da proprietario**:

* i 19 pgTAP adeguati e `test-porta-pagamenti-verbi-v1` verdi (13/13 dal 2026-12-14, coi due casi delle GUC);
* `test-porta-pagamenti-postura-v1` rosso solo in 5 … 9, gli scritti diretti, rossi per costruzione da proprietario;
  `vendite/test-porta-reset-lotto-e-fondo-v1` rosso solo in 3, 7, 8, e `test-porta-registrazione-tardiva-v1` solo
  in 6, come dichiarano le loro teste; `dbops/test-definer-senza-public-v1` verde;
* `plpgsql_check` pulito sulle cinque funzioni (tolta la variabile mai letta `v_stato_id` di `fn_posta_contabile`,
  che c'era già); i cancelli di forma, letterali, COMMENT, timestamp, preambolo e testo di catalogo verdi.

**Esito (Tid, 2026-12-14):** applicato; i pgTAP del giro verdi **come app**; `/verifica-db` eseguita in una sessione
nuova (le sue correzioni sono nel giro: i casi 12 e 13 di `test-porta-pagamenti-verbi-v1` sulle GUC di porta, e il
censimento delle porte di `sistemazioni` nel §13.2); doc auto-generata rigenerata. Il giro 1 è chiuso lato DB.

**Era a Tid, fatto:** applicare; lanciare **come app** (`testpgtap.sh`) `pagamenti/`, `anagrafiche/test-conti-bancari-*`,
`anagrafiche/test-conto-bancario-ritirato-v1`, `anagrafiche/test-ruoli-impresa-psp-vettore-gestore-v1`,
`vendite/test-nc-rata-unica-v1`, `vendite/test-porta-reset-lotto-e-fondo-v1`, `dbops/test-definer-senza-public-v1`:
il rifiuto 42501 delle fixture che scrivevano come app la prova non lo può vedere. Poi rigenerare la doc
auto-generata: nasce la pagina di `fn_crea_sistemazione` e delle due fixture, sparisce quella di
`fn_scope_ef_whitelist_via_contabile`, di cui è già tolta la pagina `manual/`.

**Doc del giro:** la guida `gestione-dei-pagamenti` (la registrazione chiede il permesso nel DB, i tre verbi delle
sistemazioni, il dominio «a metà» riscritto), `architettura-permessi-e-autorizzazioni` (le due fixture fra quelle
senza guard dichiarate), `pgtap-come-si-scrive-un-test` (le due fixture nella tabella dei builder); le pagine
`manual/` di `fn_posta_contabile`, `fn_conferma_sistemazione`, `sistemazioni`, `vendite_movimenti`,
`vendite_contabili`, `centri_riscossione`, `sepa_mandati`, i due cataloghi e le due matrici; nuova
`fn_crea_sistemazione`.

## 14. Il giro 2 — disegno (2026-12-14)

Via di Tid il 2026-12-14 («ripartiamo con lo sviluppo»). Il contenuto è quello del §12.3 per il giro 2, ritoccato
dal §10.3: la testata sui verbi, Q6, Q8 (d) con (d1), Q9, Q10, Q13, Q20 (a), S-B16, i legami coi lotti in sola
lettura, le revoche di S-B14 dei chiamanti che diventano verbi. Letto sul catalogo di dbdev (corpi in `pg_proc`,
trigger, policy, GRANT), non dagli YAML.

**Guide verificate** (`guide_coinvolte.py` su 22 oggetti del giro, nessun orfano):

| Guida | Esito |
| --- | --- |
| `gestione-dei-pagamenti` (22 oggetti) | **guida indietro**: §«La distinta» (nascita, codice, stati), §«Registrare è irreversibile», §«Dopo la registrazione», §«Chi resta indietro si registra da solo», §«Un dominio a metà» descrivono il codice di oggi coi difetti dichiarati. Si aggiornano nel giro che li corregge, 2a o 2b |
| `numerazione-documenti-e-codici` | coerente: il codice resta del registro dell'azienda; S-B11 lo chiude dal lato di chi scrive, non cambia la regola |
| `architettura-permessi-e-autorizzazioni` | guida indietro, aggiornata nel giro 2a: il sync del fondo fra le primitive DEFINER senza guard (esito scritto da `/verifica-db`, 2026-12-14) |
| `automazione-db`, `presidi-e-registri-del-debito`, `distinta-dei-kit`, `unita-di-misura`, note `magazzino/_documenti-interni` e `_verbi-di-scrittura` | coerenti: citano il registro dei lucchetti come sede, e le sette righe nuove la seguono (codice `CONFLITTO_STATO` che nomina l'entità e dice che cosa fare). Trovate da `/verifica-db` sul perimetro, 2026-12-14 |
| `Messaggi-di-Errore-e-Generazione-Log` | coerente: i codici nuovi seguono il registro |
| `pgtap-come-si-scrive-un-test` | coerente; la tabella dei builder si aggiorna se le fixture del giro 1 si allargano alla testata |

### 14.1 La proposta: il giro 2 in due metà

Il giro 2 tiene insieme due cose di natura diversa. **La testata sui verbi** (2a) non ha domande aperte: applica
decisioni prese. **Q8 (d)** (2b) cambia che cosa produce la registrazione e come si rimedia dopo, e per costruirlo
servono tre risposte di forma (§14.4). Le due metà toccano oggetti quasi disgiunti: 2a la testata, la sua nascita, i
legami coi lotti; 2b la registrazione, il movimento, la correzione. Nessuna delle due scrive due volte una funzione
dell'altra, salvo la **porta** di `fn_crea_distinta_correzione` (§14.2): è il precedente di `fn_posta_contabile`
al giro 1, porta subito e corpo dopo.

**Proposta:** si costruisce e si applica 2a adesso; 2b dopo le risposte del §14.4. Se Tid preferisce un'applicazione
sola, 2a aspetta 2b senza cambiare forma.

### 14.2 Il giro 2a — la testata sui verbi

| # | Che cosa | Segnalazioni |
| --- | --- | --- |
| 1 | `vendite_contabili` e `vendite_contabili_lotti` in **sola lettura** per l'app (`v_tabelle_sola_lettura_app`, le tre sedi di linee-guida-sql §11.8) | Q1, §10.3 |
| 2 | **`fn_apri_distinta`**, verbo nuovo: centro, data contabile, canale, totale dichiarato, azienda (facoltativa). Nasce `MANUALE` in `BOZZA`, sempre: la specie e lo stato non si scelgono. Ritrova quella dell'operatore (D12-a) con la chiave che **esclude** le correzioni e le distinte nate da un atto. Il totale dichiarato entra come parametro: le due scritture del BE diventano una (§10.2) | S-B1, S-B10, Q6 |
| 3 | **`fn_modifica_distinta`**, verbo nuovo: data contabile, data di lavoro (`data_registrazione`, Q9 (a)), canale, totale dichiarato. Niente `meta` (§10.3). Solo dove il contenuto è aperto: la stessa regola che `guard_contenuto` applica alle righe | S-B4 |
| 4 | **`fn_cambia_stato_distinta`**, verbo nuovo: valida, riapri, annulla. `CHIUSA` non si chiede: si chiude registrando (Q10 (a)). Le transizioni le giudicano matrice e guard, come oggi | Q10 |
| 5 | I tre verbi: DEFINER, `fn_guard_livello_area(utente, 'pagamenti', 'TUTTO')` in prima riga, come `fn_crea_sistemazione`; le GUC di porta spente; il perimetro sulla distinta dopo il lucchetto, con la risposta «non trovata» (`E_CONTABILE_NON_TROVATA`) | Q1 |
| 6 | **La testata ferma.** Lucchetti (`dbops.automation_lock_columns`) su `codice`, `registro_id`, `anno`, `emittente_soggetto_ruolo_id`, `origine`, `centro_riscossione_id`, `contabile_corretta_id`. Un guard nuovo: in uno stato finale non si muove niente, e la data contabile non cambia anno (il codice è dell'anno del registro). Dichiarati al presidio dei lucchetti | S-B4, S-B11 |
| 7 | **La nascita.** Bandiera `nascita_ammessa` nel catalogo degli stati della distinta (`BOZZA`, `VALIDATA`) e guard `BEFORE INSERT`: si nasce solo in uno stato che la ammette, e in uno stato registrabile non nasce una manuale (deve validare col gesto). `AUTOMATICA` e `IMPORTATA` rifiutate finché non arriva l'import (D6). La bandiera delle righe va al giro 3, col verbo delle righe | Q6, S-G6 |
| 8 | `fn_get_or_create_vendite_contabile` resta il building block interno della nascita: non più eseguibile dall'app, chiamato solo da proprietari (`fn_apri_distinta`, il sync del fondo) | S-B14 |
| 9 | `vendite.fn_sync_contabili_fondo_fattura` diventa **DEFINER**: scrive testata e legami, che chiudono. Il perimetro sulla fattura figlia (fuori: `E_FATTURA_NON_TROVATA`); l'azienda della distinta è quella della fattura figlia, non della sessione. Nessun guard di permesso: è una conseguenza del ricalcolo della fattura, che ha la sua porta. Si dichiara fra le primitive DEFINER senza guard nella guida permessi | S-B8 |
| 10 | Un guard su `vendite_contabili_lotti`: il lotto è della stessa azienda della distinta, letto fuori RLS | S-B9 |
| 11 | `fn_crea_distinta_correzione`: la sola porta (DEFINER, `fn_guard_azione(utente, 'registra_distinta')`, la stessa dell'endpoint, perimetro, GUC spente). Il corpo lo riscrive 2b | S-B16 |
| 12 | Revoca dell'`EXECUTE` all'app su `fn_get_or_create_vendite_contabile` e `fn_get_emittente_distinta` (ora le chiamano solo proprietari). `fn_get_contabile_stato_origine` resta: la chiamano i guard delle righe, che girano come app fino al giro 3 | S-B14 |

**Garanzie spostate** (da completare nella costruzione, come al §13.2):

* il perimetro sulla testata lo tenevano le policy; dentro i tre verbi e il sync lo rimette il verbo;
* `trgfn_vendite_contabili_righe_guard_contenuto` e `trgfn_vendite_contabili_righe_guard_distinta_finale`
  lasciano passare il proprietario, ma **solo insieme a una GUC** che vale l'id della riga o dell'atto
  (`zeroerp.allow_contabile_riga_delete_override`, `app.registrazione_tardiva_riga_id`): è la porta «GUC +
  proprietario» (letto sui corpi, 2026-12-14). Il sync diventato DEFINER **spegne le due GUC all'ingresso**, come i
  verbi del giro 1, e così i due guard lo giudicano come prima. Esito: non ne dipende, con lo spegnimento;
* il guard di perimetro (`script.trgfn_guard_emittente_scope`) resta la rete sotto i verbi, come al giro 1.

**Al team BE/FE (richiesta di 2a, da scrivere alla costruzione):** la creazione chiama `fn_apri_distinta` col
dichiarato; il PATCH chiama `fn_modifica_distinta` (via `meta` dalla whitelist); il cambio di stato chiama
`fn_cambia_stato_distinta`; gli endpoint chiedono il livello `TUTTO` sull'area; le tre fixture Django di §10.2 che
scrivono la testata passano da `dbops.fn_pgtap_scrivi_pagamenti`.

### 14.3 Il giro 2b — la registrazione e ciò che viene dopo (Q8 (d))

* **La registrazione** (`fn_posta_contabile`, il corpo): le righe abbinate diventano `POSTATA` col movimento sulla
  fattura; le **sospese** diventano movimento da attribuire, senza fattura né cliente (d1); le scartate restano fuori
  e si contano. Chiude **sempre** con la conferma, anche a zero righe (Q10 (a)); entrare in `CHIUSA` pretende la
  conferma (il guard legge le bandiere del catalogo). Il movimento porta il giorno operativo (Q9 (a)). La
  dichiarazione è obbligatoria (Q13 (a)) e conta ciò che diventa movimento. Le righe si bloccano `FOR UPDATE` prima
  dei conteggi (S-B3). L'esito porta le righe da attribuire e le scartate al posto di «saltate».
* **Il movimento** (d1): `fattura_id` e `billing_account_id` nullable, insieme (`num_nulls` 0 o 2), solo su un
  movimento nato da una riga; il mirror copia anche `importo` e scatta su `scadenza_id` (S-B5); il movimento non
  cambia dopo la nascita. La policy trova l'azienda dalla fattura, o dalla distinta quando la fattura non c'è; il
  guard di perimetro idem (oggi esce su una colonna vuota).
* **Q20 (a)**: sotto una `CHIUSA` nessuna riga si tocca. È la bandiera `righe_lavorabili` di `CHIUSA` che diventa
  falsa, più il ritiro della porta della tardiva in `guard_distinta_finale`.
* **Il ripensamento** (S-B16, Q8 (d), Q20 (a)): il gesto unico del §14.4, Q22. `fn_posta_riga_tardiva` e la sua GUC
  si ritirano; `fn_crea_distinta_correzione` si ritira o diventa il gesto nuovo.
* **L'elenco delle scartate** sotto le distinte registrate, sulla forma di `vw_eccedenze_da_sistemare`, e il gesto che
  le chiude (Q24).

**Garanzie ritirate** (d1, §8.3): «ogni movimento ha una fattura e un cliente». Censimento dei lettori DB dal catalogo
(2026-12-14: `prosrc`, `pg_depend` delle viste), esito preliminare:

| Lettore | Esito preliminare |
| --- | --- |
| `fn_get_saldi_rate`, `fn_get_saldo_fattura`, `vendite.fn_saldo_sorgente_fondo` | non ne dipendono se filtrano per fattura o rata (un `NULL` non entra in nessuna chiave): si verifica sul corpo |
| `vw_rate_fuori_capienza`, `vw_eccedenze_da_sistemare` | idem, attraverso il nucleo |
| `fn_get_saldo_rata`, `fn_get_saldo_fattura_contabili`, `vendite.vw_fatture_scadenze_lista` | lettori indiretti (§10.3): seguono il nucleo |
| `trgfn_vendite_movimenti_sync_contabile_from_riga` | **si adegua**: oggi rifiuta la riga senza abbinamento |
| `fn_posta_contabile` | **si adegua**: è il giro |
| `fn_posta_riga_tardiva` | si ritira |
| La policy `rls_vendite_movimenti_ef_whitelist`; `trgfn_guard_emittente_scope('fattura', 'fattura_id')` sui movimenti | **si adeguano**: l'azienda dalla distinta quando la fattura manca; il guard oggi esce su `NULL`, e il movimento da attribuire resterebbe senza perimetro |
| `dbops.fn_pgtap_scrivi_pagamenti`, `fn_pgtap_cancella_pagamenti` | non ne dipendono: scrivono ciò che ricevono |

Il lato applicativo non ha lettori diretti (R-3, §10.2): resta da costruire l'elenco degli incassi da attribuire.

### 14.4 Le domande di forma per 2b

| # | Domanda | Strade | Raccomandazione |
| --- | --- | --- | --- |
| **Q21** ✅ decisa da Tid, 2026-12-14: **(a)** | Dividere il giro 2 in 2a e 2b (§14.1) | (a) sì: 2a si costruisce e si applica ora; (b) sì, ma un'applicazione sola; (c) no, un giro solo | **(a)**: 2a non ha domande aperte, e un giro più piccolo si verifica meglio |
| **Q22** ✅ decisa da Tid, 2026-12-14: **(a)** | **Il ripensamento**: che forma ha il gesto con cui si corregge una riga registrata, si attribuisce una sospesa registrata, si riprende una scartata | (a) **un verbo per righe**, che crea **e registra** in un colpo una distinta `GENERATA` (come quella di un atto): per ogni riga ripensata uno storno, se la riga aveva un movimento, e una riga nuova verso la destinazione scelta (una fattura, «da attribuire», «non è nostra»). Le due righe richiamano l'originale (una colonna, unica per ruolo); `contabile_corretta_id` e il suo indice si ritirano; la correzione dell'intera distinta è lo stesso verbo su tutte le sue righe; (b) come oggi: il verbo prepara una distinta in `BOZZA` e l'operatore la valida e la registra | **(a)**: un ripensamento a metà non esiste, nessuna riga di storno resta modificabile in una bozza, e la riga nuova è una riga come le altre (abbinata, sospesa o scartata) che la registrazione tratta come sempre. Dove serve una revisione, la fa il gesto (che sceglie fattura, rata, forzatura) |
| **Q23** ✅ decisa da Tid, 2026-12-14: **(a)** | **Lo stato della sospesa registrata** | (a) uno stato nuovo della riga, `DA_ATTRIBUIRE`, finale, che la registrazione dà alla sospesa insieme al movimento senza cliente; la fattura provvisoria della sospesa, se c'era, si svuota; (b) la sospesa resta `SOSPESA` e il movimento dice da solo che è da attribuire | **(a)**: lo stato della riga dice che cosa ne è stato, come `POSTATA`. Con (b) una `SOSPESA` vuol dire due cose, prima e dopo la registrazione |
| **Q24** ✅ decisa da Tid, 2026-12-14: **(a)** | **La scartata chiusa** (restituita o spiegata): come esce dall'elenco senza toccare la riga (Q20 (a)) | (a) un verbo che scrive **una volta** sulla riga l'esito, la data e l'autore, con un lucchetto dopo; (b) una tabella a parte, un fatto per scartata | **(a)**: è un fatto della riga, scritto una volta sola; non serve una tabella. È l'unica eccezione a «sotto una `CHIUSA` nessuna riga si tocca», ed è scritta dal verbo |

### 14.5 La costruzione di 2a — il piano dei file

Fissato prima di scrivere (2026-12-14). I numeri li dà `scripts/prossimo_changeset.py` al salvataggio di ogni file.

**Le scelte di forma.**

* **Codici nuovi** (`codici_errore.csv`, `messaggi_errore.csv`): `E_CONTABILE_FINALE_IMMUTABILE` (CONFLITTO_STATO:
  la distinta chiusa o annullata non cambia); `E_CONTABILE_ANNO_IMMUTABILE` (DATO_ERRATO, campo `data_contabile`:
  il codice è dell'anno del registro); `E_CONTABILE_IDENTITA_IMMUTABILE` (CONFLITTO_STATO, i lucchetti di
  centro, azienda, specie, registro, anno, distinta corretta); `E_CONTABILE_NON_MODIFICABILE` (CONFLITTO_STATO:
  `fn_modifica_distinta` fuori dalla bozza); `E_CONTABILE_NASCITA_NON_AMMESSA` e
  `E_CONTABILE_LOTTO_ALTRA_AZIENDA` (TECNICO: li produce solo un chiamante interno rotto, nessun gesto ci arriva).
  `codice` resta su `E_CODICE_NON_MODIFICABILE`, come ogni codice. `CHIUSA` chiesta a `fn_cambia_stato_distinta` è
  `E_PAGAMENTI_CHIAMATA_NON_VALIDA`: il BE non la offre (§10.2).
* **Fasi dei trigger** (linee-guida-trigger): `a05_guard_finale_upd` (nessuna colonna cambia sotto uno stato
  finale, tolte `script.fn_colonne_fuori_confronto`); `a10_guard_anno_upd` (`UPDATE OF data_contabile`, l'anno
  di `data_contabile` è `anno`); `a10_guard_nascita_ins` (bandiera `nascita_ammessa`; uno stato registrabile non
  accoglie la nascita di una manuale; `AUTOMATICA` rifiutata finché non c'è l'import). Su
  `vendite_contabili_lotti`: `a10_guard_emittente_ins_upd`.
* **Lucchetti** dal registro `dbops.automation_lock_columns` (CSV) e il rilancio del runner in `90_end`, come
  `20261213-01` delle anagrafiche.
* **La fixture della distinta.** I pgTAP che scrivono la testata o chiamano `get_or_create` come app sono **28**
  (`grep` su `db/pgtap`, 2026-12-14). La nascita passa da una fixture DEFINER nuova con la firma di
  `fn_get_or_create_vendite_contabile` (cancello dei dati di sviluppo, nessun guard di permesso), così
  l'adeguamento è la sostituzione del nome; le scritture dirette della testata passano da
  `dbops.fn_pgtap_scrivi_pagamenti`, il cui elenco chiuso si allarga a `vendite_contabili` e
  `vendite_contabili_lotti`. I casi che nascevano in uno stato che Q6 rifiuta (una distinta nata `CHIUSA`) si
  riscrivono: costruivano una riga che il modello non ammette (linee-guida-sql §11.14).

**Il piano.**

* [x] `00_schema`: `vendite_contabili_stati.nascita_ammessa`, con il valore dal CSV del catalogo (2026-12-14:
  `00_schema/20261213-04`, CSV del catalogo, mirror `80_data/20260821-30`)
* [x] `20_code`: i tre guard della testata e il guard dei legami, coi montaggi (2026-12-14: `20261213-05` nascita,
  `-06` testata ferma in a05, `-07` anno, `-08` legami; il guard a05 entra nell'elenco chiuso di
  `dbops/test-immutabilita-parla-per-prima-v1`)
* [x] `80_data`: codici e messaggi (id 1669 … 1674); lucchetti nel registro (sette righe); `90_end`: il runner dei
  lucchetti (2026-12-14: `90_end/20261213-17`)
* [x] `20_code`: `fn_get_or_create_vendite_contabile` (chiave di S-B1, origine, interno) (2026-12-14: `20261213-09`
  la chiave di riuso esclude le distinte di correzione e quelle di una sistemazione; «interno» è la revoca in
  `90_end/20261213-18`)
* [x] `20_code`: `fn_apri_distinta`, `fn_modifica_distinta`, `fn_cambia_stato_distinta` (2026-12-14: `20261213-10`,
  `-11`, `-12`)
* [x] `20_code`: `vendite.fn_sync_contabili_fondo_fattura` DEFINER (S-B8, GUC spente, perimetro) (2026-12-14:
  `20_code/vendite/20261213-13`; senza utente di sessione il perimetro risponde `E_FATTURA_NON_TROVATA`, come la
  row security rispondeva al sync INVOKER)
* [x] `20_code`: la porta di `fn_crea_distinta_correzione` (2026-12-14: `20261213-14`)
* [x] `20_code/dbops`: la fixture della distinta; l'elenco di `fn_pgtap_scrivi_pagamenti` (2026-12-14:
  `dbops/20261213-16` `dbops.fn_pgtap_apri_distinta`, `dbops/20261213-15` l'elenco)
* [x] `90_end`: la postura (testata e legami in sola lettura, revoche di S-B14, i verbi per nome), il loop
  `20260205-41`, il provisioning (2026-12-14: `90_end/20261213-18`; la testata esce da `v_tabelle_senza_delete`,
  che torna vuoto)
* [x] pgTAP nuovi: verbi, nascita, testata ferma, anno, lucchetti, legami, S-B1, S-B8, postura (2026-12-14:
  `pagamenti/test-distinta-giro-2a-v1`, 28 casi, 31 dopo `/verifica-db` (§14.8); la postura in `test-porta-pagamenti-postura-v1`, ora 12 casi)
* [x] I pgTAP adeguati; prova sullo scratch (2026-12-14, §14.7)
* [x] Guide e pagine `manual/`; la richiesta al team BE/FE (2026-12-14: `gestione-dei-pagamenti`,
  `architettura-permessi-e-autorizzazioni`, `pgtap-come-si-scrive-un-test`, le pagine dei verbi, dei guard e della
  fixture; la richiesta al §14.6)

### 14.6 La richiesta al team BE/FE del giro 2a

Il percorso intero, dal service al test: l'elenco è chiuso sui file sotto.

* **R-G2a-1** `pagamenti_service.crea_distinta` → `PagamentiRepository.get_or_create_distinta` chiama
  `pagamenti.fn_apri_distinta(p_centro_riscossione_id, p_data_contabile, p_ente_incasso_id, p_importo_dichiarato,
  p_data_registrazione, p_emittente_fiscale_id)`. Specie, stato e `meta` non si passano più: la distinta è `MANUALE`
  e nasce in `BOZZA`. Il totale dichiarato entra nella stessa chiamata, quindi la seconda scrittura
  (`update_distinta` col solo `importo_dichiarato`) e il blocco `transaction.atomic` che le teneva insieme si
  **ritirano**. `fn_get_or_create_vendite_contabile` non è più eseguibile dall'applicazione (42501).
* **R-G2a-2** `pagamenti_service.aggiorna_distinta` → `update_distinta` chiama
  `pagamenti.fn_modifica_distinta(p_contabile_id, p_dati jsonb)` col delta, al posto dell'`UPDATE`. `meta` esce da
  `_COLONNE_DISTINTA_AGGIORNABILI` e dai lettori del PATCH (§10.3); una colonna fuori elenco è `E_CAMPO_NON_AMMESSO`.
  Il verbo ritorna la riga scritta; la distinta fuori perimetro è `E_CONTABILE_NON_TROVATA`, quella non in bozza o
  non manuale `E_CONTABILE_NON_MODIFICABILE`.
* **R-G2a-3** `pagamenti_service.cambia_stato_distinta` → `set_stato_distinta` chiama
  `pagamenti.fn_cambia_stato_distinta(p_contabile_id, p_stato)`, che ritorna `void`: il controllo «zero righe
  toccate» si ritira, perché il verbo o scrive o solleva. `CHIUSA` resta fuori da `STATI_DISTINTA_RICHIEDIBILI` (il
  verbo la rifiuta con `E_PAGAMENTI_CHIAMATA_NON_VALIDA`).
* **R-G2a-4** I tre endpoint (creazione, PATCH, cambio di stato della distinta) chiedono il livello `TUTTO`
  sull'area `pagamenti`, come i verbi. La correzione (`crea_distinta_correzione`) chiede l'azione `registra_distinta`.
* **R-G2a-5** I codici nuovi per la tassonomia: `E_CONTABILE_FINALE_IMMUTABILE`, `E_CONTABILE_IDENTITA_IMMUTABILE`,
  `E_CONTABILE_NON_MODIFICABILE` (CONFLITTO_STATO), `E_CONTABILE_ANNO_IMMUTABILE` (DATO_ERRATO),
  `E_CONTABILE_NASCITA_NON_AMMESSA`, `E_CONTABILE_LOTTO_ALTRA_AZIENDA` (TECNICO). `error_policies_generated.py` si
  rigenera.
  ✅ **Fatta il 2026-12-14** dal team BE/FE, nel rigenero di R-A di
  [brief-db-codici-errore-doppioni-e-orfani](brief-db-codici-errore-doppioni-e-orfani.md) §4.4: le sei classi sono
  nel modulo generato e i sei ripieghi senza segnaposto in `error_messages_fallback.py`.
* **R-G2a-6** I test Django che scrivono la testata da fuori:
  `tests/db/test_rate_lista_db.py` (righe 122, 142, 385, 469, 489, 498), `tests/db/test_validata_e_tardiva_db.py`
  (101, 459), `tests/db/test_riga_elimina_e_transizioni_db.py` (211, l'`EXPLAIN`; 493, 554, 574). Una distinta si
  apre con `dbops.fn_pgtap_apri_distinta` (stessa firma del building block, specie e stato compresi), un ritocco di
  colonna con `dbops.fn_pgtap_scrivi_pagamenti`; un cambio di stato che un operatore fa passa dal verbo. L'`EXPLAIN`
  della riga 211 pianifica una funzione che l'app non esegue più: si porta su `fn_apri_distinta` o si ritira.
* **R-G2a-7** Fuori dal BE: nessun lettore cambia. `vendite_contabili` e `vendite_contabili_lotti` si leggono come
  prima.
* **Chi cambia per primo:** il DB. Fra l'applicazione del giro e R-G2a-1 … 3, la maschera della distinta riceve
  42501 su creazione, modifica e cambio di stato: è il costo accettato di «rotture BE ok» in sviluppo.

Resta aperto, non è di questo giro: il pannello generico scrive ancora `vendite_contabili_stati`, compresa la
colonna nuova `nascita_ammessa` (S-A1, si chiude al giro 5).

### 14.7 La prova sullo scratch, e ciò che resta a Tid (2026-12-14)

* **Il lotto** `00_schema/pagamenti/20261213-04` … `90_end/20261213-18` con `scripts/prova_changeset.py`: passa, e il
  catalogo dopo il `ROLLBACK` è identico. I seed del giro (sei codici, sei messaggi 1669 … 1674, sette righe di
  lucchetto, la bandiera `nascita_ammessa`) sono simulati da uno YAML nello scratchpad: le preCondition di `-17` lo
  scratch le legge prima del lotto, e lì risultano false come atteso.
* **I pgTAP**, col runner proprietario dello scratch: il nuovo (28/28), quelli adeguati e i 12 non toccati che usano
  il sync, il ricalcolo o la correzione sono verdi. I rossi sono tutti **del proprietario per costruzione** (il
  proprietario non riceve 42501 né il filtro della policy): `tardiva` #6, `righe-guard-vista` #2/#4,
  `rls-perimetro` (i nove casi di visibilità), `numerazione` #18/#19, `porta-pagamenti-postura` 5 … 9, 11, 12.
* **I cancelli**: forme, COMMENT al presente, letterali, timestamp, preambolo e testo-catalogo dei pgTAP,
  runOnChange, preCondition dei seed, v1 congelato, DDL dei trigger, GRANT a lotti: passano.
* [x] **Tid**: giro applicato, pgTAP verdi come app (compresi i rossi del proprietario sopra), `/verifica-db`
  eseguita, doc auto-generata rigenerata (2026-12-14).


### 14.8 `/verifica-db` del giro 2a (2026-12-14)

Sessione nuova, sul lavoro non committato; il giro non è applicato né su dbdev né sullo scratch
(`databasechangelog`). Corpi riscritti (`fn_get_or_create_vendite_contabile`, il sync del fondo, la correzione)
confrontati col catalogo: cambiano solo dove il giro lo dice. Censiti: chi aggiorna la testata (solo
`fn_posta_contabile`, che entra in `CHIUSA` da uno stato non finale), i chiamanti dei due building block riservati
(solo funzioni del proprietario e il trigger dell'emittente, che dal 2a gira da proprietario), la catena del ricalcolo
(nessun chiamante DEFINER o job arriva al sync senza utente di sessione), la RLS non forzata sulle tabelle che il guard
dei legami legge.

**Corretto:**

* il COMMENT di `fn_cambia_stato_distinta` (`20261213-12`) e la sua pagina `manual/` dicevano che la matrice rifiuta
  lo stato uguale a quello attuale: non è vero, i tre guard di `UPDATE OF stato_id` tornano subito se lo stato non
  cambia. Ora dicono che chiedere lo stato che la distinta ha già non è un passaggio; il caso 10b lo prova;
* S-B1 provato anche sull'altro ramo: la distinta di un atto di sistemazione nasce `GENERATA` in `BOZZA` senza lotto,
  la stessa chiave di una GENERATA in bozza chiesta al get-or-create. Casi 23b (controllo: senza l'atto la si
  riuserebbe) e 23c (con l'atto non la si riusa). Il caso 23 è verificato non a vuoto con una sonda: la correzione
  coincide con la chiave di riuso in tutto tranne `contabile_corretta_id`. Il test passa da 28 a 31 casi (32 con D-G2a-1);
* censimento saltato: `rls/test-rls-vendite-contabili-lotti` (runner proprietario col `FORCE`) si interrompeva al
  caso 9. Il legame fra la distinta di B e il lotto di A lo ferma ora il guard dei legami, che sotto il `FORCE`
  legge la distinta di B attraverso la policy di A e non la trova. Il caso dice che A non scrive, non più quale
  presidio parla; dal 2a l'app non ha `INSERT` sui legami (postura);
* la guida `gestione-dei-pagamenti`, §«Il codice»: il codice passato a mano lo passa ormai solo una funzione del
  proprietario (le fixture dei test).

**La prova** (lotto `00_schema/20261213-04` … `90_end/20261213-18` con i seed simulati dai CSV, runner proprietario
dello scratch): `test-distinta-giro-2a-v1` 31/31, 32/32 dopo D-G2a-1; verdi senza e con il giro i 13 pgTAP che arrivano alla correzione o
al sync del fondo (`vendite/test-numera-fattura-opz-emessa`, `test-ricalcola-*`, `test-fondo-fattura-eseguito`,
`test-fn-prepare-sdi-payload-v1` …), i tre fuori perimetro che scrivono la testata da proprietario
(`script/test-fn-check-registro-disattivabile-v1`, `vendite/test-fondi-fattura`, `rls/test-rls-vendite-contabili-lotti`)
e 12 degli adeguati. Rossi solo `numerazione` 18/19, del proprietario per costruzione (§14.7). `pre-commit` passa sui
file del perimetro.

**D-G2a-1 — decisa da Tid il 2026-12-14: (a), costruita.** Il sync del fondo spegne le GUC di porta con `set_config(…, true)`, che vale fino
alla fine della **transazione**, non della chiamata. Nei verbi del giro 1 va bene: sono il gesto, chiamati dall'app
in cima alla transazione. Il sync invece è un passaggio interno del ricalcolo: chi accende una GUC, ricalcola una
fattura e poi conta sulla GUC la trova spenta. Oggi questo chiamante non c'è (catalogo, 2026-12-14), ma il modello
non lo esclude: è la stessa trappola che linee-guida-sql §«Una GUC di manutenzione alzata si riabbassa prima di
uscire» descrive per chi la alza. Strade: (a) le tre GUC nella dichiarazione della funzione
(`SET app.registrazione_tardiva_riga_id TO ''` …), che PostgreSQL rimette come erano all'uscita, anche in errore; il
caso 26 si riscrive (le GUC del chiamante tornano com'erano, e la dichiarazione le porta); (b) resta com'è, e si
scrive nel COMMENT che il sync spegne le GUC per il resto della transazione. Raccomandazione: **(a)**.

Costruita nel corpo, non nella dichiarazione: `CREATE FUNCTION … SET` su una GUC personalizzata lo concede solo il
superuser, o un `GRANT SET ON PARAMETER` che nessuna installazione dà al proprietario (provato sullo scratch: «permesso
negato per impostare il parametro»). Il sync salva le tre GUC nel `DECLARE`, le spegne, e le rimette prima del
`RETURN`, la sua sola uscita; in errore le rimette l'annullamento della sottotransazione di chi prende l'errore, o della
transazione. `20_code/vendite/20261213-13`, il COMMENT e la pagina `manual/`. pgTAP: il caso 26 (il chiamante ritrova
le GUC dopo una chiamata riuscita: col codice di prima era rosso) e il 27 (dopo un errore preso: presidio della strada
d'errore, verde anche col codice di prima). Che dentro la chiamata le porte siano chiuse non lo asserisce nessun caso:
lo dice il corpo.

### 14.9 Il giro 2b — disegno di dettaglio (2026-12-14)

Via di Tid il 2026-12-14 («ripartire dal giro 2b»). Letto sul catalogo di dbdev (corpi in `pg_proc`, trigger,
vincoli, policy, matrici), dopo l'applicazione del 2a. Il contenuto è il §14.3 con le forme di Q22 … Q24; dove il
dettaglio lo corregge, lo dice.

**Guide verificate** (`guide_coinvolte.py` sui 20 oggetti del giro):

| Guida | Esito |
| --- | --- |
| `gestione-dei-pagamenti` (19 oggetti) | **guida indietro**, si riscrive in questo giro: §«Registrare è irreversibile» (dichiarazione obbligatoria, chiude sempre, le sospese diventano incasso da attribuire), §«Il percorso della riga» (lo stato `DA_ATTRIBUIRE`), §«Sotto una distinta chiusa le righe rimaste si lavorano» (con Q20 (a) non si lavorano più), §«Dopo la registrazione» (il ripensamento al posto della correzione e della tardiva), §«Chi vede che cosa» (il movimento senza fattura è dell'azienda della distinta), §«Che cosa non si fa», il diagramma degli stati. Nessuna contraddizione: il cambio di modello è Q8 (d), già deciso (§8.3) |
| `fatturazione` (da `/verifica-db`) | **coerente salvo Q27**: la riga del reset dei fondi «la riga sta in una distinta contabile chiusa (denaro mai registrato)» resta vera per la scartata; per la sospesa, che dal 2b si registra da attribuire, è il caso di Q27 (§14.9.10), e si riallinea con la sua decisione |
| `termini-di-pagamento` (da `/verifica-db`) | coerente: nomina `fn_get_saldo_rata` solo nell'header |
| `pgtap-come-si-scrive-un-test` | coerente; cambia solo l'esempio che chiama `fn_posta_contabile` senza dichiarazione |
| Orfano: `vendite.fn_saldo_sorgente_fondo` | dettaglio interno del fondo (il saldo della fattura sorgente): non è un concetto del dominio, non chiede una guida |

#### 14.9.1 Due incastri che il §14.3 non vedeva

1. **`righe_lavorabili` oggi vuol dire anche «annullata».** Tre lettori la leggono così: il guard di validazione
   tratta l'ingresso in uno stato con `righe_lavorabili = false` come un **annullo** (e lo rifiuta su una
   distinta non manuale), la check dell'eliminabilità risponde `DISTINTA_ANNULLATA`, il guard delle righe sotto la
   distinta finale risponde `E_RIGA_CONTABILE_DISTINTA_ANNULLATA`. Con Q20 (a) `CHIUSA` passa a `false`: senza
   altro, ogni registrazione di una distinta generata (fondo, atto, ripensamento) verrebbe rifiutata come annullo.
   **Correzione:** una bandiera nuova, `vendite_contabili_stati.is_registrata` (vera solo su `CHIUSA`), e i tre
   lettori distinguono «registrata» da «annullata» con lei. È la stessa bandiera che serve al guard della chiusura
   (Q10 (a)) al posto del letterale `'CHIUSA'`.
2. **Lo stato `DA_ATTRIBUIRE` nascerebbe senza presidio.** Le righe restano scrivibili dall'app fino al giro 3, e la
   matrice deve contenere `SOSPESA → DA_ATTRIBUIRE` perché la registrazione lo percorra: l'app potrebbe portarci una
   riga senza movimento. È S-C1 (la `POSTATA` senza movimento), che il §9 metteva al giro 3. **Correzione:** S-C1
   entra qui, per i due stati insieme: entrare in uno stato che ha un movimento pretende il movimento attivo della
   riga, coerente (con la fattura se lo stato pretende l'abbinamento, senza altrimenti). Il giro 3 non lo riscrive.

#### 14.9.2 I cataloghi degli stati

| Catalogo | Colonna o riga nuova | Valori |
| --- | --- | --- |
| `vendite_contabili_stati` | `is_registrata` | `true` su `CHIUSA`, `false` sugli altri |
| `vendite_contabili_stati` | `righe_lavorabili` di `CHIUSA` | da `true` a `false` (Q20 (a)) |
| `vendite_contabili_righe_stati` | riga `DA_ATTRIBUIRE` (Q23 (a)) | finale, `lavorata`, non postabile, senza abbinamento |
| `vendite_contabili_righe_stati` | `ha_movimento` | `true` su `POSTATA` e `DA_ATTRIBUIRE`: lo stato si raggiunge solo col movimento della riga |
| `vendite_contabili_righe_stati` | `stato_alla_registrazione_id` (FK sul catalogo stesso) | `ABBINATA → POSTATA`, `SOSPESA → DA_ATTRIBUIRE`, gli altri `NULL` (la `SCARTATA` resta com'è) |
| `transizioni_stati_contabile_riga` | riga nuova | `SOSPESA → DA_ATTRIBUIRE` |

La registrazione legge `stato_alla_registrazione_id` invece dei letterali `POSTATA` e `SOSPESA`; il guard della
chiusura la legge per dire «non resta niente da registrare». ⚠️ La forma della colonna e l'ombra di storico: §14.9.9.

#### 14.9.3 La registrazione (`fn_posta_contabile`)

Il verbo resta la porta (permesso, GUC, perimetro, giro 1); il corpo si divide in **verbo** e **nucleo interno**
`pagamenti.fn_registra_distinta_interna` (non eseguibile dall'app), perché la registrazione la chiede anche il
ripensamento (§14.9.5), che non ha una dichiarazione «vista» da passare: una strada sola per registrare (regola del 2).

* **La dichiarazione è obbligatoria** (Q13 (a)): il verbo rifiuta parametri nulli con
  `E_PAGAMENTI_CHIAMATA_NON_VALIDA`. Che cosa dichiara è **Q26** (§14.9.8); il nucleo la riceve facoltativa, solo per
  il chiamante interno.
* **Le righe si bloccano** `FOR UPDATE` subito dopo la testata, prima di quadratura e conteggi (S-B3).
* **Le sospese:** prima si svuota la loro fattura provvisoria (fattura, cliente, rata), poi nascono i movimenti di
  tutte le righe che hanno uno `stato_alla_registrazione` che ha un movimento (abbinate con la fattura, sospese
  senza), poi le righe passano allo stato di registrazione. L'ordine è quello di oggi: il movimento prima, lo stato
  dopo (il guard di S-C1 lo pretende).
* **Il movimento porta il giorno operativo** (Q9 (a)) in `data_registrazione`; `data_contabile` resta la data della
  distinta, `data_effettiva` la data del pagamento.
* **Chiude sempre** (Q10 (a)), anche a zero movimenti: `data_conferma`, `user_conferma`, `CHIUSA`. L'esito
  `NULLA_DA_POSTARE` resta come esito, ma la distinta è chiusa.
* **L'esito** porta `movimenti_creati`, `righe_postate`, `righe_da_attribuire`, `righe_scartate`,
  `totale_postato`, `totale_da_attribuire`, `esito`; `righe_saltate` si ritira (dopo la registrazione non resta
  niente «indietro»). Cambia la firma: `DROP` e `CREATE`.

**Il guard della chiusura** (`trgfn_vendite_contabili_guard_chiusura`, riscritto sulle bandiere): entrare in uno stato
`is_registrata` pretende `data_conferma` (codice nuovo `E_CONTABILE_CHIUSURA_SENZA_CONFERMA`, TECNICO: ci arriva solo
un chiamante interno rotto) e nessuna riga attiva con uno `stato_alla_registrazione` (il codice di oggi,
`E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE`, con la frase allargata alle sospese).

#### 14.9.4 Il movimento (d1, S-B5)

* `fattura_id` e `billing_account_id` **nullable**; due `CHECK`: `num_nulls(fattura_id, billing_account_id) IN (0, 2)`
  e «senza fattura solo se nato da una riga» (`fattura_id IS NOT NULL OR contabile_riga_id IS NOT NULL`).
* **Il mirror** (`trgfn_vendite_movimenti_sync_contabile_from_riga`) scatta sulla sola nascita e copia anche
  `importo` (S-B5), rifiutando un valore diverso passato da chi scrive. Una riga senza fattura **e** senza cliente dà
  un movimento da attribuire solo se il suo stato porta, alla registrazione, a uno stato senza abbinamento; a metà
  (una delle due) è `E_RIGA_CONTABILE_SENZA_ABBINAMENTO`, come oggi.
* **Il movimento non cambia dopo la nascita e non si cancella:** un guard `a05` su `UPDATE` e `DELETE`, codice nuovo
  `E_MOVIMENTO_IMMUTABILE` (CONFLITTO_STATO). Nessuno scrittore lo tocca (catalogo, 2026-12-14: i soli scrittori sono
  la registrazione, la tardiva che si ritira, le due fixture); nessun pgTAP cancella un movimento dalla fixture.
* **Il perimetro:** la policy trova l'azienda dalla fattura e, quando manca, dalla distinta; il guard di perimetro
  dei movimenti prende la seconda istanza `('contabile', 'contabile_id')`, come le righe, che le hanno tutte e due.

**Garanzie ritirate** — «ogni movimento ha una fattura e un cliente» (§8.3). Il censimento del §14.3, chiuso sui
corpi (2026-12-14):

| Lettore | Esito |
| --- | --- |
| `fn_get_saldi_rate`, `fn_get_saldo_fattura` | non ne dipendono: filtrano `m.fattura_id IN (…)` o `= p_fattura_id`, e un `NULL` non entra |
| `vendite.fn_saldo_sorgente_fondo`, `fn_get_saldo_rata`, `fn_get_saldo_fattura_contabili`, `vendite.vw_fatture_scadenze_lista` | non ne dipendono: leggono il nucleo o le righe, mai le due colonne del movimento |
| `vw_eccedenze_da_sistemare` (`m.fattura_id = f.id`), `vw_rate_fuori_capienza` (`m.scadenza_id = s.id`, `m.fattura_id = s.fattura_id`) | non ne dipendono: entrano per uguaglianza |
| il mirror, `fn_posta_contabile` | si adeguano (sopra) |
| `fn_posta_riga_tardiva` | si ritira |
| la policy dei movimenti, il guard di perimetro | si adeguano (sopra) |
| `dbops.fn_pgtap_scrivi_pagamenti`, `fn_pgtap_cancella_pagamenti` | non ne dipendono: scrivono ciò che ricevono |

Al team BE/FE: «censisci i lettori di `vendite_movimenti.fattura_id` e `billing_account_id` che contano su un valore
sempre presente» (R-3 dice nessuno: si conferma all'arrivo).

#### 14.9.5 Il ripensamento (Q22 (a), S-B16, Q20 (a))

**Il verbo** `pagamenti.fn_ripensa_righe(p_contabile_id, p_ripensamenti jsonb, p_data_contabile, p_motivo)`: DEFINER,
`fn_guard_azione(utente, 'registra_distinta')` (l'azione della correzione di oggi), GUC spente, perimetro sulla
distinta di partenza (`E_CONTABILE_NON_TROVATA`). `p_ripensamenti` è un elenco: per ogni riga, la destinazione
(`FATTURA` con fattura, rata facoltativa e forzatura; `DA_ATTRIBUIRE`; `NON_NOSTRA`). Le righe sono tutte della
stessa distinta: la distinta nuova prende centro, canale e azienda da lei.

* **Si ripensa** una riga attiva sotto una distinta registrata, in uno stato `POSTATA`, `DA_ATTRIBUIRE` o
  `SCARTATA` senza esito (Q24), che non sia già stata ripensata e che non sia uno storno. Il rifiuto è un codice
  solo, `E_RIGA_CONTABILE_NON_RIPENSABILE`, col motivo nel contesto.
* **Che cosa fa**, in una transazione: apre la distinta `GENERATA`, `VALIDATA` (la nascita lo ammette per la
  generata, 2a), con la data contabile del gesto; per ogni riga con un movimento, uno **storno** (stessi fatti,
  importo opposto, stessa fattura, cliente e rata: nasce `ABBINATA`, o `SOSPESA` se l'originale era da attribuire);
  per ogni destinazione una **riga nuova** (`ABBINATA` sulla fattura, il cliente ricavato dalla fattura come in
  `fn_crea_sistemazione`; `SOSPESA` col motivo; `SCARTATA`); poi chiama il nucleo della registrazione. La distinta
  nuova esce `CHIUSA`, col totale netto zero.
* **Il legame:** due colonne sulla riga nuova, `ripensa_riga_id` (FK sulla riga originale) e `ruolo_ripensamento`
  (`STORNO` o `DESTINAZIONE`), tutte e due o nessuna, scritte solo dal proprietario. Uno storno per riga (indice
  unico parziale); la forma per le destinazioni dipende da **Q25** (§14.9.8).
* **Lo storno non chiede la capienza:** `guard_rata` lo lascia passare. È il movimento originale che si toglie, non
  un incasso nuovo, e marcarlo `forzata` lo metterebbe fra le forzature che una persona ha deciso.
* **Si ritirano:** `fn_crea_distinta_correzione`, `contabile_corretta_id` con il suo indice unico, il `CHECK`, il
  lucchetto nel registro e il filtro nella chiave di riuso di `fn_get_or_create_vendite_contabile` (la distinta del
  ripensamento nasce e si chiude nella stessa transazione: nessun get-or-create la vede); `fn_posta_riga_tardiva`, la
  GUC `app.registrazione_tardiva_riga_id` e chi la spegne (la registrazione, la conferma della sistemazione, il sync
  del fondo, che la salva e la rimette dal 2a: si tolgono anche lì, nessuna porta da chiudere); i codici della sola
  tardiva e della correzione, letti a costruzione.
* **Il messaggio della sistemazione** che rifiuta l'annullo di un rimborso o di una compensazione confermati nomina
  oggi «la correzione guidata»: nominerà il ripensamento.

**Q20 (a)** nelle righe: sotto una distinta registrata ogni `UPDATE` di riga si rifiuta, con un codice suo,
`E_RIGA_CONTABILE_DISTINTA_REGISTRATA` («la distinta è registrata: la riga non si modifica, si ripensa»). L'unica
porta è quella di Q24: il proprietario che scrive l'esito su una `SCARTATA` che non lo ha. La porta della tardiva
(la quarta mossa) si ritira.

#### 14.9.6 La scartata chiusa e l'elenco (Q24 (a))

* **Colonne** sulla riga: `esito_scarto` (`RESTITUITA`, `SPIEGATA`), `nota_esito_scarto`, `data_esito_scarto`,
  `user_esito_scarto`; tutte o nessuna (`CHECK`). Scritte una volta, dal verbo.
* **Il verbo** `pagamenti.fn_chiudi_scartata(p_contabile_riga_id, p_esito, p_nota)`: DEFINER, `registra_distinta`,
  GUC spente, perimetro sulla distinta della riga. Solo una `SCARTATA` attiva sotto una distinta registrata, senza
  esito e non ripensata (`E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE`, col motivo).
* **L'elenco** `pagamenti.vw_incassi_da_risolvere` (`security_invoker`, come `vw_eccedenze_da_sistemare`): le righe
  attive sotto una distinta registrata che restano aperte, con la situazione `DA_ATTRIBUIRE` (denaro nostro, di
  cliente ignoto) o `NON_NOSTRO` (scartata senza esito). Ne escono le ripensate, gli storni, le scartate chiuse.
  Una sola vista per le due code, perché il gesto che le chiude è lo stesso (il ripensamento), più la chiusura per
  la scartata.

#### 14.9.7 Che cosa cambia altrove

* `trgfn_vendite_contabili_guard_validazione`: l'annullo è «finale e non registrata», non `righe_lavorabili = false`.
* `script.fn_check_riga_contabile_eliminabile_su_distinta`: `DISTINTA_ANNULLATA` solo sotto un'annullata; sotto una
  registrata parla il ramo `DISTINTA_FINALE`, che c'è già.
* `trgfn_vendite_contabili_righe_guard_distinta_finale`: la quinta mossa distingue registrata e annullata (codici
  diversi), la quarta perde la porta della tardiva, entra la porta di Q24.
* Un guard nuovo sulle righe (S-C1): entrare in uno stato `ha_movimento`, o nascerci, pretende il movimento
  coerente della riga (`E_RIGA_CONTABILE_SENZA_MOVIMENTO`, TECNICO).
* `trgfn_vendite_contabili_righe_guard_rata`: lo storno esce prima della capienza.
* La postura: `fn_ripensa_righe` e `fn_chiudi_scartata` fra i verbi; il nucleo della registrazione fra le riservate;
  i ritiri.
* **pgTAP** (`grep`, 2026-12-14): 12 file chiamano `fn_posta_contabile` e passano la dichiarazione; 6 toccano la
  tardiva, 5 la correzione o `contabile_corretta_id`: si riscrivono sul ripensamento o si ritirano coi loro casi.
  Nuovi: registrazione (sospese, scartate, zero righe, `FOR UPDATE`, dichiarazione), movimento (CHECK, mirror,
  immutabilità, perimetro senza fattura), S-C1, ripensamento (tre destinazioni, storno senza capienza, i rifiuti),
  la scartata chiusa, l'elenco, Q20 (a).

#### 14.9.8 Le domande di forma per Tid

| # | Domanda | Strade | Raccomandazione |
| --- | --- | --- | --- |
| **Q25** ✅ decisa da Tid, 2026-12-14: **(a)** | **Una riga ripensata può andare a più destinazioni?** Un bonifico di 1.000 € registrato da attribuire, che si scopre pagare due fatture (600 e 400) | (a) sì: le destinazioni sono una o più righe, la loro somma è l'importo dell'originale; uno storno solo; la rete è un vincolo di esclusione (`btree_gist`): le righe che ripensano la stessa riga stanno tutte nella stessa distinta; (b) no, una destinazione sola, come dice il testo di Q22 | **(a)**: con (b) quel bonifico non si attribuisce mai a due fatture, neanche in due passi, perché la destinazione a sua volta si ripensa verso una destinazione sola. All'inserimento il caso si risolve già con due righe; dopo la registrazione serve la stessa libertà |
| **Q26** ✅ decisa da Tid, 2026-12-14: **(a)** | **Che cosa dichiara chi registra** (Q13 (a)), ora che anche le sospese diventano movimento | (a) due coppie: righe e totale delle abbinate, righe e totale delle sospese; (b) una coppia su tutto ciò che diventa movimento (il §14.3); (c) una coppia sulle sole abbinate, come oggi | **(a)**: con la quadratura, due coppie fissano la partizione intera (alla fattura, da attribuire, scartate). Con (b) un'abbinata passata a sospesa nel frattempo, o con (c) una sospesa passata a scartata, cambiano dove va il denaro senza che la dichiarazione se ne accorga |

**Decise da Tid il 2026-12-14, Q25 (a) e Q26 (a), con il via alla costruzione.** Range dei changeSet
`20261214-01 … -26`, occupato subito con file segnaposto: l'altra sessione DB parte da `20261214-27`.

#### 14.9.9 Scostamenti dal disegno, trovati costruendo (2026-12-14)

* **`contabile_corretta_id` resta**, come storia delle correzioni fatte prima del 2b: nessuno la scrive più, e il
  COMMENT lo dice (`00_schema/20261214-22`). Toglierla rompe la CI da zero: `90_end/20261213-17` (mergiato) ha per
  `preCondition` le sette righe attive del registro dei lucchetti, compresa la sua, e il runner dei lucchetti rifiuta
  un trigger che il registro non nomina. Restano anche il suo indice unico e il filtro nella chiave di riuso, che
  non fermano niente.
* **Lo stato di registrazione** non è una FK su `id`: il CSV del catalogo delle righe si carica per `codice`, senza
  id. È `codice_interno_alla_registrazione`, FK su `codice_interno`, che prende l'indice unico che gli mancava
  (S-A3, la metà dell'indice).
* **L'ombra di storico** del catalogo delle righe è uno snapshot JSONB: le colonne nuove non la toccano.
* **L'ordine dei parametri di `fn_ripensa_righe`** è `(p_contabile_id, p_ripensamenti, p_motivo, p_data_contabile)`,
  non quello del §14.9.5: un parametro con `DEFAULT` sta in coda, e il motivo è obbligatorio.
* **Il nucleo della registrazione** (`fn_registra_distinta_interna`) è INVOKER e riservato: lo chiamano il verbo
  della registrazione e quello del ripensamento, l'app non lo esegue. La dichiarazione è facoltativa **solo nel
  nucleo** (il ripensamento conta da sé ciò che ha appena scritto); nel verbo le quattro dichiarazioni sono
  obbligatorie, senza `DEFAULT`.
* **L'esito della registrazione** cambia colonne: `movimenti_creati, righe_postate, righe_da_attribuire,
  righe_scartate, totale_postato, totale_da_attribuire, esito`. `righe_saltate` esce.
* **I messaggi** dei sette codici nuovi più `E_CONTABILE_CHIUSURA_SENZA_CONFERMA` hanno gli id `1690 … 1697`. I
  quattro codici della tardiva e della correzione restano nel catalogo come ritirati, con la data.
* **L'elenco `vw_incassi_da_risolvere`** porta, oltre alla riga, la testata che serve a cercarla (codice, emittente,
  centro, ente, data contabile) e la colonna `situazione` (`DA_ATTRIBUIRE`, `NON_NOSTRO`). Per l'app è in sola lettura:
  i default privileges le davano anche la scrittura, che il changeSet le toglie.
* **Una fixture pgTAP nuova**, `dbops.fn_pgtap_registra_distinta(p_contabile_id)` (`20_code/dbops/20261214-24`):
  registra una distinta dichiarando ciò che il nucleo conterebbe, per i test che non provano la dichiarazione. Sostituisce
  la chiamata a un argomento di `fn_posta_contabile` in sei pgTAP.
* **`20261214-25` e `-26`** sono l'elenco riscritto sulle check e la superficie delle azioni per riga (D-G2b-1 (a),
  §14.13); il `-18` passa in `20_code/script` con le due check.
* **`dbops.fn_pgtap_cancella_pagamenti` ammette ancora `vendite_movimenti`.** Resta di proposito: il guard
  d'immutabilità ferma anche lei, e `test-registrazione-presidi-v1` lo prova proprio da lì.
* **⚠️ Un caso deciso da Tid cambia di senso: `vendite/test-fondi-fattura` 14a** (decisione del 2026-08-22). Prima
  portava la distinta del fondo a `CHIUSA` con un `UPDATE` diretto; ora la chiusura senza registrazione non si dà più
  (`E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE`), e il caso registra la distinta col nucleo. Ciò che il caso prova (il fondo
  eseguito non si cancella) resta; cambia la strada per arrivarci. **Tid conferma.**
* **Tre pgTAP ritirati**, coi loro oggetti: `test-posta-riga-tardiva-v1`, `test-porta-registrazione-tardiva-v1`,
  `test-fn-crea-distinta-correzione`. Due nuovi: `test-ripensamento-righe-v1` (27 casi, il 27 da `/verifica-db`) e
  `test-registrazione-presidi-v1` (14).
* **Sette pgTAP che il censimento del §14.9.7 non vedeva.** Il `grep` cercava chi chiama i verbi; questi
  chiudono una distinta a mano, o contano sul catalogo. Li ha trovati la suite intera del dominio col lotto:
  * `test-contabile-guard-chiusura-v1`: la chiusura pretende la conferma, e la sospesa la ferma come l'abbinata;
    il caso «con la sospesa la chiusura passa» si rovescia (plan 8 → 11).
  * `test-stati-contabili-vocabolario` 9-10: `righe_lavorabili` falso anche su `CHIUSA`; il 10, che
    presidiava la differenza fra le due finali, presidia `is_registrata`.
  * `test-transizioni-stati-contabili`: `SOSPESA → DA_ATTRIBUIRE` nella matrice, e la chiusura del caso 8 con
    la conferma.
  * `test-righe-contabili-guard-dati`: il caso 7 asserisce il codice; la distinta si chiude registrandola.
  * `test-righe-guard-distinta-vista-dalla-fattura-v1`: DC si chiude registrandola. Le righe miste nascono
    abbinate, perché una sospesa diventerebbe da attribuire senza fattura e A non la vedrebbe più; i casi 3 e 8
    rispondono `E_RIGA_CONTABILE_DISTINTA_REGISTRATA`.
  * `script/test-rubinetto-primo-motivo-v1`: da 72 a 73 siti sull'helper. Il nucleo ripete la validazione e ne
    solleva il primo motivo.
  * `test-porta-pagamenti-postura-v1` 13: `format()` rende i booleani come `t`/`f`.
* **Le due FK nuove verso padri con `attivo`** (`ripensa_riga_id` e `codice_interno_alla_registrazione`) le
  lega l'automazione ATTIVO nella passata `ci_apply`, come ogni FK: nessuna eccezione. Una riga ripensata non
  si spegne, né uno stato che un altro stato nomina alla registrazione.
  `dbops/test-automazione-attivo-senza-filtro-nome-v1` è verde con la passata simulata nel lotto.

#### 14.9.10 Q27 — l'atto del fondo, quando la sua riga si registra come da attribuire (chiusa, 2026-12-15)

✅ Chiusa da Q28 (a) (Tid, 2026-12-15, §15.5): nessun gesto sospende più la riga di un fondo.

**Il fatto, sul codice del giro.** Due pezzi mettono a posto l'atto del fondo:

* `trgfn_vendite_contabili_righe_marca_fondo_eseguito` porta l'atto a `ESEGUITO` quando la riga nata dal fondo
  entra in `POSTATA`;
* il sync dei fondi non tocca le righe sotto una distinta registrata.

Se la riga del fondo è sospesa quando la distinta si registra, diventa `DA_ATTRIBUIRE`, e l'atto resta
`ASSEGNATO`. Se poi la si ripensa verso la fattura, la destinazione è una riga **nuova**, che non porta il legame
col fondo: l'atto resta `ASSEGNATO` finché un reset non lo porta ad `ANNULLATO` (`test-fondi-fattura` 14a).
Prima del 2b la tardiva registrava **la riga originale**, e l'atto passava a `ESEGUITO`. Il caso esiste solo se
qualcuno sospende la riga di un fondo prima di registrare.

| Strada | Che cosa | Costo |
| --- | --- | --- |
| (a) | La riga di un fondo non si sospende: il fondo è un trasferimento che scrive il sistema, e un dubbio si risolve sull'atto, non sulla riga | Un guard o una riga di matrice sulle righe d'origine fondo; da verificare che nessun gesto oggi la sospenda per un motivo vero |
| (b) | Il ripensamento porta il legame col fondo alla destinazione `FATTURA` sulla stessa fattura, e il trigger la riconosce | Il legame del fondo nel `meta` della riga diventa un contratto del ripensamento |
| (c) | Si accetta: l'atto resta `ASSEGNATO` finché il reset lo annulla | Un fondo il cui denaro è arrivato alla fattura non si dice mai eseguito |

**Raccomandazione: (a)**, da confermare dopo aver letto chi sospende oggi una riga del fondo. Con (a) il caso
non nasce; con (b) il modello porta un'eccezione per il fondo dentro il verbo generale. Non è di questo giro: è
del giro 4, quello delle sistemazioni e dei fondi.

### 14.10 La richiesta al team BE/FE del giro 2b

Il percorso intero, dal service al test. L'elenco è chiuso sui file sotto, presi con `grep` il 2026-12-14. I gesti sono
quelli che il team ha censito al §10.2.

* **R-G2b-1, la registrazione.** `pagamenti_service.registra_distinta` → `PagamentiRepository` (riga ~2337) chiama
  `pagamenti.fn_posta_contabile(p_contabile_id, p_righe_abbinate, p_totale_abbinate, p_righe_sospese,
  p_totale_sospese)`: la dichiarazione ha **due coppie ed è obbligatoria** (Q26 (a)). Il payload passa da
  `righe_attese`/`totale_atteso` facoltativi a quattro campi obbligatori; `views.py` (~623) li dichiara.
  L'esito ha `righe_da_attribuire`, `righe_scartate` e `totale_da_attribuire`, mentre `righe_saltate` esce: si
  adeguano `types.py` (~243), `RegistraDistintaDialog.vue` (che oggi spedisce i due numeri), i test
  `test_pagamenti_service.py` (~322-458) e `test_distinte_api.py` (~290-383). La registrazione **chiude sempre**:
  le sospese diventano incasso da attribuire, l'esito è `POSTATA` o `NULLA_DA_POSTARE`.
* **R-G2b-2, la tardiva si ritira.** `fn_posta_riga_tardiva` non esiste più. Si ritirano l'endpoint
  `ApiRigaRegistra` (`POST righe/<id>/registra/`), il service `registra_riga_tardiva`, il repository
  `posta_riga_tardiva` (con la query a ~538) e, a video, «Abbina e registra» in `CodaRigheSearchTable.vue`,
  `DistintaDrawer.vue`, `useAzioniRigaContabile.js`, `vocabolari.js` e `constants.js`. Il testo di
  `ValidaDistintaDialog.vue` («le sospese hanno un futuro: la tardiva») diventa: le sospese, registrando, diventano
  incasso da attribuire.
* **R-G2b-3, la correzione si ritira.** `fn_crea_distinta_correzione` non esiste più. Si ritirano l'endpoint
  `ApiDistintaCorreggi` (`POST distinte/<id>/correggi/`), il service `correggi_distinta`, il repository
  `crea_distinta_correzione` (~2434) e `CorreggiDistintaDialog.vue`.
* **R-G2b-4, il ripensamento (nuovo).** `pagamenti.fn_ripensa_righe(p_contabile_id, p_ripensamenti jsonb, p_motivo,
  p_data_contabile DEFAULT NULL)` chiede l'azione `registra_distinta`, come la registrazione, e nessun livello
  d'area: l'endpoint chiede la stessa cosa (corretto da `/verifica-db`, §14.12). `p_ripensamenti` è un
  array di `{contabile_riga_id, destinazioni}`, e ogni destinazione è una di queste tre:
  * `{tipo: FATTURA, importo, fattura_id, scadenza_id, forzata, motivo_forzatura}`;
  * `{tipo: DA_ATTRIBUIRE, importo, motivo}`;
  * `{tipo: NON_NOSTRA, importo}`.

  Una riga può andare a più destinazioni (Q25 (a)), e la somma è l'importo della riga. Il verbo ritorna
  `distinta_id, distinta_codice, righe_ripensate, righe_create, movimenti_creati, esito`, con la distinta nuova già
  `CHIUSA`. È il gesto che prende il posto di tardiva e correzione, a video sulla distinta registrata e
  sull'elenco di R-G2b-6.
* **R-G2b-5, la scartata chiusa (nuovo).** `pagamenti.fn_chiudi_scartata(p_contabile_riga_id, p_esito, p_nota
  DEFAULT NULL)`, dove `p_esito` vale `RESTITUITA` o `SPIEGATA`. Stessa azione, nessun livello, ritorna l'id della
  riga, e si scrive una volta sola.
* **R-G2b-6, l'elenco degli incassi da risolvere (nuovo).** `pagamenti.vw_incassi_da_risolvere`, in sola lettura e
  con la RLS di chi legge. Colonne: `contabile_riga_id, contabile_id, contabile_codice, emittente_soggetto_ruolo_id,
  centro_riscossione_id, ente_incasso_id, data_contabile, riferimento_ente, data_pagamento, data_valuta,
  data_operazione, importo, motivo_sospeso, situazione` (`DA_ATTRIBUIRE`, `NON_NOSTRO`),
  `chiusura_scarto_blocco_reason, chiusura_scarto_blocco_reason_key` (D-G2b-1 (a): il motivo per cui lo scarto non si
  chiude; vuote sulla scartata, `NON_SCARTATA` sul denaro da attribuire). Ogni riga dell'elenco si ripensa: «ripensa»
  è sempre acceso. Da qui partono R-G2b-4 e R-G2b-5.
* **R-G2b-7, i gesti sulla riga sotto una `CHIUSA`.** Sospendi, scarta, riprendi e abbina ora rispondono
  `E_RIGA_CONTABILE_DISTINTA_REGISTRATA` (Q20 (a)). Sotto una distinta registrata quei bottoni si spengono, e al loro
  posto c'è «ripensa» (e «chiudi lo scarto» sulla scartata), accesi o spenti dalla superficie di R-G2b-12, non dallo
  stato della riga.
* **R-G2b-8, i codici.** Nuovi, da portare nella tassonomia:
  * `E_CONTABILE_CHIUSURA_SENZA_CONFERMA`, `E_RIGA_CONTABILE_SENZA_MOVIMENTO`, `E_RIGA_CONTABILE_COLONNA_DEL_VERBO`
    (TECNICO);
  * `E_RIGA_CONTABILE_DISTINTA_REGISTRATA`, `E_MOVIMENTO_IMMUTABILE`, `E_RIGA_CONTABILE_NON_RIPENSABILE`,
    `E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE` (CONFLITTO_STATO);
  * `E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA` (DATO_ERRATO).

  Ritirati: `E_CONTABILE_CORREZIONE_NON_REGISTRATA`, `E_CONTABILE_GIA_CORRETTA`, `E_RIGA_CONTABILE_TARDIVA_STATO`,
  `E_RIGA_CONTABILE_TARDIVA_DISTINTA_NON_REGISTRATA`. Cambiano testo `E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE`,
  `E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE` (che ora nomina abbinate o sospese) e `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO`
  («si ripensano le righe»). `error_policies_generated.py` si rigenera, `error_messages_fallback.py` si allinea.
* **R-G2b-9, i test Django.** `tests/db/test_validata_e_tardiva_db.py` prova la tardiva: si ritira o si riscrive sul
  ripensamento. `tests/services/test_validata_e_tardiva.py` fa lo stesso lato service. `tests/db/test_rate_lista_db.py`
  (~147, ~494) chiama `fn_posta_contabile` con un argomento solo: passa la dichiarazione o usa
  `dbops.fn_pgtap_registra_distinta`.
* **R-G2b-10, i lettori del movimento.** Nessuno da adeguare: `fattura_id` e `billing_account_id` di
  `vendite_movimenti` ora possono essere vuoti (il movimento da attribuire), ma il BE e il FE non leggono la tabella
  direttamente (R-3, §10.2).
* **R-G2b-11, `righe_lavorabili` non vuol più dire «annullata»** (da `/verifica-db`, §14.12). Dal giro 2b la
  bandiera è falsa anche su `CHIUSA` (Q20 (a)): l'annullata è `righe_lavorabili` falsa **e** `is_registrata` falsa,
  la registrata è `is_registrata` vera. Censisci i lettori di `righe_lavorabili` (`stato_righe_lavorabili`,
  `contabile_righe_lavorabili`) che contano su «falsa = annullata». Già noti, presi con `grep` il 2026-12-14:
  `DistintaDrawer.vue` (~157 e ~635: il riquadro «annullata», che comparirebbe su ogni distinta registrata; ~398),
  `CodaRigheSearchTable.vue` (~116), `useAzioniRigaContabile.js` (~178), `pagamenti_repository.py` (~164, ~430, e il
  filtro delle code a ~1786), `types.py` (~45, ~195), `tests/db/test_validata_e_tardiva_db.py` (~419). Dove serve
  distinguere le due finali, il repository espone anche `is_registrata` del catalogo degli stati. Le descrizioni di
  `E_RIGA_CONTABILE_DISTINTA_ANNULLATA` e `E_RIGA_CONTABILE_DISTINTA_FINALE` sono cambiate nel catalogo:
  `error_policies_generated.py` si rigenera (come R-G2b-8).
* **R-G2b-12, la superficie delle azioni per riga (nuovo, D-G2b-1 (a), §14.13).**
  `pagamenti.vw_vendite_contabili_righe_azioni`, in sola lettura e con la RLS di chi legge: `contabile_riga_id,
  contabile_id, ripensamento_blocco_reason, ripensamento_blocco_reason_key, chiusura_scarto_blocco_reason,
  chiusura_scarto_blocco_reason_key`. È la superficie delle voci `RIPENSA_RIGA_CONTABILE` e
  `CHIUDI_SCARTO_RIGA_CONTABILE` del registro `config.azioni_riga` (linee-guida-sql §12.5.7). Che cosa cambia:
  * il drawer della distinta registrata (`frontend/src/pagamenti/components/DistintaDrawer.vue`,
    `frontend/src/pagamenti/composables/useAzioniRigaContabile.js` col suo `.spec.js`) e il repository che lo serve
    (`backend/apps/pagamenti/db/pagamenti_repository.py`, `backend/apps/pagamenti/types.py`) leggono da qui, per `contabile_riga_id` o `contabile_id`, se
    «ripensa» e «chiudi lo scarto» sono spenti e perché: `NULL` = acceso. Nessuna regola scritta lato BE/FE sullo stato
    della riga;
  * ⚠️ **una riga assente dalla vista vuol dire «nessuna azione»**: la vista mette la distinta in `JOIN`, e chi vede
    la riga solo dall'emittente della fattura non la trova (il verbo gli risponderebbe «distinta non trovata»);
  * le voci delle `reason_key` in `frontend/src/locales/it.json` e `frontend/src/locales/en.json`, accanto a
    `pagamenti.righe.elimina_reason`, una per motivo: `pagamenti.righe.ripensa_reason.{distinta_non_registrata,
    non_attiva, storno, gia_ripensata, scarto_chiuso, stato}` e `pagamenti.righe.chiudi_scarto_reason.{distinta_non_registrata,
    non_attiva, non_scartata, gia_chiusa, ripensata}`;
  * il rifiuto dei verbi non cambia codice: `E_RIGA_CONTABILE_NON_RIPENSABILE` e
    `E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE`, col `reason` nel contesto e, ora, l'elenco `motivi` della check;
  * per il guard delle colonne (TECNICO) i motivi `ESITO_GIA_SCRITTO` e `RIGA_NON_SCARTATA` diventano quelli della
    check, più `STATO_CAMBIATO`: nessun lettore BE noto.
* **Chi cambia per primo:** il DB. Fra l'applicazione del giro e R-G2b-1 … 3, la registrazione dalla maschera
  fallisce, perché la chiamata a tre argomenti non esiste più, e la tardiva e la correzione rispondono «funzione
  inesistente». È il costo accettato di «rotture BE ok» in sviluppo.

### 14.11 La prova sullo scratch, e ciò che resta a Tid (2026-12-14)

* **Il lotto** `20261214-01 … -24` (senza `-25`/`-26`), con `scripts/prova_changeset.py`:
  * passa, e il catalogo dopo il `ROLLBACK` è identico;
  * i seed del giro (cataloghi degli stati, otto codici e messaggi, quattro ritiri, le righe della postura) sono
    simulati da uno YAML nello scratchpad, rigenerato dopo l'ultima modifica dei CSV;
  * la preCondition di `90_end/20261214-23` lo scratch la legge prima del lotto, e lì risulta falsa come atteso.
* **`plpgsql_check`** su ogni funzione toccata: pulito. Resta l'avviso STABLE su
  `fn_check_riga_contabile_eliminabile_su_distinta`, che c'è già su dbdev.
* **I pgTAP**, col runner proprietario dello scratch:
  * verdi i due nuovi e quelli adeguati: `test-fn-posta-contabile` 24/24, `test-ripensamento-righe-v1` 27/27 (26 più uno da `/verifica-db`, §14.12),
    `test-righe-distinta-annullata-congelate-v1` 22/22, `test-distinta-giro-2a-v1` 32/32, `test-porta-pagamenti-verbi-v1`
    13/13, `test-fondi-fattura` 21/21, `test-sistemazione-annullo-riporto` 13/13, i sei passati alla fixture, la
    numerazione (con i due rossi che c'erano già, #18/#19), i vicini del sync e del fondo;
  * rossi **del proprietario per costruzione**: `test-porta-pagamenti-postura-v1` 5 … 12;
  * `test-registrazione-presidi-v1` è 13/14 solo con la RLS forzata: sotto `FORCE` la policy parla prima del CHECK
    del caso 7, mentre senza `FORCE`, cioè la condizione vera, il caso passa.
* **I cancelli** (forme, COMMENT al presente, letterali, timestamp, runOnChange, preCondition dei seed, v1
  congelato, DDL dei trigger, GRANT a lotti, preambolo e testo-catalogo dei pgTAP) passano.
* **La suite col lotto** (2026-12-14): i 52 pgTAP che nominano il dominio, più 40 presidi che contano sul catalogo
  intero. In coda al lotto è simulata la passata ATTIVO di `ci_apply`. Dopo le correzioni del §14.9.9 restano
  rossi solo i casi del proprietario: `postura` 5-9, 11 e 12, `vista-dalla-fattura` 2 e 4 (rossi già prima del
  lotto), `registrazione-presidi` 14.
* **Le guide** (`guide_coinvolte.py` sul giro), riallineate in questo giro: `gestione-dei-pagamenti`,
  `architettura-permessi-e-autorizzazioni`, `contratto-guc-app`, `pgtap-come-si-scrive-un-test`, più
  `postgresql/parametri-personalizzati-(GUC)` (nel prefisso `app.*` non resta nessuna porta) e la riga
  `pagamenti` della mappa concentrica.
* **Le pagine `manual/`**: sette nuove, due cancellate, 34 riallineate. Finché la doc auto-generata non si
  rigenera:
  * due stub sotto `pagamenti/funzioni/` includono le pagine cancellate, e la build fallisce;
  * gli indici dello schema linkano le due funzioni ritirate;
  * i link verso le schede dei sette oggetti nuovi sono rotti.
* **Fuori dal perimetro DB**: `docs/it/backend/pagamenti/manual/api_pagamenti.md` descrive ancora la tardiva e la
  correzione, che il BE espone finché R-G2b-2 e R-G2b-3 non le ritirano. Si allinea con loro.
* [x] **Tid** (2026-12-14: applicato, pgTAP come previsto, verifica eseguita, doc rigenerata):
  * applica il giro;
  * lancia come app (`testpgtap.sh`) almeno `test-porta-pagamenti-postura-v1`, `test-registrazione-presidi-v1`,
    `test-ripensamento-righe-v1`, `test-fn-posta-contabile`, `test-righe-distinta-annullata-congelate-v1`,
    `test-righe-guard-distinta-vista-dalla-fattura-v1` (il caso esiste solo come app), `test-rls-perimetro`, e
    la suite di `pagamenti`, `vendite`, `script` e `dbops`;
  * conferma il caso 14a di `test-fondi-fattura` (§14.9.9);
  * lancia come app anche `config/test-azioni-riga-registro-v1` e `script/test-rubinetto-primo-motivo-v1` (D-G2b-1,
    §14.13);
  * rigenera la doc auto-generata. `/verifica-db` è fatta (§14.12).

### 14.12 `/verifica-db` del giro 2b (2026-12-14)

Sessione nuova, sul lavoro non committato; nessun changeSet `20261214-*` è applicato, né su dbdev né sullo scratch
(`databasechangelog`). I corpi riscritti (i tre guard della distinta, la check dell'eliminabilità, i guard della riga e
della rata, il mirror, la conferma della sistemazione, il sync del fondo, la registrazione) sono confrontati con
`pg_get_functiondef` di dbdev: cambiano solo dove il giro lo dice. Censiti sul catalogo: i lettori della GUC della
tardiva e degli oggetti ritirati (tutti nel giro, più il filtro di `fn_get_or_create_vendite_contabile`, che resta per
§14.9.9), i lettori DB di `righe_lavorabili` (i tre del §14.9.1), i corpi `BEGIN ATOMIC` (nessuno), le viste e le policy
(nessuna legge la bandiera). `btree_gist`, che il vincolo di esclusione pretende, nasce nella baseline: regge da zero.

**Corretto:**

* **un ramo provato a vuoto**: lo storno senza capienza (§14.9.5, il passaggio dello storno in `guard_rata`) non lo
  attraversava nessun caso, perché `test-ripensamento-righe-v1` non usava rate e il guard esce subito su
  `scadenza_id` vuota. Ora F1 ha due rate e RA salda la prima: il ripensamento del caso 10 passa solo grazie al
  passaggio dello storno, e il caso 27 asserisce lo storno sulla rata e la rata di nuovo da pagare (70: la sospesa
  attribuita a F1 senza rata va alla rata più vecchia, Q14). **Prova del rosso**: col mutante di `guard_rata` senza
  il passaggio, il test si ferma al caso 10. Il test passa da 26 a 27 casi;
* **una garanzia ritirata non censita lato applicativo**: «`righe_lavorabili` falsa vuol dire annullata». Il §14.9.1
  l'ha vista nei tre lettori DB; il BE e il FE la leggono allo stesso modo (il riquadro «annullata» del drawer, il
  filtro delle code). Richiesta **R-G2b-11** (§14.10);
* le descrizioni di `E_RIGA_CONTABILE_DISTINTA_ANNULLATA` e `E_RIGA_CONTABILE_DISTINTA_FINALE` nel catalogo dicevano
  ancora che `righe_lavorabili = false` è l'annullata, e che CHIUSA e ANNULLATA sono opposte per le righe. Ora
  dicono le due bandiere e il codice che risponde sotto la registrata;
* il COMMENT di `contabile_corretta_id` (`00_schema/20261214-22`) raccontava la storia del gesto («Quel gesto non
  esiste più»), contro linee-guida-sql §5d: ora dice al presente che cosa custodisce e che nessun verbo la scrive;
* R-G2b-4 e R-G2b-5 promettevano al BE il livello `TUTTO`, che i due verbi non chiedono: il disegno (§14.9.5) e il
  codice chiedono la sola azione `registra_distinta`, come la registrazione. L'endpoint chiede ciò che chiede il
  guard;
* le guide: `fatturazione` (coerente salvo Q27) e `termini-di-pagamento` (coerente) entrano nella riga «Guide
  verificate» (§14.9).

**La prova** (lotto `00_schema/20261214-01 … -03, -22`, `20_code/… -04 … -21, -24`, i seed simulati rigenerati dai CSV
dopo le correzioni, `90_end/20261214-23`, la passata ATTIVO simulata; runner proprietario dello scratch): l'estratto
gira per intero e il catalogo dopo il `ROLLBACK` è identico. `test-ripensamento-righe-v1` 27/27,
`test-righe-distinta-annullata-congelate-v1` 22/22, `test-fn-posta-contabile` 24/24, `test-registrazione-presidi-v1`
13/14 (il 14, del proprietario, §14.11). La preCondition di `90_end/20261214-23` sullo scratch è falsa prima del lotto,
come atteso.

**D-G2b-1 — decisa (a) da Tid il 2026-12-14, costruita al §14.13: le azioni per riga del ripensamento e della
chiusura dello scarto, dalla stessa check.** Il
ripensamento e la chiusura dello scarto sono azioni **per riga**: l'elenco `vw_incassi_da_risolvere` e il drawer della
distinta registrata le propongono (R-G2b-6, R-G2b-7), i due verbi le rifiutano. Oggi il predicato è scritto a mano
quattro volte: «è uno scarto» (stato lavorato, senza movimento, senza esito alla registrazione) in
`trgfn_vendite_contabili_righe_guard_colonne_verbo`, `fn_ripensa_righe`, `fn_chiudi_scartata` e nella vista; «già
ripensata» (una riga la nomina in `ripensa_riga_id`) in tre. Oggi coincidono; è la divergenza che linee-guida-sql
§12.5 e §12.6 vietano, e il FE, per accendere «ripensa» su una riga `POSTATA` del drawer, dovrebbe scriverne una
quinta copia. Strade: (a) due building block per riga, `script.fn_check_riga_ripensabile(<riga>)` e
`script.fn_check_scarto_chiudibile(<riga>)`, coi motivi ordinati di oggi (§12.5.1); i verbi li sollevano con
`fn_raise_primo_motivo_se_presente`, la vista e la lettura delle righe ne portano il primo motivo (`reason`,
`reason_key`), e il guard delle colonne legge la seconda. Si fa ora, prima dell'applicazione: i changeSet non sono
applicati, e R-G2b-4 … 7 si scrivono già sulla forma giusta; (b) resta com'è, e il FE accende i bottoni dalla
`situazione` della vista e dallo stato della riga. Raccomandazione: **(a)**: è la forma che il §12.5 prescrive, e con
(b) il FE copia la regola.


### 14.13 D-G2b-1 (a), la costruzione (2026-12-14)

Tid ha deciso (a) e chiesto di costruire le due check. Nessun changeSet del giro è applicato: si riscrivono i file.

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/script/20261214-18` (prende il numero della vista, che si sposta) | `script.fn_check_riga_ripensabile(<riga>)` e `script.fn_check_scarto_chiudibile(<riga>)`: `STABLE`, `INVOKER`, `[]` o un motivo `{codice, reason, reason_key, dettaglio, valori}`, i motivi di oggi nello stesso ordine, ognuno accanto alla sua condizione. Codici già a catalogo, nessuno nuovo |
| `-16`, `-17` | i verbi chiamano la check dopo il lucchetto e ne sollevano il primo motivo con `fn_raise_primo_motivo_se_presente` (`reason` nel contesto, come prima). Nel ripensamento restano solo `NON_DELLA_DISTINTA` e `RIPETUTA`, che parlano dell'elenco ricevuto |
| `-09` | il guard delle colonne, sul ramo dell'esito, legge `fn_check_scarto_chiudibile(OLD.id)` e ne porta il primo motivo nel dettaglio di `E_RIGA_CONTABILE_COLONNA_DEL_VERBO`. Restano suoi `ESITO_SOLO_DAL_VERBO`, `ESITO_ASSENTE` e `STATO_CAMBIATO` (lo stato cambiato insieme all'esito: la check legge quello di prima). Ora rifiuta l'esito anche su una riga eliminata, ripensata o sotto una distinta non registrata, cioè ovunque il verbo lo rifiuta |
| `-25` | `vw_incassi_da_risolvere` (il vecchio `-18`): una riga c'è se la check del ripensamento risponde vuoto e non chiede la fattura; in più le due colonne della chiusura dello scarto. Le colonne del ripensamento no: nell'elenco ogni riga si ripensa |
| `-26` | `pagamenti.vw_vendite_contabili_righe_azioni`, la superficie delle due azioni: una riga per riga contabile, la distinta in `JOIN`, le due coppie di colonne. `security_invoker`, `SELECT` all'app |
| `azioni_riga.csv` | voci 23 `RIPENSA_RIGA_CONTABILE` e 24 `CHIUDI_SCARTO_RIGA_CONTABILE` (id esplicito; il massimo era 22 su dbdev e sullo scratch) |

**Una scelta, confermata da Tid il 2026-12-14.** Una riga che non si legge risponde `[]`, come `fn_check_decisione_iscrizione`
(«decide il chiamante»), e non `E_RIGA_CONTABILE_NON_TROVATA` come `fn_check_riga_contabile_eliminabile`: i verbi la
chiamano su una riga già presa e nel perimetro, il guard sulla riga che si scrive, le viste su righe visibili. Il solo
punto in cui `[]` sarebbe un fail-open è la riga che si vede dalla fattura e non dalla distinta: la superficie mette
la distinta in `JOIN`, e quella riga non c'è (R-G2b-12 lo dice al BE).

**pgTAP.** `test-ripensamento-righe-v1` passa da 27 a 30 casi: la superficie su cinque righe, una per motivo (già
ripensata, scarto chiuso, distinta non registrata, storno, scartata aperta senza motivi), la `reason_key`, e l'elenco
che porta il motivo della chiusura. `test-rubinetto-primo-motivo-v1` passa da 73 a 75 siti (i due verbi).
`test-porta-pagamenti-postura-v1` 13 prova anche la superficie (sola lettura, `PUBLIC` niente).

**La prova** (lo stesso lotto del §14.12 con `script/-18`, `-25`, `-26`, il seed simulato rigenerato dai CSV con le
voci 23 e 24): estratto per intero, catalogo identico dopo il `ROLLBACK`. Verdi: `test-ripensamento-righe-v1` 30/30,
`config/test-azioni-riga-registro-v1` 8/8, `script/test-rubinetto-primo-motivo-v1` 7/7,
`dbops/test-vw-codici-errore-motivo-nominato` 10/10, `dbops/test-vw-funzioni-check-codici-sotto-jit-v1` 5/5,
`dbops/test-presidi-codici-corpo-leggibile-v1` 11/11, `script/test-catalogo-messaggi-errore-completo` 7/7. Rossi
del proprietario, per costruzione: `test-registrazione-presidi-v1` 14, `test-porta-pagamenti-postura-v1` 5 … 9, 11,
12 (la testata del test lo dice). Il registro 2 era rosso alla prima corsa: le due viste dicevano
`security_invoker = on`, che il catalogo conserva come `on`, e il presidio cerca `true`. Corretto.

**Guide verificate** (`guide_coinvolte.py` sui file del cantiere): `gestione-dei-pagamenti` **guida indietro**,
riallineata (la vista delle azioni e le due check nell'header, il paragrafo «Per chi sviluppa»); `righe-del-documento`
e `modello-documento-di-vendita` coerenti (citano il registro senza contarne le voci); le altre arrivano dai building
block comuni (`fn_log_and_raise_error`, `fn_guard_azione`, `fn_utente_di_sessione`) e non parlano di questi oggetti.
Pagine `manual/` nuove: le due check e la superficie; riallineate: i due verbi, il guard delle colonne, l'elenco.

**Applicato** (Tid, 2026-12-14): `databasechangelog` di dbdev porta `20261214-01 … -26` (con `script/-18`, `-25`,
`-26`), il seed `20261027-25` rieseguito e il `ci_apply` `20260205-41`. Tutti i file del cantiere erano nella forma
provata prima dell'apply; sul catalogo le due viste sono `security_invoker=true`, la superficie ha la distinta in
`JOIN`, il verbo e il guard chiamano le check, il registro ha le voci 23 e 24. Restano a Tid i pgTAP come app
(§14.11, più i due di questo paragrafo), il caso 14a e la doc rigenerata.

### 14.14 La risposta del team BE/FE ai giri 1, 2a e 2b (2026-12-14)

Fatto sul branch `dev/backend-tid`, non committato. Test: `ZEROERP_TEST_DB_E2E=1 ./manage-test.sh apps.pagamenti`
285 verdi sul DB vero; i presidi trasversali del core toccati (catalogo rotte, autospec, OpenAPI, codici dichiarati,
pannello, PATCH vuota) verdi; FE: eslint, oxlint, `vitest` dei pagamenti (65), `check_i18n_keys`, i guard verdi.

**Giro 1.**
* **R-G1-1** ✅ `crea_sistemazione` chiama `fn_crea_sistemazione`; il codice che ricavava emittente e cliente è
  ritirato, `meta` non si passa.
* **R-G1-2** ✅ già vero: gli endpoint di creazione, conferma e annullo chiedevano `TUTTO`.
* **R-G1-3** nessun intervento.
* **R-G1-4** ✅ censimento: nessuna scrittura applicativa diretta sulle otto tabelle (fuori dai test). Le
  scritture dirette che restano sono su `vendite_contabili_righe` (giro 3) e `enti_incasso` (fuori dal giro).
* **R-G1-5** ✅ `test_rate_lista_db.py` concede `registra_distinta` nella fixture.

**Giro 2a.**
* **R-G2a-1 … 3** ✅ `apri_distinta` / `modifica_distinta` / `cambia_stato_distinta` del repository chiamano i tre
  verbi; ritirati la seconda scrittura, il `transaction.atomic`, il controllo «zero righe toccate» e `meta`
  (serializer di creazione e di PATCH compresi). Il dettaglio della distinta espone anche `stato_is_registrata`.
* **R-G2a-4** ✅ già vero (`TUTTO` sui tre endpoint).
* **R-G2a-6** ✅ i test DB aprono con `fn_apri_distinta` o `dbops.fn_pgtap_apri_distinta` (che serve anche a far
  nascere una distinta `GENERATA`: l'origine non si cambia dopo la nascita), cambiano stato col verbo, registrano
  con `dbops.fn_pgtap_registra_distinta`; dove il verbo chiede `TUTTO` la fixture lo concede con
  `dbops.fn_pgtap_concedi_livello_area`. L'`EXPLAIN` è portato su `fn_apri_distinta`.

**Giro 2b.**
* **R-G2b-1** ✅ la registrazione manda le quattro voci, obbligatorie (`400` col campo che manca). L'anteprima
  restituisce le stesse quattro voci (lette con la partizione del verbo) e `righe_senza_movimento`; la ricevuta ha
  i campi nuovi. Il dialog lo dice: le sospese diventano incasso da attribuire, e il pulsante resta acceso anche a
  vuoto (la registrazione chiude sempre).
* **R-G2b-2, R-G2b-3** ✅ tardiva e correzione ritirate: endpoint, service, repository, test,
  `CorreggiDistintaDialog.vue` (file rimosso), il modo «Abbina e registra» di `AbbinaRigaDialog`,
  `CodaRigheSearchTable`, `DistintaDrawer`, `useAzioniRigaContabile`, i commenti di `vocabolari.js` e
  `constants.js`, le chiavi i18n. Il **legame** delle correzioni storiche (`contabile_corretta_id`, §14.9.9) resta a
  video nel drawer, in sola lettura.
* **R-G2b-4** ✅ `POST distinte/<id>/ripensa/` (azione `registra_distinta`, Idempotency-Key) → `fn_ripensa_righe`.
  ⚠️ Il verbo vuole l'importo come **numero** JSON: il repository scrive il jsonb con `_json_con_numeri`
  (`Decimal` come numero con le sue cifre); diventa un BB di `sql_write_helpers` al secondo verbo che ne ha
  bisogno. A video: `RipensaRigaDialog.vue` (una riga, più destinazioni, il residuo come aiuto e non come regola,
  il doppio tempo della capienza sulle `FATTURA`).
* **R-G2b-5** ✅ `POST righe/<id>/chiudi-scarto/` → `fn_chiudi_scartata`; a video `ChiudiScartoDialog.vue`.
* **R-G2b-7, R-G2b-12** ✅ sotto una distinta registrata abbina e transizioni restano a video spenti col motivo
  «si ripensa»; «Ripensa» e «Chiudi lo scarto» si accendono dal registro (`useAzioneRiga`) sulle colonne di
  `vw_vendite_contabili_righe_azioni`, lette dal repository in `LEFT JOIN`. Una riga assente dalla vista ha il
  motivo `NON_VISIBILE` (`pagamenti.righe.azioni_reason.non_visibile`). Le chiavi i18n dei motivi ci sono tutte.
* **R-G2b-8** ✅ `error_policies_generated.py` rigenerato, ripieghi allineati (nuovi, cambiati, ritirati).
* **R-G2b-9** ✅ i test Django riscritti sul ripensamento e sulla registrazione nuova.
* **R-G2b-10** ✅ confermato: né BE né FE leggono `vendite_movimenti` direttamente.
* **R-G2b-11** ✅ censimento fatto: il drawer separa annullata (`righe_lavorabili` falsa e `is_registrata` falsa) e
  registrata (`stato_is_registrata`), e «registrata» non si legge più da `data_conferma`; la coda filtra
  `righe_lavorabili IS TRUE`, quindi non mostra le righe registrate (si ripensano dal drawer); il composable separa
  i due motivi.
* **R-G2b-6** ⏳ **aspetta il DB** (superata: fatta il 2026-12-15, §14.19). L'elenco si costruisce come le altre liste (`ListaService`, `ListaConfigurabile`),
  e la lista vuole la sua definizione a catalogo, che oggi non c'è.

**Documentazione:** `api_pagamenti.md` (endpoint, codici, dipendenze), catalogo BB frontend (`useAzioniRigaContabile`)
con l'indice rigenerato, catalogo BB backend (`_sql_con_azioni`). La guida `gestione-dei-pagamenti` è **coerente**:
la sessione DB l'aveva già riscritta, e il comportamento a video la segue.

#### La richiesta alla sessione DB

* **R-DB-1** La definizione di lista dell'elenco degli incassi da risolvere: una riga di `ui.lista_definizione`
  (codice proposto `pagamenti.incassi_da_risolvere`) sulla sorgente `pagamenti.vw_incassi_da_risolvere`, con le sue
  `ui.lista_colonna` (almeno: `contabile_codice`, `data_contabile`, `riferimento_ente`, `data_pagamento`, `importo`,
  `situazione`, `motivo_sospeso`), le colonne ordinabili e l'ordinamento di default (`data_contabile DESC`). Le due
  colonne `chiusura_scarto_blocco_reason(_key)` servono al BE e non si mostrano. Fatto questo, il team BE/FE fa
  R-G2b-6: l'endpoint `GET incassi-da-risolvere/`, la pagina con «Ripensa» (sempre acceso, R-G2b-6) e «Chiudi lo
  scarto» dal kebab, la voce di menu.

### 14.15 `/verifica` del lavoro BE/FE dei giri 1, 2a e 2b (2026-12-14)

Sessione di revisione separata, sul codice non committato di §14.14. **Guide verificate** (`guide_coinvolte.py` sui
file dei pagamenti): `gestione-dei-pagamenti` (35 oggetti) **coerente** con il codice — registrazione in due coppie
che chiude sempre, righe ferme sotto la chiusa, ripensamento, chiusura dello scarto, superficie delle azioni; le
altre guide trovate (anagrafiche, fatture, conti bancari, liste) toccano oggetti che il diff legge e non cambia.

**Corretto:**

* Il ripiego della superficie delle azioni (`pagamenti_repository._AZIONI_COLONNE`, riga assente da
  `vw_vendite_contabili_righe_azioni`) scriveva in `*_blocco_reason` una **frase italiana** cablata nell'SQL al
  posto del **codice macchina**: il contratto della colonna è il codice (`DISTINTA_NON_REGISTRATA`, …), e
  `api_pagamenti.md` e §14.14 dicevano già `NON_VISIBILE`. Ora `NON_VISIBILE`. Test nuovo
  `test_validata_e_tardiva_db.RipensamentoTests.test_una_riga_assente_dalla_superficie_esce_spenta` (rosso col
  codice di prima, provato): il ramo fail-closed non aveva nessun test.
* La voce `pagamenti.righe.azioni_reason.non_visibile` (it/en) diceva «ricarica la distinta»: il caso è una riga
  che si vede mentre la sua distinta è fuori perimetro, e ricaricare non cambia niente. Riscritta.
* `ApiRigaChiudiScarto`: gli esiti nello schema OpenAPI erano un secondo elenco letterale; ora leggono
  `pagamenti_service.ESITI_SCARTO`.
* Presidio nuovo `TestataTests.test_la_modifica_della_testata_passa_dal_verbo` (DB vero): il PATCH della testata
  arriva a `fn_modifica_distinta` (importo `Decimal` come testo nel jsonb) e la distinta che non c'è è il 404 del
  verbo. Prima lo provavano solo i mock.
* Catalogo BB backend: `campi_jsonb` / `esegui_verbo` hanno `PagamentiRepository` fra i consumatori, con la nota su
  `_json_con_numeri` (prima occorrenza della variante «importi come numeri»).

**Provato e tenuto:** la `LEFT JOIN` sulla vista delle azioni scende sull'indice della riga (`id = r.id`, `EXPLAIN
ANALYZE` sul DB provvisto): le due check girano sulle sole righe mostrate. La dichiarazione dell'anteprima usa le
stesse bandiere e la stessa partizione del nucleo `fn_registra_distinta_interna`.

**Da decidere (Tid):**

* **D-V-1, il contatore «Registrabili».** `_TOTALI_LATERAL` conta `righe_registrabili` / `totale_registrabile`
  sulle righe `is_postabile` (le sole `ABBINATA`), e la lista delle distinte (`DistinteSearchTable`) e il drawer lo
  mostrano come «Registrabili N / M». Dal giro 2b registrando diventano movimento anche le sospese: il numero
  racconta la regola di prima. È un lettore che il censimento R-G2b-11 non ha visto. Strade: (a) contarlo con la
  partizione della registrazione (`codice_interno_alla_registrazione`, come l'anteprima), (b) ritirarlo dalla
  lista e dal drawer, (c) lasciarlo col nome cambiato («Abbinate»). Tocca il contratto della lista e il seed della
  colonna.
* **D-V-2, la forzatura su più destinazioni.** Nel ripensamento a più destinazioni `FATTURA`, il secondo tempo
  della capienza mette `forzata` e il suo motivo su **tutte** le destinazioni `FATTURA`, anche su quella che la
  capienza l'aveva. Il DB non lo rifiuta, e la forzatura resta scritta dove non è servita. Per forzare la sola
  destinazione rifiutata, il frontend dovrebbe sapere quale fosse dal contesto del 409.

**Decise (Tid, 2026-12-14):**

* **D-V-1 (c): il contatore si chiama «Abbinate».** Il conto resta quello di oggi (le righe `is_postabile`), che è
  giusto: misura a che punto è l'abbinamento della distinta. Cosa succede registrando lo dice l'anteprima, al momento
  del gesto. **Fatto subito:** l'etichetta a video (`pagamenti.distinte.col_righe_registrabili`: «Abbinate», «Matched
  rows»), nella lista e nel drawer. **Resta il nome del campo**, che dice ancora «registrabili»: il suo contro-pezzo è
  il seed della colonna (`ui.lista_colonna` 573), quindi lo rinomina prima il DB (**R-DB-2**) e il BE/FE segue
  (**R-V-1**).
* **D-V-2 (b): si forza la sola destinazione rifiutata.** La forzatura è una dichiarazione dell'operatore su
  un'imputazione precisa: scritta dove non è servita, il dato di audit dice il falso. Oggi il 409 di
  `E_RIGA_CONTABILE_CAPIENZA_SUPERATA` non dice quale destinazione abbia rifiutato: il `context` del guard della rata
  (`scadenza_id`, `fattura_id`, …) è diagnosi per `dbops.error_log` e non arriva al client, e il DB non mette un
  bersaglio. Il frontend non lo può sapere: **R-DB-3** al DB, poi **R-V-2** al BE/FE. Fino ad allora il
  comportamento resta quello di oggi, senza ripieghi lato FE (dedurre la destinazione dalla frase non è un dato).

#### Le richieste della `/verifica` alla sessione DB

* **R-DB-2** Il rename della colonna del contatore nella lista delle distinte (`ui.lista_colonna` id 573, lista 50):
  `codice` e `campo_sorgente` da `righe_registrabili` a `righe_abbinate`, `etichetta` «Abbinate», `etichetta_estesa`
  «Quante righe sono abbinate a una fattura», `etichetta_i18n_key` `pagamenti.distinte.col_righe_abbinate`.
  **Chi cambia per primo: il DB.** Fra il push DB e l'allineamento BE/FE la colonna esce vuota nella lista e
  nell'export (il BE emette ancora `righe_registrabili`): il team BE/FE fa R-V-1 all'arrivo del push (`/arrivi-db`).
* **R-DB-3** Il rifiuto della capienza nel ripensamento deve dire **quali** destinazioni non hanno spazio. Oggi il
  guard `trgfn_vendite_contabili_righe_guard_rata` rifiuta alla **prima** riga che scavalca, e il 409 non la
  identifica. La forma la sceglie la sessione DB; quella che proponiamo: `fn_ripensa_righe`, che già «controlla
  tutto prima di scrivere», controlla la capienza di **tutte** le destinazioni `FATTURA` non forzate e rifiuta una
  volta sola nominandole tutte, sul canale che il client già legge (i bersagli dell'envelope, `brief-db-bersaglio-errore`,
  o un'altra forma esposta). Il guard della rata resta la rete per gli altri percorsi. Va deciso anche come si
  identifica una destinazione quando due cadono sulla stessa fattura con rate diverse (la coppia fattura/rata, o la
  posizione nell'array).
* **R-DB-4** La descrizione di `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` in `config/codici_errore.csv` (e il commento che
  ne deriva in `error_policies_generated.py` alla rigenerazione) nomina ancora come alternativa «la correzione guidata
  (`fn_crea_distinta_correzione`)», ritirata col giro 2b: ora l'alternativa è il ripensamento delle righe della
  distinta (`fn_ripensa_righe`). Il messaggio di ripiego del BE lo dice già; la doc API è allineata.

#### Le ricadute sul team BE/FE, dopo il DB

* **R-V-1** (dopo R-DB-2) Il rename in BE/FE: in `_TOTALI_LATERAL` di `pagamenti_repository.py` `righe_registrabili`
  → `righe_abbinate` e `totale_registrabile` → `totale_abbinato`; `types.py`, i test che li costruiscono
  (`test_pagamenti_service.py`, `test_validata_e_tardiva.py`, `test_riga_nasce_abbinata_ed_elimina.py`),
  `api_pagamenti.md`; nel FE lo slot `#cell-righe_registrabili` di `DistinteSearchTable.vue`, il campo nel drawer
  (`DistintaDrawer.vue`) e la chiave i18n `col_righe_registrabili` → `col_righe_abbinate` in it/en.
* **R-V-2** (dopo R-DB-3) Il secondo tempo del ripensamento (`RipensaRigaDialog.vue`, `destinazionePerIlVerbo`) mette
  `forzata` e `motivo_forzatura` sulle sole destinazioni che il 409 nomina; il dialog le mostra all'operatore prima
  della conferma. Test: due destinazioni `FATTURA`, una sola senza spazio, e la forzatura scritta solo su quella.

### 14.16 R-DB-2 e R-DB-4 (2026-12-14)

**Guide verificate** (`guide_coinvolte.py` sul changeSet e sui CSV): `gestione-dei-pagamenti` **coerente** (non nomina
il contatore della lista); `configurazione-liste` **coerente** («per un codice sbagliato si spegne la colonna e se ne
crea un'altra»: qui la vecchia si cancella, perché il suo campo il backend smette di emetterlo).

**R-DB-4.** In `config/codici_errore.csv` la descrizione di `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` nomina come rimedio il
ripensamento delle righe (`pagamenti.fn_ripensa_righe`) al posto della correzione guidata ritirata. Il messaggio
(`messaggi_errore.csv`) lo diceva già. Al BE: il commento in `error_policies_generated.py` si allinea alla prossima
rigenerazione, dopo l'apply.

**R-DB-2.** Il codice di una colonna non si riscrive: il lucchetto lo rifiuta (`E_UI_COLONNA_CODICE_IMMUTABILE`), perché
è la chiave di preset e preferenze. La forma è quella di `20261121-01`:

* nel CSV esce la riga 573 (`righe_registrabili`) e nasce la **1271** (`righe_abbinate`, «Abbinate», «Quante righe sono
  abbinate a una fattura», `pagamenti.distinte.col_righe_abbinate`, gli altri attributi della 573). Il massimo id è
  1270 nel CSV, sullo scratch e su dbdev (letto il 2026-12-14). La voce del preset di sistema 50 passa alla 1271;
* `80_data/20261214-49` (DELETE forward-only, porta del seed aperta): su ogni preset della lista la voce passa alla
  colonna nuova con ordine, visibilità e fissata della vecchia; il `col` dell'ordinamento di apertura cambia nome;
  nelle preferenze utente il codice cambia nome nell'elenco colonne; poi la 573 esce (i permessi in cascata, e una
  preferenza che avesse già anche la nuova perde la vecchia col trigger di ritiro). È la stessa misura con un altro
  nome, quindi la colonna nuova prende il posto della vecchia invece di uscire e basta.

**Prova** sullo scratch (`prova_changeset.py`, in `ROLLBACK`): i tre mirror simulati con l'upsert di **tutte** le righe
dei tre CSV (nessuna riga irriscrivibile), poi il changeSet, poi la verifica del risultato. Una fixture costruita
(un preset di ruolo con la vecchia nella composizione e nell'ordinamento, due preferenze, una con le due colonne) prova i
rami che su scratch e dbdev non hanno righe; senza il changeSet la verifica è rossa. pgTAP `ui` invariati: campo
sorgente in vista, testi non vuoti, preset di default, seed di primo impianto software, legami dei preset, ritiro
dalle preferenze. Guardrail delle forme, `runOnChange`, preCondition e licenza verdi.

⚠️ **`check_i18n_keys.py` è rosso** finché i locales non hanno `pagamenti.distinte.col_righe_abbinate`: il catalogo
la dichiara, it.json ed en.json hanno ancora `col_righe_registrabili`. Il pre-commit lo lancia sui CSV di `80_data`,
quindi il commit DB lo incontra. Le due strade: il FE aggiunge la chiave per prima (una chiave in più non rompe
niente), oppure i due commit entrano insieme.

**Al team BE/FE, dopo l'apply (R-V-1, come al §14.15):** la chiave i18n `col_righe_abbinate` in it/en (etichetta già
«Abbinate» / «Matched rows»), il campo `righe_abbinate` nel `_TOTALI_LATERAL` e nel resto dell'elenco di R-V-1. Fino ad
allora la colonna esce vuota nella lista e nell'export.

### 14.17 R-DB-1: la lista degli incassi da risolvere (2026-12-14)

**Guide verificate** (`guide_coinvolte.py` sulla vista e sulle tabelle `ui.lista_*`): `configurazione-liste`
**coerente** (definizione, colonne, preset di sistema, perimetro emittente); `gestione-dei-pagamenti` **coerente**
(«l'elenco è `vw_incassi_da_risolvere`, che l'applicazione legge soltanto»); `gestione-commesse` cita solo
`ui.lista_definizione`, non toccata nel suo uso.

Solo seed, nessun changeSet: le righe nuove si appendono ai CSV che i mirror `runOnChange` già caricano.

* `ui.lista_definizione` **127** `pagamenti.incassi_da_risolvere` («Incassi da risolvere»), schema `pagamenti`, vista
  `vw_incassi_da_risolvere`. Ha il perimetro emittente (la riga è di una distinta, e la distinta di un emittente), è
  senza il bollino multi-emittente (nessuna colonna della lista mostra l'emittente, anche se la vista porta
  `emittente_soggetto_ruolo_id`), con ricerca da 3 caratteri, misura `PAGINA` e senza genealogia: la forma della
  lista delle distinte (50). Certificarla più avanti vuole la colonna dell'azienda e il lavoro BE che la mostra.
* `ui.lista_colonna` **1272 … 1281**:

  | id | codice | tipo | etichetta | chiave i18n | nel preset |
  | --- | --- | --- | --- | --- | --- |
  | 1272 | `contabile_codice` | identificatore | Distinta | `pagamenti.righe.col_distinta` | fissata |
  | 1273 | `data_contabile` | informazione | Data distinta | `pagamenti.righe.col_contabile_data` | sì |
  | 1274 | `situazione` | informazione | Situazione | `pagamenti.incassi_da_risolvere.col_situazione` (**nuova**) | sì |
  | 1275 | `importo` | informazione | Importo | `pagamenti.righe.col_importo` | sì |
  | 1276 | `riferimento_ente` | informazione | Riferimento | `pagamenti.righe.col_riferimento_ente` | sì |
  | 1277 | `data_pagamento` | informazione | Data pagamento | `pagamenti.righe.col_data_pagamento` | sì |
  | 1278 | `motivo_sospeso` | informazione | Motivo sospensione | `pagamenti.righe.col_motivo_sospeso` | sì |
  | 1279 | `data_valuta` | informazione | Valuta | `pagamenti.righe.col_data_valuta` | nascosta |
  | 1280 | `data_operazione` | informazione | Operazione | `pagamenti.righe.col_data_operazione` | nascosta |
  | 1281 | `azioni` | azione | Azioni | `common.col_azioni` | sì |

  Le chiavi i18n sono quelle della coda delle righe dove la colonna dice la stessa cosa: una sola è nuova. Ordinabili
  tutte tranne `motivo_sospeso` e `azioni`; ricercabili `contabile_codice`, `riferimento_ente`, `motivo_sospeso`.
  `chiusura_scarto_blocco_reason(_key)` non sono a catalogo: servono al BE per accendere «Chiudi lo scarto».
* `ui.lista_preset` **127** `incassi_da_risolvere_default`, di sistema, ordinamento di apertura `data_contabile`
  decrescente; dieci voci in `lista_preset_colonna`.

Gli id sono oltre il massimo del CSV, dello scratch e di dbdev (126 per liste e preset, 1271 per le colonne, letti il
2026-12-14, dopo R-DB-2).

**Prova** sullo scratch (`prova_changeset.py`, in `ROLLBACK`): i quattro mirror simulati con l'upsert di tutte le righe
(definizioni, colonne, preset, voci), insieme a `20261214-49` di R-DB-2, poi la verifica del risultato. 19 pgTAP `ui`
delle liste con lo stesso esito senza e con l'estratto. I 7 rossi che c'erano già non toccano la lista 127: tre
vogliono girare come applicazione (`test-lista-definizione-multi-emittente` 0, 3, 4, `test-lista-colonna-vuoto-ordinato-come-massimo`
9), uno vuole dati di dominio (`test-lista-competenza-gruppi-colonna-emittente` 7), due contano due liste di prova
`tst.p2b.*` rimaste sullo scratch (`multi-emittente` 5, 6). Guardrail delle forme e licenza verdi.

⚠️ **`check_i18n_keys.py` è rosso anche su `pagamenti.incassi_da_risolvere.col_situazione`**, come per R-DB-2 (§14.16):
stesse due strade.

**`/verifica-db` (sessione nuova, 2026-12-14).** Righe coerenti: id oltre il massimo su CSV, scratch e dbdev; ogni
`campo_sorgente` è una colonna della vista; la vista è `security_invoker` e l'app la legge; le otto chiavi riusate
esistono in it/en; la colonna azioni ha la forma delle altre 88; i quattro CSV hanno i campi giusti, fine riga LF e
nessun doppio. Guide: le tre del brief, nessuna nota di dominio. Corretta solo la frase sul bollino multi-emittente,
che diceva che la vista non porta l'emittente. La prova coi mirror simulati non è stata rifatta.

**Al team BE/FE (R-G2b-6), dopo l'apply.** Oltre a ciò che R-G2b-6 già chiede (endpoint `GET incassi-da-risolvere/`
con `ListaService`, la pagina con `ListaConfigurabile`, «Ripensa» sempre acceso, «Chiudi lo scarto» dal kebab sulle
colonne `chiusura_scarto_blocco_reason(_key)`, la voce di menu):

* la chiave i18n `pagamenti.incassi_da_risolvere.col_situazione` in it/en, e le etichette dei due valori di
  `situazione` (`DA_ATTRIBUIRE`, `NON_NOSTRO`);
* la whitelist di ordinamento del repository con le otto colonne ordinabili, e la voce
  `pagamenti.incassi_da_risolvere` in `WHITELIST_BE` di `scripts/gen_seed_lista.py`: oggi `--verifica-ordinamento`
  la dà «NON MAPPATA».

### 14.18 La CI da zero: due posture nominavano firme ritirate dal giro 2b (2026-12-14)

La CI (database costruito da zero) si fermava su `90_end/20261212-16-postura-pagamenti-dai-verbi`: «function
pagamenti.fn_posta_contabile(bigint, integer, numeric) does not exist». Da zero l'ordine è per fase (linee-guida-sql
§11.14): tutto `20_code` gira prima di tutto `90_end`, quindi `20_code/20261214-15` aveva già sostituito la firma a
tre argomenti con quella a cinque. Su dbdev non si vedeva, perché lì `20261212-16` era girato il 2026-12-12.

**Censimento** di tutto ciò che è entrato dopo l'ultima CI verde: i DROP e i RENAME di `00_schema`/`20_code` contro chi
li nomina nelle fasi successive (`70`, `80`, `85`, `90_end`, `ci_apply`), e ogni firma `ON FUNCTION` dei `90_end` dal
2026-11-20 confrontata col catalogo di dbdev. I casi sono due:

* `90_end/20261212-16`: REVOKE e GRANT su `fn_posta_contabile` a tre argomenti, sostituita da `20_code/20261214-15`;
* `90_end/20261213-18`: REVOKE e GRANT su `fn_crea_distinta_correzione`, ritirata da `20_code/20261214-19`. Avrebbe
  fermato la CI subito dopo il primo.

Il loop di `ci_apply` e il provisioning nominano le funzioni ritirate solo nei commenti. Il terzo nome che il
confronto trova, `ui.trgfn_ui_lista_preset_guard_pagina_dimensione` in `90_end/20261121-37`, è vecchio: la CI c'è già
passata sopra in verde.

**Correzione**, con la forma di `35be18b28f`: nei due changeSet REVOKE e GRANT sulla firma ritirata girano solo se
`to_regprocedure` la trova. `validCheckSums` porta il checksum applicato su dbdev (`9:0adb4055…`, `9:37cc9f74…`), così
dbdev non li riesegue e non serve un `clearCheckSums`. Da zero la firma a cinque riceve i suoi privilegi da
`20261214-15`, che la crea. Prova sullo scratch, in `ROLLBACK`:

* le versioni di prima falliscono come in CI, tutte e due;
* le versioni corrette passano;
* con le due firme vecchie ricreate (il dbdev di allora) EXECUTE va all'app e PUBLIC esce; la stessa verifica senza i
  due changeSet è rossa;
* `test-porta-pagamenti-postura` ha lo stesso esito con e senza la correzione (i 7 rossi vogliono il runner come app).

⚠️ Per i giri successivi: un changeSet che cambia la firma o ritira una funzione cerca prima i `90_end` che la nominano
per firma (§11.14, «un oggetto si ritira nella fase dell'ultimo changeSet che lo pretende»).

### 14.19 La risposta del team BE/FE: R-V-1 e R-G2b-6 (2026-12-15)

**Guide verificate** (`guide_coinvolte.py` sui file toccati): `gestione-dei-pagamenti` **coerente** (le due situazioni,
i due gesti e l'elenco in sola lettura sono quelli a video); `configurazione-liste` **coerente** (definizione, preset e
perimetro usati come descritti). Nessuna delle due nomina i contatori rinominati.

**R-V-1.** `righe_registrabili` → `righe_abbinate` e `totale_registrabile` → **`totale_abbinate`**, in repository, tipi,
anteprima, frontend e `api_pagamenti.md`. ⚠️ Il §14.15 proponeva `totale_abbinato`: il nome scelto è quello che
l'anteprima della registrazione usava già, così il contatore ha un nome solo. Chiave `pagamenti.distinte.col_righe_abbinate`
in it/en.

**R-G2b-6.**

* `GET /api/v1/pagamenti/incassi-da-risolvere/` sulla lista `pagamenti.incassi_da_risolvere`: filtro `situazione`
  (`DA_ATTRIBUIRE`, `NON_NOSTRO`, un altro valore è un 400), ricerca e otto colonne ordinabili (§14.17), spareggio su
  `contabile_riga_id`. La lista è registrata in `WHITELIST_BE` e in `_LISTE`.
* La pagina `/pagamenti/incassi-da-risolvere`, con la voce di menu «Incassi da risolvere» dopo le due code. È una coda
  di lavoro: nessun limite di data all'apertura.
* Dal kebab «Ripensa», sempre acceso, e «Chiudi lo scarto», spento col motivo della vista; permesso `registra_distinta`,
  nascosti in sola lettura. I due dialoghi sono quelli del drawer della distinta. I due gesti sono estratti in
  `useAzioniRigaRegistrata` (regola del 2, ok Tid), usata dal drawer e dall'elenco; catalogo BB e indice aggiornati.
* `error_policies_generated.py` rigenerato: cambia il solo commento di `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` (R-DB-4).

**Prova.** Backend: i test di `apps.pagamenti` e i presidi delle liste con il DB vero, 325 verdi; mypy e ruff puliti;
`gen_seed_lista.py --verifica-ordinamento` a posto. Frontend: vitest di pagamenti, rotte e menu, eslint, oxlint,
`check_i18n_keys.py` e la build. Spec nuovo `IncassiDaRisolvereSearchTable.spec.js` sulla giuntura fra la riga
dell'elenco e i dialoghi. **Non fatta:** la prova a video con un operatore.

### 14.19-bis La risposta del team BE/FE: R-V-2 (2026-12-15)

**Guide verificate** (`guide_coinvolte.py`): `gestione-dei-pagamenti` **coerente** («si forzano solo quelle che non ci
stanno»).

**Backend.** `POST /api/v1/pagamenti/distinte/{id}/ripensa/fuori-capienza/` su `fn_get_ripensamento_fuori_capienza`: una
lettura che viaggia in POST, senza `Idempotency-Key`, con `registra_distinta`. L'elenco passa dallo stesso lettore di
`ripensa/`, così la `posizione` è quella del verbo. Risposta `{count, results}`; `motivo` e `data_contabile` si rifiutano.

**Frontend** (`RipensaRigaDialog.vue`). Sul 409 confermabile si chiede l'elenco, si mostrano le destinazioni senza spazio
(documento, rata col residuo, importo) e `forzata` e `motivo_forzatura` vanno solo su quelle. Inoltre:

* elenco vuoto: si ripete **una** volta senza forzare; se il verbo rifiuta ancora, si mostra il messaggio e ci si ferma;
* elenco non letto: non si offre di forzare;
* un 409 nuovo alla conferma rilegge l'elenco, sempre da quello senza forzature;
* toccare le destinazioni fa decadere la domanda: sono nominate per posizione, e togliendone una la forzatura finirebbe
  sulla vicina. Se succede a chiamata in volo, il rifiuto si mostra lo stesso.

**Revisione** (`/verifica`, 2026-12-15). Corretti nel dialogo, coi loro test:

* elenco vuoto e ripetizione fallita per un'altra ragione (rete, 400): il pulsante restava spento senza una domanda a
  video;
* destinazioni cambiate a chiamata in volo: il 409 spariva senza un messaggio;
* la voce nominava la fattura con un numero composto dal frontend: ora `numero_documento`, come il campo sopra;
* la tendina delle rate non riceveva la natura del documento: su una nota di credito il residuo si leggeva «di troppo»
  invece di «da rimborsare». Corretto anche in `AbbinaRigaDialog`, che
  aveva lo stesso difetto (ok Tid; spec nuovo `AbbinaRigaDialog.spec.js`, 2 casi).

Trovato da Tid nella suite: la lista `pagamenti.incassi_da_risolvere` (R-G2b-6) cercava già col building block, ma non era
registrata in `test_ricerca_full_seed._RICERCHE`. Aggiunta.

**Prova.** `apps.pagamenti` col DB vero, 298 verdi. Il caso nuovo costruisce 20 sulla rata libera e 40 su quella piena: 409,
la lettura nomina la sola seconda, e in tabella `forzata` è vera solo su quella. Vitest di `pagamenti` verde, con lo spec
nuovo `RipensaRigaDialog.spec.js` (11 casi). **Non fatta:** la prova a video con un operatore.

### 14.20 R-DB-3: il disegno, e un difetto nell'ordine degli storni (2026-12-15)

**Decise (Tid, 2026-12-15): D-R3-1 (a) e D-R3-2 (a).** La costruzione, con due scostamenti, è al §14.21.

**Guide verificate** (`guide_coinvolte.py --oggetti` su verbo, guard della rata e righe): `gestione-dei-pagamenti`
**coerente** (la capienza si segnala e si forza); alla costruzione vi entra la lettura nuova.

**Che cosa c'è oggi.** Il verbo non guarda la capienza: la guarda il guard della rata, a ogni destinazione inserita, e
il primo rifiuto annulla tutto. I tre canali dell'errore che arrivano al client non portano un elenco di destinazioni:
il codice, un solo nome di campo, e i bersagli.

**⚠️ Un difetto trovato leggendo il verbo: lo scambio di due incassi si rifiuta.** La seconda passata scrive, riga per
riga, lo storno e subito le sue destinazioni. Se RA va sulla rata di RB e RB su quella di RA, la prima destinazione
arriva quando la rata dell'altra è ancora piena: il suo storno non è ancora scritto. Prova sullo scratch, in `ROLLBACK`
(RA 100 sulla rata R1, RB 200 sulla rata Q1, tutte e due saldate, 100 scambiati):
`E_RIGA_CONTABILE_CAPIENZA_SUPERATA` in tutti e due gli ordini dell'elenco, mentre a conti fatti ogni rata torna
saldata giusta. Forzando, passerebbe con una forzatura falsa. Il dialogo di oggi manda una riga sola e non ci arriva;
il contratto del verbo invece ammette più righe. **Correzione, qualunque sia la scelta sotto:** la seconda passata
scrive prima **tutti** gli storni, poi tutte le destinazioni.

**D-R3-1, come il client sa quali destinazioni non hanno spazio.**

* **(a), raccomandata: una lettura a parte**, `pagamenti.fn_check_ripensamento_capienza(p_contabile_id,
  p_ripensamenti)`, con lo stesso elenco del verbo: una riga per ogni destinazione senza spazio, col residuo e
  l'importo. Il 409 resta quello di oggi (stesso codice, stessa frase, nessuna finestra fra DB e BE); il client, quando
  lo riceve, chiede l'elenco. È la strada di `E_CREDENZIALE_DA_CONFERMARE`, dove il pannello mostra la credenziale
  trovata e poi conferma, e dell'anteprima della registrazione. Per non riscrivere la formula, il nucleo
  `fn_get_saldi_rate` riceve le righe ipotetiche (storni e destinazioni) e le conta fra quelle in lavorazione. Il
  guard resta la sola regola che ferma; un pgTAP prova che lettura e guard rispondono uguale.
* **(b) i bersagli dell'errore** (la proposta del BE/FE). Sconsigliata: il bersaglio è una cosa da aprire («vai lì»), il
  canale ne tiene cinque, la rata non è un tipo di `config.tipi_entita`, e due destinazioni sulla stessa rata sarebbero
  lo stesso bersaglio.

**D-R3-2, come si nomina una destinazione.**

* **(a), raccomandata: la riga ripensata e la posizione** della destinazione nel suo elenco (da 1). È l'unica forma
  sempre univoca. Fattura e rata escono accanto, per mostrarle.
* **(b) la coppia fattura e rata.** Non distingue due destinazioni sulla stessa rata, e la rata è facoltativa.

**Due regole della lettura.** Una destinazione senza spazio si conta comunque come se occupasse la rata, perché al
secondo tentativo entra forzata: così basta una conferma sola. Senza rata la capienza non si chiede, come nel guard.

**Al team BE/FE, dopo l'apply (R-V-2 aggiornata, se (a) e (a)):** un endpoint di sola lettura sulla check; nel dialogo,
sul 409, la si chiama, si mostrano le destinazioni trovate e si mettono `forzata` e motivo solo su quelle. Se l'elenco
torna vuoto (lo spazio si è liberato nel frattempo) si ripete senza forzare.

### 14.21 R-DB-3: la costruzione (2026-12-15)

| changeSet (`20_code/pagamenti`) | Che cosa fa |
| --- | --- |
| `20261214-56` | `fn_get_saldi_rate_con_ipotesi`: la formula dei saldi delle rate, che conta anche le righe ipotetiche; `fn_get_saldi_rate` la chiama senza ipotesi |
| `20261214-57` | `fn_check_importo_in_capienza`: la regola della capienza esce dal guard della rata, che la chiama (regola del 2) |
| `20261214-58` | `fn_get_ripensamento_fuori_capienza`: le destinazioni senza spazio, con riga e posizione |
| `20261214-59` | `fn_ripensa_righe` scrive gli storni di tutte le righe prima delle destinazioni |

**Scostamenti dal disegno.**

* **Il nome della lettura** è `fn_get_ripensamento_fuori_capienza` e non `fn_check_…`: le check di questa casa
  rispondono con un elenco di motivi, questa con delle righe.
* **Il nucleo non cambia firma.** Un parametro in più su `fn_get_saldi_rate` voleva il `DROP` di `vw_saldi_rate`,
  `vw_rate_fuori_capienza` e di ciò che ne dipende. La formula passa in una funzione accanto, e la porta resta.

**Garanzie ritirate:** nessuna. Firme, codici, frasi e privilegi di ciò che esisteva restano quelli. Nessuna voce nuova nei
cataloghi degli errori, nel loop dei grant o nel provisioning: la lettura toglie `PUBLIC` da sé, e l'app la esegue per i
privilegi generali.

**Prova sullo scratch** (`prova_changeset.py`, in `ROLLBACK`, catalogo identico prima e dopo):

* `test-ripensamento-capienza-v1` (nuovo, 18 casi dopo la verifica del §14.22) tutto verde: la lettura e il guard rispondono uguale, la forzatura resta
  scritta solo sulle destinazioni nominate, lo scambio di due incassi passa. **Controprova:** senza il `-59` è rosso il solo
  caso 3, lo scambio;
* i pgTAP di `pagamenti`, i tre dei fondi fattura, `test-nc-rata-unica-v1`, `test-vw-fatture-scadenze-lista-v1`,
  `test-rubinetto-primo-motivo-v1` e `test-costanti-catalogo-citate-dal-codice-v1`: stesso esito con e senza i changeSet.
  `test-porta-pagamenti-postura-v1` nomina la lettura nuova nel caso 4, verde; i suoi 7 rossi vogliono il runner come app;
* il piano di `fn_get_saldi_rate` ha lo stesso costo stimato prima e dopo, quindi il passaggio in più si scioglie;
* guardrail delle forme, dei `COMMENT`, dei letterali, di `runOnChange`, delle preCondition e dei pgTAP verdi.

**Non provato:** la corsa come `zeroerp_app`, che arriva con l'apply.

**Guide verificate** (`guide_coinvolte.py` sui changeSet): `gestione-dei-pagamenti` era **indietro**, aggiornata in questo
giro (la forzatura solo dove serve, lo scambio di due incassi). Tre pagine `manual/` nuove, tre aggiornate.
Le altre guide trovate condividono solo strumenti comuni (guard dei permessi, log degli errori, fixture pgTAP) o tabelle che
il giro legge e non cambia: gli esiti sono al §14.22.

**Al team BE/FE, dopo l'apply (R-V-2):**

* un endpoint di sola lettura su `pagamenti.fn_get_ripensamento_fuori_capienza(contabile_id, ripensamenti)`, col permesso
  `registra_distinta`. Riceve lo stesso elenco di `ripensa/` e restituisce `contabile_riga_id`, `posizione` (da 1),
  `fattura_id`, `scadenza_id`, `numero_rata`, `data_scadenza`, `residuo`, `importo`;
* in `RipensaRigaDialog.vue`, sul 409 confermabile: si chiama l'endpoint, si mostrano le destinazioni trovate, e
  `destinazionePerIlVerbo` mette `forzata` e `motivo_forzatura` solo su quelle. Se l'elenco torna vuoto si ripete senza
  forzare;
* i test di R-V-2 (§14.15), e `api_pagamenti.md`.

### 14.22 R-DB-3: la verifica (`/verifica-db`, 2026-12-15)

**Corretto, nei file non ancora applicati:**

* **`-57`, il guard e l'importo mancante.** Il confronto di prima, con un importo nullo, dava nullo e taceva: rispondeva
  il `NOT NULL` della colonna (`23502`). Con `NOT COALESCE(…, false)` il guard rispondeva
  `E_RIGA_CONTABILE_CAPIENZA_SUPERATA`, cioè un rifiuto che il client offre di forzare. Ora la condizione è `IS FALSE`, e
  il comportamento è davvero invariato. `COMMENT` e pagina `manual/` riallineati.
* **`-58`, la rata di un'altra fattura.** La lettura dichiara di saltarla; invece la contava come destinazione senza
  rata, e occupava le rate della fattura indicata: una destinazione giusta usciva senza spazio. Ora si salta.
* **`test-ripensamento-capienza-v1`**: i casi 17 e 18, uno per difetto. Tutti e due rossi sui corpi di prima.

**Prova:** i quattro changeSet con tutti i pgTAP di `pagamenti`, quelli dei fondi fattura e `test-nc-rata-unica-v1`, da
owner e in `ROLLBACK`: nessun rosso nuovo, tranne i 7 di postura che vogliono il runner come app. I corpi del `-57`,
del `-59` e dei rollback coincidono con la doc auto-generata, salvo la modifica dichiarata.

**D-R3-3, decisa (a) il 2026-12-15 (costruita al §14.23): la regola della capienza esisteva già.** `vendite.fn_check_fondo_fattura_capiente(p_capienza,
p_importo)` dice la stessa cosa di `fn_check_importo_in_capienza`: stesso segno, e non oltre in valore assoluto. Cambiano
l'ordine dei parametri e la risposta sul nullo (falso contro nullo). Il censimento della regola del 2 non l'aveva trovata.

* **(a), raccomandata: una sede sola, nello schema `script`**, creata nel `-57` al posto di quella in `pagamenti`. I due
  lettori della regola dei fondi (`vendite.fn_applica_fondi_fattura`, `vendite.vw_fondi_fattura_da_decidere`) vi passano e
  `fn_check_fondo_fattura_capiente` si ritira, nello stesso giro. La sede risponde nullo se manca un valore, e i due
  lettori dei fondi scrivono `COALESCE(…, false)`: il caso senza capienza deve restare visibile nell'elenco.
* **(b) due funzioni**, ognuna con la sua pagina che nomina l'altra e il motivo della differenza sul nullo.

**Non sono copie della regola:** `vendite.fn_fondo_fattura_proponibile` e `vendite.trgfn_fondi_source_guard_importo`
confrontano l'importo col **totale** del documento e non con ciò che resta; `vw_rate_fuori_capienza` guarda il residuo.

**Per il giro dei metadati (passo 8):** i `COMMENT` di `fn_get_saldo_rata`, `vw_saldi_rate` e `vw_rate_fuori_capienza`
chiamano ancora «nucleo» `fn_get_saldi_rate`, che ora è la porta senza ipotesi.

**Guide verificate:** `gestione-dei-pagamenti` **coerente** dopo l'aggiornamento del §14.21; `termini-di-pagamento`
**coerente** (legge le porte `fn_get_saldo_rata` e `vw_saldi_rate`, che non cambiano). Le altre 22 guide e le cinque note
di dominio condividono coi changeSet solo strumenti comuni (permessi, perimetro, log degli errori, giorno operativo) o
tabelle lette e non cambiate: il giro non tocca ciò che descrivono.

### 14.23 D-R3-3 (a): una sede sola per la regola della capienza (2026-12-15)

Decisa da Tid **dopo** l'apply di `-56 … -59`, quindi in changeSet nuovi: il `-57` non si tocca.

| changeSet (`20_code`) | Che cosa fa |
| --- | --- |
| `script/20261214-60` | `script.fn_check_importo_in_capienza(p_importo, p_residuo)`: la sede comune |
| `pagamenti/20261214-61` | il guard della rata e la lettura del ripensamento la chiamano; `pagamenti.fn_check_importo_in_capienza` si ritira |
| `vendite/20261214-62` | `fn_applica_fondi_fattura` e `vw_fondi_fattura_da_decidere` la chiamano; `fn_check_fondo_fattura_capiente` si ritira. I due `COMMENT` passano al presente |

**Che cosa cambia per chi legge:** niente. Due differenze fra le copie andavano pareggiate: l'ordine degli argomenti (ora
prima l'importo, poi il residuo) e il valore mancante (nullo invece di falso), che i due lettori dei fondi prendono come
«non ci sta» con `COALESCE(…, false)`.

**Censimento dei lettori** (corpi, dipendenze, `COMMENT`, pgTAP, `backend/`, su dbdev e scratch): i quattro qui sopra, e
nessun altro. Il backend non chiama nessuna delle due copie: le nominava in un commento di `vendite_repository.py` e in
`api_fondi_fattura.md`, già allineati (solo testo). I `DROP` sono senza `CASCADE`.

**Garanzie ritirate:** una. `fn_check_fondo_fattura_capiente` non rispondeva mai nullo; i suoi due lettori ora se lo
garantiscono da sé, e il caso 8 del pgTAP nuovo lo presidia sulla forma (oggi nessuna riga produce un residuo mancante).

**Prova sullo scratch** (da owner, in `ROLLBACK`): `test-fn-check-importo-in-capienza-v1` (nuovo, 9 casi) verde; i pgTAP di
`pagamenti`, dei fondi fattura, `test-nc-rata-unica-v1` e `test-rls-fondi-fattura-source-functional` hanno lo stesso esito
con e senza i changeSet. I tre rollback riportano corpi, vista, opzioni e `COMMENT` com'erano.

**Chiuso il 2026-12-15:** Tid ha applicato `-60 … -62` su dbdev e scratch, i pgTAP sono verdi come app e la doc è
rigenerata. Non provata resta la ricostruzione da zero, che fa la CI.

**Guide verificate:** `gestione-dei-pagamenti` era **indietro** (nominava la copia ritirata), aggiornata. Nessun'altra guida
nomina le due funzioni. La pagina `manual/` della regola passa in `script`, quella di `fn_check_fondo_fattura_capiente` si
toglie; indici e pagine generate si allineano con la doc rigenerata.

### 14.24 Un pgTAP che il giro 2a ha lasciato rosso: `vendite/test-porta-reset-lotto-e-fondo-v1` (2026-12-15)

Il caso 5 («la GUC del reset la legge solo il BB della porta») era rosso come app dal giro 2a, e il suo censimento non
l'aveva visto: da allora `vendite.fn_sync_contabili_fondo_fattura` salva `zeroerp.maintenance_reset_lotto_draft`, la spegne e la
rimette all'uscita. La funzione è giusta, perché non ci decide niente; era indietro il test, che contava ogni lettura.

Il caso ora toglie dai lettori chi ha la forma «salva e rimette», riconosciuta stretta: la variabile compare solo nel
`DECLARE` e nel `set_config` che la rimette. Nessun elenco di eccezioni per nome. **Prova:** 23 su 23 come app
(`testpgtap.sh`, 2026-12-15). **Controprova** sullo scratch, in `ROLLBACK`: se la variabile serve anche a decidere, il caso 5
torna rosso. Riallineata la pagina `fn_porta_reset_lotto_aperta`.

### 14.25 La CI rossa sul controllo B-7, dal giro 2 (2026-12-15)

`CI-Validate` era rossa sulle PR #468 e #469 per due righe di `db/baseline-codici-errore-famiglie.tsv` che i giri di questo
brief avevano lasciato indietro. Corrette a mano, senza rigenerare il file (ok di Tid, 2026-12-15):

* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` prende la famiglia `VALORE_ATTESO`. Il punto è uno solo, la guardia
  `p_stato = 'CHIUSA'` di `fn_cambia_stato_distinta`. **Uso legittimo:** è il valore di un parametro che nessuna interfaccia
  produce (il backend ferma `CHIUSA` prima, con `E_VALIDAZIONE`), cioè la definizione del codice nel catalogo; la classe
  `TECNICO` è giusta, perché a sbagliare è il chiamante.
* `E_CONTABILE_CORREZIONE_NON_REGISTRATA` esce: il codice è ritirato dal giro 2b e nessuna funzione lo solleva.

## 15. Il giro 3 — le righe sui verbi: disegno e costruzione (2026-12-15)

Letto sulla doc auto-generata (rigenerata il 2026-12-15) e sul catalogo di dbdev in sola lettura, dopo i giri 2a e 2b e
R-DB-3. Deciso Q28 (a) e dato il via da Tid il 2026-12-15, è costruito: §15.7 e §15.8. Da §15.1 a §15.4 resta il disegno.

**Guide verificate** (`guide_coinvolte.py --oggetti` su 11 oggetti delle righe, nessun orfano):

| Guida | Esito |
| --- | --- |
| `gestione-dei-pagamenti` (11 oggetti) | **guida indietro**, si aggiorna in questo giro: i «non copre» di §«Il percorso della riga» (nascita, cliente) e di §«La coerenza si rifiuta…» (senza rata, riga già forzata, abbinamenti contemporanei), e §«Un dominio a metà» (le righe escono dall'elenco delle tabelle aperte). Nessuna contraddizione |
| `architettura-permessi-e-autorizzazioni` (il sync del fondo) | coerente sul sync, che non cambia porta; **indietro** sulle fixture, aggiornata |
| `pgtap-come-si-scrive-un-test` (le fixture di pagamenti) | **guida indietro**, aggiornata: le righe fra le tabelle in sola lettura, la fixture della riga nello stato del caso |
| `modello-documento-di-vendita`, `righe-del-documento`, nota `anagrafiche/_copia-indirizzo` (il registro `config.azioni_riga`) | coerenti: ne dicono la regola o nominano un'altra azione |

### 15.1 Che cosa il 2b ha già chiuso

| Segnalazione | Esito |
| --- | --- |
| S-C1, la `POSTATA` senza movimento | ✅ chiusa: `trgfn_vendite_contabili_righe_guard_movimento` |
| S-C2 (Q11 (a), estesa da Q20 (a)) | ✅ chiusa: sotto una registrata ogni `UPDATE` di riga si rifiuta, spostamento compreso |
| S-C9, il fondo fuori perimetro | ✅ chiusa per costruzione: in `POSTATA` si entra solo col movimento, e i movimenti li scrivono solo verbi del proprietario. Resta il COMMENT falso (M6), al giro dei metadati |
| S-C11, la riga vista dalla sola fattura | ✅ chiusa a video: quella riga manca dalla superficie delle azioni e il BE la mostra spenta con `NON_VISIBILE`. I verbi rispondono `E_RIGA_CONTABILE_NON_TROVATA`, come `fn_chiudi_scartata` |
| S-C12, la rata di una bozza | non si riapre (Q-4, si aspetta SDI) |

### 15.2 I verbi

Cinque gesti, gli stessi che il BE fa oggi con scritture dirette (§10.2). Tutti DEFINER, con
`fn_guard_livello_area(utente, 'pagamenti', 'TUTTO')` in prima riga come i verbi della distinta, le GUC delle porte
spente, il perimetro sulla distinta. Prendono il lucchetto prima sulla testata e poi sulla riga, nell'ordine del nucleo
della registrazione.

| Verbo | Che cosa fa |
| --- | --- |
| `fn_crea_riga_contabile(p_contabile_id, p_dati jsonb)` | Una riga nuova su una distinta manuale in bozza. Con la fattura nasce `ABBINATA`, senza nasce `DA_ABBINARE`: lo stato lo decide il verbo, non chi chiama (Q6) |
| `fn_modifica_riga_contabile(p_contabile_riga_id, p_dati jsonb)` | I soli **fatti**, più la forzatura di questa scrittura. La destinazione no: abbinare è un altro gesto (R-6) |
| `fn_abbina_riga_contabile(p_contabile_riga_id, p_fattura_id, p_scadenza_id, p_forzata, p_motivo_forzatura)` | Destinazione e stato `ABBINATA` insieme |
| `fn_cambia_stato_riga_contabile(p_contabile_riga_id, p_stato, p_motivo)` | Sospendi (col motivo, in una scrittura sola), scarta, riprendi, riporta da abbinare. `ABBINATA` non si chiede qui: è il verbo sopra |
| `fn_elimina_riga_contabile(p_contabile_riga_id)` | `attivo = false`; la regola resta `fn_check_riga_contabile_eliminabile` |

* **Il cliente non si riceve** (Q12 (a)): lo ricava il verbo dalla fattura, come `fn_crea_sistemazione` e il ripensamento.
* **`meta` non si riceve** (§10.3).
* **La forzatura vale per la scrittura che la dichiara** (S-C3): se cambiano importo o destinazione e non la si ridichiara,
  cade; cade anche uscendo da `ABBINATA`.
* **Una check per le decisioni** (abbina e cambia stato; «correggi» ha la sua, `fn_check_riga_contabile_modificabile`, D-G3-1), `script.fn_check_riga_contabile_lavorabile`: la chiamano i verbi e la mostra spenta
  `vw_vendite_contabili_righe_azioni`, con due colonne in più (linee-guida-sql §12.5). Il suo contenuto dipende da Q28.
* Poi `vendite_contabili_righe` passa in **sola lettura** per l'app. Gli altri scrittori sono già del proprietario:
  conferma della sistemazione, sync e cancellazione del fondo, ripensamento, chiusura dello scarto, nucleo.

### 15.3 Le regole della tabella

| Segnalazione | Regola |
| --- | --- |
| Q6 (a) | Bandiera `nascita_ammessa` sul catalogo (`DA_ABBINARE`, `ABBINATA`) e guard `BEFORE INSERT`. Le righe di un ripensamento nascono anche `SOSPESA` o `SCARTATA`: le riconosce `ruolo_ripensamento`, che scrive solo il proprietario |
| S-C7, Q12 (a) | Il cliente di una riga attiva con fattura è quello della fattura, a ogni scrittura. Così, se la fattura ancora in bozza cambia cliente, la registrazione si ferma invece di scrivere un movimento sul cliente vecchio. Esente lo storno, che copia ciò che fu registrato |
| S-C6, completa D14-c | Senza rata la capienza si chiede sul residuo del documento, con la stessa regola e la stessa forzatura. Con la rata resta la domanda sulla rata. Esenti le righe scritte dal sistema (fondo, atto): la destinazione di una compensazione la controlla il giro 4 (S-D5). Le destinazioni di un ripensamento invece la ricevono, e `fn_get_ripensamento_fuori_capienza` le nomina |
| S-C5 | Lucchetto di transazione per fattura prima di leggere lo spazio. Il ripensamento, che tocca più fatture, li prende tutti all'inizio in ordine di id |
| S-C4 | I due lettori del dichiarato (`fn_get_saldi_rate_con_ipotesi`, `fn_get_saldo_fattura_contabili`) leggono lo stato della distinta con `fn_get_contabile_stato_origine`. ⚠️ Per questo l'app ne conserva l'`EXECUTE`: S-B14 su quella funzione si chiude accettandola |
| S-C8 (P-8) | `CHECK (importo = round(importo, 2))` |
| S-C3 | `CHECK (motivo_forzatura IS NULL OR forzata)` |
| S-C10 | `fondo_source_id` entra in `guard_colonne_verbo`: lo scrive solo il proprietario, e dopo la nascita non cambia |

**Fatto datato** (dbdev, 2026-12-15): nessuna riga viola i due `CHECK` né la regola del cliente. Dice solo che il changeSet
passa su quella macchina; sulle altre lo dicono le preCondition.

### 15.4 Garanzie, fixture, test

* **Garanzie ritirate:** nessuna. **Spostate:** il perimetro sulle scritture, dalla policy ai verbi, come nei giri 1 e 2a.
* **Fixture:** `dbops.fn_pgtap_scrivi_pagamenti` e `fn_pgtap_cancella_pagamenti` ammettono anche le righe.
* **pgTAP:** 22 file scrivono le righe direttamente, quasi tutti come app. Passano ai verbi se provano un gesto, alla
  fixture se costruiscono uno stato.

### 15.5 Q28 — l'operatore lavora le righe di una distinta generata? (decisa: (a), 2026-12-15)

✅ **Decisa da Tid il 2026-12-15: (a)**, e con lei si chiude Q27. Tid ha chiesto prima se, quando il cliente non si
riconosce da solo, l'operatore può abbinarlo: sì, sulle righe di una distinta **compilata a mano** e su quelle di una
**automatica**, arrivate da un file. Il divieto riguarda solo le generate, dove la fattura la dice l'atto.

**Il fatto.** Il congelamento del contenuto vale solo per la manuale. Sotto una `GENERATA` (fondo, rimborso,
compensazione) l'app oggi può aggiungere righe, cambiarne l'importo, sospenderle, abbinarle a un'altra fattura. La riga
allora non dice più ciò che dice l'atto da cui nasce.

| Strada | Che cosa | Costo |
| --- | --- | --- |
| **(a)** | Le righe di una generata le scrive solo il sistema: si registra com'è, e un ripensamento si fa dopo la registrazione. **Chiude anche Q27** con la sua (a), estesa agli atti | Un rimborso o una compensazione confermati per errore non si annullano già oggi: si registrano e poi si ripensano, senza la scorciatoia di toccare la riga prima |
| (b) | Solo la riga del fondo è ferma (Q27 (a) alla lettera); rimborso e compensazione restano lavorabili | Due regole per la stessa specie di distinta, e l'atto può ancora divergere dalla sua riga |
| (c) | Importo e righe nuove fermi, le decisioni libere su tutte | Q27 resta aperta, e va risolta nel ripensamento |

**Raccomandazione: (a).** Il brief incassi definisce la generata come quella in cui «non c'è nessuno a cui chiedere conto
del contenuto»: chi la cambia a mano diventa qualcuno. `AUTOMATICA` resta fuori dal divieto, perché le righe di un file
importato andranno abbinate (D6). Su Q27: nessuna funzione DB sospende una riga del fondo, lo può fare solo il gesto
generico dell'app. Il caso 14a di `test-fondi-fattura` (Tid, 2026-08-22) la sospende come **fixture**, e resta possibile:
il divieto sta nella check dei verbi, non in un guard della tabella.

### 15.6 La richiesta al team BE/FE, dopo l'apply

⚠️ **Chi cambia per primo.** Il DB. Dall'apply l'app legge soltanto `pagamenti.vendite_contabili_righe`: le scritture
dirette di oggi falliscono con «permesso negato» (42501) finché il BE non usa i verbi. I due passi vanno vicini.

* **R-G3-1** Le scritture dirette sulle righe passano ai cinque verbi. Si **tolgono** dal service lo stato di nascita, il
  cliente ricavato dalla fattura e «motivo solo con forzatura»; `meta` e `billing_account_id` non si mandano più. Le righe
  dalle rate chiamano il verbo una volta per riga, col savepoint di oggi.
* **R-G3-2** `stato/` non accetta più `ABBINATA`: si passa da `abbina/`. Da censire chi la chiede oggi.
* **R-G3-3** I pulsanti si spengono dalla superficie delle azioni, con le chiavi i18n dei motivi nuovi. Abbina e cambia
  stato leggono `lavorazione_blocco_reason(_key)`, **«Correggi» legge `modifica_blocco_reason(_key)`**: sotto una validata
  si abbina e non si corregge. Le colonne le dice `config.azioni_riga`.
* **R-G3-4** Il 409 della capienza arriva anche **senza rata**: il messaggio e il dialogo del ripensamento mostrano il
  residuo del documento, e `numero_rata` può mancare.
* **R-G3-5** Correggere l'importo di una riga già forzata chiede di nuovo la conferma.
* **R-G3-6** I livelli degli endpoint delle righe sono `TUTTO`; i test Django che scrivono righe passano dai verbi o dalle
  fixture; `api_pagamenti.md`, che dice ancora ammesso il ritorno da abbinata a `DA_ABBINARE` (la matrice lo tiene spento).
* **R-G3-7** Le chiavi i18n dei motivi: `pagamenti.righe.lavora_reason.distinta_registrata`, `.distinta_annullata`,
  `.non_attiva`, `.distinta_generata`; e `pagamenti.righe.modifica_reason.distinta_non_manuale`, `.distinta_validata`. Senza, il pulsante spento ha il tooltip vuoto.
* **R-G3-8** I verbi rendono **solo l'id**: la riga per la risposta si rilegge. La rigenerazione delle policy d'errore e
  dei messaggi di ripiego comprende tre codici nuovi (`E_RIGA_CONTABILE_NASCITA_NON_AMMESSA`,
  `E_RIGA_CONTABILE_CLIENTE_DIVERSO`, `E_RIGA_CONTABILE_DISTINTA_GENERATA`) e due frasi cambiate
  (`E_RIGA_CONTABILE_CAPIENZA_SUPERATA`, `E_RIGA_CONTABILE_DISTINTA_NON_MANUALE`).
* **R-G3-9** Chi crea più righe in una transazione sola le manda **ordinate per fattura**: ogni verbo prende il lucchetto
  della sua fattura, e due elenchi in ordine opposto si fermerebbero a vicenda.

* **R-G3-10** Il PATCH della riga manda solo i fatti (importo, date, riferimento). Sotto una validata, o su una riga arrivata
  da un file, `fn_modifica_riga_contabile` rifiuta anche il solo `motivo_sospeso`: il motivo di una sospesa o di una
  scartata si cambia con `fn_cambia_stato_riga_contabile`, chiedendo lo stato che ha già.

### 15.7 La costruzione (2026-12-15)

| ChangeSet | Che cosa |
| --- | --- |
| `20261214-70`, `-71` | `nascita_ammessa` sul catalogo; i due `CHECK` (due decimali, motivo solo con la forzatura), con la preCondition che ferma dove una riga li viola |
| `-72`, `-73` | I guard della nascita e del cliente |
| `-74` | `fn_prendi_lucchetti_fatture` |
| `-75` | I due lettori del dichiarato leggono lo stato della distinta fuori dalla row security |
| `-76`, `-77`, `-78` | Guard della rata (capienza sul documento, lucchetto), guard delle colonne del verbo (`fondo_source_id`), annuncio del ripensamento senza rata |
| `-79`, `-80` | I building block dei verbi; `script.fn_check_riga_contabile_lavorabile` e `script.fn_check_riga_contabile_modificabile` |
| `-81` | `fn_ripensa_righe` prende tutti i lucchetti prima di scrivere, e chiede la fattura al building block |
| `-82 … -86` | I cinque verbi |
| `-87` | `vw_vendite_contabili_righe_azioni`, con le due colonne della lavorazione e le due della correzione |
| `-88` (`90_end`) | La postura: righe in sola lettura per l'app, building block riservati. Stesse voci nel loop `20260205-41` e nel provisioning |
| `-89`, `-90` | Le fixture ammettono le righe; `dbops.fn_pgtap_crea_riga_contabile`, per una riga in uno stato in cui non si nasce |

**CSV:** `vendite_contabili_righe_stati` (mirror `20260821-30`), `codici_errore`, `messaggi_errore`, `azioni_riga`.
**pgTAP:** nuovo `test-righe-contabili-verbi-v1` (46 casi, tre da `/verifica-db` e tre da D-G3-1 e D-G3-2); 20 file passano dalle scritture dirette alle fixture;
`test-porta-pagamenti-postura-v1` e `test-rubinetto-primo-motivo-v1` aggiornati.
**Guide:** `gestione-dei-pagamenti`, `architettura-permessi-e-autorizzazioni`, `pgtap-come-si-scrive-un-test` aggiornate.
**Pagine `manual/`:** 13 nuove, 17 aggiornate. In `linee-guida-sql` corretta la regola sugli array: `colonna%TYPE[]` è
ammesso nel `DECLARE`, non nelle firme (provato su PostgreSQL 19).

**Oltre il disegno:** la sola `-90`. L'ha chiesta il guard della nascita: un test non può più far nascere una riga sospesa.

### 15.8 La prova sullo scratch, e l'apply (2026-12-15)

* I 21 changeSet coi CSV simulati: eseguiti per intero, in `ROLLBACK`, catalogo identico dopo. La preCondition della `-88`
  risulta «attesa 5, avuto 0»: lì si legge il database prima che i verbi esistano; all'apply ci sono già.
* `test-righe-contabili-verbi-v1` 46 su 46. Verdi ripensamento (30 e 18), abbinamento alla rata (17), saldi (17 e 18),
  fondo eseguito (14), nota di credito (13), registro delle azioni (8).
* **Prova larga**, 701 pgTAP su catalogo, errori e pagamenti, con e senza il giro. Un rosso vero:
  `script/test-rubinetto-primo-motivo-v1`, che conta le funzioni sull'helper del primo motivo: 75 → **78**, per i tre verbi
  che sollevano la check della lavorazione. Aggiornato, 7 su 7.
* Rossi per costruzione, perché la prova gira da proprietario (permessi e perimetro): `test-porta-pagamenti-postura-v1`
  (5–9, 11, 12, 15), `test-distinta-numerazione-registro-v1` (18, 19), `test-registrazione-presidi-v1` (14),
  `test-righe-guard-distinta-vista-dalla-fattura-v1` (2, 4), `rls/test-rls-pagamenti-perimetro` (9 casi).
* **Dopo l'apply, come app** (2026-12-15): rosso il caso 4 di `test-righe-guard-distinta-vista-dalla-fattura-v1`, per un
  difetto del test. Scriveva dalla fixture, che gira da proprietario, e il guard leggeva il numero della distinta.
  Dalla porta vera il numero non esce: i verbi rispondono `E_RIGA_CONTABILE_NON_TROVATA`. Il caso 4 ora prova i
  quattro verbi sulle cinque righe miste; da proprietario resta rosso il solo 2.
* **Controllo B-7** (famiglie di condizione per codice): nessun codice esistente cambia famiglia; nasce
  `E_RIGA_CONTABILE_DISTINTA_GENERATA`. La baseline non si tocca.

**Chiuso il 2026-12-15:** Tid ha applicato il giro, i pgTAP sono verdi come app e la doc è rigenerata.

⚠️ **Rosso atteso fino a R-G3-7:** `check_i18n_keys.py` trova quattro chiavi emesse dal DB e assenti dai locales,
`pagamenti.righe.lavora_reason.` + `distinta_annullata`, `distinta_generata`, `distinta_registrata`, `non_attiva`. Le
`pagamenti.righe.modifica_reason.*` sono composte dalla funzione e il controllo non le vede: vanno aggiunte lo stesso.

**Non provato sullo scratch:**

* **I permessi come app e la row security.** La prova gira da proprietario: lì i casi «permesso negato» e «B non vede» sono
  rossi per costruzione. Li ha confermati il runner, dopo l'apply.
* **Due sessioni che si aspettano.** Il pgTAP guarda che il lucchetto ci sia, non l'attesa fra due sessioni.

**Al giro 4:** lo spazio sulla fattura di destinazione di una compensazione (S-D5), e il lucchetto nella conferma della
sistemazione, che tocca due fatture. Anche
`vendite.fn_sync_contabili_fondo_fattura` prende i lucchetti delle fatture sorgenti uno alla volta, nell'ordine degli
atti e non della chiave: con un ripensamento contemporaneo sulle stesse fatture i due possono fermarsi a vicenda. Il
rimedio è lo stesso, `fn_prendi_lucchetti_fatture` su tutte prima di scrivere.
Dalla `/verifica` del BE/FE si aggiungono **R-DB-5** e **R-DB-6** (§15.11).

### 15.9 `/verifica-db` del giro 3 (2026-12-15)

Sessione di revisione separata, sul lavoro non committato. Nessuno dei 21 changeSet era ancora applicato, né su dbdev né
sullo scratch: le correzioni sono sul posto.

**Corretto:**

* [x] `fn_ripensa_righe` (`-81`): una destinazione con `motivo_forzatura` e senza `forzata` arrivava all'`INSERT` e
  violava il `CHECK` nuovo della `-71`, con un errore di vincolo grezzo. Si rifiuta nella prima passata con
  `E_PAGAMENTI_CHIAMATA_NON_VALIDA`, come nei verbi delle righe. Presidio: `test-ripensamento-righe-v1` caso 7, rosso
  prima della correzione.
* [x] `fn_crea_riga_contabile` (`-82`) e `fn_modifica_riga_contabile` (`-83`): un motivo di forzatura vuoto o di soli
  spazi chiedeva la forzatura, mentre `fn_abbina_riga_contabile` lo leggeva come non mandato. Ora i tre fanno lo stesso.
  Caso 41 di `test-righe-contabili-verbi-v1`, rosso prima.
* [x] Casi che mancavano in `test-righe-contabili-verbi-v1`: la rata dai verbi (42) e la forzatura che cade riabbinando
  (43), che la pagina di `fn_abbina_riga_contabile` dichiarava già provata. L'intestazione del caso 32 nominava
  `POSTATA` dove il test prova `IMPORTATA`.
* [x] `COMMENT` di `nascita_ammessa` (`-70`): nascono in uno stato lavorato tutte le righe di un ripensamento, storno
  compreso, non le sole destinazioni.
* [x] Pagine indietro: `vw_eccedenze_da_sistemare` e `vendite/fatture_scadenze` dicevano ancora che una riga senza rata
  non incontra la capienza. Lo dice anche il `COMMENT` di `vendite.fn_genera_scadenze_fattura`: M17, al giro dei metadati.
* [x] «Guide verificate» del §15: mancavano tre guide e una nota.

**Decise da Tid il 2026-12-15, tutte e due (a), e costruite:**

* [x] **D-G3-1, il pulsante «Correggi» sotto una validata.** `MODIFICA_RIGA_CONTABILE` mostra le stesse due colonne di
  abbina e cambia stato (`lavorazione_blocco_reason`, `_key`). Sotto una `VALIDATA` compilata a mano quelle colonne sono
  vuote, perché abbinare si può; ma correggere i fatti è rifiutato dal guard del contenuto
  (`E_RIGA_CONTABILE_DISTINTA_VALIDATA`, casi 27 e 31). Il pulsante resta acceso e il clic dà errore, contro
  linee-guida-sql §12.5.4 («Un verbo, le sue colonne»).
  * ✅ **(a), decisa.** Una check sua, `script.fn_check_riga_contabile_modificabile`: i motivi della lavorazione più
    `DISTINTA_VALIDATA`. Il verbo la solleva, la vista la mostra con due colonne sue, il registro la nomina. È un
    building block nuovo, e tocca `-80`, `-83`, `-87`, `azioni_riga.csv`, e R-G3-3 e R-G3-7 (una famiglia di chiavi in più).
  * (b) Resta com'è: il BE spegne «Correggi» leggendo lo stato della distinta, cioè riscrive la regola a video.
* [x] **D-G3-2, i fatti di una riga arrivata da un file.** `fn_modifica_riga_contabile` corregge importo e date anche
  sotto una distinta `AUTOMATICA`, pure validata, perché il congelamento vale solo per la manuale. Il messaggio di
  `E_RIGA_CONTABILE_DISTINTA_NON_MANUALE` dice invece che quella distinta è la copia di un file e non si modifica. Q28 ha
  deciso che le righe di un'automatica **si abbinano**; sui fatti non si è espressa.
  * ✅ **(a), decisa.** Su un'automatica si decide (abbina, sospendi, scarta) e non si correggono i fatti: un importo
    diverso da quello del file non quadra più col file. Con D-G3-1 (a) è un motivo in più nella stessa check.
  * (b) I fatti si correggono anche lì, e cambia la frase del messaggio.

**La costruzione di D-G3-1 e D-G3-2 (2026-12-15):**

* [x] `script.fn_check_riga_contabile_modificabile` (`-80`, file rinominato): prima i motivi della lavorazione, poi quelli di
  `fn_check_riga_contabile_eliminabile_su_distinta`. Le due regole nuove erano già scritte lì («il contenuto si tocca solo
  su una manuale in bozza»), quindi nessuna terza copia: cambia la sola chiave i18n. Il suo `COMMENT` e la sua pagina
  dicono i due gesti.
* [x] `fn_modifica_riga_contabile` (`-83`) ne solleva il primo motivo; `vw_vendite_contabili_righe_azioni` (`-87`) ha
  `modifica_blocco_reason(_key)`; `azioni_riga.csv` e i registri degli errori allineati. La frase di
  `E_RIGA_CONTABILE_DISTINTA_NON_MANUALE` dice anche «non si correggono».
* [x] Casi 44 … 46 di `test-righe-contabili-verbi-v1`. Una `AUTOMATICA` oggi non nasce da nessuna porta: il 46 è un
  **presidio** sulla testata composta. Il ramo vero (verbo che rifiuta, abbinamento che passa, superficie) è provato sullo
  scratch, in `ROLLBACK`, col guard di nascita sostituito nella sola transazione di prova.
* **Conseguenza:** sotto una validata il verbo dei fatti non cambia più nemmeno il motivo di una sospesa. Lo fa il verbo
  dello stato, chiedendo lo stato che la riga ha già (caso 45, R-G3-10).

**Limite che resta:** il messaggio di `E_RIGA_CONTABILE_CLIENTE_DIVERSO` propone di riabbinare la riga. Sotto una
`GENERATA` non si può: se la fattura ancora in bozza cambia cliente fra l'atto e la registrazione, la distinta resta ferma
finché il cliente non torna quello di prima.

### 15.10 La risposta del team BE/FE: R-G3-1 … R-G3-10 (2026-12-15)

**Guide verificate** (`guide_coinvolte.py`): `gestione-dei-pagamenti`, `pgtap-come-si-scrive-un-test`,
`modello-documento-di-vendita`, `righe-del-documento`, tutte **coerenti**.

| Richiesta | Esito |
| --- | --- |
| R-G3-1, R-G3-8 | Il repository chiama i cinque verbi e rilegge la riga dall'id. Ritirati dal service lo stato di nascita, il cliente letto dalla fattura, «motivo solo con forzatura» e «rata senza fattura». `meta` e `billing_account_id` sono chiavi sconosciute (`400`). Policy d'errore rigenerate, tre ripieghi nuovi e due frasi cambiate |
| R-G3-2 | `ABBINATA` non si chiede più a `stato/`. Nessuno la chiedeva: il frontend passava già da `abbina/`. Resta fra le **uscite** che la matrice mostra, perché è lei ad accendere «Abbina» |
| R-G3-3, R-G3-7 | Abbina, cambio di stato e «Modifica» si spengono dal registro delle azioni. «Modifica» è una voce nuova nel kebab della riga, solo nel drawer della distinta. Le sei chiavi dei motivi ci sono in italiano e in inglese |
| R-G3-4 | Il dialogo del ripensamento nomina il documento e il suo residuo quando la rata manca |
| R-G3-5 | Nessun codice: il primo tentativo parte sempre senza forzatura, e la domanda torna da sola |
| R-G3-6 | Il livello `TUTTO` era già vero: stesso cancello d'area della testata (R-G2a-4). Test sui verbi e sulle fixture; `api_pagamenti.md` aggiornata, col ritorno da abbinata a da abbinare tolto |
| R-G3-9 | `da-rate/` scrive in ordine di fattura e risponde nell'ordine della richiesta |
| R-G3-10 | Il PATCH accetta i soli fatti, più la forzatura |

**Trovato e corretto.** In `AbbinaRigaDialog` il pulsante restava spento quando la fattura scelta era quella già scritta
sulla riga, in **qualunque** stato. Una sospesa conserva la fattura come proposta, quindi non si poteva abbinare proprio a
quella. Ora «già abbinata così» vale solo per una riga `ABBINATA`.

**Da sapere.**

* Un payload che il frontend non produce (motivo senza forzatura, rata senza fattura) ora risponde
  `E_PAGAMENTI_CHIAMATA_NON_VALIDA`, tecnico (500), e non più un `400`: la regola è del verbo.
* `E_RIGA_CONTABILE_CLIENTE_DIVERSO` dice di riabbinare la riga. Su una `ABBINATA` la stessa fattura risulta già scelta, e
  a video si passa da «Sospendi» e poi «Abbina»: la riga non porta il cliente attuale della fattura, e il dialogo non può
  accorgersi che è cambiato.

**Prova.** `apps.pagamenti` col DB vero, 290 verdi; guardrail dei codici d'errore verdi. Vitest di `pagamenti`, 91 verdi;
build del frontend e `check_i18n_keys.py` puliti. **Non fatta:** la prova a video con un operatore.

### 15.11 `/verifica` del lavoro BE/FE sul giro 3 (2026-12-15)

Sessione di revisione separata, sul lavoro non committato.

**Corretto:**

* [x] Un importo a **zero** o con **più di due decimali** (`chk_vendite_contabili_righe_importo_non_zero`,
  `…_importo_centesimi`, quest'ultimo nato col giro 3) tornava come «Violazione di vincolo sulla distinta contabile»,
  senza il campo. Ora la frase dice che cosa correggere e il campo `importo` si accende, alla nascita e in modifica.
  Presidio: `test_un_importo_non_valido_dice_quale_campo_e_perche`, sul DB vero.
* [x] Rimandi rimasti indietro: un nome di test nel service, `STATO_RIGA_ABBINATA` in `api_pagamenti.md`, il commento del
  readonly in `DistintaDrawer` (diceva ancora che sotto la chiusa le righe si lavorano).
* [x] `contabile_righe_lavorabili` **tolto** dalla riga della coda `righe/` (ok Tid, 2026-12-15): col giro 3 il frontend non
  lo legge più, e lì era sempre vero perché la coda filtra sulla stessa bandiera. Il filtro resta.

**Richieste alla sessione DB, per il giro 4:**

* **R-DB-5, l'ordine dei lucchetti di `da-rate/` non è quello del ripensamento.** R-G3-9 chiede le righe ordinate per
  fattura, e il BE le ordina per `fattura_id`. `fn_prendi_lucchetti_fatture` ordina invece per **chiave**,
  `hashtext(fattura_id)`: i due ordini non coincidono. Due `da-rate/` fra loro sono a posto; un `da-rate/` in una
  transazione sola e un `ripensa/` sulle stesse fatture possono ancora fermarsi a vicenda. Il BE non può rimediare: la
  chiave è del DB, e il building block è riservato al proprietario. Serve una porta che prenda i lucchetti di tutte le
  fatture prima del giro, o un verbo che riceva l'elenco delle righe. È letto sul codice, non provato con due sessioni.
* **R-DB-6, l'importo zero su una riga con la fattura riceve una domanda sbagliata.** Il guard della capienza parla prima
  del `CHECK`: «un importo di 0.00 non ci rientra», **confermabile**. Chi conferma incontra poi il rifiuto vero. Il guard
  tace già su un importo `NULL` per lasciar parlare il `NOT NULL`: lo stesso vale per lo zero.

## 16. Il giro 4 — rilettura critica prima del disegno (2026-12-15)

Riletto sulla doc rigenerata dopo il giro 3. I fatti marcati 🧪 sono provati sullo scratch, in `ROLLBACK`, con la fixture di
`test-sistemazione-annullo-riporto` (fattura da 100 con 200 registrati, eccedenza 100). Girava da proprietario: la prova dice
che cosa calcolano le funzioni, non i permessi.

**Guide verificate** (`guide_coinvolte.py --oggetti` su 11 oggetti, nessun orfano):

| Guida | Esito |
| --- | --- |
| `gestione-dei-pagamenti` | **guida indietro**: dei quattro «non copre» delle eccedenze, quello sul riporto dice solo del segno, mentre il credito non arriva affatto. Si aggiorna col giro |
| `termini-di-pagamento`, `architettura-permessi-e-autorizzazioni`, `pgtap-come-si-scrive-un-test` | nominano un oggetto ciascuna: da rileggere al disegno |

### 16.1 Che cosa regge

* **S-D1** 🧪 due compensazioni da 100 sulla stessa eccedenza di 100 si confermano tutte e due.
* **S-D5** 🧪 100 si compensano su un documento che ne deve 10, senza segnale.
* **S-D8** 🧪 un documento a totale zero con 50 registrati ha saldo -50 e non compare nell'elenco. Dopo il giro 3 una riga ci
  arriva solo forzata, ma ci arriva.
* **S-D6, S-D7, S-D9 … S-D13**: i corpi sono ancora quelli del censimento. Le decisioni Q14 … Q18 restano.

### 16.2 Che cosa non regge nelle correzioni proposte

**S-D2: cambiare il segno non basta, il riporto non arriva al cliente.** 🧪 Il totale della fattura di destinazione somma
`vendite.fatture_fondi_fattura`. Quella riga la scrive solo `fn_applica_fondi_fattura`, per i fondi `DISPONIBILE`; la
conferma del riporto crea il fondo già `ASSEGNATO` e la riga non la scrive. Dopo conferma e ricalcolo:

| Caso | Fondi sulla destinazione | Riga sull'origine | Esito |
| --- | --- | --- | --- |
| Oggi | 0 | +30 | Il cliente non riceve il credito, e registrando la distinta l'eccedenza **cresce** da 100 a 130 |
| Col solo segno (§6.4) | 0 | -30 | L'eccedenza scende e il credito **sparisce** |
| Segno e riga sulla destinazione | -30 | -30 | Giusto |

Quindi la frase del §6.4 «addebita 50 al cliente sulla destinazione» è falsa. La conferma deve scrivere fondo, riga sulla
destinazione e ricalcolo, nella stessa transazione; l'annullo deve ricalcolare dopo aver tolto la riga.

**Conseguenza: la riga sulla destinazione deve nominare il suo fondo.** 🧪 `fn_applica_cancellazione_fondo_fattura` la toglie per
coppia destinazione e origine, perché la tabella non ha `fondo_source_id`. Con due riporti dalla stessa origine alla stessa
destinazione, annullarne uno toglie tutte e due le righe. Serve la colonna, scritta da tutti e due gli scrittori, e la
primitiva che cancella per quella.

**Il riporto accetta una destinazione già definitiva.** 🧪 Si conferma, ma quel totale non può più cambiare. → D-G4-1.

**S-D1: «saldo meno in lavorazione meno i fondi manuali» sbaglia in due modi.**

* 🧪 `in_lavorazione` è una somma algebrica. Compensazione confermata (-100) più un incasso nuovo dichiarato (+100) danno
  zero: l'eccedenza torna disponibile e si rimborsa due volte.
* 🧪 Dopo il ricalcolo della destinazione il fondo ha anche la sua riga in lavorazione: toglierli tutti e due conta il
  riporto due volte e rifiuta atti giusti.

La formula: **eccedenza disponibile = |saldo| meno ciò che è già impegnato nello stesso verso del saldo**, cioè le righe in
lavorazione di quel verso più i fondi `ASSEGNATO` che non hanno ancora una riga viva, mai sotto zero. Un incasso dichiarato
e non registrato non la aumenta.

**Il lucchetto.** Il §6.4 chiede `FOR UPDATE` sulla fattura d'origine. Dal giro 3 la fila è `fn_prendi_lucchetti_fatture`, e un
`FOR UPDATE` non aspetterebbe chi usa quella: si prendono lì, insieme, origine e destinazione.

**S-D8: cambia anche `chi_e_in_credito`.** Oggi lo dice il segno del totale, che a zero risponde `AZIENDA`. Lo dice il segno
del saldo: negativo, il cliente. Sui documenti a totale diverso da zero la risposta non cambia.

**Q14 vale nei due stadi del nucleo**, movimenti e righe in lavorazione: nel secondo c'è la stessa regola «verso contrario,
tutto sulla prima». Corretto solo il primo, la rata cambierebbe risposta al momento della registrazione.

**Q17 ha un limite da scrivere.** Con la policy `CLIENTE` sui soli movimenti, `saldo` e `incassato` diventano veri, ma
`in_lavorazione` per il cliente è sempre zero, perché le righe restano interne. È ciò che Q17 ha deciso: la pagina dei saldi
lo dichiara, e il portale non mostra quella colonna.

### 16.3 Le decisioni

**D-G4-1 — su quale fattura si riporta un credito?** ✅ Decisa da Tid, 2026-12-15: **(a)**.

* **(a), raccomandata: solo su una fattura ancora modificabile** (lo stato non congela il fiscale). Su una già emessa la
  conferma rifiuta e indica la compensazione, che è lo strumento per due documenti fermi.
* (b) anche su una emessa, trasformando il riporto in compensazione: due nomi per lo stesso atto.

**D-G4-2 — il credito può superare il totale della destinazione?** ✅ Decisa da Tid, 2026-12-15: **(a)**, con la
condizione 7 della numerazione su `totale_doc`.

⚠️ La prima stesura raccomandava di no, perché «una fattura col totale negativo non si numera». Tid: si numerano anche le
fatture negative. Verificato:

* Un documento di **righe** negative si numera, come nota di credito: la natura la dà `fn_lotto_natura_dal_segno`, dalla somma
  delle attività. Su dbdev ce n'è una (2026-12-15).
* Il **credito riportato** non passa di lì: il fondo entra dopo, nel totale a pagare, e la natura resta `FATTURA`. 🧪 Righe per
  10 e credito di 30: totale documento 10, a pagare -20, rata unica da -20, e la numerazione **rifiuta**
  (`E_FATTURA_NON_NUMERABILE_INCOERENTE`, condizione 7).

A sbagliare è la condizione 7: confronta la natura con `totale_a_pagare`, che comprende i fondi. La natura è fiscale e riguarda
`totale_doc`: quella fattura vende per 10, e il credito riguarda solo come si salda. `brief-design-note-credito-resi` scriveva
già l'invariante così (`TD04 ⟺ totale_doc < 0`); la condizione del 2026-08-18 l'ha spostato sul totale a pagare.

* **(a), raccomandata: sì, il credito può superarlo**, e la condizione 7 guarda `totale_doc`. **Rivede** la condizione del
  2026-08-18. Vale nei due versi: anche una nota di credito con un debito riportato più grande si numera. Ciò che avanza resta un
  credito del documento, come su una nota di credito.
* (b) no, la conferma rifiuta: l'operatore deve spezzare il credito.

Da chiedere al team BE/FE, nella richiesta del giro 4b: che cosa scrivono l'XML e la stampa per una fattura con `totale_doc` positivo e
`totale_a_pagare` negativo. Il design delle note di credito prevedeva `abs()` sull'importo: qui farebbe risultare un debito.

### 16.4 La divisione proposta

⚠️ Il 4a è chiuso (§17). Il 4b si lavora dal §19 del documento vivo.

| Giro | Contenuto | Perché |
| --- | --- | --- |
| **4a**, i saldi | Nucleo unico per documento e rate (Q16, S-D9, S-D10), Q14 nei due stadi, eccedenza e eccedenza disponibile in una sede sola, S-D8, Q15, `STABLE` (Q18), policy `CLIENTE` (Q17) | Solo letture. Gli atti del 4b leggono da qui |
| **4b**, gli atti | Conferma: eccedenza disponibile, lucchetti su due fatture, spazio della destinazione con `script.fn_check_importo_in_capienza` (S-D5). Riporto intero: segno, riga, `fondo_source_id`, ricalcolo, annullo, D-G4-1, D-G4-2 (la condizione 7 di `fn_assign_numero_fattura` su `totale_doc`, con la guida `fatturazione` e la pagina `manual/` della funzione). S-D13. I lucchetti ordinati in `fn_sync_contabili_fondo_fattura` | Tocca anche `vendite`: i fondi automatici passano dagli stessi oggetti |

**pgTAP da costruire:** i casi 🧪 di questa sezione, e il riporto fino alla registrazione della distinta del fondo. Quello di
oggi si ferma alla nascita del fondo, e per questo era verde.

**Col team BE/FE:** il giro 4 non aspetta R-G3 e non cambia firme. Cambiano il segno di `eccedenza_cliente` (Q15), i documenti
a totale zero in elenco, e i rifiuti nuovi della conferma: la richiesta si scrive al disegno.

## 17. Il giro 4a — i saldi (2026-12-15)

Solo letture: nessun dato cambia e nessuna firma cambia. Chiude Q14, Q15, Q16, Q17, Q18 e S-D6 … S-D12.

**Guide verificate** (`guide_coinvolte.py --oggetti` sugli oggetti del giro, 2026-12-16):

| Guida | Esito |
| --- | --- |
| `gestione-dei-pagamenti` | **guida indietro**, aggiornata nel giro: il verso contrario, l'eccedenza e la sua parte disponibile, la posizione netta, la veste del cliente |
| `architettura-multi-face-auth` | **guida indietro**, aggiornata nel giro: `pagamenti` fra gli schemi con la RLS, i movimenti fra le policy `CLIENTE`. Lo script non la trova da questi oggetti: descrive le policy |
| `termini-di-pagamento` | **coerente**: rimanda al saldo della rata e non ne descrive l'imputazione |
| `configurazione-liste` | **coerente**: l'etichetta estesa è il tooltip della colonna, e il giro ne cambia il testo |

Orfani: `vendite.fn_saldo_sorgente_fondo` e `vendite.fn_fondo_fattura_proponibile`, dettagli interni del fondo fattura.

### 17.1 Che cosa nasce

| File | Che cosa | Chiude |
| --- | --- | --- |
| `20261214-91` | `fn_get_righe_in_lavorazione`: quali righe sono «in lavorazione», scritto una volta. `fn_get_importi_fatture`: registrato, cassa e dichiarato per fattura e rata | Q16, S-D9 |
| `-92` | Il nucleo delle rate legge quegli importi. Un importo senza rata di verso contrario toglie prima l'eccesso dalle rate oltre il dovuto, dalla più vecchia; il resto alla prima. Nei due stadi | Q14, S-D6 |
| `-93` | `fn_get_saldi_fatture`, il nucleo del documento per insiemi. `fn_get_saldo_fattura` ne è la porta. Le tre porte dei saldi sono `STABLE` | Q16, Q18, S-D12 |
| `-94` | `fn_get_eccedenze_fatture`: eccedenza, parte disponibile e verso in una sede sola | S-D8, base di S-D1 |
| `-95` | `vw_eccedenze_da_sistemare`: una chiamata per l'elenco intero, i documenti a totale zero, `eccedenza_cliente` netta, colonna nuova `eccedenza_disponibile` | Q15, S-D7, S-D8, S-D10 |
| `-96` | `vendite.fn_saldo_sorgente_fondo` legge le righe dalla sede unica (prima la sua copia non filtrava la distinta finale); lei e `fn_fondo_fattura_proponibile` sono `STABLE` | S-D9, Q18 |
| `-97` | La policy `rls_vendite_movimenti_ba_ownership`: il cliente legge i movimenti delle sue fatture | Q17, S-D11 |
| `lista_colonna.csv`, id 609 | L'etichetta estesa di `eccedenza_cliente` dice «posizione netta» | Q15 |

### 17.2 Che cosa si è visto costruendo

* **La somma delle rate non era il documento su due colonne.** Corretto insieme a Q14: l'incassato si arrotondava rata per
  rata e poteva perdere un milionesimo; i movimenti senza rata che si annullano fra loro davano cassa e `has_movimenti` al
  documento e a nessuna rata. Ora l'invariante vale su tutte e quattro le colonne, e un caso pgTAP la chiede su ogni fixture.
* **Il «resto» può dividersi diversamente alla registrazione.** Quando un importo contrario supera l'eccesso, il resto va alla
  prima rata in entrambi gli stadi, come deciso in Q14. Con altre righe senza rata in lavorazione la divisione fra le rate può
  cambiare al momento della registrazione; la somma no. È scritto nella pagina di `fn_get_saldi_rate`.
* **La volatilità non costa niente ai guard.** Un trigger o un verbo `VOLATILE` che chiama una `STABLE` le passa lo snapshot
  della propria istruzione: la riga scritta prima si vede. I pgTAP dei guard di capienza e dei fondi danno gli stessi esiti.

### 17.3 Che cosa resta scoperto fino al giro 4b

* La conferma misura ancora l'eccedenza per conto suo: un documento a **totale zero** è in elenco, ma la conferma lo rifiuta.
* `eccedenza_disponibile` **informa e non ferma**: due atti sulla stessa eccedenza si confermano ancora tutti e due (S-D1).
* Il fondo di un **riporto** confermato nasce col segno opposto al credito (S-D2), quindi non riduce la parte disponibile.

### 17.4 La richiesta al team BE/FE, dopo l'apply

⚠️ **Ancora aperta**: si lavora e si risponde al §18 del documento vivo.

Nessuna rottura: le colonne di oggi restano, con gli stessi tipi.

* **R-G4a-1 — `eccedenza_cliente` può essere negativa.** È la posizione netta: positiva a credito del cliente, negativa a suo
  debito. Il drawer (`frontend/src/pagamenti/components/SistemazioneDrawer.vue:363`) e l'etichetta
  `pagamenti.eccedenze.col_eccedenza_cliente` (`it.json`, `en.json`) dicono «Eccedenza cliente»: si propone «Posizione netta
  cliente». L'ordinamento predefinito (`eccedenza_cliente` decrescente: `views.py:1177`, `sistemazioni_service.py:98`,
  `pagamenti_repository.py:2110`) mette in fondo i clienti a debito: è un ordine coerente, da confermare a video.
* **R-G4a-2 — I documenti a totale zero entrano nell'elenco.** Fino al giro 4b la conferma li rifiuta: il messaggio della
  conferma arriva all'operatore com'è.
* **R-G4a-3 — La colonna `eccedenza_disponibile`.** La vista la espone già, e il repository legge `v.*`. Per mostrarla servono
  la chiave i18n e poi la riga di `ui.lista_colonna`: quando la chiave c'è, il seed lo fa la sessione DB. Nel drawer conviene
  come importo proposto al posto di `eccedenza`.
* **R-G4a-4 — I testi del backend sul saldo del documento.** Nessun codice cambia. Elenco chiuso:
  * `backend/apps/pagamenti/db/pagamenti_repository.py:1425-1439`: `fn_get_saldo_fattura` ora è `STABLE`, e non chiama più
    `fn_get_saldo_fattura_contabili`; tutte e due leggono le righe da `fn_get_righe_in_lavorazione`. Il divieto di unirle
    resta giusto: la seconda lettura non serve a nessuno.
  * `docs/it/backend/pagamenti/manual/api_pagamenti.md` §5, sul saldo del documento: «la sorella `_contabili` la chiama al suo
    interno» non è più vero.
  * La stessa pagina, `GET …/eccedenze/`: manca la colonna `eccedenza_disponibile`, `eccedenza_cliente` è la posizione netta col
    segno, e in elenco entrano i documenti a totale zero.
* **Da sapere, per il portale:** con la veste `CLIENTE` saldo e incassato sono veri, `in_lavorazione` è sempre zero. Quella
  colonna non si mostra al cliente.

### 17.5 La prova sullo scratch, e che cosa resta a Tid

Provato da proprietario, in `ROLLBACK`, coi sette file in ordine:

* due file pgTAP nuovi, 27 casi: `test-saldi-nucleo-unico-v1` (19) e `test-rls-movimenti-cliente-v1` (8, runner owner; senza
  la policy tre casi sono rossi);
* 25 file del blocco (saldi, rate, ripensamento, verbi delle righe, sistemazioni, fondi, RLS, postura): stessi esiti senza e
  con i changeSet. Quattro hanno rossi anche **senza**: i test di perimetro e di permesso, da proprietario;
* equivalenza sui dati di dbdev, coi corpi nuovi in `pg_temp`: 21 rate e 26 documenti, zero differenze. ⚠️ Nessuno di quei
  documenti ha un'eccedenza: i casi nuovi li prova solo la fixture.

I tipi: firme, `RETURNS TABLE` e `COMMENT` sono ancorati con `%TYPE`. Restano nudi, con la ragione accanto, gli array in firma
(`%TYPE[]` lì non è sintassi), i conteggi, i booleani, il jsonb delle ipotesi e l'etichetta `chi_e_in_credito`.

Resta a Tid, nell'ordine: l'apply su dbdev e scratch; i pgTAP come app; la doc rigenerata,
che porta le quattro pagine nuove; il commit.

### 17.6 Come riparte il giro 4b

⚠️ Il giro 4b riparte dal §19 del documento vivo.

Il contenuto è quello del §16.4. In più, da qui: la conferma legge `fn_get_eccedenze_fatture` e perde la sua copia della regola,
e col segno giusto del riporto la parte disponibile lo conta senza altre modifiche. Entrano anche R-DB-5 e R-DB-6 (§15.11).
Riscrivendo `vendite.fn_applica_fondi_fattura`, si corregge anche il commento nel corpo che chiama `VOLATILE` la funzione della
capienza.

### 17.7 `/verifica-db` del giro 4a (2026-12-16)

Sessione di revisione separata, sui file non committati. Nessun difetto nelle formule, nella policy o nei due pgTAP nuovi; su
dbdev `20261214-91 … -97` non sono applicati. Corretti i testi rimasti indietro:

* [x] `-93`: il `COMMENT` di `script.fn_get_contabile_stato_origine` nominava come lettori del dichiarato i due che ora passano da
  `fn_get_righe_in_lavorazione`. Corretta anche la sua pagina.
* [x] `-96`: il `COMMENT` di `vendite.vw_fondi_fattura_da_decidere` diceva la proposta `VOLATILE`, e la tabella dei fondi senza RLS.
  La RLS c'è, con due policy: era falso già prima del giro. Corretta anche la pagina.
* [x] La pagina di `vw_saldi_rate` diceva ancora che il cliente riceve saldi falsi.
* [x] La pagina di `fn_applica_fondi_fattura` ragionava sulla capienza come funzione `VOLATILE`.
* [x] «Guide verificate» del §17, che mancava, e R-G4a-4 (§17.4), che nominava un commento solo.

**Verificato e a posto:** chi chiama le funzioni diventate `STABLE` (nessuno scrive e rilegge nella stessa istruzione);
gli attributi vivi delle funzioni riscritte (§13.7); l'ordine da zero della policy, le cui funzioni nascono il 2026-12-03.

**La prova**, da proprietario in `ROLLBACK`: 79 file pgTAP senza e con i changeSet, nessuna regressione; i 12 file con rossi hanno
gli stessi nei due casi. Dopo le correzioni, che toccano solo `COMMENT`, 7 file rilanciati e verdi.

**Non verificato:** i pgTAP come app; il caricamento della riga 609 di `lista_colonna.csv`; la ricostruzione da zero; i tempi di
`vw_eccedenze_da_sistemare` su molti documenti.

### 17.8 L'apply e la chiusura (2026-12-16)

* [x] `20261214-91 … -97` e la riga 609 di `lista_colonna.csv` applicati da Tid. Su dbdev riletti sul catalogo: i sette
  changeSet `EXECUTED`, la policy `rls_vendite_movimenti_ba_ownership`, le letture dei saldi `STABLE`, l'etichetta estesa che
  dice «posizione netta». Chiude uno dei «non verificato» del §17.7.
* [x] pgTAP verdi e doc auto-generata rigenerata (Tid).
* Restano non misurati i tempi di `vw_eccedenze_da_sistemare` su molti documenti (§19.5 del documento vivo).
