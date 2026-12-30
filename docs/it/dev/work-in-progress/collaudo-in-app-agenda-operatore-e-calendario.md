# Collaudo in-app · L'agenda dell'operatore, il calendario e gli avvisi al login

> **Ultimo aggiornamento**: 29 dicembre 2026 (§10-bis, gli eventi)

> **Cos'è.** Il copione della validazione a video dell'agenda: si tiene aperto accanto all'applicazione e si spunta,
> dall'alto in basso. Il *perché* sta in
> [brief-db-agenda-operatore-e-avvisi.md](brief-db-agenda-operatore-e-avvisi.md) (decisioni Q-AG-1 … Q-AG-9; giro BE/FE §8,
> agenda laterale e calendario §9) e nella guida [gestione-pratiche](../../guide/gestione-pratiche.md), «L'agenda dell'operatore».
>
> Qui c'è solo **cosa fare, cosa deve succedere, e cosa fare se non succede**.
>
> **Come si segna.** Nella colonna **✓** si scrive `x` fra le parentesi: `[ ]` diventa `[x]`. Se il passo non va, si scrive `[!]`
> e si aggiunge una riga in «Difetti trovati» (§11). Finita una sezione, si segna nel riepilogo qui sotto.
>
> **Stato**: ✏️ scritto il 2026-12-28 rileggendo il codice; **da eseguire**. **Ambiente**: sviluppo (`dbdev`).
> **Dove**: il pannello a destra in ogni pagina; il calendario, da «Apri il calendario»; *Home Pratiche* e *Gestione Pratiche*.

## Riepilogo

| ✓   | Sezione                                   | Utente               | Data | Note |
| --- | ----------------------------------------- | -------------------- | ---- | ---- |
| [ ] | 0. Preparazione                           | SUPER_ADMIN, poi A   |      |      |
| [ ] | 1. Il pannello in home: i numeri          | A                    |      |      |
| [ ] | 2. La settimana e i filtri                | A                    |      |      |
| [ ] | 3. Dalla voce alla pratica                | A                    |      |      |
| [ ] | 4. Il calendario                          | A                    |      |      |
| [ ] | 5. Il reparto                             | A                    |      |      |
| [ ] | 6. L'agenda si aggiorna                   | A                    |      |      |
| [ ] | 7. Area pratiche bloccata, e le richieste | C, SUPER_ADMIN       |      |      |
| [ ] | 8. Il SUPER_ADMIN                         | SUPER_ADMIN          |      |      |
| [ ] | 9. Spazio, telefono, tema                 | A                    |      |      |
| [ ] | 10. La lettura che fallisce               | A                    |      |      |
| [ ] | 10-bis. Gli eventi                        | A, B, C, SUPER_ADMIN |      |      |

---

## ⛔ 0. Prima di cominciare

⚠️ **L'ordine conta**: i numeri attesi valgono se le sezioni 1 … 5 si fanno prima della 6, che cambia i dati. Le date sono contate
da **oggi**, il giorno in cui si prepara: se il collaudo continua il giorno dopo, i numeri si spostano di una fascia.

### 0.1 Reparti e utenti

Quattro reparti: **R**, il suo sotto-reparto **RS**, il reparto **accanto** (stesso padre di R, non sotto R) e il loro padre.
Meglio reparti nuovi: altro lavoro già presente cambierebbe i numeri.

|                 | Reparto       | Area Pratiche   | Azioni di processo                                      | Serve a                        |
| --------------- | ------------- | --------------- | ------------------------------------------------------- | ------------------------------ |
| **A**           | R             | scrittura piena | `assegna_pratica`; **non** ancora `vedi_agenda_reparto` | quasi tutto                    |
| **B**           | RS            | scrittura piena | —                                                       | avere lavoro nel sotto-reparto |
| **C**           | uno qualunque | **bloccata**    | — ; area Anagrafiche in scrittura                       | le richieste (§7)              |
| **SUPER_ADMIN** | —             | —               | —                                                       | §7 e §8                        |

A, B e C sono della **stessa azienda X**. A, B e C **non** sono super admin: vedrebbero altro. Serve anche una seconda azienda **Y**.

