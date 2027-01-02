# Brief — L'area clienti: le fatture e che cosa resta da pagare

## ✅ Chiuso il 2027-01-02

**Chiuso su richiesta di Tid.** DB, backend e frontend sono fatti: le fatture e i saldi nell'area clienti, la mail su
richiesta, «Dichiara inviata» sulla fattura e sul lotto. Il giro DB è applicato e committato (§10.5, §10.8), il primo giro
BE/FE pure (`20e72661d`, §10.7).

**Resta il collaudo a video**, che ha il suo copione:
[collaudo-in-app-fatturazione](../../work-in-progress/collaudo-in-app-fatturazione.md). Un difetto trovato lì apre un brief
nuovo. La suite intera è di Tid.

**Committati insieme** alla chiusura: il pulsante «Dichiara inviate» sul lotto (§10.8, «Giro BE/FE della riga 5-ter») con la correzione della
`/verifica`, l'archiviazione di questo brief e il copione.

**Decisioni.** Nessuna aperta. Le scelte L-1 … L-4 e T-1 … T-4 (§10.8) restano come sono scritte: Tid ha chiuso il brief senza
cambiarle; T-2, la voce nel menu di ogni lotto, si guarda a video nel copione (2.5). D-F22 è chiusa: i rossi letti come
applicazione erano test rimasti indietro, corretti e verdi
([brief-negozio-area-clienti](../../work-in-progress/brief-negozio-area-clienti.md) §21.6).

**Fuori da questo lavoro:** il pagamento online (D-S3) e l'invio allo SDI (F-7).

## 0. Il piano da percorrere

> ⚠️ L'ordine dei passi è quello del **§10.3** (2026-12-31): un giro DB e un giro BE/FE. Le voci qui sotto restano
> come elenco di ciò che va fatto.

- **Fase 0 — Le decisioni** (Tid)
  - [x] Il disegno dei quattro schermi e D-S3 — 2026-12-29
  - [x] Le decisioni sulla pagina, D-F1 … D-F6 — 2026-12-30
  - [x] Lo scarico del PDF (R-14 del negozio, Q-22) — applicato il 2026-12-30
  - [x] D-F7 … D-F13 e P-1 (§5, §6.1) — 2026-12-31
- **Fase 1 — DB** (§6)
  - [x] Chi vede che cosa: la regola in una sede sola, nella policy e nelle letture (R-F3) — 2027-01-01 (§10.5)
  - [x] Lo stesso per gli ordini: la regola «fuori dalla bozza» nelle sei policy (D-F11) — 2027-01-01 (§10.5)
  - [x] Le letture: totali, elenco, dettaglio (R-F2) — 2027-01-01 (§10.5)
  - [x] La mail su richiesta: la tabella, il verbo, il terzo lavoro del processo (R-F4) — 2027-01-01 (§10.5)
  - [x] I pgTAP del §7, la postura, i registri — 2027-01-01 (§10.5)
  - [x] `/verifica-db` — 2027-01-01 (§10.5, in fondo)
  - [x] Apply, pgTAP come applicazione, doc rigenerata, commit — 2027-01-01
- **Fase 2 — BE/FE** (§8)
  - [x] Le rotte: totali, elenco, dettaglio, richiesta della mail — 2027-01-01 (§10.7)
  - [x] Il processo delle mail: il terzo lavoro — 2027-01-01
  - [x] Le pagine, con la voce «Fatture» nella barra — 2027-01-01
  - [x] La prova «zero righe, non 403» e la regola della cache (A-4) — 2027-01-01
  - [x] «Dichiara inviata» sulla fattura, lato operatore — 2027-01-01
  - [x] «Dichiara inviate» sul lotto: la rotta sul verbo del lotto e il pulsante — 2027-01-02 (§10.8)
