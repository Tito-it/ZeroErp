# Brief — Il negozio dell'area clienti: il piano di sviluppo

## ⏭️ Chi riparte — aggiornato al 2027-01-02

**Riparte Tid, col collaudo a video della vendita (riga 9) e con le decisioni aperte in fondo a questa testata. La sessione DB riparte col giro DB 2 (riga 6) quando c'è un file vero del gestionale di origine (riga 6-bis).** Le richieste al team BE/FE sono chiuse (letto dal codice il 2027-01-02): il §19.5 e il §20.6 con `7b9bd6436` (§23), il §21.4 e il punto 1 del §22.5 con `20e72661d`; del §22.5 resta il punto 2, da guardare a video. ⚠️ Superato da questa riga ciò che segue dice «riparte il team BE/FE». Il §21 (la correzione chiesta dalla CI, `20261230-39`) e il §22 (le tre decisioni nate dalla corsa dei pgTAP, `20261230-40`) sono **applicati e committati** (2027-01-01): pgTAP verdi come applicazione, rubinetto degli accumulatori a zero contro dbdev, doc auto-generata rigenerata. Nella stessa corsa sono stati corretti sei pgTAP rimasti indietro (§21.6). `/verifica-db` su questi due giri non è stata fatta. I tredici changeSet `20261230-15` … `-27` (i tre del terzo giro di ritorno della vendita, §19, e i dieci di R-17, l'email dell'azienda, §20) sono **applicati e committati** (2026-12-31, §20.10): pgTAP verdi come applicazione, doc auto-generata rigenerata. ⚠️ Superato da questa riga ciò che più sotto dice «non applicata e non committata». `/verifica-db` è fatta sui due giri (2026-12-31, §20.9): nessun difetto nei changeSet, rinforzato il pgTAP nuovo (39 casi), un `COMMENT` di colonna e una nota del catalogo errori. R-17 è scritta e provata sullo scratch (2026-12-31), non applicata e non committata: Tid ha deciso lo stesso giorno che l'indirizzo dell'azienda è l'email del suo contatto predefinito, che la mail del negozio ha un ambito suo (`AZIENDA`) e che a negozio aperto l'email non si toglie (§20.1). Dopo l'apply il team BE/FE ha anche il §20.6. R-15 e R-16 sono scritte e provate sullo scratch (2026-12-31), non applicate e non committate. Dopo l'apply riparte il team BE/FE con il §19.5. Lo stesso giorno Tid decide le tre scelte rimaste dal giro DB 1 e due del §18.4 (§19.1). In parallelo resta a Tid il collaudo a video della vendita (riga 9). Il giro BE/FE 1 è scritto per intero (2026-12-31, §18): i sei punti del §15.4 e i sette del §17.5, provati sul database vero e negli spec, e rivisti (`/verifica`, §18.6). Non è committato e non è stato guardato a video. Il negozio dell'operatore è una voce sua del menu, «Negozio» (vetrina, categorie, richieste di prezzo), sotto l'area `shop`; il cliente vede le immagini, scarica il PDF dell'ordine, restringe gli ordini a un periodo e sceglie la consegna abituale dal profilo. A Tid, oltre al collaudo, cinque scelte fatte scrivendo da confermare (§18.4) e una nata dalla revisione (§18.6). ⚠️ Superato lo stesso giorno: il lato DB ha due richieste aperte, R-15 e R-16 (§9, §19). Resta anche il giro DB 2, che aspetta un file del gestionale. La storia dei giri precedenti: il secondo giro di ritorno del DB (R-10 … R-14, changeSet `20261230-08` … `-14`) è applicato e committato (2026-12-31, §17.9); R-10 corregge la conferma del carrello che andava in 500, e la riprova a video con l'articolo in AGGIUNTA è di Tid, nel collaudo della riga 9. La mail della fattura chiesta dal cliente è passata alle fatture dell'area clienti (Q-23). Il primo giro di ritorno del DB (R-3 … R-9, §15) è applicato: pgTAP verdi e doc rigenerata (2026-12-30). Il lato **cliente** è scritto dal 2026-12-30 (§14): dodici rotte e gli
schermi, dalla scelta della fornitura all'ordine confermato, col processo delle mail (§14.4), la
pagina delle richieste di prezzo (§14.5), le immagini e i testi dell'articolo (§14.7), i pulsanti su ordine e bolla (§14.8), l'interruttore del negozio (§14.9) e il censimento del §3.6 (§14.10).