| ✓   |           | Cosa fare                                                                                                                   | Cosa deve succedere                                                    |
| --- | --------- | --------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| [ ] | **0.1.1** | Crea i reparti e gli operatori (Amm. Software → *Accessi*, scheda degli operatori; reparto nel campo «Unità organizzativa») | A, B e C entrano                                                       |
| [ ] | **0.1.2** | Entra come A **prima** di creare le pratiche                                                                                | Pannello aperto in home, *«Non hai niente in agenda.»* e nessun numero |

### 0.2 Le pratiche

Come A: *Gestione Pratiche* → «Nuova Pratica», tipo **Pratica preventivi**, senza soggetto, con la descrizione della tabella. Per lo
step: seleziona la pratica; nella scheda «Lavoro» premi «Inizia il passo», poi «Assegna» sul passo.
Lo step non ha una data sua: prende quella della pratica.

| ✓   | Descrizione | Scadenza  | Step assegnato a                 | Poi                         | Fascia attesa                |
| --- | ----------- | --------- | -------------------------------- | --------------------------- | ---------------------------- |
| [X] | **P1**      | oggi − 2  | R, operatore A                   |                             | Scadute                      |
| [X] | **P2**      | oggi      | R, operatore A                   |                             | Oggi                         |
| [X] | **P3**      | oggi + 3  | R, operatore A                   |                             | Entro 5 giorni               |
| [X] | **P4**      | oggi + 8  | R, operatore A                   |                             | Entro 10 giorni              |
| [X] | **P5**      | oggi + 20 | R, operatore A                   |                             | Più avanti                   |
| [X] | **P6**      | nessuna   | R, operatore A                   |                             | Senza data                   |
| [X] | **P7**      | oggi      | R, operatore A                   | scheda pratica → «Sospendi» | Sospese                      |
| [X] | **P8**      | oggi + 1  | **nessuno step**                 | «Cambia responsabile», ad A | Entro 5 giorni               |
| [ ] | **P9**      | oggi + 2  | R, **senza** operatore           |                             | solo «da prendere»           |
| [ ] | **P10**     | oggi + 4  | RS, operatore B                  |                             | niente per A; nel reparto sì |
| [ ] | **P11**     | oggi + 4  | reparto accanto, senza operatore |                             | mai, per A                   |

**P8 si assegna dalla scheda della pratica**, senza creare lo step: seleziona la pratica → «Cambia responsabile» → reparto R, operatore A (dal 2026-12-29; prima
serviva SQL). Se si salta P8, «Entro 5 giorni» vale **uno in meno** in tutto il copione.

---

## 1. Il pannello in home: i numeri

Come **A**, uscendo e rientrando col login.

| ✓   |         | Cosa fare                          | Cosa deve succedere                                                                                                             | Se non succede                                                                                                                      |
| --- | ------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| [X] | **1.1** | Entra e guarda la home             | A destra «La tua agenda», già **aperta**                                                                                        | Assente = l'utente non è un operatore interno, o la finestra è sotto i 1280 px (§9)                                                 |
| [ ] | **1.2** | Leggi i numeri in testa            | Scadute **1** · Oggi **1** · Entro 5 giorni **2** · Entro 10 giorni **1** · Più avanti **1** · Senza data **1** · Sospese **1** | Entro 5 a 1 = manca P8. Oggi a 2 = P7, sospesa, è contata fra le scadenze. Soglie diverse da 5 e 10 = l'azienda ha i suoi parametri |
| [ ] | **1.3** | Guarda accanto ai numeri           | «1 attività da prendere» (P9)                                                                                                   | 0 = lo step di P9 non ha il reparto R, oppure quel passo ha operatori con una competenza configurata                                |
| [ ] | **1.4** | Guarda l'elenco sotto la settimana | Prima «Scadute» con P1 e *«2 giorni di ritardo»*, poi il giorno di oggi con **P2 soltanto**                                     | P7 nel giorno di oggi = una sospesa è mostrata come lavoro                                                                          |
| [ ] | **1.5** | Guarda i colori                    | Scadute in rosso, Oggi in giallo; le fasce lontane neutre                                                                       | —                                                                                                                                   |

---

## 2. La settimana e i filtri