- **Fase 3 — Doc e collaudo** (§9)
  - [x] Le guide indietro, aggiornate nel giro che le tocca — 2027-01-01 (la guida degli accessi)
  - [x] La guida d'uso della pagina (A-5) — 2027-01-01, `docs/it/uso/area-clienti-fatture.md`
  - Il collaudo a video: nel suo copione, `collaudo-in-app-fatturazione`
  - [x] Archiviazione in `work-done/` — 2027-01-02

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-31, su richiesta di Tid.
> **A chi:** Tid; poi la sessione DB e il team BE/FE.
> **Origine:** [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §11.1, che tiene le decisioni D-S3 e
> D-F1 … D-F6 e le richieste R-F1 … R-F4. Da qui in poi il lavoro si segue in questo brief.
> **Brief vicini verificati:**
>
> - [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §11.1: è l'origine. Resta la sede delle decisioni
>   già prese; non è un piano di lavoro;
> - [brief-negozio-area-clienti](../../work-in-progress/brief-negozio-area-clienti.md): ha già fatto lo scarico del PDF (R-14, §17) e ha
>   passato qui la mail su richiesta (Q-23, §16.2). Tiene il processo delle mail che R-F4 riusa (§3.5, §14.4) e la
>   base dell'area clienti nel frontend (§5.1). Non copre le letture delle fatture né i saldi;
> - [brief-incassi-riconciliazione-rate-promemoria](../../work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md) §3.3: «le
>   scadenze nel portale clienti», mai iniziate. **Assorbite qui**: sono la stessa pagina. Le due avvertenze del suo
>   §3.4 valgono anche per il cliente (§3);
> - [brief-fe-negozio-interfaccia](../../work-in-progress/brief-fe-negozio-interfaccia.md) e la
>   [bozza a video](../../work-in-progress/allegati/negozio-bozza-interfaccia/README.md): i quattro schermi approvati.
>
> **Guide verificate** (2026-12-31, lette le sezioni che il lavoro tocca, non le guide intere):
>
> | Guida | Esito |
> | --- | --- |
> | [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md), «I saldi» e «Chi vede che cosa» | **coerente**: i numeri vengono dalla base unica dei saldi, e «in lavorazione» al cliente non si mostra |
> | [fatturazione](../../../guide/fatturazione.md), gli stati della fattura | **coerente**, ed è da lì che nasce il primo fatto del §4 |
> | [negozio-area-clienti](../../../guide/negozio-area-clienti.md) §6.4, §8, §11 | **guida indietro**: dice che la fattura per mail su richiesta non c'è, e nomina la sola bozza fra le fatture che il cliente non trova. Si aggiorna nel giro DB |
> | [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) §5.1, §7.2, §12 | **guida indietro, aggiornata**: «il cliente vede tutto» precisato nel giro DB; il 2027-01-01 il giro BE/FE ha tolto le fatture dall'elenco del non costruito (§12) e scritto nel §7.2 la strada delle fatture e la regola della cache |
> | [gestione-mail](../../../guide/gestione-mail.md), «La mail di un documento stampato» | **guida indietro**: nasce una terza mail preparata da un processo |
> | [documenti-e-stampe](../../../guide/documenti-e-stampe.md) | **coerente** per ciò che ne riporta la guida del negozio (la stampa esce con la regola della mail) |
> | [termini-di-pagamento](../../../guide/termini-di-pagamento.md) | **coerente**: le rate nascono come prima; le letture le leggono soltanto |
> | [legami-della-fattura](../../../guide/legami-della-fattura.md) | **coerente**: «un invio allo SDI già partito» ferma recupero e correzione, e una fattura dichiarata inviata è un invio partito |
> | [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) §2.3 | **guida indietro, aggiornata** il 2026-12-31: l'azione `dichiara_fatture_inviate` nell'elenco |
> | [integrazione-ai](../../../guide/integrazione-ai.md) | **coerente**: le rotte nuove sono del cliente, e l'assistente è dell'operatore. Se «Dichiara inviata» deve avere un tool lo valuta il team BE (§8) |
> | [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md), il contatto predefinito con una mail | **guida indietro, aggiornata** il 2027-01-01: la regola la usa anche la bozza che il processo prepara da un documento (D-F21) |
> | [pgtap-come-si-scrive-un-test](../../../guide/pgtap-come-si-scrive-un-test.md), i builder | **guida indietro, aggiornata** il 2026-12-31: la fixture `dbops.fn_pgtap_fattura_inviata` |
> | [processi-automatici-classe-e-identita](../../../guide/processi-automatici-classe-e-identita.md), il lavoro riconosciuto dalla funzione | **guida indietro, aggiornata** il 2027-01-01 dalla `/verifica-db`: le mail del lavoro sono tre |
> | [righe-del-documento](../../../guide/righe-del-documento.md), le note che il cliente legge | **coerente**: «le note da stampare dei suoi ordini e delle sue fatture»; quali documenti legge lo dice la guida degli accessi |
> | [gestione-ordini](../../../guide/gestione-ordini.md) §2.4, [emittenti-fiscali](../../../guide/emittenti-fiscali.md) (valuta), [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md) | **coerenti**: non dicono che cosa il cliente legge di un ordine in bozza, né ammettono una fattura senza valuta |
> | le altre che `scripts/guide_coinvolte.py` trova sui changeSet (automazione-db, contratto-guc-app, risorse-umane-e-accessi e quelle a uno-cinque oggetti) | **coerenti**: l'oggetto in comune è letto o chiamato, non cambiato |

---

## 1. Che cosa si costruisce

Il cliente che entra nell'area clienti trova una voce **«Fatture»**. In testa legge quanto gli resta da pagare e
quanto di quel totale è già scaduto. Sotto c'è l'elenco delle sue fatture, che può restringere a quelle da pagare, alle
sole scadute o a un periodo. Di ogni fattura apre il dettaglio (rate, pagamenti ricevuti, importi), scarica il PDF, e
può chiedere di riceverlo per mail.

Non paga da qui: vede, e paga come ha sempre fatto (D-S3).

La pagina serve anche a chi non ha il negozio: è dell'area clienti, non del negozio.

## 2. Che cosa è già deciso

Le decisioni stanno nell'[analisi](../../work-in-progress/analisi-modello-area-clienti.md) §11.1 e nel
[brief del negozio](../../work-in-progress/brief-negozio-area-clienti.md) §16.2. Qui una riga ciascuna.

| # | Decisione | Data |
| --- | --- | --- |
| D-S3 | Niente pagamento online: si vede che cosa resta | 2026-12-29 |
| D-F1 | L'IBAN dell'azienda non si mostra. Il riquadro «Come pagare» del disegno cade | 2026-12-30 |
| D-F2 | In testa il totale da pagare e lo scaduto: due aree che portano all'elenco già filtrato | 2026-12-30 |
| D-F3 | Un elenco solo. Per ogni fattura: numero, data, scadenza, importo da pagare, modalità di pagamento, download | 2026-12-30 |
| D-F4 | I filtri: tutte, da pagare, scadute, e il periodo sulla data della fattura | 2026-12-30 |
| D-F5 | Il PDF si scarica, e si può chiedere per mail. La mail va al contatto già in anagrafica | 2026-12-30 |
| D-F6 | Accanto al totale: «Situazione al {data}. I pagamenti più recenti potrebbero non essere ancora registrati.» | 2026-12-30 |
| Q-22 | Il PDF di una fattura esce solo dopo l'invio allo SDI | 2026-12-30 |
| Q-23 | La mail su richiesta si fa qui, con le letture | 2026-12-30 |

Regole del disegno che restano: totali, residui e «scaduto» li calcola il database.

**Regola del disegno ritirata** (Tid, 2026-12-31, D-F10): «una fattura con l'addebito diretto dice "Addebito" e non
invita a pagare». La fattura mostra la descrizione della sua modalità di pagamento; il suo stato è «da pagare» o
«scaduta» come le altre, e il suo residuo sta nel totale.

## 3. Che cosa esiste già

Letto il 2026-12-31 sul catalogo di dbdev e sulla doc auto-generata.

| Che cosa | Dove | Che cosa garantisce | Chi lo prova |
| --- | --- | --- | --- |
| Il cliente legge le fatture dei suoi conti | policy `rls_fatture_ba_ownership` | il perimetro sui conti. **Non guarda lo stato** (§4, F-1) | `rls/test-rls-movimenti-cliente-v1`, `shop/test-negozio-pdf-e-periodo-v1`; un test suo sulla sola tabella madre non l'ho trovato |
| Lo stesso sulle tabelle figlie: righe, rate, riepiloghi IVA, indirizzi, SDI, fondi, atti, rettifiche, log, note | dodici policy `rls_…_ba_ownership` | il conto della fattura madre | `rls/test-rls-fatture-satelliti-functional` (caso 12, il cliente che non è il proprietario), `rls/test-rls-fatture-residuo` (casi 10 … 13) |
| Il cliente legge i movimenti registrati sulle sue fatture | `rls_vendite_movimenti_ba_ownership` | non vede distinte né righe in lavorazione | `rls/test-rls-movimenti-cliente-v1` |
| I saldi di N fatture e di N rate | `pagamenti.fn_get_saldi_fatture`, `fn_get_saldi_rate` | la base unica: la somma delle rate è il saldo del documento. L'app le può già chiamare | i pgTAP di `pagamenti` |
| Lo scarico del PDF | `shop.fn_fattura_pdf`, `shop.fn_stampa_scaricabile` | del cliente, non in bozza, inviata allo SDI, la stampa giusta | `shop/test-negozio-pdf-e-periodo-v1` |
| La rotta del PDF | `GET /api/v1/portale/fatture/<id>/pdf/` (`FatturaPdfView`) | — | lato BE |
| Un elenco a pagine del cliente, col periodo | `shop.fn_ordini`, su `shop.fn_ordini_del_cliente` | il modello da seguire per l'elenco delle fatture | `shop/test-negozio-pdf-e-periodo-v1` |
| Un processo che prepara mail per conto del cliente | `invia_conferme_negozio`, con `shop.fn_invio_lavoro` e i suoi quattro verbi | la bozza legata prima della conferma, i tentativi, lo stato. Ha un utente tecnico per ogni azienda attiva, non solo per quelle col negozio | `shop/test-negozio-invio-mail-v1` |
| «Si può spedire?» per una stampa | `script.fn_motivo_stampa_non_spedibile` | stampa superata, fattura non inviata allo SDI | `documenti/test-stampa-non-spedibile-v1` |

Dal brief degli incassi (§3.4) due avvertenze che valgono anche qui:

1. i numeri vengono **dalla base unica dei saldi**, mai da una somma scritta apposta per la pagina;
2. «da pagare» guarda il **residuo**, non l'incassato: una rata chiusa da un fondo o da una compensazione è a posto.

## 4. Che cosa non era nella richiesta

Sette fatti letti sulla struttura. Ognuno dice dove porta.

**F-1 — Escludere le bozze non basta.** La fattura ha due stati prima di essere un documento fiscale: la bozza e
«emessa». In «emessa» non ha ancora un numero, ha già le rate, e può tornare in bozza o essere cancellata col lotto
([fatturazione](../../../guide/fatturazione.md)). R-F3 nomina solo la bozza: una fattura «emessa» passerebbe, col suo
importo fra il «da pagare». Lo stato porta già il segno giusto, `congela_fiscale`: vero dalla numerazione in poi.
La regola da scrivere è «il cliente vede le fatture fiscali», non «tutte tranne le bozze». → D-F7, D-F8.

**F-2 — Lo scarico del PDF distingue già una fattura «emessa» da una che non esiste.** `shop.fn_fattura_pdf` esclude
il solo stato iniziale. Su una fattura «emessa» risponde «PDF non disponibile» invece di «non trovata»: dice al
cliente che lì c'è qualcosa. Si corregge nel giro, facendole chiedere la stessa regola delle letture.

**F-3 — Lo stesso vale per le tabelle figlie.** Le dodici policy guardano il conto della fattura madre, non il suo
stato: le rate di una fattura «emessa» il cliente le leggerebbe. Per questo la regola va nella policy e non solo
nelle letture (§6.2).

**F-4 — L'«addebito diretto» non ha una sede.** La fattura porta la modalità di pagamento
(`config.modalita_pagamento`: bonifico, RID, SEPA Direct Debit, domiciliazione…), ma il catalogo ha solo codice e
descrizione. Niente dice quali modalità sono un addebito. Un elenco di codici scritto dentro una funzione sarebbe
una regola nascosta. La modalità sulla fattura è facoltativa: va previsto il caso senza. → D-F10, che ha tolto il
bisogno: si mostra la descrizione, senza distinguere.

**F-5 — Nell'elenco ci sono anche note di credito e note di debito**, e una nota di credito può avere un residuo
**a credito** del cliente. Il disegno la mostra già («Nota 51/2026, − € 45,75»). Resta da dire se quel credito scala
il totale da pagare. → D-F9.

**F-6 — La valuta sta sulla fattura.** Il modello ammette fatture in valute diverse sullo stesso conto: un totale
solo le sommerebbe. Le letture rendono i totali **per valuta**; lo schermo ne mostra una riga per ciascuna.

**F-7 — Finché l'invio allo SDI non è costruito, PDF e mail restano spenti.** È il residuo già scritto di
`brief-db-be-residui-fattura-numerata` («nessuna stampa di fattura per mail finché l'invio SDI non scrive
`INVIATA`»), e Q-22 l'ha portato sullo scarico. Non è un difetto di questo lavoro. Pesa su D-F7: con la strada (b)
resterebbe vuoto anche l'elenco.

**F-8 — Gli ordini hanno la stessa forma di F-1 e F-3.** `rls_ordini_cliente_ownership` e le cinque policy delle
figlie (note, indirizzi, righe, componenti, evasione) guardano veste e conto, non lo stato. La bozza la esclude la
sola lettura `shop.fn_ordini_del_cliente`, con la regola scritta dentro. → D-F11: si allinea in questo giro.

## 5. Le domande a Tid

**Decise il 2026-12-31: valgono le proposte**, con due eccezioni. D-F11: gli ordini **entrano** in questo giro
(§6.2). D-F10: né (a) né (b), **a video va la descrizione della modalità di pagamento**; la decisione è sotto la
tabella.

| # | Domanda | Proposta |
| --- | --- | --- |
| D-F7 | **Da quando il cliente vede una fattura?** (a) da quando è numerata; (b) da quando è inviata allo SDI | **(b).** Finché non è inviata il numero si può liberare e la fattura può cambiare: è la ragione per cui il PDF non esce (Q-22), e l'elenco mostra le stesse cose del PDF, numero, data e importo. Con (a) il cliente potrebbe leggere fra il «da pagare» una fattura che poi sparisce. Il costo di (b) è F-7: la pagina resta vuota finché lo SDI non è costruito. Con (a) si vedrebbe subito l'elenco, col PDF spento |
| D-F8 | **La fattura annullata si mostra?** | **No.** Non è un debito e non ha un PDF che esce. Chi ha ricevuto una fattura poi stornata vede la fattura e la sua nota di credito |
| D-F9 | **Un credito del cliente scala il totale da pagare?** | **No.** Il totale è la somma dei residui da pagare; il credito si legge sulla riga della nota. Compensare è un gesto dell'operatore, registrato ([gestione dei pagamenti](../../../guide/gestione-dei-pagamenti.md), «La compensazione»): finché non lo fa, il cliente deve l'intero. Se lo si vuole in testa, una terza cifra «a tuo credito» accanto alle due |
| D-F10 | **Dove sta il segno «addebito diretto»?** (a) una colonna sul catalogo delle modalità di pagamento; (b) dedotto da un mandato SEPA attivo sul conto | **(a).** La fattura dice come si paga con la sua modalità, fissata all'emissione. Un mandato può essere revocato dopo, e la fattura già emessa resta da addebitare o no secondo ciò che porta scritto. Quali modalità sono un addebito lo dice Tid nel CSV (propongo RID, SEPA Direct Debit e le domiciliazioni) |
| D-F11 | **La regola «che cosa vede il cliente» va nella policy?** E gli ordini si allineano nello stesso giro? | **Sì alla policy, per le fatture e le figlie** (§6.2). Per gli ordini la proposta era «non in questo giro». **Deciso da Tid: gli ordini in questo giro** |
| D-F12 | **La mail su richiesta: quante volte, e che cosa legge il cliente?** | Una richiesta aperta per fattura: finché è in corso il pulsante è spento. Dopo l'esito se ne può fare un'altra. Il cliente legge «te l'abbiamo inviata il …» oppure «non siamo riusciti a inviarla», senza l'indirizzo. Senza un contatto con la mail il pulsante è spento col motivo. Nel primo giro l'operatore non ha un gesto per farla ripartire: riprova il cliente |
| D-F13 | **Lo schermo «Da pagare, rata per rata» cade?** | **Sì**: è la lettura che do di D-F3 («un elenco solo»). Le rate si leggono nel dettaglio. Se invece resta, serve una lettura in più |

**D-F10 — decisa da Tid il 2026-12-31.** La domanda chiedeva dove tenere una casella «è un addebito diretto» su
ogni modalità di pagamento, per scrivere al cliente «la addebitiamo noi» invece di «da pagare». Tid ha scelto una
terza strada: **a video va la descrizione della modalità** che la fattura porta (`config.modalita_pagamento`), la
stessa del PDF. Niente colonna nuova, niente elenco da tenere. Che cosa cade, saputo e accettato: l'etichetta
«Addebito», e il totale da pagare comprende anche le fatture che verranno addebitate. A coprire il dubbio c'è il
testo di D-F6 accanto al totale, che mette il frontend. La casella si può aggiungere dopo senza rifare le letture.

## 6. Giro DB

Niente è scritto. I nomi sono provvisori: si fissano scrivendo, e il contratto del §6.4 li riporta.

### 6.1 La scelta fatta scrivendo

| # | Scelta | Perché |
| --- | --- | --- |
| P-1 | Le funzioni nuove nascono nello schema `shop` | lì stanno già lo scarico del PDF e i pezzi che servono (la veste della sessione, il processo delle mail). Il nome dello schema è stretto: la pagina serve anche a chi non ha il negozio. Uno schema nuovo vorrebbe i suoi registri e la sua postura. **Confermata da Tid il 2026-12-31** |

### 6.2 Chi vede che cosa (R-F3)

La risposta che R-F3 chiedeva al team DB: **nella policy, e con una regola in una sede sola**.

- una funzione che dice se una fattura è fra quelle che un cliente legge (lo stato, secondo D-F7 e D-F8);
- la policy `rls_fatture_ba_ownership` la chiede, e così le dodici delle figlie, che oggi risolvono il solo conto;
- la chiedono anche le letture del §6.3 e `shop.fn_fattura_pdf` (F-2), che girano coi privilegi del proprietario e
  la policy non la incontrano.

**Gli ordini (D-F11, F-8).** Stessa forma, regola diversa: per gli ordini la regola c'è già ed è «fuori dalla
bozza», annullati compresi. Non cambia: si sposta. Nasce la funzione gemella per l'ordine,
`rls_ordini_cliente_ownership` e le cinque policy delle figlie la chiedono, e `shop.fn_ordini_del_cliente` la chiede
al posto del confronto che oggi porta scritto. Il carrello non è toccato: è una tabella sua, e la bozza d'ordine è
solo dell'operatore.

Perché nella policy: è una regola di perimetro. Vale per ogni lettura di oggi e di domani, e la
[guida degli accessi](../../../guide/architettura-multi-face-auth.md) §7.2 prevede che una rotta del portale possa usare
gli stessi service dell'operatore contando sulla policy.

⚠️ È una **garanzia che si stringe**, e va censita come una ritirata: chi oggi, con la veste cliente, conta di
leggere una fattura non fiscale o un ordine in bozza (pgTAP del perimetro, viste, funzioni). Il censimento lato DB è il primo passo del
giro; quello applicativo lo fa la sessione DB in lettura e finisce nel §8.

⚠️ Diciannove policy toccate, tredici delle fatture e sei degli ordini: prima di scriverle si rilegge la sezione sulle prestazioni delle
[linee guida SQL](../../../linee-guida-sql.md) (§13), e il costo si misura sul piano della query, non a occhio.

### 6.3 Le letture (R-F2)

| Lettura | Che cosa rende |
| --- | --- |
| **I totali** | per valuta: il totale da pagare, lo scaduto, e il giorno a cui valgono (D-F6). Su tutte le fatture della veste |
| **L'elenco** | una pagina, dalla più recente. Filtri: tutte, da pagare, scadute; il periodo sulla data, estremi compresi. Il conto delle righe segue i filtri |
| **Il dettaglio** | la fattura, le rate col loro stato, i pagamenti ricevuti, il riepilogo IVA, la fornitura |

Le regole:

- **residuo** e **scaduto** vengono dalla base unica dei saldi. Scaduta è la rata con un residuo da pagare e la
  scadenza passata rispetto alla data operativa;
- **la scadenza di una fattura** è la prossima rata non pagata; se tutto è pagato, l'ultima. Una fattura senza rate
  la rende vuota;
- **«in lavorazione» non esce** da nessuna lettura. ⚠️ Dentro una funzione che gira da proprietario quel numero non
  è più zero come dice la guida: si lascia fuori dalla risposta, non ci si conta;
- **i pagamenti ricevuti** distinguono il denaro arrivato da ciò che è stato regolato in altro modo (un fondo, una
  compensazione): il cliente non deve leggere «pagamento ricevuto» dove non ha pagato;
- una fattura di un altro, una non fiscale e una che non esiste rispondono allo stesso modo: **non trovata**
  nel dettaglio, **assente** nell'elenco.

### 6.4 Il contratto verso il BE/FE

Si completa alla fine del giro, coi nomi veri. La forma attesa:

| Campo dell'elenco | Nota |
| --- | --- |
| identificativo, numero, data, natura (fattura, nota di credito, nota di debito) | il numero già composto con la serie |
| fornitura | l'utility e l'indirizzo, come negli ordini |
| totale, residuo, valuta | il residuo può essere negativo (F-5) |
| scadenza | può mancare |
| stato per lo schermo | da pagare, scaduta, pagata, a credito: lo decide il database |
| modalità di pagamento: la descrizione del catalogo | può mancare (F-4): la riga non si mostra |
| il PDF c'è, e se no il motivo | come nel dettaglio dell'ordine |
| la mail si può chiedere, e se no il motivo; lo stato dell'ultima richiesta | D-F12 |

### 6.5 La mail su richiesta (R-F4)

- **Dove si registra la richiesta:** una tabella nuova, una riga per richiesta, con lo stato, la bozza legata, i
  tentativi e l'ultimo errore: le stesse colonne che il carrello ha per la conferma. La legge l'operatore della sua
  azienda; il cliente passa dalle funzioni.
- **Il verbo del cliente:** chiede la mail di una sua fattura. Rifiuta la fattura che non vede, quella senza un PDF
  che può uscire, quella senza un contatto con la mail, e la seconda richiesta mentre la prima è aperta.
- **Chi la lavora:** il processo delle mail che c'è già, con un terzo tipo di lavoro accanto alla conferma e
  all'avviso. Allega la stampa che il cliente scaricherebbe: non ne produce una.
- **A chi va:** al contatto predefinito con una mail, cercato come oggi per la conferma dell'ordine. Quella regola
  oggi è scritta dentro `shop.fn_invio_lavoro`: con questo è la **seconda** volta, quindi si estrae in una funzione
  sola e la copia si ritira nello stesso giro.

### 6.6 Il piano da spuntare

Fatto: il diario è al §10.5.

- [x] Le guide non lette (testata) e le sezioni delle linee guida SQL che il giro tocca
- [x] Il censimento dei lettori della garanzia che si stringe (§6.2)
- [x] La regola di visibilità, le tredici policy, `shop.fn_fattura_pdf`
- [x] La regola degli ordini, le sei policy, `shop.fn_ordini_del_cliente` (D-F11)
- [x] Le tre letture
- [x] La tabella delle richieste, il verbo, il processo, il contatto estratto
- [x] Codici d'errore e messaggi, postura, registri
- [x] I pgTAP del §7
- [x] Le pagine `manual/`, le guide indietro
- [x] La prova sullo scratch, il contratto del §6.4 coi nomi veri, la richiesta del §8 completata

## 7. I test che non si saltano

Ogni caso si **costruisce** nel pgTAP: nessuno si prova sui dati che ci sono.

- una fattura per ogni stato: il cliente legge solo quelle di D-F7, dalla tabella, dalle figlie e dalle letture;
- un ordine per ogni stato: il cliente non legge la bozza, dalla tabella, dalle cinque figlie e dalla lettura;
  l'elenco degli ordini di oggi non perde righe;
- la fattura di un altro cliente: zero righe nell'elenco, «non trovata» nel dettaglio, uguale a quella che non esiste;
- due rate, una pagata e una scaduta in parte: residuo, scaduto e scadenza della fattura;
- una rata chiusa da un fondo o da una compensazione: è pagata, e non compare fra il denaro ricevuto;
- una nota di credito con un residuo a credito: non scala il totale (D-F9);
- due valute: due righe di totale;
- una fattura senza modalità di pagamento e una con: la descrizione arriva, oppure manca senza errore;
- i filtri, uno per uno e insieme al periodo, col conto delle righe;
- la mail: senza contatto, con la richiesta già aperta, dopo un esito; il processo che riparte dalla stessa bozza.

## 8. Giro BE/FE

Dopo l'apply del giro DB. L'elenco si chiude alla fine del giro DB, col censimento dei lettori: fino ad allora è la
forma attesa.

1. **Le rotte**, sotto `/api/v1/portale/fatture/`: i totali, l'elenco coi filtri, il dettaglio, la richiesta della
   mail. Lo scarico del PDF c'è già. Oggi `FatturaPdfView` sta in `apps/portale/api/views_negozio.py`, con service e
   repository del negozio: le fatture non sono del negozio, e il posto dei file nuovi lo sceglie il team.
2. **Il processo delle mail** (`apps/portale/services/negozio_invio_service.py`): il terzo tipo di lavoro.
3. **Le pagine**: l'elenco con le due aree in testa e i filtri (`FiltriLista`, `FiltroPeriodo`, come sugli ordini),
   il dettaglio, «niente da pagare». La voce «Fatture» nella barra si vede anche senza negozio.
4. **Che cosa cade dal disegno**: il riquadro «Come pagare» con l'IBAN (D-F1); lo schermo rata per rata (D-F13);
   l'etichetta «Addebito» (D-F10): al suo posto la descrizione della modalità. Il filtro «Pagate» del disegno diventa «Scadute» (D-F4).
5. **Il testo di D-F6**, con la data che arriva dai totali. Il frontend non somma e non confronta date.
6. **La prova «zero righe, non 403»**: un cliente che chiede i dati di un altro.
7. **La cache** (A-4 dell'analisi, §11.2): le risposte con documenti del cliente non restano nel browser.
8. **I codici d'errore nuovi** e le chiavi dei motivi, elencati alla fine del giro DB.
9. **La doc del backend**: `docs/it/backend/portale/manual/`.

**Aggiunte del 2026-12-31, dalla prima metà del giro DB** (§10.5). I nomi delle letture e della mail sono nel §10.6.

10. **Lo scarico del PDF di una fattura non inviata** risponde `E_FATTURA_NON_TROVATA`, non più
    `E_SHOP_PDF_NON_DISPONIBILE`. I due codici ci sono già: si controlla solo che la pagina non conti sul secondo.
11. **«Dichiara inviata», lato operatore** (D-F17). Una rotta che chiama
    `vendite.fn_dichiara_fatture_inviate(<elenco di fattura_id>)`: rende una riga per fattura (`fattura_id`,
    `fattura_sdi_id`, `tentativo_num`). Il pulsante va sul dettaglio della fattura e sul lotto, dove passa tutte le
    fatture del lotto: tutte o nessuna. Chiede conferma: non si torna indietro.
    - Permesso: l'azione `dichiara_fatture_inviate`, area fatturazione, pericolosa.
    - Per spegnere il pulsante prima del clic: `script.fn_check_fattura_dichiarabile_inviata(<fattura_id>)` rende
      l'elenco dei motivi, vuoto se si può.
    - Codici nuovi, classe «conflitto di stato»: `E_DICHIARA_INVIATA_SENZA_NUMERO`, `_IN_CORREZIONE`,
      `_GIA_INVIATA`, `_SCARTATA`, `_INVIO_IN_CORSO`. Fuori perimetro: `E_FATTURA_NON_TROVATA`. Elenco vuoto:
      `E_VENDITE_CHIAMATA_NON_VALIDA`.
    - Chiavi da tradurre: `vendite.fatture.dichiara_inviata_reason.` + `fattura_non_trovata`,
      `fattura_senza_numero`, `fattura_in_correzione`, `fattura_gia_inviata`, `fattura_scartata`, `invio_in_corso`.
    - Se l'assistente deve avere il gesto lo valuta il team ([integrazione-ai](../../../guide/integrazione-ai.md)).

**Aggiunte del 2027-01-01, dalla seconda metà del giro DB: la richiesta è chiusa.** Il contratto campo per campo è
nel §10.6. Tutto è per la veste `CLIENTE` della sessione; nessuna funzione prende il cliente come argomento.

12. **Le quattro rotte**, sotto `/api/v1/portale/fatture/`. Ognuna chiama una funzione e rende il suo oggetto com'è:

    | Rotta | Funzione | Rende |
    | --- | --- | --- |
    | i totali | `shop.fn_fatture_totali()` | `alla_data`, `valute[]` |
    | l'elenco | `shop.fn_fatture(p_limite, p_salta, p_filtro, p_dal, p_al)` | `totale_righe`, `righe[]` |
    | il dettaglio | `shop.fn_fattura(p_fattura_id)` | la fattura |
    | chiedi la mail | `shop.fn_fattura_chiedi_mail(p_fattura_id)` | `fattura_id` e i quattro campi `mail_*` |

    Lo scarico del PDF resta `shop.fn_fattura_pdf`. Senza una veste cliente le letture rendono vuoto, non un errore.
13. **I codici da gestire.** `E_FATTURA_NON_TROVATA` (dettaglio e verbo: di un altro, non inviata, inesistente — la
    stessa risposta); `E_PARAMETRO_INVALIDO` (un filtro che non è `TUTTE`, `DA_PAGARE`, `SCADUTE`); nuovi, classe
    «conflitto di stato»: `E_PORTALE_MAIL_SENZA_PDF`, `E_PORTALE_MAIL_SENZA_CONTATTO`, `E_PORTALE_MAIL_GIA_RICHIESTA`.
14. **Le chiavi da tradurre.** `portale.fatture.mail_reason.senza_pdf`, `.senza_contatto`, `.gia_richiesta` (in
    `mail_motivo_key`); `shop.documenti.pdf_reason.non_disponibile` c'è già (in `pdf_motivo_key`). I valori da
    rendere a video: `stato_pagamento` (`DA_PAGARE`, `SCADUTA`, `PAGATA`, `A_CREDITO`), `mail_stato` (`NESSUNA`,
    `IN_CORSO`, `INVIATA`, `FALLITA`), `natura`, `altri_regolamenti[].tipo` (`FONDO`, `COMPENSAZIONE`, `ALTRO`).
15. **Il terzo lavoro del processo**, in `apps/portale/services/negozio_invio_service.py`. `shop.fn_invio_lavoro`
    rende tre colonne in più, **in coda**: `fattura_id`, `fattura_numero`, `documento_generato_id`. Chi legge le
    righe per posizione va controllato; per nome non cambia niente. Per il tipo `FATTURA`:
    - **non** si produce la stampa: si allega `documento_generato_id`;
    - se `documento_generato_id` o `destinatario` sono vuoti: `shop.fn_invio_fallito('FATTURA', id, <errore>)`;
    - la bozza nasce da `config.fn_email_bozza_da_documento`, sulla strada di `_bozza_conferma`, col modello
      `PORTALE_FATTURA_RICHIESTA` (variabili `fattura_numero`, `fattura_data`, `azienda`), con l'ambito delle altre mail del processo. Il
      destinatario lo mette il verbo, ed è quello che il lavoro dà (D-F21, §10.5): il BE non lo passa;
    - poi gli stessi verbi, col tipo `FATTURA`: `fn_invio_bozza`, la conferma della bozza, `fn_invio_partito`.
16. **Il pulsante «Mandami la fattura per mail»**, su elenco e dettaglio: acceso se `mail_richiedibile`, altrimenti
    spento col testo di `mail_motivo_key`. Accanto, lo stato dell'ultima richiesta (`mail_stato`, `mail_data`). Dopo
    il clic la riga si aggiorna con ciò che il verbo rende. L'indirizzo non si mostra (D-F12).
17. **Le due aree in testa**: una per valuta, da `valute[]`. `a_credito` c'è, e lo schermo può non mostrarlo (S-3).
    «Niente da pagare» quando `valute` è vuoto, o quando nessuna valuta ha `da_pagare` maggiore di zero.
18. **La doc che il giro BE/FE aggiorna**: §Tassonomia errori di `api.md` coi tre codici, la pagina del processo
    delle mail, `docs/it/backend/portale/manual/`.

Il punto 2 qui sopra è sostituito dal 15, il punto 8 dal 13 e 14.

## 9. Guide e chiusura

- Le guide «indietro» della testata si aggiornano nel giro che cambia il comportamento: il DB le sue, il BE/FE la
  sezione applicativa della guida degli accessi.
- La guida d'uso della pagina (A-5) la scrive chi costruisce le pagine.
- Alla chiusura: nell'analisi dell'area clienti la riga 5 e il §11.1 si chiudono con un rimando qui; nel brief degli
  incassi la riga 3.
- Ciò che resta fuori e non è di questo lavoro: il pagamento online (D-S3), l'invio allo SDI (F-7).

## 10. Rilettura critica e piano a pochi passaggi — 2026-12-31

Fatta dalla sessione DB su richiesta di Tid, leggendo la doc auto-generata, i seed e i changeSet delle policy.
Niente è stato scritto nel database.

### 10.1 Che cosa ha trovato

| # | Classe | Che cosa | Dove porta |
| --- | --- | --- | --- |
| C-1 | A | **«Inviata allo SDI» non è uno stato della fattura.** La sede è `vendite.fn_fattura_inviata_sdi`: l'ultimo tentativo in `vendite.fatture_sdi` è inviato o consegnato. È la regola che usa già il PDF. Lo stato `INVIATA` della fattura è un'altra cosa: da lì la fattura può ancora tornare in bozza (transizioni 13 e 16 del seed). F-1 e il §6.2 parlano di «stato» e di `congela_fiscale`: con D-F7 (b) non sono più il criterio | D-F14. La regola di visibilità chiede `fn_fattura_inviata_sdi`, non lo stato |
| C-2 | A | **La regola non è monotòna.** Una fattura inviata e poi **scartata** dallo SDI smette di essere «inviata»: sparisce dall'elenco, col suo residuo, e torna dopo la correzione, anche con importi diversi ([fatturazione](../../../guide/fatturazione.md), «I tentativi di invio»). Il cliente può averne già scaricato il PDF | D-F15, e un caso nel §7 |
| C-3 | A | **La policy dei movimenti manca dal conto.** `pagamenti.vendite_movimenti` ha `rls_vendite_movimenti_ba_ownership`, che arriva al conto dalla fattura come le dodici figlie. Le policy delle fatture da toccare sono **quattordici**, non tredici: senza questa il cliente leggerebbe gli incassi di una fattura che non vede | entra nel giro DB |
| C-4 | B | **La regola dentro la policy legge una tabella figlia.** `fatture_sdi` ha la sua policy del cliente, che risale alla madre: una funzione `INVOKER` chiamata dalla policy della madre gira in tondo. La regola va in una funzione col proprietario, come `script.fn_resolve_controparte_ba_id`. Per le figlie la strada corta è una funzione sola «il conto della fattura, se il cliente la vede», al posto del risolutore di oggi: quattordici policy cambiano un nome, e la regola resta in una sede | §10.3, passo 2. Il costo si misura sul piano (c'è `uq_fatture_sdi_fattura_tentativo`) |
| C-5 | B | **D-F8 chiede di un caso che il modello non ammette.** Nel seed lo stato `ANNULLATA` ha `applica_fattura` falso: vale per il lotto. Per la fattura i casi veri sono la scartata e quella in correzione (C-2) | D-F8 si marca «non applicabile»; la domanda vera è D-F15 |
| C-6 | B | **La valuta della fattura è facoltativa** (`valuta_id` ammette il vuoto), e così il tipo di documento. «I totali per valuta» (F-6) e la «natura» del §6.4 devono dire che cosa fanno col vuoto | D-F16 |
| C-7 | B | **Il collaudo a video non si può fare** finché nessuno scrive un tentativo SDI inviato (F-7): elenco vuoto, PDF e mail spenti. Il pgTAP il caso lo costruisce; il video no | D-F17 |
| C-8 | C | **La bozza della mail ha già una sede.** `config.fn_email_bozza_da_documento` prende da sé azienda, controparte, destinatario e allegati di un documento stampato. Prima di scrivere il terzo lavoro si guarda se il processo può nascere da lì. La regola del contatto «primo predefinito con una mail» è una scelta voluta del negozio, diversa da quella dell'operatore: la stessa fattura può andare a due indirizzi | si verifica al passo 1 del §10.3; se le due regole restano due, la guida della mail lo dice |
| C-9 | C | **Le colonne d'invio sono già in due posti** (`conferma_…` sul carrello, `avviso_…` sulla riga). La tabella nuova è la terza copia della stessa forma. I quattro verbi prendono già il tipo: il terzo lavoro ci entra senza un verbo nuovo | la tabella nuova prende gli stessi nomi e gli stessi stati; niente estrazione in questo giro |
| C-10 | C | **Quattro guide non lette** quando le decisioni sono state prese (testata). Due toccano le rate e i legami della fattura | passo 1 del §10.3, prima di ogni altra cosa |
| C-11 | C | **Lavoro vicino non committato** sulle mail (`20261230-18`, `-21`, `-22`: ambito azienda, «rispondi a»). Il terzo lavoro parte da lì | si rilegge prima di scrivere R-F4 |
| C-12 | D | `fn_get_saldi_fatture` toglie dal saldo i soli movimenti registrati: letta da proprietario dà lo stesso residuo che il cliente vedrebbe. L'avvertenza del §6.3 su «in lavorazione» è giusta e basta | niente da fare |

Che cosa regge: i numeri dalla base unica, la risposta uguale per «di un altro» e «non esiste», i test costruiti, il
riuso del processo delle mail, l'assorbimento delle scadenze dal brief degli incassi. Un cliente ha un conto solo
(`uq_clienti_billing_account`), quindi dalla fattura al contatto la strada è una.

### 10.2 Le domande a Tid

**Decise tutte il 2026-12-31: valgono le proposte** (D-F14, D-F15, D-F18, D-F19, D-F20), oltre a D-F16 e D-F17 già
scritte nella tabella.

| # | Domanda | Proposta |
| --- | --- | --- |
| D-F14 | **«Inviata» è quella dei tentativi SDI?** | **Sì**: `vendite.fn_fattura_inviata_sdi`, la stessa del PDF. Elenco, PDF e mail guardano una regola sola |
| D-F15 | **La fattura scartata dopo l'invio sparisce dall'elenco?** | **Sì**: per il fisco non è emessa, e torna corretta. Il prezzo è che il cliente può aver già visto numero e importo. L'alternativa, tenerla visibile con un segno «in revisione», vuole uno stato in più sullo schermo |
| D-F16 | **Fattura senza valuta: in quale totale va?** | **Decisa da Tid il 2026-12-31: una fattura senza valuta non esiste.** La colonna oggi ammette il vuoto: nel giro DB `vendite.fatture.valuta_id` diventa obbligatoria, e le letture non hanno un ramo per il vuoto |
| D-F17 | **Come si collauda a video senza lo SDI?** | **Decisa da Tid il 2026-12-31: nasce un verbo che dichiara la fattura inviata** (§10.4). Serve anche alle aziende non italiane, che lo SDI non l'hanno e devono comunque bloccare le fatture. Niente script una tantum |
| D-F18 | **Il verbo lavora sulla fattura, sul lotto, o su tutti e due?** | Su un elenco di fatture; il lotto è «tutte le sue». Così copre la fattura singola e il giro |
| D-F19 | **Chi può dichiarare, e si torna indietro?** | Un permesso suo, che nessun profilo riceve alla nascita. **Non si torna indietro**: è la regola che i tentativi hanno già («un tentativo partito non torna»). Una dichiarazione sbagliata si chiude con una nota di credito |
| D-F20 | **Dove sta scritto che un'azienda non passa dallo SDI?** | In questo giro da nessuna parte: il verbo è un gesto dell'operatore, ammesso per ogni azienda. Il segno sull'azienda, che spegne la preparazione del file SDI, nasce col costruttore del file (residuo «Builder XML SDI») |

### 10.3 Il piano: un giro DB, un giro BE/FE

L'idea: il BE/FE riceve **una volta sola** tutto ciò che gli serve, e non ha motivo di tornare a chiedere. Il
negozio ha avuto tre giri di ritorno (R-3 … R-16) perché il contratto è nato a pezzi. Qui si chiude prima di
scrivere.

- **Passo 1 — Preparazione, in sola lettura** (sessione DB, nessun changeSet)
  - [x] Le quattro guide non lette, con l'esito in testata (C-10) — 2026-12-31
  - [x] Il censimento dei lettori lato DB della garanzia che si stringe, e quello applicativo in lettura (§6.2) —
        2026-12-31 (§10.5)
  - [x] La bozza della mail: da `config.fn_email_bozza_da_documento` o no (C-8); il lavoro vicino (C-11) —
        2026-12-31: sì, è già la strada della conferma d'ordine (§10.6)
  - [x] **Il contratto del §6.4 scritto per intero prima del codice** — 2026-12-31, nel §10.6; aspetta Tid.
        In origine:: nomi delle funzioni, ogni campo di totali,
        elenco e dettaglio confrontato con gli schermi approvati, i codici dei filtri, i codici d'errore, le chiavi
        dei motivi, la forma del terzo lavoro. Tid lo guarda: è l'unico punto di controllo prima di scrivere
- **Passo 2 — Giro DB, un solo apply**
  - [x] La regola di visibilità della fattura in una sede, e «il conto della fattura se il cliente la vede» (C-4)
        — 2026-12-31, `20261230-28`
  - [x] Le policy delle fatture e `shop.fn_fattura_pdf`; quelle degli ordini e `shop.fn_ordini_del_cliente` —
        2026-12-31, `20261230-29`, `-30`: due policy e il risolutore, le figlie non si toccano (§10.5)
  - [x] I pgTAP che la garanzia più stretta faceva rossi, adeguati, e i casi nuovi «non inviata», «in bozza»,
        «movimento di una non inviata» — 2026-12-31 (§10.5)
  - [x] Le tre letture. Elenco e dettaglio rendono un oggetto composto, come `shop.fn_ordine_componi`: un campo
        in più domani non cambia la firma — 2027-01-01, `20261230-35`
  - [x] La tabella delle richieste, il verbo del cliente, il terzo lavoro in `shop.fn_invio_lavoro` e nei quattro
        verbi — 2027-01-01, `20261230-34`, `-36`. Il contatto estratto c'era già (§10.5)
  - [x] Codici e messaggi, postura, registri, i pgTAP del §7 più i casi di §10.1 (scartata, movimenti, valuta vuota)
        — 2027-01-01, `20261230-37` e i CSV (§10.5)
  - [x] La prova sullo scratch; le pagine `manual/` e le guide del DB — 2027-01-01 (§10.5)
  - [x] `vendite.fatture.valuta_id` obbligatoria (D-F16) — 2026-12-31, `20261230-33`
  - [x] Il verbo «dichiara inviata» (D-F17, §10.4) — 2026-12-31, `20261230-31`, col suo pgTAP
  - [x] `/verifica-db` — 2027-01-01 (§10.5, in fondo)
  - [x] Tid: apply, pgTAP come applicazione, doc rigenerata, commit — 2027-01-01
- **Passo 3 — Giro BE/FE, uno solo** (§8)
  - [x] Rotte, terzo lavoro del processo, pagine, cache, «zero righe, non 403», doc del backend, guida d'uso —
        2027-01-01 (§10.7)
  - [x] Lato operatore: il pulsante «Dichiara inviata» sulla fattura — 2027-01-01
  - [x] Lato operatore: il pulsante sul lotto, e la rotta sul verbo del lotto — 2027-01-02 (§10.8)
  - [x] Se manca qualcosa al DB, le richieste tornano **tutte insieme**: è una sola, R-F5 (§10.7)
- **Passo 4 — Collaudo e chiusura** (§9)

Perché non due giri DB (prima il perimetro, poi le letture): le letture e la policy chiedono la stessa funzione, e
il BE non ha niente da fare sul solo perimetro oltre al censimento, che il passo 1 ha già fatto.

### 10.4 Il verbo «dichiara inviata» (D-F17)

Deciso da Tid il 2026-12-31. È il primo pezzo del residuo «Persistenza esito SDI» del
[registro](../../work-in-progress/registro-residui-aperti.md): oggi `vendite.fn_prepare_sdi_payload` apre il tentativo «da inviare», e
nessuno ne scrive l'esito.

- **Che cosa fa:** porta a «inviata» l'ultimo tentativo della fattura, o ne apre uno già inviato se non c'è. Scrive
  chi l'ha dichiarato e quando, e che è una dichiarazione a mano e non una risposta dello SDI.
- **Perché sui tentativi e non su una colonna nuova:** «partita» e «inviata» si leggono già da lì. Il numero che non
  si libera più, il PDF che esce, la mail, la correzione fermata e ora l'area clienti valgono senza toccare una
  regola. Per un'azienda non italiana il tentativo è «la fattura è uscita», per un'altra strada.
- **Che cosa rifiuta:** la fattura senza numero (lo tiene già il guard dei tentativi), quella con una correzione
  aperta, quella già inviata o consegnata, quella in invio.
- **Che cosa non fa:** non registra scarti né consegne, e non dichiara risolta una scartata. Restano nel residuo.
- **Guida indietro:** [fatturazione](../../../guide/fatturazione.md), «I tentativi di invio» e l'avvertenza «nessuna
  funzione registra ancora gli esiti».
- **Test:** dichiarata, la fattura non si recupera, il PDF esce, il cliente la legge; una seconda dichiarazione è
  rifiutata; senza permesso è rifiutata.

### 10.5 Giro DB: diario — aggiornato al 2027-01-01

Si scrive qui ciò che è fatto e ciò che è stato scoperto scrivendo. Chi riparte legge questa sezione per prima.

**Scritto e provato sullo scratch, non applicato.** Niente è committato.

| ChangeSet | Che cosa |
| --- | --- |
| `20261230-28` (`20_code/script`) | `script.fn_scope_fattura_letta_dal_cliente` (la fattura inviata, col proprietario), `script.fn_scope_ordine_letto_dal_cliente` (lo stato fuori dalla bozza), e `script.fn_resolve_controparte_ba_id` che le chiede |
| `20261230-29` (`00_schema/vendite`) | le due policy delle testate, `rls_fatture_ba_ownership` e `rls_ordini_cliente_ownership` |
| `20261230-30` (`20_code/shop`) | `shop.fn_fattura_pdf` e `shop.fn_ordini_del_cliente` chiedono la stessa regola (F-2, F-8) |
| `20261230-31` (`20_code/vendite`) | `script.fn_check_fattura_dichiarabile_inviata` (i motivi) e il verbo `vendite.fn_dichiara_fatture_inviate` (§10.4) |
| `20261230-32` (`20_code/dbops`) | `dbops.fn_pgtap_fattura_inviata`: la fixture che numera una fattura e la rende inviata |
| `20261230-33` (`00_schema/vendite`) | `vendite.fatture.valuta_id` obbligatoria (D-F16) |

Seed, nei CSV: l'azione `dichiara_fatture_inviate` (id 51, area fatturazione, pericolosa), cinque codici
`E_DICHIARA_INVIATA_*` (classe conflitto di stato) coi messaggi in italiano (id 1835 … 1839).

**Il verbo «dichiara inviata», com'è venuto.**

- Prende un **elenco** di fatture: serve alla fattura singola e al lotto con la stessa chiamata. Tutte o nessuna:
  una sola fattura rifiutata ferma l'intera dichiarazione.
- Chiede il permesso `dichiara_fatture_inviate` e il perimetro dell'azienda dell'operatore; la fattura fuori
  perimetro è «non trovata».
- I rifiuti, nell'ordine: senza numero, correzione aperta, già inviata o consegnata, scartata, in invio. La
  **scartata** è un rifiuto a sé (D-F17: non si dichiara risolta una scartata).
- La traccia sta nel `meta` del tentativo: dichiarata a mano, da chi, quando.
- I motivi escono anche dal check, per spegnere il pulsante prima del clic. Le chiavi che il FE traduce:
  `vendite.fatture.dichiara_inviata_reason.` + `fattura_non_trovata`, `fattura_senza_numero`,
  `fattura_in_correzione`, `fattura_gia_inviata`, `fattura_scartata`, `invio_in_corso`. Vanno nella richiesta del §8.

**Scoperto scrivendo, e corregge il §6.2 e C-3, C-4.**

- Le policy delle figlie **non si toccano**. Arrivano tutte al conto con `script.fn_resolve_controparte_ba_id`, e
  nessun altro la chiama (catalogo di dbdev, 2026-12-31: sedici policy e lo smistatore delle note
  `script.fn_scope_note_cliente_perimetro`). La regola sta nel risolutore: cambiano una funzione e due policy, non
  venti. Una figlia scritta domani nella forma delle linee guida SQL §10.3 la riceve da sé.
- Il conto vero delle tabelle. Fatture: la testata, dieci figlie dirette (atti, fondi, indirizzi, log, rettifiche,
  riepiloghi IVA, righe, scadenze, tentativi SDI, note), gli eventi SDI, i movimenti di `pagamenti`, e il padre
  delle note `vendite.note`. `fatture_fondi_fattura_source` è del conto, non di una fattura: resta com'è. Ordini: la
  testata, cinque figlie e il padre delle note.
- La regola dell'ordine riceve lo **stato**, non l'ordine: chi la chiama ha già la riga, e non la rilegge.

**La garanzia che si stringe: i lettori lato DB** (prova sullo scratch, 2026-12-31). Erano tutti pgTAP che
costruivano una fattura non inviata o un ordine in bozza e la leggevano da cliente. **Adeguati**, e ognuno prova
ora anche il no:

| pgTAP | Com'era con l'estratto | Com'è ora | Il caso nuovo |
| --- | --- | --- | --- |
| `script/test-fn-resolve-controparte-ba-id-v1` | rossi 1 … 5 | 14 su 14 | fattura non inviata e ordine in bozza: nessun conto, nemmeno per le figlie |
| `rls/test-rls-cliente-perimetro-ordini-v1` | rossi 1, 2, 6, 7 | 10 su 10 | il cliente non legge il suo ordine in bozza né la riga |
| `rls/test-rls-ordini-satelliti` | rossi 8, 10 | 10 su 10 | gli ordini escono dalla bozza prima della lettura del cliente |
| `rls/test-rls-fatture-residuo` | rossi 10, 13 | 14 su 14 | il cliente non legge il log della sua fattura non inviata |
| `rls/test-rls-movimenti-cliente-v1` | si fermava | 9 su 9 | il movimento di una fattura non inviata: l'operatore sì, il cliente no (C-3) |
| `shop/test-negozio-pdf-e-periodo-v1` | rosso il caso 16 | 26 su 26 | la non inviata è «non trovata» |
| `rls/test-rls-policies-structure` | verde, ma guardava solo l'inizio dell'espressione | 28 su 28 | i casi 4 e 12 pretendono la regola nuova in AND |

Nuovi: `vendite/test-dichiara-fatture-inviate-v1` (17 su 17) e `dbops/test-fn-pgtap-fattura-inviata-v1` (7 su 7).
La fixture è nella guida «Come si scrive un test pgTAP». Tre test (`vendite/test-correzione-fattura-v1`,
`vendite/test-recupero-fatture-domanda-v1`, `documenti/test-stampa-non-spedibile-v1`) numerano e inviano a mano in
due passi separati, perché quei passi sono ciò che provano: restano come sono.

Verdi senza toccarli: `rls/test-rls-fatture-satelliti-functional`, `rls/test-rls-note-padre`,
`rls/test-rls-ordini-multipolicy`, `rls/test-rls-fondi-fattura-source-functional`,
i presìdi `script/test-policy-funzioni-cost-v1`, `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`,
`script/test-sedi-veste-e-identita-di-sessione-v1`, `dbops/test-definer-senza-public-v1`, `shop/test-negozio-postura-v1`.

⚠️ `shop/test-negozio-carrello-e-conferma-v1` sullo scratch si interrompe **anche senza** l'estratto
(`trgfn_guard_emittente_scope`): non è di questo giro, va guardato a parte.

Funzioni e viste che con la veste cliente contavano su una fattura non inviata: nessuna trovata oltre alle due
letture del negozio già corrette.

**I lettori applicativi** (`backend/`, in lettura, 2026-12-31). Il cliente arriva al database solo dalle funzioni
`shop.fn_*` chiamate da `apps/portale/db/negozio_repository.py`. Alle fatture arriva da una sola,
`shop.fn_fattura_pdf`: nessun elenco gli dà oggi l'identificativo di una fattura, e il dettaglio dell'ordine non le
nomina. Che cosa cambia per il BE/FE con questo giro, e va nel §8:

- lo scarico del PDF di una fattura **non inviata** risponde `E_FATTURA_NON_TROVATA` al posto di
  `E_SHOP_PDF_NON_DISPONIBILE`. I due codici c'erano già tutti e due: nessun codice nuovo da gestire;
- l'elenco e il dettaglio degli ordini rendono le stesse righe di prima;
- le rotte dell'operatore non sono toccate: le sue policy non cambiano.

**La valuta obbligatoria: chi scrive la fattura.** Nessun seed. Due funzioni: la madre
`vendite.fn_get_or_create_fattura_header`, che rifiuta già la chiave senza valuta, e la fixture
`dbops.fn_pgtap_crea_fattura`. Nessun `INSERT` diretto nel backend. Quattordici `INSERT` dirette in tredici pgTAP
non la dicevano: ora la chiedono a `vendite.fn_get_valuta_id`. Provati tutti e tredici col vincolo: nessun rosso
nuovo. Su dbdev nessuna fattura ha la valuta vuota (fatto datato, 2026-12-31); l'`ALTER` non ha una bonifica, e su un
database che ne avesse si ferma. Preventivi, offerte e contratti hanno un trigger che mette la valuta alla nascita;
la fattura no, e non lo riceve: la madre la porta sempre, e una fixture che non la dice si corregge
(linee guida SQL §11.14). La descrizione di `E_SISTEMAZIONE_RIPORTO_NON_POSSIBILE` diceva la valuta facoltativa: corretta nel CSV.
Il caso «la colonna è obbligatoria» entra nel pgTAP delle letture.

**Già fatto da un altro giro, e cade dal piano:** «il contatto estratto» (§6.5). La regola è in
`script.fn_contatto_predefinito_con_email` dal `20261230-19`.

#### La seconda metà: letture e mail — 2027-01-01

**Scritto e provato sullo scratch, non applicato.** Niente è committato.

| ChangeSet | Che cosa |
| --- | --- |
| `20261230-34` (`00_schema/shop`) | la tabella `shop.fatture_mail_richieste`, con l'indice unico «una sola richiesta da fare per fattura», gli indici delle chiavi esterne e la policy dell'operatore |
| `20261230-35` (`20_code/shop`) | `shop.fn_stampa_scaricabile` ricreata con `documento_generato_id` in coda; `fn_stato_pagamento`, `fn_fatture_rate`, `fn_fatture_del_cliente`, `fn_check_fattura_mail_richiedibile`, `fn_fattura_mail_stato`, `fn_fattura_componi`; le tre letture `fn_fatture_totali`, `fn_fatture`, `fn_fattura` |
| `20261230-36` (`20_code/shop`) | il verbo `shop.fn_fattura_chiedi_mail`; `shop.fn_invio_lavoro` ricreata col tipo `FATTURA` e tre colonne in coda; `fn_invio_blocca`, `_bozza`, `_partito`, `_fallito` col ramo `FATTURA` |
| `20261230-37` (`90_end`) | la postura: tabella in sola lettura per l'applicazione, sette funzioni interne riservate, i runner delle automazioni sullo schema `shop` |
| `20261230-38` (`20_code/config`) | `config.fn_email_bozza_da_documento`: la bozza preparata dal processo prende il destinatario con la regola del lavoro (D-F21) |

Fuori dai changeSet nuovi:

- la postura nelle altre due sedi: `90_end/ci_apply/20260205-41` e `scripts/sql/provision_zeroerp.sql`;
- seed nei CSV: tre codici `E_PORTALE_MAIL_*` (conflitto di stato) coi messaggi (id 1840 … 1842); il modello di mail
  `PORTALE_FATTURA_RICHIESTA` (id 15); il bersaglio del processo 51 sulla tabella nuova (id 59); due righe in
  `fk_index_policy`, una in `automation_lock_columns` (`fattura_id`), una in `automazione_attivo_eccezioni`
  (`identita_digitale_id`: la riga resta anche se la veste si spegne).

**I pgTAP** (scratch, 2027-01-01, lotto `-28` … `-37` più il seed simulato):

| pgTAP | Esito | Che cosa prova |
| --- | --- | --- |
| `shop/test-area-clienti-fatture-v1` (nuovo) | 27 su 27 | totali per valuta, filtri, periodo, pagine, stato del pagamento, scaduto, rate, pagamenti e altri regolamenti, nota di credito, fattura senza rate, non inviata, di un altro, valuta obbligatoria |
| `shop/test-area-clienti-fattura-mail-v1` (nuovo) | 27 su 28 | i rifiuti, la richiesta, il lavoro, la bozza, il tentativo fallito, la partenza, l'esito della posta, la nuova richiesta, la stampa che non esce più |
| `shop/test-negozio-postura-v1` | 50 su 50 | dieci casi nuovi: la tabella e le funzioni interne |
| `shop/test-negozio-pdf-e-periodo-v1` | 26 su 26 | `fn_stampa_scaricabile` ricreata non cambia lo scarico |
| `shop/test-negozio-invio-mail-v1` | 21 verdi, poi si ferma | si ferma **uguale senza l'estratto**, nella conferma del carrello (`trgfn_guard_emittente_scope`, come `test-negozio-carrello-e-conferma-v1`): i 21 casi prima girano sul lavoro nuovo |

⚠️ **Il caso 10 del test della mail è rosso sullo scratch per costruzione**: prova che il cliente non legge la
tabella, e la prova gira da proprietario, che la RLS non ferma. Va guardato **come applicazione**, dove deve essere
verde. Se lì è rosso, è la policy.

Presìdi trasversali, tutti verdi sul lotto: `dbops/test-fk-index-policy-decisione-v1`,
`test-storico-scope-policy-v1`, `test-stati-check-scrittori-v1`, `test-definer-senza-public-v1`,
`test-lock-columns-convergenza`, `test-processi-registro`, `test-bersaglio-guard-attivo-v1`,
`test-vw-bersagli-non-dichiarati`, `test-automazione-attivo-eccezioni-v1`, `-inclusioni-v1`,
`test-vw-codici-errore-motivo-nominato`, `-valore-atteso`, `script/test-catalogo-messaggi-errore-completo`,
`rls/test-rls-policies-structure`, `rls/test-rls-write-policies-structure`. Cancelli verdi sui quattro changeSet e
sui pgTAP: forme, COMMENT al presente, letterali, testo di catalogo, preambolo.

**Scoperto scrivendo.**

- **«Scaduto» non era scritto da nessuna parte nel database.** La prima sede è `shop.fn_fatture_rate`: una rata con
  un residuo e la scadenza prima della data operativa. Il giorno della scadenza non è scaduta.
- **Lo scaduto di una fattura non supera il suo residuo.** Una nota di credito compensata sulla fattura, senza una
  rata, abbassa il residuo ma non le rate: senza il tetto lo scaduto direbbe più del dovuto.
- **La regola «cassa» ha una seconda sede.** `shop.fn_fattura_componi` divide i movimenti in pagamenti e altri
  regolamenti guardando il centro, come `pagamenti.fn_get_importi_fatture`. Il caso 20 del pgTAP lega le due: la
  somma dei pagamenti è l'incassato della base. È dichiarata nella guida dei pagamenti.
- **`shop.fn_stampa_scaricabile` rende anche l'identificativo della stampa.** Serviva al lavoro: la mail allega
  esattamente ciò che il cliente scaricherebbe, con la stessa regola, senza scriverla due volte.
- **La richiesta spedita non ha uno stato suo**, come il carrello: resta `IN_INVIO`, e «inviata» lo dice la posta.
  `shop.fn_stato_invio` fa già questa unione.
- La nota di credito di fixture nasce con un `INSERT`: la natura del documento è una colonna che non si cambia.

**D-F21, decisa e fatta il 2027-01-01: la bozza scrive a chi il lavoro ha detto.** Il lavoro dà al processo il
destinatario con `script.fn_contatto_predefinito_con_email` (il primo predefinito con una mail). La bozza da
documento lo sceglieva invece con la regola dell'operatore, dove un predefinito senza mail vince e lascia il campo
vuoto: per un cliente col predefinito del ruolo senza mail e quello del soggetto con la mail, il pulsante era
acceso, il lavoro aveva l'indirizzo, e la bozza nasceva senza destinatario. Valeva anche per la conferma d'ordine.

- La correzione sta nel verbo, `20261230-38`: quando a scrivere la bozza è **il processo** il destinatario viene
  dalla stessa funzione del lavoro. La bozza di una persona non cambia.
- A decidere è chi scrive, non l'ambito: il BE oggi passa ancora `OPERATORE` per la conferma (il passaggio ad
  `AZIENDA` è la riga 8-undecies del brief del negozio), e legata all'ambito la correzione avrebbe aspettato lui.
- Nessun parametro nuovo, nessuna funzione nuova: **il BE non cambia niente**, e la conferma d'ordine è corretta
  dallo stesso changeSet.
- Provato sul controesempio: i casi 27 e 28 di `shop/test-area-clienti-fattura-mail-v1`. Senza il `-38` il 27 è
  rosso (la bozza del processo nasce senza destinatario); col `-38` è verde, e il 28 prova che sulla stessa stampa
  la bozza di un operatore, con lo stesso ambito, resta col campo vuoto.
- Verdi o uguali a prima col `-38`: `config/test-email-verbi-bozza-v1`, `test-email-bozza-ambito-v1`,
  `test-email-esito-v1`, `shop/test-negozio-email-azienda-v1`, `documenti/test-stampa-non-spedibile-v1`,
  `script/test-rubinetto-primo-motivo-v1`. ⚠️ Quattro di questi hanno sullo scratch uno o due rossi **anche senza**
  il lotto (`test-email-verbi-bozza-v1` 2, `test-email-bozza-ambito-v1` 2, `test-negozio-email-azienda-v1` 1,
  `test-rubinetto-primo-motivo-v1` 1): non sono di questo giro, e vanno guardati come applicazione (D-F22).
- Guide: mail, contatti, la pagina `manual/` del verbo.

**Da decidere, Tid. Non ferma l'apply.**

| # | Che cosa | Proposta |
| --- | --- | --- |
| D-F22 | `shop/test-negozio-carrello-e-conferma-v1` e `shop/test-negozio-invio-mail-v1` sullo scratch si fermano nella conferma del carrello, anche senza questo giro; quattro test delle mail hanno rossi già prima del lotto (sopra) | Guardarli come applicazione dopo l'apply: se sono verdi lì, è lo scratch |

**`/verifica-db` — 2027-01-01.** Revisione in una sessione nuova, sul lavoro non committato. Niente di classe A o B.

- Corretto: l'`id` del `20261230-38` era il solo numero (ora `20261230-38-update-fn-email-bozza-da-documento-destinatario-processo`,
  come i fratelli) e l'intestazione non portava il brief; il ramo `ALTRO` di `shop.fn_fattura_componi` (movimento
  senza centro di riscossione, che il modello ammette) non aveva un caso costruito: ora è nel caso 21 di
  `shop/test-area-clienti-fatture-v1`; il `20261230-30`, col corpo preso dal vivo, aveva perso i `%TYPE` nelle firme
  di `shop.fn_fattura_pdf` e `shop.fn_ordini_del_cliente`, nel change e nel rollback (lo dice
  `guardrail_forme_changeset.py`, che va lanciato a mano: il pre-commit non lo porta); l'intestazione di `shop/test-area-clienti-fattura-mail-v1` diceva plan 26 (sono
  28); tre guide ferme a «due mail» o senza il terzo tipo di regolamento (gestione-mail, processi-automatici,
  negozio §6.5); sei righe mancanti nella tabella «Guide verificate».