Il giro DB 1 è **applicato e committato** (2026-12-30): i 31 changeSet `20261229-07` … `-38` sono su dbdev, i nove pgTAP e i presidi trasversali sono verdi come applicazione, la doc auto-generata è rigenerata. La revisione prima dell'apply ha corretto due difetti, e dopo l'apply un'asserzione del test delle letture (§13.5). Al team BE/FE: il giro BE/FE 1 (§5.2) con le sette richieste in fondo al §13.4; fra queste la richiesta 3, i testi di 12 chiavi dei motivi e di 33 intestazioni di colonna, che tengono rosso `check-i18n-keys` finché non arrivano. In parallelo la sessione DB può partire col giro DB 2 (riga 6), che aspetta da Tid un file vero del gestionale di origine (riga 6-bis). A Tid restano tre scelte da confermare, nessuna ferma il BE/FE: il prezzo di riga in un'unità diversa dalla base (§13.2, in fondo); P-30, la mail del processo con ambito `OPERATORE`; P-36, «conferma la vendita» ammessa anche al cliente non sospeso (§13.4). Il contratto è scritto campo per campo (2026-12-29,
§4.5): il team BE/FE può scrivere le rotte su quelle forme. Lo precedono la lettura delle guide senza esito (§8, §12),
le nove domande Q-10 … Q-18 con le tre precisazioni, tutte decise da Tid lo stesso giorno (§12.3), e diciassette
correzioni al piano (§12.2). Il passo 0 è fatto (§3.2-bis). Tid ha dato il via il 2026-12-29, insieme a D-S1 e
D-S2 (§5.1), a Q-7 … Q-9 (§7.1) e all'approvazione degli schermi. Il riscontro dello stesso giorno fra il brief e gli
schermi approvati (§4.4) ha trovato D-S1 e Q-7 in contraddizione: Tid ha deciso che vale D-S1, e Q-7 è ritirata. A Tid
resta la prova della base su un telefono vero (riga 2), che non ferma il DB. L'analisi critica del 2026-12-29 (§11) ha
corretto il contratto, il freno sulla bolla, il processo della conferma e l'ordine dei passi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | ✅ | Le proposte Q-1 … Q-6, approvate (Tid, 2026-12-27) | §7 | — |
| 0-bis | ✅ sessione DB | La revisione dello schema `shop` com'è oggi: pagine `manual/` e guida riallineate (2026-12-28) | §10 | — |
| 0-ter | ✅ Tid | L'apply di `20261227-67` (i `COMMENT`), i pgTAP verdi, la doc rigenerata (2026-12-28) | §10.1 | — |
| 0-quater | ✅ Tid | Le decisioni Q-7 … Q-9, nate dall'analisi critica, e le sue correzioni al piano: approvate (2026-12-29) | §7.1, §11 | — |
| 1 | ✅ Tid | Il via alla base del frontend e al giro DB 1 (2026-12-29) | — | — |
| 2 | Tid | La base dell'area clienti è costruita (2026-12-29): manca la prova del vetro su un telefono economico (D-FE-6) | §5.1 | — |
| 2-bis | ✅ Tid | I nove schermi approvati, D-S1 e D-S2 decise (2026-12-29). Le fatture sono un lavoro a parte, in [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1 | §5.1 | — |
| 2-ter | ✅ Tid | D-S1 contro Q-7: vale D-S1, Q-7 è ritirata (2026-12-29) | §4.4 | — |
| 2-quater | Tid | La riga `RIFIUTATA` (Q-9) e la `NON_ORDINABILE`, costruite senza un disegno, con lo stile delle altre: da guardare a video | §14.2 | — |
| 2-quinquies | ✅ Tid | Le nove domande Q-10 … Q-18 e le tre precisazioni, decise (2026-12-29) | §12.3 | — |
| 3 | ✅ sessione DB | Giro DB 1: tutta la vendita, dal catalogo alla richiesta del prezzo, scritta e provata sullo scratch (2026-12-29). Lo stato, changeSet per changeSet, è al §13 | §3, §4.5, §9, §13 | — |
| 4 | ✅ Tid e sessione DB | `/verifica-db`, l'apply, i pgTAP verdi come applicazione, la doc rigenerata, il commit (2026-12-30) | §3, §13.5 | — |
| 5 | ✅ team BE/FE, poi Tid | Giro BE/FE 1. ✅ Il lato cliente, il processo delle mail, le richieste di prezzo, le immagini e i testi dell'articolo, i pulsanti su ordine e bolla, l'interruttore del negozio, il censimento del §3.6, la revisione (`/verifica`, §14.11) e il commit (2026-12-30). ✅ I sei punti del §15.4 e i sette del §17.5, con vetrina, categorie e immagini per il cliente (2026-12-31, §18): scritti e provati, **da committare** | §5.2, §14, §15.4, §17.5, §18 | la conferma delle scelte del §18.4 e del §18.6, il commit |
| 6 | sessione DB | Giro DB 2: import, codici esterni, esportazione. Va in parallelo alla riga 5 | §6 | 6-bis, e il via di Tid |
| 6-bis | Tid | Un file vero del gestionale di origine | §6 | — |
| 7 | team BE/FE | Giro BE/FE 2: la pagina dell'import e l'esportazione | §6 | 5, 6 |
| 8 | ✅ sessione DB | Il giro di ritorno della vendita: R-3 … R-9, scritte e provate sullo scratch (2026-12-30) | §9, §15 | — |
| 8-ter | ✅ Tid e sessione DB | `/verifica-db`, l'apply, i pgTAP verdi, la doc rigenerata, il commit (2026-12-30) | §15.3, §15.5 | — |
| 8-quater | ✅ sessione DB | Il secondo giro di ritorno della vendita: R-10 … R-14, nate dalle prove di Tid, verificate (§16), scritte e provate sullo scratch (2026-12-30) | §9, §16, §17 | — |
| 8-quinquies | Tid e sessione DB | ✅ Il secondo giro di ritorno del DB (R-10 … R-14): `/verifica-db` (§17.7), le sue tre decisioni (§17.8), l'apply dei sette changeSet (2026-12-30), i pgTAP verdi come applicazione, la doc rigenerata e il commit (2026-12-31, §17.9) | §17 | — |
| 8-sexies | ✅ sessione DB | Il terzo giro di ritorno della vendita: R-15 (il canale dell'ordine al cliente) e R-16 («Metti in vendita» propone la sola merce), scritte e provate sullo scratch (2026-12-31) | §9, §19 | — |
| 8-septies | ✅ Tid e sessione DB | `/verifica-db` (§20.9), l'apply di `20261230-15` … `-17` con il seed di `tipi_entita.csv`, i pgTAP verdi come applicazione, la doc rigenerata, il commit (2026-12-31, §20.10) | §19.4, §19.7 | — |
| 8-octies | ✅ team BE/FE | Il canale sugli ordini del cliente e il picker di «Metti in vendita»: scritti e provati (2026-12-31), committati (`7b9bd6436`, 2027-01-01) | §19.5, §23 | — |
| 8-nonies | ✅ sessione DB | R-17, l'email dell'azienda: il negozio non si apre senza, a negozio aperto non si toglie, la mail del negozio è d'azienda e dice a chi rispondere. Scritta e provata sullo scratch (2026-12-31) | §9, §20 | — |
| 8-decies | ✅ Tid e sessione DB | `/verifica-db` (§20.9), l'apply di `20261230-18` … `-27` (insieme alla riga 8-septies) coi due CSV degli errori, i pgTAP verdi come applicazione, la doc rigenerata, il commit (2026-12-31, §20.10) | §20.5, §20.8 | — |
| 8-undecies | team BE/FE | L'ambito `AZIENDA` nel processo delle mail, il «rispondi a» nella spedizione, i tre codici nuovi | §20.6 | 8-decies |
| 8-duodecies | ✅ sessione DB | La correzione chiesta dalla CI: in `config.fn_email_bozza_crea` l'azienda che manca resta `E_VALIDAZIONE`, quella che non esiste ha il suo codice `E_EMAIL_AZIENDA_INESISTENTE`. Scritta e provata sullo scratch (2027-01-01) | §21 | — |
| 8-terdecies | ✅ Tid e sessione DB | L'apply di `20261230-39` coi due CSV, il pgTAP come applicazione, la doc rigenerata, il commit con la ragione della baseline (2027-01-01). `/verifica-db` non fatta | §21.5 | — |
| 8-terdecies-bis | ✅ Tid | Le tre decisioni nate dalla corsa dei pgTAP: l'entità del carrello, il rubinetto su `E_FATTURA_NON_TROVATA`, il legame della richiesta di mail (2027-01-01) | §21.7 | — |
| 8-terdecies-ter | ✅ sessione DB | Le tre decisioni scritte e provate sullo scratch (2027-01-01) | §22 | — |
| 8-terdecies-quater | ✅ Tid e sessione DB | L'apply di `20261230-40` con `tipi_entita.csv` e `tipi_legami_fattura.csv`, i tre pgTAP come applicazione, il rubinetto contro dbdev, la doc rigenerata, il commit (2027-01-01). `/verifica-db` non fatta | §22.6 | — |
| 8-terdecies-quinquies | ✅ team BE/FE | La chiave i18n dell'entità del carrello: nei due locales (2027-01-01, `20e72661d`). Il punto 2 del §22.5, la scheda «Legami», è da guardare a video: riga 9 | §22.5 | — |
| 8-quaterdecies | ✅ team BE/FE | Il quarto codice nella tassonomia degli errori: policy e ripiego (`20e72661d`, letto dal codice il 2027-01-02) | §21.4 | — |
| 8-undecies | ✅ team BE/FE | L'ambito `AZIENDA` nel processo delle mail, il «rispondi a» nella spedizione, i tre codici nuovi: scritti e provati (2026-12-31), committati (`7b9bd6436`, 2027-01-01) | §20.6, §23 | — |
| 8-bis | sessione DB | Il giro di ritorno dell'import: le richieste nate nella riga 7, insieme | §9 | 7 |
| 9 | Tid | Il collaudo a video della vendita, su telefono vero. Dentro: le pagine nuove del §18, ciò che il §23.5 elenca e la scheda «Legami» della fattura (§22.5, punto 2), mai guardati a video | §8, §18.5, §22.5, §23.5 | — |
| 9-bis | Tid | Il collaudo a video dell'import e dell'esportazione | §8 | 8-bis |
| 10 | chi chiude | Guide, archiviazione di questo brief, dell'analisi e del brief dell'interfaccia | §8 | 9, 9-bis |

**Decisioni aperte di Tid:** i punti 1, 2 e 3 del §18.4 e le scelte 1 e 3 del §23.4, da confermare (la 2 è decisa il 2027-01-01). Le sei scelte P-49 … P-54 fatte scrivendo R-17 (§20.3) sono confermate il 2026-12-31. ⚠️ Superato il 2026-12-31: «il via a R-17» è dato, e R-17 è scritta (§20). Decise il 2026-12-31: P-30 col blocco (§19.1), P-38, P-40 e P-41 (§19.3). Decise il 2026-12-31 (§19.1): l'unità non base, P-30 nelle linee, P-36, e i punti 4 e 5 del §18.4. Quella della sua revisione è decisa il 2026-12-31 (§18.6). Le tre nate dalla revisione del secondo giro di ritorno (§17.7) sono decise il 2026-12-30 (§17.8). Q-20 … Q-23 sono decise il 2026-12-30 (§16.2). P-23 è decisa il 2026-12-30: un'area «Negozio» a sé (§14.6). Per il giro DB 2 manca un file vero del gestionale di origine, e all'apertura c'è Q-24: la forma della tabella dei codici esterni (§6, lettura del 2027-01-02).
**Da committare:** solo questo brief, con la sezione §23 rimessa e la testata del 2027-01-02. ⚠️ Superato ciò che segue: il giro BE/FE del §23 è committato (`7b9bd6436`, 2027-01-01, senza push), e i due giri DB sono committati (§20.10). Prima: il terzo giro di ritorno del DB (§19): tre changeSet, `tipi_entita.csv`, tre pgTAP, guide e pagine `manual/`, questo brief; e R-17 (§20): dieci changeSet, `codici_errore.csv` e `messaggi_errore.csv`, un pgTAP nuovo, quattro guide, quattordici pagine `manual/`. ⚠️ Riga superata: il giro BE/FE del §18 è committato e pushato (`f867899c8`, `3b75fd574`). Prima: il giro BE/FE del 2026-12-31 (§18): backend, frontend, doc. Il secondo giro di ritorno del DB è committato il 2026-12-31 (§17.9).

> **Aperto il** 2026-12-27 · **Ultima revisione:** 2027-01-02 (rimessa la sezione del giro BE/FE persa nel merge, §23, e testata riallineata; prima, il 2027-01-01, la correzione chiesta dalla CI, §21, e le tre decisioni, §22; prima, il 2026-12-31, il giro BE/FE del §19.5 e del §20.6, §23; prima, lo stesso giorno, R-17, l'email dell'azienda, §20; prima, lo stesso giorno, il terzo giro di ritorno del DB, §19; prima, lo stesso giorno, il giro BE/FE del §18 con la sua revisione al §18.6)
> **Chi scrive:** sessione DB (`dev/db-tid`), su richiesta di Tid. **A chi:** la sessione DB e il team BE/FE.
>
> **I tre documenti del negozio, e che cosa tiene ciascuno:**
>
> - [analisi-negozio-area-clienti](analisi-negozio-area-clienti.md): il modello, le decisioni D-N1 … D-N17, i problemi
>   S-1 … S-10 e le strade scartate. Qui si citano per numero e non si ricopiano;
> - [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md): gli schermi, la navigazione, le decisioni D-FE-1 …
>   D-FE-6;
> - **questo**: l'ordine del lavoro, il contratto fra DB e BE/FE, le prove. Per l'ordine vale questo, e sostituisce le
>   fasi del §0 dell'analisi e del §4 del brief dell'interfaccia.
>
> **Brief vicini verificati (2026-12-27):** i due qui sopra, e quelli già elencati nell'analisi (accessi, multi-face, i
> tre sull'import). [brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md): la sua D-AO-7 porta
> sulla pratica le richieste «a chi può decidere» fra operatori. La richiesta del prezzo del cliente non ci passa, perché
> D-N13 la mette sulla riga del carrello.
>
> **Guide verificate:** `scripts/guide_coinvolte.py` sui venti oggetti toccati ne restituisce ventisette, più tre note di
> dominio. Gli esiti di quelle lette in questo giro sono al §8; le altre si leggono all'apertura del giro DB 1.

---

## 1. Che cosa si costruisce

Un cliente entra nell'area clienti, sceglie per chi e per quale fornitura, vede il catalogo coi suoi prezzi, riempie il
carrello e lo conferma. Nasce un ordine già confermato, e la conferma gli arriva per mail. Un operatore decide che cosa è
in vendita, risponde alle richieste di prezzo e importa i dati dal gestionale di origine.

Fuori: pagamento online, ricevute (D-M6), resi, multilingua, disponibilità a magazzino.

## 2. Come si riducono i passaggi

L'analisi prevedeva sei lotti, ciascuno prima DB e poi BE/FE: sei consegne. ZeroErp non è in produzione, e nessuno usa
un lotto a metà. Quindi:

1. **Due consegne invece di sei.** Il giro DB 1 porta tutta la vendita insieme; il giro DB 2 porta l'import, che non ha
   oggetti in comune col primo e aspetta un file di esempio.
2. **Il contratto è scritto prima** (§4). Il BE/FE prepara rotte e schermi su quelle firme mentre il DB costruisce. Chi
   scopre che una firma non va la cambia qui, prima di scrivere codice intorno.
3. **I due team non si aspettano**: la base del frontend parte subito, e il giro DB 2 va in parallelo al giro BE/FE 1.
4. **Un giro di ritorno per consegna.** Ciò che il BE/FE trova mancante lato DB si raccoglie nel §9 e si fa in una volta
   per la vendita e in una per l'import. Fa eccezione ciò che blocca del tutto il lavoro. ⚠️ Corretto il 2026-12-29
   (§11, punto 9): il giro era uno solo e aspettava l'import, che aspetta un file del gestionale. Il collaudo della
   vendita restava fermo per un pezzo con cui non ha oggetti in comune.
5. **Niente ponti.** Nessuna firma vecchia tenuta viva, nessuna doppia scrittura, nessuna migrazione di dati di prova: ciò
   che non va si rifà. ⛔ Restano le regole dei changeSet: uno già pushato non si modifica, si corregge con uno nuovo.
6. **Il DB dà risposte complete.** Una lettura per schermo, coi prezzi, i totali e i motivi già dentro: il BE non compone
   e non calcola, e una rotta è una chiamata.

Che cosa **non** si taglia: i pgTAP di RLS e di perimetro, la prova sullo scratch, `/verifica-db`. Un prezzo o un'IVA di un
altro cliente è un danno di classe A anche prima della produzione.

## 3. Giro DB 1 — La vendita

### 3.1 Che cosa è già provato

Prova del 2026-12-27 sullo scratch, in `ROLLBACK`: un cliente costruito, col suo listino (100, variazione −5) e un titolo
IVA, letto prima dall'operatore e poi dalla sua veste `CLIENTE`.

| Prova | Esito | Che cosa ne segue |
| --- | --- | --- |
| Prezzo letto dalla veste, con la RLS | nessun prezzo, `E_CATEGORIA_LISTINO_NON_MAPPATA` | S-1 confermato. L'errore è anche falso: il listino c'è, il cliente non lo vede |
| IVA letta dalla veste, con la RLS | il titolo sparisce, **senza errore** | S-9 confermato: classe A |
| Prezzo e IVA letti come li legge una `SECURITY DEFINER` | 95 e titolo, uguali all'operatore | la porta è una `SECURITY DEFINER`, e basta |
| Inserire l'ordine dalla veste, anche da proprietario | rifiutato: «Accesso negato per scope emittente fiscale» | ⚠️ **corregge l'analisi §5**: il cliente si ferma già alla nascita dell'ordine, per `script.trgfn_guard_emittente_scope`, e non solo al cambio di stato |

### 3.2 Il passo 0: l'ordine dal carrello, prima di tutto il resto

È il pezzo più rischioso, e va provato per primo: un prototipo del verbo sullo scratch, da carrello a ordine confermato,
con un articolo semplice e un kit. Se un altro guard ferma la veste `CLIENTE`, si scopre qui.

- **La nascita.** `script.trgfn_guard_emittente_scope` prende un ramo per la veste `CLIENTE`: passa solo **dentro una
  `SECURITY DEFINER`** e solo se l'azienda della riga è quella della veste. Fuori da una `DEFINER` il cliente resta fermo,
  e le tabelle degli ordini non prendono policy di scrittura.
- **Lo stato.** Il verbo del carrello scrive `CONFERMATO` con `script.fn_doc_scrivi_stato`, la porta comune, che accetta
  solo un verbo del proprietario. `vendite.fn_cambia_stato_ordine` **non si tocca**: un cliente che la chiama su una bozza
  dell'operatore è rifiutato come oggi. È più stretto della strada dell'analisi §5, che metteva l'eccezione dentro quel
  verbo. I controlli della conferma (righe, aliquote, prezzi autorizzati) restano nel guard di transizione, e scattano.
  ⚠️ Precisato il 2026-12-29 (§11, punto 12): quei controlli **non** garantiscono che ogni riga abbia un prezzo. La regola
  2 del guard conta le sole righe attive, e la regola 5 ferma i soli prezzi in attesa o rifiutati
  (`script.fn_check_prezzi_autorizzati`). Che ogni riga arrivi col prezzo lo garantisce il solo verbo del carrello.
- **Il permesso.** Il verbo scrive un passaggio manuale senza `script.fn_guard_passaggio`, la metà della porta che
  controlla il permesso: il cliente non ha `emetti_ordine`. Il permesso lo controlla il verbo (la veste, il cliente, il
  suo carrello). È un'eccezione al modello del documento, e sta fra le garanzie allentate del §3.6.
- **Da leggere nel passo 0:** da dove l'ordine prende `fatturazione_trigger` e il termine di pagamento quando lo crea un
  operatore, per fare lo stesso; che cosa succede se l'azienda non ha un registro per gli ordini.

### 3.2-bis L'esito del passo 0 — 2026-12-29

Prototipo sullo scratch, in `ROLLBACK`, niente lasciato sul database. Il mondo è costruito coi builder dei pgTAP: un
cliente, la sua veste `CLIENTE` accesa, un listino attivo legato alla categoria del conto (100, variazione −5), un
articolo semplice e un kit con due componenti. Il verbo è una `SECURITY DEFINER` di prova che scrive testata, righe e
componenti e porta l'ordine a `CONFERMATO` con `script.fn_doc_scrivi_stato`. Lo stesso verbo è stato chiamato prima
dall'operatore del mondo e poi dalla veste del cliente.

| Prova | Esito |
| --- | --- |
| Il verbo dalla veste `CLIENTE`, col guard di oggi | rifiutato: `E_SCOPE_EMITTENTE`. È il fermo del §3.1, e scatta anche dentro una `DEFINER` |
| Lo stesso, col ramo `CLIENTE` nel guard (veste accesa sull'azienda della riga) | l'ordine nasce e arriva a `CONFERMATO`. **Nessun altro guard ferma la veste**, né sulla testata, né sulle righe, né sui componenti, né sul passaggio di stato |
| L'ordine del cliente contro quello dell'operatore | uguali: numero dal registro, canale `SHOP`, riga semplice a 95 con origine `CATEGORIA`, kit a 30 con origine `COMPONENTI` e i due componenti da `LISTINO_BUNDLE`, totali |

**I due limiti della prova**, che chiude il pgTAP lanciato come applicazione. Sullo scratch la sessione è del
proprietario, che non può vestirsi da `zeroerp_app`. Quindi non sono provate la condizione «solo dentro una `DEFINER`»
del ramo nuovo, e la metà «chi esegue è il proprietario» della porta dello stato. Che fuori da una `DEFINER` il cliente
resti fermo lo dice già la prova del §3.1, fatta come applicazione.

**Le letture chieste dal §3.2 e dal §3.5:**

- `fatturazione_trigger`: il verbo non lo scrive. `vendite.trgfn_ordini_normalize` lo prende dal conto
  (`billing_account.fatturazione_ordini`) e ripiega su `CONFERMATO`, come per l'operatore.
- Il termine di pagamento: il database non lo ricava, per nessuno. L'ordine dell'operatore porta quello che arriva dal
  form. Da dove il form lo propone si legge scrivendo le forme di ritorno, e il verbo usa la stessa sede.
- L'azienda senza un registro per gli ordini: la nascita si ferma in `vendite.fn_assegna_numero_documento`. Non è
  provato con quale codice: entra fra i codici d'errore della conferma.
- L'azione `invia_email` è a catalogo, attiva. ⚠️ Letto il 2026-12-29: l'utente tecnico del processo **non** ce l'ha, e
  non la prende. I verbi della bozza riconoscono l'identità del processo (Q-13, §12.3).

**Che cosa il prototipo ha fatto emergere, e corregge il piano:**

| # | Il fatto | Che cosa ne segue |
| --- | --- | --- |
| P0-1 | Il risolutore del prezzo non dà un prezzo a un kit (`E_PREZZO_LISTINO_RIGA_NON_TROVATA`): il prezzo del kit è la somma dei componenti, e nasce con `vendite.fn_ordine_riga_componenti_init` | catalogo, scheda e carrello leggono il prezzo di un kit da `vendite.fn_ordine_riga_componenti_preview`, non dal risolutore. La porta del prezzo del §4.1 ha due strade, e il test 9 le confronta |
| P0-2 | L'inizializzazione mette nel kit anche il componente facoltativo | il negozio vende il kit com'è inizializzato per l'operatore: il cliente non sceglie i componenti. Va scritto nel §4.1 |
| P0-3 | Il risolutore dell'IVA vuole l'imponibile vuoto, e senza un'aliquota rende `origine = ASSENTE` senza errore. Alla conferma il guard di transizione ferma la riga con un prezzo e nessuna aliquota | il caso «IVA assente» del test 7 lo ferma un guard che c'è già; la lettura del prezzo deve dire «non ordinabile» prima, col suo motivo |
| P0-4 | L'ordine non ha una colonna per l'indirizzo: sta in `vendite.ordini_indirizzi`, con tipo, fotografia e origine. Il guard `vendite.trgfn_doc_indirizzi_guard_cliente` rifiuta già l'indirizzo di un altro (`E_INDIRIZZO_DOC_NON_DEL_CLIENTE`) | «indirizzo di un altro» del test 7 è un guard che c'è già. Resta da leggere con quale tipo d'indirizzo l'ordine porta la consegna: `script.fn_resolve_indirizzo_documento` sullo scratch non ne ha uno configurato |
| P0-5 | Dentro una `DEFINER` `user_insert` è il proprietario, per il cliente come per l'operatore | l'autore di un ordine non si legge da `user_insert`: il censimento del §3.6 parte dal registro delle transazioni |

### 3.3 Le tabelle

Nomi proposti; lo schema è `shop`, che oggi ha le sole ricevute.

| Oggetto | Che cosa porta | Decisione |
| --- | --- | --- |
| `anagrafiche.emittenti_fiscali_utilities.aperta_negozio` | quali utility dell'azienda hanno un negozio, accanto a `aperta_iscrizione`. Non copia i suoi due guard sul contatore (G-10) | D-N9 |
| `shop.articoli_vendibili` | articolo, azienda facoltativa (`emittente_soggetto_ruolo_id`), sì o no, e il segno «omaggio». La riga dell'azienda vince su quella generale. Unica per coppia, `NULLS NOT DISTINCT`. Solo merce | D-N2, D-N5, Q-16, Q-17-bis |
| `vendite.ordini`, `vendite.ddt` | due colonne ciascuna: quando la vendita è stata confermata, e da chi. Sulla bolla valgono per la sola bolla senza ordine | Q-10-bis |
| `shop.categorie` | codice, descrizione, ordine, azienda facoltativa | D-N17, Q-1 |
| `shop.articoli_vendibili_categorie` | il legame, più d'una per riga vendibile. Un guard rifiuta la categoria di un'altra azienda | D-N17 |
| `catalogo.articoli_immagini` | il file nello storage, tipo, peso, impronta, ordine, la principale (una sola) | D-N15 |
| `vendite.articoli_descrizioni_aggiuntive` | c'è già: `descrizione` si allarga, e l'indice btree `ix_articoli_descrizione_aggiuntiva` si ritira nello stesso changeSet (sotto) | D-N15, Q-3 |
| `shop.carrelli` | il cliente, lo stato, l'indirizzo di consegna (origine e chiave, G-6), l'ordine nato, la versione (§4.2); per la conferma per mail (§3.5): la bozza creata, i tentativi, l'ultimo errore. **Uno aperto per cliente.** Non porta l'azienda: la ricava dal conto (G-8) | D-N4, D-N9, Q-14 |
| `shop.carrelli_righe` | articolo, unità, quantità; per la richiesta del prezzo: quando è chiesta, prezzo dato, scadenza, chi ha risposto; oppure il rifiuto col suo motivo; quando l'avviso al cliente è partito | D-N13, D-S1, Q-9 |

Le immagini dell'articolo riusano i building block dell'immagine del soggetto (2026-12-29): lo storage e
`cancella_file_orfani`, `core/services/immagini.py`, `risposta_miniatura`.

⚠️ **L'indice sulla descrizione** (2026-12-29, §11 punto 4). `descrizione` ha un indice btree, e una voce btree ha un tetto
di circa 2700 byte: un testo di 2000 caratteri può superarlo, e l'operatore riceverebbe un errore di PostgreSQL al
salvataggio. L'indice si ritira insieme all'allargamento; per la ricerca resta il trigram
(`ix_vendite_articoli_descrizione_aggiuntiva_trgm`). Il pgTAP salva un testo di 2000 caratteri non comprimibile.

Regole comuni:

- RLS su tutto `shop`: il cliente **non scrive** nessuna tabella; l'operatore lavora sulle sue aziende. Ogni scrittura è
  un verbo (D-1 … D-5 del permesso nel verbo). ⚠️ Corretto il 2026-12-29 (§11, punto 14): il cliente non prende nemmeno
  una policy di lettura. Ogni sua lettura passa da una funzione `SECURITY DEFINER` del §4.1, quindi la policy non avrebbe
  un lettore: senza, il cliente resta chiuso, e c'è una superficie in meno da provare.
- Le tabelle che puntano all'articolo entrano fra le escluse di `catalogo.fn_articolo_usato`, o mettere un articolo in
  vetrina ne bloccherebbe la struttura (analisi §10.2).
- Un articolo si vede se è vendibile, se un listino attivo dell'azienda per l'utility del cliente lo porta, se è merce
  ed è ammesso su una riga d'ordine (§4.5; Q-12-bis, Q-16). La regola sta in una funzione sola, la stessa per il
  catalogo, il carrello e la conferma. ⚠️ Il testo di prima diceva «vendibile, attivo, non obsoleto e non solo
  componente»: era più largo di ciò che la riga d'ordine accetta.
- Il carrello **non fotografa il prezzo**: lo ricalcola a ogni lettura. L'unico prezzo che tiene è la risposta di un
  operatore.

### 3.4 Il freno per il cliente da verificare (D-N6)

Un motivo nuovo in `script.fn_check_ddt_emittibile`, letto con `anagrafiche.fn_soggetto_da_verificare_del_billing_account`,
la stessa sede del freno della fattura. ⚠️ Corretto il 2026-12-29 (§13.3): la check alimenta il pulsante, ma ogni guard
della bolla solleva solo i codici che porta nel nome. I due motivi nuovi li solleva un guard nuovo.

Il soggetto è quello del **conto della bolla** (`vendite.ddt.billing_account_id`). ⚠️ Corretto il 2026-12-29 (§11, punto
5): il testo di prima lo prendeva dal conto dell'ordine da cui nasce la bolla, e una bolla senza ordine sarebbe passata.
D-N6 ferma la merce, non la merce degli ordini. Il conto della bolla è facoltativo: senza conto non c'è un soggetto da
verificare, e il freno non scatta.

**Il secondo freno: il cliente sospeso** (Q-10-bis, Tid 2026-12-29). Stessa check, un altro motivo: il cliente del conto
della bolla è sospeso (sospeso fatturabile, sospeso non fatturabile, richiesta di sospensione) e la vendita non è
confermata. Vale per ogni bolla, anche scritta da un operatore e anche senza ordine. Lo guarda la bolla quando si emette.
La conferma è un gesto dell'operatore, con l'azione `emetti_ordine`: sull'ordine, oppure sulla bolla che non ha un ordine
(§4.5). L'ordine non confermato non esce nell'esportazione (D-N10).

### 3.5 La conferma per mail (D-N14, S-10)

L'ordine nasce nella transazione del cliente; stampa e mail vengono **dopo**, da un processo per azienda che gira con
l'utente tecnico, come `draina_coda_stampa`. Il processo:

1. legge gli ordini nati da un carrello la cui conferma non è partita: è il lavoro da fare, senza una coda in più;
2. stampa col pezzo che usa già «Emetti»;
3. prepara e conferma la mail coi verbi della bozza, al contatto predefinito del cliente;
4. segna sul carrello che la conferma è partita. Se qualcosa fallisce, l'ordine resta confermato e il giro dopo riprova.

La coda dei lavori non si usa dalla sessione del cliente: `dbops.fn_accoda_lavoro` accetta solo un operatore a proprio nome
(`E_CODA_SCOPE_ALTRUI`), e aprirla sarebbe un'eccezione in più.

Lato DB: la voce in `dbops.processi`, la lettura del punto 1, il verbo del punto 4. **Da verificare nel passo 0:** se
l'utente tecnico ha l'azione `invia_email`.

⚠️ **Corretto il 2026-12-29, dopo la lettura delle guide** (§12):

- **Il permesso** (Q-13). L'utente tecnico non ha `invia_email`. I verbi della bozza (`config.fn_email_bozza_crea`,
  `_da_documento`, `_conferma`; nel codice sono quattro, con `_allega_documento`: §13.4, P-31) riconoscono l'identità viva di questo processo, con
  `script.fn_scope_identita_processo`, come fa già `config.fn_email_chiudi_esito`. Il processo resta senza permessi.
- **Lo stato della conferma** (Q-14). Quattro valori: `DA_FARE`, `IN_INVIO`, `SPEDITA`, `FALLITA`. Il processo conferma la
  bozza e non spedisce: spedisce `send_pending_emails`. «Spedita» e «fallita per la posta» si leggono dal registro delle
  mail; il carrello tiene la bozza, i tentativi e l'ultimo errore del processo. «Fai ripartire» vale per le due cause. La
  mail nasce d'azienda e non personale dell'utente tecnico.
- **I bersagli** (G-1): le tabelle che il processo scrive vanno in `dbops.processi_bersagli`, col percorso all'azienda.
- **L'identità** (G-2, Q-15): un changeSet `dati_macchina` nuovo crea gli utenti tecnici per le aziende che ci sono. Per
  un'azienda nata dopo resta il gesto a mano del super admin, guidato da `dbops.vw_emittenti_non_serviti`.
- **La tolleranza** (G-3): la riga del processo nasce senza `tolleranza_minuti`, e la prende nel giro di ritorno, dopo
  che il BE ha aggiunto la sveglia.
- **L'avviso della risposta al prezzo** (G-4): passa da `fn_email_bozza_crea`, con un template suo.

✅ **Q-8 (Tid, 2026-12-29).** Se la conferma non parte (cliente senza un contatto di posta, stampa che fallisce) l'ordine
nasce lo stesso. Il processo si ferma dopo un numero di tentativi, che è un parametro, e l'ordine resta con la conferma
«fallita» nella lista degli ordini dell'operatore, che la fa ripartire con un verbo.

✅ **Q-9 (Tid, 2026-12-29).** Lo stesso processo avvisa il cliente per mail quando una sua richiesta di prezzo ha una
risposta o un rifiuto: legge le righe risposte o rifiutate il cui avviso non è partito, e vale la stessa uscita di Q-8.

⚠️ **Tre correzioni del 2026-12-29** (§11, punto 7):

- **L'uscita.** Il punto 4 da solo non basta: una stampa che fallisce sempre, o un cliente senza contatto, verrebbero
  riprovati a ogni giro senza fine. Il carrello porta lo stato della conferma (da fare, partita, fallita), il numero dei
  tentativi e l'ultimo errore. Dopo quanti tentativi si ferma, e chi lo vede, lo dice Q-8 qui sopra.
- **Una mail sola.** Fra l'invio (punto 3) e il segno (punto 4) un errore farebbe ripartire la mail al giro dopo. Il
  processo scrive sul carrello la bozza che ha creato **prima** di confermarla, e al giro dopo riparte da quella.
- **L'identità.** Un utente tecnico serve un processo solo (`uq_processi_identita_auth_user`). Il processo nuovo vuole
  quindi un utente tecnico suo per ogni azienda, in `dbops.processi_identita`: è un seed di macchina
  (`context: dati_macchina`), e va detto anche come nasce per un'azienda nuova.

### 3.6 Garanzie allentate

`script.trgfn_guard_emittente_scope` garantiva che chi scrive una riga di un'azienda fosse un operatore con quell'azienda
nel perimetro. Col ramo del §3.2 un ordine può averlo scritto un cliente.

- **Lato DB**, da censire nel giro: chi legge `user_insert` o l'utente di sessione sugli ordini e ne ricava un operatore.
- **Lato BE/FE**, richiesta: censire i lettori dell'autore di un ordine che contano su un operatore (liste, filtri,
  «creato da», avvisi). Un ordine del negozio ha `canale_origine = 'SHOP'` (D-N11).

Aggiunte il 2026-12-29 dopo la lettura delle guide (§12.2, G-12 e G-16):

- `script.trgfn_guard_emittente_scope` è montato anche sulle tabelle di `pagamenti`, e il ramo `CLIENTE` sta nel corpo
  comune. I verbi di `pagamenti` chiedono un permesso loro: il pgTAP prova che il cliente resta fermo anche lì.
- Due effetti di un gesto del cliente, che prima venivano solo da un operatore: la prima conferma blocca il cambio
  d'azienda del conto, e rende non cancellabile l'indirizzo scelto. Non sono garanzie ritirate: vanno nella guida nuova.
- I tre verbi della bozza di mail garantivano che chi prepara e conferma una mail d'azienda avesse `invia_email`. Col
  ramo di Q-13 può essere un processo. **Lato DB**, da censire: chi legge l'autore di una bozza o di una riga del registro
  e ne ricava un operatore. **Lato BE/FE**, richiesta: censire i lettori dell'autore di una mail che contano su un
  operatore (elenco delle mail, «spedita da», il segnaposto `{{operatore}}` dei template).

Aggiunte il 2026-12-29 (§11, punto 13). Altre due proprietà che i lettori davano per scontate:

| Oggetto | La proprietà | Che cosa cambia | Censimento |
| --- | --- | --- | --- |
| `vendite.ordini`, stato `CONFERMATO` | un ordine confermato ha la sua stampa, perché «Emetti» la produce | quello del negozio resta senza PDF finché il processo del §3.5 non gira, e per sempre se la conferma fallisce | DB: chi legge `documenti.documenti_generati` per un ordine confermato. BE/FE: ristampa, invio della mail dal documento, l'icona del PDF in lista |
| `vendite.ordini`, passaggio `DRAFT → CONFERMATO` | lo scrive `vendite.fn_cambia_stato_ordine`, dopo `script.fn_guard_passaggio`: chi ha confermato aveva `emetti_ordine` | lo scrive anche il verbo del carrello, per un cliente | DB: chi legge la storia degli stati e ne ricava un operatore. BE/FE: come per l'autore |

### 3.7 Il piano da spuntare

- [x] Passo 0: il prototipo carrello → ordine confermato, da una veste `CLIENTE` (2026-12-29, §3.2-bis)
- [x] Le forme di ritorno, i codici d'errore e i nomi degli stati del §4, scritti in questo brief prima del codice (2026-12-29, §4.5)
- [x] Le guide di `scripts/guide_coinvolte.py` non ancora lette, ciascuna col suo esito al §8 (2026-12-29, §12)
- [x] Le risposte di Tid a Q-10 … Q-18 e alle tre precisazioni (2026-12-29, §12.3)
- [x] Le tabelle, le RLS, le esclusioni da `fn_articolo_usato` (2026-12-29, §13.1: scritte e provate sullo scratch, non applicate)
- [x] La porta del prezzo e dell'IVA, e le letture del §4.1 (2026-12-29, §13.2: scritte e provate sullo scratch, non applicate)
- [x] I verbi del carrello e la conferma (§4.2) (2026-12-29, §13.2: scritti; la conferma provata sullo scratch da carrello a ordine, non applicata)
- [x] I verbi dell'operatore (§4.3) (2026-12-29, §13.3 e §13.4: vetrina, richieste di prezzo, conferma della vendita, immagini e testi, ripartenza delle mail, azioni di riga, le tre liste configurabili; provati sullo scratch, non applicati)
- [x] Il freno sulla bolla, coi due motivi: soggetto da verificare, e vendita da confermare al cliente sospeso (Q-10-bis) (2026-12-29, §13.3: scritto e provato sullo scratch, non applicato)
- [x] Il processo della conferma: catalogo, bersagli (G-1), identità col suo seed di macchina (G-2), lettura, verbi (partita, fallita, fai ripartire), l'avviso della
  risposta al prezzo (Q-8, Q-9) (2026-12-29, §13.4: lato DB; il command è la richiesta 1 al BE)
- [x] I codici d'errore nel catalogo (2026-12-29, §13.4: 39 codici coi messaggi, id 1790 … 1828)
- [x] I pgTAP del §3.8 (2026-12-29, §13.4: nove file, 236 asserzioni; provati sullo scratch da proprietario, coi rossi attesi della RLS; verdi come applicazione su dbdev il 2026-12-30, dopo la correzione del §13.5)
- [x] Le guide e le pagine `manual/` (§8) (2026-12-29, §13.4)
- [x] `/verifica-db`, l'apply, i pgTAP e i presidi verdi come applicazione, la doc rigenerata, il commit (2026-12-30, §13.5)

### 3.8 I test che non si saltano

Ogni caso si **costruisce**, non si cerca fra i dati.

1. Due clienti con prezzi diversi sullo stesso articolo: ognuno legge il suo.
2. Un cliente col titolo IVA: aliquota del titolo, uguale a quella che legge l'operatore.
3. Un cliente chiede catalogo, carrello e conferma per il cliente di **un altro soggetto**: rifiutato in tutti e tre.
4. Due clienti dello stesso soggetto con la stessa utility (due contatori): due carrelli, due conti, due prezzi.
5. Vendibile: generale sì e azienda no; generale no e azienda sì; le categorie sono quelle della riga che vince.
6. La conferma: nasce **un** ordine `CONFERMATO`, canale `SHOP`, con prezzo, origine del prezzo, IVA e indirizzo giusti.
   La seconda conferma dello stesso carrello rende lo stesso ordine e non ne crea un altro.
7. La conferma si ferma con: carrello vuoto, riga senza prezzo, risposta scaduta, articolo non più vendibile, IVA assente,
   indirizzo di un altro, totale cambiato.
8. Il cliente non inserisce un ordine a mano e non cambia stato a una bozza dell'operatore.
9. Un kit: prezzo e componenti uguali a quelli di un ordine scritto da un operatore.
10. Cliente da verificare: l'ordine passa, la bolla si ferma. Si ferma anche la bolla **senza ordine** sullo stesso conto.
    Lo stesso per il cliente sospeso (Q-10-bis): la bolla si ferma, con l'ordine o senza, e passa dopo la conferma della
    vendita; chi viene sospeso dopo l'ordine si ferma lo stesso.
11. L'operatore dell'azienda A non legge carrelli e richieste di prezzo dell'azienda B, e non risponde a una sua riga.
12. La riga generale di «vendibile» e la categoria generale: le scrive il solo `SUPER_ADMIN` (Q-1). La riga generale non
    prende la categoria di un'azienda.
13. Il carrello comune (Q-4): fra la lettura e la conferma un'altra persona cambia un articolo con uno di pari prezzo,
    oppure l'indirizzo. La conferma si ferma, anche se il totale coincide.
14. La conferma si ferma anche per: cliente cessato (Q-2), utility che non ha più il negozio.
15. Una riga col prezzo chiesto, dato o scaduto rifiuta un'altra quantità e un'altra unità, e si lascia togliere
    (D-S1). Una riga rifiutata ferma la conferma finché non si toglie (Q-9).
16. Il processo della conferma: legge i soli ordini da fare, non riparte una mail già confermata, si ferma dopo i
    tentativi del parametro e segna «fallita»; l'operatore la fa ripartire (Q-8). L'avviso della risposta e del rifiuto
    parte una volta sola (Q-9).
17. Il cliente non legge e non scrive direttamente nessuna tabella di `shop`.
18. «I miei ordini»: l'ordine scritto da un operatore c'è, la bozza no, quello di un cliente cessato c'è (D-S2, Q-2).

19. Chi compra (Q-10, Q-11): il cliente in fornitura sì, anche sospeso e anche chiuso con la chiusura futura; il
    pre-contrattuale, l'annullato e quello di un'azienda ritirata non sono fra quelli da scegliere, e ogni verbo li rifiuta.
20. Che cosa si vede (Q-12-bis, Q-16): l'articolo in un listino dell'utility ma non in quello del cliente esce con
    «chiedi il prezzo»; quello in nessun listino dell'utility non esce; «vendibile» rifiuta un servizio e un onere.
21. L'omaggio (Q-17-bis): prezzo zero col segno, ordinabile e `omaggio` vero; prezzo zero senza segno, non ordinabile e
    non richiedibile; la risposta a una richiesta rifiuta lo zero.
22. La richiesta superata (Q-18): una riga in attesa, risposta o rifiutata torna `PRONTA` quando il listino dà un prezzo,
    e si sblocca.
23. La mail (Q-13, Q-14): il processo prepara e conferma la bozza senza `invia_email`; un altro processo e un operatore
    senza l'azione restano fermi. La conferma fallita per la posta si legge `FALLITA`, e riparte.
24. L'indirizzo (G-6, G-7): chi ha i soli indirizzi del soggetto ne sceglie uno; l'indirizzo cancellato dopo la scelta
    ferma la conferma.
25. Il cliente non scrive nessuna tabella di `pagamenti` (G-12).

I casi 19 … 25 e la seconda parte del 10 sono aggiunti il 2026-12-29, dopo le decisioni del §12.3.
I casi 11 … 17 e la seconda frase del 10 sono aggiunti il 2026-12-29 (§11). Il caso 18, e D-S1 nel
caso 15, li aveva scritti il team BE/FE lo stesso giorno: il merge li aveva persi, e sono tornati col riscontro del §4.4.

## 4. Il contratto fra DB e BE/FE

Le firme sono la proposta su cui i due team lavorano in parallelo. `p_cliente_id` è il cliente scelto all'ingresso (D-N9):
ogni funzione lo controlla contro la veste e, se è fuori, risponde come se non esistesse. Il conto e l'utility li ricava lei.

⚠️ **Superato il 2026-12-29 dal §4.5**, che porta forme, codici e stati. **Che cosa mancava perché fosse un contratto** (§11 punto 10). Qui ci sono i nomi e che cosa rende ogni
funzione. Mancano le forme di ritorno campo per campo, i codici d'errore di ogni verbo e i nomi definitivi degli stati. Il
BE fa la sola traduzione degli errori, quindi i codici sono contratto quanto le firme. Si scrivono qui come primo atto del
giro DB 1, dopo il passo 0 (§3.7): fino ad allora il BE/FE disegna gli schermi e non scrive rotte.

### 4.1 Le letture del cliente

⚠️ Forme, campi e stati definitivi sono al §4.5: qui resta il ragionamento.

| Funzione | Rende |
| --- | --- |
| `shop.fn_clienti_negozio()` | i clienti fra cui scegliere: id, utility, indirizzo della fornitura |
| `shop.fn_categorie(p_cliente_id)` | le categorie con almeno un articolo in vista, in ordine |
| `shop.fn_catalogo(p_cliente_id, p_ricerca, p_categoria_id, p_limite, p_salta)` | una pagina di articoli con immagine principale e prezzo, e il totale delle righe |
| `shop.fn_articolo(p_cliente_id, p_articolo_id)` | la scheda: immagini, testi, unità di vendita con fattore, passo, decimali e solo interi, prezzo per unità |
| `shop.fn_carrello(p_cliente_id)` | righe con prezzo e stato, riepilogo IVA, totali, `confermabile` e i motivi, la versione del carrello (§4.2) |
| `shop.fn_indirizzi_consegna(p_cliente_id)` | gli indirizzi fra cui scegliere (D-N16) |
| `shop.fn_ordini(p_limite, p_salta)` | «I miei ordini»: una pagina degli ordini di tutti i clienti della veste, col cliente accanto, e il totale delle righe |
| `shop.fn_ordine(p_ordine_id)` | il dettaglio di un ordine, in sola lettura: righe, riepilogo IVA, totali, indirizzo |

Le due letture degli ordini sono aggiunte il 2026-12-29 (§11, punto 6): lo schermo era nel §5.2 e nel brief
dell'interfaccia, ma nessuna funzione lo serviva. Non prendono `p_cliente_id`: mostrano gli ordini di tutti i clienti
della veste, compresi quelli di un cliente cessato, che si legge e non compra (Q-2). `fn_clienti_negozio` rende invece i
soli clienti con cui si può comprare. Ci sono anche gli ordini scritti da un operatore, mai le bozze (D-S2).

Il **prezzo** ha la stessa forma dappertutto: `imponibile`, `aliquota`, `prezzo_con_iva`, `ordinabile`, `motivo_key`. Senza
prezzo i primi tre sono vuoti, e il motivo dice perché.

Una riga del carrello ha uno **stato**: `PRONTA`, `SENZA_PREZZO`, `IN_ATTESA`, `RISPOSTA`, `RIFIUTATA` (Q-9), `SCADUTA`,
`NON_VENDIBILE`. Nomi da confermare nel giro. Dalla richiesta in poi (`IN_ATTESA`, `RISPOSTA`, `SCADUTA`, `RIFIUTATA`)
quantità e unità della riga sono ferme (D-S1): la riga si toglie, e una scaduta si può richiedere. Una riga `RIFIUTATA`
porta il motivo.

⚠️ Il catalogo prende prima la pagina e poi risolve i prezzi delle sole righe della pagina. Per questo **non si ordina per
prezzo**.

### 4.2 I verbi del cliente

⚠️ Firme e codici d'errore definitivi sono al §4.5. La firma di `fn_carrello_consegna` è cambiata (G-6).

| Funzione | Che cosa fa |
| --- | --- |
| `shop.fn_carrello_metti(p_cliente_id, p_articolo_id, p_uom_id, p_quantita)` | aggiunge o cambia la riga; crea il carrello se non c'è. Quantità zero: la toglie. Dopo la richiesta del prezzo quantità e unità non cambiano più: la riga si può solo togliere (D-S1) |
| `shop.fn_carrello_consegna(p_cliente_id, p_indirizzo_id)` | sceglie l'indirizzo |
| `shop.fn_carrello_chiedi_prezzo(p_cliente_id, p_riga_id)` | la riga passa in attesa, e la sua quantità si ferma (D-S1). Vale anche per una riga scaduta: «Chiedi di nuovo il prezzo» |
| `shop.fn_carrello_conferma(p_cliente_id, p_carrello_id, p_versione_vista, p_totale_visto)` | fa nascere l'ordine confermato e ne rende id e numero |

`p_totale_visto` è il totale che il cliente aveva a video. Se nel frattempo un prezzo è cambiato, la conferma si ferma e il
carrello si rilegge: nessuno ordina a un prezzo che non ha visto (D-N3).

`p_versione_vista` è la versione del carrello che `fn_carrello` ha reso. ⚠️ Aggiunta il 2026-12-29 (§11, punto 1): il
totale protegge il prezzo e non il contenuto. Il carrello è comune a chi entra per lo stesso cliente (Q-4): se un'altra
persona cambia un articolo con uno di pari prezzo, o l'indirizzo di consegna, il totale coincide e chi conferma ordina
ciò che non ha visto. La versione sale a ogni scrittura del carrello e delle sue righe (articolo, unità, quantità,
indirizzo, richiesta, risposta e rifiuto del prezzo). Servono tutte e due: un prezzo di listino che cambia non tocca il carrello,
e lo vede solo il totale.

La conferma prende il carrello `FOR UPDATE`: due conferme insieme, o un doppio tocco, fanno nascere un ordine solo.

### 4.3 I verbi dell'operatore

⚠️ Firme e codici d'errore definitivi sono al §4.5, con due verbi in più: la conferma della vendita al cliente sospeso, sull'ordine e sulla bolla (Q-10-bis).

| Funzione | Permesso |
| --- | --- |
| scrivere «vendibile» con le sue categorie, in un gesto solo | livello di scrittura sul negozio; riga generale: Q-1 |
| scrivere le categorie | come sopra |
| scrivere, riordinare e togliere immagini e testi di un articolo | livello di scrittura sull'articolo |
| `shop.fn_richiesta_prezzo_rispondi(p_riga_id, p_prezzo, p_valido_fino)` | azione `prezzo_override_manuale` (D-N13). Il prezzo vale per la quantità e l'unità della riga, che sono ferme (D-S1) |
| `shop.fn_richiesta_prezzo_rifiuta(p_riga_id, p_motivo)` | come sopra (Q-9). Il motivo è obbligatorio, e il cliente lo legge |
| far ripartire la conferma per mail di un ordine rimasta «fallita» | livello di scrittura sul negozio (Q-8) |

Le liste dell'operatore (vendibili, categorie, richieste di prezzo) sono liste configurabili, con la loro vista e le azioni
di riga dal DB.

### 4.4 Il riscontro con gli schermi approvati — 2026-12-29

Chiesto da Tid prima del giro DB 1. Letti gli schermi della seconda proposta
([allegati/negozio-bozza-interfaccia](allegati/negozio-bozza-interfaccia/README.md)), il brief dell'interfaccia e le due
versioni di questo brief che il merge del 2026-12-29 ha unito: quella della sessione DB (l'analisi critica, Q-7 … Q-9) e
quella del team BE/FE (gli schermi, D-S1 e D-S2), scritte nello stesso pomeriggio senza vedersi.

**Che cosa il merge aveva perso**, rimesso: la testata coi due «Riparte», il via alla riga 1, i due test di D-S1 e D-S2
(§3.8, casi 18 e 19), la quantità che si ferma in `fn_carrello_chiedi_prezzo`, la premessa del §9.

**✅ D-S1 contro Q-7: vale D-S1 (Tid, 2026-12-29).** Le due, approvate lo stesso giorno, non stavano insieme sulla riga
che ha la risposta: Q-7 lasciava scendere a un pezzo il prezzo dato per mille, che è il caso che D-S1 vieta. Con D-S1
la riga è ferma dalla richiesta in poi, in quantità e in unità, quindi di Q-7 non resta niente da costruire: ritirati
`p_quantita_fino`, la sua colonna, il campo nel drawer della risposta e il ritorno da `RISPOSTA` a `SENZA_PREZZO`
(§3.3, §3.8 caso 15, §4.1, §4.2, §4.3). ⛔ Da non riproporre: un prezzo «valido fino a una quantità».

**Che cosa gli schermi chiedono e il §4 non dice ancora.** Entra nelle forme di ritorno, che sono il primo atto del giro
(§3.7), insieme a R-1 e R-2 (§9):

| Schermo | Che cosa mostra | Che cosa ne segue |
| --- | --- | --- |
| Carrello, stati della riga | sei stati: manca `RIFIUTATA` col suo motivo (Q-9) | richiesta al team BE/FE: disegnarla (riga 2-quater). Il brief dell'interfaccia §2.3 ne elenca tre |
| Carrello non confermabile | «Comprende solo gli articoli con un prezzo valido»; in testa quante righe fermano la conferma | il riepilogo e i totali di `fn_carrello` contano le sole righe `PRONTA` e `RISPOSTA`; i motivi portano il numero delle righe |
| Carrello, riga in attesa e scaduta | «Prezzo chiesto il…», «scaduto il…», «valido fino al…» | è R-2 |
| Conferma fermata | «Prima era € 8,90 al pezzo» | il carrello non fotografa il prezzo (§3.3): il prezzo di prima lo tiene il frontend, dall'ultima lettura che ha mostrato. Il DB rende il solo motivo e il carrello riletto |
| Ordine confermato | numero, quanti articoli, consegna, documento, totale con IVA | `fn_carrello_conferma` rende la testata dell'ordine nella forma di `fn_ordine`, non i soli id e numero: una lettura per schermo (§2, punto 6) |
| I miei ordini, dettaglio | per ordine: numero, stato col suo testo, data, fornitura (utility e indirizzo), totale con IVA; per riga: unità e prezzo unitario | è R-1, con la fornitura al posto del solo cliente |
| Per quale fornitura | utility, via e città | `fn_clienti_negozio` rende l'indirizzo già composto |
| Nessuna fornitura col negozio | «Gli ordini già fatti restano» | `fn_ordini` non dipende dal negozio dell'utility: coerente col §4.1 |

La voce «Fatture» della barra e i suoi quattro schermi non entrano nel giro DB 1: le tre domande al team DB (R-F1 … R-F3)
sono in [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1.

### 4.5 Il contratto campo per campo — 2026-12-29

Primo atto del giro DB 1 (§3.7), scritto dopo le risposte di Tid del §12.3. **Dove dice una cosa diversa dai §4.1 … §4.3,
vale questo.** Il BE/FE può scrivere le rotte su queste forme; chi trova un campo che manca lo scrive al §9.

**Regole comuni.**

- Le funzioni del cliente sono `SECURITY DEFINER` e leggono la veste dalla sessione (`script.fn_identita_di_sessione`): la
  veste è `CLIENTE`, accesa, e il conto di `p_cliente_id` è nel suo perimetro (`script.fn_get_identita_ba_perimetro`).
  Altrimenti `E_CLIENTE_NON_TROVATO`, per un cliente che non esiste come per quello di un altro.
- **Il negozio è aperto per un cliente** quando: il cliente è in fornitura alla data operativa (Q-10); l'utility della
  sua azienda ha `aperta_negozio`; l'azienda non è ritirata né spenta (Q-11). La regola sta in una funzione sola. Le
  letture di catalogo e carrello e tutti i verbi del cliente la chiedono: negozio chiuso, `E_SHOP_NEGOZIO_CHIUSO`.
  `fn_ordini` e `fn_ordine` no (Q-2).
- **Un articolo si vede** quando: la riga «vendibile» che vince dice sì; un listino attivo dell'azienda per l'utility del
  cliente lo porta (Q-12-bis); è merce, ed è ammesso su una riga d'ordine secondo `script.fn_check_articolo_riga`
  (Q-16), che copre ritirato, solo componente e kit senza distinta. Una funzione sola, per catalogo, carrello e conferma.
- Una lista rende una tabella, con `totale_righe` ripetuto su ogni riga. Uno schermo composto rende un `jsonb`.
- Gli importi sono `numeric`, già arrotondati come li arrotonda l'ordine. Le date sono `date`; gli istanti `timestamptz`.
- Le chiavi `motivo_key` e `stato` sono codici: il testo lo mette il frontend, sotto `portale.negozio`.

**Il prezzo**, uguale in catalogo, scheda e carrello:

| Campo | Tipo | Che cosa porta |
| --- | --- | --- |
| `imponibile` | numeric | il prezzo per una unità, senza IVA. Vuoto se non c'è un prezzo |
| `aliquota` | numeric | la percentuale. Vuota se non c'è un prezzo o manca l'IVA |
| `prezzo_con_iva` | numeric | per una unità. Vuoto come sopra |
| `ordinabile` | boolean | si può confermare a questo prezzo |
| `omaggio` | boolean | prezzo zero su un articolo che l'azienda ha segnato come omaggio (Q-17-bis) |
| `richiedibile` | boolean | si può chiedere il prezzo (D-N3) |
| `motivo_key` | text | vuoto se ordinabile; altrimenti `senza_prezzo` (richiedibile), `zero_non_omaggio`, `iva_assente` (non richiedibili) |

Il prezzo di un articolo semplice viene dal risolutore; quello di un kit dalla somma dei componenti (P0-1). Il kit è
quello inizializzato per l'operatore: il cliente non sceglie i componenti (P0-2).

**Le letture del cliente.**

| Funzione | Rende |
| --- | --- |
| `shop.fn_clienti_negozio()` | tabella: `cliente_id`, `utility_id`, `utility_descrizione`, `fornitura_indirizzo` (testo già composto; **vuoto** se la fornitura non ha un indirizzo), `prezzi_iva_inclusa` (D-FE-4: vero per il privato, che è il soggetto la cui natura dice `anagrafiche.fn_natura_e_privato`, la sede che c'è già; Tid, 2026-12-29), `righe_carrello`. I soli clienti per cui il negozio è aperto. Zero righe: lo schermo «nessuna fornitura col negozio» |
| `shop.fn_categorie(p_cliente_id)` | tabella: `categoria_id`, `codice`, `descrizione`, `ordine`. Le sole categorie con un articolo che si vede |
| `shop.fn_catalogo(p_cliente_id, p_ricerca, p_categoria_id, p_limite, p_salta)` | tabella: `articolo_id`, `codice`, `descrizione`, `immagine_id` (la principale, o vuoto), `uom_id`, `uom_codice` (l'unità di vendita predefinita), i sette campi del prezzo, `nel_carrello` (quantità, o vuoto), `totale_righe`. Ordine: descrizione, poi codice. Mai per prezzo (§4.1) |
| `shop.fn_articolo(p_cliente_id, p_articolo_id)` | jsonb: `articolo_id`, `codice`, `descrizione`, `testi` (le descrizioni aggiuntive, in ordine), `immagini` (`immagine_id`, `ordine`, `principale`), `categorie`, `unita` (per ogni unità di vendita: `uom_id`, `uom_codice`, `fattore`, `passo`, `decimali`, `solo_interi`, `predefinita`, e il prezzo), `e_kit`, `componenti` (per un kit: codice, descrizione, quantità, unità). Articolo che non si vede: `E_SHOP_ARTICOLO_NON_TROVATO` |
| `shop.fn_carrello(p_cliente_id)` | jsonb, sotto. Senza carrello rende la stessa forma, vuota: non è un errore |
| `shop.fn_indirizzi_consegna(p_cliente_id)` | tabella: `origine` (`RUOLO` o `SOGGETTO`), `indirizzo_id`, `tipo_codice`, `tipo_descrizione`, `indirizzo` (testo composto), `scelto`. Gli indirizzi del ruolo cliente e, per chi ha i soli indirizzi del soggetto, quelli (G-6) |
| `shop.fn_ordini(p_limite, p_salta)` | tabella: `ordine_id`, `numero`, `data`, `stato`, `stato_descrizione`, `cliente_id`, `utility_descrizione`, `fornitura_indirizzo`, `totale_con_iva`, `totale_righe`. Tutti i clienti della veste; mai le bozze; gli annullati sì. Dal più recente: anno, serie, progressivo |
| `shop.fn_ordine(p_ordine_id)` | jsonb: la testata come una riga di `fn_ordini`, più `consegna` (testo), `documento` (oggi sempre `FATTURA`), `righe` (`riga_nr`, `articolo_id`, `codice`, `descrizione`, `quantita`, `uom_codice`, `prezzo_unitario`, `aliquota`, `importo`, `omaggio`, `componenti`), `riepilogo_iva` (`aliquota`, `imponibile`, `imposta`), `imponibile_tot`, `iva_tot`, `totale_con_iva`, `note` (le sole note da stampare). Ordine di un altro, o in bozza: `E_ORD_NOT_FOUND` |

**`shop.fn_carrello`:**

| Campo | Che cosa porta |
| --- | --- |
| `carrello_id`, `versione` | vuoti se il carrello non c'è |
| `consegna` | `origine`, `indirizzo_id`, `indirizzo`; vuota se non scelta o se l'indirizzo non c'è più (G-7) |
| `righe` | per riga: `riga_id`, `articolo_id`, `codice`, `descrizione`, `immagine_id`, `quantita`, `uom_id`, `uom_codice`, `stato`, `motivo_key`, il prezzo, `importo` (senza IVA), `modificabile` (quantità e unità), `e_kit`; per la richiesta: `prezzo_chiesto_at`, `risposta_valida_fino`, `rifiuto_motivo` (R-2) |
| `riepilogo_iva`, `imponibile_tot`, `iva_tot`, `totale_con_iva` | sulle sole righe `PRONTA` e `RISPOSTA` (§4.4). `totale_con_iva` è il valore da rimandare in `p_totale_visto` |
| `confermabile` | boolean |
| `motivi` | array ordinato di `codice`, `motivo_key`, `righe` (quante): gli stessi codici con cui la conferma si ferma |

**Lo stato di una riga**, definitivo. Si calcola a ogni lettura, nell'ordine della tabella: vale il primo che si verifica.

| Stato | Quando | Quantità e unità | Ferma la conferma |
| --- | --- | --- | --- |
| `NON_VENDIBILE` | l'articolo non si vede più | la riga si toglie | sì |
| `PRONTA` | il risolutore dà un prezzo ordinabile, anche se la riga ha una richiesta (Q-18) | libere | no |
| `NON_ORDINABILE` | il risolutore dà un prezzo non ordinabile: zero senza omaggio, IVA assente | libere | sì |
| `RIFIUTATA` | l'operatore ha rifiutato (Q-9) | ferme | sì, finché non si toglie |
| `RISPOSTA` | l'operatore ha dato un prezzo, non scaduto | ferme (D-S1) | no |
| `SCADUTA` | la risposta è scaduta: `valido_fino` precede la data operativa | ferme; si richiede o si toglie | sì |
| `IN_ATTESA` | prezzo chiesto, nessuna risposta | ferme | sì |
| `SENZA_PREZZO` | nessun prezzo, nessuna richiesta | libere | sì |

Altri due vocabolari. Il carrello: `APERTO`, `CONFERMATO`. La conferma per mail (Q-14): `DA_FARE`, `IN_INVIO`,
`SPEDITA`, `FALLITA`.

**I verbi del cliente.** Ognuno rende il carrello nella forma di `fn_carrello`, tranne la conferma.

| Funzione | Codici d'errore |
| --- | --- |
| `shop.fn_carrello_metti(p_cliente_id, p_articolo_id, p_uom_id, p_quantita)` | `E_SHOP_ARTICOLO_NON_TROVATO` (non si vede); `E_SHOP_UOM_NON_AMMESSA` (non è un'unità di vendita dell'articolo); `E_QTA_NON_POSITIVA` (negativa: zero toglie la riga), `E_QTA_OPERATIVA_NON_INTERA`, `E_QTA_OPER_STEP_INVALIDO`, che ci sono già; `E_SHOP_RIGA_FERMA` (D-S1: altra quantità o unità su una riga ferma) |
| `shop.fn_carrello_consegna(p_cliente_id, p_origine, p_indirizzo_id)` | `E_SHOP_INDIRIZZO_NON_AMMESSO`: non è fra quelli di `fn_indirizzi_consegna`. ⚠️ La firma cambia rispetto al §4.2 (G-6) |
| `shop.fn_carrello_chiedi_prezzo(p_cliente_id, p_riga_id)` | `E_SHOP_RIGA_NON_TROVATA`; `E_SHOP_PREZZO_NON_RICHIEDIBILE` (la riga non è `SENZA_PREZZO` né `SCADUTA`) |
| `shop.fn_carrello_conferma(p_cliente_id, p_carrello_id, p_versione_vista, p_totale_visto)` | rende l'ordine nella forma di `fn_ordine`. `E_SHOP_CARRELLO_NON_TROVATO`; `E_SHOP_CARRELLO_CAMBIATO` (la versione non è quella vista); poi il primo dei motivi qui sotto; poi `E_SHOP_TOTALE_CAMBIATO`. Carrello già confermato: rende lo stesso ordine, senza errore |

**I motivi che fermano la conferma**, in quest'ordine. Stanno in una check sola, `shop.fn_check_carrello_confermabile`: la
legge `fn_carrello` per `confermabile` e `motivi`, e la conferma solleva il primo.

1. `E_SHOP_CARRELLO_VUOTO`
2. `E_SHOP_RIGA_NON_VENDIBILE`
3. `E_SHOP_RIGA_RIFIUTATA`
4. `E_SHOP_RIGA_IN_ATTESA`
5. `E_SHOP_RIGA_SCADUTA`
6. `E_SHOP_RIGA_SENZA_PREZZO`
7. `E_SHOP_RIGA_NON_ORDINABILE`
8. `E_SHOP_CONSEGNA_MANCANTE`: nessun indirizzo scelto, o quello scelto non c'è più (G-7)

Il negozio chiuso (`E_SHOP_NEGOZIO_CHIUSO`) viene prima di tutti, dalla regola comune. I guard dell'ordine restano sotto:
i loro codici (`E_ORDINE_*`, `E_INDIRIZZO_DOC_NON_DEL_CLIENTE`) non sono attesi, e se escono sono un difetto del verbo.
Un'azienda senza registro per gli ordini è un difetto di configurazione, e resta un errore tecnico (G-11).

**Che cosa scrive la conferma sull'ordine.** Conto, cliente, utility e azienda dal cliente; `canale_origine = 'SHOP'`;
il carrello come sorgente della testata, non delle righe (G-9); le righe col prezzo del risolutore e la sua origine, o
con la risposta dell'operatore e origine `MANUALE`; la consegna scelta e la fatturazione risolta (G-5). **Non scrive**
termine e modalità di pagamento: il cliente non ha detto niente, e la fattura li prende dal cliente
([termini-di-pagamento](../../guide/termini-di-pagamento.md) §3, livello 3). Non scrive `fatturazione_trigger` (lo mette
il conto) né `fatturazione_immediata` (G-14).

**I verbi dell'operatore.**

| Funzione | Permesso | Codici d'errore |
| --- | --- | --- |
| `shop.fn_vendibile_scrivi(p_articolo_id, p_emittente_soggetto_ruolo_id, p_vendibile, p_omaggio, p_categoria_ids)` | livello di scrittura sul negozio; azienda vuota: `SUPER_ADMIN` (Q-1) | `E_SHOP_ARTICOLO_NON_MERCE` (Q-16); `E_SHOP_CATEGORIA_ALTRA_AZIENDA` |
| `shop.fn_categoria_scrivi(p_categoria_id, p_emittente_soggetto_ruolo_id, p_codice, p_descrizione, p_ordine, p_attivo)` | come sopra | `E_SHOP_CATEGORIA_NON_TROVATA` |
| `shop.fn_richiesta_prezzo_rispondi(p_riga_id, p_prezzo, p_valido_fino)` | azione `prezzo_override_manuale` | `E_SHOP_RIGA_NON_TROVATA` (anche fuori dalle sue aziende); `E_SHOP_RICHIESTA_NON_APERTA` (la riga non è `IN_ATTESA`); `E_SHOP_PREZZO_RISPOSTA_NON_VALIDO` (non maggiore di zero, Q-17); `E_SHOP_SCADENZA_NON_VALIDA` (vuota o passata, Q-5) |
| `shop.fn_richiesta_prezzo_rifiuta(p_riga_id, p_motivo)` | come sopra | i primi due, e `E_SHOP_MOTIVO_OBBLIGATORIO` |
| `shop.fn_conferma_mail_riparti(p_ordine_id)` | livello di scrittura sul negozio | `E_ORD_NOT_FOUND`; `E_SHOP_CONFERMA_NON_FALLITA` |
| `vendite.fn_ordine_conferma_vendita(p_ordine_id)` | azione `emetti_ordine` | `E_ORD_NOT_FOUND`; `E_ORDINE_VENDITA_GIA_CONFERMATA`. Scrive sull'ordine chi e quando (Q-10-bis) |

Immagini e testi dell'articolo hanno i loro verbi, col livello di scrittura sull'articolo: le firme si scrivono con le
tabelle, perché seguono i building block dell'immagine del soggetto.

**I due motivi nuovi della bolla**, in `script.fn_check_ddt_emittibile`: `E_DDT_SOGGETTO_DA_VERIFICARE` (D-N6, §3.4) e
`E_DDT_VENDITA_DA_CONFERMARE` (Q-10-bis: il cliente del conto della bolla è sospeso, e la vendita non è confermata).
✅ **Vale per ogni bolla, anche quella scritta da un operatore e anche senza ordine** (Tid, 2026-12-29), come il freno del
soggetto da verificare. La bolla nata da un ordine legge il segno dell'ordine; quella senza ordine porta il segno suo,
con un verbo gemello, `vendite.fn_ddt_conferma_vendita(p_ddt_id)`, stessa azione e stessi codici. Spengono il pulsante «Emetti» col loro testo, come gli altri motivi.

**Le azioni di riga dell'operatore** (rispondi, rifiuta, fai ripartire, conferma la vendita) seguono il modello delle
iscrizioni: una check per azione, letta dal verbo e dalla vista delle azioni, così il pulsante spento e l'errore dicono
la stessa frase.

## 5. Giro BE/FE 1

### 5.1 Subito, senza aspettare il DB

È la fase 1 del [brief dell'interfaccia](brief-fe-negozio-interfaccia.md) §4: layout, navigazione, token, rotte `/portale`,
la scelta del soggetto nella grafica nuova.

- [x] La base dell'area clienti (2026-12-29): che cosa c'è e che cosa manca è nel brief dell'interfaccia, §4 fase 1
- [x] Il disegno degli schermi che la bozza non ha, sulle risposte del §4 (2026-12-29, approvato da Tid): scelta del cliente,
  stati della riga del carrello, prezzo cambiato alla conferma, ordine confermato, i miei ordini col dettaglio, carrello
  vuoto, ricerca senza risultati, nessuna fornitura col negozio. Sono nella
  [bozza a video](https://claude.ai/artifact/HproJQckYSkSUoGYtiWAKM), copia in
  [allegati/negozio-bozza-interfaccia](allegati/negozio-bozza-interfaccia/README.md)

**Le domande nate dal disegno, decise da Tid il 2026-12-29 come proposte:**

| # | Domanda | Decisione |
| --- | --- | --- |
| D-S1 | Chiesto il prezzo, la quantità della riga si può ancora cambiare? | No: l'operatore risponde per **quella** quantità, e un prezzo dato per mille pezzi non deve valere per uno. Per cambiarla si toglie la riga e si richiede. Disegnato così; il blocco lo fa il DB in `fn_carrello_metti`. Vale anche dopo la risposta, e per l'unità: Q-7 è ritirata (§4.4) |
| D-S2 | «I miei ordini» mostra anche gli ordini scritti da un operatore? | Sì, tutti quelli del cliente, tranne le bozze: una bozza non è ancora un ordine per lui |

### 5.2 Dopo il giro DB 1

- [x] BE: le rotte sotto `PortaleAPIView`, una per funzione del §4, con la sola traduzione degli errori (2026-12-30, §14.1)
- [x] BE: caricamento e servizio delle immagini per l'operatore (2026-12-30, §14.7)
- [x] BE: il cliente scarica le immagini, solo degli articoli che vede (2026-12-31, §18.2)
- [x] (2026-12-30, §14.4) BE: il processo della conferma (§3.5), con la voce in `backend/deploy/sveglie.json` e il testo della mail
- [x] BE: il censimento del §3.6, mail comprese (2026-12-30, §14.10)
- [x] (2026-12-30, §14.4) BE: il processo chiude rossa la corsa per un'azienda senza utente tecnico, come `draina_coda_stampa` (Q-15); i due
  template di mail, conferma d'ordine e risposta al prezzo (G-4); la mail nasce d'azienda (Q-14)
- [x] BE/FE operatore: nella lista degli ordini lo stato della conferma per mail con «fai ripartire», e «conferma la
  vendita» per il cliente sospeso, sull'ordine e sulla bolla senza ordine (Q-10-bis, 2026-12-30, §14.8); il segno
  «omaggio» nella pagina di «vendibile» (Q-17-bis, 2026-12-31, §18.3)
- [x] (2026-12-30) FE cliente: «Omaggio» al posto del prezzo zero; la riga `NON_ORDINABILE` e la riga `RIFIUTATA` (riga 2-quater);
  la fornitura senza indirizzo, con la sola utility
- [x] FE cliente: scelta del cliente, catalogo, scheda, carrello, conferma, i miei ordini, richiesta del prezzo (2026-12-30, §14.2; senza le immagini, R-3)
- [x] FE operatore: risposta alle richieste di prezzo (§14.5), immagini e testi nella scheda dell'articolo (§14.7) (2026-12-30)
- [x] FE operatore: i pulsanti su ordine e bolla (2026-12-30, §14.8)
- [x] FE operatore: il segno del negozio sull'utility dell'azienda (2026-12-30, §14.9)
- [x] FE operatore: vendibile e categorie (2026-12-31, §18.3)
- [x] Prezzi IVA inclusa per il privato (D-FE-4, 2026-12-30; l'importo di riga con l'IVA dal 2026-12-31, §18.2). La scelta del documento no: aspetta D-M6

⛔ Il BE non chiama il risolutore del prezzo né quello dell'IVA dalla sessione del cliente: il §3.1 dice che cosa succede.

## 6. Il secondo giro: import ed esportazione

Il modello è nell'analisi §7 e §9.3 (D-N5, D-N7, D-N8, D-N10, D-N12). Il dettaglio si scrive qui quando c'è **un file vero
del gestionale di origine**: le colonne non si inventano.

**Il «non verificato» di D-N7, letto il 2027-01-02** (guida e catalogo, niente eseguito). La risposta è in due metà, e la
forma che ne esce è una proposta: la decide Tid all'apertura del giro (Q-24).

- **Le colonne della sorgente no.** La guida [sorgente polimorfa](../../guide/sorgente-polimorfa.md) §6 lo dice già come
  scelta: l'import ha una tabella di collegamento sua, «perché un id esterno non è un documento del catalogo».
  `config.sorgenti` elenca documenti; un articolo, un cliente e un listino non lo sono. Montare `sorgente_tipo_id` e il
  guard unico sulla tabella dei codici contraddirebbe la guida.
- **La grammatica sì**, come chiede la nota del 2026-11-08 in `sviluppo-listini-da-flussi` §2.3: il lato interno è «una
  riga che punta a un'entità di tipo variabile». Il catalogo giusto è `config.tipi_entita`, che ha già `ARTICOLO`,
  `SOGGETTO`, `LISTINO_VERSIONE`, e per ogni tipo dichiara la tabella e la chiave (`key_selector`). Proposta: tipo con FK
  a `config.tipi_entita` (non schema e tabella in testo), **una** fra due chiavi tipizzate secondo il `key_selector`, un
  `CHECK` di forma; accanto, l'origine, l'azienda facoltativa (D-N5) e il codice esterno in testo.
- **Da leggere all'apertura, prima di scrivere:** `tipi_entita` non ha una riga per il cliente (il ruolo) né per il
  listino (c'è la sola versione); e quale guard d'esistenza regge una chiave verso un'entità di tipo variabile fuori da
  `config.sorgenti`, perché il guard unico legge quel catalogo. Le due guide non si contraddicono: nessuna è indietro.

- [ ] DB: la tabella dei codici esterni, una sola per tutte le origini, con la grammatica della
  [sorgente polimorfa](../../guide/sorgente-polimorfa.md) se regge per articoli, clienti e listini (la lettura è qui
  sopra: regge sul catalogo `config.tipi_entita`, non su `config.sorgenti`)
- [ ] DB: il caricamento con le sue righe; il confronto con ciò che c'è; il verbo che applica. Il listino del gestionale
  diventa una versione di listino; i prezzi del singolo cliente si elencano come «da contratto» e non si applicano
- [ ] DB: la vista dell'esportazione, coi codici del gestionale e senza gli ordini dei clienti da verificare (D-N10)
- [ ] BE: la lettura del file e la rotta dell'esportazione. Il BE legge le righe e le consegna al DB: non decide niente
- [ ] FE: la pagina dell'operatore, con caricamento, anteprima, conferma
- [ ] pgTAP: lo stesso file caricato due volte non cambia niente la seconda volta

## 7. Le sei decisioni di Tid — 2026-12-27

Approvate come proposte dalla sessione DB.

| # | Domanda | Decisione |
| --- | --- | --- |
| Q-1 | Chi scrive le righe generali, che valgono per tutte le aziende (vendibile e categorie)? | Il solo `SUPER_ADMIN`. Ogni azienda scrive le sue righe, e può avere categorie sue accanto a quelle comuni |
| Q-2 | Un cliente cessato si può scegliere? | No per comprare. I suoi ordini passati restano fra «I miei ordini» |
| Q-3 | Quanto è lunga la descrizione per il cliente? | `articoli_descrizioni_aggiuntive.descrizione` passa da 255 a 2000 caratteri. Oggi nessuna schermata la usa (⚠️ è un fatto del 2026-12-27, non il motivo: il motivo è che la scheda del negozio vuole un testo lungo. L'indice btree sulla colonna si ritira, §3.3) |
| Q-4 | Se due persone entrano per lo stesso cliente, il carrello è comune? | Sì: è del cliente, non della persona |
| Q-5 | Quali limiti ha il prezzo dato in risposta a una richiesta? | Nessun limite percentuale, perché manca un prezzo con cui confrontarlo. Bastano l'azione `prezzo_override_manuale` e la scadenza obbligatoria |
| Q-6 | Chi compra riceve la mail a quale indirizzo? | Il contatto predefinito del cliente, mai un indirizzo scritto nel carrello |

### 7.1 Tre decisioni in più — Tid, 2026-12-29

Nate dall'analisi critica (§11). ✅ **Approvate da Tid il 2026-12-29, come proposte dalla sessione DB** (ultima colonna).
Nello stesso momento Tid approva le correzioni dell'analisi al piano: i due giri di ritorno e i due collaudi, la versione
del carrello nella conferma, il cliente senza policy di lettura su `shop`. Dove sono costruite: Q-7 da nessuna parte, ritirata (§4.4);
Q-8 e Q-9 nel §3.5 e nel §4.3.

| # | Domanda | Le strade | Decisione |
| --- | --- | --- | --- |
| Q-7 | L'operatore ha risposto a una richiesta di prezzo, e il cliente cambia la quantità o l'unità della riga. La risposta vale ancora? | (a) la risposta è un prezzo per unità e resta, qualunque quantità; (b) cade, e la riga torna senza prezzo: il cliente richiede; (c) la risposta porta la quantità per cui vale, e resta fino a quella | **(b) al cambio di unità, (c) per la quantità**: chi risponde per una scatola non ha risposto per un bancale. Costa una colonna in più sulla riga e un campo nel drawer della risposta. ⚠️ **Ritirata lo stesso giorno: vale D-S1** (§4.4) |
| Q-8 | La conferma per mail non parte: il cliente non ha un contatto di posta, o la stampa fallisce. Che cosa succede? | (a) l'ordine nasce, il processo si ferma dopo un numero di tentativi e la riga resta «fallita» nella lista degli ordini dell'operatore, che la fa ripartire; (b) senza un contatto di posta il carrello non si conferma | **(a)**: l'ordine non dipende dalla mail (analisi §10.2). Il numero dei tentativi è un parametro |
| Q-9 | L'operatore può rifiutare una richiesta di prezzo? E come sa il cliente che è arrivata una risposta? | Rifiuto: (a) uno stato `RIFIUTATA` con un motivo, e la riga si toglie dal carrello a mano; (b) nessun rifiuto, la riga resta in attesa. Avviso: (c) una mail al contatto del cliente, dallo stesso processo del §3.5; (d) nessun avviso, il cliente rientra e guarda | **(a) e (c)**: una riga in attesa blocca tutto il carrello (D-N13), e senza rifiuto né avviso il cliente non sa se aspettare |

## 8. Guide e chiusura

| Guida | Esito |
| --- | --- |
| [modello-documento-di-vendita](../../guide/modello-documento-di-vendita.md) | **contraddetta**, cambio di modello già deciso (D-N4): la seconda strada d'emissione dell'ordine. Si aggiorna nel giro DB 1 |
| [_soggetto-da-verificare](../../dbzero/anagrafiche/_soggetto-da-verificare.md) | **contraddetta**, già deciso (D-N6): si ferma anche la merce. Giro DB 1 |
| [gestione-mail](../../guide/gestione-mail.md) | **guida indietro** (⚠️ corretto il 2026-12-29, §11 punto 15: era «coerente»). La conferma del §3.5 passa dalla bozza, creata e confermata dall'utente tecnico: la regola «una mail d'azienda passa sempre da una bozza» è rispettata. Ma la guida descrive la bozza come il passaggio in cui un operatore rivede la mail, e questa non la rivede nessuno: è un terzo modo accanto a «invio diretto» e «bozza editabile», e la guida lo descrive nel giro DB 1 |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **guida indietro**: dice che le API di dominio del portale non ci sono. Si aggiorna nel giro BE/FE 1 |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) §7.2 | **contraddetta** dal ramo del §3.2. Si aggiorna nel giro DB 1 |
| [gestione-listini](../../guide/gestione-listini.md), [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md), [unita-di-misura](../../guide/unita-di-misura.md) | coerenti: si usano le stesse funzioni |

Le guide qui sopra sono quelle lette il 2026-12-27. Le altre, lette il 2026-12-29 (`scripts/guide_coinvolte.py` ne
restituisce trenta, più tre note di dominio); che cosa ne segue per il piano è al §12:

| Guida | Esito |
| --- | --- |
| [gestione-ordini](../../guide/gestione-ordini.md) | **contraddetta**, dallo stesso cambio già deciso (D-N4, Q-8): la conferma non è più una strada sola, il verbo dell'ordine non è più l'unico a scrivere lo stato, il PDF non nasce nella stessa transazione, le sorgenti dell'ordine sono quattro. Indietro anche senza il negozio: il guard della conferma ha cinque regole, la guida ne dice due. Giro DB 1 |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **contraddetta**, già deciso (D-N6): dice che per il soggetto da verificare «si ferma solo il documento fiscale». Giro DB 1, insieme alla nota |
| [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) | **guida indietro**: per l'ordine conosce la sola copia dal documento padre. Manca l'ordine senza padre, e chi controlla la scelta quando chi sceglie è un cliente. Giro DB 1 |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) | **guida indietro**: della riga dell'utility nomina la sola `aperta_iscrizione`. Giro DB 1 |
| [processi-automatici-classe-e-identita](../../guide/processi-automatici-classe-e-identita.md) | **guida indietro**: i conteggi dei processi per canale (già indietro oggi) e la tabella delle code da guardare. Resta coerente sul tesserino solo con la strada (a) di Q-13; con la (b) è contraddetta. Giro DB 1 |
| [gestione-mail](../../guide/gestione-mail.md) | **guida indietro** in più punti di quelli già scritti sopra: chi riconferma una bozza del processo, come passa un utente tecnico (Q-13), di chi è la bozza (Q-14), i due template nuovi, la riga della mail automatica al cliente |
| [gestione-ddt](../../guide/gestione-ddt.md), [termini-di-pagamento](../../guide/termini-di-pagamento.md) | lette dopo, fuori dall'elenco dello script. La prima è **indietro**: non nomina il freno della bolla, e prende i due motivi nuovi. La seconda è coerente |
| [uso-di-obsoleto](../../guide/uso-di-obsoleto.md) | **guida indietro**, lieve: la vetrina è una sede in più della regola dell'articolo ritirato. Giro DB 1 |
| [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md) | **guida indietro**, lieve: nomina `script.trgfn_guard_emittente_scope` sulle sue tabelle, e il ramo nuovo sta nel corpo comune (§12.2, G-12). Giro DB 1 |
| [righe-del-documento](../../guide/righe-del-documento.md), [distinta-dei-kit](../../guide/distinta-dei-kit.md), [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md), [gestione-preventivi](../../guide/gestione-preventivi.md), [gestione-commesse](../../guide/gestione-commesse.md), [fatturazione](../../guide/fatturazione.md) | coerenti: il verbo del carrello ne rispetta le regole, e il kit entra come per l'operatore |
| [configurazione-liste](../../guide/configurazione-liste.md), [generazione-cliente](../../guide/generazione-cliente.md), [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md), [catasto-delle-istanze](../../guide/catasto-delle-istanze.md), [tipo-di-business-utility](../../guide/tipo-di-business-utility.md) | coerenti |
| [automazione-db](../../guide/automazione-db.md), [processi-pgagent-funzionali](../../guide/processi-pgagent-funzionali.md), [analisi-tracciamento-processi-e-job](../../guide/analisi-tracciamento-processi-e-job.md), [statistiche-del-planner](../../guide/statistiche-del-planner.md), [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md) | coerenti: il processo nuovo è una sveglia del backend, non un job pgAgent |
| [gestione-pratiche](../../guide/gestione-pratiche.md) | coerente: la richiesta del prezzo non apre una pratica, per D-N13 |
| [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md), [_iscrizione](../../dbzero/anagrafiche/_iscrizione.md) | coerenti |

Una **guida nuova** sul negozio serve: oggi nessuna lo descrive. La scrive il giro DB 1, il BE/FE la completa.

- [ ] Il collaudo a video della vendita: un cliente solo, più clienti, due contatori, un privato, un cliente da
  verificare, un prezzo chiesto e risposto, due persone sullo stesso carrello
- [ ] Il collaudo a video dell'import e dell'esportazione
- [ ] La suite intera, una volta, alla chiusura
- [ ] L'archiviazione dei tre documenti in `work-done/`

## 9. Le richieste di ritorno al DB

Il BE/FE le aggiunge qui mentre lavora; il DB le chiude insieme, quelle della vendita alla riga 8 e quelle
dell'import alla riga 8-bis. R-1 e R-2 sono nate prima del giro DB 1, ed entrano lì.

| # | Che cosa | Dove è nata | Esito |
| --- | --- | --- | --- |
| R-1 | **Il §4.1 non ha le letture di «I miei ordini»**. Servono l'elenco paginato, dal più recente, su tutti i clienti del soggetto, cessati compresi (Q-2): numero, data, stato, cliente, totale con IVA. E il dettaglio: righe, consegna, riepilogo IVA. `fn_clienti_negozio` non basta a dare i clienti, perché i cessati non li rende. Ci sono anche gli ordini scritti da un operatore, mai le bozze (D-S2) | Disegno, 2026-12-29 | ✅ chiusa (2026-12-29): `shop.fn_ordini` e `shop.fn_ordine`, changeSet `20_code/shop/20261229-26`, nella forma del §4.5 |
| R-2 | `fn_carrello`: ogni riga rende anche quando il prezzo è stato chiesto e quando scade la risposta. Le colonne sono al §3.3, il §4.1 non le nomina | Disegno, 2026-12-29 | ✅ chiusa (2026-12-29): `fn_carrello` rende `prezzo_chiesto_at`, `risposta_valida_fino` e `rifiuto_motivo` su ogni riga (§4.5) |
| R-3 | ⛔ **Il file dell'immagine per il cliente.** `fn_articolo`, `fn_catalogo` e `fn_carrello` rendono `immagine_id`, ma nella sessione del cliente niente dà la chiave del file: `catalogo.articoli_immagini` ha la sola policy dell'operatore (P-9). Serve una funzione, per esempio `shop.fn_immagine(p_cliente_id, p_immagine_id)`, che renda `storage_key`, `mime_type` e `sha256` se l'articolo è in vista per quel cliente, e «non trovata» altrimenti. ⛔ Non `fn_articolo` dentro la rotta: calcolerebbe i prezzi a ogni miniatura | Rotte del cliente, 2026-12-30 | ✅ applicata (2026-12-30, §15): `20261230-03` |
| R-4 | `fn_carrello` (riga) e `fn_catalogo`: il `passo` dell'unità, che oggi rende la sola `fn_articolo`. Senza, il «+» del catalogo e del carrello si muove di uno, e su un'unità a passo diverso il cliente legge `E_QTA_OPER_STEP_INVALIDO` | Schermi del cliente, 2026-12-30 | ✅ applicata (2026-12-30, §15): `20261230-04` |
| R-5 | `fn_carrello` (riga): l'importo **con** l'IVA, accanto a `importo`. Al privato si mostra il solo prezzo unitario, perché l'importo senza IVA accanto a un prezzo con l'IVA non torna, e il frontend non calcola | Schermi del cliente, 2026-12-30 | ✅ applicata (2026-12-30, §15): `20261230-04` |
| R-6 | La `tolleranza_minuti` di `invia_conferme_negozio` in `dbops.processi` (G-3): la sveglia adesso c'è, ogni 2 minuti, con un tetto di 8. Proposta: 10, come `draina_coda_stampa` | Processo delle mail, 2026-12-30 | ✅ applicata (2026-12-30, §15): `dbops/processi.csv`, tolleranza 10 |
| R-7 | **L'area funzionale «Negozio»** (Tid, 2026-12-30, chiude P-23). (1) La riga in `config.aree_funzionali`: codice e `schema_db` `shop`, descrizione «Negozio». (2) `shop.fn_guard_scrittura_negozio` chiede `TUTTO` sull'area `shop` invece che su `vendite`; con lei `dbops.fn_pgtap_crea_mondo_negozio`, che oggi concede `vendite`, i pgTAP, i `COMMENT` e la guida del negozio (§3.1, §10). (3) Il livello di partenza dei profili che ci sono: lo stesso che hanno sulle vendite, così nessuno perde niente; poi Tid restringe. (4) Da censire: ogni altro punto che lega lo schema `shop` all'area `vendite` (`script.fn_area_di_oggetto`). Restano com'erano le azioni: `prezzo_override_manuale` per le richieste di prezzo, `emetti_ordine` per la conferma della vendita. ⚠️ **Cambia per primo il DB**: finché l'area non c'è, le rotte del BE restano sotto `vendite` | Decisione di Tid, 2026-12-30 | ✅ applicata (2026-12-30, §15): `20261230-01`, `-02`, `-07`, e i CSV |
| R-8 | **«Conferma la vendita» si spegne dove non sblocca niente** (Tid, 2026-12-30, su P-36). `vendite.fn_check_ordine_vendita_confermabile`: un motivo per l'ordine **annullato**. `vendite.fn_check_ddt_vendita_confermabile`: un motivo per la bolla che **non è più in bozza** (già emessa, o annullata), perché il freno agisce all'emissione. Gli stati dal vocabolario, non per codice scritto. I verbi e le due viste di azione li prendono da sé, perché leggono le stesse funzioni. Servono: i codici d'errore a catalogo, le chiavi `vendite.ordini.azione_reason.*` e `vendite.ddt.azione_reason.*`, i casi nel pgTAP `shop/test-negozio-freno-bolla-v1`, i `COMMENT` dei due verbi e la guida Gestione ordini §9.2, che oggi dicono «in qualunque stato». Il BE/FE, dopo: policy d'errore e ripiego, i testi delle chiavi; il pulsante si spegne senza altro codice | Pulsanti su ordine e bolla, 2026-12-30 | ✅ applicata (2026-12-30, §15): `20261230-05` |
| R-9 | **Le mail del negozio: un contatto senza email non vince su uno che ce l'ha** (Tid, 2026-12-30). Oggi `shop.fn_invio_lavoro` chiede il predefinito a `script.fn_get_contatto_default` e scarta l'email vuota **dopo** la scelta: se il predefinito dell'istanza non ha email, `destinatario` è vuoto e la mail non parte, anche quando il ruolo o il soggetto hanno un predefinito con l'email. Serve: fra i **predefiniti** dei tre contesti, nell'ordine di sempre (istanza, ruolo, soggetto), il primo **con un'email**. Un contatto non predefinito non si sceglie. Nessun predefinito con l'email: `destinatario` resta vuoto, come oggi (F-8). ⚠️ Un filtro sull'uscita non basta: `script.fn_get_contatti` rende un contatto per tipo, e quello dell'istanza senza email ha già tolto di mezzo quello del soggetto dello stesso tipo. ⛔ `fn_get_contatti` e `fn_get_contatto_default` non cambiano per gli altri lettori: per l'**invito al portale** Tid ha deciso il contrario (2026-11-26: il predefinito più specifico senza email non ripiega), perché lì un operatore vede il campo vuoto e scrive l'indirizzo; qui la mail parte da sola e nessuno lo vede. Dove mettere la regola lo sceglie il DB. Servono: i casi nel pgTAP `shop/test-negozio-invio-mail-v1` (istanza senza email e soggetto con, stesso tipo e tipo diverso; nessuno con l'email; un non predefinito con l'email), il `COMMENT` e la guida Gestione dei contatti, dove dice quale lettura usare per una comunicazione. Il BE/FE non cambia: legge `destinatario` | Prova dell'app, 2026-12-30 | ✅ applicata (2026-12-30, §15): `20261230-06` |
| R-10 | ⛔ **La conferma del carrello va in 500 se il prezzo viene da una riga AGGIUNTA del contratto.** `vendite.fn_resolve_prezzo_listino_v2_esito` rende l'origine `CONTRATTO_AGGIUNTA`, ma `vendite.fn_origine_prezzo_ammessa` non la elenca: la `INSERT` di `shop.fn_carrello_conferma` viola `chk_ordini_righe_provenienza_prezzo`. **Il difetto non è del solo negozio**: lo stesso elenco lo leggono i `CHECK` di righe e componenti di preventivi, ordini, contratti, DDT e offerte (eccezioni), di `vendite.commesse_attivita` e di `vendite.attivita_fatturabili`, e la funzione `vendite.fn_upsert_commessa_attivita` (catalogo di dbdev, 2026-12-30). È esposta ogni riga che copia l'origine dal risolutore; provato è il solo carrello. Serve: `CONTRATTO_AGGIUNTA` nell'elenco unico, col suo `COMMENT`; il pgTAP `vendite/test-provenienza-prezzo-riga-documento-v1`, che fissa l'elenco; un caso di conferma del carrello con un articolo in AGGIUNTA, uno su una riga d'ordine scritta dall'operatore e uno sul push in commessa; l'elenco delle origini nella guida Gestione listini. ⛔ Non si traduce in `CONTRATTO_OVERRIDE` né in `MANUALE`: la riga perderebbe da dove viene il prezzo | Prova di Tid dal carrello, 2026-12-30 | scritta (2026-12-30, §17): `20261230-08`, da applicare |
| R-11 | **La consegna abituale e la fatturazione di ogni fornitura, nel profilo del cliente** (Tid, 2026-12-30). (1) Una lettura per la veste `CLIENTE`: per ogni fornitura del suo perimetro, anche a negozio chiuso, utility, indirizzo di fornitura, **consegna abituale** e **fatturazione**, risolte come sull'ordine (`script.fn_resolve_indirizzo_slot`, `ORDINE_VENDITA`, `CON` e `FATT`), col testo già composto. (2) Un verbo: il cliente **cambia la consegna abituale** scegliendo fra `shop.fn_indirizzi_consegna_candidati`; non scrive indirizzi nuovi (D-N16 resta). La fatturazione è in sola lettura: la cambia un operatore. (3) Il carrello nuovo nasce con la consegna abituale **già scelta**, e il cliente la può cambiare per quell'ordine. La scelta si tiene in **un riferimento sulla fornitura** all'indirizzo scelto, non riscrivendo il tipo `CON` (Q-19, Tid 2026-12-30, §14.12) | Pagina del profilo, 2026-12-30 | scritta (2026-12-30, §17): `20261230-09`, `-10`, `-13`, da applicare |
| R-12 | **La colonna «Canale» nella vista standard della lista ordini** (Tid, 2026-12-30): si vede a colpo d'occhio quali ordini ha scritto il cliente. La colonna c'è (`ui.lista_colonna` 116, `canale_origine`, lista 7 `vendite.ordini`), ma il preset di sistema 7 non la porta: serve la sua riga in `ui.lista_preset_colonna`, visibile, subito dopo «Stato» (112, ordine 90). Dal CSV di `80_data`, non con un `UPDATE`. Il filtro per canale e il segno nel dettaglio sono già fatti lato BE/FE | Lista ordini, 2026-12-30 | scritta (2026-12-30, §17): `ui/lista_preset_colonna.csv`, da applicare |
| R-13 | **«I miei ordini» per periodo** (Tid, 2026-12-30). `shop.fn_ordini` prende due date facoltative, dal e al (estremi compresi, sulla `data` dell'ordine), e `totale_righe` conta i soli ordini del periodo. Senza date rende quello che rende oggi. ⛔ Il backend non può filtrare da sé: la funzione pagina (al più 200 righe) e conta prima di lui, quindi pagine e totale sarebbero sbagliati. ⚠️ La firma cambia: la vecchia si toglie, o la chiamata con due argomenti diventa ambigua. Lato FE si riusano `FiltriLista` e `FiltroPeriodo`, gli stessi dell'operatore: su schermo largo le due date in riga, sotto i 1024 px l'icona dei filtri che le apre dal basso | Elenco degli ordini, 2026-12-30 | scritta (2026-12-30, §17): `20261230-11`, da applicare |
| R-14 | **Il PDF di un ordine e di una fattura, per il cliente** (Tid, 2026-12-30: rivede D-N14). Verificato lo stesso giorno: `documenti.documenti_generati` e `documenti_generati_file` hanno la sola policy dell'operatore, quindi una sessione `CLIENTE` non legge nessun PDF. Serve una lettura che, per un ordine o una fattura **del cliente**, renda la chiave del file, il nome, il tipo e l'impronta dell'ultimo PDF valido; «non trovato» per quello di un altro, come le altre letture. ⛔ Non deve produrre la stampa: se il PDF non c'è ancora (l'ordine del negozio lo riceve dal processo delle mail) lo dice, e il pulsante resta spento col motivo. Mai una bozza. Per la fattura serve anche l'invio per mail chiesto dal cliente (D-F5 dell'[analisi](analisi-modello-area-clienti.md) §11.1), al solo contatto dell'anagrafica: chi prepara la bozza della mail lo decide il team DB, come per la conferma (§3.5) | Ordini e fatture, 2026-12-30 | scritta (2026-12-30, §17): `20261230-12`, `-13`, da applicare. La mail della fattura è passata a R-F4 dell'[analisi](analisi-modello-area-clienti.md) §11.1 (Q-23) |
| R-15 | **Il cliente legge chi ha scritto l'ordine** (Tid, 2026-12-31). In «I miei ordini» il cliente vede tutti gli ordini dei suoi clienti, quelli confermati da lui nel negozio e quelli scritti da un operatore, e oggi non li distingue. `shop.fn_ordini` (riga) e `shop.fn_ordine` (testata) rendono anche `canale_origine` dell'ordine, il valore dell'ENUM `config.canale_origine` com'è (`SHOP`, `ADMIN`, `PORTALE`): l'etichetta la mette il frontend. **Deciso da Tid il 2026-12-31:** il segno va sui soli ordini che non vengono dal negozio («Inserito da» col nome del gestore), sulla card di «I miei ordini» e in testa al dettaglio; l'ordine confermato dal cliente è la norma e non porta niente. R-12 ha chiuso la stessa cosa per l'operatore, sulla lista ordini; questa è la metà del cliente. Il BE/FE aspetta: nessun ripiego (il canale non si deduce dalla sorgente né dal numero) | Lista ordini dell'area clienti, 2026-12-31 | scritta (2026-12-31, §19): `20261230-15`, da applicare |
| R-16 | **«Metti in vendita» propone la sola merce** (Tid, 2026-12-31, sul punto 5 del §18.4). Il picker della vetrina passa dal picker di riga che c'è già, `catalogo.fn_articoli_ammessi`, con un documento nuovo per la riga della vetrina: il motivo lo dà la check dei guard, e `shop.fn_vendibile_scrivi` legge la stessa check, così picker e verbo non possono dissentire. Come per ogni riga di documento, l'articolo escluso resta in elenco, spento e col suo motivo, dopo gli ammessi | Vetrina dell'operatore, 2026-12-31 | scritta (2026-12-31, §19): `20261230-16`, `-17`, e `config/tipi_entita.csv`, da applicare |
| R-17 | **La mail del negozio esce dal mittente dell'azienda, e senza quel mittente il negozio non si apre** (Tid, 2026-12-31: rivede P-30 e F-10). (1) L'interruttore `aperta_negozio` dell'utility si accende solo se l'azienda ha la sua mail configurata; altrimenti un rifiuto col motivo scritto, che dice che cosa configurare. Da decidere scrivendo: che cosa succede a un negozio aperto a cui la configurazione viene tolta dopo. (2) La bozza del processo delle mail nasce d'azienda e non dell'utente tecnico: l'operatore la vede nella scheda «Email» dell'ordine. Questo è un argomento che cambia nel backend (la costante di F-10), non nel database. Prima di scrivere si legge com'è fatto il mittente d'azienda nei verbi della bozza (guida Gestione mail). ⚠️ **Superato in un punto il 2026-12-31:** un «mittente d'azienda» nei verbi della bozza non esisteva. Tid ha deciso che l'indirizzo è l'email del contatto predefinito dell'azienda, e che la casella da cui la mail parte resta quella di sempre (§20.1) | Decisione di Tid, 2026-12-31 | ✅ scritta e provata sullo scratch il 2026-12-31 (§20); non applicata |

## 10. La revisione dello schema `shop` com'è oggi — 2026-12-28

Chiesta da Tid prima di cominciare il negozio, sul modello delle revisioni degli altri schemi. Sta qui e non in un brief
suo perché il giro DB 1 riapre lo stesso schema. Letto dal catalogo di dbdev, in sola lettura.

**Il perimetro:** `shop.ricevute` e i suoi due guard, `trgfn_ricevute_guard_ba_canale` e
`trgfn_ricevute_guard_soggetto_da_verificare`. **Guide verificate:** `architettura-multi-face-auth` era indietro in due punti
(§6.1, §6.4), corretta; `_soggetto-da-verificare` è coerente.

### 10.1 La doc, riallineata

- [x] `ricevute` e `trgfn_ricevute_guard_ba_canale` riscritte sullo stato di oggi; scritta la pagina che mancava,
  `trgfn_ricevute_guard_soggetto_da_verificare` (2026-12-28). Dicevano il falso su: RLS «in prova» (è accesa), veste
  `SHOP_CUSTOMER` (ritirata), visibilità dal soggetto (è dal conto), storico in classe `E` (è `C`), un «service shop» e un
  checkout che non esistono, il filtro del backend per l'operatore (non c'è)
- [x] Rigenerata la doc auto-generata, con la pagina nuova e gli indici (Tid, 2026-12-28)
- [x] I `COMMENT` falsi o di cronaca: 9, in `20261227-67` (lo schema, la tabella, cinque colonne, il guard del canale e,
  fuori schema, `vendite.ordini.canale_origine`). `shop` entra nel presidio `dbops/test-comment-al-presente-v1`.
  Scritti e provati sullo scratch, ritorno compreso (2026-12-28)
- [x] Il pgTAP che mancava, `shop/test-ricevute-guard-conto-canale-v1`: verde da proprietario e da applicazione sullo
  scratch, rosso col guard spento (2026-12-28)
- [x] Apply di `20261227-67` e pgTAP verdi su dbdev (Tid, 2026-12-28)

### 10.2 Il codice: che cosa non regge quando la ricevuta avrà un verbo

Oggi niente di questo fa danno: nessuna funzione scrive la tabella, e l'app è ferma alla RLS. La classe dice che cosa
succede il giorno in cui qualcuno la scrive. Si chiudono con la seconda metà di D-M6
([analisi dell'area clienti](analisi-modello-area-clienti.md) §7), non nel giro DB 1.

| # | Classe | Il fatto | Che cosa serve |
| --- | --- | --- | --- |
| SH-1 | A | Il cliente (`soggetto_ruolo_id`) e il conto non sono legati: la ricevuta di un cliente può stare sul conto di un altro, che la vede. Ordini, DDT e resi hanno la FK composta `fk_*_ba_cliente` | la stessa FK; vuole anche `utility_id`, che la ricevuta non ha |
| SH-2 | A | Importi, numero e intestazione si possono cambiare, e la riga cancellare, dopo l'emissione | l'immutabilità, nel verbo o in un guard |
| SH-3 | A | Il freno sul soggetto da verificare scatta solo all'inserimento: cambiando il conto lo si aggira | l'evento anche su `UPDATE OF billing_account_id` |
| SH-4 | B | Il guard pretende un conto `SHOP`, ma chi si iscrive da sé ha un conto `PORTALE`: non può ricevere una ricevuta | è la domanda di D-M6 |
| SH-5 | B | L'operatore non ha una policy: vede zero ricevute, senza errore | la policy sulle sue aziende |
| SH-6 | B | `numero` non ha un generatore, ed è unico su tutte le aziende: due aziende non possono avere lo stesso numero | la numerazione per azienda, come gli altri documenti |
| SH-7 | C | Le tre FK sono `DA_DECIDERE` in `dbops.fk_index_policy` | l'indice sul conto serve: ci filtrano la policy e il lettore dei documenti fiscali |
| SH-8 | C | `shop/test-canale-origine-immutable` accetta un errore qualunque e usa la prima riga che trova, saltando se manca | il codice atteso e una riga costruita |

## 11. L'analisi critica del brief — 2026-12-29

Chiesta da Tid. Letti questo brief, l'analisi e la doc auto-generata degli oggetti citati; niente eseguito. Ogni punto
porta la classe e dove è finito. Ciò che ha retto: la prova del §3.1 e la correzione all'analisi tornano con la doc
(`script.trgfn_guard_emittente_scope` ferma una `SECURITY DEFINER` senza titolo; `script.fn_doc_scrivi_stato` passa solo
da un verbo del proprietario), e il risolutore del prezzo non ha la quantità fra i parametri, quindi il prezzo per unità
del catalogo vale anche nel carrello.

| # | Classe | Il punto | Dove è finito |
| --- | --- | --- | --- |
| 1 | A | `p_totale_visto` protegge il prezzo e non il contenuto: col carrello comune (Q-4) si conferma ciò che non si è visto | §4.2, la versione del carrello; test 13 |
| 2 | A | Nessun test sul perimetro dell'operatore, né su chi scrive le righe generali | §3.8, test 11 e 12 |
| 3 | A | La risposta al prezzo quando la riga cambia quantità o unità | D-S1 (Q-7, ritirata: §4.4); test 15 |
| 4 | B | Q-3 allarga una colonna che ha un indice btree: un testo lungo può non entrarci | §3.3 |
| 5 | B | Il freno sulla bolla leggeva il conto dell'ordine: una bolla senza ordine passava | §3.4; test 10 |
| 6 | B | «I miei ordini» senza una lettura nel contratto | §4.1 |
| 7 | B | Il processo della conferma: nessuna uscita, mail doppia, identità non prevista | §3.5; Q-8; test 16 |
| 8 | B | La testata diceva «decisioni aperte: nessuna», con una proposta non approvata nel §3.5 | §7.1: Q-7 … Q-9, decise lo stesso giorno |
| 9 | B | Il giro di ritorno e il collaudo della vendita aspettavano l'import, e il file del gestionale non aveva una riga | testata, righe 6-bis, 8, 8-bis, 9, 9-bis; §2 punto 4 |
| 10 | B | Il contratto ha nomi e prosa: mancano forme di ritorno e codici d'errore | §4; §3.7 |
| 11 | C | Nessun rifiuto della richiesta di prezzo, nessun avviso della risposta | Q-9 |
| 12 | C | I controlli della conferma non garantiscono il prezzo; il verbo salta `script.fn_guard_passaggio` | §3.2 |
| 13 | C | Due garanzie allentate non elencate | §3.6 |
| 14 | C | La policy di lettura del cliente su `shop` non ha un lettore | §3.3; test 17 |
| 15 | C | L'esito di `gestione-mail` era «coerente» | §8 |
| 16 | C | Venti guide su ventisette senza esito, col contratto già scritto | §8; §3.7 |

## 12. Le guide lette e le domande nate prima del contratto — 2026-12-29

Primo atto del giro DB 1, dopo il passo 0. Lette per intero le ventidue guide e le due note di dominio che non avevano un
esito (§8), più la struttura degli oggetti che il contratto legge, dalla doc auto-generata. Niente eseguito sul database.
Ne escono nove domande per Tid (§12.1) e le correzioni al piano che non chiedono una decisione (§12.2). Il contratto del §4
si scrive campo per campo dopo le risposte: sette delle nove ne cambiano una forma di ritorno o un codice d'errore.

### 12.1 Le nove domande

Le risposte di Tid sono al §12.3.

| # | Domanda | Che cosa dice oggi il modello | Proposta della sessione DB |
| --- | --- | --- | --- |
| Q-10 | **Chi è il cliente «cessato» di Q-2?** | Il cliente non ha un interruttore: ha uno stato (`stato_cliente_id`) e un periodo. Un cliente «Chiuso» con la chiusura futura è ancora in fornitura. Il brief non dice niente di pre-contrattuale, annullato, sospeso, richiesta di sospensione, aggregante | Compra il cliente **in fornitura alla data operativa**: stato con `config.stati_cliente.fornitura` e data dentro il `periodo`. Quindi: il sospeso compra, il chiuso compra fino alla data di chiusura, pre-contrattuale, annullato e aggregante no. «I miei ordini» li mostra tutti (Q-2) |
| Q-11 | **L'azienda ritirata o spenta.** | Sotto un'azienda ritirata non nasce un ordine nemmeno per i clienti che ci sono già (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`). Il §4.1 non lo prevede: la conferma si fermerebbe su un guard, senza un motivo del negozio | Il cliente di un'azienda ritirata o spenta **non è fra quelli da scegliere**, come se l'utility non avesse il negozio. La conferma di un carrello rimasto aperto si ferma col motivo «il negozio non è più aperto» (lo stesso del test 14) |
| Q-12 | **L'articolo vendibile che non ha un prezzo per l'utility del cliente.** | «Vendibile» è per azienda (D-N2), il negozio è per utility (D-N9), e l'articolo non appartiene a un business: lo dice il listino. Un cliente del gas vede tutti i vendibili dell'azienda, e quelli senza listino per il gas escono con «Chiedi il prezzo» | **Lasciare così**: è D-N3 applicata, e una colonna «utility» su «vendibile» sarebbe una seconda sede di ciò che dice il listino. Chi non vuole un articolo in un negozio lo tiene fuori con le categorie o risponde alla richiesta con un rifiuto |
| Q-13 | **Come passa il processo della conferma dai verbi della bozza di mail.** | I tre verbi (`config.fn_email_bozza_crea`, `_da_documento`, `_conferma`) chiedono l'azione `invia_email`, e un utente tecnico non ha nessun profilo: «un tesserino non è un permesso in più» (guida dei processi). È la risposta alla domanda del §3.5: **no, non ce l'ha** | **(a) I verbi riconoscono l'identità viva del processo**, come fa già `config.fn_email_chiudi_esito` con `send_pending_emails`: la regola della guida resta vera. Scartata (b), un profilo con `invia_email` sul tesserino: è un cambio di modello |
| Q-14 | **«Partita» non vuol dire «spedita».** | Il processo conferma la bozza; la spedisce `send_pending_emails`, dopo il tempo riservato. Se la posta fallisce fino a esaurire i tentativi la bozza torna in bozza, ed è personale dell'utente tecnico: nessun operatore la vede. La «fallita» di Q-8 non copre questo caso | Lo stato della conferma sul carrello ha quattro valori: da fare, in invio, spedita, fallita. «Spedita» e «fallita per la posta» si leggono dall'esito vero della mail, non li scrive il processo. «Fai ripartire» (Q-8) vale per tutte e due le cause. La mail nasce d'azienda e non personale, così la legge chi vede le mail dell'azienda |
| Q-15 | **L'azienda nata dopo il migrate, senza utente tecnico del processo.** | Il tesserino lo crea il super admin a mano, guidato dal presidio `dbops.vw_emittenti_non_serviti`. Un automatismo è escluso per scelta («la vista non concede niente»). Senza tesserino le conferme di quell'azienda non partono, e non diventano nemmeno «fallite» | **Resta il gesto a mano.** Richiesta al BE: la corsa si chiude rossa per l'azienda non servita, come `draina_coda_stampa`. Gli ordini di quell'azienda restano «da fare» e stanno nella stessa lista delle conferme da guardare |
| Q-16 | **Servizi e oneri in vetrina.** | La riga d'ordine accetta merce e articoli-onere, e rifiuta i servizi (`E_RIGA_NATURA_NON_AMMESSA`). Un ordine di soli oneri non si conferma (`E_ORDINE_CONFERMA_SOLO_ONERI`). La regola «si vede» del §3.3 non guarda la natura: un servizio segnato vendibile comparirebbe, e fermerebbe la conferma | **Il negozio vende la sola merce.** La regola «si vede» diventa: vendibile, e ammesso su una riga d'ordine secondo `script.fn_check_articolo_riga`, e merce. Un servizio o un onere segnato vendibile è rifiutato già alla scrittura di «vendibile», con un codice suo |
| Q-17 | **Il prezzo zero.** | Per il database un prezzo zero è valido: è l'omaggio. «Riga senza prezzo» (test 7) non dice se zero è un prezzo | **Zero dal listino è un prezzo**: l'articolo è ordinabile a zero. È ciò che l'operatore ha scritto nel listino, e trattarlo diversamente nel negozio sarebbe una seconda regola. La risposta a una richiesta di prezzo invece vuole un prezzo maggiore di zero |
| Q-18 | **La richiesta di prezzo superata dal listino.** | D-N13 punto 3: alla conferma vale il prezzo del risolutore e, dove non ne dà, la risposta. Non dice che cosa succede alla riga in attesa, risposta o rifiutata quando il listino comincia a dare un prezzo | **Vince il risolutore.** La riga torna `PRONTA`, quantità e unità si sbloccano, e la richiesta esce dalla lista dell'operatore. È una sola regola in lettura, e il carrello non resta fermo per una richiesta che non serve più |

### 12.3 Le risposte di Tid — 2026-12-29

| # | Risposta | Che cosa resta |
| --- | --- | --- |
| Q-10 | ✅ Compra chi è in fornitura. **Il sospeso può ordinare, ma prima della spedizione la vendita va confermata**, a meno che abbia pagato la merce online (oggi non previsto) | come si costruisce la conferma: Q-10-bis |
| Q-11 | ✅ come proposta | — |
| Q-12 | ✅ in generale. **Ma serve una regola su che cosa si vede**: per gas, energia e acqua l'app sarà diversa, e non è il negozio online | la regola: Q-12-bis |
| Q-13 | ✅ **(a)**, dopo la spiegazione in chat: i verbi della bozza riconoscono l'identità del processo, che resta senza permessi | — |
| Q-14 | ✅ come proposta. Tid osserva che funziona già così, ed è vero per le mail: lo stato vero sta sul registro delle mail. Di nuovo c'è solo che l'ordine del negozio lo legge da lì | — |
| Q-15 | ✅ come proposta | — |
| Q-16 | ✅ come proposta | — |
| Q-17 | ✅ **Il prezzo zero passa, ma deve essere indicato come omaggio, e quali sono gli omaggi lo stabilisce l'emittente** | dove sta il segno: Q-17-bis |
| Q-18 | ✅ come proposta | — |

**Le tre precisazioni: ✅ approvate da Tid il 2026-12-29, come proposte dalla sessione DB.**

| # | Domanda | Decisione |
| --- | --- | --- |
| Q-10-bis | Come si conferma la vendita al cliente sospeso | È lo stesso disegno del cliente da verificare (D-N6): l'ordine nasce confermato, e **si ferma la bolla**. Un motivo nuovo in `script.fn_check_ddt_emittibile`: il cliente del conto della bolla è sospeso, e la vendita non è confermata. La conferma è un gesto dell'operatore **sull'ordine** (un segno «vendita confermata», con chi e quando), dalla lista degli ordini. «Sospeso» sono i tre stati di oggi: sospeso fatturabile, sospeso non fatturabile, richiesta di sospensione. Lo guarda la bolla al momento dell'emissione, non l'ordine alla nascita: chi viene sospeso dopo l'ordine si ferma lo stesso. Il pagamento online, quando ci sarà, metterà lo stesso segno. ✅ Precisato da Tid il 2026-12-29: il freno vale anche per l'ordine e per la bolla scritti da un operatore, bolla senza ordine compresa (§4.5). Come per D-N10, l'ordine non confermato non esce nell'esportazione |
| Q-12-bis | Che cosa si vede nel negozio di un'utility | **L'articolo si vede nel negozio di un'utility solo se un listino attivo dell'azienda per quell'utility lo porta.** Il listino ha già azienda e utility (`vendite.listini`): è la sede che dice in quale business si vende un articolo, e non serve una colonna in più su «vendibile». Ne segue: l'articolo che è in un listino dell'utility ma non in quello della categoria del cliente si vede con «Chiedi il prezzo» (D-N3); quello che non è in nessun listino dell'utility non si vede. Gas, energia e acqua non hanno il negozio finché l'azienda non accende `aperta_negozio` su quell'utility: la loro app è un altro sviluppo, fuori da questo brief |
| Q-17-bis | Dove l'emittente dice che un articolo è un omaggio | **Un segno «omaggio» sulla riga «vendibile» dell'azienda** (`shop.articoli_vendibili`), che scrive l'operatore dell'azienda nella stessa pagina. Un prezzo zero con il segno è ordinabile, e il prezzo esce con `omaggio = vero`: il frontend scrive «Omaggio» al posto di «€ 0,00». Un prezzo zero **senza** il segno non è ordinabile, col suo motivo, e non si può chiedere il prezzo: è un listino da correggere, e lo vede l'operatore. Il segno con un prezzo maggiore di zero non fa niente: si paga il prezzo |

### 12.2 Le correzioni al piano che non chiedono una decisione

Ognuna entra nel §3 o nel §4 insieme al contratto.

| # | Classe | Il fatto | Che cosa ne segue |
| --- | --- | --- | --- |
| G-1 | B | `dbops.processi_bersagli` non è nel §3.5 né nel §3.7, ed è un passo obbligatorio per un processo di dominio | entra nel piano; senza, due presidi vanno rossi |
| G-2 | B | Il seed di macchina degli utenti tecnici (`20260904-39`) ha già girato | il processo nuovo vuole un changeSet `dati_macchina` suo, con lo stesso ciclo su `dbops.vw_emittenti_non_serviti` |
| G-3 | B | Un test del backend pretende una sveglia per ogni processo `COMMAND` con una tolleranza | **cambia per primo il DB, senza tolleranza**: la riga del processo nasce con `tolleranza_minuti` vuota, e la prende con un changeSet del giro di ritorno, dopo che il BE ha aggiunto la voce in `backend/deploy/sveglie.json` |
| G-4 | B | L'avviso della risposta al prezzo (Q-9) non ha un documento stampato | passa da `config.fn_email_bozza_crea` con un template suo, non da `fn_email_bozza_da_documento`. Il testo lo compone il backend, come per ogni mail |
| G-5 | B | L'ordine ammette due slot d'indirizzo: consegna (`CON`, predefinito, con ripiego sulla fatturazione) e fatturazione (`FATT`). Nessuno è obbligatorio. L'ordine del negozio non ha un padre da cui copiarli | il verbo scrive la consegna scelta dal cliente e la fatturazione risolta con `script.fn_resolve_indirizzo_slot`, come per un ordine manuale |
| G-6 | B | Gli indirizzi stanno in due tabelle, del ruolo e del soggetto, e chi si iscrive da sé ha i soli indirizzi del soggetto. `fn_carrello_consegna(p_indirizzo_id)` ne copre una | la firma cambia: il candidato si nomina con l'origine e la chiave. Entra nel contratto |
| G-7 | B | Fra la scelta e la conferma l'indirizzo può essere cambiato o cancellato in anagrafica | la conferma lo rilegge, e se non c'è più si ferma col suo motivo. Caso in più del test 7 |
| G-8 | C | L'azienda del conto può cambiare finché il conto non ha documenti, e un carrello non è un documento | il carrello non salva l'azienda: la ricava dal conto a ogni lettura |
| G-9 | C | Una riga d'ordine con una sorgente è esente dal controllo dell'articolo ritirato | le righe nate dal carrello non portano una sorgente di riga: il controllo dell'ordine resta acceso, sotto la funzione del negozio |
| G-10 | C | `aperta_iscrizione` ha due guard che la vietano a un'utility col contatore | `aperta_negozio` non li copia: il negozio serve anche chi ha il contatore (analisi §9.1) |
| G-11 | C | Il registro mancante per gli ordini ferma la nascita con un codice tecnico (`E_VENDITE_CHIAMATA_NON_VALIDA`, da `vendite.fn_get_registro_documento`); letto dalla doc, non provato | è un difetto di configurazione dell'azienda, non un motivo per il cliente: il negozio risponde con un errore generico, e l'operatore lo legge nel log |
| G-12 | C | Il ramo `CLIENTE` di `script.trgfn_guard_emittente_scope` sta nel corpo comune, montato anche sulle tabelle di `pagamenti` | il pgTAP prova che il cliente resta fermo anche lì, e la guida dei pagamenti prende una frase |
| G-13 | C | La descrizione della riga d'ordine ha 200 caratteri | la descrizione aggiuntiva di Q-3 non va sulla riga: la riga prende la descrizione dell'articolo, come oggi |
| G-14 | C | `vendite.ordini.fatturazione_immediata` si fissa alla nascita | il verbo non la scrive: resta il valore predefinito, falso |
| G-15 | C | L'operatore annulla un ordine del negozio con `emetti_ordine`, come ogni altro | il carrello è già chiuso e non si riapre; il cliente legge l'ordine annullato fra «I miei ordini» |
| G-16 | C | La prima conferma di un cliente blocca il cambio d'azienda del suo conto e rende non cancellabile l'indirizzo scelto | sono effetti di un gesto del cliente: entrano nel §3.6 e nella guida nuova |
| G-17 | C | «Negozio» ha già un senso in `tipo-di-business-utility`: il business sull'utility «Base» | la guida nuova distingue i due sensi |

**Lette dopo, il 2026-12-29**, perché `scripts/guide_coinvolte.py` non le aveva restituite.
[termini-di-pagamento](../../guide/termini-di-pagamento.md) §3 e §4: **coerente**; l'ordine del negozio non scrive un
termine, e la fattura scende al cliente (§4.5). `gestione-ddt` non nomina `script.fn_check_ddt_emittibile` né il soggetto
da verificare: **guida indietro**, coi due motivi nuovi della bolla, nel giro DB 1.

**Come è stata fatta la lettura.** Le guide le hanno lette tre agenti, per intero, con le righe citate. La sessione DB ha
verificato sulla doc auto-generata i fatti che reggono una domanda: il guard dei tre verbi della bozza (Q-13), gli slot
d'indirizzo dell'ordine (G-5), i motivi di `script.fn_check_articolo_riga` e di `script.fn_check_ordine_confermabile`
(Q-16), la sede del registro mancante (G-11). Gli altri fatti sono riportati dalle guide e non riaperti.

---

## 13. Giro DB 1 — lo stato dei lavori

Che cosa è scritto, changeSet per changeSet, e le scelte di progetto fatte scrivendo. Tutto è applicato su dbdev e
committato dal 2026-12-30 (riga 4 della testata, §13.5).

### 13.1 Le tabelle, la row level security, i registri — 2026-12-29

| ChangeSet | Che cosa porta |
| --- | --- |
| `00_schema/anagrafiche/20261229-07` | `emittenti_fiscali_utilities.aperta_negozio` |
| `00_schema/shop/20261229-08` | `shop.categorie`, `shop.articoli_vendibili`, `shop.articoli_vendibili_categorie` |
| `00_schema/config/20261229-09` | `config.articoli_immagini_formati`, con il suo CSV (PNG, JPEG, WEBP) e il mirror `80_data/changelog/20261229-20` |
| `00_schema/catalogo/20261229-10` | `catalogo.articoli_immagini` |
| `00_schema/vendite/20261229-11` | `articoli_descrizioni_aggiuntive.descrizione` a 2000 caratteri, e l'indice btree ritirato |
| `00_schema/shop/20261229-12` | `shop.carrelli`, `shop.carrelli_righe` |
| `00_schema/vendite/20261229-13` | le due colonne «vendita confermata» su `vendite.ordini` e `vendite.ddt` |
| `00_schema/shop/20261229-14` | la row level security sulle sei tabelle |
| `20_code/catalogo/20261229-15` | `catalogo.fn_articolo_usato` con tre escluse in più |
| `20_code/shop/20261229-16` | il guard della categoria di un'altra azienda, i due trigger della versione del carrello |
| `90_end/20261229-17`, `-18`, `-19` | le tre chiavi verso `django.auth_user` (ponte, `onFail: CONTINUE`) |
| `90_end/20261229-21` | i lucchetti di colonna, subito |

Registri toccati: `automation_lock_columns.csv` (8 righe), `automazione_attivo_eccezioni.csv` (7), `fk_index_policy.csv`
(9), `seed_tabelle_per_id.csv` (1). Postura in sola lettura per l'app: le sette tabelle sono nel loop
`ci_apply/20260205-41` e nel blocco del provisioning; il changeSet forward `postura-negozio` nasce in coda al giro, con
l'elenco delle funzioni eseguibili.

**Provato** con `scripts/prova_changeset.py` sullo scratch, da `-07` a `-16`: l'estratto gira per intero e il catalogo
torna identico. ⚠️ Lo scratch non ha aziende né clienti: il guard dell'azienda e i trigger della versione li prova il
pgTAP del §3.8, sul runner.

**Le scelte fatte scrivendo**, che il contratto del §4.5 non fissava. Ognuna si cambia con un changeSet, finché il giro
non è applicato:

| # | Scelta | Perché |
| --- | --- | --- |
| P-1 | `omaggio` vale solo sulla riga di un'azienda (`chk_articoli_vendibili_omaggio_solo_azienda`), codice nuovo `E_SHOP_OMAGGIO_SOLO_AZIENDA` | l'omaggio è una scelta commerciale di chi vende: sulla riga comune regalerebbe l'articolo in ogni azienda |
| P-2 | `shop.categorie.attivo` | una categoria usata non si cancella (FK `RESTRICT`): si spegne |
| P-3 | Una riga del carrello per articolo (`uq_carrelli_righe_carrello_articolo`); `articolo_id` non si cambia | `fn_carrello_metti` aggiunge o cambia per articolo, e la risposta al prezzo vale per quell'articolo |
| P-4 | L'indirizzo di consegna in due chiavi (`consegna_indirizzo_id`, `consegna_indirizzo_soggetto_id`), una sola piena, `ON DELETE SET NULL` | gli indirizzi stanno in due tabelle (G-6): due chiavi vere al posto di «origine e chiave» senza integrità |
| P-5 | Lo stato della conferma per mail in colonna con tre valori (`DA_FARE`, `IN_INVIO`, `FALLITA`); «spedita» lo dice il registro delle mail, letto da `shop.fn_stato_invio`. Stessa forma per l'avviso sulla riga | lo stato della spedizione ha già un padrone, `config.email_outbox`: non si copia |
| P-6 | La versione del carrello la alzano i trigger, non i verbi | conta anche la scrittura che un verbo non fa: l'indirizzo o l'articolo cancellati |
| P-7 | Nessuno storico per le tabelle del negozio e per le immagini | il carrello è un contenitore che diventa ordine, e l'ordine ha il suo storico; per la vetrina resta chi ha scritto per ultimo. ⚠️ Se Tid vuole la storia di «vendibile» e «omaggio», si aggiungono le righe di `storico_set_storicizza` e `storico_scope_policy` |
| P-8 | L'operatore legge le tabelle in sola lettura; la riga comune (azienda vuota) la vede ogni operatore; il carrello si vede se si vede il cliente | la riga comune vale per tutte le aziende; il perimetro del carrello è quello di `anagrafiche.clienti` |
| P-9 | `catalogo.articoli_immagini` in row level security con la sola policy dell'operatore | `catalogo.articoli` non è in RLS, ma il cliente non deve leggere le immagini di un articolo fuori vista: gliele dà `shop.fn_articolo` |
| P-10 | Il guard della categoria: alla scelta comune si lega solo una categoria comune | una categoria di un'azienda sulla riga di tutte comparirebbe nel negozio delle altre |
| P-11 | Le righe del carrello fuori da `fn_articolo_usato` | un carrello non è un documento: la riga diventa un uso quando nasce l'ordine |

### 13.2 La porta del prezzo, le letture, i verbi del cliente — 2026-12-29

| ChangeSet | Che cosa porta |
| --- | --- |
| `20_code/shop/20261229-22` | il contesto e la porta del prezzo: `shop.fn_negozio_aperto`, `fn_cliente_di_sessione`, `fn_articoli_in_vista`, `fn_articolo_in_vista`, `fn_unita_vendita`, `fn_prezzo` |
| `20_code/shop/20261229-23` | le letture del catalogo: `fn_clienti_negozio`, `fn_categorie`, `fn_catalogo`, `fn_articolo`, `fn_indirizzi_consegna`, e la sede degli indirizzi ammessi, `fn_indirizzi_consegna_candidati` |
| `20_code/shop/20261229-24` | il carrello letto: `fn_carrello_righe_calcolate` (stato, prezzo, importo: sede unica), `fn_check_carrello_confermabile`, `fn_carrello_componi`, `fn_carrello` |
| `20_code/script/20261229-25` | il ramo `CLIENTE` in `script.trgfn_guard_emittente_scope`, con `script.fn_veste_cliente_su_emittente` |
| `20_code/shop/20261229-26` | «I miei ordini»: `fn_ordini_del_cliente` (il perimetro), `fn_ordine_componi`, `fn_ordini`, `fn_ordine` |
| `20_code/script/20261229-27` | `script.fn_guard_qta_operativa`: le tre regole della quantità escono da `script.trgfn_qta_from_operativa`, che ora lo chiama |
| `20_code/shop/20261229-28` | i verbi: `fn_carrello_aperto_blocca`, `fn_carrello_metti`, `fn_carrello_consegna`, `fn_carrello_chiedi_prezzo`, `fn_carrello_conferma` |

CSV toccati: `config/codici_errore.csv` e `config/messaggi_errore.csv` (28 codici, id dei messaggi da 1790 a 1817: tutti
quelli del §4.5 tranne i due motivi della bolla, che entrano col freno); `config/sorgenti.csv` (id 31,
`CARRELLO_NEGOZIO`, la provenienza della testata dell'ordine, G-9).

Le funzioni che il cliente chiama sono `SECURITY DEFINER`. Le altre sono `INVOKER` e girano dentro quelle, da
proprietario: l'`EXECUTE` è tolto a `PUBLIC` per tutte, e il changeSet `postura-negozio` lo dà all'applicazione per le
sole pubbliche.

**Provato** sullo scratch, in `ROLLBACK`, col mondo costruito dai builder dei pgTAP (cliente con la veste `CLIENTE`
accesa, listino con variazione −5, un articolo a 100, uno a zero, uno fuori listino, un kit con un componente a 15 per
due):

| Prova | Esito |
| --- | --- |
| Catalogo, categorie, scheda, indirizzi | l'articolo fuori listino non si vede; 95 con origine `CATEGORIA`; il kit a 30; la ricerca `%` è letterale; la pagina rende il totale delle righe |
| Carrello nei vari stati | `PRONTA`, `NON_ORDINABILE` (`zero_non_omaggio`), `NON_VENDIBILE`; riepilogo e totale sulle sole righe pronte; la versione sale coi trigger |
| I rifiuti della conferma | senza consegna, versione vecchia, totale diverso: ognuno col suo codice, e nessun ordine resta |
| La conferma | ordine `CONFERMATO`, canale `SHOP`, numero dal registro, sorgente `CARRELLO_NEGOZIO`, riga semplice `CATEGORIA`, kit `COMPONENTI` col componente `LISTINO_BUNDLE`, consegna e fatturazione scritte, totale uguale a quello del carrello (346,50) |
| La conferma ripetuta | rende lo stesso ordine; l'ordine resta uno; `fn_carrello` rende di nuovo la forma vuota |

⚠️ **Il limite della prova è quello del passo 0**: sullo scratch la sessione è del proprietario, quindi «dentro una
`DEFINER`» non si distingue. Nella prova il ramo del guard è stato aperto a mano; la condizione vera la prova il pgTAP
lanciato come applicazione (test 3 del §3.8). Non provati qui: i verbi `fn_carrello_chiedi_prezzo` e la riga ferma
(servono risposta e rifiuto dell'operatore), le unità di vendita diverse dalla base, il caricamento dei CSV.

**Le scelte fatte scrivendo:**

| # | Scelta | Perché |
| --- | --- | --- |
| P-12 | Il prezzo di un kit non passa da `vendite.fn_ordine_riga_componenti_preview` (corregge P0-1): è la somma dei componenti col nucleo del risolutore che non solleva | il guscio del risolutore scrive una riga di log per ogni prezzo che manca, e il catalogo lo chiederebbe a ogni lettura. La regola è la stessa con cui il prezzo nasce sull'ordine, e la prova li ha trovati uguali |
| P-13 | Le unità di vendita di un articolo: la base, sempre e predefinita, più le mappature accese con `is_sell_uom` in vigore. Un kit si vende nella sola unità base | `is_sell_uom` c'è e oggi non lo legge nessuno; il kit prende il prezzo dai componenti, che sono in unità base |
| P-14 | `iva_assente` si giudica prima di `senza_prezzo` | senza un'aliquota la riga d'ordine non si conferma, e la risposta dell'operatore non la darebbe: chiedere il prezzo non servirebbe |
| P-15 | Il prezzo di un kit non si chiede (`richiedibile` falso) | la risposta dell'operatore è un prezzo sulla riga; il prezzo del kit sull'ordine è la somma dei componenti, e non avrebbe dove stare |
| P-16 | Una riga è `NON_VENDIBILE` anche quando l'unità in cui era stata scelta non è più un'unità di vendita dell'articolo | la riga d'ordine non nascerebbe; il cliente la toglie e la rimette |
| P-17 | Sull'ordine nato dal carrello il prezzo di riga è per l'**unità base** (il prezzo dell'unità scelta diviso il fattore), e il carrello calcola l'importo allo stesso modo | l'ordine calcola l'importo come quantità base per prezzo. Così totale del carrello e totale dell'ordine coincidono per costruzione |
| P-18 | `E_SHOP_TOTALE_CAMBIATO` si giudica sul totale dell'ordine **nato**, non su una stima fatta prima | è l'unico confronto che non può divergere dall'ordine; se non coincide la transazione torna indietro e l'ordine non resta |
| P-19 | Una riga libera che cambia quantità o unità perde la richiesta di prezzo che aveva (Q-18) | la richiesta e la risposta valgono per la quantità e l'unità di allora (D-S1) |
| P-20 | `fn_check_carrello_confermabile` riceve gli stati delle righe e se la consegna è scelta, e non rilegge il carrello | la conferma e il carrello a video calcolano le righe una volta sola, e la check resta la sede unica dell'ordine dei motivi |
| P-21 | Il cliente di un ordine, in «I miei ordini», è quello del conto dell'ordine | un conto ha un cliente solo (`uq_clienti_billing_account`); l'ordine non porta il cliente |
| P-22 | Le regole della quantità (intera, decimali, passo) escono dal trigger delle righe in `script.fn_guard_qta_operativa` | il carrello le chiede prima che esista un documento: una sede sola, stessi codici. In più del §4.5 esce anche `E_QTA_OPERATIVA_DECIMALI`, che c'era già |

**Un fatto trovato, che non è del negozio e chiede una decisione di Tid.** La riga d'ordine calcola l'importo come
quantità **base** per `prezzo_unitario` (`vendite.vw_ordini_righe_iva_base`), e il risolutore dà il prezzo della riga di
listino **nell'unità chiesta**. Il percorso dell'operatore chiede il prezzo con l'unità operativa della riga e lo scrive
com'è: tre scatole da cinquanta a 10 la scatola farebbero 150 × 10. Con l'unità base, che è il caso comune, non si
vede. Il negozio non eredita il difetto (P-17); se la regola giusta è un'altra, P-17 si riallinea con un changeSet.

✅ **Deciso da Tid il 2026-12-31:** il prezzo di una riga è quello dell'unità in cui la riga è scritta, e l'importo è la quantità in quella unità per quel prezzo: tre scatole a 10 la scatola fanno 30. È un giro a parte sui documenti di vendita, non del negozio, e parte da un caso costruito in un pgTAP: il difetto qui sopra è letto dal codice, non ancora provato. Quando la regola è a posto sull'ordine, P-17 si riallinea e la riga nata dal carrello porta il prezzo della sua unità.

### 13.3 I verbi dell'operatore e il freno sulla bolla — 2026-12-29

| ChangeSet | Che cosa porta |
| --- | --- |
| `20_code/shop/20261229-29` | `shop.fn_guard_scrittura_negozio`, `fn_guard_azienda_negozio`, `fn_vendibile_scrivi`, `fn_categoria_scrivi`, `fn_richiesta_prezzo_blocca`, `fn_richiesta_prezzo_rispondi`, `fn_richiesta_prezzo_rifiuta` |
| `20_code/vendite/20261229-30` | i motivi 5-bis e 5-ter in `script.fn_check_ddt_emittibile`; `anagrafiche.fn_cliente_sospeso_del_billing_account`; `vendite.fn_ddt_vendita_confermata`; il guard `vendite.trgfn_ddt_guard_cliente_emissione` col suo trigger; `vendite.fn_ordine_conferma_vendita`, `vendite.fn_ddt_conferma_vendita` |

In `-22` è entrata `shop.fn_cliente_contesto`, il contesto di vendita di un cliente senza la sessione: la leggono
`fn_cliente_di_sessione` e i verbi dell'operatore. CSV: tre codici in più (`E_DDT_SOGGETTO_DA_VERIFICARE`,
`E_DDT_VENDITA_DA_CONFERMARE`, `E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE`; id dei messaggi da 1818 a 1820).

**Provato** sullo scratch, in `ROLLBACK`:

| Prova | Esito |
| --- | --- |
| Vendibile e categoria da un operatore | la riga dell'azienda nasce e si aggiorna; la categoria comune e l'omaggio sulla riga comune sono rifiutati a chi non è super admin; la categoria che non c'è ha il suo codice |
| La richiesta di prezzo, dal cliente all'ordine | tolta la mappa del listino la riga è `SENZA_PREZZO` e si chiede; `IN_ATTESA` è ferma (`E_SHOP_RIGA_FERMA`) e non si chiede due volte; l'operatore senza l'azione è rifiutato; prezzo zero, scadenza passata, rifiuto senza motivo, riga che non c'è: ognuno col suo codice; dopo la risposta la riga è `RISPOSTA`, non si risponde due volte, e l'ordine nasce a 80 con origine `MANUALE` |
| Il freno sulla bolla | cliente sospeso: la check dà `E_DDT_VENDITA_DA_CONFERMARE` e l'emissione si ferma; la conferma vuole l'azione `emetti_ordine`, scrive chi e quando, non si ripete, e il motivo sparisce; soggetto da verificare: `E_DDT_SOGGETTO_DA_VERIFICARE`, e l'emissione si ferma |

Non provati qui: `fn_ordine_conferma_vendita`, la bolla nata da un ordine, l'operatore senza il livello di scrittura
(l'operatore dei builder ce l'ha): li chiude il pgTAP.

**Le scelte fatte scrivendo:**

| # | Scelta | Perché |
| --- | --- | --- |
| P-23 | ⚠️ **Superata il 2026-12-30: Tid decide un'area «Negozio» a sé** (§14.6; richiesta R-7, §9). Com'è costruita oggi: «Il livello di scrittura sul negozio» è il livello `TUTTO` sull'area funzionale **vendite**: fra le aree non c'è un'area del negozio. La regola sta in una funzione sola, `shop.fn_guard_scrittura_negozio` | un'area nuova chiede profili, pannello dei permessi e registrazione lato backend: è una decisione di modello. Se nasce, cambia quella funzione |
| P-24 | La riga comune a tutte le aziende, a chi non è super admin, risponde `E_MODIFICA_RISERVATA_AMMINISTRATORE`; l'azienda fuori perimetro, `E_SCOPE_EMITTENTE` | sono i due codici che ci sono già per i due casi |
| P-25 | `fn_vendibile_scrivi`: `p_categoria_ids` vuoto toglie le categorie, `NULL` non le tocca; togliere dalla vendita vale anche per ciò che non è merce | chi spegne non deve ripetere le categorie; un articolo che ha cambiato natura deve potersi togliere |
| P-26 | `fn_categoria_scrivi` in modifica non legge l'azienda: resta quella della categoria (lucchetto di colonna) | l'azienda è la chiave del perimetro |
| P-27 | Una risposta e un rifiuto valgono solo su una riga `IN_ATTESA` **calcolata**: se il listino nel frattempo le ha dato un prezzo la richiesta non è più aperta | lo stato è uno solo, quello di `fn_carrello_righe_calcolate` (Q-18) |
| P-28 | La bolla nata da più ordini è confermata quando lo sono tutti; sulla bolla nata da un ordine il verbo della bolla risponde `E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE`, codice in più del §4.5 | il segno che la check legge è quello dell'ordine: scriverlo sulla bolla non avrebbe effetto |
| P-29 | «Sospeso» ha una sede: `anagrafiche.fn_cliente_sospeso_del_billing_account` (stati `SF`, `SC`, `RS`), `SECURITY DEFINER` come la porta del soggetto da verificare | il freno non deve aprirsi perché chi emette non vede il cliente |

**Una correzione al §3.4.** Il motivo nuovo nella check **non basta** a fermare l'emissione: ogni guard della bolla
solleva soltanto i codici che porta nel nome, e un codice che nessun guard conosce spegne il pulsante ma lascia passare
il passaggio di stato. Per questo c'è `vendite.trgfn_ddt_guard_cliente_emissione`. Al BE/FE servono i due testi dei
motivi sotto `vendite.ddt.azione_reason` (`soggetto_da_verificare`, `vendita_da_confermare`) e i due pulsanti «Conferma
la vendita», sull'ordine e sulla bolla senza ordine.

### 13.4 Il processo delle mail, immagini e testi, le liste, la postura, i pgTAP — 2026-12-29

| ChangeSet | Che cosa porta |
| --- | --- |
| `20_code/config/20261229-31` | `config.fn_email_guard_autore`: la porta dei quattro verbi della bozza (`fn_email_bozza_crea`, `_da_documento`, `_allega_documento`, `_conferma`), che riconosce l'identità viva del processo `invia_conferme_negozio` accanto all'operatore con `invia_email` |
| `20_code/shop/20261229-32` | `shop.fn_stato_invio`, `fn_guard_processo_invio`, `fn_invio_lavoro`, `fn_invio_blocca`, `fn_invio_bozza`, `fn_invio_partito`, `fn_invio_fallito`; le due check e i due verbi di «fai ripartire» (`fn_check_conferma_mail_ripartibile`, `fn_conferma_mail_riparti`, `fn_check_avviso_prezzo_ripartibile`, `fn_avviso_prezzo_riparti`) |
| `80_data/changelog/20261229-33` | `dati_macchina`: un utente tecnico di `invia_conferme_negozio` per ogni azienda che c'è (G-2, Q-15) |
| `20_code/catalogo/20261229-34` | `catalogo.fn_articolo_contenuti_blocca`, `fn_aggiungi_immagine_articolo`, `fn_ordina_immagini_articolo`, `fn_togli_immagine_articolo`, `fn_scrivi_testo_articolo`, `fn_togli_testo_articolo` |
| `20_code/shop/20261229-35` | le quattro viste delle azioni di riga: `shop.vw_richieste_prezzo_azioni`, `shop.vw_ordini_conferma_mail_azioni`, `vendite.vw_ordini_vendita_azioni`, `vendite.vw_ddt_vendita_azioni` |
| `90_end/20261229-36` | la postura: sette tabelle in sola lettura per l'applicazione, venti funzioni interne riservate. Le stesse due liste stanno in `ci_apply/20260205-41` e in `scripts/sql/provision_zeroerp.sql` |
| `20_code/dbops/20261229-37` | `dbops.fn_pgtap_crea_mondo_negozio` e `dbops.fn_pgtap_crea_veste_cliente_con_utente`: il negozio già aperto, per i pgTAP |
| `20_code/shop/20261229-38` | le tre viste delle liste dell'operatore: `shop.vw_richieste_prezzo_lista`, `vw_articoli_vendibili_lista`, `vw_categorie_lista` |

**Rifatti prima dell'apply** (nessuno era applicato): `-29` e `-30` portano le check delle azioni
(`shop.fn_check_richiesta_prezzo_decidibile`, `vendite.fn_check_ordine_vendita_confermabile`,
`vendite.fn_check_ddt_vendita_confermabile`), che i verbi chiamano e le viste leggono. In `-29` è entrata
`shop.fn_richiesta_prezzo_stato`: lo stato di una riga per l'operatore, lo stesso del cliente. La leggono la check e la
lista delle richieste. In `-27`, `-30` e `-31` sono entrati i `REVOKE … FROM PUBLIC` di quattro funzioni che sullo
scratch restavano eseguibili da chiunque. In `-15`, `-23`, `-28` e `-32` otto id hanno ricevuto il `%TYPE` o la ragione
accanto (`guardrail_forme_changeset.py`).

**CSV** (`80_data/sql/`): 39 codici d'errore coi loro messaggi (id 1790 … 1828); il processo 51 `invia_conferme_negozio`
con cinque bersagli (54 … 58); i parametri 81 `SHOP_INVIO_MAX_TENTATIVI` (5) e 82 `articolo_immagine_upload_max_mb` (5);
i template 12 … 14 (`NEGOZIO_CONFERMA_ORDINE`, `NEGOZIO_PREZZO_RISPOSTA`, `NEGOZIO_PREZZO_RIFIUTO`); le azioni di riga
29 … 34; la sorgente 31 `CARRELLO_NEGOZIO`; i tre formati d'immagine; le tre liste 130 … 132 (`shop.richieste_prezzo`,
`shop.articoli_vendibili`, `shop.categorie`) con 36 colonne (1318 … 1353) e i tre preset di sistema; le righe dei
registri `automation_lock_columns`, `automazione_attivo_eccezioni`, `fk_index_policy`, `seed_tabelle_per_id`.

**I pgTAP**, coi casi del §3.8. Girano come l'applicazione, tranne dove è scritto. Sullo scratch la prova gira da
proprietario, che scavalca la row level security: i rossi della colonna «da proprietario» sono attesi lì e solo lì.

| File | Plan | Casi del §3.8 | Sullo scratch, da proprietario |
| --- | ---: | --- | --- |
| `shop/test-negozio-postura-v1.sql` | 36 | la postura | 36 |
| `shop/test-negozio-letture-e-prezzo-v1.sql` | 35 | 1, 2, 3, 4, 5, 12, 19, 20, 21, 25 | 35. L'asserzione 34 (caso 25) è verde solo senza la patch di prova del guard. ⚠️ Dopo l'apply, come applicazione, era rossa: corretta il 2026-12-30 (§13.5) |
| `shop/test-negozio-carrello-e-conferma-v1.sql` | 36 | 6, 7, 8, 9, 13, 14, 17, 18, 24 | 35: rossa la 35 (il cliente non legge le tabelle) |
| `shop/test-negozio-richieste-prezzo-v1.sql` | 30 | 11, 15, 21, 22 | 29: rossa la 7 (l'operatore di un'altra azienda). Riprovata a parte con la RLS forzata: verde |
| `shop/test-negozio-risposta-scaduta-v1.sql` | 8 | 7 e 15, la riga `SCADUTA`. Runner `owner`: la scadenza si costruisce scrivendo la riga | 8 |
| `shop/test-negozio-freno-bolla-v1.sql` | 19 | 10 | 19 |
| `shop/test-negozio-invio-mail-v1.sql` | 30 | 16, 23 | 30 |
| `shop/test-negozio-liste-operatore-v1.sql` | 16 | le tre liste | 14: rosse la 14 e la 16. Riprovato con la RLS forzata: 16 |
| `catalogo/test-articolo-immagini-e-testi-v1.sql` | 26 | immagini e testi | 26 |

**Non provato**, e lo prova Tid alla riga 4: i pgTAP come applicazione; il caricamento vero dei CSV (le righe delle
liste sono state inserite a mano sullo scratch, dopo le viste: i guard del catalogo delle liste le accettano e
`ui.fn_resolve_lista_config` le risolve); il changeSet `-33`; i lucchetti del `-21`; `config.fn_email_bozza_da_documento`
dall'utente tecnico, che chiede un documento generato dal backend.

**Le scelte fatte scrivendo:**

| # | Scelta | Perché |
| --- | --- | --- |
| P-30 | ⚠️ **Rivista da Tid il 2026-12-31 (§19.1): la mail esce da un mittente dell'azienda.** La mail del processo nasce con ambito `OPERATORE`, dell'utente tecnico, e non «d'azienda» come dice Q-14 | i verbi della bozza conoscono due ambiti, e quello d'azienda chiede un mittente configurato che non tutte le aziende hanno. ⚠️ **Da confermare con Tid**: se la mail deve uscire dal mittente dell'azienda cambia l'argomento che il backend passa, non il database. ⚠️ Con questo ambito la mail non si vede nella scheda «Email» dell'ordine, se non a chi ha `consulta_email_tutte` (§14.10) |
| P-31 | I verbi della bozza aperti al processo sono **quattro**, non tre: c'è anche `fn_email_bozza_allega_documento` | `fn_email_bozza_da_documento` lo chiama per allegare la stampa, e la porta è la stessa |
| P-32 | Due bersagli del processo sono a debito dichiarato: la riga di carrello (non porta l'azienda e non ha ancora un ordine) | il percorso all'azienda passa dal cliente, e il registro dei bersagli non ha quella forma |
| P-33 | Il codice del processo è `invia_conferme_negozio`, ed è il nome che avrà il command del backend | un nome solo fra catalogo, sveglia e command |
| P-34 | L'avviso di una risposta al prezzo parte solo per le righe di un carrello ancora aperto | a carrello confermato il cliente ha già l'ordine |
| P-35 | I verbi dei testi sono `SECURITY INVOKER`; quelli delle immagini `SECURITY DEFINER` | l'applicazione scrive già `vendite.articoli_descrizioni_aggiuntive`, e ha `catalogo.articoli_immagini` in sola lettura |
| P-36 | ✅ **Confermata da Tid il 2026-12-31: il DB resta com'è.** «Conferma la vendita» è ammessa anche se il cliente non è sospeso | la conferma è un fatto dell'ordine, e un cliente può diventare sospeso dopo. Tid (2026-12-30): si spegne sull'ordine annullato e sulla bolla non più in bozza (R-8). ⚠️ Resta da confermare che il DB l'ammetta col cliente attivo; a video lì il pulsante non c'è (F-17) |
| P-37 | I motivi delle azioni stanno in viste dedicate, una riga per oggetto, e non nelle viste delle liste degli ordini e delle bolle | quelle liste sono del backend di oggi: la sessione DB non le riscrive, e il registro `config.azioni_riga` chiede una superficie che dipende dalla check |
| P-38 | Le tre liste dichiarano il perimetro per azienda e **non** il bollino «multi-emittente» | il bollino si accende a lista collaudata a video ([configurazione-liste](../../guide/configurazione-liste.md) §11.6). Le righe comuni a tutte le aziende hanno l'azienda vuota e la colonna `generale` |
| P-39 | La lista delle richieste mostra le sole righe dei carrelli **aperti**, e non filtra per stato: una riga tornata `PRONTA` resta visibile finché il cliente non conferma o non la toglie | l'operatore vede perché una richiesta non è più da decidere; lo storico delle risposte è sull'ordine |
| P-40 | `fornitura_indirizzo` di `fn_clienti_negozio` legge l'indirizzo di tipo `FORNITURA` del ruolo, non quello dell'istanza | è la sede da cui lo leggono i documenti |

**Una precisazione al §3.6.** La conferma rende non cancellabile l'indirizzo scelto solo quando è del ruolo cliente
(origine `RUOLO`): con origine `SOGGETTO` l'ordine tiene la sola fotografia, e l'indirizzo resta cancellabile. A carrello
aperto un indirizzo scelto e poi cancellato lascia il carrello senza consegna.

**Aperti, a Tid:** il prezzo di riga in un'unità diversa dalla base (§13.2, in fondo); P-23 (l'area `vendite` o un'area
del negozio: oggi il livello `TUTTO` sulle vendite dà anche `emetti_ordine`); P-30; P-36.

**Le richieste al team BE/FE nate in questo giro** (si aggiungono al §5.2):

1. **Il command `invia_conferme_negozio`**, con la sveglia. Per azienda, con l'utente tecnico del processo. Il giro:
   `shop.fn_invio_lavoro()` rende le righe da fare (`tipo` `CONFERMA` o `AVVISO`, `id`, azienda, cliente, destinatario,
   ordine, esito e prezzo dell'avviso, `tentativi`, `email_id` se una bozza è già legata). Per ogni riga: per la
   `CONFERMA` la stampa dell'ordine; poi la bozza, con `config.fn_email_bozza_da_documento` (conferma) o
   `config.fn_email_bozza_crea` (avviso), ambito `OPERATORE`; `shop.fn_invio_bozza(tipo, id, email_id)` **prima** della
   conferma; `config.fn_email_bozza_conferma(email_id)`; `shop.fn_invio_partito(tipo, id)`. Ogni errore:
   `shop.fn_invio_fallito(tipo, id, errore)`, che conta i tentativi e rende lo stato. Se `email_id` è già valorizzato il
   giro riparte dalla bozza, senza crearne un'altra. Per un'azienda senza utente tecnico la corsa chiude rossa (Q-15).
2. **I tre template** `NEGOZIO_CONFERMA_ORDINE`, `NEGOZIO_PREZZO_RISPOSTA`, `NEGOZIO_PREZZO_RIFIUTO`: il testo di seed è
   minimo, e i segnaposto vanno verificati contro il renderer.
3. **I testi delle chiavi** che il database emette: `shop.richieste_prezzo.azione_reason.*`,
   `shop.ordini.azione_reason.*`, `vendite.ordini.azione_reason.*`, `vendite.ddt.azione_reason.*`, e le 33 intestazioni di
   colonna delle tre liste (`shop.richieste_prezzo.col_*`, `shop.articoli_vendibili.col_*`, `shop.categorie.col_*`).
   ⚠️ Fino ad allora `scripts/check_i18n_keys.py` è rosso per le intestazioni, e lo sarà per le chiavi dei motivi dopo la
   doc rigenerata: è atteso.
4. **Le tre liste dell'operatore**: repository e pagine su `shop.richieste_prezzo`, `shop.articoli_vendibili`,
   `shop.categorie`. Le azioni della lista delle richieste leggono le sei colonne dei motivi dalla vista stessa.
5. **Le quattro viste delle azioni** per gli altri pulsanti: `shop.vw_ordini_conferma_mail_azioni` e
   `vendite.vw_ordini_vendita_azioni` nella lista e nel dettaglio dell'ordine, `vendite.vw_ddt_vendita_azioni` sulla
   bolla. Le colonne sono iscritte in `config.azioni_riga` (29 … 34).
6. **Le immagini**: l'upload col limite del parametro `articolo_immagine_upload_max_mb` e coi formati di
   `config.articoli_immagini_formati`; al database arriva la descrizione del file. `fn_togli_immagine_articolo` rende
   la chiave: il file si cancella dopo il commit.
7. **Lo stato di una riga per l'operatore** viene da `shop.fn_richiesta_prezzo_stato`, nella lista: il backend non lo
   ricalcola.

**Le guide**, tutte del 2026-12-29: nuova [negozio-area-clienti](../../guide/negozio-area-clienti.md), nell'indice di
`mkdocs.yml` e in `docs/it/readme.md`; aggiornate le dodici del §8 con esito «contraddetta» o «guida indietro» che
toccavano al giro DB 1; scritte le pagine `manual/` degli oggetti nuovi. Resta al giro BE/FE 1
[architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md).

### 13.5 La revisione prima dell'apply (`/verifica-db`) — 2026-12-29

Fatta in una sessione nuova, sul lavoro non committato. Niente del giro era applicato, né su `dbdev` né sullo scratch.

**Corretto** (tutti file non applicati):

| File | Difetto | Correzione |
| --- | --- | --- |
| `20_code/vendite/20261229-30` | `vendite.trgfn_ddt_guard_cliente_emissione` sollevava il codice letto dal motivo (`v_motivo ->> 'codice'`) e passava il numero della bolla a due frasi senza segnaposto. Il presidio `script/test-catalogo-messaggi-errore-completo` gli attribuiva tutti i codici di `script.fn_check_ddt_emittibile`: asserzione 5 rossa, diciannove righe | i due codici sono scritti nel trigger, uno per ramo, come in `trgfn_ddt_guard_causale_emissione`; nessun valore alla frase; `COMMENT` riallineato. Il comportamento non cambia |
| `20_code/shop/20261229-29` | i `COMMENT` di `shop.fn_richiesta_prezzo_rispondi` e `_rifiuta` attribuivano `E_SHOP_RIGA_NON_TROVATA` ed `E_SHOP_RICHIESTA_NON_APERTA` a `shop.fn_richiesta_prezzo_blocca`, che non giudica | li solleva il primo motivo di `shop.fn_check_richiesta_prezzo_decidibile` |

**Riprovato sullo scratch** dopo le correzioni, col lotto intero nell'ordine del migrate e i CSV simulati: i nove pgTAP
coi conteggi della tabella del §13.4; e dieci presidi trasversali, tutti verdi: `script/test-catalogo-messaggi-errore-completo`
(7), `dbops/test-storico-scope-policy-v1` (35), `dbops/test-stati-check-scrittori-v1` (17),
`dbops/test-vw-codici-errore-motivo-nominato` (10), `config/test-azioni-riga-registro-v1` (8),
`dbops/test-definer-senza-public-v1` (5), `dbops/test-security-definer-search-path-v1` (5),
`dbops/test-fk-index-policy-decisione-v1` (26), `dbops/test-processi-registro` (16),
`dbops/test-codice-errore-conforme-v1` (6).

**Censito, senza correzioni:** nessuna delle venti funzioni riservate è chiamata da una funzione `INVOKER` aperta
all'applicazione o da una vista; il trigger nuovo della bolla scatta solo verso lo stato di emissione, e i resi
(`fn_conferma_reso`, `fn_annulla_reso`) non lo attraversano; nessun pgTAP esistente emette una bolla a un cliente
sospeso o da verificare.

**Guide verificate, in più.** `scripts/guide_coinvolte.py` sui trentuno changeSet restituisce oggi cinquantuno guide:
quelle che il §8 non nomina entrano per oggetti che il giro legge soltanto (`script.fn_log_and_raise_error`,
`anagrafiche.soggetti`, `config.parameters`, `script.fn_get_contatto_default`…). Aperte dove parlano di ciò che il giro
cambia, sono **coerenti**: [contratto-guc-app](../../guide/contratto-guc-app.md) (i processi con l'utente tecnico
dell'azienda), [gestione-code-di-lavoro](../../guide/gestione-code-di-lavoro.md) (`dbops.vw_emittenti_non_serviti`),
[documenti-e-stampe](../../guide/documenti-e-stampe.md) (`config.formati_file`),
[gestione-dei-contatti](../../guide/gestione-dei-contatti.md) (il contatto predefinito come destinatario),
[storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md) (le colonne nuove di ordini e bolle entrano nello
storico JSONB senza altro).

**Un limite dichiarato.** `vendite.fn_ddt_vendita_confermata` è `INVOKER`: nel guard d'emissione gira dentro
`vendite.fn_cambia_stato_ddt` (`DEFINER`) e vede tutti gli ordini; nella capability e in `vendite.vw_ddt_vendita_azioni`
legge gli ordini che vede chi guarda. Su una bolla che evade ordini di due aziende, chi ne vede una sola può leggere
«confermata» una vendita che il guard poi ferma: il pulsante acceso e l'errore, mai l'emissione.

**Dopo l'apply (2026-12-30).** `shop/test-negozio-letture-e-prezzo-v1.sql` come applicazione dava 34/35: l'asserzione
34 aspettava `E_SCOPE_EMITTENTE` e riceveva `42501`. L'applicazione non ha `INSERT` su nessuna tabella di `pagamenti`:
il cliente che scrive da sé è fermato dal permesso di tabella, prima del guard. Lo scratch, da proprietario, non lo
vedeva. Il negozio non c'entra: era il test a guardare la strada sbagliata. L'asserzione ora prova le due strade del
caso 25 (G-12): la scrittura diretta, fermata dal permesso di tabella o dal guard secondo chi gira, e il verbo
`SECURITY DEFINER` `pagamenti.fn_apri_distinta`, dove il guard lascerebbe passare il cliente e lo ferma il livello
dell'area (`E_PERMESSO_NEGATO`). Verde 35/35 sia come applicazione sia da proprietario. La 35 (controprova
dell'operatore) distingue solo da proprietario: come applicazione è un presidio, e l'intestazione del test lo dice.

**Chiusura del giro (2026-12-30).** Tid ha lanciato gli altri otto pgTAP e i presidi trasversali come applicazione:
tutti verdi. La doc auto-generata è rigenerata e il giro è committato.

## 14. Giro BE/FE 1 — lo stato dei lavori

### 14.1 Le rotte del cliente — 2026-12-30

Dodici rotte sotto `/api/v1/portale/negozio/`, una per funzione `shop.fn_*` del cliente: contratto in
[api_negozio](../../backend/portale/manual/api_negozio.md). I 39 codici d'errore nuovi sono nel registro del backend, coi
loro ripieghi. Provate sul DB vero, dal catalogo all'ordine confermato, nella sessione di una veste `CLIENTE` e come
applicazione (`test_negozio_db`, 4 test), e senza DB (`test_negozio_views`, 7).

### 14.2 Gli schermi del cliente — 2026-12-30

In `frontend/src/portale/negozio/` (D-FE-1). Guardati in Chromium a 390 e 1360 px, nei due temi, con dati **finti**: non
ancora con un cliente vero, né su un telefono.

| # | Scelta fatta scrivendo | Perché |
| --- | --- | --- |
| F-1 | «Chiedi il prezzo» dal catalogo apre la scheda, e la richiesta parte da lì | dalla richiesta in poi la quantità è ferma (D-S1): dal catalogo sarebbe sempre uno |
| F-2 | Dal catalogo il «+» su un articolo già nel carrello tiene l'unità della riga | con quella del catalogo due scatole diventerebbero tre pezzi |
| F-3 | Le scritture del carrello vanno in fila, una alla volta | due tocchi veloci sono due quantità finali: in parallelo può vincere la prima |
| F-4 | Il catalogo si allunga con «Mostra altri», e ricerca e categoria stanno nell'indirizzo | si torna dalla scheda con gli stessi filtri |
| F-5 | Nella scheda e nel carrello la barra col gesto prende il posto della navigazione in basso; si torna indietro dalla freccia in alto (⚠️ dal 2026-12-30 dal link sopra il titolo, §14.12) | è il disegno approvato |
| F-6 | La fornitura scelta vale per la scheda del browser, e si dimentica all'uscita | due schede possono lavorare su due forniture |

### 14.3 Che cosa resta del giro

⚠️ **Superata il 2026-12-31 dal §18**: vetrina, categorie e immagini per il cliente sono scritte, e `test_ricerca_full_seed` è verde.

- le pagine dell'operatore: vetrina e categorie (dopo R-7; richiesta 4, due liste). ⚠️ Finché le liste `shop.articoli_vendibili` e `shop.categorie` non hanno
  una pagina, `core/tests/test_ricerca_full_seed` (test 3) resta **rosso**: sono ricercabili a catalogo dal giro DB 1, e nessun
  repository le cerca;
- le immagini per il cliente, dopo R-3; il censimento del §3.6 è fatto (§14.10). La richiesta 3, i testi delle chiavi, è fatta.

### 14.4 Il processo delle mail — 2026-12-30

Command `invia_conferme_negozio`, sveglia `zeroerp-conferme-negozio` ogni due minuti; come lavora è in
[api_negozio](../../backend/portale/manual/api_negozio.md). Provato sul DB vero con l'identità di un utente tecnico costruito
(`test_negozio_invio_db`, 5): la conferma col PDF allegato, il giro caduto fra bozza e conferma, la stampa riusata, il
cliente senza posta, i due avvisi. I tre template del seed vanno bene come sono.

| # | Scelta fatta scrivendo | Perché |
| --- | --- | --- |
| F-7 | La stampa di un tentativo precedente si riusa, se si può ancora spedire | un ordine non deve avere cinque PDF uguali perché la posta non era configurata |
| F-8 | Senza un indirizzo del cliente non si stampa e non nasce la bozza | una bozza senza destinatario resterebbe legata alla riga, e l'indirizzo aggiunto dopo non la raggiungerebbe |
| F-9 | La riga tolta dal cliente fra la lettura e il suo turno non è un errore | non c'è più niente da mandare |
| F-10 | La bozza nasce con ambito `OPERATORE`, in una costante sola | è P-30, da confermare da Tid |

⚠️ **Da fare a mano** su ogni host: `sudo backend/bin/install-timers.sh`, che installa la sveglia nuova. Sull'host di sviluppo è
fatto (Tid, 2026-12-30). La mail parte da `send_pending_emails` con l'account di posta dell'installazione: non è stata spedita nessuna mail vera.

### 14.5 Le richieste di prezzo — 2026-12-30

Pagina «Richieste di prezzo» nel menu Vendite, sulla lista 130: parte da quelle in attesa. Contratto in
[api_negozio_operatore](../../backend/shop/manual/api_negozio_operatore.md). Provata sul DB vero con la sessione di un
operatore (`test_negozio_richieste_prezzo_db`, 5) e nella vista (5).

| # | Scelta fatta scrivendo | Perché |
| --- | --- | --- |
| F-11 | Le rotte e la pagina stanno sotto le vendite, non in un dominio «negozio» | ⚠️ superata lo stesso giorno: dopo R-7 si spostano nell'area «Negozio» (§14.6) |
| F-12 | Senza l'azione «prezzo manuale» la lista si legge e i gesti non si vedono | come le domande d'iscrizione in consultazione |
| F-13 | «Fai ripartire l'avviso» compare solo sull'avviso fallito | sulle altre righe non è un gesto da spiegare |

### 14.6 L'area «Negozio» — decisa da Tid il 2026-12-30

Chiude P-23. Il motivo: col livello sulle vendite, chi cura la vetrina può anche emettere ordini, e i due lavori sono di
persone diverse.

| Nell'area Negozio | Resta dov'è |
| --- | --- |
| richieste di prezzo, vetrina, categorie, l'import (giro 2) | «conferma la vendita»: sull'ordine e sulla bolla |
| | immagini e testi: nella scheda dell'articolo, col livello sull'articolo |
| | l'interruttore del negozio: sull'utility dell'azienda |

L'ordine: il DB (R-7), poi il BE/FE sposta le rotte e la pagina delle richieste di prezzo e costruisce vetrina e categorie
già al loro posto. Nel frattempo si fanno i pezzi che non dipendono dall'area.

### 14.7 Immagini e testi dell'articolo — 2026-12-30

Il sotto-drawer «Immagini e testi» si apre dalla scheda dell'articolo e dal menu di riga della lista. Contratto in
[api_catalogo](../../backend/catalogo/manual/api_catalogo.md), §5-bis. Provato sul DB vero con uno storage temporaneo
(`test_articoli_contenuti_db`, 5) e nel componente (8), e guardato in Chromium con dati finti, largo e a 390 pixel. Chiude la richiesta 6 del §13.4 per
l'operatore: il cliente continua a vedere il segnaposto finché non c'è R-3.

| # | Scelta fatta scrivendo | Perché |
| --- | --- | --- |
| F-14 | Il file conservato ha lato massimo 1600 pixel, la miniatura 480 | il primo regge la scheda a tutto schermo, la seconda la griglia; non sono parametri, come per il soggetto (1024 e 256) |
| F-15 | Spostare un'immagine non cambia la principale | ordine e copertina sono due scelte |
| F-16 | L'ordine dei testi non si cambia dalla pagina: un testo nuovo va in coda | la rotta accetta `ordine`; un gesto si aggiunge se serve |

Il controllo del file e la miniatura sono ora building block, usati anche dall'immagine del soggetto (`immagini_conservate.py`,
`useImmagineProtetta`; ok di Tid sulla regola del 2).

### 14.8 I pulsanti su ordine e bolla — 2026-12-30

«Conferma la vendita» (ordine e bolla) e «Fai ripartire la conferma per mail» (ordine), nel menu di riga della lista e nel
drawer, coi segni in testata: cliente sospeso, vendita confermata (chi e quando), stato della mail. Chiude la richiesta 5 del
§13.4. Contratto in [api_ordini](../../backend/vendite/manual/api_ordini.md) e [api_ddt](../../backend/vendite/manual/api_ddt.md).
Provato sul DB vero (`test_vendita_azioni_db`, 5) e nel composable (6); il drawer dell'ordine è stato guardato in Chromium
con dati finti.

| # | Scelta fatta scrivendo | Perché |
| --- | --- | --- |
| F-17 | «Conferma la vendita» si vede solo col cliente sospeso e la vendita da confermare | a un cliente attivo la conferma non sblocca niente. Il DB l'ammette comunque (P-36) |
| F-18 | Sulla bolla nata da un ordine il pulsante si vede spento, col motivo | dice dove si conferma: sull'ordine |
| F-19 | Le colonne delle azioni non vanno nell'export | servono ai gesti |

⚠️ Oggi il DB ammette «conferma la vendita» in **qualunque stato**: il pulsante compare anche su un ordine annullato, o su una
bolla già emessa di un cliente sospeso dopo, dove non sblocca niente. Tid ha deciso lo stesso giorno che lì si spegne: lo fa la
funzione di controllo del DB (R-8), e il frontend non aggiunge una regola sua.

### 14.9 L'interruttore del negozio — 2026-12-30

«Negozio» è una colonna di «Gestisci utilities» dell'azienda, accanto ad «Aperta all'iscrizione»: la accende il
SUPER_ADMIN, nella modifica di riga (`aperta_negozio`). Vale anche per un'utility che chiede il PDP (G-10). Contratto in
[api_emittenti_fiscali](../../backend/anagrafiche/manual/api_emittenti_fiscali.md). Provato sul DB vero
(`test_emittente_utility_gestita_db`, caso 9) e nel tab (caso 7).

### 14.10 Il censimento del §3.6, lato BE/FE — 2026-12-30

Cercati nel codice di `backend/apps` e `frontend/src` i lettori delle quattro proprietà del §3.6.

| Proprietà | Lettori trovati | Esito |
| --- | --- | --- |
| l'autore di un ordine è un operatore | nessuno. `vendite.vw_ordini_lista` porta `user_insert` e `user_update`, ma nessuna colonna di lista, filtro o schermo li mostra | niente da correggere. La colonna «Canale» mostrava il codice (`SHOP`): ora dice «Negozio», «Operatore», «Portale» |
| chi ha portato l'ordine a `CONFERMATO` è un operatore | `ordini_service.conferma`, che chiude lo step della pratica | coerente: gira solo dall'emissione dell'operatore, e un ordine del negozio non nasce da una pratica |
| un ordine confermato ha il suo PDF | «Documenti PDF», nel drawer e nella lista: apriva un elenco vuoto, senza un modo di produrre la stampa | **corretto**: «Genera il PDF» a elenco vuoto. Ristampa e invio per mail partono da una stampa che c'è, quindi reggono |
| l'autore di una mail è un operatore | il segnaposto `{{operatore}}`; «Solo le mie»; il cambio d'ambito della bozza, del solo autore; la scheda «Email» del documento | i primi tre coerenti: `{{operatore}}` lo riempie solo la mail scritta da una persona, e i tre template del negozio non lo usano. La quarta no, qui sotto |

⚠️ **La mail del negozio non si vede nella scheda «Email» dell'ordine**, per chi non è SUPER_ADMIN e non ha
`consulta_email_tutte`: con l'ambito `OPERATORE` una mail la vede il suo autore, che qui è l'utente tecnico. L'operatore ne
legge comunque lo stato sull'ordine (§14.8), non il testo. È una conseguenza di P-30, e si decide con lei.

Lato DB non nasce una richiesta: le funzioni che leggono `documenti.documenti_generati` partono da una stampa, nessuna la
pretende da un ordine confermato. ⚠️ Letto dalla doc generata, non dal database.

### 14.11 La revisione del giro (`/verifica`) — 2026-12-30

Corretti. Ognuno ha un test, o un presidio che c'era già, rosso sul codice di prima e verde adesso:

| Dove | Difetto |
| --- | --- |
| carrello del cliente | la quantità scritta a mano non scendeva sotto uno: mezzo chilo tornava com'era, senza un messaggio |
| quantità scritta a mano | «1.500» valeva uno e mezzo; ora il punto delle migliaia si riconosce, e «0.125» resta un ottavo |
| «+» del catalogo | col carrello non letto (errore di rete) riportava a uno una riga che ne aveva di più: ora prima lo legge |
| scheda dell'articolo | a pagina ricaricata partiva da uno anche se nel carrello ce n'erano cinque, e «Aggiorna» li avrebbe scritti |
| ricerca del catalogo, indirizzi di consegna, immagini e testi | una lettura non riuscita lasciava gli articoli del filtro di prima, nessun modo di riprovare, o «nessuna immagine» |
| quantità del cliente, prezzo dell'operatore | oltre la misura della colonna uscivano come 500; ora 400 col campo |
| «Fai ripartire la conferma per mail» | non guardava il livello sull'oggetto **ordine**, solo l'area: presidio `test_catalogo_oggetti_rotte` rosso |
| le dodici rotte del cliente | fuori dal registro delle view senza catena dei permessi: presidio `test_skip_area_check_registro` rosso |
| `test_negozio_db` | apriva il contesto dell'operatore per la sessione e non per la transazione: presidio `test_contesto_test_db_transazionale` rosso |
| avviso della risposta al prezzo | la quantità usciva «2,50» invece di «2,5» |

Il tetto di quantità e prezzo sta nel building block dei decimali (ok Tid, 2026-12-30): `max_value` in `PayloadValidator`, col
limite della colonna in `NUMERIC_18_6_MAX`. Lo passano il negozio e le richieste di prezzo. ⚠️ Gli altri chiamanti non lo
passano ancora: lì un numero oltre la colonna resta un 500.

**Guide verificate** (2026-12-30): `negozio-area-clienti` **guida indietro** (§6.3 non diceva di «Genera il PDF»), aggiornata;
`gestione-ordini`, `gestione-ddt`, `emittenti-fiscali`, `documenti-e-stampe`, `gestione-mail`, `architettura-multi-face-auth`
coerenti sui punti che il giro tocca. Le altre che lo script restituisce entrano per i codici d'errore e gli oggetti che il
giro legge soltanto: non aperte.

### 14.12 Il profilo e la barra in alto — 2026-12-30

Decisioni di Tid, guardando le pagine:

- **In alto c'è il solo benvenuto**, non più «Stai ordinando per». Chi ha più forniture ci legge anche quella scelta, e da
  lì la cambia: catalogo, prezzi e carrello sono i suoi.
- **Al posto delle iniziali c'è il logo del cliente**, se ce n'è uno (per una persona, la sua foto): è l'immagine del
  soggetto che c'è già, dalla rotta `immagine-propria/`. Il cliente la vede e non la cambia: la carica un operatore dalla
  scheda del soggetto.
- **A sinistra c'è il logo dell'azienda che vende**, non più quello di ZeroERP; senza logo il suo nome. Rotte nuove
  `portale/azienda/` e `portale/azienda/logo/` ([api_azienda](../../backend/portale/manual/api_azienda.md)); il DB non cambia.
- **Il vetro delle barre è vetro** (a Tid sembrava poco «liquid glass»): più trasparente, con la luce sui bordi, la voce
  attiva come lente e uno sfondo di colore tenue e fermo dietro la pagina. Tutto nei token `--app-clienti-vetro-*`,
  `-lente-*`, `-sfondo`. Guardato in Chromium a 390 e 1280 px, nei due temi; resta la prova su un telefono (D-FE-6).
- **Il ritorno alla pagina di sopra sta nella pagina**, prima del titolo, a ogni larghezza e col nome di dove porta
  («← Ordini»): `TornaIndietro`, da `meta.indietro` della rotta. La barra in alto non cambia più forma sul telefono. Chi
  torna al catalogo ritrova ricerca e categoria. Ce l'hanno anche profilo ed elenco degli ordini; il marchio in alto
  porta al catalogo. Il fornitore, che non ha un catalogo, non ha nessuno dei due.
- **Il profilo** perde username, ruolo e la scheda «Accessi»: chi lo legge è già entrato. Restano il nome e l'email.
- **Le tue forniture**, una scheda per fornitura con la consegna abituale (che il cliente cambia) e la fatturazione (in
  sola lettura): aspetta R-11 (§9).

**Q-19: dove si tiene la consegna abituale che il cliente sceglie?** ✅ Tid, 2026-12-30: **(a)**.

| Strada | Che cosa succede |
| --- | --- |
| **(a) un riferimento sulla fornitura** all'indirizzo scelto, come fa già il carrello con le sue due colonne. Senza una scelta vale lo slot `CON` di sempre | nessun indirizzo cambia. Vale per gli ordini del negozio: quelli scritti da un operatore continuano a risolvere `CON` dall'anagrafica |
| (b) il verbo copia l'indirizzo scelto nel tipo `CON` della fornitura | vale per ogni documento, ma riscrive l'anagrafica: il `CON` di prima si perde (ce n'è uno solo per fornitura e tipo), e vale per tutte le utility della stessa istanza. ⚠️ Per chi ha i soli indirizzi del soggetto, il primo indirizzo scritto sul ruolo fa sparire gli altri dall'elenco (`shop.fn_indirizzi_consegna_candidati`) |

**L'ordine del negozio si riconosce, lato operatore** (Tid, 2026-12-30): il segno «Negozio» nella testata dell'ordine, e il
filtro per canale nella lista e nell'export. La colonna già accesa per tutti è R-12 (§9).

**Guide:** Il negozio dell'area clienti (§5.2) e Gestione degli indirizzi («la consegna la sceglie il cliente») sono
coerenti con ciò che è costruito; si aggiornano con R-11. Dalla revisione (`/verifica`, 2026-12-30): Gestione ordini era
**indietro** (§2.4 e §11 non dicevano del segno «Negozio» né del filtro per canale), aggiornata; Soggetti e ruoli
anagrafici («L'immagine del soggetto»: il cliente vede la propria e il logo dell'azienda da cui entra) è **coerente** con
le due rotte `portale/azienda/`.

## 15. Il giro di ritorno della vendita (DB) — 2026-12-30

### 15.1 Che cosa è scritto

| File | Richiesta | Che cosa fa |
| --- | --- | --- |
| `20_code/shop/20261230-01` | R-7 | il guard di scrittura chiede l'area `shop`; rispondere, rifiutare e far ripartire l'avviso chiedono l'azione `rispondi_prezzo_negozio` |
| `20_code/dbops/20261230-02` | R-7 | la fixture del negozio dà all'operatore `TUTTO` su `shop`, e gli lascia le vendite |
| `20_code/shop/20261230-03` | R-3 | `shop.fn_immagine(p_cliente_id, p_immagine_id)` |
| `20_code/shop/20261230-04` | R-4, R-5 | `passo` in `fn_catalogo` e su ogni riga di `fn_carrello`; `importo_con_iva` sulla riga |
| `20_code/vendite/20261230-05` | R-8 | i motivi `ORDINE_ANNULLATO` e `DDT_NON_IN_BOZZA` |
| `20_code/shop/20261230-06` | R-9 | il destinatario: il primo predefinito con un'email |
| `80_data/changelog/20261230-07` | R-7 | la copia una tantum dei permessi |

Nei CSV: l'area 15 (`shop`, «Negozio»), l'azione 50 (`rispondi_prezzo_negozio`), i codici `E_ORDINE_VENDITA_ORDINE_ANNULLATO` e
`E_DDT_VENDITA_NON_IN_BOZZA` coi messaggi 1829 e 1830, la tolleranza di `invia_conferme_negozio`.

### 15.2 Le tre decisioni su R-7 (Tid, 2026-12-30)

| Punto | Decisione |
| --- | --- |
| Le richieste di prezzo | **un'azione dell'area Negozio**, `rispondi_prezzo_negozio`. R-7 lasciava `prezzo_override_manuale`, che ha il tetto sull'area vendite: chi ha il solo negozio avrebbe visto la pagina senza poter rispondere |
| Le eccezioni dei singoli utenti | si **copiano** come i profili, con la loro validità |
| Il profilo del portale | **non** prende l'area: il cliente passa dalle funzioni `shop.fn_*` |

La copia vale una volta: da lì i permessi del negozio e delle vendite vivono separati. Un profilo spento non si copia.

**Il censimento di R-7 (4):** nessun'altra funzione lega lo schema `shop` all'area `vendite`. `script.fn_area_di_oggetto` rende l'`app_label`, e
`config.area_model_overrides` non ha voci del negozio.

### 15.3 Le prove, e che cosa resta

Sullo scratch, da proprietario, in transazione annullata, coi CSV simulati:

- `shop/test-negozio-area-propria-v1` (7) e `shop/test-negozio-immagine-passo-importo-v1` (11), nuovi: verdi;
- `test-negozio-freno-bolla-v1`, casi 20-22, e `test-negozio-invio-mail-v1`, casi 31-35: verdi, provati **senza il tratto in cui il cliente
  conferma l'ordine**, che da proprietario si ferma anche nella versione di prima. Senza le modifiche i casi 20-22, 32 e 33 sono rossi;
- la copia dei permessi, su profili e utenti costruiti: cinque controlli verdi, e lanciata due volte non cambia niente;
- andata e ritorno: corpi, commenti e privilegi tornano identici;
- una sessantina di pgTAP vicini: nessun rosso nuovo; i guardrail statici verdi.

**Dopo l'apply (Tid, 2026-12-30):** i changeSet e i CSV sono sul database, i pgTAP sono verdi, la doc auto-generata è rigenerata. Resta il database costruito
da zero, che lo prova la CI.

### 15.4 Richiesta al team BE/FE

⚠️ **Due test del backend diventano rossi col DB nuovo**, finché non si fa il punto 1: `test_negozio_richieste_prezzo_db` e
`test_negozio_invio_db` concedono `prezzo_override_manuale`, e i verbi ora chiedono l'altra azione. Le due metà vanno unite vicine.
Nell'applicazione non si ferma nessuno: chi aveva la vecchia azione ha anche la nuova.

1. **Richieste di prezzo**: azione `rispondi_prezzo_negozio` e area `shop`.
   - Backend: `apps/vendite/api/views_negozio_richieste_prezzo.py` (le quattro rotte: `area_funzionale`, e `post_permission` con una
     costante sua). ⛔ `AZIONE_OVERRIDE_PREZZO` non cambia valore: la usa anche il gate dei prezzi dei documenti
     (`_pricing_gate_helpers.py`).
   - Test: `apps/vendite/tests/db/test_negozio_richieste_prezzo_db.py`, `apps/portale/tests/db/test_negozio_invio_db.py`.
   - Frontend: `vendite/views/NegozioRichiestePrezzoView.vue`, che legge `PRICING_ACTIONS.OVERRIDE` (`vendite/constants.js`: serve
     una voce nuova, quella resta per i documenti); il suo spec; `router/index.js` (`meta.domain`) e `core/navigation.js`.
   - «Fai ripartire la conferma per mail»: `ApiOrdineRipartiConfermaMail` in `apps/vendite/api/views_ordini.py`. Il verbo chiede
     `TUTTO` su `shop`; il commento e l'area della view dicono ancora vendite.
   - Doc: `docs/it/backend/vendite/manual/api_negozio_operatore.md` (contesto e tabella delle rotte) e `api_ordini.md` («Fai ripartire»).
2. **Vetrina e categorie**, sotto l'area `shop`. Con le pagine torna verde `test_ricerca_full_seed`.
3. **L'immagine per il cliente:** `SELECT storage_key, mime_type, sha256 FROM shop.fn_immagine(cliente, immagine)`. Un'immagine che non c'è, o di un
   articolo che il cliente non vede: `E_ARTICOLO_IMMAGINE_NON_TROVATA`, già a catalogo.
4. **`passo`** è l'ultima colonna di `fn_catalogo` e una chiave della riga del carrello; può essere vuoto. **`importo_con_iva`** è sulla riga; la somma
   delle righe può scostarsi di qualche centesimo da `totale_con_iva`, che resta il numero da mostrare come totale.
5. **I due codici nuovi** in `error_policies_generated.py` e nel ripiego, e le chiavi `vendite.ordini.azione_reason.ordine_annullato` e
   `vendite.ddt.azione_reason.ddt_non_in_bozza`: `check-i18n-keys` diventa rosso quando si rigenera la doc, finché non ci sono. Nella doc, i
   rifiuti di «Conferma la vendita» in `api_ordini.md` e `api_ddt.md`.
6. **Altri lettori** da censire: chi nel backend o nel frontend decide l'accesso al negozio guardando l'area `vendite` o `prezzo_override_manuale`.

**Guide verificate** (2026-12-30): `negozio-area-clienti`, `gestione-ordini` §9.2, `gestione-ddt` §9 e `gestione-dei-contatti` **guida indietro**,
aggiornate; `architettura-permessi-e-autorizzazioni` **guida indietro** (§2.1 e §2.3, l'area e l'azione nuove), aggiornata nella revisione con le
pagine `manual/` di `config.aree_funzionali` e `config.azioni_processo`; `processi-automatici-classe-e-identita`, `gestione-mail` e
`modello-documento-di-vendita` **coerenti**.

### 15.5 La revisione prima dell'apply (`/verifica-db`) — 2026-12-30

Nessun difetto nei corpi: ognuno parte dalla versione viva, e i rollback la rendono identica. Corretti: il `COMMENT` di
`shop.fn_carrello_componi` (`importo_con_iva` è vuoto anche senza aliquota) e quello di `shop.fn_unita_vendita` (chi la legge), nel
`20261230-04`; il pgTAP dell'importo, che con una riga da 285,00 non distingueva l'imposta sull'arrotondato da quella sull'importo pieno, ha un
caso a 1,145 (rosso con l'imposta sull'importo pieno); le pagine dell'area e dell'azione; l'elenco dei file del §15.4. Provata in più la copia di un'eccezione utente scaduta: resta
scaduta.

## 16. La verifica di R-10 … R-14 (DB) — 2026-12-30

Letta sul catalogo di dbdev, sulla doc auto-generata e sulle guide. Nessun changeSet è scritto.

### 16.1 L'esito

| # | Esito | Che cosa manca alla richiesta |
| --- | --- | --- |
| R-10 | **Confermata.** `vendite.fn_provenienza_prezzo_coerente('CONTRATTO_AGGIUNTA', 10, NULL, NULL)` rende falso, con `CONTRATTO_OVERRIDE` vero. È l'unica origine del risolutore fuori dall'elenco. Basta il corpo di `vendite.fn_origine_prezzo_ammessa`: i `CHECK` e `fn_upsert_commessa_attivita` la chiamano. Il 500 dalla rotta non è stato riprodotto | L'elenco delle origini è scritto anche nelle guide Gestione commesse, Fatturazione e Gestione preventivi, oltre a Gestione listini (in più punti). Il pgTAP conta «sette valori»: diventano otto |
| R-12 | **Confermata.** La colonna 116 manca dal preset 7. Il preset è una riga di seed intatta su dbdev, quindi il CSV la scrive; dove un'installazione l'ha personalizzato non la scrive, ed è voluto. Ordine 95 | `ui/test-lista-ordini-seed`, caso 10: le colonne visibili passano da 13 a 14 |
| R-13 | **Confermata.** Le due date in coda, facoltative: la chiamata di oggi, con due argomenti, continua a funzionare | La firma vecchia è nominata in `shop/test-negozio-postura-v1`. BE: le date vanno anche nel conteggio di ripiego di `NegozioRepository.list_ordini`, o il totale di una pagina oltre l'ultima ignora il periodo |
| R-11 | **Fondata, da completare** | Tre punti, qui sotto |
| R-14 | **Fondata, da completare** | Due punti, qui sotto |

**R-11.**

1. **La consegna risolta può non essere fra quelle che il cliente può scegliere.** `script.fn_trova_indirizzo` cerca `CON` anche sul soggetto;
   `shop.fn_indirizzi_consegna_candidati` dà gli indirizzi del soggetto solo se il ruolo non ne ha **nessuno**. Un cliente con la fatturazione sul ruolo
   e la consegna sul soggetto avrebbe un carrello già compilato che la conferma rifiuta (`E_SHOP_CONSEGNA_MANCANTE`). Il caso esiste su dbdev
   (2026-12-30). Correzione: l'indirizzo risolto entra sempre fra i candidati, che restano la sede unica.
   ⚠️ `fn_resolve_indirizzo_slot` non rende l'id di un indirizzo del soggetto: lo rende `fn_trova_indirizzo`.
2. **A negozio chiuso** `shop.fn_indirizzi_consegna` risponde `E_SHOP_NEGOZIO_CHIUSO`: il profilo non può usarla così com'è (Q-21).
3. **Dove sta il riferimento** (Q-20).

**R-14.**

1. **«Mai una bozza» non basta per la fattura.** Finché non è inviata allo SDI il suo numero si può liberare, e il PDF non esce dall'azienda (guida
   Documenti e stampe; `script.fn_motivo_stampa_non_spedibile`). La stessa funzione esclude le stampe superate (Q-22).
2. **La mail della fattura è un lavoro a parte.** La sessione del cliente non può creare una bozza (`config.fn_email_guard_autore`), e il processo
   del negozio lavora sullo stato del carrello, che una fattura non ha: serve dove registrare la richiesta (Q-23).

### 16.2 Le domande a Tid ✅ decise il 2026-12-30: valgono le proposte

| # | Domanda | Decisione (era la proposta) |
| --- | --- | --- |
| Q-20 | Il riferimento alla consegna abituale: due colonne su `anagrafiche.clienti`, o una tabella di `shop` con una riga per fornitura? | **La tabella in `shop`.** Precisa Q-19 (a), non la cambia. Un `UPDATE` su `clienti` fa scattare i controlli dell'operatore (al commit la chiave unica della fornitura) e scrive lo storico: il cliente potrebbe leggere un errore che non riguarda il suo gesto |
| Q-21 | A negozio chiuso il cliente può cambiare la consegna abituale? | **No, la vede soltanto**: vale per i soli ordini del negozio, quindi il cambio non avrebbe effetto |
| Q-22 | Il PDF di una fattura non ancora inviata allo SDI? | **Non si scarica**, con lo stesso motivo della mail |
| Q-23 | La mail della fattura chiesta dal cliente entra in questo giro? | **No**: va con le letture delle fatture, R-F2 e R-F3 dell'[analisi](analisi-modello-area-clienti.md) §11.1. Qui si fa lo scarico, per ordine e fattura |

**Guide verificate** (2026-12-30): `gestione-listini`, `gestione-commesse`, `fatturazione` e `gestione-preventivi` **guida indietro** (R-10);
`gestione-degli-indirizzi` e `negozio-area-clienti` da aggiornare con R-11; `documenti-e-stampe` **contraddetta** da R-14 com'è scritta,
**coerente** con la proposta di Q-22; `configurazione-liste` **coerente**.

## 17. Il secondo giro di ritorno della vendita (DB) — 2026-12-30

### 17.1 Che cosa è scritto

| File | Richiesta | Che cosa fa |
| --- | --- | --- |
| `20_code/vendite/20261230-08` | R-10 | `CONTRATTO_AGGIUNTA` nell'elenco unico delle origini del prezzo |
| `00_schema/shop/20261230-09` | R-11 | `shop.consegne_abituali`, con la row level security |
| `20_code/shop/20261230-10` | R-11 | i candidati con l'indirizzo risolto; `fn_consegna_abituale`; il carrello che nasce con la consegna; `fn_forniture`; `fn_consegna_abituale_scegli` |
| `20_code/shop/20261230-11` | R-13 | `shop.fn_ordini` con `p_dal` e `p_al` |
| `20_code/shop/20261230-12` | R-14 | `fn_stampa_scaricabile` (per sorgente e tipo di output, §17.8), `fn_ordine_pdf`, `fn_fattura_pdf`; `pdf_disponibile` e `pdf_motivo_key` nel dettaglio dell'ordine; il `COMMENT` di `script.fn_motivo_stampa_non_spedibile` |
| `90_end/20261230-13` | R-11, R-14 | la postura: tabella in sola lettura per l'app, quattro funzioni interne riservate; i trigger generati della tabella nuova |
| `20_code/dbops/20261230-14` | R-14 | la fixture `dbops.fn_pgtap_crea_stampa` prende il tipo di output, facoltativo (§17.8) |

Nei CSV: il codice `E_SHOP_PDF_NON_DISPONIBILE` col messaggio 1831 (R-14); la colonna 116 «Canale» nel preset 7, ordine 95 (R-12).
Le due sedi gemelle della postura: il loop `ci_apply/20260205-41` e `scripts/sql/provision_zeroerp.sql`.

pgTAP nuovi: `shop/test-negozio-consegna-abituale-v1` (21: i casi 20 e 21, il perimetro della tabella, sono del §17.7), `shop/test-negozio-pdf-e-periodo-v1` (25: i casi 23-25, il tipo della stampa, sono del §17.8). Adeguati:
`shop/test-negozio-carrello-e-conferma-v1` (caso 2 riscritto, 37-39 nuovi), `shop/test-negozio-postura-v1` (37-40 nuovi, la firma di
`fn_ordini`), `vendite/test-provenienza-prezzo-riga-documento-v1` (1 e 17 allargati, 18-19 nuovi), `ui/test-lista-ordini-seed` (10).

Documenti: la pagina `manual/` nuova `shop/consegne_abituali`, quella di `shop/carrelli`, e le guide del §17.6.

### 17.2 Le scelte fatte scrivendo

| # | Scelta | Perché |
| --- | --- | --- |
| P-40 | I candidati della consegna guadagnano la colonna `risolta`, e l'indirizzo risolto si riconosce chiedendolo a `script.fn_resolve_indirizzo_slot`. Per un indirizzo del soggetto la riga si riconosce dalla fotografia | la regola dello slot (consegna, poi fatturazione) resta in una sede sola. Due indirizzi del soggetto identici risultano tutti e due risolti: vale il primo |
| P-41 | Il ruolo cliente, con la configurazione di oggi, non ammette un indirizzo di consegna suo: la consegna di un cliente sta sul soggetto, oppure ripiega sulla fatturazione del ruolo | letto sullo scratch scrivendo il pgTAP. Il caso «fatturazione sul ruolo, consegna sul soggetto» è quindi la strada normale, non un'eccezione |
| P-42 | Cambiare la consegna abituale non tocca il carrello già aperto | R-11 dice «il carrello nuovo nasce con»: quello aperto ha già una scelta del cliente |
| P-43 | `shop.fn_forniture` rende ogni cliente del perimetro, cessati compresi, con `consegna_modificabile` | R-11 chiede le forniture «anche a negozio chiuso». Se i cessati non si vogliono a video, il filtro è del BE/FE o una riga in più qui |
| P-44 | Un solo codice per «il PDF non c'è», `E_SHOP_PDF_NON_DISPONIBILE`, senza dire perché | al cliente non serve sapere se manca la stampa o l'invio allo SDI |
| P-45 | Con due stampe valide vale l'ultima; se l'ultima è superata vale quella di prima | «l'ultimo PDF valido» di R-14 |
| P-46 | La tabella nuova non ha lucchetti di colonna né storico | la scrive un verbo solo, ed è una preferenza |

### 17.3 Garanzie allentate

| Oggetto | Che cosa i lettori davano per scontato | Lettori lato DB |
| --- | --- | --- |
| `shop.fn_carrello_aperto_blocca` | «un carrello appena nato non ha una consegna» | `fn_carrello_componi` e `fn_carrello_conferma` leggono le due colonne: non ne dipendono. Il pgTAP `test-negozio-carrello-e-conferma-v1`, caso 2, ne dipendeva: riscritto |
| `shop.fn_indirizzi_consegna_candidati` | «i candidati hanno tutti la stessa origine» (o del ruolo, o del soggetto) | `fn_indirizzi_consegna`, `fn_carrello_consegna`, `fn_carrello_componi`, `fn_carrello_conferma`: confrontano origine e id riga per riga, non ne dipendono |
| `vendite.fn_origine_prezzo_ammessa` | «l'origine di una riga è una delle sette» | nessuna funzione del database decide su un elenco suo: le cinque che nominano le origini sono il resolver, l'elenco e chi lo chiama (catalogo di dbdev, 2026-12-30) |

Il censimento applicativo è il punto 7 del §17.5.

### 17.4 Le prove, e che cosa resta

Sullo scratch, da proprietario, in transazione annullata, col seed dei tre CSV simulato:

- l'estratto dei sei changeSet gira per intero; andata e ritorno: definizioni, commenti, privilegi, tabelle, policy e trigger dello schema
  `shop` tornano identici;
- i due pgTAP nuovi: verdi (19 e 22). I tre adeguati che non passano dalla conferma: verdi, e rossi senza le modifiche;
- 224 pgTAP vicini (tutto `dbops`, `shop`, i presidi dei codici, i lettori di `origine_prezzo` e degli indirizzi): nessun rosso nuovo;
- i guardrail statici: verdi.

⚠️ **Non provato qui: la conferma del carrello.** Da proprietario il guard del perimetro non riconosce la veste del cliente, e la conferma
si ferma anche nella versione di prima. Dei casi 37-39 di `test-negozio-carrello-e-conferma-v1` è provata la fixture fino alla soglia:
la riga `PRONTA` a 14,00 con origine `CONTRATTO_AGGIUNTA`, e il carrello nato con la consegna del soggetto. Che la riga con quella origine
passi il `CHECK` lo prova `test-provenienza-prezzo-riga-documento-v1`, caso 19. La conferma intera la prova il runner, dopo l'apply.

**A Tid, nell'ordine (✅ tutto fatto, §17.9, tranne la riprova a video):** ✅ `/verifica-db` (§17.7) e le sue tre decisioni (§17.8); l'apply (sette changeSet, `-08` … `-14`); `make db-ci-apply`, o in alternativa aspettare il giro serale (il
changeSet `-13` monta già i trigger della tabella nuova); i pgTAP di `shop`, `vendite/test-provenienza-prezzo-riga-documento-v1` e
`ui/test-lista-ordini-seed` come applicazione; la doc rigenerata. Poi la riprova del carrello con l'articolo in AGGIUNTA, che è il caso da cui
R-10 è nata.

### 17.5 Richiesta al team BE/FE

1. **R-13, il periodo.** `shop.fn_ordini(limite, salta, dal, al)`: le due date sono facoltative. In `apps/portale/db/negozio_repository.py`
   vanno passate **anche al conteggio di ripiego** di `list_ordini` (`fn_ordini(1, 0, dal, al)`), o il totale di una pagina oltre l'ultima ignora
   il periodo.
2. **R-11, le forniture.** `SELECT * FROM shop.fn_forniture()`: una riga per fornitura, con `consegna_origine`, `consegna_indirizzo_id`,
   `consegna_indirizzo`, `consegna_scelta`, `consegna_modificabile`, `fatturazione_indirizzo`. La consegna può essere vuota. Il pulsante «cambia»
   si accende con `consegna_modificabile`; l'elenco fra cui scegliere è `shop.fn_indirizzi_consegna(cliente)`, che c'è già.
3. **R-11, il verbo.** `SELECT * FROM shop.fn_consegna_abituale_scegli(cliente, origine, indirizzo_id)`: rende la fornitura riletta. Errori:
   `E_CLIENTE_NON_TROVATO`, `E_SHOP_NEGOZIO_CHIUSO`, `E_SHOP_INDIRIZZO_NON_AMMESSO`, già a catalogo.
4. **R-11, il carrello.** Nasce con la consegna già scelta: lo schermo non deve più chiederla prima della conferma, la mostra e la lascia
   cambiare. Resta possibile un carrello senza consegna (anagrafica senza indirizzi di consegna, indirizzo cancellato).
5. **R-14, il PDF.** `SELECT * FROM shop.fn_ordine_pdf(ordine)` e `shop.fn_fattura_pdf(fattura)`: `storage_key`, `file_name`, `mime_type`,
   `sha256`. Nel dettaglio dell'ordine (`fn_ordine`, e la risposta della conferma) ci sono `pdf_disponibile` e `pdf_motivo_key`: il pulsante si
   spegne da lì. Codice nuovo `E_SHOP_PDF_NON_DISPONIBILE` in `error_policies_generated.py` e nel ripiego; chiave nuova
   `shop.documenti.pdf_reason.non_disponibile`. ⛔ La rotta non produce la stampa. Per le fatture il flag arriverà con le loro letture (R-F2).
6. **R-12.** Niente da fare: la colonna «Canale» compare nella vista standard dopo l'apply. Un preset personalizzato da un'installazione non
   cambia.
7. **Da censire:** chi nel frontend conta su un carrello appena nato **senza** consegna, o su candidati **tutti della stessa origine** (§17.3);
   chi elenca a mano le origini del prezzo (`CONTRATTO_AGGIUNTA` è in `core/utils/severity.js`; il commento di `origine_prezzo` in
   `apps/vendite/db/commesse_repository.py` ne nomina cinque).

Doc del backend da aggiornare: `docs/it/backend/portale/manual/`, le pagine del negozio (ordini per periodo, profilo, PDF).

### 17.6 Guide verificate — 2026-12-30

`gestione-listini`, `gestione-commesse`, `fatturazione` e `gestione-preventivi` **guida indietro** (l'elenco delle origini), aggiornate;
`negozio-area-clienti` e `gestione-degli-indirizzi` **guida indietro** (consegna abituale, candidati, periodo, PDF), aggiornate;
`documenti-e-stampe` **guida indietro** (il cliente scarica con la regola della mail), aggiornata; `gestione-ordini` **guida indietro** (la
colonna «Canale» nella vista standard), aggiornata; `gestione-contratti`, `configurazione-liste` e `modello-documento-di-vendita` **coerenti**.

### 17.7 La revisione prima dell'apply (`/verifica-db`) — 2026-12-30

Nessun difetto nei sei changeSet, che non sono applicati né su dbdev né sullo scratch (`databasechangelog`, 2026-12-30). I corpi riscritti
partono dalla versione viva e i blocchi di rollback la rendono identica, col suo `COMMENT`. I lettori di
`shop.fn_indirizzi_consegna_candidati` nominano le colonne; nessuna fase successiva nomina per firma `shop.fn_ordini`.

Corretto:

- **il perimetro di `shop.consegne_abituali` non aveva un caso suo.** `test-negozio-consegna-abituale-v1` leggeva la tabella dal solo
  operatore dell'azienda del cliente. Casi 20 e 21: l'operatore di un'altra azienda non vede la scelta, e il cliente dalla tabella non
  legge niente. Da proprietario la policy non si applica, quindi nella prova sono rossi per costruzione: verdi con
  `FORCE ROW LEVEL SECURITY` sulla tabella e su `anagrafiche.clienti`, messo in una copia del test prima dei due casi;
- **sette pagine `manual/` di `vendite` elencavano le origini del prezzo a mano**, ferme a cinque valori (`commesse_attivita`,
  `attivita_fatturabili`, e i componenti di contratti, preventivi, ordini, DDT e offerte): ora rimandano all'elenco unico;
- la pagina `manual/` di `script.fn_motivo_stampa_non_spedibile` nomina il lettore nuovo, lo scarico del cliente.

Riprovato sullo scratch con il seed dei tre CSV simulato: l'estratto per intero; i due pgTAP nuovi (21 con la policy forzata, 22); postura
40, provenienza 19, lista ordini 17; i presidi dello storico, del perimetro scoperto, del proprietario, dei messaggi, delle `DEFINER` e
degli indici delle chiavi esterne. I guardrail statici dei changeSet e dei pgTAP: verdi. La conferma del carrello resta non provata da
proprietario (§17.4).

**Da decidere, Tid** (decise il 2026-12-30: §17.8):

1. **Quale stampa scarica il cliente, se un documento ne ha di più tipi.** `shop.fn_stampa_scaricabile` prende l'ultima stampa valida
   della sorgente, di qualunque `tipo_documento_output_id`. Col seed ogni sorgente ha un solo tipo di output, ma lo schema ne ammette
   più d'uno: il giorno in cui un ordine avesse anche una stampa a uso interno, il cliente scaricherebbe l'ultima delle due. Serve una
   regola: per esempio un segno sul tipo di output che dica «esce al cliente».
2. **Due righe in `db/baseline-codici-errore-famiglie.tsv` che non sono di questo giro.** `E_ARTICOLO_NOT_FOUND` guadagna la famiglia
   `NOT_FOUND` e `E_SHOP_ARTICOLO_NON_TROVATO` nasce con due famiglie: vengono da funzioni già applicate (`shop.fn_articolo`,
   `shop.fn_carrello_metti`, `catalogo.fn_articolo_contenuti_blocca`). Con la baseline committata il confronto su dbdev è rosso su quelle
   due righe, con quella dell'albero è verde. Aggiornarla è una decisione, e va detta nel messaggio di commit: o sono usi legittimi, o
   serve un codice distinto.
3. **Il `COMMENT` di `script.fn_motivo_stampa_non_spedibile` parla della sola mail.** Adesso la regola decide anche lo scarico. È un
   changeSet applicato: il `COMMENT` si allarga al prossimo giro che tocca la funzione, non con un changeSet apposta.

`pre-commit` sui file del giro: rosso il solo controllo delle chiavi i18n, per le due chiavi di R-8 che aspettano il BE/FE (§15.4). Dopo la
doc rigenerata si aggiunge `shop.documenti.pdf_reason.non_disponibile` (punto 5 del §17.5).

### 17.8 Le tre decisioni della revisione — 2026-12-30

Decise da Tid il 2026-12-30, e scritte prima dell'apply: i changeSet del giro non erano applicati.

1. **La stampa che il cliente scarica si sceglie per tipo, e il tipo lo nomina chi chiama.** `shop.fn_stampa_scaricabile` prende un
   terzo parametro, il `codice_interno` di `documenti.tipi_documento_output`: `fn_ordine_pdf` e `fn_ordine_componi` chiedono
   `ORDINE_VENDITA`, `fn_fattura_pdf` chiede `FATTURA_VENDITA` (la sorgente resta `FATTURA`). La stessa sorgente può avere stampe
   di più tipi (guida Documenti e Stampe, §2.1), e con più tipi non se ne sceglie uno a caso (§3.2). Un tipo che nessuna lettura del
   negozio nomina al cliente non esce: per questo non c'è un segno «esce al cliente» sul vocabolario. Le firme di `fn_ordine_pdf` e
   `fn_fattura_pdf` non cambiano: **nessuna ricaduta sul BE/FE**.
   - La fixture `dbops.fn_pgtap_crea_stampa` sceglieva il tipo da sola, e a una fattura dava il primo del vocabolario (`PREVENTIVO`):
     col filtro la sua stampa non sarebbe più uscita. Changeset `20261230-14`: un quinto parametro, facoltativo, il tipo. Chi la
     chiama con quattro argomenti riceve la stampa di prima.
   - `test-negozio-pdf-e-periodo-v1`, casi 23-25: una stampa più recente di un altro tipo non esce al posto di quella dell'ordine né
     di quella della fattura, e da sola non basta. Senza il filtro i tre casi sono rossi (controprova sullo scratch).
2. **Le due righe della baseline dei codici d'errore si confermano, senza codici nuovi.** Il significato dei due codici non è
   cambiato: è la forma che la misura legge. `E_SHOP_ARTICOLO_NON_TROVATO` è sollevato con «articolo nullo, oppure non in vista»: due
   famiglie per la misura (`PARAMETRO`, `NOT_FOUND`), una condizione sola, e nel negozio «non esiste» e «non lo vedi» devono
   rispondere uguale. `E_ARTICOLO_NOT_FOUND` guadagna `NOT_FOUND` da `catalogo.fn_articolo_contenuti_blocca` (`IF NOT FOUND`): il suo
   messaggio dice già «l'id non esiste, oppure è nullo», e i tre punti di prima erano gli `IS NULL`. Il motivo va nel messaggio di commit.
3. **Il `COMMENT` di `script.fn_motivo_stampa_non_spedibile` si allarga adesso**, nel `20261230-12`, che è il changeSet che le dà il
   lettore nuovo: «non esce dall'azienda», per la mail e per lo scarico. Il rollback rimette il testo di prima. I codici `E_EMAIL_…`
   restano quelli.

Riprovato sullo scratch, da proprietario, col seed simulato: l'estratto dei sette changeSet per intero; `test-negozio-pdf-e-periodo-v1`
25; postura 40; i pgTAP che usano la fixture senza tipo (`documenti/test-stampa-non-spedibile-v1`, `config/test-email-verbi-bozza-v1`,
`vendite/test-correzione-fattura-v1`, `rls/test-rls-documenti-satelliti`) senza rossi nuovi; andata e ritorno di `-12` e `-14`: firma,
corpo, privilegi della fixture e `COMMENT` della regola tornano identici. I guardrail statici: verdi.

Guide: [negozio-area-clienti](../../guide/negozio-area-clienti.md) §6.4 (esce la stampa dell'ordine, non una di un altro tipo); la pagina
`manual/` di `dbops.fn_pgtap_crea_stampa`.

### 17.9 L'apply e la chiusura — 2026-12-31

- [x] I sette changeSet `20261230-08` … `-14` sono applicati su dbdev (2026-12-30, `databasechangelog`).
- [x] I pgTAP del giro sono verdi come applicazione (2026-12-31), la conferma del carrello compresa (casi 37-39), che la prova da
  proprietario non copriva (§17.4).
- [x] La doc auto-generata è rigenerata (2026-12-31).
- [x] Commit (2026-12-31).

**Un rosso al primo lancio, della fixture e non delle funzioni.** `test-negozio-consegna-abituale-v1` si fermava prima del primo caso:
leggeva gli indirizzi dei due clienti da un contesto solo, quello dell'operatore dell'ultima azienda creata, e come applicazione la
row level security gli nascondeva la fatturazione del cliente dell'altra. Da proprietario, sullo scratch, li vedeva tutti. Ora ogni
indirizzo si legge dal contesto dell'operatore della sua azienda: 21 su 21 su dbdev, coi casi 20 e 21 della policy verdi senza forzature.

**Resta, fuori dal lato DB:**

- al team BE/FE i sette punti del §17.5 e i sei del §15.4. Il controllo delle chiavi i18n del `pre-commit` è rosso per le chiavi che
  aspettano il frontend: le due di R-8 (§15.4) e `shop.documenti.pdf_reason.non_disponibile` (punto 5 del §17.5);
- a Tid la riprova a video del carrello con l'articolo in AGGIUNTA, il caso da cui R-10 è nata (riga 9).

## 18. Giro BE/FE 1 — i punti del §15.4 e del §17.5 — 2026-12-31

Scritto dalla sessione BE/FE (`dev/backend-tid`) lo stesso giorno. **Non committato, non guardato a video.**

### 18.1 L'area «Negozio» lato operatore (§15.4, punti 1 e 6)

| Che cosa | Dove |
| --- | --- |
| Le rotte dell'operatore stanno sotto `/api/v1/negozio/`, nell'app `shop`, con `area_funzionale = "shop"`: richieste di prezzo, vetrina, categorie | `backend/apps/shop/` (`api/urls_negozio.py`, `views_richieste_prezzo.py`, `views_vetrina.py`) |
| Rispondere, rifiutare e far ripartire l'avviso chiedono `rispondi_prezzo_negozio`. `AZIONE_OVERRIDE_PREZZO` non è cambiata | `shop/services/richieste_prezzo_service.py` |
| «Fai ripartire la conferma per mail» chiede il livello di scrittura sul negozio, come il verbo; sta ancora all'indirizzo dell'ordine | `vendite/api/views_ordini.py`; registro `_FUORI_PERIMETRO` del presidio delle rotte |
| Nel frontend il negozio è un **dominio suo del menu**, «Negozio», con le tre pagine sotto `/negozio/…` | `frontend/src/negozio/`, `core/navigation.js`, `router/index.js` |

Tre scelte, e perché:

- **Un dominio nel menu, non una voce sotto «Vendite».** Il dominio «Vendite» si apre a chi non ha l'area vendite
  bloccata: chi ha il solo negozio non sarebbe entrato nelle sue pagine. È ciò che la decisione di P-23 chiede (§14.6).
- **Non `/api/v1/shop/` né `/shop/` nel frontend**: è il namespace della porta shop, e il router lo riserva alle vesti di
  quella porta. La chiave del dominio è `negozio`, l'area resta `shop`.
- **Il pulsante «fai ripartire» segue il negozio, non l'ordine.** Prima lo vedeva chi poteva scrivere l'ordine, e dopo R-7
  chi aveva le vendite senza il negozio avrebbe ricevuto un 403.

**Il censimento del punto 6**: nessun altro lettore decide l'accesso al negozio guardando l'area `vendite` o
`prezzo_override_manuale`. I due test che erano rossi (`test_richieste_prezzo_db`, `test_negozio_invio_db`) concedono
l'azione nuova e sono verdi.

### 18.2 Il lato cliente (§15.4 punti 3 e 4; §17.5 punti 1 … 5)

| Punto | Che cosa fa | Rotta |
| --- | --- | --- |
| R-3 | l'immagine di un articolo che il cliente vede: la miniatura (griglia, carrello) e il file conservato (scheda, con le altre immagini a scelta) | `clienti/{id}/immagini/{immagine_id}/miniatura/` e `…/{immagine_id}/` |
| R-4 | il «+» del catalogo e del carrello si muove del `passo` dell'unità | — |
| R-5 | al privato la riga del carrello mostra `importo_con_iva` | — |
| R-13 | «I miei ordini» per periodo, coi filtri dell'operatore (`FiltriLista`, `FiltroPeriodo`); il periodo va anche al conteggio di ripiego | `ordini/?data_da=&data_a=` |
| R-11 | «Le tue forniture» nel profilo, con la consegna abituale che il cliente cambia e la fatturazione in sola lettura | `forniture/`, `clienti/{id}/consegna-abituale/` |
| R-14 | il PDF dell'ordine, spento col suo motivo finché non c'è; la rotta del PDF della fattura | `ordini/{id}/pdf/`, `portale/fatture/{id}/pdf/` |

- Il carrello che nasce con la consegna (punto 4) non ha chiesto codice: lo schermo la mostrava già e la lasciava cambiare.
- `E_SHOP_PDF_NON_DISPONIBILE` ha policy e ripiego; `shop.documenti.pdf_reason.non_disponibile` ha il suo testo.
- **Regola del 2**: la scelta dell'indirizzo c'era nel carrello e serviva nel profilo. È un componente solo,
  `SceltaConsegna`; `CarrelloConsegna` è ritirato.
- **Il censimento del punto 7.** Nessuno conta su un carrello senza consegna, né su candidati tutti della stessa origine:
  la scelta confronta origine e id. L'elenco delle origini del prezzo nel frontend (`core/utils/severity.js`) aveva
  `CONTRATTO_AGGIUNTA` e non `COMPONENTI`, che usciva col codice nudo: ora ha tinta ed etichetta. Il commento di
  `commesse_repository.py` rimanda all'elenco unico.

### 18.3 Vetrina e categorie (§15.4, punto 2)

Due pagine sulle liste 131 e 132, contratto in [api_negozio_operatore](../../backend/shop/manual/api_negozio_operatore.md).

| # | Scelta fatta scrivendo | Perché |
| --- | --- | --- |
| F-20 | «In vendita» è una `PUT` sola sulla coppia articolo e azienda | il verbo fa nascere o aggiorna la riga: una rotta di creazione e una di modifica direbbero la stessa cosa |
| F-21 | Le righe comuni a tutte le aziende stanno nella lista accanto a quelle dell'azienda; chi non è super admin le legge, e il gesto è spento col motivo | il filtro di perimetro comune (`col = ANY`) le avrebbe tolte senza errore: il negozio ha il suo, che tiene anche l'azienda vuota |
| F-22 | Una riga nuova nasce per l'azienda su cui si sta lavorando; «comune a tutte» è un interruttore che vede il solo super admin | senza un'azienda scelta in alto il backend risponde `E_EMITTENTE_NON_RISOLTO` |
| F-23 | Dal menu di riga: «Togli dalla vendita» / «Rimetti in vendita», «Disattiva» / «Riattiva» la categoria | sono i due gesti di ogni giorno; il resto sta nel drawer |
| F-24 | Il doppione del codice di una categoria lo traduce il backend, sul campo `codice` | il verbo lascia passare la violazione dell'indice |
| F-25 | Le due liste non hanno l'export | come la lista delle richieste di prezzo; si aggiunge se serve |

### 18.4 A Tid, da confermare

1. Il dominio «Negozio» nel menu, con gli indirizzi `/negozio/…` e `/api/v1/negozio/…` (§18.1).
2. «Fai ripartire la conferma per mail» si vede a chi scrive il negozio, anche se legge soltanto gli ordini (§18.1).
3. L'estrazione di `SceltaConsegna` (regola del 2, dichiarata in chat prima di scriverla, senza un ok).
4. La rotta del PDF della fattura c'è, ma nessuno schermo la usa: le fatture del cliente sono un lavoro a parte. ✅ Tid, 2026-12-31: resta.
5. Il picker di «Metti in vendita» propone ogni articolo attivo, e il rifiuto per ciò che non è merce arriva al
   salvataggio (`E_SHOP_ARTICOLO_NON_MERCE`, sul campo). Per proporre la sola merce serve una richiesta al DB. ✅ Tid, 2026-12-31: la sola merce. È R-16 (§9, §19).

### 18.5 Le prove, e che cosa manca

- Backend, sul database vero: `apps.shop` (vetrina 5, richieste di prezzo 5), `apps.portale` (64, con quattro test nuovi:
  periodo, forniture, PDF, immagini con uno storage temporaneo), `test_vendita_azioni_db`, e i presidi delle rotte, delle
  liste e della ricerca. `genera_error_policies --check`, ruff e il cancello di mypy: puliti.
- Frontend: lint e presidi (`npm run guards`) verdi; gli spec del negozio, del portale e delle azioni di vendita. La
  suite vitest è passata per intero (lanciata per errore, non serviva).
- ⚠️ **Non provato: niente è stato guardato a video.** Le due pagine della vetrina, il periodo negli ordini (i filtri
  dell'operatore dentro l'aspetto dell'area clienti), «Le tue forniture» e la scheda con più immagini vanno guardate, a
  390 px e larghe, nei due temi. Nessuna mail e nessun PDF veri.
- ⚠️ Sul server di sviluppo il backend va ricaricato a mano prima di provare.

**Guide verificate** (2026-12-31, `scripts/guide_coinvolte.py` sugli oggetti del giro: tre guide):
`negozio-area-clienti` **guida indietro** (§10 non diceva del menu «Negozio» né delle righe comuni in lista), aggiornata;
`gestione-degli-indirizzi` e `gestione-ordini` **coerenti**. Doc del backend: `shop/manual/api_negozio_operatore`
(spostata da `vendite/`), `portale/manual/api_negozio`, `vendite/manual/api_ordini`, `dev/api.md`. Arco nuovo nei confini
fra domini del frontend: `negozio → catalogo` (`shop.articoli_vendibili.articolo_id`).

### 18.6 La revisione del giro (`/verifica`) — 2026-12-31

Fatta da una sessione nuova, sul codice non committato. Due difetti corretti, ognuno col suo test, rosso sul codice di prima:

| Classe | Dove | Difetto | Test |
| --- | --- | --- | --- |
| A | `shop/services/vetrina_service.py`, `_azienda` | L'azienda su cui si lavora si traduce da `emittenti_fiscali.id` a `soggetto_ruolo_id`, e una traduzione vuota arrivava al verbo come `None`, che per il verbo è «comune a tutte le aziende»: a un super admin sarebbe nata la riga di tutti. Ora è un 400 `E_EMITTENTE_NON_RISOLTO` | `shop/tests/test_vetrina_service.py` (3) |
| A | `negozio/components/VendibileDrawer.vue` | Se la lettura delle categorie fra cui scegliere falliva, la scelta restava vuota e il salvataggio toglieva alla riga tutte le sue categorie. Ora la scelta è ferma e il corpo parte senza `categoria_ids`, che il backend legge come «non toccarle» | `negozio/views/vetrina.spec.js` (4) |

Doc riallineata: [api_negozio_operatore](../../backend/shop/manual/api_negozio_operatore.md) dice che `omaggio` assente vale «no»
(a differenza di `categoria_ids`), e il rimando del §14.5 alla pagina spostata.

**Deciso da Tid il 2026-12-31 (era classe B): la categoria spenta resta sulla riga.** Una categoria **spenta** non è fra
quelle che il drawer della riga propone, e nella prima stesura usciva dalla riga al primo salvataggio, qualunque campo si
fosse toccato, senza che il drawer lo dicesse: riaccenderla non la riportava sugli articoli salvati nel frattempo. Ora
`VendibileDrawer` tiene da parte le categorie della riga che l'elenco non propone e le rimanda in `categoria_ids` insieme a
quelle scelte; una riga sotto la scelta dice quante sono (`shop.vetrina.hint_categorie_spente`). Il DB non cambia:
`shop.fn_vendibile_scrivi` chiede che la categoria esista e sia dell'azienda, non che sia accesa. Prova: spec 4 della
vetrina, rosso col codice di prima. Allineate la guida (§ categorie) e `api_negozio_operatore.md`.

**Guide verificate** (2026-12-31, `scripts/guide_coinvolte.py`): `negozio-area-clienti` (§3, §5.3, §6.4, §10),
`gestione-degli-indirizzi` e `gestione-ordini` (§9, «fai ripartire») **coerenti** col codice del giro.

**Le prove**: `apps.shop` (vetrina, richieste di prezzo, il test nuovo), `test_negozio_db`, `test_negozio_invio_db`,
`test_vendita_azioni_db` e i quattro presidi di `core` sul database vero: verdi. `genera_error_policies --check`, ruff, l'indice
dei building block, `npm run guards`, eslint e gli spec di `negozio/`, `portale/negozio/` e `useVenditaAzioni`: verdi. Resta
ciò che il §18.5 dice: niente è stato guardato a video.

## 19. Il terzo giro di ritorno della vendita (DB) — 2026-12-31

### 19.1 Le decisioni di Tid — 2026-12-31

| Su che cosa | Decisione |
| --- | --- |
| Il prezzo di riga in un'unità diversa dalla base (§13.2) | Il prezzo è dell'unità della riga, l'importo è quantità in quella unità per prezzo. Giro a parte sulle vendite, dopo un caso costruito |
| P-30, da dove parte la mail del negozio | Da **una mail configurata apposta per l'azienda**, e la configurazione si segnala **quando si apre il negozio**. Rivede P-30 e F-10: la mail non nasce più dell'utente tecnico, e l'operatore la vede nella scheda «Email» dell'ordine. ✅ Tid, 2026-12-31: **blocco**. Senza quella mail il negozio non si apre, e il motivo è scritto. Non è in questo giro: è R-17 (§9), che aspetta il via. ⚠️ Superato lo stesso giorno: R-17 è scritta, e «una mail configurata apposta» è l'email del contatto predefinito dell'azienda (§20.1) |
| P-36 | Confermata: il DB ammette «conferma la vendita» anche col cliente attivo |
| §18.4, punto 4 | La rotta del PDF della fattura resta, anche senza uno schermo che la usa |
| §18.4, punto 5 | «Metti in vendita» propone la sola merce: R-16, insieme a R-15 |

Le fatture dell'area clienti non hanno un brief: stanno in [analisi-modello-area-clienti](analisi-modello-area-clienti.md)
§11.1, col disegno approvato e tre richieste al DB (R-F2, R-F3, R-F4). Al via diventano un brief loro.

### 19.2 Che cosa è scritto

| ChangeSet | Che cosa porta |
| --- | --- |
| `20_code/shop/20261230-15` | **R-15.** `shop.fn_ordini` rende `canale_origine`, prima di `totale_righe`; `shop.fn_ordine_componi` lo mette nella testata, quindi esce anche da `shop.fn_ordine` e dalla risposta di `shop.fn_carrello_conferma`. Il valore è quello dell'ENUM `config.canale_origine`, com'è. Di `fn_ordini` cambia il tipo di ritorno: `DROP` e `CREATE`, con gli stessi argomenti |
| `20_code/script/20261230-16` | **R-16.** La riga della vetrina è un documento della check degli articoli di riga, `ARTICOLO_VENDIBILE`: `script.fn_articolo_riga_contesto` lo conosce, `script.fn_check_articolo_riga_su_contesto` ha il suo ramo, con un motivo: la natura non è merce (`E_SHOP_ARTICOLO_NON_MERCE`, reason `NATURA_NON_MERCE`, chiave `shop.vetrina.articolo_reason.natura_non_merce`). Il picker `catalogo.fn_articoli_ammessi` non cambia corpo: lo legge da sé. Riscritti i `COMMENT` che elencano documenti e regole |
| `20_code/shop/20261230-17` | **R-16.** `shop.fn_vendibile_scrivi` non tiene più la regola nel corpo: la chiede a `script.fn_check_articolo_riga` e ne solleva il primo motivo |
| `80_data/sql/config/tipi_entita.csv` | la riga `ARTICOLO_VENDIBILE` (tabella `shop.articoli_vendibili`, chiave `id`, non sorgente), sul precedente di `PROMO_ARTICOLO` |

pgTAP, tre file che c'erano già: `shop/test-negozio-carrello-e-conferma-v1` (casi 40 e 41, piano 41: il canale `SHOP` e
`ADMIN` in elenco, dettaglio e risposta della conferma), `shop/test-negozio-pdf-e-periodo-v1` (caso 26, piano 26: il canale
degli ordini scritti da un operatore), `shop/test-negozio-letture-e-prezzo-v1` (casi 36 … 39, piano 39: il picker, picker e
verbo che non dissentono, il motivo, la riga che c'era già).

### 19.3 Le scelte fatte scrivendo

| # | Scelta | Perché |
| --- | --- | --- |
| P-37 | R-15 legge il canale da `vendite.ordini` dentro `shop.fn_ordini`, per chiave; `shop.fn_ordini_del_cliente` non cambia | è una delle funzioni riservate (né dell'applicazione né di `PUBLIC`): cambiarle il tipo di ritorno vuol dire toglierla e ricrearla, e su un database vivo la chiusura tornerebbe solo al `ci_apply` successivo. Il perimetro resta suo |
| P-38 | ✅ **Confermata da Tid il 2026-12-31.** Nel picker di «Metti in vendita» l'articolo che non è merce **resta in elenco**, spento e col motivo, dopo gli ammessi; non sparisce | è la regola del picker di ogni riga di documento (`catalogo.fn_articoli_ammessi`): chi cerca un codice preciso sa perché non lo può scegliere. «La sola merce» resta vera per ciò che si può scegliere |
| P-39 | Il documento nuovo si chiama `ARTICOLO_VENDIBILE` e sta in `config.tipi_entita` | il vocabolario dice che cosa è l'entità, e la riga è quella di `shop.articoli_vendibili`. Il precedente è `PROMO_ARTICOLO` |
| P-40 | ✅ **Confermata da Tid il 2026-12-31: una regola in più.** Un articolo **ritirato** non entra in vetrina con una riga **nuova** (`E_ARTICOLO_OBSOLETO`); la riga che c'era già si salva ancora | passando dalla check comune il verbo prende il suo primo motivo, che vale per ogni documento su una scelta nuova. Senza, il picker lo mostrerebbe escluso e il verbo lo accetterebbe. Il cliente l'articolo ritirato non lo vedeva già |
| P-41 | ✅ **Tid, 2026-12-31: resta com'è.** Il solo componente e il kit senza distinta si possono ancora segnare in vendita, e il cliente non li vede (`shop.fn_articoli_in_vista`) | prima del giro il verbo rifiutava solo ciò che non è merce, e Tid ha chiesto la sola merce. Allargare la regola a «ciò che un ordine può portare» fa coincidere ciò che si mette in vendita con ciò che il cliente vede, ma un kit a cui la distinta arriva dopo andrebbe messo in vendita dopo |
| P-42 | L'articolo-onere resta fuori dalla vetrina, anche se ordine e bolla lo ammettono | era già così: la sua natura non è mai merce. Sull'ordine lo scrive un operatore |

**Garanzie ritirate:** nessuna. Il verbo rifiuta un caso in più (P-40) e nessuno in meno.

### 19.4 Le prove, e che cosa resta

Sullo scratch (`scripts/prova_changeset.py`, da proprietario), coi tre changeSet in testa e il seed di `tipi_entita.csv`
simulato:

- l'estratto per intero;
- `test-negozio-letture-e-prezzo-v1` 39 su 39 e `test-negozio-pdf-e-periodo-v1` 26 su 26;
- senza rossi nuovi: `shop/test-negozio-postura-v1` (40), `-area-propria-v1`, `-immagine-passo-importo-v1`,
  `catalogo/test-articoli-ammessi-picker-v1` (26), `vendite/test-articolo-ritirato-v1`,
  `script/test-ammissione-articoli-onere-righe-v1`, `config/test-costanti-catalogo-citate-dal-codice-v1`,
  `config/test-grammatica-catalogo-sorgenti-entita-v1`, `config/test-grammatica-note-target-tipo-v1`,
  `script/test-vw-giornale-entita`, `script/test-giornale-registri-catalogo-v1`;
- andata e ritorno: dopo i tre blocchi di rollback le sette funzioni toccate tornano identiche a prima (corpo, firma,
  tipo di ritorno, `COMMENT`, privilegi). Nessuna firma nuova accanto alle vecchie;
- i guardrail delle forme e dei `COMMENT` sui tre changeSet: verdi.

⚠️ **Non provato qui:**

- i casi 40 e 41 di `test-negozio-carrello-e-conferma-v1` (il canale `SHOP`): da proprietario il test si ferma alla conferma
  del carrello, con e senza l'estratto, come nei giri precedenti (§17.4). Li prova il runner dopo l'apply;
- `test-negozio-liste-operatore-v1` e `test-negozio-richieste-prezzo-v1` si interrompono da proprietario allo stesso punto
  con e senza l'estratto: l'esito è quello del runner;
- il caricatore del CSV (`loadUpdateData`): il seed è simulato.

`pre-commit` sui file del giro: rosso il solo controllo delle chiavi i18n, per `config.tipi_entita.articolo_vendibile`
(punto 3 del §19.5). Dopo la doc rigenerata si aggiunge `shop.vetrina.articolo_reason.natura_non_merce`.

### 19.5 Richiesta al team BE/FE

1. **R-15, l'elenco.** `shop.fn_ordini` rende in più `canale_origine` (`SHOP`, `ADMIN`, `PORTALE`). In
   `apps/portale/db/negozio_repository.py` va aggiunta a `_SQL_ORDINI`, che nomina le colonne, e portata fino alla card di
   «I miei ordini».
2. **R-15, il dettaglio.** `shop.fn_ordine` e la risposta di `shop.fn_carrello_conferma` hanno la chiave `canale_origine`
   nella testata. Il segno «Inserito da» va sui soli ordini con un canale diverso da `SHOP` (decisione di Tid, R-15).
3. **R-16, il picker.** In `frontend/src/negozio/components/VendibileDrawer.vue` l'`ArticoloLookup` prende
   `documento="ARTICOLO_VENDIBILE"`, senza `documentoId`: gli articoli li giudica il DB, e gli esclusi arrivano col motivo.
   Chiavi nuove nei due locales: `config.tipi_entita.articolo_vendibile` e `shop.vetrina.articolo_reason.natura_non_merce`.
   Da rivedere il testo di `shop.vetrina.hint_articolo`, se dice ancora che il rifiuto arriva al salvataggio.
4. **R-16, il verbo.** `shop.fn_vendibile_scrivi` può sollevare anche `E_ARTICOLO_OBSOLETO`, sul campo `articolo_id`, quando
   la riga è nuova e l'articolo è ritirato. Il codice ha già policy e ripiego. `E_SHOP_ARTICOLO_NON_MERCE` resta com'era.
5. **Da censire:** chi elenca a mano i documenti del picker o i codici di `config.tipi_entita` (la descrizione del parametro
   `documento` in `apps/catalogo/api/views.py`, `frontend/src/core/constants.js`, `frontend/src/core/bersagli.js`), e chi
   nel backend pretende un `documento_id` per ogni `documento`.

Doc del backend da aggiornare: `docs/it/backend/portale/manual/api_negozio.md` (il canale),
`docs/it/backend/shop/manual/api_negozio_operatore.md` (il picker, il codice in più).

### 19.6 Guide verificate — 2026-12-31

`scripts/guide_coinvolte.py` sugli oggetti del giro: `negozio-area-clienti` **guida indietro** (§3: che cosa si può mettere in
vendita e come lo propone l'elenco; §6.4: il canale), aggiornata; `uso-di-obsoleto` **guida indietro** (mettere in vendita è
una scelta nuova), aggiornata; `sorgente-polimorfa` e la nota `catalogo/_note-partizioni` **coerenti** (una voce in più nel
vocabolario, non sorgente). `script.fn_articolo_riga_contesto` non è citata da nessuna guida: è un dettaglio interno della
check, descritto nella sua pagina `manual/`. Pagine `manual/` aggiornate: `catalogo/fn_articoli_ammessi`,
`script/fn_check_articolo_riga`, `script/fn_check_articolo_riga_su_contesto`, `script/fn_articolo_riga_contesto`,
`shop/fn_vendibile_scrivi`.

### 19.7 Il piano da spuntare

- [x] R-15 e R-16 scritte e provate sullo scratch (2026-12-31)
- [x] `/verifica-db` (2026-12-31, §20.9: nessuna correzione sui tre changeSet)
- [x] L'apply di `20261230-15` … `-17`, col seed di `tipi_entita.csv` (Tid, 2026-12-31)
- [x] I pgTAP come applicazione: i tre file del §19.2, coi casi 40 e 41 della conferma (Tid, 2026-12-31)
- [x] La doc auto-generata rigenerata (2026-12-31)
- [x] Il commit (2026-12-31)

## 20. R-17: l'email dell'azienda e la mail del negozio (DB) — 2026-12-31

### 20.1 Le decisioni di Tid — 2026-12-31

Leggendo i verbi della bozza, come R-17 chiedeva, è emerso che un «mittente d'azienda» non esisteva: la posta ha caselle
di reparto e una di sistema, e nessuna configurazione per azienda. Tid ha deciso:

| Su che cosa | Decisione |
| --- | --- |
| Che cos'è «la mail dell'azienda» | **L'email del contatto predefinito dell'azienda** (`anagrafiche.contatti`): quello del suo ruolo di emittente e, se non ne ha una, quello del suo soggetto. Nessuna casella SMTP nuova: la mail parte dalla casella di sempre, e porta quell'indirizzo come **«rispondi a»** |
| Chi vede la mail del negozio | Un ambito nuovo, **`AZIENDA`**: la vede ogni operatore che lavora dentro quell'azienda. Le persone continuano a scrivere solo `REPARTO` e `OPERATORE` |
| L'email tolta a negozio aperto | **Non si può togliere**: prima si chiude il negozio. È il punto che R-17 lasciava «da decidere scrivendo» |

### 20.2 Che cosa è scritto

| ChangeSet | Che cosa porta |
| --- | --- |
| `00_schema/config/20261230-18` | `rispondi_a` su `config.email_outbox` e `config.email_log`; l'ambito `AZIENDA` nei due CHECK dell'ambito; due CHECK per tabella: `rispondi_a` mai vuoto, e presente **se e solo se** l'ambito è `AZIENDA` |
| `20_code/script/20261230-19` | `script.fn_contatto_predefinito_con_email`: fra i predefiniti di istanza, ruolo e soggetto, il primo che ha un'email. La regola stava dentro `shop.fn_invio_lavoro` (R-9) |
| `20_code/shop/20261230-20` | `shop.fn_invio_lavoro` la legge da lì: la copia nel corpo si ritira. Nessun cambio di comportamento |
| `20_code/anagrafiche/20261230-21` | `anagrafiche.fn_email_azienda(ruolo di emittente)`: l'indirizzo dell'azienda, o niente. `SECURITY DEFINER` |
| `20_code/anagrafiche/20261230-22` | Il guard dell'apertura su `anagrafiche.emittenti_fiscali_utilities`: `aperta_negozio` acceso senza indirizzo → `E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA`, campo `aperta_negozio`, bersaglio il soggetto dell'azienda |
| `20_code/anagrafiche/20261230-23` | Il guard dei contatti, differito: l'azienda col negozio aperto non resta senza indirizzo → `E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO`, campo `email`, stesso bersaglio |
| `20_code/script/20261230-24` | `script.fn_scope_email_ambito_perimetro`: il ramo `AZIENDA`. Le policy di bozza, registro e allegati non cambiano: chiamano tutte questa funzione |
| `20_code/config/20261230-25` | `config.fn_email_guard_ambito_azienda` (nuova): la porta dell'ambito, aperta al solo processo `invia_conferme_negozio`. `config.fn_email_ambito_bozza` ammette `AZIENDA` passando dalla porta |
| `20_code/config/20261230-26` | `config.fn_email_bozza_crea`: per `AZIENDA` passa dalla porta, vuole l'azienda, legge l'indirizzo e lo scrive in `rispondi_a`. Senza indirizzo: `E_EMAIL_AZIENDA_SENZA_INDIRIZZO` |
| `20_code/config/20261230-27` | `config.fn_email_bozza_conferma` copia `rispondi_a` dalla bozza al registro |
| `80_data/sql/config/codici_errore.csv`, `messaggi_errore.csv` | i tre codici nuovi (`CONFLITTO_STATO`, messaggi con id 1832 … 1834, senza segnaposto) e la nota di `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO`, che ora copre anche `AZIENDA` chiesto da una persona |

pgTAP nuovo: `db/pgtap/shop/test-negozio-email-azienda-v1.sql`, 39 casi (la forma, l'indirizzo, il guard dei contatti, l'apertura,
la mail d'azienda; i casi 35 … 39 sono della revisione, §20.9). `dbops.fn_pgtap_crea_mondo_negozio` non cambia: l'azienda di fixture nasce già con l'email sul contatto
predefinito del soggetto.

**I due guard si mettono in fila sulla stessa riga**: tutti e due, prima di leggere, prendono la riga del soggetto
dell'azienda (`FOR NO KEY UPDATE`), come fa già il guard «il soggetto ha almeno un contatto». Chi apre il negozio e chi toglie
l'email in parallelo non passano entrambi. Nessuno dei due prende la riga dell'altro.

### 20.3 Le scelte fatte scrivendo — da confermare

✅ **Confermate tutte da Tid il 2026-12-31**, da P-49 a P-54, dopo la revisione (§20.9). Su P-54: su dbdev il negozio aperto
senza email è uno solo, di test, e lo sistema Tid.
Le sigle erano P-43 … P-48: rinumerate il 2026-12-31 in P-49 … P-54, perché P-43 … P-46 sono già del §17.2.

| # | Scelta | Perché |
| --- | --- | --- |
| P-49 | `anagrafiche.fn_email_azienda` è `SECURITY DEFINER` e **non controlla il perimetro** di chi chiama: dato un ruolo di emittente, dice l'indirizzo a chiunque | l'operatore con una sola azienda non vede i contatti dell'azienda stessa (`rls_contatti_ef_whitelist`): da `INVOKER` il negozio si aprirebbe o no secondo chi preme il tasto. Rende il solo indirizzo, che è quello che l'azienda scrive sulle sue mail |
| P-50 | Il guard dell'apertura giudica **ogni scrittura che lascia il negozio acceso**, non solo l'accensione | un'azienda rimasta senza email per un'altra strada non continua a modificare la riga come se niente fosse. ⚠️ Conseguenza: un negozio già aperto senza email (P-54) non si modifica finché l'email non c'è; chiuderlo passa |
| P-51 | Chi **vede** la mail d'azienda la può anche **correggere e confermare**, se ha `invia_email` | la regola d'ambito è una per leggere e per scrivere, come per `REPARTO`. Farla **nascere** resta del solo processo. Stringere la scrittura vorrebbe una seconda regola nelle policy |
| P-52 | `rispondi_a` si legge quando la bozza **nasce** e alla conferma si **copia**: non si rilegge dai contatti | il registro dice ciò che è stato spedito. L'email cambiata fra bozza e conferma vale dalla mail successiva |
| P-53 | La regola «il primo predefinito che ha un'email» esce da `shop.fn_invio_lavoro` in una funzione comune | serviva una seconda volta: regola del 2. La copia è ritirata nello stesso giro |
| P-54 | I negozi **già aperti** di un'azienda senza email **non si chiudono** all'apply, e l'apply non li ferma | la decisione è sul gesto di aprire. Per quelle aziende il processo riceve `E_EMAIL_AZIENDA_SENZA_INDIRIZZO` e la mail risulta fallita coi suoi tentativi, visibile sull'ordine: nessuna mail parte senza indirizzo |

**Garanzie ritirate:** nessuna. **Allentata, di proposito:** `config.fn_email_ambito_bozza` ammetteva solo `REPARTO` e
`OPERATORE`; ora ammette `AZIENDA` al solo processo del negozio.

### 20.4 Che cosa non cambia

- Le caselle di posta (`config.email_account`) e la loro scelta: la mail d'azienda non ha reparto e parte da quella di sistema.
- `config.fn_email_bozza_modifica`: l'ambito lo cambia solo l'autore, e l'autore di una mail d'azienda è l'utente tecnico, che
  quel verbo non lo usa. Una bozza d'azienda non cambia ambito.
- La lettura allargata (`consulta_email_tutte`): la mail d'azienda la vede già chiunque lavori nell'azienda.
- `config.vw_email_in_coda` e `dbops.vw_email_da_guardare`: espongono l'ambito e non lo filtrano.

### 20.5 Le prove, e che cosa resta

Sullo scratch (`scripts/prova_changeset.py`, da proprietario), coi tredici changeSet `-15` … `-27` in ordine e il seed dei CSV
simulato:

- l'estratto per intero;
- `shop/test-negozio-email-azienda-v1`: **39 su 39** dopo la revisione (§20.9; erano 34), con `FORCE ROW LEVEL SECURITY` su bozza e registro (senza, da
  proprietario, il caso 32 «non la vede l'operatore di un'altra azienda» è rosso per costruzione);
- **la prova del rosso**: tolti i due trigger, cadono i casi 1, 2, 14, 15, 19, 22, 23 e con loro 18 e 24; rifatta dopo la
  revisione, cade anche il 16 (§20.9);
- senza rossi nuovi: i dodici `shop/test-negozio-*`, `config/test-email-bozza-ambito-v1`,
  `script/test-fn-scope-email-ambito-perimetro-v1`, `script/test-policy-funzioni-cost-v1`,
  `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`, `rls/test-rls-email-outbox-ambito`, e i presidi
  `dbops/test-codice-errore-conforme-v1`, `-comment-al-presente-v1`, `-corpo-funzione-senza-commenti-v1`,
  `-security-definer-search-path-v1`, `-trigger-attivo-orfani-v1`;
- andata e ritorno: dopo i dieci blocchi di rollback non resta una colonna, una funzione, un trigger né `AZIENDA` nei CHECK, e i
  test della posta e della postura del negozio sono verdi come prima;
- i guardrail (forme, `COMMENT`, letterali, fuso, `runOnChange`, trigger d'automazione, preambolo e testo di catalogo dei pgTAP)
  sui file del giro: verdi.

⚠️ **Finestra di dev, attesa:** `dbops/test-definer-senza-public-v1` (1 rosso) e `dbops/test-trigger-definer-non-montabili-v1`
(2 rossi) sono rossi sull'estratto da solo e verdi col giro dei grant in coda (`90_end/ci_apply/20260205-41`): le tre DEFINER
nuove nascono coi privilegi di default. Dopo il migrate serve `db-ci-apply`.

⚠️ **Non provato qui:**

- la bozza d'azienda **da un documento stampato** (`config.fn_email_bozza_da_documento`, la strada della conferma d'ordine): il
  documento generato nasce dal backend. La funzione non cambia e passa da `fn_email_ambito_bozza` e da `fn_email_bozza_crea`,
  provate tutte e due;
- i casi 22 … 35 di `shop/test-negozio-invio-mail-v1`, fra cui il destinatario (31 … 35) dopo l'estrazione di P-53: da
  proprietario il test si ferma alla conferma del carrello, con e senza l'estratto, come nei giri precedenti. La regola estratta
  è provata direttamente dai casi 9 … 11 del test nuovo; i 31 … 35 li prova il runner;
- lo stesso per `test-negozio-carrello-e-conferma-v1`, `-freno-bolla-v1`, `-liste-operatore-v1`, `-richieste-prezzo-v1`;
- due transazioni in parallelo sui due guard: il lucchetto è lo stesso del guard dei contatti, non c'è un caso costruito. Il
  caso 39 asserisce la forma, cioè che il lucchetto è nel corpo di tutti e due;
- il caricatore dei CSV (`loadUpdateData`): il seed è simulato;
- quanti negozi di dbdev sono aperti senza email (P-54): non misurato, e non cambia la regola.

`pre-commit` sui 46 file dei due giri: rosso il solo controllo delle chiavi i18n, per `config.tipi_entita.articolo_vendibile`
(è del §19, punto 3 del §19.5). R-17 non emette chiavi nuove.

### 20.6 Richiesta al team BE/FE

Il DB cambia per primo. Finché il backend non cambia, le mail del negozio nascono `OPERATORE` come oggi e niente si rompe:
le sole cose che il backend vede subito sono i due rifiuti nuovi dei punti 3 e 4.

1. **L'ambito del processo.** In `backend/apps/portale/services/negozio_invio_service.py` la costante `AMBITO` (F-10) passa da
   `"OPERATORE"` ad `"AZIENDA"`: vale per la bozza da documento e per quella dell'avviso. `rispondi_a` **non si passa**
   (`E_CAMPO_NON_AMMESSO`): lo scrive il DB.
2. **La spedizione.** `backend/apps/core/services/email_service.py` mette `Reply-To` dall'account
   (`account["email_reply_to"]`): quando la riga del registro ha `rispondi_a`, vale quello. Le letture di
   `config.email_log` e `config.email_outbox` che nominano le colonne vanno estese con `rispondi_a`.
3. **Il processo senza indirizzo.** `config.fn_email_bozza_crea` può sollevare `E_EMAIL_AZIENDA_SENZA_INDIRIZZO`: è un
   tentativo non riuscito come gli altri (`shop.fn_invio_fallito`), non un errore del processo.
4. **L'interruttore del negozio.** `PATCH`/`POST` sull'utility dell'azienda (`views_emittenti_fiscali.py`,
   `emittenti_fiscali_repository.py`) può rispondere `E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA`, campo `aperta_negozio`, col bersaglio
   `SOGGETTO`: in `EmittenteFiscaleUtilitiesTab.vue` il rifiuto porta alla scheda del soggetto dell'azienda.
5. **I contatti.** Modifica e cancellazione di un contatto possono rispondere `E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO`, campo
   `email`, **al COMMIT** della richiesta.
6. **I tre codici** nella tassonomia degli errori: policy e testo. Sono `CONFLITTO_STATO`, senza valori.
7. **Il valore `AZIENDA`** dove gli ambiti sono elencati: `backend/apps/core/services/email_constants.py`,
   `backend/apps/core/api/email_views.py`, `backend/apps/config/models.py`, `frontend/src/core/constants.js`, i due locales.
   Negli schermi una persona continua a scegliere fra reparto e personale: `AZIENDA` si legge soltanto.
8. **I test.** Le fixture che accendono `aperta_negozio` (`apps/anagrafiche/tests/db/test_emittente_utility_gestita_db.py`, i
   test del processo delle mail) vogliono un'azienda con l'email sul contatto predefinito.
9. **Da censire:** chi legge l'ambito di una mail per decidere qualcosa (filtri, etichette, la scheda «Email» dell'ordine), e chi
   dà per scontato che l'autore di una mail la veda.
10. **I test che spostano il predefinito dell'azienda a negozio aperto** (dalla revisione, §20.9). Il guard dei contatti è
    differito: giudica al COMMIT. Il passaggio del segno di predefinito avviene in due scritture dentro la stessa istruzione, e
    un test che gira a vincoli immediati (`SET CONSTRAINTS ALL IMMEDIATE`, o una transazione di test che non chiude mai) vede
    il rifiuto `E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO` anche sul passaggio lecito. Dalle rotte non succede: la richiesta
    chiude la transazione.

Doc da aggiornare dal team: `docs/it/guide/gestione-mail.md`, il passo «La bozza è dell'utente tecnico che l'ha scritta (ambito
`OPERATORE`)», che resta vero finché il punto 1 non è fatto; `docs/it/backend/core/manual/api_email.md`.

⚠️ Fino ai punti 1 e 2 le guide sono **avanti** rispetto al software (revisione, §20.9): `negozio-area-clienti` §8 e la sezione
sull'ambito `AZIENDA` di `gestione-mail` descrivono la mail del negozio come d'azienda, col suo «rispondi a», ma il processo
la fa nascere ancora `OPERATORE`. Il DB è pronto; il comportamento descritto arriva col backend.

### 20.7 Guide verificate — 2026-12-31

`scripts/guide_coinvolte.py` sui dieci changeSet (38 guide, 5 note di dominio). **Guida indietro**, aggiornate:
`gestione-mail` (l'ambito `AZIENDA`, l'indirizzo a cui si risponde), `negozio-area-clienti` (§2: l'apertura chiede l'email; §8:
la mail è dell'azienda), `gestione-dei-contatti` (il predefinito con l'email, l'email dell'azienda, il rifiuto nuovo),
`emittenti-fiscali` (le utilities col negozio). **Coerenti**: `processi-automatici-classe-e-identita` (l'identità del processo è
quella di prima), `risorse-umane-e-accessi`, `soggetti-e-ruoli-anagrafici`, `architettura-permessi-e-autorizzazioni`,
`contratto-guc-app`, e le note `_soggetto-acceso`, `_emittente-del-billing-account`, `_iscrizione`, `_guard-di-ruolo`,
`_soggetto-da-verificare`. Le altre guide dell'elenco citano gli oggetti di passaggio (`fn_log_and_raise_error`,
`anagrafiche.clienti`, `vendite.ordini`) e non descrivono ciò che cambia. **Contraddetta: nessuna.**

Pagine `manual/` nuove: `script/fn_contatto_predefinito_con_email`, `anagrafiche/fn_email_azienda`,
`anagrafiche/trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email`, `anagrafiche/trgfn_contatti_guard_email_azienda_negozio`,
`config/fn_email_guard_ambito_azienda`. Aggiornate: `config/email_outbox`, `config/email_log`, `config/fn_email_bozza_crea`,
`config/fn_email_bozza_conferma`, `config/fn_email_ambito_bozza`, `script/fn_scope_email_ambito_perimetro`,
`shop/fn_invio_lavoro`, `anagrafiche/emittenti_fiscali_utilities`, `anagrafiche/contatti`.

### 20.8 Il piano da spuntare

- [x] Le tre decisioni di Tid (2026-12-31)
- [x] R-17 scritta e provata sullo scratch: dieci changeSet, due CSV, un pgTAP, guide e pagine `manual/` (2026-12-31)
- [x] `/verifica-db` (2026-12-31, §20.9)
- [x] Le sei scelte P-49 … P-54: confermate da Tid (2026-12-31, §20.3)
- [x] L'apply di `20261230-18` … `-27`, dopo `-15` … `-17`, coi due CSV degli errori (Tid, 2026-12-31)
- [x] (2026-12-31) I pgTAP come applicazione: `shop/test-negozio-email-azienda-v1` (39 casi), `shop/test-negozio-invio-mail-v1`
      (31 … 35), i due presidi delle DEFINER (Tid)
- [x] La doc auto-generata rigenerata (2026-12-31)
- [x] Il commit (2026-12-31)
- [ ] Il §20.6 al team BE/FE

### 20.9 La revisione prima dell'apply (`/verifica-db`) — 2026-12-31

Sui tredici changeSet `-15` … `-27` (§19 e §20), che non sono applicati né su dbdev né sullo scratch (`databasechangelog`,
2026-12-31: l'ultimo è `-14`). **Nessun difetto nei corpi.** L'estratto gira per intero e il catalogo torna identico. Le funzioni
riscritte tengono `SECURITY`, volatilità, `SET`, `COST`/`ROWS` e privilegi di quelle vive; `shop.fn_ordini` cambia solo le colonne
rese. Nessun numero di changeSet doppio, nessun changelog già pushato modificato, i CSV hanno i campi giusti e gli id 1832 … 1834
sono liberi su scratch e dbdev.

Censimenti fatti, senza esito: `rispondi_a` è immutabile sul registro come ogni colonna di contenuto
(`config.trgfn_email_log_guard_registro`); la bozza `AZIENDA` non cambia ambito per mano di una persona
(`config.fn_email_bozza_modifica`); `script.fn_scope_email_consulta_perimetro`, `config.vw_email_in_coda` e
`config.fn_email_chiudi_esito` non chiedono modifiche; nessun seed scrive `aperta_negozio`; i pgTAP che lo accendono sono i tre di
`shop`, con la fixture che ha già l'email; l'estrazione di `script.fn_contatto_predefinito_con_email` non cambia il destinatario
(`shop.fn_invio_lavoro` arriva al soggetto da un `JOIN` interno).

Corretto, tutto in file non applicati:

- **il caso 16 del pgTAP era verde per la ragione sbagliata.** Spostava il contatto su un altro soggetto e si aspettava un
  rifiuto qualsiasi: lo fermava `uq_contatti_soggetto_tipo`, non il guard nuovo. Ora cambia insieme soggetto e tipo, e asserisce
  `E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO`. Nella prova del rosso, coi due trigger tolti, il caso adesso cade;
- **il caso 31 non diceva quale rifiuto**: ora asserisce `E_VALIDAZIONE`;
- **quattro comportamenti dichiarati senza un caso**, aggiunti: 35, l'operatore con `invia_email` corregge l'oggetto della bozza
  d'azienda e non ne cambia l'ambito (`E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE`), che è la prova di P-51; 36 e 37, il segno di
  predefinito passato a un contatto con l'email (passa) e a uno senza (rifiuto); 38, cancellato il contatto con l'unica email;
  39, il lucchetto sul soggetto nel corpo dei due guard, che l'intestazione di `-23` dava per asserito;
- **il `COMMENT` della colonna `aperta_negozio`** non diceva la regola nuova: aggiunto a `-22`, col testo di prima nel rollback;
- **la nota di `E_EMAIL_AZIENDA_SENZA_INDIRIZZO`** nel catalogo prometteva il campo `emittente_fiscale_id`, che il verbo non
  passa: ora «nessun campo, nessun valore»;
- le due pagine `manual/` dei guard: i casi nuovi, e l'avviso sui vincoli immediati.

⭐ **Un fatto emerso scrivendo i casi 36 e 37, non un difetto.** Il passaggio del segno di predefinito sono due scritture nella
stessa istruzione (quella chiesta, e lo spegnimento del vecchio predefinito dal trigger che tiene unico il segno). Il guard è
differito e al COMMIT vede lo stato finale: passa. A vincoli immediati vede lo stato di mezzo e rifiuta anche il passaggio lecito.
I due casi girano `DEFERRED` e chiudono con `IMMEDIATE`, come al COMMIT. La ricaduta sui test del backend è il punto 10 del §20.6.

Le prove della revisione, sullo scratch, da proprietario:

- il test nuovo: **39 su 39**, con l'estratto, il seed simulato e `FORCE ROW LEVEL SECURITY` su bozza e registro;
- 85 pgTAP vicini (contatti, utilities dell'azienda, posta, perimetro delle mail, presidi `dbops`, i `shop`), con e senza
  l'estratto: **nessun rosso nuovo dai changeSet**. Otto file diventano rossi solo con la simulazione `FORCE ROW LEVEL SECURITY`
  in coda, perché sottopone alle policy della posta anche il proprietario che li lancia (`test-emittente-ritirato-v1`,
  `test-emittenti-fiscali`, `test-email-esito-v1`, `test-fn-email-sistema`, `test-presidi-debito-dichiarato`,
  `test-vw-email-da-guardare`, `test-rls-email-log-ambito`, `test-negozio-invio-mail-v1`): rilanciati senza quella, sono come
  prima. Li chiude la corsa come applicazione, dopo l'apply;
- `pre-commit` sui file toccati: rosso il solo controllo delle chiavi i18n, già noto (§19.5, punto 3).

Le sei scelte P-49 … P-54 sono confermate da Tid lo stesso giorno (§20.3). Dalla revisione: sono coerenti fra loro e col
codice. P-50 con P-54 ha una conseguenza, che Tid conosce: un negozio **già aperto** di un'azienda senza email non si modifica più (il guard giudica la riga
ogni volta che il negozio è aperto) finché l'email non c'è; chiuderlo passa sempre.

### 20.10 L'apply e la chiusura — 2026-12-31

Vale per i due giri, §19 e §20.

- [x] I tredici changeSet `20261230-15` … `-27` sono applicati su dbdev (2026-12-31, `databasechangelog`: tredici righe), coi tre CSV.
- [x] I pgTAP sono verdi come applicazione (Tid, 2026-12-31).
- [x] La doc auto-generata è rigenerata (2026-12-31).
- [x] Commit (2026-12-31).

**Resta, fuori dal lato DB:** al team BE/FE il §19.5 e i dieci punti del §20.6. Il controllo delle chiavi i18n del `pre-commit`
resta rosso per le due chiavi che aspettano il frontend, `config.tipi_entita.articolo_vendibile` e
`shop.vetrina.articolo_reason.natura_non_merce` (§19.5, punto 3). Fino ai punti 1 e 2 del §20.6
le mail del negozio nascono ancora `OPERATORE`. A Tid il collaudo a video (riga 9) e il negozio di test aperto senza email (P-54).

## 21. La correzione chiesta dalla CI: l'azienda che non esiste ha il suo codice (DB) — 2027-01-01

### 21.1 Che cosa ha detto la CI

Il passo «rubinetto degli accumulatori» (`scripts/codici-errore-baseline.sh`) è rosso sul commit di R-17: `E_VALIDAZIONE` ha
acquistato la famiglia `NOT_FOUND`, che non copriva. Il punto è uno solo: in `config.fn_email_bozza_crea` (`20261230-26`),
ramo `AZIENDA`, un solo `IF NOT FOUND` con `E_VALIDAZIONE` copriva due condizioni: il campo `emittente_fiscale_id` che
manca e l'azienda dichiarata che non esiste. La revisione del §20.9 non l'ha visto: il rubinetto si lancia contro un
database, e su questo punto non era stato lanciato prima del commit.

### 21.2 La decisione di Tid — 2027-01-01

La guardia si spezza, come il 2026-12-20 sugli stessi verbi (`20261220-25`, `-26`):

| Condizione | Codice | Classe |
| --- | --- | --- |
| il campo `emittente_fiscale_id` manca | `E_VALIDAZIONE`, campo `emittente_fiscale_id`: come prima | `DATO_ERRATO` |
| il campo c'è e l'azienda non esiste | `E_EMAIL_AZIENDA_INESISTENTE`, nuovo | `TECNICO` |

`TECNICO` e non `NON_TROVATO`: il ramo `AZIENDA` lo percorre il solo processo delle mail del negozio
(`config.fn_email_guard_ambito_azienda`), non una persona che cerca una cosa che non c'è. È la regola «chi può rimediare»
della guida sui messaggi di errore, ed è la scelta già fatta per `E_EMAIL_LOG_INESISTENTE`. La baseline **non** si aggiorna
per far passare la CI: `E_VALIDAZIONE` torna alla sola famiglia `PARAMETRO`.

### 21.3 Che cosa è scritto

| Dove | Che cosa |
| --- | --- |
| `20_code/config/20261230-39` | `config.fn_email_bozza_crea`: la guardia sul campo prima della lettura, il codice nuovo sotto `IF NOT FOUND`. Il resto del corpo e il `COMMENT` (che nomina i due rifiuti) non cambiano. Rollback: il corpo di `20261230-26` |
| `80_data/sql/config/codici_errore.csv`, `messaggi_errore.csv` | `E_EMAIL_AZIENDA_INESISTENTE`, `TECNICO`, messaggio con id 1843 e un segnaposto (l'identificativo passato). Nel contesto `emittente_fiscale_id`, senza `campo` |
| `db/pgtap/shop/test-negozio-email-azienda-v1.sql` | il caso 31-bis (l'azienda che non c'è); il piano passa da 39 a 40. Il caso 31 (l'azienda che manca) non cambia |
| `db/baseline-codici-errore-famiglie.tsv` | due righe, a mano: `E_VALIDAZIONE` resta `PARAMETRO` e i punti passano da 15 a 25; nasce `E_EMAIL_AZIENDA_INESISTENTE`, `NOT_FOUND`, 1 punto |
| `docs/it/dbzero/config/manual/fn_email_bozza_crea.md` | i codici di errore e il test |

I 25 punti di `E_VALIDAZIONE` sono il valore misurato sullo scratch con la correzione applicata: dentro ci sono anche i
punti nati in altri cantieri dopo l'ultima misura (guardie di parametro, la stessa famiglia). I punti sono informativi: il
confronto guarda le famiglie.

Guide (`scripts/guide_coinvolte.py`): `gestione-mail` è **coerente**. Descrive la mail d'azienda e il rifiuto dell'azienda
senza indirizzo; un identificativo sbagliato nel processo non è un comportamento del dominio.

### 21.4 Richiesta al team BE/FE

Il DB cambia per primo, e niente si rompe: il processo delle mail tratta ogni rifiuto della bozza come un tentativo non
riuscito (`negozio_invio_service.py`), e questo vale anche per il codice nuovo.

1. **Il quarto codice** nella tassonomia degli errori, insieme ai tre del §20.6 punto 6: `E_EMAIL_AZIENDA_INESISTENTE`,
   `TECNICO`, un valore (l'identificativo passato). In `backend/apps/core/services/error_policies_generated.py`, rigenerato
   dal catalogo, e in `backend/apps/core/services/error_messages_fallback.py`.
2. **Nessun test** del backend asserisce oggi `E_VALIDAZIONE` su una bozza `AZIENDA` con un'azienda inesistente (censito in
   lettura, 2027-01-01): non c'è niente da correggere.

### 21.5 Le prove, e il piano da spuntare

Sullo scratch `zeroerp_ruoli`, in rollback (`scripts/prova_changeset.py`, col seed dei due CSV simulato):

* il pgTAP `shop/test-negozio-email-azienda-v1`: senza la correzione il caso 31-bis è rosso, con la correzione è verde. Resta
  rosso il caso 32 (chi vede la mail), da proprietario per costruzione: è un test di perimetro e gira come applicazione;
* la misura del rubinetto con la correzione: `E_VALIDAZIONE` → `PARAMETRO`, 25 punti; `E_EMAIL_AZIENDA_INESISTENTE` →
  `NOT_FOUND`, 1 punto.

- [x] La decisione di Tid e il nome del codice (2027-01-01)
- [x] Il changeSet, i due CSV, il pgTAP, la baseline, la pagina `manual/`: scritti e provati sullo scratch (2027-01-01)
- [ ] `/verifica-db`: non fatta, il commit è partito senza (Tid, 2027-01-01)
- [x] L'apply di `20261230-39` coi due CSV degli errori (Tid, 2027-01-01)
- [x] (2027-01-01) Il pgTAP `shop/test-negozio-email-azienda-v1` come applicazione: 40 casi, verde
- [x] (2027-01-01) Il rubinetto contro dbdev dopo l'apply: `E_VALIDAZIONE` non è più segnalato. Ne segnala un altro, di un
      altro cantiere: §21.7
- [x] (2027-01-01) I sei pgTAP rimasti indietro, corretti e verdi come applicazione (§21.6)
- [x] Le tre decisioni del §21.7 (Tid, 2027-01-01): scritte al §22
- [x] La doc auto-generata rigenerata (`config/funzioni/fn_email_bozza_crea`; Tid, 2027-01-01)
- [x] Il commit: nel messaggio la ragione delle due righe di baseline (2027-01-01)
- [x] Il §21.4 al team BE/FE: policy e ripiego del codice nuovo (`20e72661d`; letto dal codice il 2027-01-02)

### 21.6 I pgTAP rossi della corsa del 2027-01-01

Tid ha riportato nove file rossi. `shop/test-negozio-email-azienda-v1` è verde con `20261230-39` applicato. Degli altri otto
nessuno dipende dalla correzione di oggi: sei erano test rimasti indietro, corretti e rilanciati uno alla volta come
applicazione (verdi); due chiedono una decisione (§21.7, punti 1 e 3).

| Test | Che cosa era rosso | Perché | Correzione |
| --- | --- | --- | --- |
| `config/test-email-verbi-bozza-v1`, caso 34 | quattro verbi della bozza «senza» il guard dell'azione | da `20261229-31` lo chiamano dalla porta `config.fn_email_guard_autore` | il presidio accetta le due forme |
| `dbops/test-punti-canale-campo-v1`, caso 1 | due codici della quantità senza canale su `script.trgfn_qta_from_operativa` | da `20261229-27` li solleva `script.fn_guard_qta_operativa`, che il trigger chiama | il canale si pretende sul building block |
| `script/test-rubinetto-primo-motivo-v1`, caso 5 | 112 funzioni sull'helper, attese 103 | nove siti nuovi: sette del negozio (`20261229-29`, `-30`, `-32`), due delle fatture dell'area clienti (`20261230-31`, `-36`) | il numero e l'elenco, nel test |
| `shop/test-negozio-carrello-e-conferma-v1`, caso 26 | atteso `E_ORD_NOT_FOUND`, arriva un rifiuto senza codice | da `20261230-28` … `-30` il cliente non vede la bozza dell'operatore: il builder si ferma alla lettura | si asserisce la frase del builder |
| `pagamenti/test-distinta-numerazione-registro-v1`, casi 5 e 7 | progressivi sbagliati | il caso 5 usava «ieri», che il primo gennaio è l'anno prima | i giorni si scelgono nell'anno corrente, diversi da oggi |
| `vendite/test-fn-list-contratti-da-pushare-v1`, casi 3 … 6 | il contratto attivo non è restituito | validità scritta giugno-dicembre 2026: scaduta a capodanno | la validità segue il giorno della corsa |

Gli ultimi due non hanno a che fare col negozio: sono test col calendario scritto dentro, caduti il primo gennaio.

### 21.7 Tre decisioni per Tid — 2027-01-01

✅ Decise da Tid il 2027-01-01 e scritte al §22: il punto 1 come proposto, i punti 2 e 3 da risolvere nello stesso giro.

1. **L'entità del carrello** (`config/test-grammatica-catalogo-sorgenti-entita-v1`, casi 1, 15, 19: rosso, non toccato). La
   sorgente `CARRELLO_NEGOZIO` (giro DB 1, id 31) non ha la sua riga in `config.tipi_entita`, e la regola del catalogo è
   «ogni sorgente ha la sua entità, dichiarata `is_sorgente`». Proposta: la riga in `tipi_entita.csv` (con la chiave i18n
   al frontend, come `ARTICOLO_VENDIBILE`) e, nei casi 15 e 19, `CARRELLO_NEGOZIO` con l'assenza dichiarata di data e di
   emittente: il carrello non è un documento che si stampa. L'alternativa è che il carrello non sia una sorgente.
2. **Il rubinetto su `E_FATTURA_NON_TROVATA`** (`scripts/codici-errore-baseline.sh` contro dbdev: rosso, e lo sarà in CI).
   In `shop.fn_fattura_chiedi_mail` (`20261230-36`, brief-area-clienti-fatture-e-saldi) una sola guardia solleva il codice
   per `p_fattura_id IS NULL` e per la fattura che il cliente non ha. È il cantiere dell'altra sessione: non toccato. O la
   guardia si spezza, o l'uso è legittimo e la baseline si aggiorna con la ragione nel commit.
3. **Il legame della richiesta di mail** (`vendite/test-tipi-legami-fattura-v1`, caso 1: rosso, non toccato). La chiave
   esterna `shop.fatture_mail_richieste.fk_fatture_mail_richieste_fattura` (`20261230-34`, stesso cantiere del punto 2) non
   ha il suo tipo in `vendite.tipi_legami_fattura`: famiglia, chi lo disfa e come sono una scelta di modello.

## 22. Le tre decisioni del §21.7: l'entità del carrello, il legame della richiesta di mail, il rubinetto (DB) — 2027-01-01

I punti 2 e 3 toccano oggetti di [brief-area-clienti-fatture-e-saldi](../work-done/2027/brief-area-clienti-fatture-e-saldi.md): sono qui
perché Tid li ha decisi insieme al primo, e quel brief rimanda a questa sezione.

### 22.1 L'entità del carrello

La sorgente `CARRELLO_NEGOZIO` ha la sua riga in `config.tipi_entita` (`tipi_entita.csv`): `is_sorgente`, chiave `id`,
etichetta `config.tipi_entita.carrello_negozio`. Nel pgTAP della grammatica i casi 15 e 19 dichiarano che il carrello non
ha una data del documento né un emittente: non è un documento che si stampa.

### 22.2 Il legame della richiesta di mail

La chiave esterna di `shop.fatture_mail_richieste` verso la fattura ha il suo tipo nel vocabolario e il suo ramo nella
funzione, come chiede la guida dei legami.

| Campo | Valore | Perché |
| --- | --- | --- |
| codice | `RICHIESTA_MAIL` | — |
| famiglia | `PEZZO` | non esiste senza la fattura e muore con lei; non la scrive un passo della pipeline |
| chi la disfa | `FATTURA` | la chiave è `ON DELETE CASCADE`, e ciò che va via in cascata non ferma: è la regola della guida |
| nasce nel passo | nessuno | nasce dal gesto del cliente, come le note e il diario |
| ordine | 115 | in coda ai pezzi, dopo il diario |

Non ferma nessuna uscita, né ordinaria né di recupero o correzione: lì la fattura resta, e la richiesta con lei.

### 22.3 Il rubinetto su `E_FATTURA_NON_TROVATA`: l'uso è legittimo

`shop.fn_fattura_chiedi_mail` solleva il codice per la fattura senza id e per quella che il cliente non ha. **Non si
spezza la guardia**: la baseline si aggiorna, e la ragione va nel messaggio di commit.

- La condizione è una: «la fattura chiesta non è fra quelle che il cliente legge». Inesistente, di un altro, non inviata
  e senza id rispondono uguale di proposito, e il caso 1 di `shop/test-area-clienti-fattura-mail-v1` lo asserisce.
- Le due sorelle `shop.fn_fattura` e `shop.fn_fattura_pdf` fanno lo stesso con una forma che la misura non legge. Spezzare
  qui la guardia cambierebbe il contratto di una sola delle tre; riscriverla nella forma delle sorelle toglierebbe il
  rosso senza cambiare niente, cioè accontenterebbe la misura.
- È diverso dal §21: lì le due condizioni avevano due classi e due rimedi (un parametro che manca, un chiamante che passa
  un valore inesistente). Qui la classe è una (`NON_TROVATO`) e chi legge è lo stesso cliente.

Baseline: `E_FATTURA_NON_TROVATA` da `NOT_FOUND`, 7 punti, a `NOT_FOUND,PARAMETRO`, 21 punti (misurato su dbdev).

### 22.4 Che cosa è scritto

| Dove | Che cosa |
| --- | --- |
| `20_code/vendite/20261230-40` | `vendite.fn_fatture_legami`: il ramo `RICHIESTA_MAIL`, con lo stato della richiesta. Il resto del corpo è quello di `20261226-93`; firma, `COMMENT` e privilegi invariati |
| `80_data/sql/config/tipi_entita.csv` | la riga `CARRELLO_NEGOZIO` |
| `80_data/sql/vendite/tipi_legami_fattura.csv` | la riga `RICHIESTA_MAIL` |
| `db/baseline-codici-errore-famiglie.tsv` | la riga di `E_FATTURA_NON_TROVATA`, a mano |
| `db/pgtap/config/test-grammatica-catalogo-sorgenti-entita-v1.sql` | `CARRELLO_NEGOZIO` nei casi 15 e 19, con l'assenza dichiarata |
| `db/pgtap/shop/test-area-clienti-fattura-mail-v1.sql` | il caso 7-bis: la richiesta fra i legami della fattura, pezzo che non ferma; il piano passa da 28 a 29 |
| guide e pagine `manual/` | `legami-della-fattura` (i pezzi); `vendite/manual/tipi_legami_fattura`, `vendite/manual/fn_fatture_legami`, `shop/manual/fatture_mail_richieste` |

Guide (`scripts/guide_coinvolte.py`): `legami-della-fattura` era **indietro** (non nominava la richiesta fra i pezzi),
aggiornata. `sorgente-polimorfa`, `negozio-area-clienti`, `fatturazione` e la nota `catalogo/_note-partizioni` sono
**coerenti**: non elencano le entità né i tipi di legame. Le altre guide trovate nominano `config.sorgenti` per altro.

### 22.5 Richiesta al team BE/FE

1. **La chiave i18n** `config.tipi_entita.carrello_negozio` nei due locales, come `config.tipi_entita.articolo_vendibile`
   (§19.5, punto 3): fino ad allora `scripts/check_i18n_keys.py` è rosso anche per questa.
2. **La scheda «Legami» della fattura** mostra da sé il tipo nuovo: backend e frontend non tengono un elenco dei tipi.
   Niente da fare, da guardare a video su una fattura che il cliente ha chiesto per mail.

### 22.6 Le prove, e il piano da spuntare

Sullo scratch `zeroerp_ruoli`, in rollback (`scripts/prova_changeset.py`, col seed dei due CSV simulato):

* `config/test-grammatica-catalogo-sorgenti-entita-v1`: 22 su 22;
* `vendite/test-tipi-legami-fattura-v1`: il caso 1 torna verde; resta rosso il 6 (la porta del vocabolario), da
  proprietario per costruzione;
* `shop/test-area-clienti-fattura-mail-v1`: il 7-bis è rosso senza il changeSet e verde con; resta rosso il 10 (il cliente
  non legge la tabella), da proprietario per costruzione.

- [x] Le tre decisioni di Tid (2027-01-01)
- [x] Il changeSet, i due CSV, i pgTAP, la baseline, guida e pagine `manual/`: scritti e provati sullo scratch (2027-01-01)
- [ ] `/verifica-db`: non fatta, il commit è partito senza (Tid, 2027-01-01)
- [x] L'apply di `20261230-40` con `tipi_entita.csv` e `tipi_legami_fattura.csv` (Tid, 2027-01-01)
- [x] I tre pgTAP come applicazione: verdi (Tid, 2027-01-01)
- [x] (2027-01-01) Il rubinetto contro dbdev: 212 codici presidiati, zero accumuli
- [x] La doc auto-generata rigenerata (`vendite/funzioni/fn_fatture_legami`; Tid, 2027-01-01)
- [x] Il commit: nel messaggio la ragione della riga di baseline di `E_FATTURA_NON_TROVATA` (§22.3; 2027-01-01)
- [ ] Il §22.5 al team BE/FE: il punto 1 (la chiave `config.tipi_entita.carrello_negozio` nei due locales) è fatto il
      2027-01-01, col giro BE/FE delle fatture; resta il punto 2, da guardare a video

## 23. Giro BE/FE — il §19.5 e il §20.6 — 2026-12-31

⚠️ Sezione rimessa il 2027-01-02. Il team BE/FE l'aveva scritta come §21 (`7b9bd6436`); lo stesso numero l'aveva
preso la sessione DB per la correzione della CI, e il merge del 2027-01-01 (`a6af0f468`) ha tenuto la sola sezione DB.
Il testo è quello del commit, rinumerato: dove la testata diceva «§21» per questo giro, ora dice «§23».

Scritto dal team BE/FE (`dev/backend-tid`) dopo l'apply dei tredici changeSet. Committato il 2027-01-01
(`7b9bd6436`, §23.7), non guardato a video.

### 23.1 Il §19.5: il canale dell'ordine e il picker

| Punto | Che cosa è scritto |
| --- | --- |
| 1 | `_SQL_ORDINI` di `apps/portale/db/negozio_repository.py` nomina `canale_origine`: esce su ogni riga di «I miei ordini» |
| 2 | Il dettaglio e la risposta della conferma lo portano già (jsonb del DB). A video il segno «Inserito da» è un componente solo, `OrdineInseritoDa`, sulla card dell'elenco e in testa al dettaglio: compare coi canali diversi da `SHOP`, e senza canale non compare (non si deduce) |
| 3 | `VendibileDrawer` passa `documento="ARTICOLO_VENDIBILE"` all'`ArticoloLookup`, senza `documentoId`. Le due chiavi sono nei due locales; `shop.vetrina.hint_articolo` è riscritto: dice che l'escluso resta in elenco col motivo |
| 4 | `E_ARTICOLO_OBSOLETO` arriva dalla rotta com'è (409, campo `articolo_id`): niente da scrivere, c'è il test |
| 5 | Censimento. Backend: la sola descrizione del parametro `documento` in `apps/catalogo/api/views.py`, aggiornata; nessuno pretende `documento_id` (view, service e repository lo hanno facoltativo, e il test passa dalla rotta senza). Frontend: nessun elenco dei documenti del picker (ogni chiamante passa il suo); `core/bersagli.js` non prende `ARTICOLO_VENDIBILE`, perché nessun rifiuto lo manda come bersaglio, e lo dice nel commento dei tipi lasciati fuori |

### 23.2 Il §20.6: la mail d'azienda

| Punto | Che cosa è scritto |
| --- | --- |
| 1 | `AMBITO` di `negozio_invio_service.py` è `AMBITO_AZIENDA` (costante nuova in `email_constants.py`), per la conferma e per l'avviso. `rispondi_a` non si passa |
| 2 | `EmailRepository.get_log`, `list_log` e `get_outbox` rendono `rispondi_a`. `spedisci_riga_registro` lo passa a `_send_smtp`: `Reply-To` è quello della riga, se c'è, altrimenti `email_reply_to` dell'account. La stampa a console lo dice |
| 3 | `E_EMAIL_AZIENDA_SENZA_INDIRIZZO` cade nel ramo che c'era già (`_registra_errore`): la riga conta il tentativo, con la frase e il codice. Nessun codice in più nel service |
| 4 | Il rifiuto dell'interruttore arriva da `translate_db_errors` com'è: 409, campo `aperta_negozio`, bersaglio `SOGGETTO`. In `EmittenteFiscaleUtilitiesTab.vue` non c'è niente da scrivere: salva con `execute`, che dai bersagli costruisce da sé il pulsante «Apri» sulla scheda del soggetto. Vale anche alla nascita della riga (`POST`) |
| 5 | `E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO` arriva dal service dei contatti com'è: 409, campo `email`, bersaglio `SOGGETTO`. È lo stesso percorso di `E_SOGGETTO_NO_CONTATTI`, che è differito da prima |
| 6 | I tre codici: policy rigenerata dal catalogo (`error_policies_generated.py`, 1555 voci) e ripiego senza segnaposto in `error_messages_fallback.py` |
| 7 | `AZIENDA` è in `AMBITI_EMAIL`, il mirror dei due `CHECK`: `test_email_outbox_ambito_guardrail` era rosso senza. `apps/config/models.py` e `frontend/src/core/constants.js` non elencano gli ambiti delle mail: niente da aggiungere. In `EmailDocumentoDrawer.vue` la scelta dell'ambito è già spenta su una bozza che non è né di reparto né personale |
| 8 | Le fixture non cambiano: `dbops.fn_pgtap_crea_emittente_operatore` e `dbops.fn_pgtap_crea_mondo_negozio` fanno nascere l'azienda con un'email, e i test che accendono `aperta_negozio` erano verdi dopo l'apply |
| 9 | Censimento dei lettori dell'ambito. Backend: chi decide dall'ambito distingue `SISTEMA` da tutto il resto (`insert_log`, `update_log_stato`, la rotta `prepare`), e una mail `AZIENDA` prende la porta delle mail d'azienda; l'unico ramo su `REPARTO` chiede un reparto a chi lo sceglie. Nessuno conta sul fatto che l'autore veda la mail: `prepare_draft` rilegge la bozza come utente tecnico, che lavora dentro l'azienda (test 5 e 7 di `test_negozio_invio_db`). Il filtro «solo le mie» è una scelta di chi guarda: le mail del negozio non sono di nessun operatore. Frontend: nessuno legge l'ambito per decidere, oltre al drawer del punto 7 |
| 10 | Nessun test del backend sposta il predefinito dell'azienda a negozio aperto. I due test nuovi chiamano subito il solo guard dell'email, per nome, e non `SET CONSTRAINTS ALL IMMEDIATE` |

In più, non chiesto: il dettaglio di una mail (`EmailLogDettaglioDialog.vue`) mostra «Risposte a» quando la riga porta `rispondi_a`.

### 23.3 Le prove

Sul database vero (`ZEROERP_TEST_DB_E2E=1`), 206 test dei moduli toccati, verdi:

- `apps/portale/tests/db/test_negozio_invio_db.py`, due casi nuovi: la mail nasce `AZIENDA` col «rispondi a» dell'azienda su bozza e registro, e la legge l'operatore che non l'ha scritta (7); l'azienda senza indirizzo è un tentativo non riuscito col codice, e il giro non cade (8);
- `apps/anagrafiche/tests/db/test_emittente_utility_gestita_db.py`, due casi nuovi: il negozio non si apre senza l'email, in modifica e alla nascita, con codice, status, campo e bersaglio (10); a negozio aperto l'email non si toglie né modificando né cancellando il contatto, e a negozio chiuso sì (11);
- `apps/shop/tests/db/test_vetrina_db.py`, un caso nuovo dalle rotte: il picker ammette la merce, tiene il servizio in elenco col motivo, e la PUT rifiuta lo stesso articolo; il ritirato non entra con una riga nuova (6);
- `apps/portale/tests/db/test_negozio_db.py`: `canale_origine` vale `SHOP` in elenco, dettaglio e conferma;
- `apps/core/tests/db/test_email_bozza_invio_db.py`: `AZIENDA` chiesto da una persona è `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` dalle tre porte della bozza (modifica, stampa, template).

Senza database: `test_email_service` 21b e 21c (quale `Reply-To` parte, e che arriva dalla riga). `genera_error_policies --check`, il pre-commit sui file del giro (ruff, chiavi i18n, licenze) e il cancello di mypy: puliti. Frontend: `npm run guards`, eslint, e gli spec di `portale/` e `negozio/` (82): il segno «Inserito da» coi cinque casi del canale e col nome dalla cornice, il documento passato al picker.

### 23.4 A Tid, da confermare

1. **Il nome in «Inserito da».** È quello dell'azienda da cui si entra nell'area (la stessa lettura del marchio in alto, offerta dalla cornice alle pagine): gli ordini che il cliente legge sono della stessa azienda della sua veste. L'ordine non porta un nome suo. Se il nome non si legge il segno dice «Inserito dall'azienda». Il segno è lo stesso per `ADMIN` e per `PORTALE`.
2. **La rotta `POST /core/email/prepare/` accetta `AZIENDA` nel vocabolario** e lo lascia rifiutare al DB (`E_EMAIL_BOZZA_AMBITO_NON_AMMESSO`, tecnico). La regola resta in una sede; nessuno schermo lo propone. **Deciso da Tid il 2027-01-01, dopo `/verifica`: no.** Dal DB il rifiuto era un 500, e l'OpenAPI e la frase del 400 proponevano il valore. La rotta dichiara i soli ambiti che si possono chiedere (`AMBITI_BOZZA_DA_ROTTA` in `email_constants.py`: tutti meno `AZIENDA`) e risponde `400 E_EMAIL_OP` sul campo `ambito`; il cancello resta il DB. Test: `test_l_ambito_azienda_non_si_chiede_dalla_rotta`.
3. **«Risposte a» nel dettaglio della mail**, aggiunto senza che il §20.6 lo chiedesse.

### 23.5 Che cosa non è provato

- ⚠️ **Niente è stato guardato a video**: il segno sulla card e in testa al dettaglio (390 px e largo, nei due temi), il picker di «Metti in vendita» con un articolo escluso, il rifiuto dell'interruttore col pulsante sulla scheda del soggetto, «Risposte a» nel dettaglio di una mail.
- Nessuna mail vera: il `Reply-To` è provato sul messaggio composto, non su una casella.
- `EmailLogDettaglioDialog.vue` non ha uno spec: la riga nuova è passata solo dal lint.
- Il backend di sviluppo è stato ricaricato alle 19:33 del 2026-12-31, dopo l'ultima modifica.

### 23.6 Guide verificate — 2026-12-31

`scripts/guide_coinvolte.py` sui file e sugli oggetti del giro (tredici guide). `gestione-mail` **guida indietro** in un passo («La bozza è dell'utente tecnico», ambito `OPERATORE`), aggiornato; la sua sezione sull'ambito `AZIENDA` era avanti e ora è **coerente**. `negozio-area-clienti` (§3, §6.4, §8) era avanti sul software (§20.6) e ora è **coerente**. Le altre undici (`uso-di-obsoleto`, `gestione-degli-indirizzi`, `gestione-ordini`, `gestione-dei-contatti`, …) **non sono state rilette**: lo script le trova per oggetti del DB che questo giro legge e non cambia, e le ha verificate il giro DB (§19.6, §20.7). Doc del backend aggiornata: `core/manual/api_email`, `portale/manual/api_negozio`, `shop/manual/api_negozio_operatore`, `anagrafiche/manual/api_emittenti_fiscali`.

### 23.7 La revisione e il commit — 2027-01-01

`/verifica` sul codice non committato: nessun difetto nel giro, una scelta portata a Tid e decisa lo stesso giorno (§23.4, punto 2: `AZIENDA` dalla rotta `prepare` è un 400 sul campo, col suo test). Doc delle API completata in tre punti: `ARTICOLO_VENDIBILE` in `catalogo/manual/api_catalogo`, `E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO` in `anagrafiche/manual/api_soggetti` e `api_contatti_ruolo`. Rilanciati sul database vero i moduli toccati, verdi. Commit `7b9bd6436` su `dev/backend-tid`, senza push.

---
{% include-markdown "signature-core.md" %}