| ✓   |         | Cosa fare                                                                         | Cosa deve succedere                                                                                                    | Se non succede |
| --- | ------- | --------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- | -------------- |
| [ ] | **2.1** | Guarda i sette giorni                                                             | Oggi è evidenziato; sotto ogni giorno il numero di scadenze. Dove cade P1, se è in questa settimana, il numero è rosso | —              |
| [ ] | **2.2** | Clicca il giorno di P8, poi quello di P3 (frecce, se cadono nella settimana dopo) | L'elenco mostra la voce di quel giorno. P1 resta in testa fra le scadute                                               | —              |
| [ ] | **2.3** | Clicca un giorno senza scadenze                                                   | *«Niente in scadenza in questo giorno.»*                                                                               | —              |
| [ ] | **2.4** | Freccia «Settimana precedente», poi un giorno passato                             | Si vede quel giorno; P1 compare anche alla sua data                                                                    | —              |
| [ ] | **2.5** | «Oggi» fra le due frecce                                                          | Si torna a questa settimana, sul giorno di oggi                                                                        | —              |
| [ ] | **2.6** | Clicca il numero «Senza data»                                                     | Solo P6, e il numero resta contornato                                                                                  | —              |
| [ ] | **2.7** | Clicca di nuovo «Senza data»                                                      | Si torna al giorno                                                                                                     | —              |
| [ ] | **2.8** | Clicca «Sospese», poi «Più avanti»                                                | P7, poi P5                                                                                                             | —              |
| [ ] | **2.9** | Con una fascia scelta, clicca un giorno                                           | La fascia si toglie e si vede il giorno                                                                                | —              |

---

## 3. Dalla voce alla pratica

| ✓   |         | Cosa fare                                                      | Cosa deve succedere                                                                                | Se non succede                                         |
| --- | ------- | -------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- | ------------------------------------------------------ |
| [ ] | **3.1** | Freccia sulla voce P1 (tipo «Attività»)                        | *Gestione Pratiche* con P1 selezionata e il **passo evidenziato** nel percorso                     | Pratica giusta senza passo = il `flusso_id` non arriva |
| [ ] | **3.2** | Guarda il pannello, ora fuori dalla home                       | È **chiuso**: una striscia col pulsante, **1** rosso (scadute) e **1** giallo (oggi)               | —                                                      |
| [ ] | **3.3** | Aprilo qui, poi vai in un'altra pagina (per esempio *Clienti*) | Resta aperto                                                                                       | —                                                      |
| [ ] | **3.4** | Chiudilo, torna in home, ricarica con F5                       | In home è aperto: i due ricordi sono distinti e reggono la ricarica                                | —                                                      |
| [ ] | **3.5** | In home, giorno di P8, freccia sulla voce (tipo «Pratica»)     | Si apre la pratica, **senza** un passo evidenziato e senza errore                                  | —                                                      |
| [ ] | **3.6** | Clicca «1 attività da prendere»                                | *Home Pratiche*: in «Continua» c'è P9 con «Prendi in carico». ⛔ **Non prenderla ora**: serve al §5 | —                                                      |

---

## 4. Il calendario

| ✓   |         | Cosa fare                                                   | Cosa deve succedere                                                                               | Se non succede                                        |
| --- | ------- | ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| [ ] | **4.1** | Nel pannello scegli il giorno di P3 → «Apri il calendario»  | Pagina *Agenda*, modo **Settimana**, sulla settimana di P3. Il pannello accanto nasce chiuso      | —                                                     |
| [ ] | **4.2** | Passa a **Mese**                                            | Settimane intere dal lunedì, i giorni degli altri mesi sbiaditi. Le voci stanno alla loro data    | —                                                     |
| [ ] | **4.3** | Cerca P6 e P7                                               | **Non ci sono.** Sotto: *«Una voce senza data non è nel calendario: è nel pannello dell'agenda.»* | P7 presente = le sospese non sono escluse             |
| [ ] | **4.4** | Frecce avanti e indietro, in tutti e tre i modi, poi «Oggi» | Il titolo e il periodo cambiano insieme; «Oggi» riporta a oggi                                    | —                                                     |
| [ ] | **4.5** | In Mese, clicca il **numero** di un giorno                  | Si passa a **Giorno** su quella data                                                              | —                                                     |
| [ ] | **4.6** | In Mese, passa il mouse su P3 e poi cliccala                | Il tooltip dice titolo e codice; il clic apre la pratica sul passo                                | —                                                     |
| [ ] | **4.7** | Torna indietro col browser                                  | Il calendario è ancora in Mese, sullo stesso periodo                                              | Torna a Settimana su oggi = la scelta non è ricordata |
| [ ] | **4.8** | Prova a trascinare una voce                                 | Non si sposta: è voluto, la data si cambia nella pratica                                          | —                                                     |