- Provato: i rollback di `-28`, `-29`, `-30`, `-33`, `-35`, `-36`, `-38` riportano i quattordici oggetti al vivo (corpo,
  proprietà, commento, privilegi); il lotto intero sullo scratch con i 24 pgTAP del diario, più i due della valuta
  predefinita, verdi col `NOT NULL`. Unico rosso nuovo da owner: il caso 10 del test della mail, che chiede la RLS e
  va letto come applicazione.
- Non modificato nessun changeSet applicato o pushato; nessun numero doppio.

**Applicato il 2027-01-01.** Tid ha lanciato migrate e ci_apply, i pgTAP come applicazione (tutti verdi) e ha
rigenerato la doc; il giro è committato.

**Rosso come applicazione, corretto il 2027-01-01.** `vendite/test-dichiara-fatture-inviate-v1` scriveva a mano la riga
di `vendite.correzioni_fatture` per il caso 15, e l'applicazione non ha `INSERT` su quella tabella (da owner, sullo
scratch, passava). Ora la correzione la apre il suo verbo, `vendite.fn_apri_correzione_fattura`, su una fattura che
un lotto ha portato a definitiva e che ha l'ultimo numero del registro. 17 su 17 come applicazione.

**Resta da fare:** il giro BE/FE (§8). ⚠️ Fatto il 2027-01-01: §10.7.

