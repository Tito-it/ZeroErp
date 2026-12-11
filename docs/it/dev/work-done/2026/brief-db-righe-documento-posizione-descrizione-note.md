# Brief DB — Le righe del documento: posizione, descrizione e note che viaggiano fino alla fattura

## ⏭️ Chi riparte — aggiornato al 2026-12-11

**Nessuno: il brief è chiuso e archiviato il 2026-12-11 (Tid).** Il giro della testa del kit è provato a video da Tid,
e le suite sono lanciate (§15.11). Nessun debito residuo; ciò che è fuori perimetro è al §12.1.
⚠️ Fino al 2026-12-11, prima della prova a video, qui c'era «Tid col riavvio del BE, la prova a video e il commit».
⚠️ Fino al 2026-12-11 qui c'era «il team BE/FE con le righe 1-5 del §15.6, e la riga 1 è urgente» (l'apply del
2026-12-10 era venuto prima della riga 1).
⚠️ Fino all'apply del 2026-12-10 qui c'era «il team BE/FE con le righe 1-3, poi Tid con l'apply».
⚠️ Fino al 2026-12-10 notte, prima della verifica, qui c'era «Riparte: Tid con `/verifica-db`».
⚠️ Fino al 2026-12-10 notte qui c'era «Tid col via e col range dei changeSet»: dati lo stesso giorno
(da `20261210-20` a `-35`).
⚠️ Fino al 2026-12-10 sera qui c'era «la sessione DB … a partire dai nomi del contratto che il BE aspetta»: scritti
al §15.6, con la ricognizione del giro.
⚠️ Fino al 2026-12-10 qui c'erano «il team BE/FE con le righe 4 e 7 del §7» e «lo script una tantum delle copie» (lanciato
da Tid il 2026-12-10), poi il commit delle righe 4 e 7 e la loro prova a video (fatti lo stesso giorno).
⚠️ Fino al commit del 2026-12-09 notte qui c'erano anche «il commit delle righe 5, 5-bis e 3 del §7» e «la prova a
video della riga 3» (fatta da Tid, poi il commit).
⚠️ Fino al 2026-12-09 notte, prima dell'estrazione di `useNoteDocumento`, qui c'era anche «la proposta di BB della riga 3».
⚠️ Fino al 2026-12-09 notte, prima della riga 3, qui c'erano «il commit delle righe 5 e 5-bis» e «il team BE/FE con
le righe 3, 4 e 7».
⚠️ Fino al 2026-12-09 notte qui c'erano anche le decisioni D-KT-1 e D-KT-2 fra quelle di Tid.
⚠️ Fino al 2026-12-09 notte qui c'era la 5-ter fra le righe aperte del team BE/FE: l'analisi è fatta, la proposta è
al §15.
⚠️ Fino al 2026-12-09 sera, dopo la riga 5, qui c'era «il commit della riga 5» e la 5-bis fra le righe aperte.
⚠️ Fino al 2026-12-09 sera qui c'era «il team BE/FE con le altre righe aperte del §7», con la riga 5 fra quelle.
⚠️ Fino al commit del 2026-12-09 notte qui c'era «il commit del passo BE/FE del §14.4 (fatto, da committare)», prima «il team BE/FE con il §14.4»; fino al 2026-12-09 sera «Tid con apply, pgTAP e doc di `20261208-72 … -80`», prima «la sessione DB con D-SP-1 (a)», prima «le righe 6, 2 e 2-bis … da committare»; prima ancora «Riparte: il team BE/FE con la riga 6
del §7». Tutto il lato DB è
applicato, verde e committato il 2026-12-09: il lotto D, la guida delle righe del documento con le guide che la
richiamano, `20261208-60` (le note di riga nella revisione dell'offerta, §12.4), e il pgTAP dei resi rimasto
indietro dal giro 1 (§12.3). Il lotto D è verificato, applicato su dbdev, coi
pgTAP verdi e la doc rigenerata il 2026-12-09 (§13.4): la funzione delle note da stampare, i sei standard nella
forma nuova, lo script una tantum delle copie, i pgTAP e la doc. Dall'apply gli standard dei sei tipi rispondono 409
`E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA` finché il BE con la riga 6 (fatta il 2026-12-09) non gira: serve il
riavvio. Q-LD-1 … Q-LD-7 le ha decise
Tid il 2026-12-09, tutte come proposto (§13.2); la verifica ha tolto `ordine_stampa` (Tid, (b), §13.4). ⚠️ Fino al
2026-12-09 qui c'era «Riparte: Tid con `/verifica-db` di `20261208-60` … e col commit del lotto D», prima «Tid con
`/verifica-db` del lotto D», prima «Tid con Q-LD-1 … Q-LD-7», e prima
ancora «la sessione DB con l'analisi del lotto D». I giri 1
e 2 (lotti A, B, C e V-C-1) sono applicati su dbdev, verdi e committati (`20261208-08 … -47`, `-53 … -56`; ultimo
commit `63d4e5d83`, PR #400).

Il 2026-12-09 la storia del brief (censimento, guide, decisioni e le due analisi critiche, garanzie ritirate, giro 1,
lotti A, B, C, V-C-1, le righe chiuse del §7) è passata nell'archivio
[brief-db-righe-documento-posizione-descrizione-note-storia](brief-db-righe-documento-posizione-descrizione-note-storia.md),
con la numerazione originale. Qui restano il problema (§1), le righe aperte del passo BE/FE (§7), ciò che serve per
ripartire (§12) e il lotto D (§13).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | sessione DB | ✅ 2026-12-09 Analisi del lotto D: la forma dei dati delle note nella stampa, la forma nuova, l'ordine dei passi, le copie degli emittenti; le guide con esito | §13 | — |
| 2 | Tid | ✅ 2026-12-09 Q-LD-1 … Q-LD-7, tutte come proposto; il via | §13.2 | 1 |
| 3 | sessione DB | ✅ 2026-12-09 Lotto D scritto e provato (`20261208-57 … -59`, due pgTAP nuovi, due corretti, lo script delle copie, la doc) | §13.4 | 2 |
| 3-bis | Tid | ✅ 2026-12-09 `/verifica-db` (tolto `ordine_stampa`, presidio di F1 e F2), apply, pgTAP verdi, doc rigenerata, commit | §0 fase 3 | 3 |
| 4 | team BE/FE | ✅ 2026-12-09 La riga 6 (le note nei dati della stampa, i sei builder nella forma nuova) | §7 | — |
| 4-ter | Tid | ✅ 2026-12-09 Commit delle righe 6, 2 e 2-bis su `dev/backend-tid`. Riavvio: ✅ il BE di sviluppo gira dal 2026-12-10 11:51, quindi con la riga 6 | §7 riga 6 | 4 |
| 4-bis | Tid | ✅ 2026-12-10 Lo script una tantum delle copie degli emittenti: i sei tipi degli emittenti 32 e 44 pubblicati nella forma nuova, contratto e offerta compresi; stampe provate da Tid, la nota esce sulla carta | §13.4 | 4-ter |
| 4-quater | team BE/FE | ✅ 2026-12-10 Le righe 4 e 7, provate a video e committate; ✅ 2026-12-09 le righe 2 e 2-bis, committate; ✅ 2026-12-09 le righe 5, 5-bis e 3, provate a video e committate; ✅ 2026-12-09 la 5-ter analizzata, proposta al §15 | §7 | — |
| 5 | sessione DB | ✅ 2026-12-09 La guida delle righe del documento (D-RD-9-bis) e le guide che la richiamano (§12.4). Resta la suite intera (Tid), che non aspetta il BE | §12.4, §0 fase 5 | 3 |
| 4-quinquies | sessione DB | ✅ 2026-12-09 D-SP-1 (a): il verbo dello scambio per direzione, la vicina nella sezione, la sezione da una sede, le capability di riga (`20261208-72 … -80`, due pgTAP nuovi); `/verifica-db` fatta | §14 | — |
| 4-quinquies-bis | Tid | ✅ 2026-12-09 le decisioni del §14.2 confermate, il segnaposto `-81` tolto, apply, pgTAP verdi, doc rigenerata, commit | §14.2, §14.3 | 4-quinquies |
| 4-sexies | team BE/FE | ✅ 2026-12-09 D-SP-1: l'endpoint riceve la direzione, le frecce leggono le capability, il preventivo per sezione, il BE non chiama più il verbo per posizione; committato | §14.4 | 4-quinquies-bis |
| 4-septies | sessione DB | ✅ 2026-12-10 applicato e committato: il ritiro di `fn_documento_riga_sposta` e di `E_RIGA_POSIZIONE_FUORI_DOCUMENTO` (`20261210-30`, `-31` e il CSV dei codici: §15.9) | §15.7 | 4-sexies |
| 4-octies | Tid, poi team BE/FE | ✅ 2026-12-10 D-SP-2 (a): il pannello di smistamento del preventivo segue l'ordine del documento; fatta dal BE e committata | §14.7 | — |
| 4-nonies | Tid | ✅ 2026-12-09 D-KT-1 (a) e D-KT-2 (a), come proposto | §15.3 | — |
| 4-decies | sessione DB | ✅ 2026-12-10 La ricognizione del giro della testa del kit, coi nomi del contratto | §15.6 | 4-nonies |
| 4-undecies | Tid | ✅ 2026-12-10 Il via e il range, per il kit e per il ritiro (4-septies) | §15.6 | 4-decies |
| 4-duodecies | team BE/FE | ✅ 2026-12-11 Stampa e videata della fattura imparano l'ancora `KIT`; committato (`bc43887d6`) | §15.10 | 4-decies |
| 4-terdecies | sessione DB | ✅ 2026-12-10 Il giro della testa del kit: changeSet, pgTAP, guide; `/verifica-db` fatta | §15.7, §15.8 | 4-undecies |
| 4-terdecies-bis | Tid | ✅ 2026-12-10 Apply di `20261210-20 … -31` e `-33`, pgTAP verdi, doc auto-generata, commit | §15.7, §15.9 | — |
| 4-terdecies-ter | Tid, poi sessione DB | ✅ 2026-12-10 D-KT-3 (a): una testa sola quando i pezzi dicono due nomi del kit (`20261210-33`) | §15.8 | — |
| 4-quaterdecies | team BE/FE | ✅ 2026-12-11 La generazione legge `kit_descrizione`; i codici d'errore; committato (`bc43887d6`) | §15.10 | 4-terdecies-bis |
| 4-quindecies | Tid | ✅ 2026-12-11 Riavvio del BE, commit delle righe 1-5 (`bc43887d6`), prova a video | §15.10 | 4-duodecies, 4-quaterdecies |
| 5-bis | sessione BE/FE | ✅ 2026-12-11 Suite intera e archiviazione del brief | §15.11 | 4-quindecies |

Decisioni aperte di Tid: **nessuna**. Lavoro DB da committare: nessuno (`20261210-20 … -31` e `-33` applicati, verdi e committati il 2026-12-10; D-SP-2 (a) decisa e fatta il 2026-12-10, §14.7). Lavoro BE/FE da committare: nessuno (le correzioni delle due verifiche del §15.10 sono nel commit dell'archiviazione, 2026-12-11). La proposta di BB della riga 3 è accolta ed estratta
(`useNoteDocumento`, 2026-12-09).
D-KT-1 (a) e D-KT-2 (a) decise il 2026-12-09 (§15.3). Le righe 4 e 7 del §7 sono
committate il 2026-12-10, dopo la prova a video di Tid. Fino al 2026-12-09 notte: nessuno (le righe 5, 5-bis e 3 del §7
committate su `dev/backend-tid` il 2026-12-09 notte, dopo la prova a video di Tid). Le quattro scelte del giro D-SP-1 (a), §14.2, confermate il
2026-12-09. Lavoro BE/FE da committare: nessuno (il passo del §14.4, righe 1-4 e la parte BE della 5, committato su
`dev/backend-tid` il 2026-12-09). Lavoro da committare: nessuno lato DB (D-SP-1 (a), `20261208-72 … -80`, applicato, verde e committato il 2026-12-09;
il segnaposto `-81` tolto, §14.3). **D-SP-1** decisa il
2026-12-09: strada **(a)**, la vicina la sceglie il verbo del DB (§7 riga 2). Le altre chiuse (la D-RD-9-bis e le note nella revisione dell'offerta decise e fatte il 2026-12-09,
§12.4; la libreria `Markdown` nel backend autorizzata il 2026-12-09, Q-LD-4 (a)). Lavoro da committare: nessuno (le righe
6, 2 e 2-bis del §7 committate su `dev/backend-tid` il 2026-12-09, con la verifica e la richiesta D-SP-1). Il lato DB è tutto committato (commit del 2026-12-09:
lotto D, `20261208-60`, la guida nuova e le sette guide del §12.4, il pgTAP dei resi, questo brief e il suo
archivio `-storia`).

**Brief vicini verificati** (2026-12-07, riletti il 2026-12-09):

* [brief-db-immutabilita-parla-per-prima](brief-db-immutabilita-parla-per-prima.md) (chiuso e
  archiviato il 2026-12-08): vicino, non sovrapposto; i lucchetti `a05` delle righe, sotto cui passano lo
  spostamento e il lucchetto delle note.
* [brief-db-revisione-magazzino](../../work-in-progress/brief-db-revisione-magazzino.md) S-A10: aggancia il validatore delle note di riga
  (`script.trgfn_note_validate_generic`, D-RD-20) così com'è.
* [analisi-simmetria-acquisti-vendite](../../work-in-progress/analisi-simmetria-acquisti-vendite.md) §9-quater: le regole di questo brief
  per gli acquisti (Tid, 2026-12-07: «lo faremo dopo»). Questo brief tocca le vendite, e il flag `in_stampa` su
  tutte le famiglie di note (già fatto, giro 1).

**Guide verificate**: quelle dei giri chiusi sono al §4 e al §11 dell'archivio, ciascuna col suo esito; quelle
della chiusura, con la guida nuova, al §12.4; quelle del lotto D al §13.

---

## 0. Il piano da percorrere

Le fasi 0 (censimento), 1 (decisioni) e 2 (giro 1) sono chiuse, e della fase 3 (giro 2) i lotti A, B, C e V-C-1: il
piano a spunta di quei giorni è nell'archivio.

**Fase 3 — Giro DB 2, il lotto D**
- [x] 2026-12-09 Analisi del lotto D: la forma dei dati, l'ordine dei passi con il BE, le copie degli emittenti; le guide con esito (§13)
- [x] 2026-12-09 Q-LD-1 … Q-LD-7 (Tid, tutte come proposto), via e range (`20261208-57 … -59`)
- [x] 2026-12-09 La funzione delle note da stampare e i sei template standard in una versione nuova, forma +1 (Q-RD-2, §13.4); il template del reso è fuori da questo brief
- [x] 2026-12-09 Lo script una tantum delle copie degli emittenti, scritto e provato su dbdev in transazione annullata (§13.4); lo lancia Tid dopo la riga 6 del §7
- [x] 2026-12-09 `/verifica-db` (tolto `ordine_stampa`, test 6 dei template per F1 e F2), apply, pgTAP verdi, doc rigenerata
- [x] 2026-12-09 Commit

**Fase 4 — Passo BE/FE** (§7)
- [x] 2026-12-08 / 2026-12-09 Righe 1, 1-bis, 8, 8-bis, 8-ter, 9 (nell'archivio, §7)
- [x] 2026-12-09 Righe 2 e 2-bis: lo spostamento (rotte, frecce a video) e i codici d'errore nuovi (§7); committate; le frecce aspettano D-SP-1 (a)
- [x] 2026-12-09 D-SP-1 (a), lato DB: `20261208-72 … -80` scritti e provati, `/verifica-db` (§14)
- [x] 2026-12-09 D-SP-1 (a): decisioni del §14.2 confermate da Tid, segnaposto `-81` tolto
- [x] 2026-12-09 D-SP-1 (a): apply, pgTAP verdi, doc rigenerata, commit (Tid)
- [x] 2026-12-09 D-SP-1 (a), lato BE/FE (§14.4 righe 1-4, e il BE non chiama più il verbo per posizione); committato
- [x] 2026-12-10 Il ritiro di `fn_documento_riga_sposta`: scritto, applicato col giro del kit e committato (§15.7, §15.9)
- [x] 2026-12-10 D-SP-2 (a), Tid: il pannello di smistamento del preventivo per sezione, fatto dal BE (§14.7); committato
- [x] 2026-12-09 Riga 5: descrizione dall'attività, descrizione e note di riga nella chiave di raggruppamento, l'ordine (§7); committata
- [x] 2026-12-09 Riga 5-bis: le note del reso (rotte) e le note della riga di bolla sulla riga di reso (§7); committata
- [x] 2026-12-09 Riga 5-ter: analisi e proposta al team DB (§15); D-KT-1 (a) e D-KT-2 (a) decise da Tid
- [x] 2026-12-10 Il giro della testa del kit: ricognizione e nomi del contratto (§15.6)
- [x] 2026-12-10 Il giro della testa del kit: via e range (Tid), costruzione DB, provata in ROLLBACK (§15.7)
- [x] 2026-12-10 Il giro della testa del kit: `/verifica-db` (§15.8)
- [x] 2026-12-10 D-KT-3 (a): `20261210-33` scritto e provato in ROLLBACK (§15.8)
- [x] 2026-12-10 Il giro della testa del kit: apply, pgTAP verdi, doc rigenerata, commit (Tid; §15.9)
- [x] 2026-12-11 Il giro della testa del kit: righe 1-5 del BE/FE (§15.10)
- [x] 2026-12-11 Il giro della testa del kit, BE/FE: riavvio, commit (`bc43887d6`) e prova a video (Tid)
- [x] 2026-12-09 Riga 3 (§7); committata
- [x] 2026-12-10 Righe 4 e 7: la descrizione modificabile a 200 caratteri, le guide (§7); provate a video da Tid e committate
- [x] 2026-12-09 Riga 6: le note nei dati della stampa, i sei builder nella forma nuova (§7); committata, resta il riavvio
- [x] 2026-12-10 Lo script una tantum delle copie degli emittenti (Tid), dopo il riavvio del BE con la riga 6 (§13.4); stampe provate

**Fase 5 — Chiusura**
- [x] 2026-12-09 Guide aggiornate (§12.4), compresa la D-RD-28 in fatturazione
- [x] 2026-12-09 D-RD-9-bis decisa da Tid: (a), una guida sola, fuori dall'indice del sito (§12.4)
- [x] 2026-12-09 La guida delle righe del documento (D-RD-9-bis), richiamata dalle guide del §12.4
- [x] 2026-12-09 Le note di riga nella revisione dell'offerta: (a), Tid; scritto `20261208-60` col pgTAP (§12.4)
- [x] 2026-12-09 `20261208-60`: apply, pgTAP verdi, doc rigenerata, commit (senza `/verifica-db` in una sessione nuova: scelta di Tid)
- [x] 2026-12-11 Suite intera, archiviazione (§15.11)

---

## 1. Da dove nasce

Tid, 2026-12-07, dopo aver visto un altro ERP. Ci sono tre funzioni sulle righe di preventivi,
ordini, offerte e degli altri documenti:

1. **L'operatore decide l'ordine delle righe**, spostandole su e giù a video, e la stampa le
   mette nello stesso ordine.
2. **Una nota di riga**, scritta dall'operatore e mostrata sotto la riga scelta.
3. **Una descrizione propria del documento**: si modifica sulla riga, va in stampa e non
   cambia l'articolo.

Le decisioni di Tid nella stessa conversazione:

* `riga_nr` **è la posizione** (D-RD-1). Se una riga si sposta, il suo numero cambia. L'identità
  della riga resta il suo `id`, che è anche ciò a cui puntano i legami fra documenti
  (`preventivo_riga_id`, `sorgente_riga`, fulfillment).
* Le descrizioni si **uniformano** (la lunghezza è la D-RD-2).
* La descrizione modificata **arriva fino alla fattura**.
* Le note di riga si scrivono a video, l'operatore **sceglie se stamparle**, e **arrivano fino
  alla fattura** anche loro.

## 7. Passo BE/FE (elenco chiuso): le righe aperte

Le righe fatte (1, 1-bis, 8, 8-bis, 8-ter, 9: il 2026-12-08 e il 2026-12-09) sono nell'archivio, §7, col testo che
avevano. Quelle qui sotto hanno il loro numero originale, e i rimandi che portano (§3 … §11, V-1, V-3, K-4) sono
all'archivio.

2. **Spostare una riga**: un endpoint per documento che chiama il verbo, e a video le frecce su/giù
   (o il trascinamento) nella griglia delle righe, attive solo quando le righe sono modificabili.
   Il verbo (giro 2, `20261208-23`): `vendite.fn_documento_riga_sposta(documento, riga_id,
   posizione)`, con `documento` uno fra `PREVENTIVO`, `ORDINE_VENDITA`, `DDT_VENDITA`,
   `RESO_VENDITA`; restituisce la posizione finale. Chiede il livello `TUTTO` sull'oggetto del
   documento. Errori: `E_RIGA_POSIZIONE_FUORI_DOCUMENTO` (posizione fuori da 1 … numero di righe),
   `E_<DOC>_RIGA_NON_TROVATA` (anche la riga fuori perimetro), `E_RIGA_DOC_NON_BOZZA` (righe non
   modificabili), `E_VALIDAZIONE` (documento fuori elenco), `E_PERMESSO_NEGATO`. Un `UPDATE` di
   `riga_nr` dall'app riceve `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE`; una cancellazione di righe
   rinumera da sola le successive.

   ✅ **Fatta il 2026-12-09** (team BE/FE, committata su `dev/backend-tid` il 2026-12-09; Tid: una sede, frecce su/giù):
   * **una sede** (regola del 2): `RigheDocumentoRepositoryMixin.sposta_riga` chiama il verbo con la sorgente
     del repository (`_righe_sorgente`); il service `apps/vendite/services/_riga_posizione.py` legge il corpo
     (solo `posizione`, intero ≥ 1 fino al tetto dell'`integer`: 400 col codice di validazione del documento e
     `field`) e traduce gli errori col traduttore del dominio; le view dal factory `build_riga_posizione_view`
     (`apps/vendite/api/_riga_posizione_views.py`, `handle_post_json`). Prima del verbo il service del
     documento controlla la testata e che la riga sia di quel documento: una riga di un altro documento è il 404
     del documento (`E_PREV_RIGA_NOT_FOUND`; su ordine, DDT e reso il codice di ogni scrittura di riga);
   * le rotte `POST …/{preventivi,ordini,ddt,resi}/<id>/righe/<riga>/posizione/`, risposta
     `{riga_id, posizione}` con la posizione finale; doc in `api_righe_documento.md` §«Spostare una riga»;
   * a video, nel menu di riga di `RigheMasterDetailTable` (prop `spostaAction`, i quattro documenti): «Sposta
     su» / «Sposta giù», solo a righe modificabili. La riga prende il posto della vicina **nel documento**
     (`riga_nr` ∓ 1), non della vicina a video: la numerazione è contigua, quindi vale anche a lista ordinata
     per un'altra colonna, filtrata o su un'altra pagina. «Su» spento sulla prima riga, «giù» sull'ultima a
     lista non filtrata (con la ricerca risponde il DB). Dopo il gesto la lista si rilegge;
   * guida `righe-del-documento` §7 e §8: le frecce e la rotta (guida indietro, allineata);
     `configurazione-liste` non toccata. Cataloghi BB backend e frontend aggiornati, indici rigenerati.

   Prove (2026-12-09): `test_riga_posizione` (nuovo, 6); sul DB vero `test_riga_posizione_db` (nuovo, 6:
   preventivo e ordine in bozza si spostano, riga di un altro documento 404, fuori documento, ordine confermato
   `E_RIGA_DOC_NON_BOZZA`, DDT e reso con la loro sorgente); i presidi delle rotte (catalogo oggetti, copertura
   doc, idempotenza, unità di lavoro: 42); `apps.vendite` + `apps.core.tests` senza DB, 4588 verdi; mypy a
   cricchetto senza rilievi nuovi. FE: `RigheMasterDetailTable.spec.js` (nuovo, 5), vitest intero 1694 verdi,
   ESLint pulito. Non provata a video nel browser.

   ⚠️ **Difetto trovato da `/verifica` (2026-12-09); D-SP-1 decisa da Tid lo stesso giorno: strada (a)**, la richiesta al team DB è subito sotto. Le frecce
   mandano `riga_nr` ∓ 1 contando su una numerazione **contigua e uguale all'ordine a video**, e il modello
   non garantisce né l'una né l'altra cosa:
   * **i buchi**: la D-RD-26 li lascia dove sono (l'indice chiede l'unicità, non la continuità; il COMMENT
     del verbo: «i buchi del documento restano dove sono»). Con righe 1, 5, 6 «giù» sulla 1 la porta a 2 e
     a video non cambia niente; «giù» sulla 5 è spento (5 ≥ 3 righe a video) anche se sotto c'è la 6;
   * **la sezione**: ordine e DDT mostrano e stampano per `sezione_documento, riga_nr` (gli oneri dopo gli
     articoli). Con articolo 1, onere 2, articolo 3, «su» sull'articolo 3 lo scambia con l'onere: a video
     l'ordine resta quello, e serve un secondo clic.
   Strade: **(a)** il verbo del DB riceve la direzione (`SU`/`GIU`) e sceglie la vicina nell'ordine del
   documento, sezione compresa, sotto il suo lucchetto: richiesta al team DB, poi l'endpoint cambia corpo;
   **(b)** l'endpoint riceve la direzione e il BE legge il `riga_nr` della vicina nell'ordine che il
   repository già dichiara (`_righe_ordine_documento` + `_righe_ordine_documento_extra`) e lo passa al verbo
   com'è: nessun cambio al DB, ma la lettura sta fuori dal lucchetto della testata. La rotta è nuova e non
   ancora committata: i chiamanti sono tutti nel perimetro. Il test che manca in tutti e due i casi: un
   documento con un buco e uno con un onere in mezzo, costruiti nel test.

   **Richiesta al team DB (D-SP-1 (a), 2026-12-09)**:
   1. **Un verbo per direzione**: `vendite.<nome a scelta del DB>(documento, riga_id, direzione)`, `direzione` in
      `SU` / `GIU`, stessi documenti, permesso, perimetro e lucchetto di `fn_documento_riga_sposta`. Scambia il
      `riga_nr` della riga con quello della **vicina nell'ordine del documento**: la riga precedente o successiva
      **della stessa sezione** (ordine e DDT: `sezione_documento`, gli oneri dopo gli articoli; preventivo e reso:
      una sezione sola), per `riga_nr`. ⚠️ Il giro ha dato la sezione degli oneri anche al preventivo (§14.2). Lo scambio dei due numeri lascia i buchi dove sono (D-RD-26) e passa da
      `script.fn_righe_posizioni_applica`. Restituisce il `riga_nr` finale della riga. ⚠️ Un nome distinto, non un
      overload di `fn_documento_riga_sposta` con gli stessi primi due argomenti.
   2. **La sezione da una sede sola**: oggi la calcolano le viste di dettaglio di ordine e DDT (`20261103-51`,
      `-52`); il verbo la legge dalla stessa regola, non da una copia.
   3. **Il bordo**: la riga prima della sua sezione (`SU`) o ultima (`GIU`) non ha vicina. Codice nuovo
      (`CONFLITTO_STATO`: il documento è cambiato sotto chi guarda), con policy, ripiego e nota a catalogo.
   4. **Le capability di riga** nelle quattro viste di dettaglio delle righe (`vw_preventivi_righe_dettaglio`,
      `vw_ordini_righe_dettaglio`, `vw_ddt_righe_dettaglio`, `vw_resi_righe_dettaglio`): due booleani, «sale» e
      «scende» (la riga ha una vicina in quella direzione), dalla stessa regola del verbo. Senza, il FE non sa
      spegnere le frecce: la lista è paginata e filtrata, e il numero di righe a video non dice dove sta il bordo.
      Il «solo in bozza» resta del lucchetto e della capability del documento.
   5. **pgTAP**: un documento con un buco (1, 5, 6), un ordine con un onere fra due articoli, il bordo di sezione,
      il bordo del documento, una riga fuori perimetro; le capability uguali al verbo su gli stessi casi.
   6. **Chi cambia per primo**: il DB **aggiunge** il verbo nuovo e lascia `fn_documento_riga_sposta` com'è,
      perché il BE di oggi (rotta `…/posizione/`, non ancora committata) la chiama. Il BE passa al verbo nuovo
      (corpo `{"direzione": "SU" | "GIU"}`, le frecce dalle capability); poi il DB ritira il verbo per posizione
      e, se non serve più, `E_RIGA_POSIZIONE_FUORI_DOCUMENTO`.
2-bis. **Codici d'errore nuovi** (giro 2): `E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE` (riga 5),
   `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE`,
   `E_RIGA_POSIZIONE_FUORI_DOCUMENTO`, `E_RESO_RIGA_NON_TROVATA`, `E_NOTA_DOC_NON_BOZZA` (fuori
   bozza una nota da stampare non si aggiunge, non si cambia, non si toglie, e una interna non
   diventa da stampare), `E_FATTURA_NOTA_CONGELATA` (lo stesso sulla fattura congelata). Il file dei codici del BE che la
   CI confronta col catalogo si rigenera.

   ✅ **Fatta il 2026-12-09**: `error_policies_generated.py` rigenerato (entrano esattamente i sei codici),
   un ripiego senza segnaposto per ciascuno in `error_messages_fallback.py`, e `E_RESO_RIGA_NON_TROVATA` in
   `show_error_banner` come le gemelle di riga (`error_ui_overrides.py`). Presidi verdi, compreso
   `test_error_policies_divergenza_db` sul DB vero.
3. **Note di riga a video**: sotto la riga a cui sono ancorate (`BEFORE` sopra, `AFTER` sotto),
   con creazione e modifica dal menu di riga, e il flag `in_stampa` (D-RD-5, D-RD-21): la nota si
   vede sempre a video, con un'icona quando non si stampa. Le note sono esposte su tutti i documenti del perimetro (V-3). Fuori bozza si
   modificano solo le note che non si stampano (D-RD-16); sulle righe della fattura generata le
   note di riga non si scrivono a mano (D-RD-19).

   ✅ **Fatta il 2026-12-09** (notte, committata), su preventivo, ordine, DDT, reso e fattura:
   * **BE**: la pagina `righe/lista/` porta su ogni riga `note_prima` (`BEFORE`) e `note_dopo` (`AFTER`), con tutte
     le note e il loro `in_stampa`, in una lettura per pagina. BB nuovo `NoteDiRigaPaginaMixin`
     (`vendite/db/_note_di_riga_pagina.py`, sui cinque repository; sulla fattura la chiave è `fatture_righe_id`, e la
     testa del kit ha due elenchi vuoti fino al §15) sopra il metodo nuovo
     `PartitionedNoteRepository.list_note_di_righe`. Il vocabolario delle posizioni di riga (`CHIAVI_RIGA`) ha una sede
     sola: la stampa lo importa. Una posizione sconosciuta non ferma la lista: la nota va sotto la riga e nel log come
     errore (un codice nuovo vorrebbe il catalogo a DB, e la videata non deve perdere una nota). Il dettaglio del reso
     porta i `contatori` delle note, come gli altri documenti.
   * **FE**: `ListaConfigurabile` ha gli slot `riga-prima` / `riga-dopo` (una riga a tutta larghezza sopra e sotto
     ogni riga: il `rowGroupMode="subheader"` di PrimeVue con un gruppo per riga, acceso solo con gli slot; la riga
     vuota la nasconde il CSS); il componente nuovo `NoteDiRiga` rende le note, con l'icona nuova
     `STATUS_ICONS.NON_SI_STAMPA` (occhio barrato, anche nella guida rapida) sulla nota interna.
     `RigheMasterDetailTable` con `noteRigaAction` mostra le note e porta «Note della riga» nel menu, anche a documento
     fermo (le note interne restano libere: decide il DB). Il drawer delle note si apre sulla riga (`VenditeNoteDrawer`
     `:riga`; `NoteDrawer` `rigaId`: lista ristretta con `?target_riga_id=`, la nota nuova nasce sulla riga, `saved`
     porta il totale del documento per il badge). `NotaForm` fa scegliere la **posizione** (sopra/sotto la riga;
     intestazione, sezione, piede), che prima decideva il BE (HEADER/AFTER): senza, una nota «prima della riga» non si
     poteva scrivere a video. Il **reso** ha ora le note a video: «Gestisci note» col contatore, il dominio `resi` in
     `DOMINI_NOTE_VENDITE`. La fattura mostra le note di riga in sola lettura (D-RD-19: nessuna voce di menu).
     ⚠️ Prima di oggi i quattro drawer non passavano le righe al drawer delle note: una nota di riga a video non si
     poteva proprio creare.
   * **Test**: BE `test_note_di_riga_pagina.py` (5) e, sul DB vero, `test_note_di_riga_pagina_db.py`; il test del
     dettaglio reso coi contatori; mypy senza rilievi nuovi, ruff pulito. FE `RigheMasterDetailTable.spec.js` 6-7,
     `ListaConfigurabile.spec.js` 16 (col `DataTable` vero), spec nuovi `NotaForm`, `NoteDrawer`, `noteLista`,
     `VenditeNoteDrawer.spec.js` 7; i test collegati ai file cambiati verdi (270 file, 1712 test), ESLint pulito. I test
     hanno trovato un refuso (`scegli-posizione` per `sceglie-posizione`) che spegneva la scelta della posizione.
     ✅ **Provata a video da Tid** il 2026-12-09 notte, dopo il riavvio del BE. ⚠️ Fino ad allora qui c'era «non
     provata a video nel browser».
   * **Doc**: guida delle righe del documento (§5 «A video», §6, §8), guida DDT (§3.5 e il reso), guida ordini
     (§3.4), manuali
     `api_righe_documento` (§«Le note di riga sulla pagina») e `api_resi` (i contatori), i due cataloghi dei building
     block con gli indici rigenerati. **Manuali API riletti col codice** prima del commit: corretti l'esempio di
     `api_righe_documento` (lo stile era un «NORMALE / Normale» che non esiste: ora `DEFAULT` / «Stile predefinito
     note documenti», dal seed di `config.note_stili`) e la riga sull'export (passa dalla stessa pagina, quindi legge
     le note, ma il file scrive solo le colonne del catalogo); in `api_resi` «le legge solo l'operatore» è diventato
     il permesso vero, `("vendite", "reso")`, col filtro `?target_riga_id=`. `api_note_documento` (sette domini,
     quattordici rotte, il filtro per riga, `posizione` fra i campi) è coerente col codice.
   * **Guide** (`scripts/guide_coinvolte.py` sui file toccati e su `vendite.note`, `vendite.vw_note`):
     31 guide. `righe-del-documento` **indietro**, aggiornata nello stesso giro; `gestione-ddt` **indietro**,
     aggiornata (§3.5 e il reso); `gestione-ordini` coerente (rimanda alla guida delle righe), con la stessa frase del
     DDT nel §3.4 per simmetria; `gestione-preventivi` coerente (rimanda alla guida delle righe); `fatturazione`
     coerente (il viaggio delle note resta suo, la resa a video sta nella guida delle righe); `configurazione-liste`
     coerente (le righe accessorie sono un dettaglio del BB, nel catalogo FE); le note di dominio
     `catalogo/_note-partizioni` e `magazzino/_note-partizioni` coerenti (le partizioni non cambiano). Le altre
     venticinque escono per nomi incidentali (`catalogo.articoli`, `anagrafiche.clienti`, …) e non toccano le note.
   * **Regola del 2 — ✅ estratto in `useNoteDocumento`** (2026-12-09, ok Tid): i quattro drawer (preventivo,
     ordine, DDT, reso) scrivevano uguali le stesse righe — il contatore, lo stato `noteRiga`, `apriNote(riga)`, e dopo
     `saved` il badge più la rilettura delle righe. Ora le prende il BB nuovo
     (`frontend/src/core/composables/useNoteDocumento.js`, spec di 5 test), sopra `useContatoreNote`, che resta il BB
     del solo badge (lo usano anche contratto, offerta, fattura e articolo, che righe con note a video non ne hanno).
     ⚠️ Fino all'estrazione qui c'era la proposta, con le righe scritte in linea nei quattro drawer.
   * **`/verifica` del 2026-12-09** (committata con il resto): 🔴 `ListaConfigurabile` raggruppava con
     `groupRowsBy` = il **nome** della `dataKey`, e in `subheader` PrimeVue toglie dalla testata e dal corpo la colonna
     il cui `field` è `groupRowsBy`: una colonna di catalogo sulla chiave (`id`) spariva senza errore dalle liste con
     le note di riga. Ora il gruppo è una funzione che rende la chiave della riga; presidio `ListaConfigurabile.spec.js`
     17 (rosso col codice di prima), catalogo FE e indice allineati. Rigenerata `docs/it/uso/interfaccia.md` (la guida
     rapida ha l'icona `non_si_stampa`: `guard:doc-interfaccia` era rosso). In `fatture_righe_service.py`
     `_note_sulla_riga` era nata in mezzo al commento «Scopo» di `_richiedi_dati_attivita`: rimesso al suo posto.
     `RigheMasterDetailTable`: la funzione `azioniSposta` aveva il nome della prop (`vue/no-dupe-keys`, da prima di
     questo giro), ora `vociSposta` / `vociNote`.
4. **Descrizione modificabile** nel form di riga, a 200 caratteri, sui documenti del perimetro
   (non contratti ed eccezioni d'offerta, D-RD-13).

   ✅ **Fatta il 2026-12-10** (team BE/FE, provata a video da Tid e committata). Com'era: preventivo, ordine e DDT avevano già il campo,
   senza tetto; il reso non la modificava, mentre la guida (§4) la dice modificabile finché la riga lo è. Provato sul
   DB vero prima di correggere: 201 caratteri o un campo svuotato in modifica arrivavano alla colonna e tornavano come
   errore generico (sul preventivo l'errore grezzo del database); sul preventivo una descrizione di soli spazi si
   salvava.
   * **BE**: i quattro service leggono la descrizione coi validatori già a catalogo (`optional_string` in creazione,
     `require_string` in modifica) e un tetto solo, `DESCRIZIONE_RIGA_MAX` (`_riga_descrizione.py`): 400 del documento
     con `field: descrizione`. In creazione vuota resta ammessa (la riempie il DB dall'articolo). Il reso accetta
     `descrizione` nel PATCH, non in creazione (viene dalla bolla);
   * **FE**: `FIELD_LENGTH.RIGA_DESCRIZIONE_MAX` sui quattro form; in modifica una descrizione vuota spegne Salva; nel
     form del reso il campo nuovo, e l'articolo mostra il suo nome;
   * **test**: `tests/db/test_riga_descrizione_db.py` (4, sul DB vero: il tetto confrontato con le colonne, la modifica
     a 200, i rifiuti, la creazione), `ResoRigaForm.spec.js` (3), il caso 2 di `PreventiviRigaForm.spec.js`, che
     fissava il `null` «di reset» rifiutato dalla colonna;
   * **`/verifica` del 2026-12-10**: aggiunti `DdtRigaForm.spec.js` (2, anche sulla riga evasa) e il caso 4 di
     `OrdiniRigaForm.spec.js`; tolto dai tre form il `|| null` in modifica, ramo che non si raggiunge più.
   * **estrazione** (2026-12-10, regola del 2, ok Tid): nel BE la lettura della descrizione e il tetto stanno in
     `vendite/services/_riga_descrizione.py` (non più nel mixin del repository), usato dai quattro service; nel FE
     `descrizioneMancante` di `useRigaArticoloComposito`, letto dai tre form (il reso non usa quel cuore);
   * **«Richiedi approvazione»** (Tid, 2026-12-10): il pulsante del rifiuto L2 si spegne con la stessa condizione di
     Salva, sul preventivo e sulle righe di contratto e offerta (prop `disabled` di `L2ErrorBanner`).
   La fattura resta fuori: le sue righe le compone la generazione.
5. **Pipeline di fatturazione**: la descrizione dall'attività (D-RD-3) e nella chiave di
   raggruppamento (D-RD-10); le note di riga dell'attività (`note_attivita_fatturabili`, D-RD-14)
   nella chiave di raggruppamento (D-RD-15). ⭐ **Le note sulla riga di fattura le copia il
   database** (K-4, giro 2, `20261208-32`): quando la pipeline scrive `fattura_riga_id`
   sull'attività, le note dell'attività finiscono sulla riga, una volta sola. La pipeline **non**
   le scrive, e se ci prova il database la ferma (`E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE`):
   una copia delle note di riga in `note_fatture` scritta dal BE, se c'è, si ritira. ⭐ Dal lotto C
   (`20261208-33`, `-37`) l'attività ha la sua `descrizione` (`NOT NULL`, dalla riga di commessa,
   che la prende dalla riga di documento) e le sue note di riga, scritte dall'emissione. Elenco
   chiuso del lato BE: `fatture_righe_service.py`, la riga che oggi scrive
   `descrizione=attivita.articolo_descrizione` (la riga di fattura deve prendere
   `attivita_fatturabili.descrizione`), e la lettura dell'attività che porta quel campo
   (`pipeline_repository`). Nessuno scrittore BE di `commesse_attivita` o `attivita_fatturabili`
   fuori dalle madri (grep del 2026-12-09). L'ordine delle righe secondo D-RD-12, poi
   la descrizione, poi l'ordine di arrivo (D-RD-21). ⭐ **I pezzi di un kit** (V-C-1, `20261208-53 …
   -56`): la loro attività ha la descrizione del suo articolo e nessuna nota di riga; il nome del kit
   resta nella riga di testa (`kit_descrizione_padre`), come oggi. ⚠️ Fino al 2026-12-07 qui c'era «la copia
   delle note di riga dalla provenienza (D-RD-4, D-RD-11)»: superata dalla D-RD-14. ⚠️ Fino alla V-4 qui c'era «segue la sorgente»: ritirato
   (§3.6).

   ✅ **Fatta il 2026-12-09** (team BE/FE, committata):
   * `VenditePipelineRepository.list_attivita_da_fatturare` legge `a.descrizione` (non più `art.descrizione`) e,
     in un `LEFT JOIN LATERAL` sulla partizione `vendite.note_attivita_fatturabili` (la sua policy è quella
     dell'attività, l'indice `ix_ven_note_att_render` copre il filtro), le note di riga dell'attività
     nell'ordine della copia (posizione, `seq`, `id`). Il campo `AttivitaDaFatturare.articolo_descrizione`
     diventa `descrizione`; nuovo `note_di_riga` (`NotaDiRigaAttivita`: posizione, testo, testo Markdown,
     `in_stampa`, stile, lingua);
   * `FattureRigheService._aggrega`: descrizione e note entrano nel bucket, accanto al kit e fuori dalla
     `group_key` (sono dati dell'attività, non dell'input del raggruppamento); la riga prende la descrizione
     dell'attività. ⭐ Le note nella chiave sono **quelle che arrivano sulla riga**: una nota ripetuta (stessa
     posizione, stesso testo) conta una volta e resta la prima, la regola di `p_una_volta` della copia del DB.
     Così due attività che porterebbero sulla riga le stesse note si fondono, e due che ne porterebbero di
     diverse no; una nota uguale nel testo ma con un altro posto, flag di stampa, stile o lingua è un'altra nota;
   * l'ordine (`_chiave_ordinamento`): codice articolo, poi **descrizione**, poi le chiavi di prima (periodo,
     prezzo, uom, kit, rettifica, contratto), e per ultimo la prima attività del gruppo. ⚠️ Lettura della
     D-RD-21 punto 3 («codice, descrizione, ordine di arrivo»): l'arrivo è l'ultimo spareggio, **dopo** le chiavi
     del 2026-08-31, che restano; serve ai gruppi che differiscono solo per le note. ✅ Tid, 2026-12-09: va bene
     così;
   * la pipeline non scrive note (K-4): nessuna copia BE da ritirare (grep del 2026-12-09, nessuna scrittura di
     `note_fatture` in `backend/`).

   Prove (2026-12-09): `test_fatture_righe_service` +6 (descrizione dall'attività; descrizioni diverse due righe
   in ordine; note uguali una riga; note diverse due righe in ordine d'arrivo, stabile al variare della lettura;
   posto, flag, stile, lingua diversi non si fondono; la nota ripetuta conta una volta), 66 verdi; sul DB vero
   `test_attivita_da_fatturare_db` (nuovo, 2: descrizione e note lette dalla partizione nell'ordine della copia;
   l'attività senza note); con `test_fatture_righe_scrittura_db`, `test_pipeline_repository`,
   `test_pipeline_step_executor` e `test_paginazione_fonte_unica` 175 verdi. Mypy a cricchetto senza rilievi,
   ruff pulito. `EXPLAIN` della laterale su dbdev: con la partizione quasi vuota il piano è un seq scan; il filtro
   è coperto dall'indice.
   Guide: `fatturazione` §«Come si aggrega» **guida indietro** (la chiave non nominava descrizione e note,
   l'ordine non era scritto), allineata; `righe-del-documento` §2, §3, §6 completata (il §12.4 lo chiedeva alla
   chiusura di questa riga); doc backend `fn_generate_fatture_righe` aggiornata. `gestione-commesse` **coerente**
   (la descrizione si ferma sulla riga di commessa, non cambia).
5-ter. **Le note di riga del kit in fattura** (V-C-1-c (a), Tid, 2026-12-09): le note scritte sulla
   riga del kit nel documento non scendono sui pezzi, e oggi non arrivano in fattura. La riga di
   testa del kit la compone la pipeline (`kit_descrizione_padre`, `kit_key`): proporre al team DB
   la forma con cui le prende (la riga di testa non è una riga di `fatture_righe` a cui ancorare una
   nota). Elenco chiuso del lato BE: il servizio che compone la testa del kit
   (`fatture_righe_service`, `BoMComponentExpander`); nessuna scrittura di note dal BE (riga 5).

   ✅ **Analizzata il 2026-12-09** (team BE/FE): la proposta al team DB e le due decisioni di Tid sono al §15. Nessuna
   modifica di codice in questo passo: la forma la decide il DB. L'analisi ha trovato anche un difetto sulla
   **descrizione** della testa del kit, gemello delle note (§15.2, D-KT-1).
5-bis. **Reso**: la copia delle note di riga del DDT sulla riga del reso, come già fa con la
   descrizione (V-1). **Note**: le rotte per preventivi, contratti e fatture (V-3).

   ✅ **Fatta il 2026-12-09** (team BE/FE, committata; Tid: «procedi con la 5-bis»):
   * ⚠️ **La V-3 era indietro**: le rotte delle note di preventivi, contratti e fatture c'erano già
     (`preventivi_urls.py`, `urls_contratti.py`, `urls_fatture.py`). Mancava solo il **reso**: `NOTE_REPO_RESO`
     (partizione `vendite.note_resi`, `RESO_VENDITA`, righe `vendite.resi_righe`), `ApiResoNoteList/Detail` da
     `make_note_views` col permesso `("vendite", "reso")`, le rotte `…/resi/<id>/note/[<note_id>/]`. La mappa
     degli errori del service aveva già `chk_resi_note_anchor` (riga 9);
   * **la copia** sta in `ResiRepository.create_riga`, l'unica strada che scrive `resi_righe` (anche il reso
     creato con le righe ci passa): dopo l'`INSERT`, nella stessa transazione, `script.fn_note_righe_copia`
     (bolla → reso, `p_una_volta = false` come le cinque generazioni). La regola resta del DB: il BE fa solo la
     chiamata, coi tipi presi dalle istanze dei repository (`NOTE_REPO_DDT.target_tipo`,
     `NOTE_REPO_RESO.target_tipo`). Verificato su dbdev: l'app ha `EXECUTE` sul BB e `INSERT` sulla partizione;
     il reso è in bozza, quindi il lucchetto `a05` delle note non scatta. Le note di testata della bolla non
     viaggiano;
   * a video le note del reso sono la riga 3 (FE), come per gli altri documenti.

   Prove (2026-12-09): sul DB vero `test_resi_note_di_riga_db` (nuovo: due note interne sulla riga di una bolla
   consegnata e una di testata; il reso creato con la riga ha le due di riga, nell'ordine e col flag, non quella
   di testata; il repository delle rotte le rilegge). Presidi delle rotte e test di note e resi: 426 verdi. Mypy a
   cricchetto e ruff puliti. Doc: `api_resi.md`, `api_note_documento.md` (sette domini), catalogo BB backend
   (indice rigenerato). Guide: `righe-del-documento` §5 **guida indietro** (lo schema del viaggio non aveva bolla
   → reso), allineata; `gestione-ddt` §«reso» **guida indietro** (non diceva che la riga di reso porta le note),
   allineata.
6. **Stampe**: portare le note di riga nei dati della stampa (per riga, con `posizione`, `seq` e
   `in_stampa`). I template standard che le stampano li pubblica la sessione DB nel giro 2
   (Q-RD-2); il template del reso è fuori da questo brief. ⚠️ Fino al 2026-12-07 la riga affidava
   al BE/FE le stampe per intero (C8).
   ⭐ **Sbloccata: il lotto D è applicato su dbdev dal 2026-12-09** (Q-LD-1 … Q-LD-7 decise): il DB pubblica i sei
   standard nella forma nuova, e da quel momento gli standard rispondono 409
   `E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA` finché il BE non passa. La forma dei dati è al §13.3. Elenco
   chiuso del lato BE (grep del 2026-12-09), in **un passaggio solo**:
   * i sei builder in `backend/apps/vendite/services/`: `preventivo_`, `contratto_`, `offerta_`,
     `ordine_`, `ddt_`, `fattura_document_context_builder.py`. Ognuno chiama
     `vendite.fn_note_da_stampare(<tipo>, <id>)` (tipo: `PREVENTIVO`, `CONTRATTO`,
     `OFFERTA_COMMERCIALE`, `ORDINE_VENDITA`, `DDT_VENDITA`, `FATTURA`) e, dentro ogni gruppo (una
     posizione di testata, una posizione di una riga), tiene l'ordine in cui le note arrivano. Il
     risultato non ha un numero d'ordine: dove va ogni gruppo lo dice il template (⚠️ fino al
     2026-12-09 qui c'era «la legge nell'ordine di `ordine_stampa`», colonna tolta dalla verifica);
   * la chiave `note_documento` sul documento, **sempre presente** (il render è `StrictUndefined`):
     `{intestazione, sezione, piede}`, ognuno un elenco, anche vuoto, di `{testo, html, stile}`, dalle
     note `DOCUMENTO` in `HEADER`, `SEZIONE`, `FOOTER`;
   * su ogni riga `note_prima` e `note_dopo` (`BEFORE`, `AFTER`), stessa forma, agganciate con
     `target_riga_id` = l'`id` della riga (fattura: `fatture_righe_id` di `vw_fattura_righe_lista`;
     offerta: l'`id` dell'eccezione). La riga `KIT_PADRE` non ne ha (riga 5-ter);
   * `in_markdown = true`: `html` è il Markdown trasformato e ripulito (titoli, elenchi, grassetto,
     corsivo, a capo; niente HTML grezzo né link attivi), e `testo` resta vuoto; altrimenti `html` è
     `None`. Le librerie ci sono già (`Markdown` nei requirements della radice, `bleach` in quelli del
     backend): la scelta la conferma il team. Il helper sta in un posto solo, non nei sei builder;
   * `CONTEXT_VERSION`: preventivo 3, contratto 3, offerta 3, ordine 4, DDT 3, fattura 7;
   * l'autoescape (`render_service.py`, `autoescape=True`) resta com'è: `testo` passa con l'escape,
     `html` è l'unico campo che il template stampa con `|safe`. Da confermare;
   * i test BE che asseriscono le `CONTEXT_VERSION` o le chiavi del contesto.

   Dopo il riavvio del BE, Tid lancia lo script una tantum delle copie (§13.4). Fra l'apply e il passo
   BE gli standard non stampano: è il patto della forma, non un guasto.

   ✅ **Fatta il 2026-12-09** (team BE/FE, committata su `dev/backend-tid` il 2026-12-09):
   * **una sede**, `backend/apps/vendite/services/_note_di_stampa.py` (`leggi_note_di_stampa`, `NoteDiStampa`),
     col lettore `VenditeRepository.list_note_da_stampare` (`WITH ORDINALITY`: l'ordine è quello della funzione).
     Le note si agganciano alla riga per id, con la chiave che il builder dichiara: `id`; `fatture_righe_id` sulla
     fattura (la testa del kit ha due elenchi vuoti, riga 5-ter); sull'offerta l'`id` dell'eccezione; sul
     contratto `id` delle righe del contratto e `override_riga_id` delle righe di anteprima del listino (una riga
     di solo listino non ha note). Le note arrivano anche su `righe_contratto` e `righe_preview`, non solo su `righe`;
   * i sei builder nella forma nuova (preventivo 3, contratto 3, offerta 3, ordine 4, DDT 3, fattura 7), ognuno
     con `note_documento` sempre presente e `note_prima`/`note_dopo` su ogni riga; il repository delle note è
     iniettabile (`note_repo`) come gli altri;
   * il Markdown: `markdown_in_html_sicuro` in `core/services/html_sanitizer_service.py` (`Markdown` con
     `nl2br` e `sane_lists`, poi `bleach` a lista chiusa: titoli, paragrafi, a capo, grassetto, corsivo, elenchi,
     nessun attributo, niente link né immagini). La libreria `Markdown` entra in `backend/requirements.in`
     (Tid, 2026-12-09), i suoi stub `types-Markdown` in `requirements-dev.in` (mypy li chiede, come
     `types-bleach`); i due lock rigenerati senza `--upgrade`: cambiano solo quelle voci;
   * **confermati i due punti aperti**: l'autoescape del render resta com'è e protegge `testo`; `html` è
     `Markup` dal builder, e il `| safe` del modello standard su quel campo diventa superfluo ma innocuo.
     ⚠️ Per la sessione DB, non urgente: il catalogo BB del render dice «un blocco già HTML va marcato `Markup`
     dal builder, mai `|safe` nel template», e i sei standard del lotto D usano `| safe` su `n.get("html")`.
     Oggi coincide; se un giorno un altro campo arrivasse a quel filtro senza `Markup` passerebbe senza escape;
   * una posizione o un'ancora che la forma non conosce ferma la stampa (`E_DOCUMENTI_RENDER_FAILED`) invece di
     lasciare fuori una nota da stampare; una nota su una riga che il contesto non porta va nel log;
   * guida `documenti-e-stampe` §5: che cosa resta del Markdown sulla carta (guida indietro, allineata);
     `righe-del-documento` §7-§8 coerente. Catalogo BB backend: le due voci nuove, l'indice rigenerato.

   Prove (2026-12-09): `test_note_di_stampa` (nuovo, 12), i sei test dei builder allineati alla forma e alle
   chiavi, `test_html_sanitizer_service` (+5 sul Markdown): 84 verdi senza DB; sul DB vero
   `test_template_standard_db`, `test_versione_contesto_db`, `test_ristampa_fedele_db`,
   `test_origine_ordine_sorgente_db`, `test_scope_senza_utente`, `test_date_validita_guard_comune_db`: 36 verdi,
   nessuno saltato. Mypy a cricchetto: nessun rilievo nuovo. Sul DB di sviluppo, in transazione annullata con un
   SUPER_ADMIN costruito: i sei contesti costruiti dai builder veri e resi coi sei standard pubblicati
   (`StrictUndefined`), con la forma del modello uguale a quella del builder; su un preventivo in bozza, con note
   di riga e di testata costruite nella transazione, l'HTML porta la nota Markdown sotto la prima riga, la nota
   semplice sopra la seconda (col `<b>` scritto dall'operatore reso innocuo), non porta la nota interna, porta
   sezione e piede; WeasyPrint produce il PDF. ⚠️ Non provato a video (l'anteprima dalla schermata): serve il
   riavvio del BE.
7. **Guide**: le sezioni applicative indicate al §4.

   ✅ **Fatta il 2026-12-10** (committata). Le guide «indietro» del §4 dell'archivio (preventivi, ordini, DDT,
   fatturazione, commesse, regola 7 del modello) erano già state allineate coi lotti: riscontrato sul testo. Con la
   riga 4: `righe-del-documento` §4 e §8 e `gestione-ddt` (il reso) **indietro, aggiornate**; `gestione-preventivi`,
   `gestione-ordini`, `fatturazione`, `gestione-commesse`, `modello-documento-di-vendita` **coerenti**. Pagine API:
   `api_righe_documento` §«La descrizione di una riga», coi rimandi da preventivi, ordini, DDT e resi.


## 12. Che cosa serve per ripartire (2026-12-09)

Il riassunto di ciò che i giri chiusi hanno deciso e costruito. Il perché, le strade scartate e le prove stanno
nell'archivio, al paragrafo indicato; il contratto di ogni oggetto sta nella doc auto-generata.

### 12.1 Le decisioni in vigore

| Tema | Che cosa vale | Decisioni (archivio) |
| --- | --- | --- |
| Posizione | `riga_nr` è la posizione; l'identità della riga è l'`id`, e i legami fra documenti passano dall'`id`. La decide solo il DB: una riga nuova va sempre in coda, si sposta col verbo, solo quando le righe sono modificabili; alla cancellazione le successive scalano. In fattura non si sposta: l'ordine è codice articolo, poi descrizione, poi arrivo | D-RD-1, -7, -12, -18, -21 p.3, -26 (§5, §8.4, §10.5) |
| Perimetro | Preventivi, ordini, DDT, fatture, resi di vendita. Contratti ed eccezioni d'offerta restano come prima: niente posizione né descrizione propria, tengono `ordine`. Gli acquisti nell'analisi degli acquisti, §9-quater | D-RD-13 (§8.4) |
| Descrizione | `varchar(200) NOT NULL` sulle righe del perimetro e su `fatture_righe.kit_descrizione_padre`; senza, prende quella dell'articolo. Viaggia lungo la catena fino all'attività di commessa e all'attività fatturabile, e la riga di fattura la prende dall'attività. Il pezzo di un kit ha il nome del suo articolo | D-RD-2, -3, -23, V-C-1-a/b (§5, §10.5, §11.5) |
| Flag delle note | Uno solo, `in_stampa`, su tutte le famiglie di note (vendite, acquisti, magazzino, catalogo); a video la nota si vede sempre. Il cliente legge solo le note con `in_stampa = true` | D-RD-5, -21 p.1-2, -24 (§8.4, §8.5, §10.5) |
| Viaggio delle note | Le note di **riga** viaggiano con la riga fra documenti (revisione del preventivo compresa), col loro flag; verso la fattura si copiano all'emissione dell'attività fatturabile, e sulla riga di fattura le copia il DB quando l'attività si lega alla riga. Le note di **testata** non viaggiano. Il pezzo di un kit non prende le note del kit; quelle in fattura sono la riga 5-ter del §7 | D-RD-4, -14, -22, K-4, V-C-1-c (§5, §8.4, §10.5, §11.2) |
| Fattura | Descrizione e note di riga entrano nella chiave di raggruppamento; due note uguali una volta sola. Le note di riga della fattura generata le scrive solo la generazione; quelle di testata restano libere, e una scritta a mano su una fattura in bozza si perde alla rigenerazione del lotto (va detto in guida) | D-RD-10, -11, -15, -19, -28 (§5, §8.4, §10.5) |
| Fuori bozza | Le note **da stampare**, di riga e di testata, non si scrivono, non si cambiano, non si tolgono; una nota interna sì, ma non passa a «si stampa». Sulla fattura lo dice il guard di congelamento | D-RD-9, -16, -27 (§5, §8.4, §10.5) |
| Reso | Ha la sua partizione di note, letta solo dall'operatore | D-RD-8, Q-RD-1 (§5, §10.6) |
| Stampa | I sei template standard (preventivo, contratto, offerta, ordine, DDT, fattura) in una versione nuova che stampa le note con `in_stampa = true`, di riga e di testata, nella forma dei dati +1; quali note lo dice `vendite.fn_note_da_stampare`, dove vanno il template; il BE porta le note nei dati della stampa. Il template del reso è fuori | Q-RD-2 (§10.6), Q-LD-1 … Q-LD-7 (§13.2) |
| Altro | Una riga col prezzo in attesa di approvazione si sposta (`riga_nr` ammesso dal guard `pending`); lo spostamento scrive due righe di storico per riga; il validatore «la nota di riga è della sua testata» lo aggancia anche il magazzino | D-RD-17, -20, -25 (§8.4, §10.5) |

Fuori perimetro, dichiarato: la nota di riga nella **fattura elettronica** (campo dell'XML: parte dello sviluppo
del tracciato FatturaPA);
come si stampa un'offerta, elenco scelto o listino filtrato (D-RD-13).
⚠️ Fino al 2026-12-11 qui c'era anche «il numero di riga ripetuto nei messaggi di `script.fn_check_prezzi_autorizzati`
sulle eccezioni d'offerta»: riletto sul catalogo, il difetto non c'è. La funzione usa `ordine` solo per ordinare, con
l'`id` a pari merito; nella frase va il conteggio dei prezzi, nel dettaglio l'`id` della riga.

### 12.2 Che cosa c'è nel database

| ChangeSet | Oggetto | Che cosa fa |
| --- | --- | --- |
| `20261208-13`, `-34` | `script.trgfn_righe_default_posizione_descrizione`, `script.fn_riga_posizione_in_coda` | La riga nasce in coda e, senza descrizione, con quella dell'articolo; sulle due tabelle delle attività solo la descrizione |
| `-19` | `script.trgfn_righe_guard_pending` | `riga_nr` fra le colonne ammesse |
| `-20`, `-21` | `script.trgfn_righe_guard_posizione`, `script.fn_righe_posizioni_applica` | Il numero cambia solo dal DB; il building block applica le posizioni in due passate, sotto il lucchetto della testata |
| `-22` | `script.trgfn_righe_rinumera_dopo_cancellazione` | Alla cancellazione le righe successive scalano |
| `-23` | `vendite.fn_documento_riga_sposta` | Il verbo dello spostamento (preventivo, ordine, DDT, reso) |
| `-24 … -28` | `script.fn_doc_lock_condizione_vale`, la grammatica di `script.fn_doc_lock_regola`, `trgfn_doc_righe_lock_fuori_bozza`, il guard di congelamento della fattura | Il lucchetto delle note da stampare |
| `-29`, `-30` | `script.fn_note_riga_testata`, `script.trgfn_note_validate_generic` | La nota di riga è della sua testata, letta con gli occhi del proprietario |
| `-31`, `-32`, `-38` | `vendite.trgfn_note_fatture_guard_riga_dalla_generazione`, `vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura` | Le note di riga della fattura solo dalla generazione |
| `-33`, `-36`, `-37`, `-53 … -56` | `descrizione` su `commesse_attivita` e `attivita_fatturabili`; `vendite.fn_upsert_commessa_attivita`, `vendite.fn_emit_attivita_fatturabili_da_commessa`, `vendite.fn_riga_documento_dell_attivita` | La descrizione e le note fino all'attività; i pezzi del kit |
| `-35` | `script.fn_note_righe_copia` | Il building block che copia le note di riga da righe a righe (prende la tabella delle note come `regclass`: gli acquisti lo agganceranno) |
| `-39 … -43` | Le cinque generazioni | Copiano le note di riga; non scrivono più `riga_nr` |
| `-60` (applicato il 2026-12-09) | `vendite.fn_crea_revisione_offerta` | Le note di riga delle eccezioni passano alla revisione dell'offerta (§12.4) |
| `-57 … -59` (lotto D, applicati il 2026-12-09) | `COMMENT` di `vendite.note.posizione`, `vendite.fn_note_da_stampare`, i sei template standard | Le note da stampare sulla carta (§13.4) |

I codici d'errore nuovi sono nel §7, riga 2-bis.

### 12.3 I pgTAP del cantiere

`vendite/test-righe-posizione-in-coda-v1`, `vendite/test-righe-posizione-v1`, `vendite/test-note-lock-in-stampa-v1`,
`vendite/test-note-riga-testata-v1`, `vendite/test-note-riga-fattura-dalla-generazione-v1` (il 5 rosso da owner per
costruzione), `vendite/test-righe-catena-descrizione-note-v1`; allargati `rls/test-rls-ordini-satelliti`,
`rls/test-rls-resi-satelliti`, `rls/test-rls-note-padre`, `rls/test-rls-fatture-residuo`. Lotto D (verdi dopo l'apply,
2026-12-09): `vendite/test-note-da-stampare-v1`, `documenti/test-template-standard-note-di-stampa-v1`;
corretti `documenti/test-template-standard-fattura-forma-6-v1` e `config/test-grammatica-etichetta-sorgenti-v1`.
⚠️ Rosso trovato da Tid il 2026-12-09, censimento saltato nel giro 1: `vendite/test-fn-resi-da-accreditare-chiusura-v1`
(test 3) fissava il tipo di `descrizione` di `vendite.vw_resi_da_accreditare` a `varchar(255)`, che con la D-RD-2 è
`varchar(200)` (la colonna di `resi_righe`). Corretti l'attesa e il commento; 12/12 con `testpgtap.sh`. Un `grep` su
`db/pgtap` non trova altri test che fissano a mano il tipo della descrizione.

### 12.4 Le guide (chiuse il 2026-12-09)

**D-RD-9-bis, decisa da Tid il 2026-12-09: (a), una guida sola, fuori dall'indice del sito** (`mkdocs.yml`: ci si
arriva dai link delle guide e dalla ricerca; il precedente è `guide/pgtap-come-si-scrive-un-test`). ✅ 2026-12-09
scritta: [`guide/righe-del-documento`](../../../guide/righe-del-documento.md), verificata sul catalogo di dbdev e
sulla doc auto-generata (le funzioni, le colonne, le policy delle note, i codici d'errore, i chiamanti di
`script.fn_note_righe_copia`). Due punti dell'elenco del §12.1 scritti più stretti di come erano qui:

* l'ordine delle righe in fattura: la guida dice «per codice articolo» (D-RD-12); «poi la descrizione, poi
  l'arrivo» è della pipeline del BE, ancora nella riga 5 del §7 (✅ fatta il 2026-12-09 sera: la guida lo dice
  ora, §2 e §3);
* il cliente legge le note da stampare di **ordini e fatture** (`script.fn_scope_note_cliente_perimetro`), non di
  tutti i documenti.

⚠️ Fino al 2026-12-09 sera qui c'era: «La guida non dice che la descrizione e le note entrano nella chiave di
raggruppamento della fattura: è la riga 5 del §7, non ancora fatta». ✅ Fatta con la riga 5 (§6 della guida).

| Guida | Esito |
| --- | --- |
| `gestione-preventivi` | ✅ 2026-12-09 «ordine di presentazione» della riga (la colonna `ordine`, ritirata dal giro 1) sostituito da posizione, descrizione e note, col rimando; «Vedi anche» |
| `gestione-ordini`, `gestione-ddt` | ✅ 2026-12-09 il rimando nel paragrafo delle note; «Vedi anche» |
| `gestione-offerte-commerciali` | ✅ 2026-12-09 «Vedi anche» (le note delle eccezioni verso l'ordine). ⚠️ Il file ha anche modifiche di un altro lavoro (la successione dei contratti), non committate: nel commit vanno separate |
| `modello-documento-di-vendita`, `documenti-e-stampe` | ✅ 2026-12-09 «Vedi anche» |
| `fatturazione` | ✅ 2026-12-09 la nota di testata scritta a mano su una fattura in bozza si perde alla rigenerazione del lotto (D-RD-28), col rimando; «Vedi anche» |

**Trovato scrivendo la guida, da decidere (Tid)**: la revisione dell'offerta (`vendite.fn_crea_revisione_offerta`) e
il passaggio al contratto (`vendite.fn_push_offerta_a_contratto`) non copiano le note di riga delle eccezioni,
mentre `vendite.fn_genera_ordine_da_offerta` sì. Con la D-RD-13 le eccezioni sono fuori perimetro, ma le loro note
ci sono e arrivano all'ordine: una nota di riga scritta sulla revisione N dell'offerta non arriva alla N+1, né
all'ordine generato da quella. La guida lo scrive com'è (§5). (a) Si copiano anche lì, con
`script.fn_note_righe_copia`, in un giro DB piccolo; (b) resta così, dichiarato. **Proposta: (a)** per la revisione:
una revisione che perde le note contraddice «le note viaggiano con la riga», e la revisione del preventivo le copia
già; il contratto resta fuori con la D-RD-13. ✅ **Tid, 2026-12-09: (a).** Scritto il 2026-12-09:
`20_code/vendite/20261208-60-update-fn-crea-revisione-offerta-note-di-riga-mctit.yaml` (corpo dalla doc
auto-generata, le coppie di eccezioni in due array, la copia con `script.fn_note_righe_copia` dopo il ciclo; le
note di testata restano della revisione N, come nel preventivo), e in `vendite/test-righe-catena-descrizione-note-v1`
il caso 10-bis e il presidio 1 a otto strade (piano 19). Guida `righe-del-documento` allineata (§2, §5). Nessuna
ricaduta sul BE: la firma non cambia, la copia avviene dentro il verbo. ✅ Applicato su dbdev il 2026-12-09, pgTAP
verdi, doc rigenerata (Tid); senza `/verifica-db` in una sessione nuova, scelta di Tid.
Prova (`prova_changeset.py`, scratch, 2026-12-09): `test-righe-catena-descrizione-note-v1` 17/19 senza (rossi il
presidio 1 e il 10-bis, attesi) e 19/19 con l'estratto; `test-offerta-revisione-nel-lineage-v1` 9/9 e
`test-righe-e-componenti-debiti-residui-v1` 24/24, prima e dopo. Pre-commit verde.

## 13. Il lotto D: i template standard stampano le note di riga

**La decisione** (Q-RD-2 (a), Tid 2026-12-07): la sessione DB pubblica una versione nuova dei sei template standard
che stampa le note di riga con `in_stampa = true`; il BE porta le note nei dati della stampa (§7, riga 6). Il template
del reso è fuori da questo brief.

**I fatti di partenza** (2026-12-09, dagli YAML dei seed e dalla doc auto-generata di `documenti`; l'analisi li
rilegge sul catalogo):

* I sei standard nascono in `80_data/changelog/20261020-13 … -18` e si evolvono con changeSet che scrivono **solo
  sullo standard**: una versione nuova copiata dalla pubblicata, con un blocco del testo sostituito
  (`20261020-25` l'ordine, `20261028-01` la fattura, `20261029-06` le intestazioni numeriche). Oggi stampano
  `riga_nr` e `descrizione`, nessuna nota.
* I template sono Jinja e leggono `righe` (un elenco di dizionari, `r.get(...)`), costruito dal BE. Il render gira
  con `StrictUndefined`.
* Ogni versione dichiara la **forma dei dati** che legge (`versione_contesto`), e
  `documenti.fn_guard_versione_contesto` rifiuta una stampa, o una pubblicazione, in cui le due forme non coincidono.
  La forma la produce il codice BE, il DB la riceve da chi chiama.
* Il precedente è la forma 6 della fattura (`20261028-01`): il DB pubblica lo standard nella forma nuova, il BE porta
  la sua `CONTEXT_VERSION` dopo l'apply; fra i due passi lo standard non stampa (409, non un PDF sbagliato); dopo il
  passo BE non stampano le **copie degli emittenti** rimaste nella forma vecchia, finché non passa uno script una
  tantum.

### 13.1 Che cosa c'è oggi (analisi del 2026-12-09, sul catalogo di dbdev in sola lettura)

**Gli standard e le loro forme** (fatto datato): preventivo forma 2, contratto 2, offerta 2, ordine 3, DDT 2,
fattura 6. Ogni tipo ha anche copie degli emittenti, nella stessa forma del suo standard.

**Che cosa stampano delle righe.** I sei template ciclano un elenco di dizionari (`righe`, per l'offerta
`eccezioni`) e leggono ogni chiave con `r.get(...)`. Nessuno stampa una nota di `vendite.note`, né di riga né di
testata. La fattura riceve le righe da `vendite.vw_fattura_righe_lista`: un kit è **una** riga (`KIT_PADRE`, senza
`fatture_righe_id`), e i suoi pezzi stanno dentro (`r.componenti`). Le altre righe hanno `fatture_righe_id`.

**Che cosa è una nota, per la stampa** (struttura di `vendite.note`):

* àncora `DOCUMENTO` con posizione `HEADER`, `FOOTER` o `SEZIONE`, oppure `RIGA` con `BEFORE` o `AFTER` e la riga;
  l'ordine dentro la posizione è `seq`, e c'è già l'indice `ix_note_render_order`;
* il testo è in `testo` (semplice), in `testo_md` (Markdown) o in tutti e due (`chk_note_testo_non_vuoto`);
* lo stile (`config.note_stili`: `NORMALE`, `GRASSETTO`, `AVVISO`, `PICCOLO`, `DEFAULT`) e una lingua facoltativa
  (`config.lingue`).

**Tre difetti dei template di oggi**, trovati leggendoli:

* **F1.** Lo standard del preventivo stampa il numero con `r.get("ordine") or loop.index`. Dal giro 1 la colonna è
  `riga_nr`, e `ordine` non c'è più: il numero stampato è il contatore del ciclo. Coincide con la posizione solo se
  chi prepara i dati ordina le righe per `riga_nr`. Contratto e offerta leggono `ordine` e restano così (D-RD-13).
* **F2.** Lo standard del preventivo stampa `r.get("note")` sotto la descrizione. Nessuna riga di preventivo ha una
  colonna `note`, quindi il blocco non stampa mai niente. È il posto dove andavano le note di riga.
* **F3.** Gli standard di preventivo, contratto, offerta e ordine chiudono con un riquadro fisso, «**Note demo.**
  Template HTML di prova per stampa …», che finisce sulla carta di ogni azienda. Il 2026-10-19 Tid ha tolto dagli
  standard il piede «Zero ERP…» perché era «un testo fisso del software sulla carta dell'azienda» (testata di
  `20261020-16`). Questo riquadro è dello stesso tipo. DDT e fattura non lo hanno.

**Che cosa manca nel modello.**

* `SEZIONE` non ha un significato scritto da nessuna parte: né `COMMENT`, né la pagina `manual/note`, né le guide.
  Il modello la ammette con `in_stampa`, quindi la stampa deve sapere dove metterla.
* La lingua della nota non ha un corrispettivo sul documento: nessuna tabella di vendite o anagrafiche ha una
  lingua. Filtrare le note per lingua non ha un termine di confronto.

Fatto datato, non motivo: su dbdev le note di testata da stampare ci sono, in `HEADER` e scritte in Markdown
(le «condizioni generali» dell'esempio della pagina `manual/note`), e oggi non si stampano.

### 13.2 Le decisioni del lotto D (decise da Tid il 2026-12-09: tutte come proposto)

Due scostamenti di costruzione dalle proposte, dichiarati (2026-12-09):
* la Q-LD-1 diceva `STABLE`: la funzione è **`VOLATILE`**, perché il guard di parametro solleva e scrive il log
  (la stessa ragione di `vendite.fn_annotazioni_fattura`);
* la Q-LD-6 diceva «sei changeSet»: è **uno**, `20261208-59`, che cicla sui sei tipi con la stessa trasformazione
  (il precedente è `20261029-06`). Se un tipo non ha i punti d'aggancio, si ferma tutto il changeSet.

**Q-LD-1 — Chi decide quali note si stampano, e in che ordine.**
(a) Una funzione del database, `vendite.fn_note_da_stampare(p_target_tipo, p_target_id)`, `SECURITY INVOKER`,
`STABLE`. Restituisce le note con `in_stampa = true` del documento nell'ordine di stampa: àncora, posizione, `seq`,
`id`. Per ciascuna dà la riga (vuota per la testata), la posizione, il testo, il Markdown e il codice dello stile. Il
BE la chiama e mette il risultato nel contesto. È la forma di `vendite.fn_annotazioni_fattura` e
`vendite.fn_fattura_origini`, che il builder della fattura legge già. Legge con i diritti di chi stampa: la policy
dell'operatore, o quella del cliente, che vede già solo le note da stampare.
(b) Il BE legge `vendite.vw_note` e filtra da sé. La regola «che cosa si stampa» avrebbe allora una sede nel BE e
una nel lucchetto delle note (D-RD-16), che oggi la tiene nel DB.
**Proposta: (a).**

**Q-LD-2 — Anche le note di testata.** Q-RD-2 parla delle note di **riga**.
(a) Il lotto stampa anche le note di testata da stampare: intestazione, sezione e piede. Il flag `in_stampa` vale
anche per loro, e il lucchetto della D-RD-16 le ferma fuori bozza proprio perché sono contenuto della stampa. Una
nota di testata «da stampare» che non si stampa è una promessa che il modello fa e la carta non mantiene.
(b) Solo le note di riga, come dice Q-RD-2; quelle di testata in un giro loro.
**Proposta: (a).** Allarga Q-RD-2: va decisa come tale.

**Q-LD-3 — Che cosa vuol dire `SEZIONE`.**
(a) Una nota del corpo del documento: si stampa dopo la tabella delle righe, prima dei totali. Il significato va nel
`COMMENT` di `vendite.note.posizione` e nella pagina `manual/note`.
(b) Non si stampa finché qualcuno non ne scrive il significato. Una nota con `in_stampa = true` resterebbe però
fuori dalla carta, ed è la contraddizione della Q-LD-2.
(c) `SEZIONE` si ritira dal `CHECK`: è un cambio di modello su tutte le famiglie di note.
**Proposta: (a).** `HEADER` va sotto le due parti, prima delle righe; `FOOTER` in fondo, dove oggi c'è il riquadro
di F3.

**Q-LD-4 — Il Markdown.**
(a) Il BE trasforma `testo_md` in HTML ripulito (titoli, elenchi, grassetto, corsivo, a capo; niente HTML grezzo né
link attivi) e lo passa come campo a sé; il template stampa quel campo e lascia `testo` all'escape normale. Se serve
una dipendenza nuova la autorizza Tid. È lo stesso tema del residuo «`HTML_MARKDOWN_BLOCKS` si sceglie ma non fa
niente», che si chiuderebbe con la stessa scelta.
(b) Il Markdown si stampa come testo semplice, con gli a capo. I segni (`**`, `#`, `-`) restano sulla carta.
**Proposta: (a).** Quando ci sono tutti e due, si stampa `testo`: è il testo semplice che l'operatore ha scritto per
la carta. Va detto nel `COMMENT` della funzione.

**Q-LD-5 — Una forma dei dati nuova per i sei tipi.**
(a) Sì: preventivo 3, contratto 3, offerta 3, ordine 4, DDT 3, fattura 7. Una chiave che si aggiunge è una forma
nuova: la fattura ha fatto così con le annotazioni (forma 4) e col periodo (forma 5). Così una versione che stampa
le note non gira mai su dati senza note.
(b) No: i template leggono con `r.get`, una chiave in più non rompe niente. Ma uno standard nuovo sul BE di prima
stamperebbe in silenzio senza note, e il patto della forma serve proprio a fermare quel caso.
**Proposta: (a).**

**Q-LD-6 — L'ordine dei passi e le copie degli emittenti.** È lo schema della forma 6 della fattura:
1. il DB pubblica i sei standard nella forma nuova (sei changeSet in `80_data/changelog`, solo sugli standard: la
   versione nuova copiata dalla pubblicata, coi blocchi sostituiti; se un blocco non compare esattamente una volta,
   il changeSet si ferma), più la funzione della Q-LD-1 e il suo pgTAP;
2. il BE porta le chiavi nuove e la sua forma per i sei tipi, in un passaggio solo. Fra il passo 1 e il passo 2 gli
   standard non stampano: rispondono 409 `E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA`, non stampano un PDF sbagliato;
3. Tid lancia uno script una tantum (`scripts/sql/una-tantum/2026/sql-una-tantum-copie-note-di-stampa.sql`, scritto dalla
   sessione DB) che fa la stessa sostituzione sulle copie degli emittenti. Una copia che ha ritoccato i blocchi non
   si tocca: resta `CONTESTO_SUPERATO` nello scarto, e la ripubblica chi amministra i modelli (guida
   `documenti-e-stampe` §4.3).

**Proposta: così.**

**Q-LD-7 — F1, F2, F3 nello stesso giro.** Sono negli stessi blocchi che il lotto riscrive. Le correzioni:
* F1: il preventivo stampa `riga_nr`;
* F2: il blocco `r.get("note")` del preventivo lascia il posto alle note di riga;
* F3: il riquadro «Note demo» si toglie dai quattro standard, e al suo posto vanno le note di piede.

**Proposta: sì.**

**Dichiarato, senza decisione** (lo si cambia solo se Tid lo chiede):

* **La lingua non filtra:** si stampano tutte le note da stampare, qualunque sia la loro lingua. Quale lingua
  abbia un documento è un modello che oggi non c'è.
* **Le note del kit in fattura restano fuori:** la riga `KIT_PADRE` non ha una riga di `fatture_righe` a cui
  ancorarle (§7, riga 5-ter). Le note sui pezzi non ci sono per costruzione (V-C-1-c).

### 13.3 La forma dei dati da concordare col BE (proposta per il §7, riga 6)

* Ogni riga del contesto ha `note_prima` e `note_dopo`: elenchi, nell'ordine della funzione, di
  `{testo, html, stile}`. `html` c'è solo se la nota è in Markdown e non ha `testo` (Q-LD-4 (a)). `stile` è il
  `codice_interno` dello stile.
* Il documento ha `note_documento`, con tre elenchi della stessa forma: `intestazione`, `sezione`, `piede` (Q-LD-2,
  Q-LD-3).
* Il BE aggancia le note alla riga con l'`id` della riga: sulla fattura `fatture_righe_id` di
  `vw_fattura_righe_lista`, sull'offerta l'`id` dell'eccezione, sulle altre l'`id` della riga.
* Il template stampa una nota di riga come una riga della tabella a tutta larghezza (`colspan`), sopra o sotto la sua
  riga, con la classe dello stile (`nota-GRASSETTO` …) e `white-space: pre-line`. Il CSS degli stili sta nei
  template.
* Da confermare dal BE: l'escape automatico del render vale anche per `testo` (oggi stampa le descrizioni allo
  stesso modo); `html` è l'unico campo che passa senza escape.

### 13.4 Che cosa si è costruito (2026-12-09)

| Pezzo | File | Prova |
| --- | --- | --- |
| Il significato delle posizioni, `SEZIONE` compresa, nel `COMMENT` di `vendite.note.posizione` | `00_schema/vendite/20261208-57-comment-note-posizione-mctit.yaml` | estratto in `ROLLBACK` sullo scratch |
| `vendite.fn_note_da_stampare(p_target_tipo, p_target_id)`: `INVOKER`, `VOLATILE`; le note con `in_stampa`, in ordine stabile, senza numero d'ordine (dentro una posizione è l'ordine della carta, fra posizioni e righe lo colloca il modello), col testo (`testo`, altrimenti `testo_md` e `in_markdown`) e lo stile; il guard `E_VENDITE_CHIAMATA_NON_VALIDA` su id nullo o non positivo e su un tipo che non è una partizione di `vendite.note` | `20_code/vendite/20261208-58-create-fn-note-da-stampare-mctit.yaml` | `db/pgtap/vendite/test-note-da-stampare-v1.sql`: 10/10 con l'estratto |
| I sei standard in una versione nuova, forma +1 (preventivo 3, contratto 3, offerta 3, ordine 4, DDT 3, fattura 7), con tre macro (`nota`, `note_testata`, `note_riga`) e i quattro punti d'aggancio: intestazione prima delle righe, note di riga sopra e sotto la riga, sezione dopo le righe, piede prima della chiusura; CSS degli stili. F1, F2, F3 | `80_data/changelog/20261208-59-template-standard-note-di-stampa-mctit.yaml` | `db/pgtap/documenti/test-template-standard-note-di-stampa-v1.sql`: 6/6 con l'estratto, rosso senza (il 6, F1 e F2, aggiunto da `/verifica-db` il 2026-12-09); render Jinja di prova dei sei HTML |
| I due test che asserivano la forma esatta di uno standard ora asseriscono «almeno» la forma che presidiano: la fattura «almeno 6» (origini), l'ordine «almeno 3» (etichetta). La forma esatta sta nel test nuovo | `db/pgtap/documenti/test-template-standard-fattura-forma-6-v1.sql`, `db/pgtap/config/test-grammatica-etichetta-sorgenti-v1.sql` | verdi prima e dopo l'estratto |
| Lo script una tantum delle copie degli emittenti: stesse sostituzioni, solo dove il testo compare una volta; salta (e lo scrive nel riepilogo) una copia con una bozza aperta o senza i punti d'aggancio; mantiene `derivata_da_versione_id` | `scripts/sql/una-tantum/2026/sql-una-tantum-copie-note-di-stampa.sql` | dbdev in transazione annullata, due giri: pubblicate le copie di DDT, fattura, ordine e preventivo; saltate per bozza aperta quelle di contratto e offerta; al secondo giro restano solo le saltate |
| La pagina `manual/fn_note_da_stampare` (nuova); `manual/note` («Dove va la nota sulla carta»); la guida `documenti-e-stampe` §5 (le note del documento) | doc | — |

**F3 esteso** (dichiarato, 2026-12-09): oltre al riquadro «Note demo» dei quattro standard, si tolgono le due frasi
del software sulla carta di DDT e fattura («Template HTML basato sul document context…», «Documento leggibile
prodotto dal document context FATTURA (nessuna query…)»): sono testo fisso del software come il riquadro. Restano la
frase sulla validità dell'offerta e la dicitura di legge della fattura («Il documento fiscale valido è…»).

**Non provato nel pgTAP della funzione**: il cliente che legge solo le note da stampare. La funzione è `INVOKER` e
filtra `in_stampa` da sé; la policy del cliente la provano già `test-rls-ordini-satelliti` e
`test-rls-fatture-residuo`.

**Non coperto dalla prova con lo strumento**: l'HTML che la trasformazione produce è stato estratto componendo a
mano su dbdev una transazione annullata, con sole funzioni e tabelle temporanee, per il render Jinja di prova (non è
un apply, ma non è `prova_changeset.py`).

Guardrail sui file del lotto (2026-12-09): tutti verdi.

**Dalla verifica** (`/verifica-db`, 2026-12-09):

* ⚠️ **`ordine_stampa` non era l'ordine della carta**, e la funzione diceva di sì. Metteva `SEZIONE` e `FOOTER` prima
  delle note di riga, mentre sulla carta vanno dopo le righe, e ordinava le righe per `target_riga_id`, che dopo
  `vendite.fn_documento_riga_sposta` non segue `riga_nr`. **Tid, 2026-12-09: (b), la colonna si toglie.** Il
  risultato resta in ordine stabile (testata, righe per `target_riga_id`, posizione, `seq`, `id`), ma senza un numero:
  il builder aggancia ogni nota alla riga e alla posizione e, dentro il gruppo, tiene l'ordine di arrivo; dove va
  ogni gruppo lo dice il template. Scartate: (a) tenerla documentata, perché un numero che sembra l'ordine della
  carta e non lo è resta una trappola; (c) l'ordine vero della carta, perché chiederebbe di leggere `riga_nr` da
  una tabella diversa per ogni tipo, per un'informazione che il template ha già. Allineati il changeSet
  `20261208-58` (non applicato), il pgTAP (test 3 con `WITH ORDINALITY`, test 5 sulla firma senza numero), la pagina
  `manual/fn_note_da_stampare`, `manual/note`, la guida `documenti-e-stampe` e la riga 6 del §7.
* Il test 6 del pgTAP dei template presidia F1 e F2: il preventivo legge `riga_nr`, e non più `ordine` né `note`.

**Applicato** su dbdev il 2026-12-09 (`20261208-57 … -59`), coi quattro pgTAP del lotto verdi e la doc
auto-generata rigenerata (Tid).

⚠️ **Da zero `-59` falliva** (Tid, 2026-12-09, scratch `zeroerp_ruoli --fresh`): `E_DOCUMENTI_VERSIONE_OVERLAP`. Su
un database costruito da zero le sorgenti di cinque standard le pubblica **lo stesso giorno** un changeSet precedente
dello stesso migrate (`20261020-25` l'ordine, `20261028-01` la fattura, `20261029-06` preventivo, contratto e
offerta), e due versioni dallo stesso giorno non possono stampare tutte e due. Su dbdev le sorgenti erano di giorni
prima: il ramo non scattava, e la prova sullo scratch di allora non lo vedeva. **Corretto in `-59`** (Tid: «se serve
modifichiamo il checksum»): una sorgente che comincia oggi, se non ha stampato e nessuna copia ne deriva, si spegne
(`attivo = false`) e la nuova la sostituisce dallo stesso giorno; se è in uso, il changeSet si ferma col motivo.
`validCheckSums` porta il checksum registrato su dbdev (`9:3093ab4f…`), così dbdev non lo riesegue. Prova sullo
scratch fermo prima di `-59`: l'estratto passa (cinque sorgenti spente, il DDT chiuso come prima), e un changeSet di
controllo nella stessa transazione trova per ogni standard una sola versione stampabile oggi, nella forma nuova. I
pgTAP non girano su quello scratch (fermo a metà migrate): li dà la ricostruzione da zero. La versione spenta resta
`PUBBLICATA` con `attivo = false`: non stampa (`documenti.vw_template_versioni_stampabili`), e non ha mai stampato. ✅ Tid,
2026-12-09: lo scratch ricostruito da zero arriva in fondo, verde; il migrate su dbdev passa e non riesegue `-59`
(checksum registrato invariato). Committato.

### 13.5 Guide (`scripts/guide_coinvolte.py`, 2026-12-09)

| Guida o nota | Esito |
| --- | --- |
| `guide/documenti-e-stampe` §2.3, §4.3, §5, §6 | **coerente**: la forma nuova passa da una versione nuova (§2.3); le copie nella forma vecchia si fermano e lo scarto lo dice (§4.3); il modello non interroga il database, riceve dati preparati, e le note le prepara il BE dalla funzione (§5). **Guida indietro** dopo il lotto: non diceva che le note da stampare finiscono sulla carta, né dove. ✅ 2026-12-09 aggiornata (§5, «Le note del documento», e il «Vedi anche») |
| `guide/modello-documento-di-vendita`, le note fuori bozza | **coerente**: dice «ferme solo quelle che si stampano». Il lotto fa stampare davvero ciò che la guida dà già per stampato |
| `guide/fatturazione`, le note di riga della fattura | **coerente**: le note arrivano sulla riga dalla generazione; il lotto le stampa. Le note del kit restano fuori (§7, riga 5-ter) |
| `guide/sorgente-polimorfa`, `gestione-commesse`, `automazione-db`, `gestione-pratiche` | **coerenti**: trovate per `config.sorgenti` e `vendite.fn_fattura_origini`, che il lotto non tocca |
| `guide/storicizzazione-tabelle` | **coerente**: trovata per `documenti.template_documenti_versioni`, che il lotto scrive come ogni versione nuova |
| `guide/gestione-conti-bancari`, `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, le quattro note di `anagrafiche` | **coerenti**: trovate per `script.fn_data_operativa`, che serve alla data di pubblicazione |
| `dbzero/catalogo/_note-partizioni`, `dbzero/magazzino/_note-partizioni` | **coerenti**: una nota di catalogo annota l'anagrafica, non una riga di documento, e non entra in questa stampa |

Orfani: `documenti.fn_guard_versione_contesto` e `vendite.vw_fattura_righe_lista` sono descritti da
`documenti-e-stampe` (§2.3, §6) senza essere nominati: dettagli interni. `vendite.fn_annotazioni_fattura` è il
precedente della Q-LD-1, non un oggetto che il lotto tocca. La funzione nuova ha la sua pagina `manual/` (2026-12-09).

## 14. Il giro D-SP-1 (a): lo scambio con la vicina (2026-12-09)

⚠️ Sezione scritta da `/verifica-db` il 2026-12-09: il giro ha scritto changeSet, pgTAP, seed e doc senza
aggiornare il brief. Qui c'è ciò che i file fanno; le decisioni sono quelle che le intestazioni dei changeSet
attribuiscono a Tid, confermate da Tid il 2026-12-09 (§14.2).

### 14.1 Che cosa si è costruito (applicato, verde e committato il 2026-12-09)

| ChangeSet | Che cosa |
| --- | --- |
| `20261208-72` | `script.fn_riga_sezione_documento(articolo)`: 1 articoli, 2 oneri, dall'articolo-onere (`causale_onere_id`). Sede unica della regola (D-SP-1 punto 2) |
| `20261208-73` | `script.fn_documento_riga_vicina(documento, testata, riga_nr, sezione, direzione)`: la vicina della stessa sezione, fra tutte le righe, attive o no; i buchi non contano |
| `20261208-74` | `script.fn_check_documento_riga_scambiabile(…)`: la check della capability, `GIA_IN_CIMA` / `GIA_IN_FONDO` (`E_RIGA_SPOSTAMENTO_AL_BORDO`) |
| `20261208-75` | il verbo `vendite.fn_documento_riga_scambia(documento, riga_id, direzione)`: permesso, perimetro, lucchetto della testata, la check sollevata, lo scambio dei due `riga_nr` da `script.fn_righe_posizioni_applica` |
| `20261208-76 … -79` | le quattro viste di dettaglio delle righe: in coda `sale_blocco_reason(_key)` e `scende_blocco_reason(_key)`; preventivo, ordine e DDT leggono `sezione_documento` dalla sede unica (sul preventivo è nuova) |
| `20261208-80` | `vw_fattura_righe_lista`: `sezione_documento` dalla sede unica, stesso risultato |

Seed: le otto azioni `SALI_RIGA_*` / `SCENDI_RIGA_*` in `config.azioni_riga` (id 15 … 22), il codice
`E_RIGA_SPOSTAMENTO_AL_BORDO` (`CONFLITTO_STATO`) col messaggio (id 1638). pgTAP nuovi:
`vendite/test-righe-scambio-vicina-v1` (24, come l'applicazione), `vendite/test-righe-scambio-buchi-v1` (6, dal
proprietario: i buchi 1, 5, 6); aggiornati `test-vw-resi-righe-dettaglio-v1` e
`test-vw-righe-dettaglio-sorgente-lista-v1` (le colonne in coda). `fn_documento_riga_sposta` resta com'è (punto 6).

### 14.2 Le decisioni del giro (confermate da Tid il 2026-12-09)

* **La sezione è l'articolo-onere, non la natura.** Fino a qui ordine e DDT la leggevano dalla natura congelata
  (`e_onere`), la fattura dall'articolo. Sul modello coincidono per le righe ammesse oggi; il controesempio è del
  2026-12-09 su dbdev: due righe d'ordine di un servizio una tantum, scritte prima dell'ammissione degli oneri,
  passano dalla sezione degli oneri a quella degli articoli. `e_onere` resta la natura, e su quelle righe le due
  colonne dicono cose diverse (`onere_in_bolla` valorizzato in sezione 1).
* **Il preventivo ha la sezione degli oneri.** Il §7 riga 2 (punto 1) diceva «preventivo e reso: una sezione
  sola»: è un cambio di modello, e cambia l'ordine del preventivo a video e in stampa (§14.4, riga 4).
* **La vicina fra tutte le righe, attive o no.**
* **Il reso non espone una sezione**: un onere non si rende (`E_RESO_RIGA_ONERE`, sulla natura della riga di
  bolla), e la vicina legge comunque la stessa regola.

### 14.3 Il segnaposto `20261208-81`

`20261208-81-drop-fn-documento-riga-sposta` è un segnaposto di numero (una riga di commento). ⛔ Non entra
nell'apply né nel commit di questo giro: la cartella è letta da `includeAll`, e il ritiro del verbo per posizione
viene dopo il passo del BE (§7 riga 2, punto 6), che oggi lo chiama ancora (`_righe_repo_mixin.py`, i test
`test_riga_posizione_db`). ✅ Tolto il 2026-12-09 (Tid): il giro del ritiro prende il suo numero da
`scripts/prossimo_changeset.py` quando parte.

### 14.4 Passo BE/FE (elenco chiuso)

| # | Che cosa |
| --- | --- |
| 1 | La rotta delle frecce riceve `{"direzione": "SU" \| "GIU"}` e chiama `vendite.fn_documento_riga_scambia(documento, riga_id, direzione)`, che restituisce il `riga_nr` finale. Errori: `E_RIGA_SPOSTAMENTO_AL_BORDO` (nuovo, `CONFLITTO_STATO`, valori il numero di riga), `E_VALIDAZIONE` (campo `direzione`, o documento fuori elenco), `E_<DOC>_RIGA_NON_TROVATA`, `E_RIGA_DOC_NON_BOZZA`, `E_PERMESSO_NEGATO` |
| 2 | Il file dei codici che la CI confronta col catalogo si rigenera (`E_RIGA_SPOSTAMENTO_AL_BORDO`), col ripiego senza segnaposto. ⚠️ Dall'apply fino a qui `test_error_policies_divergenza_db` è rosso |
| 3 | Le frecce si accendono dalle colonne `sale_blocco_reason(_key)` e `scende_blocco_reason(_key)` delle quattro viste di dettaglio (registro `config.azioni_riga`, `SALI_RIGA_*` / `SCENDI_RIGA_*`); le reason_key nuove nei locales it/en: `vendite.righe.sposta_reason.gia_in_cima`, `vendite.righe.sposta_reason.gia_in_fondo` |
| 4 | Il preventivo si ordina per `sezione_documento, riga_nr`, a video e in stampa, come ordine e DDT (`_righe_ordine_documento` del repository dei preventivi, il builder della stampa). Censisci i lettori dell'ordine delle righe del preventivo che contano su «solo `riga_nr`» |
| 5 | Poi il ritiro: il BE smette di chiamare `fn_documento_riga_sposta` (rotta `…/posizione/`, i suoi test); dopo, il DB ritira il verbo e, se non serve più, `E_RIGA_POSIZIONE_FUORI_DOCUMENTO` |

✅ **2026-12-09, team BE/FE: righe 1-4 fatte, e la parte BE della 5** (committate su `dev/backend-tid` il 2026-12-09).

| # | Esito |
| --- | --- |
| 1 | La rotta resta `POST …/righe/<riga_id>/posizione/` (la risorsa è la posizione della riga), col corpo `{"direzione": "SU" \| "GIU"}` e nient'altro: la vecchia chiave `posizione` è un 400 del dominio con `field`. Repository `scambia_riga` (`_righe_repo_mixin.py`) su `vendite.fn_documento_riga_scambia`; service `_riga_posizione.sposta_riga`. Test e2e sul DB vero (`test_riga_posizione_db`, 6): scambio su e giù, 404 della riga d'altro documento, bordo, ⭐ l'articolo che salta l'onere su un ordine costruito (articolo, onere, articolo), non in bozza, sorgente di DDT e reso |
| 2 | `error_policies_generated.py` rigenerato: il diff è la sola voce `E_RIGA_SPOSTAMENTO_AL_BORDO` (il DB non era avanti a git); ripiego senza segnaposto in `error_messages_fallback.py`. `test_error_policies_divergenza_db` verde |
| 3 | Le frecce di `RigheMasterDetailTable` dal BB `useAzioneRiga`, coi codici `AZIONE_RIGA_SPOSTA.<DOCUMENTO>` (`vendite/constants.js`): accese o spente dalle colonne `sale_blocco_*` / `scende_blocco_*`, motivo nel tooltip, fail-closed senza codici. Ritirato il calcolo a video (`riga_nr` ∓ 1, «giù» acceso con la ricerca). Le due reason_key in it/en |
| 4 | `PreventiviRepository._righe_ordine_documento = "sezione_documento"`, poi `riga_nr`: lista, lettura completa e stampa (il builder legge `list_righe`). `EXPLAIN` dell'SQL vero sul DB. Censimento dei lettori «solo `riga_nr`»: le due liste dello smistamento (`list_righe_smistabili_ordine`, `list_righe_smistamento`) leggono viste senza `sezione_documento`: **D-SP-2** (§14.7). Gli altri lettori a `riga_nr` sono di ordine, DDT e reso, non del preventivo |
| 5 | Il BE non chiama più `fn_documento_riga_sposta` (nessun riferimento in `backend/` né `frontend/`, fuori dal file generato delle policy e dal ripiego). Resta il ritiro lato DB (4-septies) |

Guide dopo il passo: `righe-del-documento` §3, §8 **coerente** (la riga «in ritiro» dice ora che il backend non lo
chiama più); `gestione-preventivi` §2.2, `gestione-ordini` §3, `gestione-ddt` §3 **coerenti**.

### 14.5 Guide verificate (`scripts/guide_coinvolte.py` sugli oggetti del giro, 2026-12-09)

| Guida o nota | Esito |
| --- | --- |
| `guide/righe-del-documento` §2, §3, §8 | aggiornata dal giro: le frecce col verbo nuovo, la sezione, il verbo per posizione «in ritiro». ⚠️ Descrive già lo stato dopo il passo BE (§14.4): fino ad allora le frecce mandano la posizione |
| `guide/gestione-ordini` §3, `guide/gestione-ddt` §3 | aggiornate dal giro: gli oneri dopo gli articoli, le frecce dentro il gruppo. **Coerenti** |
| `guide/gestione-preventivi` §2.2 | **guida indietro**: non diceva che il preventivo ha la sezione degli oneri. ✅ aggiornata da `/verifica-db` |
| `guide/modello-documento-di-vendita` §6, `dbzero/anagrafiche/_copia-indirizzo` | **coerenti**: citano il registro `config.azioni_riga`, che il giro allunga |
| `configurazione-liste`, `distinta-dei-kit`, `gestione-commesse`, `iva-risolutore-di-riga`, `unita-di-misura`, `uso-di-obsoleto` | **coerenti**: trovate per `catalogo.articoli`, non parlano della sezione |

Orfani: le cinque viste di riga, che nessuna guida nomina; hanno la loro pagina `manual/`, aggiornata dal giro.

### 14.6 Prove (`/verifica-db`, 2026-12-09, sullo scratch, da owner)

`-72 … -80` in fila, con il seed dei CSV simulato in coda (SIMULAZIONE: non prova il caricatore):
`test-righe-scambio-vicina-v1` 24/24, `test-righe-scambio-buchi-v1` 6/6, `test-vw-righe-dettaglio-sorgente-lista-v1`
9/9, `test-vw-resi-righe-dettaglio-v1` 6/6, `test-azioni-riga-registro-v1` 8/8; i tredici pgTAP che leggono gli
oggetti toccati senza rossi nuovi (i rossi già presenti sono gli stessi senza l'estratto). Corpi delle cinque viste
confrontati col catalogo vivo di dbdev: cambiano solo le colonne e le laterali del giro. Corretto: il `COMMENT ON
VIEW` del preventivo in `-76` (diceva «l'ordine lo chiede chi legge»).

✅ Tid, 2026-12-09: `20261208-72 … -80` applicati su dbdev, i cinque pgTAP del giro verdi, doc rigenerata
(le quattro funzioni nuove e le cinque viste); committato. Da qui riparte il team BE/FE col §14.4: fino alla sua riga 2
`test_error_policies_divergenza_db` è rosso, ed è atteso.

### 14.7 D-SP-2 — lo smistamento del preventivo segue la sezione? (✅ decisa: (a), Tid, 2026-12-10)

Il preventivo si mostra e si stampa per `sezione_documento, riga_nr` (§14.2). Due liste dello stesso preventivo
restano per `riga_nr`: le righe smistabili a ordine (`vendite.vw_preventivi_righe_smistabili_ordine`, il dialog di
smistamento riga per riga) e il pannello di smistamento (`vendite.vw_preventivi_smistamento_righe`). Nessuna delle
due viste espone `sezione_documento`. Se devono seguire l'ordine del documento, è una richiesta al team DB (la
colonna, dalla sede unica `script.fn_riga_sezione_documento`) e poi una riga d'ordine nel repository; se no, la
guida lo dice. Il BE non lo ha deciso da sé.

⚠️ **Corretto il 2026-12-10 (team BE/FE, sul codice e sulla struttura del DB): la domanda riguarda una lista sola, e
non serve il team DB.**

* **Le righe smistabili a ordine: niente da decidere.** La vista tiene solo le righe di natura merce, e un
  articolo-onere non è mai merce (`catalogo.trgfn_articoli_guard_onere_natura`): le righe sono tutte della sezione 1,
  e `sezione_documento, riga_nr` coincide con `riga_nr`. La sua rotta (`…/righe-smistabili-ordine/`) inoltre non ha
  un chiamante nel frontend: il dialog legge `…/smistamento/`.
* **Il pannello di smistamento è l'unico caso vero**: elenca tutte le righe attive, oneri compresi. Un onere
  inserito fra due articoli sta in fondo nel preventivo e in mezzo nel pannello.
* **Si fa dal BE**: la vista espone già `articolo_id`, quindi `list_righe_smistamento` può ordinare per
  `script.fn_riga_sezione_documento(s.articolo_id), s.riga_nr, s.riga_id`, dalla sede unica della regola. L'app ha
  l'`EXECUTE` sulla funzione e l'`EXPLAIN` dell'ordinamento passa (come `zeroerp_app`, 2026-12-10).

Strade: **(a)** il pannello segue l'ordine del documento, passo solo BE (proposta: la guida `righe-del-documento` §3 dà
un ordine solo per il documento, e l'operatore confronta le due liste); (b) resta per `riga_nr`, e la guida
`gestione-preventivi` §8 lo dice.

✅ **Tid, 2026-12-10: (a). Fatta dal team BE/FE lo stesso giorno, e committata.** `PreventiviRepository.list_righe_smistamento`
ordina per sezione, poi `riga_nr`. Prova sul DB vero con articolo, onere, articolo
(`test_riga_posizione_db`, `test_preventivo_lo_smistamento_segue_l_ordine_del_documento`): il pannello dà lo stesso
ordine della lista delle righe, ed è rossa con l'ordinamento di prima. Guide: `gestione-preventivi` §8 era
**indietro** (non diceva l'ordine del pannello), aggiornata con `api_preventivi` §14; `righe-del-documento` §3
**coerente**; `gestione-ordini` **coerente** (il push non cambia).

## 15. La testa del kit in fattura: descrizione e note della riga del kit (riga 5-ter, 2026-12-09)

Scritto dal team BE/FE. Lato DB è una **richiesta**: la forma la decide la sessione DB, le scelte di modello Tid.

### 15.1 Come è fatto oggi (letto sul codice e sul catalogo di dbdev, 2026-12-09)

* Sul documento il kit è **una riga** (per esempio «Kit ufficio»), con la sua descrizione e le sue note di riga.
* Il push lo **espande**: una riga di commessa per pezzo (`commesse_source_handlers`, `BoMComponentExpander`), con
  l'articolo del pezzo, la `sorgente_riga` = la riga del kit, e nel `meta` `segment_key`
  (`<DOC>:<uid>:R:<riga>#CMP:<pezzo>`), `componente_di` (l'articolo del kit), quantità e unità del kit. Con V-C-1
  (`20261208-53 … -56`) il pezzo prende il nome del suo articolo e **nessuna** nota della riga del kit.
* In fattura i pezzi sono righe di `fatture_righe` con `kit_key` (il prefisso del `segment_key`, cioè **l'istanza del
  kit**: documento e riga), `kit_articolo_padre_id`, `kit_qta`, `kit_uom_id`, `kit_descrizione_padre`. La **testa**
  del kit non è una riga: la compone `vendite.vw_fattura_righe_esposte` (`KIT_PADRE`, senza `id`; due periodi dello
  stesso kit sono due teste con la stessa `kit_key`).
* `kit_descrizione_padre` la scrive il BE (`VenditePipelineRepository.batch_insert_righe_and_mark`) con una
  sottoquery su `catalogo.articoli`: è la descrizione **dell'articolo kit**, non quella della riga del kit sul
  documento.
* Le note di riga della fattura si ancorano a una riga vera (`chk_fatture_note_anchor`: `RIGA` con
  `target_riga_id`, FK su `fatture_righe`), e le scrive solo la generazione (`E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE`).
  `vendite.fn_note_da_stampare('FATTURA', …)` restituisce note di testata e di riga; il builder della fattura dà alla
  testa del kit due elenchi vuoti (riga 6 del §7), e lo standard della fattura (lotto D) stampa già `note_prima` e
  `note_dopo` su **ogni** riga di primo livello, la testa del kit compresa.

### 15.2 Che cosa non va

* **Le note della riga del kit** non arrivano in fattura: è la V-C-1-c (a), decisa da Tid il 2026-12-09 come
  «per ora», con la riga di testa che «le prenderà in un giro suo».
* ⚠️ **Trovato in questa analisi: la descrizione della riga del kit non arriva in fattura.** Se l'operatore scrive
  sull'ordine «Kit ufficio — allestimento sala riunioni», la testa del kit in fattura stampa il nome dell'articolo
  («Kit ufficio»). Contraddice la decisione del §1 («la descrizione modificata arriva fino alla fattura») e la guida
  `righe-del-documento` §4 («viaggia con la riga … fino alla fattura»); `gestione-commesse` §«`fn_upsert_commessa_attivita`» e `gestione-listini`
  dicono «il nome del kit la fattura lo porta a parte», senza dire che è il nome dell'articolo. La D-RD-21 punto 4 ha
  portato `kit_descrizione_padre` a 200 caratteri come le descrizioni di riga, ma nessuno ci scrive quella della riga.
  È un difetto del modello, non un tema nuovo: stesso punto della catena (la testa del kit) e stessa causa (i pezzi
  non portano niente della riga del kit), quindi sta qui con le note.

### 15.3 Le decisioni (Tid)

**D-KT-1 — Da dove prende la descrizione la testa del kit in fattura.**
* **(a)** dalla riga del kit sul documento, copiata lungo la catena come la descrizione delle altre righe (D-RD-3):
  una colonna `kit_descrizione` su `commesse_attivita` e `attivita_fatturabili`, scritta per i pezzi dalla madre del
  push (`vendite.fn_upsert_commessa_attivita`, la descrizione della `sorgente_riga` quando l'articolo è diverso: è la
  stessa regola di V-C-1-b letta al contrario) e propagata dall'emissione; il BE scrive `kit_descrizione_padre` da lì
  al posto della sottoquery sull'articolo. Si ferma al push, come la descrizione (proposta);
* (b) la legge il BE alla generazione, con una funzione del DB «la riga del kit di questa attività»: niente colonne,
  ma la descrizione non si ferma al push e il BE rilegge il documento d'origine;
* (c) resta il nome dell'articolo, e le guide lo dicono.

**D-KT-2 — Dove vanno in fattura le note della riga del kit.**
* **(a)** una **nuova ancora `KIT`** per le note della fattura: la nota è della testa (`fattura` + `kit_key`), con
  `BEFORE` / `AFTER` come le note di riga. Lungo la catena la stessa ancora sull'attività: l'emissione copia le note
  della riga del kit sulle attività dei pezzi con ancora `KIT` (non `RIGA`, quindi non finiscono sui pezzi); il
  trigger che lega l'attività alla riga di fattura le porta sulla fattura con la `kit_key` della riga, una volta sola
  (`p_una_volta`). Sulla carta la testa le stampa sopra e sotto il kit, senza cambiare la forma dei dati né lo
  standard (proposta);
* (b) sulle righe dei pezzi, con la convenzione «una nota su una riga di kit è della testa» e la stampa che le
  raccoglie: niente ancora nuova, ma la nota sta su una riga che non è la sua (è la V-C-1-c (b)/(c), scartata);
* (c) lette alla stampa dal documento d'origine, attraverso la `kit_key`: niente copia, ma contraddice la D-RD-22
  (le note si copiano e si fermano all'emissione) e fa dipendere la fattura da un documento che può cambiare.

Con (a) una testa ripetuta (lo stesso kit su due periodi, due teste con la stessa `kit_key`) stampa le note due
volte, una per testa: è lo stesso kit.

✅ **Tid, 2026-12-09: D-KT-1 (a) e D-KT-2 (a), come proposto.**

### 15.4 Richiesta al team DB (scritta per (a) e (a), le decisioni di Tid)

1. **La descrizione (D-KT-1 (a))**: `kit_descrizione varchar(200)` su `commesse_attivita` e `attivita_fatturabili`;
   scritta dalla madre del push per i pezzi di un kit (NULL fuori dal kit), propagata dall'emissione; il backfill delle
   righe non ancora in fattura, come V-C-1. Il contratto al BE: il campo nella lettura delle attività da fatturare.
2. **Le note (D-KT-2 (a))**: l'ancora `KIT` nella grammatica di `vendite.note` (`chk_note_anchor_tipo`) e nei vincoli
   delle partizioni `note_attivita_fatturabili` e `note_fatture`, con la chiave della testa (per esempio
   `target_kit_key`, uguale a `fatture_righe.kit_key`, e sulla fattura verificata contro le sue righe); la copia
   all'emissione (`vendite.fn_emit_attivita_fatturabili_da_commessa`) e al legame con la riga
   (`vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura`); il guard «solo dalla generazione» esteso all'ancora;
   `vendite.fn_note_da_stampare('FATTURA', …)` che le restituisce con la `kit_key`; `vw_fattura_righe_lista` che espone
   `kit_key` sulla testa, perché il builder ci agganci le note. Da dire nel giro: che cosa fa la nota di credito di un
   kit con le note della testa.
3. **Chi cambia per primo**: il builder della fattura oggi **ferma la stampa** su un'ancora che non conosce (riga 6 del
   §7). Quindi prima il BE impara l'ancora `KIT` (aggancio per `kit_key` sulla testa; nessun cambio di
   `CONTEXT_VERSION`, la forma resta quella), poi il DB la scrive. In alternativa nello stesso giro, col BE committato
   insieme. La descrizione non ha ordine: il BE legge la colonna quando c'è.
   ⏳ **2026-12-10, team BE/FE: il BE aspetta i nomi.** Per imparare l'ancora gli servono due nomi che qui sono solo
   «per esempio»: la colonna con la chiave della testa restituita da `vendite.fn_note_da_stampare` e quella esposta da
   `vw_fattura_righe_lista`. La sessione DB li scrive qui quando costruisce il giro; il BE si aggancia prima
   dell'apply. La videata delle righe ha lo stesso bisogno: `NoteDiRigaPaginaMixin` oggi dà alla testa del kit due
   elenchi vuoti.
   ✅ **2026-12-10, sessione DB: i nomi sono al §15.6.**
4. **pgTAP**: un kit con descrizione e note sulla riga del documento, fino alla fattura; due pezzi dello stesso kit
   (la nota una volta); due periodi (due teste); un pezzo non prende le note della testa.

Lato BE, dopo il giro: `batch_insert_righe_and_mark` (la descrizione dalla colonna, non dall'articolo; la descrizione
del kit nel bucket di `_aggrega`, che già separa per `kit_key`), il builder della fattura (le note della testa per
`kit_key`), i test. Guide da riallineare: `righe-del-documento` §4-§6, `fatturazione` (la testa del kit),
`gestione-commesse` §«`fn_upsert_commessa_attivita`», `gestione-listini` §5.2.1.

### 15.5 Guide verificate

| Guida | Esito |
| --- | --- |
| `righe-del-documento` §4, §5 | **contraddetta dal codice di oggi** sulla descrizione della testa del kit (§15.2): è il difetto, non un cambio di modello. Sulle note dice già che restano sul documento (V-C-1-c (a)): coerente |
| `gestione-commesse` §«`fn_upsert_commessa_attivita`», `gestione-listini` §5.2.1 | **coerenti** sulle note; ambigue sulla descrizione («il nome del kit»), da precisare col giro |
| `fatturazione` §«Come si aggrega» | **coerente**: il kit separa per `kit_key`; la testa non è descritta oltre |
| `documenti-e-stampe` §5 | **coerente**: con D-KT-2 (a) la forma dei dati non cambia |

### 15.6 La ricognizione del giro e i nomi del contratto (sessione DB, 2026-12-10)

Letta la struttura su dbdev e nella doc auto-generata, in sola lettura. Costruito lo stesso giorno: l'esito è al
§15.7, e dove la costruzione ha corretto la ricognizione il testo qui sotto è quello corretto.

**I nomi del contratto**

| Dove | Nome | Note |
| --- | --- | --- |
| `vendite.note` | ancora `anchor_tipo = 'KIT'`, colonna `target_kit_key` (`text`) | ammessa solo su `note_fatture` e `note_attivita_fatturabili`: le altre partizioni hanno già il loro CHECK, che la rifiuta. Posizioni `BEFORE` e `AFTER`, `target_riga_id` NULL |
| nota `KIT` della fattura | `target_id` = fattura, `target_kit_key` = `fatture_righe.kit_key` | obbligatoria |
| nota `KIT` dell'attività | `target_id` = attività, `target_kit_key` NULL | l'attività è già il pezzo di un solo kit: la chiave nasce sulla riga di fattura |
| `vendite.fn_note_da_stampare` | `target_kit_key`, in coda | NULL sulle note di testata e di riga |
| `vendite.vw_note` | `nota_target_kit_key`, in coda | ⚠️ mancava nel §15.4: la videata legge le note da qui, non da `fn_note_da_stampare`. La colonna è in tutte e quattro le `vw_note` (acquisti, magazzino e catalogo: sempre NULL), perché la forma è una sola e la presidia `test-viste-note-gemelle-v1` |
| `vendite.vw_fattura_righe_lista` | `kit_key`, in coda | valorizzata solo sulla testa (`KIT_PADRE`) |
| `vendite.commesse_attivita`, `vendite.attivita_fatturabili` | `kit_descrizione` (`varchar(200)`) | NULL fuori dal kit, sempre valorizzata su un pezzo |

**Da dove viene `kit_descrizione`.** La scrive la madre del push, per la riga con `#CMP:` nella `segment_key`:

1. la descrizione della riga del kit sul documento (`sorgente_riga`);
2. una rettifica: `kit_descrizione_padre` della riga di fattura che corregge. È la regola che la descrizione di riga
   segue già. Il §15.4 non la copriva: il reso scrive la rettifica senza sorgente, quindi dalla `sorgente_riga` non
   si ricaverebbe niente, e la nota di credito direbbe un nome diverso da quello della fattura;
3. la descrizione dell'articolo kit (`componente_di` nel `meta`): le righe di contratto non hanno una descrizione, e
   una provenienza può essere il documento intero.

**La nota di credito di un kit** (domanda del §15.4 punto 2): porta la descrizione, non le note. È ciò che succede
già alle righe sciolte, perché una rettifica non ha una riga di documento da cui copiarle.

**Quando la testa si ripete.** Oltre ai due periodi (§15.3), la testa si ripete anche quando i pezzi hanno IVA diverse
o il plafond spezza il kit. La `kit_key` è la stessa, quindi la regola è la stessa: le note escono su ogni testa.

**Chi può scrivere una nota `KIT` in fattura.** Solo la generazione, come le note di riga.
⚠️ `trgfn_note_fatture_guard_riga_dalla_generazione` confronta la porta con `target_riga_id`, che su una nota `KIT` è
NULL: non basta aggiungere l'ancora. La porta resta la riga di fattura che si sta legando, e il guard verifica che
quella riga sia della fattura e abbia la `kit_key` della nota. Così la chiave è verificata senza una FK.

**Gli oggetti del giro**

| # | Che cosa |
| --- | --- |
| 1 | `vendite.note`: `target_kit_key`, `chk_note_anchor_tipo`, `chk_fatture_note_anchor`, `chk_ven_note_att_anchor` |
| 2 | `kit_descrizione` sulle due tabelle, e il riempimento dei pezzi non ancora in fattura |
| 3 | `script.fn_note_righe_copia`: impara l'ancora di partenza e di arrivo, con default `RIGA`. È la sede unica della copia (accodamento, «una volta sola»): una funzione gemella per il kit sarebbe una seconda copia della regola |
| 4 | `vendite.fn_upsert_commessa_attivita`: scrive `kit_descrizione` |
| 5 | `vendite.fn_emit_attivita_fatturabili_da_commessa`: porta `kit_descrizione`; copia le note della riga del kit sui pezzi con ancora `KIT`; la riemissione toglie anche quelle |
| 6 | `vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura`: le note `KIT` sulla `kit_key`, una volta sola |
| 7 | `vendite.trgfn_note_fatture_guard_riga_dalla_generazione`: l'ancora `KIT` |
| 8 | `vendite.fn_note_da_stampare`, `vendite.vw_note`, `vendite.vw_fattura_righe_lista`: le colonne in coda |
| 9 | Il ritiro (§14.4 riga 5): `DROP` di `vendite.fn_documento_riga_sposta`; i commenti di `script.trgfn_righe_guard_posizione` e `script.fn_righe_posizioni_applica`, che la nominano; `E_RIGA_POSIZIONE_FUORI_DOCUMENTO` e il suo messaggio, che solo quel verbo solleva; `test-righe-posizione-v1` riscritto sul verbo dello scambio |

La pulizia del lotto (`vendite.fn_cleanup_fatture_by_ids`) non cambia: cancella le note per `target_id`, quindi anche
quelle del kit. Le policy di `note_fatture` filtrano su `in_stampa` e sulla fattura, non sull'ancora: il cliente vede
le note del kit che si stampano.

Range: sedici numeri chiesti, dati da Tid il 2026-12-10 (da `20261210-20` a `-35`); usati tredici.

**Passo BE/FE (elenco chiuso)**

| # | Quando | Che cosa |
| --- | --- | --- |
| 1 | prima dell'apply | `_note_di_stampa.py`: l'ancora `KIT` si aggancia alla testa per `target_kit_key` = `kit_key`. Senza, la stampa di una fattura con una nota di kit si ferma (`_posizione_sconosciuta`) |
| 2 | prima dell'apply | La lettura di `fn_note_da_stampare` in `vendite_repository.py` elenca le colonne: `target_kit_key` e `kit_key` si possono chiedere solo quando esistono. O la lettura lo tollera, o le righe 1-3 si committano insieme all'apply |
| 3 | prima dell'apply | `NoteDiRigaPaginaMixin` sulla fattura: `note_prima` e `note_dopo` della testa. `partitioned_note_repository.py` è comune a tutti i domini e può leggere `nota_target_kit_key` per tutti: dall'apply la colonna c'è in ogni `vw_note` |
| 4 | dopo l'apply, `20261210-33` compreso (§15.8) | `pipeline_repository.py`: `kit_descrizione` nella lettura delle attività; `batch_insert_righe_and_mark` la scrive al posto della sottoquery su `catalogo.articoli`; entra nella chiave di `_aggrega` |
| 5 | dopo il ritiro | `E_RIGA_POSIZIONE_FUORI_DOCUMENTO` esce da `error_messages_fallback.py`, e `error_policies_generated.py` si rigenera: lì il codice **resta**, segnato RITIRATO (§15.9). Fino ad allora `test_error_policies_divergenza_db` può essere rosso. Nello stesso giro si riallineano i testi di `E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE` (ora dice «di riga e di kit»), `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE` e `E_RESO_RIGA_NON_TROVATA` (ora nominano `fn_documento_riga_scambia`) |

`ANCHOR_TIPI_AMMESSI` resta `DOCUMENTO`, `RIGA`: una nota `KIT` non si scrive dall'API.

### 15.7 Il giro costruito (sessione DB, 2026-12-10)

**Stato: applicato su dbdev e sullo scratch, pgTAP verdi, doc rigenerata, committato il 2026-12-10.**

| # | Passo | Chi | Stato |
| --- | --- | --- | --- |
| 1 | I tredici changeSet, i due CSV dei codici d'errore, i pgTAP | sessione DB | [x] 2026-12-10 |
| 2 | Le guide e le pagine `manual/` | sessione DB | [x] 2026-12-10 |
| 3 | `/verifica-db`, in una sessione nuova (§15.8) | Tid | [x] 2026-12-10 |
| 4 | Le righe 1-3 del passo BE/FE (§15.6) | team BE/FE | [x] 2026-12-11 (§15.10) |
| 5 | Apply, pgTAP su dbdev, doc auto-generata, commit (§15.9) | Tid | [x] 2026-12-10 |
| 6 | Le righe 4 e 5 del passo BE/FE | team BE/FE | [x] 2026-12-11 (§15.10) |

| ChangeSet | Che cosa |
| --- | --- |
| `20261210-20` | `vendite.note`: l'ancora `KIT`, `target_kit_key`, i CHECK |
| `20261210-21` | `kit_descrizione` sulle due tabelle delle attività, col riempimento |
| `20261210-22` | `script.fn_note_righe_copia`: l'ancora di partenza e di arrivo |
| `20261210-23` | `fn_upsert_commessa_attivita`: scrive `kit_descrizione` |
| `20261210-24` | L'emissione porta il nome e le note del kit |
| `20261210-25`, `-26` | Le note sulla testa del kit, una volta sola; il guard della fattura |
| `20261210-27`, `-28`, `-29` | `fn_note_da_stampare`, le quattro `vw_note`, `vw_fattura_righe_lista`: la chiave del kit in coda |
| `20261210-30`, `-31`, CSV dei codici | Il ritiro: i commenti, `DROP` di `fn_documento_riga_sposta`, il codice `E_RIGA_POSIZIONE_FUORI_DOCUMENTO` ritirato con `obsoleto_dal`. Il `-32`, che lo cancellava, è tolto (§15.9) |

Il `-33` è la vista con una testa sola (§15.8). I numeri `-34` e `-35` non sono usati; il `-32` non si riusa.

**Prove** (scratch, da owner, in ROLLBACK):

* L'estratto dei tredici changeSet passa per intero. Le rollback, in ordine inverso, riportano il catalogo com'era,
  salvo due cose: `nota_target_kit_key` resta, vuota, nelle `vw_note` di acquisti, magazzino e catalogo (voluto, lo
  dice il `-28`), e `chk_ven_note_att_anchor` torna con la stessa regola scritta in un'altra forma. La prova ha
  trovato le rollback di `-28`, `-29` e `-31` che ridavano permessi più larghi di prima: corrette.
* Permessi, proprietario, volatilità e `search_path` delle funzioni e delle viste toccate: uguali prima e dopo.
* `test-righe-catena-kit-v1` (nuovo): 22 verdi. Regressione mirata su 70 file: nessun rosso nuovo. I sei file con un
  rosso lo hanno anche senza i changeSet.
* `test-righe-posizione-v1`, riscritto sul verbo dello scambio: 8 verdi e 4 rossi da owner (5, 7, 8, 9), uguali
  senza i changeSet, perché il proprietario è la porta che il test prova chiusa.

⚠️ Non provato prima dell'apply: i pgTAP come `zeroerp_app` (verdi dopo, Tid); il riempimento di `kit_descrizione` sui dati veri,
perché lo scratch non ha righe (il caso costruito è al §15.8); i `loadUpdateData` dei CSV.

**Guide verificate** (2026-12-10). Aggiornate nello stesso giro: `righe-del-documento`, `fatturazione`,
`gestione-commesse`, `gestione-listini`. Segnano come non ancora fatto ciò che aspetta il BE/FE: il nome del kit
sulla testa e le note del kit a video. Chi fa le righe 1-4 toglie quei tre avvisi, e con la riga 1 aggiunge le note
del kit alla tabella «Le note del documento» di `documenti-e-stampe`, che oggi descrive ciò che la stampa fa già.

### 15.8 La verifica del giro (`/verifica-db`, 2026-12-10)

**Corretto** nei file non applicati:

* Le intestazioni di nove changeSet citavano D-KT-1 per le note e D-KT-2 per il nome: al contrario del §15.3.
* Il `COMMENT` di `vendite.fn_riga_documento_dell_attivita` diceva «le note del kit non scendono sui pezzi»: si
  riscrive in `20261210-24`. Quello del trigger del guard su `vendite.note_fatture` parlava delle sole note di riga: si
  riscrive in `20261210-26`. Le due rollback rimettono il testo di prima.
* La pagina `manual/` di `script.trgfn_note_validate_generic` diceva che ogni nota non di riga è della testata.

**Provato in più** (scratch, da owner, in ROLLBACK, casi costruiti):

* il riempimento di `20261210-21` su righe nate col codice di prima: pezzo con la riga del kit, pezzo senza, rettifica,
  attività già in fattura, riga sciolta; i trigger tornano accesi come prima;
* la porta del guard aperta dal proprietario: un altro kit, un'altra fattura e una GUC che non è un numero si rifiutano.

**D-KT-3 — I pezzi di un kit con due nomi diversi nella stessa fattura.** Decisa da Tid il 2026-12-10: **(a)**.

`vendite.vw_fattura_righe_esposte` raggruppa la testa anche per `kit_descrizione_padre`, ma riaggancia i componenti
senza guardarla. Se i pezzi dicono due nomi, con la vista di prima escono **due teste e ogni componente sta sotto tutte e due**; un
componente `VALORIZZATO` porta così il suo importo due volte, e le note del kit escono due volte. Oggi non succede,
perché la generazione legge il nome dall'articolo in un colpo solo. Con la riga 4 del §15.6 il nome viene dal pezzo, e
il modello ammette due nomi: un pezzo si emette, il nome cambia (la riga del documento, o l'articolo del kit per un
contratto), l'altro pezzo si smista di nuovo e si emette dopo. Lo stato si raggiunge coi soli verbi del database:
costruito sullo scratch, due pezzi danno 2 teste e 4 componenti.

* **(a)** La testa è una per kit, e il nome è quello del suo primo pezzo (per `riga_nr`): la vista toglie
  `kit_descrizione_padre` dal raggruppamento. Un changeSet nuovo (`20261210-33`, nel range già dato) col suo pgTAP.
  Provata sullo scratch: il controesempio dà una testa e due componenti, e i tre pgTAP della vista restano verdi
  (proposta: `kit_key` è l'istanza del kit, il nome non la divide);
* (b) due nomi, due teste, ciascuna coi suoi pezzi: il nome entra nell'aggancio dei componenti e nella finestra di
  `vw_fattura_righe_lista`. Lo stesso kit si legge però come due kit, con la quantità ripetuta.

**Costruito** e applicato il 2026-12-10: `20_code/vendite/20261210-33-update-vw-fattura-righe-esposte-nome-kit-mctit.yaml`.

* Il nome è quello del primo pezzo che ne porta uno: `kit_descrizione_padre` ammette `NULL` su una riga di kit.
* Sostituisce una scelta scritta nella pagina della vista («due righe padre invece di una fusione silenziosa,
  degradazione sicura»): non era sicura, perché i componenti si ripetevano.
* Il `COMMENT` della vista è riscritto al presente.
* pgTAP: `test-vw-fattura-righe-esposte-tre-modi-v1`, test 19-23. Con la vista di prima sono tutti
  rossi, totale del documento compreso (433 invece di 408: l'importo del valorizzato si ripete davvero). Col `-33` tutti verdi, come gli altri file che
  leggono la vista; il caso costruito coi soli verbi dà una testa e due componenti; la rollback rimette corpo e
  `COMMENT` identici.

È sul database prima della riga 4 del BE, che è ciò che rende il caso possibile.

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del giro): `righe-del-documento`, `fatturazione`,
`gestione-commesse`, `gestione-listini` **coerenti** (aggiornate col giro); `documenti-e-stampe` **indietro** sulla
tabella delle note, e la aggiorna la riga 1 del BE; `catalogo/_note-partizioni` **indietro** (diceva che le
note di tutti gli schemi hanno la stessa forma: `target_kit_key` sta solo in `vendite.note`), aggiornata;
`magazzino/_note-partizioni` e `uso-di-obsoleto` **coerenti**, viste per ricerca dei nomi e non lette per intero.

### 15.9 L'apply del 2026-12-10, e il codice ritirato

Su dbdev l'apply ha registrato `20261210-20 … -31` e `-33`, e si è fermato sul `-32`: cancellava
`E_RIGA_POSIZIONE_FUORI_DOCUMENTO`, che `dbops.error_log` cita (`fk_error_log_messaggio_errore_id`). Sullo scratch, che
non ha log, il `-32` è passato.

Il metodo era sbagliato: un codice che è stato sollevato non si cancella, si ritira con `config.codici_errore.obsoleto_dal`
([guida dei messaggi d'errore](/guide/Messaggi-di-Errore-e-Generazione-Log), «Ritirare un codice, non cancellarlo»).
Corretto così:

* il codice e il suo messaggio tornano nei due CSV, il codice con `obsoleto_dal` 2026-12-10 e la nota del ritiro. Li
  scrive il caricatore (`20260614-08`, `runOnChange`), su dbdev e sullo scratch;
* il changeSet `-32` è tolto: non è mai stato committato né applicato su dbdev. Sullo scratch resta la sua riga nel
  `databasechangelog`, senza file e senza effetto. Il numero `-32` non si riusa.

Rilanciata da Tid lo stesso giorno, la migrazione passa: su dbdev e sullo scratch il codice è in catalogo con
`obsoleto_dal` 2026-12-10. pgTAP verdi, doc rigenerata.

⚠️ `/verifica-db` non l'ha visto: la prova gira sullo scratch, dove il log è vuoto.

### 15.10 Il passo BE/FE (2026-12-11)

**Stato: fatto, committato (`bc43887d6`) e provato a video da Tid il 2026-12-11.** Le correzioni delle due verifiche, in fondo
al paragrafo, sono committate con l'archiviazione.

| # (§15.6) | Che cosa |
| --- | --- |
| 1 | `_note_di_stampa.py`: l'ancora `KIT` in `NoteDiStampa.per_kit`; `sulle_righe` prende `chiave_kit` (`kit_key`, la dichiara il solo builder della fattura). Una testa ripetuta porta le note su ognuna; una nota di kit senza la sua testa va nel log, come una nota di riga orfana. `context_version` resta 7 |
| 2 | `VenditeRepository.list_note_da_stampare` legge `target_kit_key`, senza tolleranza: la colonna c'è |
| 3 | `PartitionedNoteRepository.list_note_di_righe(…, kit_keys=)`, una lettura sola per pagina; `NoteDiRigaPaginaMixin` con `_righe_note_chiave_kit` (`kit_key` sulla fattura). `target_kit_key` esce anche nelle note dell'API, per tutti i domini (NULL fuori dalla fattura) |
| 4 | `kit_descrizione` in `list_attivita_da_fatturare`, nello snapshot del kit, nella chiave di `_aggrega` e in `batch_insert_righe_and_mark`, al posto della sottoquery su `catalogo.articoli`. Un pezzo senza nome del kit ferma la generazione (`E_GROUP_ATTIVITA_INVALID_DATA`), come senza la sua UoM: la scala dei ripieghi è del database |
| 5 | `E_RIGA_POSIZIONE_FUORI_DOCUMENTO` tolto da `error_messages_fallback.py`; il testo di `E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE` dice «di riga e di kit». `error_policies_generated.py` l'ha rigenerato lo stesso giorno un'altra sessione (magazzino), e la rigenerazione contiene anche i codici di questo giro: va committato una volta sola |

**Trovato in più, fuori dall'elenco**: `NoteDrawer.vue` mostrava ogni nota non di riga come «Documento», quindi anche
quella di un kit. Ora l'ambito è «Kit» (`note.tag_kit`).

**Prove**: 110 test BE del blocco verdi, coi test sul database in transazione annullata; nuovo
`test_testa_kit_in_fattura_db.py`, che va dalla lettura delle attività alla testa del kit a video e in stampa, con due
pezzi su due periodi; 56 test dei presidi sui codici d'errore (uno saltato); 17 test FE; mypy e ruff puliti. Il modello
standard della fattura stampa `note_prima` e `note_dopo` su ogni riga di primo livello, testa del kit compresa (letto
sulle tre versioni pubblicate in forma 7). ⚠️ I test BE sono stati lanciati senza i controlli di sistema di Django:
l'albero conteneva una modifica a metà di un'altra sessione (`magazzino`, `obsoleto_dal`) che fermava l'URLconf.

**Guide verificate**: `righe-del-documento` §4, §6, §8, `fatturazione` (come si aggrega, come si espone un kit) e
`documenti-e-stampe` §5 **aggiornate**, coi tre avvisi «al 2026-12-10» tolti; `gestione-listini` e `gestione-commesse`
**coerenti**.

**La verifica (`/verifica`, 2026-12-11).** Tre difetti, corretti col loro test:

* `chk_note_kit_key`, il vincolo nuovo della madre, non era nella mappa di `PartitionedNoteService`: sarebbe uscito col
  messaggio generico. Lo diceva `test_note_vincoli_mappati_db`, fuori dall'elenco dei test lanciati nel giro.
* Il form di una nota di kit (`NotaForm.vue`) offriva le posizioni di testata, e la «Posizione» appariva vuota. Ora
  offre quelle di riga.
* Il drawer delle note della fattura offriva la scelta della riga, che il database rifiuta in ogni stato (D-RD-19). Ora
  non la offre (`noteDiRigaScrivibili` in `dominiNote.js`). Le note di riga e di kit già scritte si leggono soltanto, col
  motivo accanto all'ambito (ok Tid): aprirle o eliminarle finiva in un errore 500.

**Seconda verifica (2026-12-11).** La riga di una nota ferma mostrava ancora hover e cursore a mano, per un clic che non
fa niente: `righe-cliccabili` (`ListaConfigurabile`, `DrawerTabLista`) ora accetta anche una funzione per riga, e
`ListaConFormInline` le passa `rigaModificabile`.

Sei test di `test_fattura_document_context_builder` erano rossi: le righe finte non avevano `kit_key`, che il builder
legge senza tolleranza. Aggiornate. Ora `apps.vendite` è verde per intero, test sul database compresi.

Manuali rimasti indietro, aggiornati: `api_righe_documento`, `api_fattura_dettaglio` (diceva ancora che una nota resta
scrivibile su una fattura congelata), `api_note_documento`, `template_fattura_contratto`.

### 15.11 La chiusura (2026-12-11)

Prova a video di Tid superata. Le suite, lanciate una volta prima di archiviare:

| Suite | Esito |
| --- | --- |
| Django intera | 7016 test verdi, 391 saltati perché chiedono il database |
| `apps.vendite` col database vero | 2823 verdi, nessuno saltato |
| vitest intera | 1760 verdi |
| pgTAP del cantiere | 13 file verdi: la catena, il kit, la posizione, lo scambio, le note, la stampa, le viste della fattura |

⚠️ **Gli smoke non erano nel giro**: quello notturno del 2026-12-11 ha trovato rosso
`smoke-fatturazione-aggregazione-righe`. La fixture comune (`crea_attivita_lockata`) scriveva l'attività di un pezzo di
kit senza `kit_descrizione`, e la generazione si fermava, come deve. Ora la copia dalla riga di commessa, come
l'emissione; gli otto smoke di fatturazione e resi sono verdi.

⚠️ **La corsa intera dei pgTAP non è valida da questa sessione**: manca la password dell'utente applicativo
(`~/.pgpass`), e chi chiede il proprietario gira come app. I 13 file sono lanciati con l'utente del file d'ambiente,
che qui è `zeroerp_app`. Resta fuori `test-righe-scambio-buchi-v1`, che vuole il proprietario. Il lato DB non è cambiato
dopo l'apply del 2026-12-10, coi pgTAP verdi (§15.9).