---

## 5. Il reparto

| ✓   |         | Cosa fare                                                                     | Cosa deve succedere                                                                                                             | Se non succede                                           |
| --- | ------- | ----------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| [ ] | **5.1** | Come A, prima di avere l'azione                                               | Nel pannello **non** c'è la scelta «Personale / Tutto il reparto»                                                               | —                                                        |
| [ ] | **5.2** | Dal `SUPER_ADMIN` dai ad A l'azione `vedi_agenda_reparto`, poi rientra come A | La scelta compare, e si parte da **Personale**                                                                                  | Assente = A non ha il reparto, o l'azione non è arrivata |
| [ ] | **5.3** | «Tutto il reparto»                                                            | Titolo «L'agenda del reparto». Entro 5 giorni diventa **4** (P3, P8, P9, P10), gli altri numeri restano. Sparisce «da prendere» | —                                                        |
| [ ] | **5.4** | Clicca «Entro 5 giorni»                                                       | P9 dice **«Non assegnata»** e il reparto R; P10 dice B e **RS**; P3 e P8 dicono A                                               | P10 assente = non scende nei sotto-reparti               |
| [ ] | **5.5** | Cerca P11                                                                     | **Non c'è**: è del reparto accanto                                                                                              | Se c'è, fermati e segnala                                |
| [ ] | **5.6** | Vai in un'altra pagina e torna in home                                        | La vista resta «Tutto il reparto»                                                                                               | —                                                        |
| [ ] | **5.7** | Ricarica con F5                                                               | Si riparte da **Personale**                                                                                                     | —                                                        |
| [ ] | **5.8** | Calendario → «Tutto il reparto»                                               | Compaiono P9 e P10; il tooltip dice di chi sono o «Non assegnata»                                                               | —                                                        |

---

## 6. L'agenda si aggiorna

Da qui i dati cambiano. Vista **Personale**, pannello aperto accanto a *Gestione Pratiche*. **Senza F5**.

| ✓   |         | Cosa fare                                                                                                                           | Cosa deve succedere                                                                                             | Se non succede                                                      |
| --- | ------- | ----------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- |
| [ ] | **6.1** | Apri il passo di P2 → «Avvia e registra esito», con un esito                                                                        | «Oggi: 1» e la voce spariscono **subito** dal pannello                                                          | Restano fino a 5 minuti = il gesto non annuncia la pratica cambiata |
| [ ] | **6.2** | Scheda di P1 → sposta la scadenza a oggi e salva                                                                                    | Da Scadute passa a Oggi                                                                                         | —                                                                   |
| [ ] | **6.3** | Scheda di P7 → «Riattiva»                                                                                                           | Sparisce da Sospese ed entra in Oggi, che ora vale **2**                                                        | —                                                                   |
| [ ] | **6.4** | *Home Pratiche* → «Prendi in carico» su P9                                                                                          | Entro 5 giorni sale a **3**, e «da prendere» sparisce                                                           | —                                                                   |
| [ ] | **6.5** | Da un altro browser, come `SUPER_ADMIN` nell'azienda X, sposta la scadenza di P3 di un giorno. Nel primo browser non toccare niente | Entro **5 minuti** il pannello mostra la data nuova, da solo. La scheda del browser deve restare in primo piano | —                                                                   |
| [ ] | **6.6** | Porta P4, P5 e P6 alla stessa data di P3, poi calendario → Mese                                                                     | Quel giorno mostra **tre** voci e una riga per le altre; il clic apre il giorno con tutte                       | —                                                                   |

---

## 7. Area pratiche bloccata, e le richieste

La richiesta nasce da un rifiuto vero: come **C**, cambia la natura di un soggetto che è cliente anche dell'azienda **Y**, con un
documento o un titolo IVA di Y che ferma il cambio. Il messaggio è generico e porta il pulsante «Chiedi all'amministratore».
Il collaudo della richiesta in sé appartiene al
[suo brief](brief-db-richiesta-all-amministratore.md) (§7.7): qui si guarda come sta in agenda.