### 10.6 Il contratto delle letture e della mail — confermato da Tid il 2027-01-01

È il §6.4 scritto per intero. Tid ha confermato le sei scelte in fondo (S-1 … S-6) il 2027-01-01, e il database è
scritto così (§10.5). Ciò che scrivendo è venuto diverso o in più è nel riquadro qui sotto: **dove il riquadro e le
tabelle non coincidono, vale il riquadro.**

**Com'è venuto, rispetto a quanto scritto sotto.**

- `shop.fn_fattura_chiedi_mail` rende un oggetto: `fattura_id` e i quattro campi `mail_*` della riga, già
  aggiornati. La pagina aggiorna la riga senza rileggere l'elenco.
- I quattro campi `mail_*`: `mail_richiedibile` (vero o falso), `mail_motivo_key` (vuota se si può chiedere),
  `mail_stato`, `mail_data` (quando è stata fatta l'ultima richiesta; vuota se nessuna).
- Lo stato di una **rata** può essere anche `A_CREDITO`, come quello della fattura.
- `rate[].pagato` è quanto della rata è **regolato**, in qualsiasi modo: denaro, fondo, compensazione.
- `altri_regolamenti[].tipo` può valere anche `ALTRO`: un movimento senza un centro di riscossione.
- Nei totali una valuta compare se ha qualcosa **da pagare o un credito**; `valute` è vuoto solo senza l'uno e
  l'altro.
- Il dettaglio porta le stesse chiavi dell'elenco più quelle sue. L'elenco è ordinato per data, poi numero, dalla
  più recente.
- Nel lavoro `documento_generato_id` è **vuoto** se la stampa non può più uscire: il processo segna il tentativo
  fallito, non ne produce una.
- Il verbo non chiede il negozio aperto, come le letture.

**Le funzioni che l'applicazione chiama.** Tutte nello schema `shop` (P-1), col proprietario, per la sola veste
CLIENTE della sessione. Senza una veste cliente le letture rendono zero righe; il verbo rifiuta.

| Funzione | Che cosa rende |
| --- | --- |
| `shop.fn_fatture_totali()` | un oggetto: `alla_data` e `valute`, una voce per valuta |
| `shop.fn_fatture(p_limite, p_salta, p_filtro, p_dal, p_al)` | un oggetto: `totale_righe` e `righe`, una pagina dalla più recente |
| `shop.fn_fattura(p_fattura_id)` | un oggetto: la fattura col dettaglio |
| `shop.fn_fattura_chiedi_mail(p_fattura_id)` | il verbo del cliente: rende lo stato della richiesta |
| `shop.fn_fattura_pdf(p_fattura_id)` | c'è già, non cambia firma |

Sotto, non chiamabili dall'applicazione: `shop.fn_fatture_del_cliente` (le fatture che la veste legge, coi saldi
dalla base unica; chiede `script.fn_scope_fattura_letta_dal_cliente`) e `shop.fn_fattura_componi` (l'oggetto di una
fattura). Elenco e dettaglio passano dalla stessa composizione: un campo in più domani non cambia una firma.

