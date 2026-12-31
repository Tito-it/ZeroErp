# Brief FE — Revisione della visualizzazione della pratica

## ⏭️ Chi riparte — aggiornato al 2026-12-30

**Riparte: la sessione BE/FE**, con l'archiviazione. Costruzione e collaudo sono fatti (2026-12-30).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Se si ripresenta sulla pagina nuova: come si arriva al blocco della modalità tecnica: pratica, gesti fatti prima, che cosa resta a video | §3.3 | — |
| 2 | ✅ | L'interruttore rifatto, la sua etichetta dice lo stato (2026-12-30). La causa del blocco non è mai stata trovata | §3 | — |
| 3 | ✅ | La bozza a video, con due proposte (2026-12-30) | §2.4 | — |
| 4 | ✅ | Scelta la proposta B, la pratica in un posto solo (Tid, 2026-12-30) | §2.4 | — |
| 4-bis | ✅ | L'ok all'estrazione di `PraticaScheda` e `FlussoEsecuzione` (Tid, 2026-12-30), e l'estrazione | §2.5 | — |
| 5 | ✅ | Giri 1 … 4 (2026-12-30) | §2.5 | — |
| 6 | ✅ | Collaudo a video (Tid, 2026-12-30) | §2.6 | — |
| 7 | sessione BE/FE | Archiviazione | — | — |

**Decisioni aperte di Tid:** nessuna. D-RP-1 … D-RP-3 sono prese (2026-12-30).