| ✓   |          | Cosa fare                                                                                          | Cosa deve succedere                                                                                                                      | Se non succede                                                 |
| --- | -------- | -------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------- |
| [ ] | **7.1**  | Come A assegna a C lo step di una pratica nuova. Poi entra come C e guarda la home                 | Il pannello c'è. **Nessuna** attività e nessun «da prendere»                                                                             | Un'attività visibile = porterebbe a un accesso negato (Q-AG-5) |
| [ ] | **7.2**  | Provoca il rifiuto → «Chiedi all'amministratore» → una nota, **senza data** → «Invia la richiesta» | Toast *«Richiesta inviata all'amministratore.»*. In testa: «In attesa di risposta: **1**»                                                | Pulsante assente = il rifiuto non porta l'oggetto              |
| [ ] | **7.3**  | Guarda Oggi e Scadute di C                                                                         | **Zero**: la richiesta tocca all'amministratore (Q-AG-8)                                                                                 | —                                                              |
| [ ] | **7.4**  | Clicca «In attesa di risposta»                                                                     | La voce «Richiesta inviata», tag «In attesa», la nota; nel kebab «Ritira la richiesta»                                                   | —                                                              |
| [ ] | **7.5**  | Come `SUPER_ADMIN`, con l'azienda **Y** scelta, apri la home                                       | La richiesta è in **Oggi** (senza data scade il giorno stesso), con chi l'ha mandata e per quale azienda. Nel kebab **solo** «Passa a X» | Assente = non arrivano le richieste delle altre aziende        |
| [ ] | **7.6**  | «Passa a X» → conferma                                                                             | L'applicazione riparte dalla home, dentro X. Il kebab ora ha «Prendi in carico» e «Rispondi»                                             | —                                                              |
| [ ] | **7.7**  | «Prendi in carico»                                                                                 | Tag «In carico». La voce resta **una**: non compare anche come attività                                                                  | Due voci = conteggio doppio, segnala                           |
| [ ] | **7.8**  | «Rispondi» → esito «Sbloccata» e una frase                                                         | Sparisce dall'agenda dell'amministratore, senza F5                                                                                       | —                                                              |
| [ ] | **7.9**  | Torna come C                                                                                       | «Risposte da leggere: **1**» in testa, con esito «Sbloccata» e la frase                                                                  | —                                                              |
| [ ] | **7.10** | Kebab → «Segna come letta»                                                                         | Sparisce                                                                                                                                 | —                                                              |
| [ ] | **7.11** | Calendario aperto sul giorno, pannello aperto accanto: lavora una seconda richiesta dal pannello   | Cambia **anche** nel calendario, subito                                                                                                  | —                                                              |

---

## 8. Il SUPER_ADMIN

Serve uno step di una pratica di X assegnato alla sua persona, se ha una risorsa umana con un reparto. Altrimenti si saltano 8.1 e 8.2.