**I totali**, `shop.fn_fatture_totali()`:

| Campo | Che cos'è |
| --- | --- |
| `alla_data` | la data operativa a cui valgono i numeri (D-F6) |
| `valute[].valuta_codice`, `valuta_simbolo` | la valuta |
| `valute[].da_pagare` | la somma dei residui da pagare. Un credito non la scala (D-F9) |
| `valute[].scaduto` | la parte di `da_pagare` con la scadenza passata |
| `valute[].a_credito` | la somma dei residui a credito, in positivo. Zero se non ce n'è |

Nessuna fattura da pagare: `valute` è vuoto, ed è lo schermo «Niente da pagare».

**L'elenco**, una riga per fattura:

| Campo | Che cos'è |
| --- | --- |
| `fattura_id`, `numero`, `data` | il numero già composto con la serie |
| `natura`, `natura_descrizione` | `FATTURA`, `NOTA_CREDITO`, `NOTA_DEBITO` |
| `cliente_id`, `utility_descrizione`, `fornitura_indirizzo` | la fornitura, come negli ordini |
| `valuta_codice`, `valuta_simbolo` | |
| `totale` | il totale da pagare del documento. Negativo per una nota di credito |
| `residuo` | ciò che resta. Negativo: a credito |
| `scaduto` | la parte del residuo con la scadenza passata |
| `scadenza` | la prossima rata non pagata; se tutto è pagato, l'ultima. Vuota senza rate |
| `stato_pagamento` | `DA_PAGARE`, `SCADUTA`, `PAGATA`, `A_CREDITO`: lo decide il database |
| `modalita_pagamento` | la descrizione del catalogo. Vuota se la fattura non la porta: la riga non si mostra |
| `pdf_disponibile`, `pdf_motivo_key` | come nel dettaglio dell'ordine: `shop.documenti.pdf_reason.non_disponibile` |
| `mail_richiedibile`, `mail_motivo_key` | si può chiedere adesso, e se no perché |
| `mail_stato`, `mail_data` | l'ultima richiesta: `NESSUNA`, `IN_CORSO`, `INVIATA`, `FALLITA`, e quando |

