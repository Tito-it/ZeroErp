# Brief — L'area clienti: le fatture e che cosa resta da pagare

## ⏭️ Chi riparte — aggiornato al 2026-12-31

**Riparte: la sessione DB, col giro DB in corso (§10.3).** Il 2026-12-31 Tid ha confermato le proposte di D-F14, D-F15 e D-F18 … D-F20 e ha dato il via. Niente è scritto, né nel database né
nell'applicazione. Il 2026-12-31 Tid ha deciso tutte le domande del §5: valgono le proposte, con due differenze.
**Gli ordini entrano in questo giro** (D-F11). **Niente segno «addebito diretto»**: a video va la descrizione della
modalità di pagamento (D-F10). Lo stesso giorno la rilettura critica (§10) ha trovato che «inviata allo SDI» non è
uno stato della fattura, e che il piano si può fare con **un giro DB e un giro BE/FE** (§10.3): quel piano
sostituisce l'ordine del §0 e del §6.6.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Le domande del §5: decise il 2026-12-31 | §5 | fatto |
| 1-bis | Tid | Le domande della rilettura critica, D-F14 … D-F20: decise il 2026-12-31 | §10.2 | fatto |
| 2 | Tid | Il via al giro DB, sul piano del §10.3: dato il 2026-12-31 | §10.3 | fatto |
| 3 | sessione DB | Il giro DB: chi vede che cosa, fatture e ordini (R-F3), le letture (R-F2), la mail su richiesta (R-F4) | §6 | il via |
| 4 | Tid | `/verifica-db` in una sessione nuova, l'apply, i pgTAP come applicazione, la doc rigenerata | §6.5 | la riga 3 |
| 5 | team BE/FE | Le rotte e le pagine | §8 | la riga 4 |
| 6 | Tid | Il collaudo a video | — | la riga 5 |
| 7 | chi chiude | Guide, guida d'uso, archiviazione in `work-done/` | §9 | 1 … 6 |

**Decisioni aperte di Tid:** nessuna. Chiuse il 2026-12-31: D-F7 … D-F20 e P-1.
**Da committare:** questo brief, e i rimandi corretti in `analisi-modello-area-clienti.md`,
`brief-incassi-riconciliazione-rate-promemoria.md` e `.codex/PROJECT_CONTEXT.md`.

## 0. Il piano da percorrere

> ⚠️ L'ordine dei passi è quello del **§10.3** (2026-12-31): un giro DB e un giro BE/FE. Le voci qui sotto restano
> come elenco di ciò che va fatto.

- **Fase 0 — Le decisioni** (Tid)
  - [x] Il disegno dei quattro schermi e D-S3 — 2026-12-29
  - [x] Le decisioni sulla pagina, D-F1 … D-F6 — 2026-12-30
  - [x] Lo scarico del PDF (R-14 del negozio, Q-22) — applicato il 2026-12-30
  - [x] D-F7 … D-F13 e P-1 (§5, §6.1) — 2026-12-31
- **Fase 1 — DB** (§6)
  - [ ] Chi vede che cosa: la regola in una sede sola, nella policy e nelle letture (R-F3)
  - [ ] Lo stesso per gli ordini: la regola «fuori dalla bozza» nelle sei policy (D-F11)
  - [ ] Le letture: totali, elenco, dettaglio (R-F2)
  - [ ] La mail su richiesta: la tabella, il verbo, il terzo lavoro del processo (R-F4)
  - [ ] I pgTAP del §7, la postura, i registri
  - [ ] `/verifica-db`, apply, pgTAP come applicazione, doc rigenerata, commit
- **Fase 2 — BE/FE** (§8)
  - [ ] Le rotte: totali, elenco, dettaglio, richiesta della mail
  - [ ] Il processo delle mail: il terzo lavoro
  - [ ] Le pagine, con la voce «Fatture» nella barra
  - [ ] La prova «zero righe, non 403» e la regola della cache (A-4)