> **Origine:** note di Tid del 2026-12-30, durante il
> [collaudo dell'agenda](collaudo-in-app-agenda-operatore-e-calendario.md).
> **Che cos'è:** le note, che cosa fa oggi il codice, le domande dello studio, le due proposte.
>
> **Brief vicini verificati (2026-12-30):**
>
> - [brief-fe-percorso-narrativo-operatore](../work-done/2026/brief-fe-percorso-narrativo-operatore.md), chiuso il
>   2026-07-02: ha costruito la vista e la modalità tecnica di oggi. Questo brief ne rivede l'esito;
> - [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md): lo stato del dominio. Rimanda qui.
>
> **Guide verificate (2026-12-30):** `gestione-pratiche` **guida indietro** (chiamava «Assegna» il gesto che ora è «Cambia
> responsabile»), aggiornata; `gestione-pratiche-configurazione` coerente: non descrive la pagina né i rami del percorso.

---

## 1. Le note di Tid

1. «Apri scheda pratica» e tutta l'area sotto, con scritto «Apri», non fanno capire il loro senso.
2. La modalità tecnica a un certo punto resta bloccata e non si chiude più.
3. Bisogna studiare meglio come mostrare la pratica.
4. La modalità tecnica può essere utile anche a un operatore.

## 2. La vista della pratica

### 2.1 Com'è oggi

Scelta una riga, sotto la lista compare un riquadro (`PraticheDashboard.vue`, `PraticaPercorso.vue`):

- **la barra**: «Visualizzazione pratica codice: …», «Apri scheda pratica», «Modalità tecnica» (solo super admin) e
  la freccia che comprime;
- **il percorso**: i passi fatti, i passi di «Adesso» con i loro pulsanti, i prossimi passi come testo.

| Pulsante | Che cosa apre | Che cosa ci si fa |
| --- | --- | --- |
| «Apri scheda pratica» | `PraticaDrawer`, la pratica intera | stato della pratica, responsabile, scadenza, sospensioni, dati |
| «Apri» sul passo | `FlussoDrawer`, il singolo passo | avvio, esito, sospensione, operatore del passo |
| «Crea ed esegui» sul passo | crea il passo e apre `FlussoDrawer` | come sopra |
| pulsante del documento, se il passo ne ha uno | il documento, per esempio il preventivo | il lavoro sul documento |

### 2.2 Che cosa non funziona

- Due pulsanti dicono «apri», a poca distanza, e aprono due cose diverse: la pratica e il passo. Nessuno dei due
  dice che cosa ci si va a fare.
- «Visualizzazione pratica codice: …» porta il solo codice. Nel riquadro mancano cliente, tipo, stato della pratica e
  responsabile: per trovarli si torna alla riga o si apre la scheda.
- Il riquadro si comprime ma non si chiude: nella vista non c'è un comando per togliere la selezione.
- Le azioni sulla pratica (sospendi, annulla, assegna) stanno solo nella scheda, e dal riquadro non si intuisce.
  «Chiudi» non esiste come azione: la pratica si chiude da sola alla fine del percorso.

### 2.3 Le domande dello studio

1. Quali domande deve soddisfare il riquadro senza aprire altro? Candidate: di chi è, a che punto è, chi la segue,
   che cosa devo fare adesso, entro quando.
2. Il riquadro e la scheda restano due posti, o la pratica ha un posto solo che contiene il percorso?
3. Il passo si lavora nel riquadro (esito, operatore) o continua ad aprirsi in un drawer?
4. Quali parole per i pulsanti: il verbo del gesto («Registra l'esito») al posto di «Apri»?
5. Come si chiude il riquadro, e che cosa si vede quando nessuna pratica è scelta?

**Vincoli che restano:** le regole stanno nel DB e la vista non le duplica; un solo passo può avere più azioni, ma una
sola è la principale; le due assegnazioni restano distinte (responsabile della pratica e operatore del passo).

### 2.4 Le due proposte (2026-12-30)

**A video:** <https://claude.ai/artifact/GjCfrNS921yFBkxtTchHXq> (privata di Tid); la copia nel repo è in
[allegati/pratica-bozza-visualizzazione](allegati/pratica-bozza-visualizzazione/README.md).

| | A: il riquadro sotto la lista | B: la pratica in un posto solo |
| --- | --- | --- |
| Dove sta la pratica | sotto la lista, come oggi | a lato della lista |
| Percorso completo | si apre con un pulsante, al posto del riassunto | sempre visibile |
| Registrare un esito | nel drawer del passo, come oggi | direttamente nel passo |
| Dati, note, allegati, sospensioni, giornale | nella scheda, dal pulsante «Dati della pratica» | nelle schede della pratica stessa |
| Lista | tutta la larghezza | più stretta: meno colonne |
| Lavoro | si rifanno la testata e il percorso | cambia anche la casa di `PraticaDrawer` e di `FlussoDrawer` |

**Uguale nelle due:** in testa cliente, stato, tipo, codice, responsabile, scadenza e descrizione; «Da fare adesso» separato
dal percorso; il pulsante dice il gesto («Registra l'esito», «Apri preventivo»); «Cambia responsabile» distinto da
«Assegna il passo»; una croce che chiude; la vista di una pratica sospesa e di una conclusa.

**Scelta la B (Tid, 2026-12-30).** Toglie la causa della nota 1: non ci sono più due «apri», perché la pratica è una.

**I dati ci sono già:** la lista porta quelli della testata, il percorso quelli dei passi, il registro delle attività il
nome del gesto sui documenti. Frasi su misura per ogni passo («Che cosa ha risposto il cliente?») o il motivo di un ramo
(«Solo se c'è merce») oggi non arrivano al frontend: la bozza non le usa.

**Da verificare prima del codice:**

- ✅ i passi dopo un ramo chiuso (letto nel codice, 2026-12-30): il percorso dà `RAMO_CHIUSO` solo al passo il cui
  prerequisito è già deciso. Il passo dopo resta `FUTURO`: con «Solo servizi», «Invio della commessa» si leggerebbe
  «Più avanti» e non arriverebbe mai. Si corregge nel backend (`get_percorso_pratica`), non nel frontend (§2.5);
- una pratica aperta da un link può non essere nella lista filtrata: la testata deve leggere il dettaglio, non la riga;
- la bozza non mostra: più passi attivi insieme, «Ripeti», un operatore in sola lettura, il tema chiaro.

### 2.5 Il piano di costruzione della B

**L'estrazione (regola del 2, ok Tid, 2026-12-30).** La scheda e il lavoro del passo oggi vivono dentro due drawer. La B li vuole
anche nella pagina, e i drawer restano: `PraticaDrawer` lo aprono `CommessaDrawer`, `LineagePraticaCell` e
`DocumentoCollegamentiBar`.

| | `PraticaScheda.vue` | `FlussoEsecuzione.vue` |
| --- | --- | --- |
| Che cosa contiene | testata, azioni, schede Dati, Note, Allegati, Sospensioni, Giornale, form e salvataggio | avvio, esito e note, completamento di dominio, assegnazione del passo, dialog di completamento |
| Da dove esce | la parte «modifica» di `PraticaDrawer` | il corpo di `FlussoDrawer` |
| Consumatori | `PraticaDrawer` e la pagina Pratiche | `FlussoDrawer`, se resta, e il passo di «Da fare adesso» |
| Differenze fra i due usi | nel drawer il Salva sta nel footer; nella pagina sta in fondo alla scheda Dati | nel drawer c'è il contesto della pratica in testa; nella pagina c'è già |
| Sede | `src/pratiche/components/`: è del dominio, non di `core` | idem |

`PraticaDrawer` tiene la creazione. `FlussoDrawer` perde il suo unico consumatore, la dashboard: si ritira, salvo che serva a
rileggere un passo già fatto.

**I giri:**

1. ✅ le due estrazioni, coi drawer di oggi (2026-12-30). I test (`PraticaDrawer.spec`, `FlussoDrawer.spec`) sono scritti
   prima, sul codice di allora. Il dettaglio della pratica lo legge chi ospita la scheda. Due differenze volute:
   - corretto un difetto: aprendo una pratica e subito un'altra, la prima risposta in ritardo riempiva la scheda della
     seconda, e il Salva l'avrebbe scritta lì;
   - dopo un cambio di stato le modifiche non salvate restano, se la pratica si può ancora modificare: prima sparivano;
2. ✅ la pagina: lista e pratica affiancate, scheda «Lavoro» con «Da fare adesso» e il percorso completo a parole. Il passo
   si lavora sul posto (`PassoAdesso`); `FlussoDrawer` resta per rileggere un passo già fatto («Dettagli»). Con la
   pratica aperta i filtri della lista passano nella resa compatta;
3. ✅ il backend: il ramo chiuso che si propaga ai passi successivi, provato sul DB vero; e la priorità fra i campi aggiornabili;
4. ✅ la modalità tecnica: l'interruttore sta accanto al percorso, l'etichetta dice che cosa fa il clic, i codici stanno dentro
   ogni passo;
5. guida, standard FE, catalogo BB, test: ✅. Collaudo a video: §2.6.

**Diverso dalla bozza:** la scheda «Flussi» resta, perché è l'unica a mostrare le esecuzioni ripetute di uno stesso passo; il form
dell'esito è già aperto, senza un clic in più; la lista è un po' più larga della pratica (55/45), perché col 40/60 di partenza la
pratica era troppo larga (Tid, 2026-12-30).

**Tre regole della pagina nuova:**

- **spazio:** con menu e agenda aperti lista e pratica non stanno affiancate su ogni schermo. Sotto una soglia misurata sul
  riquadro, non sulla finestra, la pratica prende il posto della lista e la croce riporta alla lista;
- **modifiche non salvate:** nella pagina non c'è più il velo del drawer. Cambiare riga, cambiare scheda di lavoro o
  chiudere chiede conferma, con `useDrawerFormPreserve`;
- **la testata legge il dettaglio** della pratica, non la riga della lista.

### 2.6 Il collaudo a video

✅ **Fatto da Tid (2026-12-30).** Una sola correzione chiesta: le larghezze di lista e pratica (§2.5).

Già provato da chi scrive, in Chromium, sulla pagina vera ma con risposte finte del server (2026-12-30): scelta, cambio e chiusura
di una pratica, conferma sulle modifiche, salvataggio dei dati, modalità tecnica accesa e spenta tre volte, pratica
sospesa e conclusa, riquadro stretto, tema chiaro, telefono. **La lista data a Tid per la prova coi dati veri:**

- registrare un esito dal passo: il passo dopo compare da fare
- «Inizia il passo» e un passo col documento (preventivo): al salvataggio il percorso avanza
- approvazione del cliente positiva: il dialog dei dati di fatturazione
- «Sospendi», «Riattiva», «Cambia responsabile», «Annulla»: testata e lista aggiornate
- cambiare la priorità e salvare: resta, e il giornale la racconta
- uno smistamento in soli servizi: conferma ordine e invio commessa «Strada non presa»
- agenda aperta: la pratica prende il posto della lista, la croce riporta indietro
- arrivo dalla coda della home e dall'agenda: il passo evidenziato
- un operatore in sola lettura: vede tutto e non modifica
- la pratica aperta da un preventivo o da una commessa (drawer)

## 3. La modalità tecnica che non si chiude

> ⚠️ Superata dal giro 4 (2026-12-30): l'interruttore descritto qui non c'è più. Resta come storia, se il blocco si
> ripresentasse.

### 3.1 Che cosa si sa (2026-12-30)

**Non riprodotto, causa non trovata.** L'interruttore è un valore acceso/spento in `PraticheDashboard.vue`, letto dal
percorso e dal drawer del passo.

Prova in jsdom con la dashboard e il percorso veri, e lista, drawer, API e pulsanti finti: si spegne al primo clic
dopo l'accensione, dopo un cambio di pratica, dopo l'uscita e il rientro nella scheda, e a riquadro compresso. La prova
non è rimasta nel repo. Non copre il browser vero, i drawer aperti e i passi con un documento.

### 3.2 Difetti visti, che possono sembrare un blocco

- **L'etichetta non cambia**: è «Modalità tecnica» sia da accesa sia da spenta. Cambia solo l'icona, da `pi-code`
  all'occhio barrato. Niente dice che lo stesso pulsante serve a uscire.
- **A riquadro compresso** il clic cambia la modalità ma a video non succede niente.
- **La modalità resta accesa** quando si cambia pratica e quando si rientra nella scheda.

Vanno risolti comunque, ma nessuno è provato come causa della nota.

**Escluso, leggendo il codice:** il cambio di veste. L'applicazione riparte da capo, e la modalità torna spenta.

### 3.3 Che cosa serve da Tid

- Il codice della pratica, e se il passo di «Adesso» ha un documento.
- Che cosa era stato fatto prima: drawer aperto e chiuso, cambio di pratica, cambio di scheda, riquadro compresso.
- Quando è bloccata: l'icona del pulsante cambia al clic? Gli altri pulsanti del riquadro rispondono?
- Se c'è, l'errore rosso nella console del browser (F12).

## 4. La modalità tecnica per l'operatore

Oggi la vede solo il super admin, per la decisione del 2026-07-02
([brief del percorso](../work-done/2026/brief-fe-percorso-narrativo-operatore.md), §9.2). Quella decisione resta: all'operatore arriva una vista diversa.
Lo stesso brief prevedeva di rivalutare un permesso dedicato se fosse servito.

Che cosa mostra in più della vista normale:

| Informazione | Può servire a un operatore? |
| --- | --- |
| tutti i passi in fila, con quelli futuri uno per uno | sì: è la mappa della pratica |
| i rami chiusi, cioè le strade non prese | sì: spiega perché un passo non c'è |
| i passi automatici | sì: dice che non tocca a lui |
| codici del passo e degli stati, numero di sequenza | no: servono a chi configura |
| stato grezzo del documento (`doc: … · …`) | no: la vista normale lo dice a parole |

**Deciso (Tid, 2026-12-30):** si separano le due cose. All'operatore una vista «Percorso completo», con le prime tre righe scritte a
parole; codici e stati grezzi restano nella modalità tecnica del super admin. Così non serve un permesso nuovo né un
lavoro del DB: sono dati che il percorso porta già al frontend.

## 5. Le decisioni di Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| **D-RP-1** | Che cosa vede l'operatore: la modalità tecnica com'è, o un «Percorso completo» senza codici? | ✅ il «Percorso completo» (Tid, 2026-12-30, §4) |
| **D-RP-3** | Nella scheda Dati la priorità si può cambiare, ma il Salva non la manda e l'aggiornamento nel backend non la riceve: dice «salvata» e la perde (letto nel codice, 2026-12-30; c'era già prima). Si salva, o diventa di sola lettura? | ✅ si salva (Tid, 2026-12-30): backend e scheda corretti |
| **D-RP-2** | Riquadro e scheda restano due posti, o la pratica ne ha uno solo? | ✅ uno solo: la proposta B (Tid, 2026-12-30, §2.4) |