I filtri dell'elenco: `p_filtro` vale `TUTTE` (anche se manca), `DA_PAGARE` (residuo da pagare), `SCADUTE` (scaduto
maggiore di zero); un altro valore è `E_PARAMETRO_INVALIDO`. `p_dal` e `p_al` sulla data della fattura, estremi
compresi. `totale_righe` segue i filtri. Pagina: 50 righe se non detto, 200 al massimo, come gli ordini.

**Il dettaglio** aggiunge alla riga dell'elenco:

| Campo | Che cos'è |
| --- | --- |
| `imponibile`, `imposta`, `totale_documento` | i totali della fattura |
| `riepilogo_iva[]` | `aliquota`, `natura` (se esente), `imponibile`, `imposta` |
| `rate[]` | `numero_rata`, `rate_totali`, `data_scadenza`, `importo`, `pagato`, `residuo`, `stato` (`DA_PAGARE`, `SCADUTA`, `PAGATA`) |
| `pagamenti[]` | il denaro arrivato: `data`, `importo`, `numero_rata` (può mancare) |
| `altri_regolamenti[]` | ciò che ha chiuso un importo senza denaro: `data`, `importo`, `numero_rata`, `tipo` (`FONDO`, `COMPENSAZIONE`) |

«In lavorazione» non esce da nessuna parte. La fattura di un altro, quella non inviata e quella che non esiste
rispondono `E_FATTURA_NON_TROVATA`.

**La mail su richiesta.**

- **La tabella:** `shop.fatture_mail_richieste`, una riga per richiesta: fattura, chi l'ha chiesta e quando, e le
  colonne d'invio con gli stessi nomi e stati del carrello (`stato` `DA_FARE`, `IN_INVIO`, `FALLITA`; `email_id`,
  `tentativi`, `ultimo_errore`). La legge l'operatore della sua azienda; il cliente passa dalle funzioni.
- **Il verbo** `shop.fn_fattura_chiedi_mail` rifiuta, nell'ordine:

  | Codice | Quando | Chiave del motivo, per spegnere il pulsante |
  | --- | --- | --- |
  | `E_FATTURA_NON_TROVATA` | la fattura non è fra quelle che il cliente legge | — |
  | `E_PORTALE_MAIL_SENZA_PDF` | non c'è una stampa che può uscire | `portale.fatture.mail_reason.senza_pdf` |
  | `E_PORTALE_MAIL_SENZA_CONTATTO` | nessun contatto predefinito con una mail | `portale.fatture.mail_reason.senza_contatto` |
  | `E_PORTALE_MAIL_GIA_RICHIESTA` | una richiesta è ancora in corso | `portale.fatture.mail_reason.gia_richiesta` |

  Le tre chiavi sono quelle che elenco e dettaglio mettono in `mail_motivo_key`. I codici sono nuovi, classe
  «conflitto di stato», coi messaggi in italiano.
- **Il processo:** il terzo tipo di lavoro, `FATTURA`, accanto a `CONFERMA` e `AVVISO`. `shop.fn_invio_lavoro` lo
  rende con tre campi in più: `fattura_id`, `fattura_numero`, `documento_generato_id` (la stampa che il cliente
  scaricherebbe: il processo **non** ne produce una). I quattro verbi (`fn_invio_bozza`, `_partito`, `_fallito`,
  `_blocca`) prendono già il tipo: accettano `FATTURA` senza cambiare firma.
- **La bozza** (C-8, verificato): nasce da `config.fn_email_bozza_da_documento`, come quella della conferma
  d'ordine. Il BE segue la strada di `_bozza_conferma`, senza il passo che produce la stampa. Serve un modello di
  mail nuovo nel seed, `PORTALE_FATTURA_RICHIESTA`, con le variabili `fattura_numero`, `fattura_data`, `azienda`.
- **Che cosa legge il cliente:** `mail_stato` e `mail_data`, mai l'indirizzo (D-F12).

**Le scelte fatte scrivendo.**

| # | Scelta | Proposta |
| --- | --- | --- |
| S-1 | Le letture rendono un oggetto (`jsonb`) o una tabella come `shop.fn_ordini`? | **Un oggetto**, anche l'elenco: è ciò che dice il piano («un campo in più domani non cambia la firma»). L'elenco degli ordini resta com'è |
| S-2 | `totale` è il totale da pagare o il totale del documento? | **Il totale da pagare** nell'elenco, perché è quello da cui la base dei saldi toglie i pagamenti: `totale` e `residuo` si leggono insieme. Il totale del documento sta nel dettaglio, con imponibile e imposta |
| S-3 | In testa esce anche «a tuo credito»? | **Sì, come terzo numero che lo schermo può non mostrare.** D-F9 lo lasciava aperto; darlo ora evita un giro di ritorno |
| S-4 | Fondi e compensazioni nel dettaglio | **Un elenco a parte**, `altri_regolamenti`: il cliente vede perché una rata è chiusa senza leggere «pagamento ricevuto» |
| S-5 | Prefisso dei codici e delle chiavi nuove: `SHOP` o `PORTALE`? | **`PORTALE`**: la pagina serve anche a chi non ha il negozio. I codici del negozio restano `E_SHOP_*` |
| S-6 | Dopo una richiesta fallita il cliente può riprovare subito? | **Sì**: «in corso» sono solo `DA_FARE` e `IN_INVIO`. È D-F12: riprova il cliente, l'operatore non ha un gesto |

**Dalla corsa dei pgTAP del 2027-01-01** (deciso da Tid lo stesso giorno, scritto in
[brief-negozio-area-clienti](../../work-in-progress/brief-negozio-area-clienti.md) §22): la richiesta di mail ha il suo tipo di legame della fattura
(`RICHIESTA_MAIL`, un pezzo che la segue) col ramo in `vendite.fn_fatture_legami` (`20261230-40`); l'uso di
`E_FATTURA_NON_TROVATA` in `shop.fn_fattura_chiedi_mail` per la fattura senza id è legittimo, e la baseline del rubinetto
degli accumulatori lo registra.

### 10.7 Giro BE/FE: diario — 2027-01-01

Scritto dalla sessione BE/FE (`dev/backend-tid`) su richiesta di Tid. **Niente è committato.** Chi riparte legge
questa sezione per prima.

**Che cosa è fatto**, coi punti del §8.

| Punto | Che cosa | Dove |
| --- | --- | --- |
| 12 | Le quattro rotte del cliente, più il PDF che si è spostato con loro | `apps/portale/api/views_fatture.py`, `services/fatture_service.py`, `db/fatture_repository.py` |
| 13 | I codici: i nove nuovi hanno la policy generata e il ripiego senza segnaposto | `error_policies_generated.py` (rigenerato), `error_messages_fallback.py` |
| 14, 16, 17 | Le due pagine, i due gesti, le due cifre in testa, le chiavi in italiano e in inglese | `frontend/src/portale/fatture/`, `locales/` |
| 15 | Il terzo lavoro, `FATTURA`: allega la stampa del lavoro, non ne produce una, non passa il destinatario | `apps/portale/services/negozio_invio_service.py` |
| 3 | La voce «Fatture» nella barra, per ogni veste cliente, anche senza negozio | `portale/navigazione.js`, `router/index.js` |
| 6 | «Zero righe, non 403»: la fattura di un altro, quella non inviata e quella che non esiste | `apps/portale/tests/db/test_fatture_db.py` |
| 7 | La cache (A-4): `Cache-Control: private, no-store` su ogni risposta dell'area clienti | `PortaleAPIView` in `apps/core/api/base_views.py` |
| 10 | Verificato: nessuna pagina conta su `E_SHOP_PDF_NON_DISPONIBILE` per una fattura non inviata | — |
| 11 | «Dichiara inviata»: le due rotte, il dettaglio della fattura che dice se si può, il pulsante sulla **fattura** | `apps/vendite/…/dichiara_inviata_*`, `useDichiaraInviata.js`, `FatturaDrawer.vue` |
| 9, 18 | La doc del backend e la guida d'uso | `backend/portale/manual/api_fatture.md`, `backend/vendite/manual/api_dichiara_inviata.md`, `uso/area-clienti-fatture.md` |

Le rotte:

| Rotta | Chi |
| --- | --- |
| `GET /api/v1/portale/fatture/totali/` | cliente |
| `GET /api/v1/portale/fatture/?filtro=&data_da=&data_a=&limit=&offset=` | cliente |
| `GET /api/v1/portale/fatture/<id>/` | cliente |
| `GET /api/v1/portale/fatture/<id>/pdf/` | cliente (c'era già) |
| `POST /api/v1/portale/fatture/<id>/chiedi-mail/` | cliente |
| `POST /api/v1/vendite/fatture/<id>/dichiara-inviata/` | operatore con `dichiara_fatture_inviate` |
| `POST /api/v1/vendite/lotti/<id>/dichiara-inviate/` | operatore con `dichiara_fatture_inviate` |

**Il censimento applicativo dei lettori** (§6.2), rifatto all'arrivo: il cliente arriva al database solo dai
repository di `apps/portale/db/`. Nessuno leggeva una fattura non inviata o un ordine in bozza contandoci: niente da
adeguare oltre a ciò che il giro DB ha già corretto.

**R-F5 — la richiesta al team DB. È una sola.**

Il pulsante «Dichiara inviate» sul lotto non è costruito, perché il frontend non ha da dove sapere **quando
proporlo**. Le azioni del lotto a video vengono tutte dal database (`script.fn_available_actions_lotto`, con
`enabled` e `reasons`, e `azioni_permesse` sulla riga della lista): `useLottoAzioni.js` non riscrive nessuna
precondizione in JavaScript, ed è una regola scritta in testa a quel file dopo un pulsante-vicolo-cieco trovato a
video. Per la fattura il motivo c'è (`script.fn_check_fattura_dichiarabile_inviata`); per il lotto no.

Che cosa serve:

- che il lotto dica se «dichiara inviate» si può, col motivo quando non si può: nella capability del lotto, come gli
  altri verbi, e sulla riga della lista per il kebab;
- la regola di D-F23, qui sotto, decisa: **(b)**. Il lotto dichiara le fatture che si possono ancora dichiarare,
  salta quelle già inviate e si ferma per gli altri motivi. Il motivo del lotto dice quindi «non si può» quando una
  fattura è ferma per un motivo diverso da «già inviata», o quando non resta niente da dichiarare.

Lato BE/FE, dopo: una voce in `VERBI` di `useLottoAzioni.js` con la chiamata che c'è già. La rotta oggi passa al
verbo tutte le fatture del lotto, come dice il §8 punto 11; un lotto senza fatture è rifiutato dal backend con un 400.
⚠️ Superato il 2027-01-02 (§10.8, «Giro BE/FE della riga 5-ter»): la rotta chiama il verbo del lotto, che sceglie
lui le fatture, e il lotto senza niente da dichiarare lo dice il database con un 409.

**D-F23 — decisa da Tid il 2027-01-02: (b).**

| # | Domanda | Proposta, accolta |
| --- | --- | --- |
| D-F23 | **Che cosa fa «Dichiara inviate» su un lotto dove qualche fattura è già inviata?** Il verbo è «tutte o nessuna», e «già inviata» è un rifiuto: un lotto di cui si è dichiarata una fattura singola non si può più dichiarare per intero, e nemmeno quello in cui una fattura è partita verso lo SDI. (a) resta così, e il lotto si dichiara solo quando nessuna sua fattura è uscita; (b) il lotto dichiara le sole fatture che si possono ancora dichiarare, e si ferma per gli altri motivi (senza numero, in correzione, scartata, invio in corso) | **(b)**: «già inviata» è lo stato a cui il gesto vuole arrivare, non un difetto della fattura. Con (a) il gesto sul lotto smette di servire proprio dopo il primo uso di quello sulla fattura. La regola va nel database: o un parametro del verbo, o una funzione del lotto che sceglie le fatture |

**Le scelte fatte scrivendo — confermate da Tid il 2027-01-02, tutte come sono.**

| # | Scelta | Perché |
| --- | --- | --- |
| B-1 | L'elenco risponde `{count, results}`, non `{totale_righe, righe}` com'è nel database | le liste dell'API hanno una forma sola (`api.md` §Paginazione, col suo presidio). Le righe passano come sono; `count` è il `totale_righe` della funzione, che segue i filtri anche oltre l'ultima pagina |
| B-2 | Le fatture hanno i loro file nell'app `portale` (`views_fatture`, `fatture_service`, `fatture_repository`), e il PDF della fattura è uscito da quelli del negozio | le fatture non sono del negozio (§8 punto 1). Il frontend: `src/portale/fatture/` |
| B-3 | La regola della cache sta nella base di **tutte** le rotte dell'area clienti, non solo in quelle delle fatture | A-4 chiede una regola per l'area. Non copre un rifiuto sollevato dal service, che porta un messaggio e non un documento |
| B-4 | `a_credito` non si mostra in testa | S-3 lo lascia libero e D-F9 non l'ha deciso. Il credito si legge sulla riga della nota. Aggiungerlo è una riga |
| B-5 | «Niente da pagare» è un riquadro sopra l'elenco, non uno schermo a sé | D-F13: un elenco solo. Chi non deve niente vede comunque le sue fatture col PDF |
| B-6 | Nel dettaglio resta la frase «i pagamenti compaiono quando li registriamo», senza data; cadono «Come pagare» e l'IBAN | D-F1. La data di D-F6 c'è solo nei totali, da cui arriva |
| B-7 | L'assistente non ha un tool per «Dichiara inviata» | è un gesto che non si annulla, con un permesso che nessun profilo riceve alla nascita. Si aggiunge se Tid lo chiede |

**Messo in comune** (regola del 2, dentro l'app `portale`, nessun building block fra domini):

- `apps/portale/api/_comuni.py`: gli schemi delle risposte composte e lo scarico di un file, che erano nelle view
  del negozio;
- `apps/portale/db/_helpers.py`: le due forme di lettura di una funzione `shop.fn_*` (una riga, un oggetto);
- `apps/portale/services/file_concesso.py`: il file che il database ha concesso, pronto per lo scarico;
- `NegozioInvioService._bozza_da_stampa`: la bozza da una stampa, per conferma d'ordine e fattura (era
  `_bozza_conferma`);
- `apps/portale/tests/db/_base.py`: il mondo dei pgTAP, la sessione del cliente e le chiamate, per i test del
  negozio e delle fatture;
- la classe `negozio-scelte` in `negozio.css`: i chip di scelta, per le categorie del catalogo e i filtri delle
  fatture.

Nei cataloghi: la riga di `PortaleAPIView` (backend) porta la cache, e una riga nuova per i pezzi delle fatture
(frontend). Indici rigenerati.

**Trovato scrivendo.**

- `./manage-env.sh genera_error_policies` ha portato **nove** codici, non otto: c'era anche
  `E_EMAIL_AZIENDA_INESISTENTE`, del brief del negozio (§21.4). Ha il suo ripiego.
- §8 punto 18 chiedeva i tre codici nella §Tassonomia errori di `api.md`: quella sezione non elenca i codici uno per
  uno. Stanno nelle pagine `manual/` delle rotte; in `api.md` sono entrate le due pagine nell'elenco degli endpoint.
- «Dichiara inviata» su una fattura già inviata resta a video, spento col suo motivo, come «Correggi».
- Il pre-commit era rosso per una chiave che il database manda e i locales non avevano,
  `config.tipi_entita.carrello_negozio`: è la richiesta del brief del negozio, §22.5 punto 1. Aggiunta in questo giro,
  e segnata là.

**I test** (2027-01-01).

| Che cosa | Esito |
| --- | --- |
| Backend, senza database e sul database vero come applicazione (`ZEROERP_TEST_DB_E2E=1`): tutta l'app `portale`, «Dichiara inviata» (rotte e database), il dettaglio della fattura, e i cancelli delle rotte, dei codici, dell'envelope e dei mock | 129 su 129 |
| I file di test nuovi: `portale/tests/api/test_fatture_views.py`, `portale/tests/db/test_fatture_db.py`, `vendite/tests/api/test_dichiara_inviata_api.py`, `vendite/tests/db/test_dichiara_inviata_db.py`; casi nuovi in `test_negozio_invio_db.py` e `test_invia_conferme_negozio.py` | dentro i 129 |
| Frontend: `portale/fatture/fatture.spec.js` (9), `vendite/composables/useDichiaraInviata.spec.js` (7), più area clienti, componenti di vendite, rotte, icone, traduzioni | 240 su 240 |
| `ruff`, `mypy` a cricchetto, `eslint` | puliti |

La suite intera non è stata lanciata: si lancia alla chiusura del brief.

**Per il collaudo a video.**

1. Ricaricare il backend (`kill -HUP` sul master di gunicorn) e il frontend.
2. Da operatore con l'azione `dichiara_fatture_inviate`: aprire una fattura numerata, «Dichiara inviata», confermare.
3. Dall'area clienti di quel cliente: «Fatture». Totali, filtri, periodo, dettaglio.
4. Il PDF e la mail chiedono una stampa della fattura: finché non c'è i due pulsanti sono spenti col motivo.
5. La mail parte col giro di `invia_conferme_negozio`, e la spedisce `send_pending_emails`.

**`/verifica` — 2027-01-01.** Revisione in una sessione nuova, sul lavoro non committato. Niente di classe A.

- Corretto (B): nel dettaglio di un documento a credito il riquadro «A tuo credito» mostrava il residuo col meno
  («A tuo credito −45,75 €»), che si legge come un debito. Ora la cifra esce senza segno (`credito` in
  `portale/fatture/formato.js`); il totale del documento tiene il suo. Caso 7-bis di `fatture.spec.js`, rosso col
  codice di prima.
- Guide: rilette sugli oggetti del giro fatturazione («Dichiarare inviata una fattura»), negozio-area-clienti §6.4 e
  §6.5, architettura-multi-face-auth §7.2, gestione-mail. **Coerenti**; nessuna da aggiornare.
- «Mostra altre» era alla **terza copia** (catalogo, ordini, fatture: stessa lettura a finestra con lo scarto della
  risposta vecchia). **Estratto il 2027-01-02** (ok Tid) nel building block `useMostraAltre`
  (`frontend/src/portale/useMostraAltre.js`), con la scelta di Tid sulla paginazione: resta «Mostra altre», non i
  numeri di pagina, e **l'elenco ricorda la posizione**. Chi apre una fattura (un ordine, un articolo) e torna
  ritrova filtri, righe a video e altezza della pagina; chi entra dal menu o ricarica la pagina parte dall'inizio. Le
  righe per volta scendono a 10 su ordini e fatture e a 12 sul catalogo (Tid). Il ricordo sta nella
  voce di cronologia del browser e tiene solo *quante* righe erano a video: al ritorno si rileggono. Per questo
  `TornaIndietro` ora torna nella cronologia quando si arriva proprio dalla pagina di sopra, invece di aprirne una
  voce nuova. File: `useMostraAltre.js` e il suo spec (nuovi), `CatalogoGriglia.vue`, `OrdiniView.vue`,
  `FattureView.vue`, `TornaIndietro.vue`, i quattro spec, il catalogo dei building block, la guida d'uso delle
  fatture. Da provare a video nel collaudo: il ritorno col link, col tasto del browser e col gesto del telefono.
  Niente «Mostra meno» (Tid): al suo posto **«Torna su»**, un pulsante del layout dell'area clienti
  (`portale/components/TornaSu.vue`) che compare dopo una schermata di scorrimento e riporta in cima, su tutte le
  pagine. Da provare a video: la posizione sopra la barra in basso del telefono e sopra la barra d'azione del carrello.
- Per R-F5: la rotta del lotto prende le fatture da `VenditePipelineRepository.list_fatture_by_lotto`, che oltre il
  suo tetto (50.000) tronca con un avviso nel log. Su «tutte o nessuna» un elenco troncato dichiarerebbe una parte
  del lotto senza dirlo. La scelta delle fatture del lotto va nel database, con la risposta a D-F23.

**Resta da fare:** il collaudo a video (fatto il
2027-01-02 per gli elenchi: «Mostra altre» col ricordo della posizione e «Torna su»; il pulsante sul lotto è
scritto lo stesso giorno, §10.8); alla
chiusura la suite intera, i rimandi del §9 e l'archiviazione.

### 10.8 R-F5: il lotto dichiarato inviato — giro DB, 2027-01-02

**Stato: applicato e committato il 2027-01-02.** Scritto, provato sullo scratch e passato da `/verifica-db` lo stesso giorno.

#### Piano a spunta

- [x] 2027-01-02 — la check del lotto, il verbo del lotto, la capability del lotto con l'azione nuova
- [x] 2027-01-02 — il codice nuovo nei due CSV, il pgTAP, il conteggio del rubinetto (112 → 113)
- [x] 2027-01-02 — la prova sullo scratch: andata, rosso col mutante, ritorno, vicini e presidi
- [x] 2027-01-02 — la guida `fatturazione` e la pagina manuale di `fn_available_actions_lotto`
- [x] 2027-01-02 — `/verifica-db` in una sessione nuova: nessun difetto nei changeSet, tre correzioni a test e pagine (più sotto)
- [x] 2027-01-02 — Tid: l'apply di `20261230-41`, `-42`, `-43` coi due CSV (`EXECUTED` su dbdev, `EXECUTE` sul verbo a `zeroerp_app`)
- [x] 2027-01-02 — Tid: i pgTAP verdi come applicazione, la doc auto-generata rigenerata (due pagine nuove, la capability aggiornata)
- [x] 2027-01-02 — il commit
- [x] 2027-01-02 — team BE/FE: la richiesta qui sotto (riga 5-ter), scritta e provata; da committare

#### Che cosa è scritto

| File | Che cosa fa |
| --- | --- |
| `20_code/script/20261230-41-create-fn-check-lotto-dichiarabile-inviato-mctit.yaml` | `script.fn_check_lotto_dichiarabile_inviato(lotto_id)`: rende `[]` oppure **un** motivo. Se una fattura del lotto ha un motivo diverso da «già inviata», rende quel motivo com'è (la prima per id). Se non resta nessuna fattura dichiarabile (lotto vuoto, o tutte già inviate), rende `NIENTE_DA_DICHIARARE` |
| `20_code/vendite/20261230-42-create-fn-dichiara-lotto-inviato-mctit.yaml` | `vendite.fn_dichiara_lotto_inviato(lotto_id)`: permesso `dichiara_fatture_inviate`, lotto nel perimetro dell'operatore, lucchetto sulle fatture del lotto, poi **chiama la check** e solleva il suo motivo; dichiara le fatture dichiarabili passando per `vendite.fn_dichiara_fatture_inviate`. Non scrive `fatture_sdi` di suo |
| `20_code/script/20261230-43-update-fn-available-actions-lotto-dichiara-inviate-mctit.yaml` | `script.fn_available_actions_lotto` rende anche `dichiara_inviate`, a chi ha il permesso, con `enabled` e `reasons` della check. `can_change_state` non la conta: non è un passaggio di stato |
| `80_data/sql/config/codici_errore.csv`, `messaggi_errore.csv` | `E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO` (`CONFLITTO_STATO`), messaggio italiano con id 1844 |
| `db/pgtap/vendite/test-dichiara-lotto-inviato-v1.sql` | 19 asserzioni: forma, permesso, lotto nullo e inesistente, fattura senza numero, invio in corso (tutte o nessuna), lotto misto (dichiara le due dichiarabili, non tocca la già inviata), lotto tutto inviato, lotto vuoto, altra azienda, presidio sul sorgente |
| `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` | il conteggio dei chiamanti del rubinetto, 112 → 113 |

La regola è quella di D-F23 (b): **le già inviate si saltano, ogni altro motivo ferma tutto, e senza niente da
dichiarare il lotto lo dice**. Verbo e capability leggono la stessa check: il pulsante acceso e il verbo che
riesce sono la stessa risposta.

#### Scelte fatte scrivendo, da confermare

| # | Scelta | Perché | L'alternativa |
| --- | --- | --- | --- |
| L-1 | Un codice nuovo, `E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO`, per il lotto vuoto e per il lotto già tutto inviato | Sono la stessa risposta per chi guarda: non c'è niente da fare. `E_FATTURA_GIA_INVIATA` parla di una fattura e porta il suo numero | Due codici distinti, vuoto e tutto inviato |
| L-2 | La check solleva `E_LOTTO_NON_TROVATO` su un lotto che non c'è, invece di renderlo come motivo | Un lotto che non c'è non ha un pulsante da spegnere: è una chiamata sbagliata, come nelle check sorelle del lotto | Un motivo in più nell'elenco |
| L-3 | L'azione è resa in **ogni stato** del lotto a chi ha il permesso; la spegne solo la check | Lo stato del lotto non dice niente sull'invio delle sue fatture: lo dicono le fatture. Un lotto in bozza ha fatture senza numero, e la check lo dice col motivo giusto | Una matrice stato → azione, come per i passaggi |
| L-4 | Nessun lucchetto sulla riga del lotto: il verbo blocca le **fatture**, in ordine di id | Il verbo scrive sulle fatture, non sul lotto; l'ordine per id è quello del verbo della fattura, quindi i due non si incrociano | Bloccare anche il lotto |

#### Limiti dichiarati

- **Il costo cresce col lotto.** La check del lotto chiama la check della fattura una volta per fattura, due passate
  nel caso peggiore; il verbo la rilegge per scegliere che cosa dichiarare. La capability la paga a ogni apertura
  del dettaglio. La via d'uscita, se serve, è un nucleo a insieme condiviso dalle due check: non è scritto.
- La prova è fatta sullo scratch, **da proprietario**: non vede ciò che vede l'applicazione. I pgTAP come
  applicazione li lancia Tid.
- Il rubinetto dei codici contro un database e `check_license.py` sui file nuovi **non sono stati lanciati**
  (il secondo guarda l'indice di git, vuoto).
- Le pagine `manual/` delle due funzioni nuove **non sono scritte**, come per le sorelle della fattura
  (`fn_check_fattura_dichiarabile_inviata`, `fn_dichiara_fatture_inviate`): la regola sta nel COMMENT e nella guida.

#### Prove — 2027-01-02, scratch, in ROLLBACK

- Il test nuovo: 19 su 19 con l'estratto; senza, si interrompe (atteso). Con lo `search_path` del runner: 19 su 19.
- **Rosso col mutante**: tolta dalla check l'esclusione di «già inviata», il test si ferma al lotto misto.
- **Ritorno**: i tre rollback in ordine inverso tolgono le due funzioni e riportano la capability di prima
  (`test-available-actions-lotto-v1` 17 su 17).
- Vicini e presidi, senza e con l'estratto: venti file, tutti verdi con l'estratto. Due note: il rubinetto è rosso
  **senza** l'estratto (il conteggio 113 è del giro), e `test-sec-functions-owner-riservato-v1` ha 5 rossi
  **di prima**, uguali senza e con (lanciato da proprietario).
- Cancelli: `guardrail_forme_changeset`, `guardrail_run_on_change`, `guardrail_precondition_seed`,
  `guardrail_pgtap_testo_catalogo`: verdi. CSV: numero dei campi giusto su ogni riga, nessun doppione; l'id 1844 è
  libero sullo scratch e su dbdev.

#### Guide

| Guida | Esito |
| --- | --- |
| `fatturazione` | **indietro, aggiornata**: «Dichiarare inviata una fattura» ora dice che cosa fa il lotto |
| `gestione-dei-pagamenti`, `integrazione-ai`, `pgtap-come-si-scrive-un-test` | nominano solo `fatturazione_lotti`, che non cambia: **non rilette** |
| `modello-documento-di-vendita`, «L'emissione», la forma della fattura | **indietro, aggiornata** dalla `/verifica-db`: fra i pulsanti del lotto e della fattura mancava «dichiara inviata», che non è un passaggio di stato |
| `architettura-permessi-e-autorizzazioni` §2.3, l'azione `dichiara_fatture_inviate` | **coerente**: l'azione è la stessa per la fattura e per il lotto |
| `Messaggi-di-Errore-e-Generazione-Log` | **coerente**: codice nuovo nei due CSV, motivo sollevato dal rubinetto |
| `linee-guida-sql` §12.4 | **indietro, aggiornata** dalla `/verifica-db`: la check nuova fra quelle da cui il lotto prende i `reasons` |
| le altre che `scripts/guide_coinvolte.py` trova sui file del giro (18 guide, 3 note di dominio) | nominano solo building block che il giro usa e non cambia (`fn_log_and_raise_error`, `fn_scope_ef_via`, `fn_utente_di_sessione`, `config.messaggi_errore`, `vendite.fatture`): **non rilette** |
| `dbzero/script/manual/fn_available_actions_lotto.md` | aggiornata: l'azione nuova, che non è un passaggio |

#### `/verifica-db` — 2027-01-02

Sessione nuova, sui file non committati. I tre changeSet non sono applicati su dbdev (letto dal `databasechangelog`).

**Nei changeSet e nei CSV: nessun difetto.** Il corpo di `fn_available_actions_lotto` è quello della doc
auto-generata più il solo blocco nuovo; le proprietà fuori dal corpo sono ripetute; le `preConditions` guardano
funzioni nate prima; verbo e capability leggono la stessa check e lo stesso permesso; i due CSV hanno i campi
giusti, nessun doppione, l'id 1844 è libero su dbdev.

**Corretto**

| Classe | Dove | Che cosa |
| --- | --- | --- |
| C | `db/pgtap/vendite/test-dichiara-lotto-inviato-v1.sql`, caso 11 | Che `can_change_state` non conti «dichiara inviate» era scritto nel COMMENT e nella pagina manuale, e nessun test lo asseriva. Ora il caso 11 lo chiede sul lotto definitivo, che non ha passaggi manuali: azione accesa, `can_change_state` falso |
| C | `docs/it/guide/modello-documento-di-vendita.md` | Guida indietro (tabella qui sopra) |
| C | `docs/it/linee-guida-sql.md` §12.4 | La check nuova nell'elenco delle check del lotto |

**Prova, scratch, in ROLLBACK, da proprietario** (`-41`, `-42`, `-43` e il seed simulato dai due CSV): il test
nuovo 19 su 19 dopo la correzione; `test-available-actions-lotto-v1` 17, `test-dichiara-fatture-inviate-v1` 17,
`test-fattura-lotto-al-modello-v1` 22, rubinetto 7 con l'estratto (6 senza: il 113 è del giro); i presidi
`test-definer-senza-public-v1`, `test-security-definer-search-path-v1`, `test-verbi-permesso-v1`,
`test-app-definer-dichiarate-v1` uguali senza e con.

**Non vale la pena** (classe D, non si ripropone)

- Il lotto con una fattura di un'altra azienda, che solo il SUPER_ADMIN può comporre: all'operatore la capability
  dice «fattura non trovata» anche quando quella fattura è già inviata e il verbo la salterebbe. Il pulsante è
  spento dove il verbo passerebbe; il verso opposto non c'è, perché il verbo delle fatture chiede il perimetro
  fattura per fattura.
- Una passata sola nella check al posto di due: nel caso comune (nessuna fattura ferma) la seconda si ferma alla
  prima fattura dichiarabile, e il guadagno è una chiamata.

#### Richiesta al team BE/FE (riga 5-ter)

Il DB cambia per primo; finché il BE non passa al verbo nuovo, la rotta di oggi continua a funzionare com'è.

**Backend**

1. `backend/apps/vendite/db/dichiara_inviata_repository.py`: un metodo nuovo che chiama
   `vendite.fn_dichiara_lotto_inviato(lotto_id)`. Rende le stesse tre colonne del verbo della fattura
   (`fattura_id`, `fattura_sdi_id`, `tentativo_num`), **solo per le fatture dichiarate ora**: le già inviate non
   ci sono.
2. `backend/apps/vendite/services/dichiara_inviata_service.py`, `dichiara_lotto`: chiama il metodo nuovo. Si
   ritirano la lettura `pipeline.list_fatture_by_lotto` (col suo tetto di 50.000) e il 400 `E_VENDITE_VALIDATION`
   sul lotto vuoto: il lotto vuoto ora lo dice il DB, con `E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO`. Il controllo
   `lotto_visibile` può restare o andarsene: il verbo rende `E_LOTTO_NON_TROVATO` per il lotto inesistente e per
   quello di un'altra azienda.
3. La policy di `E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO` (409, conflitto di stato), là dove stanno quelle dei codici
   del verbo della fattura, col suo messaggio di ripiego.
4. `backend/apps/vendite/api/views_dichiara_inviata.py`: la risposta della rotta del lotto. Oggi conta le fatture
   passate; ora conta quelle **rese** dal verbo.
5. Test: `tests/api/test_dichiara_inviata_api.py`, `tests/db/test_dichiara_inviata_db.py` (lotto misto, lotto
   tutto inviato, lotto vuoto, motivo che ferma). Da rileggere `tests/db/test_lotto_azioni_permesse_db.py` e
   `tests/services/test_lotto_capabilities_service.py`: se fissano l'elenco delle azioni del lotto, ora c'è
   `dichiara_inviate` per chi ha il permesso.
6. `docs/it/backend/vendite/manual/api_dichiara_inviata.md`: la rotta del lotto, con la regola e il codice nuovo.

**Frontend**

7. `frontend/src/locales/it.json` e `en.json`, due chiavi: `vendite.lotti.azione_dichiara_inviate` (l'etichetta)
   e `vendite.lotti.azione_reason.niente_da_dichiarare_inviato`. Finché mancano, `check_i18n_keys.py` è rosso.
   Gli altri motivi arrivano con le chiavi `vendite.fatture.dichiara_inviata_reason.*`, che ci sono già.
8. `frontend/src/vendite/composables/useLottoAzioni.js`: la voce `dichiara_inviate` in `VERBI`, che chiama
   `POST /vendite/lotti/<id>/dichiara-inviate/`; e il suo spec.
9. Nel dettaglio del lotto l'azione arriva dalla capability, con `enabled` e `reasons`: spenta col motivo, mai
   nascosta a chi ha il permesso. Nel menu di riga dell'elenco vale il modello che c'è: la voce si propone per
   plausibilità (il permesso) e il verdetto arriva al click, dalla capability del dettaglio.
10. Il messaggio dopo la riuscita dice **quante** fatture sono state dichiarate: può essere meno del lotto.

#### Giro BE/FE della riga 5-ter — 2027-01-02

Scritto dalla sessione BE/FE (`dev/backend-tid`) su richiesta di Tid. **Niente è committato.**

**Che cosa è fatto**, coi punti della richiesta qui sopra.

| Punto | Che cosa | Dove |
| --- | --- | --- |
| 1 | `DichiaraInviataRepository.dichiara_lotto(lotto_id)` chiama `vendite.fn_dichiara_lotto_inviato` e rende le tre colonne, per le sole fatture dichiarate ora | `backend/apps/vendite/db/dichiara_inviata_repository.py` |
| 2 | `dichiara_lotto` chiama il metodo nuovo. Ritirati la lettura `list_fatture_by_lotto`, il 400 sul lotto vuoto e `lotto_visibile` (T-1) | `backend/apps/vendite/services/dichiara_inviata_service.py` |
| 3 | La policy di `E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO` (409), generata dal catalogo, e il ripiego senza segnaposto | `error_policies_generated.py` (rigenerato: una voce sola in più), `error_messages_fallback.py` |
| 4 | La rotta del lotto passa il solo lotto; `fatture` sono quelle rese dal verbo | `backend/apps/vendite/api/views_dichiara_inviata.py` |
| 5 | I test, qui sotto. `test_lotto_azioni_permesse_db.py` e `test_lotto_capabilities_service.py` riletti: non fissano l'elenco delle azioni della capability (il primo guarda `azioni_permesse`, i soli passaggi; il secondo un blob finto). Non cambiano | `tests/api/test_dichiara_inviata_api.py`, `tests/db/test_dichiara_inviata_db.py` |
| 6 | La pagina della rotta: la regola del lotto, il codice nuovo, da dove il pulsante sa se si può | `docs/it/backend/vendite/manual/api_dichiara_inviata.md` |
| 7 | Quattro chiavi, in italiano e in inglese: `vendite.lotti.azione_dichiara_inviate`, `.azione_reason.niente_da_dichiarare_inviato`, e le due del gesto, `.dichiara_inviate_conferma`, `.dichiara_inviate_esito` | `frontend/src/locales/it.json`, `en.json` |
| 8 | La voce `dichiara_inviate` in `VERBI`, con la chiamata `dichiaraLottoInviato` | `frontend/src/vendite/composables/useLottoAzioni.js` e lo spec, `frontend/src/vendite/api/lotti.js` |
| 9 | Nel dettaglio l'azione arriva dalla capability: accesa, oppure spenta col motivo. `LottoDrawer.vue` non cambia. Nel menu di riga la voce c'è su ogni lotto per chi ha il permesso (T-2), e al click decide la capability fresca | `useLottoAzioni.js`; icona e colore in `frontend/src/core/aspettoAzioni.js` e il suo spec (T-3) |
| 10 | Dopo la riuscita: «Fatture dichiarate inviate: {n}», dove n sono le fatture rese dal verbo | `useLottoAzioni.js` |

**Le scelte fatte scrivendo, da confermare.**

| # | Scelta | Perché | L'alternativa |
| --- | --- | --- | --- |
| T-1 | `lotto_visibile` esce dal service: il lotto che non c'è e quello di un'altra azienda li dice il verbo, con lo stesso `E_LOTTO_NON_TROVATO` | La richiesta lo lasciava libero. Il service dichiara in testa che permesso, perimetro e stato sono del verbo: tenerlo era la seconda sede dello stesso cancello, con una lettura in più | Tenerlo davanti al verbo |
| T-2 | Nel menu di riga «Dichiara inviate» si propone su **ogni** lotto, in coda, a chi ha l'azione `dichiara_fatture_inviate`; la nasconde il menu (`action`), non la riga | È L-3 portata sulla lista: lo stato del lotto non dice niente dell'invio, e la riga non porta le fatture. `azioni_permesse` tiene i soli passaggi di stato, e questo non lo è | Un campo sulla riga, dal database, che dica se proporla (sarebbe una richiesta al team DB) |
| T-3 | Icona e colore di «Dichiara inviata» sulla fattura (invio, arancio), e la conferma in rosso | È lo stesso gesto, e non si annulla | Un aspetto suo |
| T-4 | Il testo della conferma dice che vengono dichiarate le fatture non ancora inviate; l'esito dice quante | Chi conferma deve sapere che il lotto può dichiararne meno di quante ne ha | — |

**I test** (2027-01-02).

| Che cosa | Esito |
| --- | --- |
| Backend, sul database vero come applicazione (`ZEROERP_TEST_DB_E2E=1`): `tests/db/test_dichiara_inviata_db.py` (il motivo che ferma, le già inviate saltate, il lotto vuoto e quello che non c'è, l'azione nella capability accesa, spenta e nascosta) e `tests/api/test_dichiara_inviata_api.py` | 9 su 9 |
| I cancelli dei codici, delle rotte, dello schema OpenAPI, della chiave di idempotenza e dei mock (`apps.core.tests`) | verdi |
| Frontend: `useLottoAzioni.spec.js` (19, tre casi nuovi: 14, 15, 16), `aspettoAzioni.spec.js` (4), più gli spec di `vendite/composables`, `vendite/components` e `useDrawerActions` | 119 su 119 |
| Rosso col mutante: tolta la proposta della voce dal menu di riga, il caso 14 è rosso | fatto |
| `mypy` a cricchetto, `eslint`, `check_i18n_keys.py`, `genera_error_policies --check` | puliti |

**Non lanciato:** `ruff` (in locale non c'è: lo porta il pre-commit, al commit); la suite intera, che si lancia alla
chiusura del brief.

**`/verifica` del 2027-01-02** (sessione di revisione, sul non committato). Un difetto, corretto: tolto
`lotto_visibile` (T-1), la rotta `lotti/0/dichiara-inviate/` arrivava al verbo, che allo zero risponde
`E_VENDITE_CHIAMATA_NON_VALIDA`, un errore tecnico (500); prima era un 404. Ora il service risponde
`E_LOTTO_NON_TROVATO` al lotto non positivo, senza riprendersi il cancello del perimetro, che resta del verbo. Il caso
è in `test_il_lotto_che_non_c_e_e_quello_vuoto`, rosso col codice di prima. La pagina della rotta lo dice. Rilanciati:
i due moduli del backend sul database vero (9 su 9), `useLottoAzioni.spec.js` e `aspettoAzioni.spec.js` (23 su 23),
`check_i18n_keys.py`, `check_classi_morte.py`, `eslint` sui file toccati, `apps.core.tests` (2469), gli spec di
`src/vendite` e `src/core` (1502). Guide: riletta la sezione «Dichiarare inviata una fattura» di `fatturazione`, e
delle altre dieci trovate dallo script i soli passaggi che nominano gli oggetti del giro: coerenti.

**Guide** (`scripts/guide_coinvolte.py` sui file e sugli oggetti del giro): `fatturazione`, «Dichiarare inviata una
fattura», e `modello-documento-di-vendita` sono **coerenti**, aggiornate dal giro DB di R-F5;
`architettura-permessi-e-autorizzazioni`, `legami-della-fattura`, `configurazione-liste` e `storicizzazione-tabelle`
nominano oggetti che il giro usa e non cambia: **coerenti**. Nessun building block nuovo né ritirato: i cataloghi non
cambiano.

**Per il collaudo del lotto.**

1. Ricaricare il backend (`kill -HUP` sul master di gunicorn) e il frontend.
2. Da operatore con l'azione `dichiara_fatture_inviate`: aprire un lotto definitivo. «Dichiara inviate» è in barra;
   confermare, e leggere nel messaggio quante fatture sono state dichiarate.
3. Riaprire lo stesso lotto: il pulsante è spento, col motivo «non resta nessuna fattura da dichiarare inviata».
4. Un lotto emesso, con le fatture non ancora numerate: il pulsante è spento col motivo della fattura senza numero.
5. Un lotto di cui si è già dichiarata una fattura dal suo dettaglio: il lotto dichiara le altre.
6. Dall'elenco dei lotti, menu di riga: la voce c'è; su un lotto dove non si può, il clic mostra il motivo e non chiede
   conferma. Da un operatore senza l'azione: la voce non c'è, né in barra né nel menu.

---
{% include-markdown "signature-core.md" %}