- **Fase 3 — Doc e collaudo** (§9)
  - [ ] Le guide indietro, aggiornate nel giro che le tocca
  - [ ] La guida d'uso della pagina (A-5)
  - [ ] Il collaudo a video
  - [ ] Archiviazione in `work-done/`

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-31, su richiesta di Tid.
> **A chi:** Tid; poi la sessione DB e il team BE/FE.
> **Origine:** [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1, che tiene le decisioni D-S3 e
> D-F1 … D-F6 e le richieste R-F1 … R-F4. Da qui in poi il lavoro si segue in questo brief.
> **Brief vicini verificati:**
>
> - [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1: è l'origine. Resta la sede delle decisioni
>   già prese; non è un piano di lavoro;
> - [brief-negozio-area-clienti](brief-negozio-area-clienti.md): ha già fatto lo scarico del PDF (R-14, §17) e ha
>   passato qui la mail su richiesta (Q-23, §16.2). Tiene il processo delle mail che R-F4 riusa (§3.5, §14.4) e la
>   base dell'area clienti nel frontend (§5.1). Non copre le letture delle fatture né i saldi;
> - [brief-incassi-riconciliazione-rate-promemoria](brief-incassi-riconciliazione-rate-promemoria.md) §3.3: «le
>   scadenze nel portale clienti», mai iniziate. **Assorbite qui**: sono la stessa pagina. Le due avvertenze del suo
>   §3.4 valgono anche per il cliente (§3);
> - [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md) e la
>   [bozza a video](allegati/negozio-bozza-interfaccia/README.md): i quattro schermi approvati.
>
> **Guide verificate** (2026-12-31, lette le sezioni che il lavoro tocca, non le guide intere):
>
> | Guida | Esito |
> | --- | --- |
> | [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md), «I saldi» e «Chi vede che cosa» | **coerente**: i numeri vengono dalla base unica dei saldi, e «in lavorazione» al cliente non si mostra |
> | [fatturazione](../../guide/fatturazione.md), gli stati della fattura | **coerente**, ed è da lì che nasce il primo fatto del §4 |
> | [negozio-area-clienti](../../guide/negozio-area-clienti.md) §6.4, §8, §11 | **guida indietro**: dice che la fattura per mail su richiesta non c'è, e nomina la sola bozza fra le fatture che il cliente non trova. Si aggiorna nel giro DB |
> | [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §5.1, §7.2, §12 | **guida indietro**: «il cliente vede tutto» va precisato con lo stato della fattura (D-F7), e le fatture escono dall'elenco del non costruito |
> | [gestione-mail](../../guide/gestione-mail.md), «La mail di un documento stampato» | **guida indietro**: nasce una terza mail preparata da un processo |
> | [documenti-e-stampe](../../guide/documenti-e-stampe.md) | **coerente** per ciò che ne riporta la guida del negozio (la stampa esce con la regola della mail) |
> | `termini-di-pagamento`, `legami-della-fattura`, `architettura-permessi-e-autorizzazioni`, `integrazione-ai` | **non lette**: nominano `vendite.fatture` o le rate. Si leggono all'inizio del giro DB |

---

## 1. Che cosa si costruisce

Il cliente che entra nell'area clienti trova una voce **«Fatture»**. In testa legge quanto gli resta da pagare e
quanto di quel totale è già scaduto. Sotto c'è l'elenco delle sue fatture, che può restringere a quelle da pagare, alle
sole scadute o a un periodo. Di ogni fattura apre il dettaglio (rate, pagamenti ricevuti, importi), scarica il PDF, e
può chiedere di riceverlo per mail.

Non paga da qui: vede, e paga come ha sempre fatto (D-S3).

La pagina serve anche a chi non ha il negozio: è dell'area clienti, non del negozio.

## 2. Che cosa è già deciso

Le decisioni stanno nell'[analisi](analisi-modello-area-clienti.md) §11.1 e nel
[brief del negozio](brief-negozio-area-clienti.md) §16.2. Qui una riga ciascuna.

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
([fatturazione](../../guide/fatturazione.md)). R-F3 nomina solo la bozza: una fattura «emessa» passerebbe, col suo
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
| D-F9 | **Un credito del cliente scala il totale da pagare?** | **No.** Il totale è la somma dei residui da pagare; il credito si legge sulla riga della nota. Compensare è un gesto dell'operatore, registrato ([gestione dei pagamenti](../../guide/gestione-dei-pagamenti.md), «La compensazione»): finché non lo fa, il cliente deve l'intero. Se lo si vuole in testa, una terza cifra «a tuo credito» accanto alle due |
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
[guida degli accessi](../../guide/architettura-multi-face-auth.md) §7.2 prevede che una rotta del portale possa usare
gli stessi service dell'operatore contando sulla policy.

⚠️ È una **garanzia che si stringe**, e va censita come una ritirata: chi oggi, con la veste cliente, conta di
leggere una fattura non fiscale o un ordine in bozza (pgTAP del perimetro, viste, funzioni). Il censimento lato DB è il primo passo del
giro; quello applicativo lo fa la sessione DB in lettura e finisce nel §8.

⚠️ Diciannove policy toccate, tredici delle fatture e sei degli ordini: prima di scriverle si rilegge la sezione sulle prestazioni delle
[linee guida SQL](../../linee-guida-sql.md) (§13), e il costo si misura sul piano della query, non a occhio.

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

- [ ] Le guide non lette (testata) e le sezioni delle linee guida SQL che il giro tocca
- [ ] Il censimento dei lettori della garanzia che si stringe (§6.2)
- [ ] La regola di visibilità, le tredici policy, `shop.fn_fattura_pdf`
- [ ] La regola degli ordini, le sei policy, `shop.fn_ordini_del_cliente` (D-F11)
- [ ] Le tre letture
- [ ] La tabella delle richieste, il verbo, il processo, il contatto estratto
- [ ] Codici d'errore e messaggi, postura, registri
- [ ] I pgTAP del §7
- [ ] Le pagine `manual/`, le guide indietro
- [ ] La prova sullo scratch, il contratto del §6.4 coi nomi veri, la richiesta del §8 completata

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
| C-2 | A | **La regola non è monotòna.** Una fattura inviata e poi **scartata** dallo SDI smette di essere «inviata»: sparisce dall'elenco, col suo residuo, e torna dopo la correzione, anche con importi diversi ([fatturazione](../../guide/fatturazione.md), «I tentativi di invio»). Il cliente può averne già scaricato il PDF | D-F15, e un caso nel §7 |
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
  - [ ] Le quattro guide non lette, con l'esito in testata (C-10)
  - [ ] Il censimento dei lettori lato DB della garanzia che si stringe, e quello applicativo in lettura (§6.2)
  - [ ] La bozza della mail: da `config.fn_email_bozza_da_documento` o no (C-8); il lavoro vicino (C-11)
  - [ ] **Il contratto del §6.4 scritto per intero prima del codice**: nomi delle funzioni, ogni campo di totali,
        elenco e dettaglio confrontato con gli schermi approvati, i codici dei filtri, i codici d'errore, le chiavi
        dei motivi, la forma del terzo lavoro. Tid lo guarda: è l'unico punto di controllo prima di scrivere
- **Passo 2 — Giro DB, un solo apply**
  - [ ] La regola di visibilità della fattura in una sede, e «il conto della fattura se il cliente la vede» (C-4)
  - [ ] Le quattordici policy delle fatture e `shop.fn_fattura_pdf`; le sei degli ordini e `shop.fn_ordini_del_cliente`
  - [ ] Le tre letture. Elenco e dettaglio rendono un oggetto composto, come `shop.fn_ordine_componi`: un campo
        in più domani non cambia la firma
  - [ ] La tabella delle richieste, il verbo del cliente, il terzo lavoro in `shop.fn_invio_lavoro` e nei quattro
        verbi, il contatto estratto
  - [ ] Codici e messaggi, postura, registri, i pgTAP del §7 più i casi di §10.1 (scartata, movimenti, valuta vuota)
  - [ ] La prova sullo scratch; le pagine `manual/` e le guide del DB
  - [ ] `vendite.fatture.valuta_id` obbligatoria (D-F16)
  - [ ] Il verbo «dichiara inviata» (D-F17, §10.4)
  - [ ] Tid: `/verifica-db`, apply, pgTAP come applicazione, doc rigenerata, commit
- **Passo 3 — Giro BE/FE, uno solo** (§8)
  - [ ] Rotte, terzo lavoro del processo, pagine, cache, «zero righe, non 403», doc del backend, guida d'uso
  - [ ] Lato operatore: il pulsante «Dichiara inviata» su fattura e lotto (§10.4)
  - [ ] Se manca qualcosa al DB, le richieste tornano **tutte insieme** all'arrivo del giro, non una alla volta
- **Passo 4 — Collaudo e chiusura** (§9)

Perché non due giri DB (prima il perimetro, poi le letture): le letture e la policy chiedono la stessa funzione, e
il BE non ha niente da fare sul solo perimetro oltre al censimento, che il passo 1 ha già fatto.

### 10.4 Il verbo «dichiara inviata» (D-F17)

Deciso da Tid il 2026-12-31. È il primo pezzo del residuo «Persistenza esito SDI» del
[registro](registro-residui-aperti.md): oggi `vendite.fn_prepare_sdi_payload` apre il tentativo «da inviare», e
nessuno ne scrive l'esito.

- **Che cosa fa:** porta a «inviata» l'ultimo tentativo della fattura, o ne apre uno già inviato se non c'è. Scrive
  chi l'ha dichiarato e quando, e che è una dichiarazione a mano e non una risposta dello SDI.
- **Perché sui tentativi e non su una colonna nuova:** «partita» e «inviata» si leggono già da lì. Il numero che non
  si libera più, il PDF che esce, la mail, la correzione fermata e ora l'area clienti valgono senza toccare una
  regola. Per un'azienda non italiana il tentativo è «la fattura è uscita», per un'altra strada.
- **Che cosa rifiuta:** la fattura senza numero (lo tiene già il guard dei tentativi), quella con una correzione
  aperta, quella già inviata o consegnata, quella in invio.
- **Che cosa non fa:** non registra scarti né consegne, e non dichiara risolta una scartata. Restano nel residuo.
- **Guida indietro:** [fatturazione](../../guide/fatturazione.md), «I tentativi di invio» e l'avvertenza «nessuna
  funzione registra ancora gli esiti».
- **Test:** dichiarata, la fattura non si recupera, il PDF esce, il cliente la legge; una seconda dichiarazione è
  rifiutata; senza permesso è rifiutata.

---
{% include-markdown "signature-core.md" %}