| ✓   |         | Cosa fare                                                                 | Cosa deve succedere                                                                      | Se non succede                                                                  |
| --- | ------- | ------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| [ ] | **8.1** | Barra in alto → «Tutti gli emittenti»                                     | Ogni **attività** dice anche la sua azienda                                              | —                                                                               |
| [ ] | **8.2** | Scegli l'azienda X                                                        | L'azienda non è più ripetuta sulle attività                                              | —                                                                               |
| [ ] | **8.3** | Su «Tutti gli emittenti», guarda «da prendere» (se c'è) e *Home Pratiche* | Il numero è solo testo, non un pulsante. La colonna «Continua» non c'è                   | —                                                                               |
| [ ] | **8.4** | Dentro X                                                                  | «da prendere» è un pulsante e porta a *Home Pratiche*, che ha «Continua» con la sua coda | «Continua» assente = lo store legge ancora la sola azienda di permesso (Q-AG-9) |
| [ ] | **8.5** | Dentro X, «Tutte le pratiche» e «Nuova Pratica»                           | Vede la lista di X; la pratica nuova nasce in X                                          | —                                                                               |

---

## 9. Spazio, telefono, tema

| ✓   |         | Cosa fare                                                                        | Cosa deve succedere                                                                    | Se non succede |
| --- | ------- | -------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- | -------------- |
| [ ] | **9.1** | Finestra a **1280 px** e poi larga, una lista con molte colonne, pannello aperto | La lista si stringe e resta usabile; nessun pezzo sotto il pannello                    | —              |
| [ ] | **9.2** | Stringi **sotto** i 1280 px                                                      | Il pannello sparisce da destra. Nella barra in alto compare il pulsante coi due numeri | —              |
| [ ] | **9.3** | Clicca il pulsante, poi apri una voce                                            | L'agenda si apre in un drawer; aperta la voce, il drawer si chiude                     | —              |
| [ ] | **9.4** | Finestra larga, due schede **affiancate** («Affianca»)                           | Stesso comportamento: pulsante in alto e drawer. Chiusa l'affiancata, torna a destra   | —              |
| [ ] | **9.5** | Tablet e telefono: pannello                                                      | Il pulsante è visibile anche sul telefono; i sette giorni si leggono e si toccano      | —              |
| [ ] | **9.6** | Telefono: calendario nei tre modi                                                | Settimana diventa un elenco di giorni; Mese resta una griglia leggibile                | —              |
| [ ] | **9.7** | Tema **scuro**: pannello, striscia, calendario                                   | Numeri, giorno scelto, giorno di oggi e colori delle voci si distinguono               | —              |
| [ ] | **9.8** | Lingua inglese                                                                   | Fasce, giorni e mesi in inglese, nessuna chiave tecnica a video                        | —              |

---

## 10. La lettura che fallisce

Strumenti del browser (F12) → *Rete* → **Offline**.

| ✓   |          | Cosa fare                                     | Cosa deve succedere                                                                                 | Se non succede                                                   |
| --- | -------- | --------------------------------------------- | --------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| [ ] | **10.1** | Pannello aperto, Offline, clicca un numero    | *«Non è stato possibile leggere l'agenda…»*. Le voci di prima **restano** e il filtro torna com'era | «Non hai niente in agenda» = un errore letto come vuoto, segnala |
| [ ] | **10.2** | Calendario, Offline, vai a un mese mai aperto | L'avviso con «Riprova», e **nessuna** griglia vuota                                                 | —                                                                |
| [ ] | **10.3** | Torna online → «Riprova»                      | Il mese si legge e l'avviso sparisce                                                                | —                                                                |

---

## 10-bis. Gli eventi

Dopo le altre sezioni. Come **A**, salvo dove detto. ⚠️ I numeri in testa **non devono cambiare mai** per un evento.

| ✓   |            | Cosa fare                                                                                    | Cosa deve succedere                                                                                                                         | Se non succede                                                                               |
| --- | ---------- | -------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| [ ] | **10b.1**  | Pannello, scegli domani → «Nuovo evento» → un titolo → Salva                                 | Il form parte da domani, 09:00 – 10:00. Toast *«Evento creato.»*; compare subito nel giorno, col suo colore, e nella settimana c'è un punto | Compare solo dopo minuti = il salvataggio non annuncia l'evento                              |
| [ ] | **10b.2**  | Calendario aperto, crea un evento **dal calendario** a giornata intera, da oggi a dopodomani | Sta in **tutti e tre** i giorni, nel calendario e nel pannello accanto                                                                      | —                                                                                            |
| [ ] | **10b.3**  | Crea un evento **ieri**                                                                      | Si vede ieri, e **non** è fra le scadute                                                                                                    | —                                                                                            |
| [ ] | **10b.4**  | Crea una riunione ogni settimana, il giorno di oggi e un altro, senza fine                   | C'è in tutte le settimane, in quei due giorni, sempre alla stessa ora                                                                       | —                                                                                            |
| [ ] | **10b.5**  | Apri un'occorrenza **fra due settimane** → «Modifica» → cambia solo il titolo → Salva        | Il form avvisa che vale per tutta la serie, e mostra la data della **prima** volta. Dopo, la serie comincia ancora da lì                    | La serie comincia dall'occorrenza aperta = il form non parte da `serie_*`: fermati e segnala |
| [ ] | **10b.6**  | Kebab di un'occorrenza → «Salta questa data»                                                 | Sparisce solo quella                                                                                                                        | —                                                                                            |
| [ ] | **10b.7**  | Crea una serie di due date sole e saltale tutte e due                                        | Alla seconda: *«Era l'ultima data: l'evento è stato eliminato.»*                                                                            | —                                                                                            |
| [ ] | **10b.8**  | Un evento ogni giorno che dura due giorni                                                    | Rifiutato, e si accende **Fine**                                                                                                            | —                                                                                            |
| [ ] | **10b.9**  | Un evento «Il mio reparto». Poi entra come **B** (sotto-reparto)                             | B lo legge, con chi l'ha creato e il reparto. Nel kebab **non** ha Modifica né Elimina                                                      | —                                                                                            |
| [ ] | **10b.10** | Un evento «Solo io» di A. Poi entra come `SUPER_ADMIN` nell'azienda X                        | **Non c'è**                                                                                                                                 | Se c'è, fermati e segnala: è una riservatezza rotta                                          |
| [ ] | **10b.11** | Come A, «Tutto il reparto»                                                                   | Restano i soli eventi condivisi                                                                                                             | —                                                                                            |
| [ ] | **10b.12** | Un evento «Il mio reparto» collegato a una **pratica** (cerca con almeno tre caratteri)      | La voce dice codice e descrizione; «Apri la pratica» la apre                                                                                | —                                                                                            |
| [ ] | **10b.13** | Metti **C** in un sotto-reparto di R e guarda quell'evento                                   | Legge l'evento e *«Collegato a una pratica che non puoi vedere.»*, senza codice                                                             | Il codice visibile = il collegamento dà un diritto: segnala                                  |
| [ ] | **10b.14** | Un evento collegato a un **cliente**                                                         | Dal kebab si apre la scheda del soggetto                                                                                                    | —                                                                                            |
| [ ] | **10b.15** | `SUPER_ADMIN` su «Tutti gli emittenti» → «Nuovo evento»                                      | «Il mio reparto» e i collegamenti sono spenti, con la frase che dice di scegliere un'azienda. «Solo io» si salva                            | —                                                                                            |
| [ ] | **10b.16** | Cambia un campo del form, poi Esc                                                            | Chiede prima di uscire                                                                                                                      | —                                                                                            |
| [ ] | **10b.17** | «Elimina tutta la serie»                                                                     | Chiede conferma nominando l'evento, poi spariscono tutte le date                                                                            | —                                                                                            |
| [ ] | **10b.18** | Form, voce e calendario sul telefono e col tema scuro                                        | Si leggono e si usano                                                                                                                       | —                                                                                            |

---

## 🔴 I punti già noti, da non scambiare per difetti

|                                           | Cosa                                                                                                                | Dove sta scritto     |
| ----------------------------------------- | ------------------------------------------------------------------------------------------------------------------- | -------------------- |
| **Le ore nel calendario**                 | Non c'è una griglia oraria: l'orario è scritto sull'evento, e il lavoro ha solo un giorno                           | brief §10.7          |
| **Documento salvato fuori dalla pratica** | Un preventivo accettato dalle vendite fa avanzare la pratica, ma l'agenda lo mostra al giro dei 5 minuti            | brief §9.5           |
| **Reparto e riservatezza**                | «Tutto il reparto» è uno strumento di controllo: chi legge le pratiche dell'azienda legge già gli step dei colleghi | brief §7.2, riga 9   |
| **Richieste nel reparto**                 | Non ci sono, e nemmeno il loro numero                                                                               | brief §4.1           |
| **Richiesta inviata oltre la data**       | Per chi ha chiesto non è «Scaduta»: resta «Entro il …»                                                              | brief §8.2           |
| **Tetti di lettura**                      | Pannello fino a 200 voci, calendario fino a 1.000 per periodo: oltre, dice quante ne mancano. A mano non si prova   | brief §8.2, §9.2-bis |

---

## 11. Difetti trovati

| Passo | Che cosa succede | Gravità (A–D) | Esito |
| ----- | ---------------- | ------------- | ----- |
|       |                  |               |       |

---

## 12. Registro

| Data           | Cosa                                                                                                                                                     |
| -------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **2026-12-28** | ✏️ Stesura, dai punti §8.3, §9.3 e §9.6 del brief, estesa ai difetti corretti in §8.4 e §9.5. Numeri attesi ricavati dal codice, **niente visto a video** |
| **2026-12-29** | ➕ §10-bis, gli eventi, dal §10.7 del brief. **Niente visto a video**                                                                                     |
