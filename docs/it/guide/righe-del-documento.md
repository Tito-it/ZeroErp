# Guida — Le righe del documento di vendita

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> **Destinatari**: chi lavora sulle righe di un documento di vendita — analisti funzionali,
> sviluppatori database, backend e frontend. Prima di cambiare come una riga prende il suo posto,
> la sua descrizione o le sue note, o come queste passano da un documento al successivo, si legge
> qui.
>
> **Vedi anche** — schemi DB:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe), [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe), [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe), [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe), [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe dei cinque documenti con la posizione
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) e [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le tappe fra il documento e la fattura: portano la descrizione, e l'attività fatturabile le note di riga
> * [vendite.note](/dbzero/vendite/tabelle/note) — le note dei documenti di vendita, una partizione per documento
> * [vendite.note_preventivo](/dbzero/vendite/tabelle/note_preventivo), [vendite.note_offerte_commerciali](/dbzero/vendite/tabelle/note_offerte_commerciali), [vendite.note_contratto](/dbzero/vendite/tabelle/note_contratto), [vendite.note_ordini](/dbzero/vendite/tabelle/note_ordini), [vendite.note_ddt](/dbzero/vendite/tabelle/note_ddt), [vendite.note_resi](/dbzero/vendite/tabelle/note_resi), [vendite.note_fatture](/dbzero/vendite/tabelle/note_fatture), [vendite.note_attivita_fatturabili](/dbzero/vendite/tabelle/note_attivita_fatturabili) — le partizioni
> * [vendite.vw_note](/dbzero/vendite/views/vw_note) — la lettura delle note per l'applicazione
> * [config.note_stili](/dbzero/config/tabelle/note_stili) — gli stili di una nota (normale, grassetto, avviso, piccolo)
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [script.trgfn_righe_default_posizione_descrizione](/dbzero/script/funzioni/trgfn_righe_default_posizione_descrizione) — la riga nasce in coda e, senza descrizione, con quella dell'articolo
> * [script.fn_riga_posizione_in_coda](/dbzero/script/funzioni/fn_riga_posizione_in_coda) — il primo posto libero in fondo al documento
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — il verbo delle frecce: scambia la riga con la vicina della sua sezione
> * [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile), [script.fn_documento_riga_vicina](/dbzero/script/funzioni/fn_documento_riga_vicina) — perché una freccia è spenta, e qual è la riga vicina
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — la sezione della riga: 1 articoli, 2 oneri
> * [script.trgfn_righe_guard_posizione](/dbzero/script/funzioni/trgfn_righe_guard_posizione) — la posizione si cambia solo dal database
> * [script.fn_righe_posizioni_applica](/dbzero/script/funzioni/fn_righe_posizioni_applica) — scrive le posizioni nuove, per lo spostamento e per la cancellazione
> * [script.trgfn_righe_rinumera_dopo_cancellazione](/dbzero/script/funzioni/trgfn_righe_rinumera_dopo_cancellazione) — tolta una riga, le successive scalano
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — una riga col prezzo in attesa di approvazione si sposta, ma non si modifica
> * [script.fn_note_righe_copia](/dbzero/script/funzioni/fn_note_righe_copia) — copia le note di riga da righe a righe: la usano tutti i passaggi della catena
> * [script.trgfn_note_validate_generic](/dbzero/script/funzioni/trgfn_note_validate_generic) e [script.fn_note_riga_testata](/dbzero/script/funzioni/fn_note_riga_testata) — una nota di riga è di una riga del suo documento
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) e [script.fn_doc_lock_condizione_vale](/dbzero/script/funzioni/fn_doc_lock_condizione_vale) — fuori dalla bozza le note da stampare sono ferme
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — lo stesso sulla fattura congelata
> * [vendite.fn_push_preventivo_a_ordine](/dbzero/vendite/funzioni/fn_push_preventivo_a_ordine), [vendite.fn_crea_revisione_preventivo](/dbzero/vendite/funzioni/fn_crea_revisione_preventivo), [vendite.fn_crea_revisione_offerta](/dbzero/vendite/funzioni/fn_crea_revisione_offerta), [vendite.fn_genera_ordine_da_offerta](/dbzero/vendite/funzioni/fn_genera_ordine_da_offerta), [vendite.fn_genera_ddt_da_ordine](/dbzero/vendite/funzioni/fn_genera_ddt_da_ordine), [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — i passaggi fra documenti che portano descrizione e note di riga
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) e [vendite.fn_riga_documento_dell_attivita](/dbzero/vendite/funzioni/fn_riga_documento_dell_attivita) — l'attività di commessa prende la descrizione dalla sua riga di documento, e il pezzo di un kit anche il nome del kit
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — l'emissione porta descrizione e note di riga sull'attività fatturabile, e sui pezzi di un kit il nome e le note del kit
> * [vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_note_alla_riga_fattura) — quando l'attività si lega a una riga di fattura, le sue note passano sulla riga, e quelle del kit sulla sua testa
> * [vendite.trgfn_note_fatture_guard_riga_dalla_generazione](/dbzero/vendite/funzioni/trgfn_note_fatture_guard_riga_dalla_generazione) — le note di riga e di kit della fattura le scrive solo la generazione
> * [vendite.fn_note_da_stampare](/dbzero/vendite/funzioni/fn_note_da_stampare) — le note che un documento stampa
> * [vendite.vw_fattura_righe_lista](/dbzero/vendite/views/vw_fattura_righe_lista) — le righe della fattura, con la testa di ogni kit e la sua chiave
> * [script.fn_scope_note_cliente_perimetro](/dbzero/script/funzioni/fn_scope_note_cliente_perimetro) — quali note vede il cliente
>
> **Vedi anche** — guide correlate:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — stati, emissione, e il documento fermo fuori dalla bozza
> * [Documenti e Stampe](/guide/documenti-e-stampe) — come le note finiscono sulla carta
> * [Fatturazione](/guide/fatturazione) — come le attività diventano righe di fattura
> * [Gestione commesse](/guide/gestione-commesse) — l'attività di commessa, tappa fra il documento e la fattura
> * Le guide dei singoli documenti: [preventivi](/guide/gestione-preventivi) · [offerte](/guide/gestione-offerte-commerciali) · [ordini](/guide/gestione-ordini) · [DDT e resi](/guide/gestione-ddt)

---

## 1. A cosa serve questa guida

Una riga di un documento di vendita ha tre cose che non riguardano il prezzo: **il suo posto** nel
documento, **la sua descrizione** e **le sue note**. Valgono le stesse regole su preventivo, ordine,
DDT, reso e fattura, e le stesse regole dicono che cosa passa da un documento al successivo, fino
alla fattura. Questa guida è il posto in cui sono scritte: le guide dei singoli documenti ci
rimandano.

## 2. Le regole, in una tabella

| Tema | La regola |
| --- | --- |
| Il posto della riga | Lo decide il database: una riga nuova va in fondo; si sposta solo con le frecce, che la scambiano con la vicina della sua sezione, e solo quando le righe si possono modificare; tolta una riga, le successive scalano |
| La sezione della riga | Gli oneri stanno dopo gli articoli, su preventivo, ordine, bolla e fattura: una riga non esce dalla sua sezione |
| La fattura | Le sue righe le compone la generazione, in ordine di codice articolo e poi di descrizione, e non si spostano a mano. Due attività si fondono in una riga solo se hanno la stessa descrizione e le stesse note di riga |
| La descrizione | Fino a 200 caratteri, sempre presente: se chi scrive la riga non la dà, è quella dell'articolo |
| Le note | Di testata (del documento) o di riga; ognuna dice dove sta e se **si stampa**. A video si vedono tutte |
| Il viaggio | Descrizione e note di riga passano con la riga al documento successivo, fino alla fattura. Le note di testata restano sul loro documento |
| Il kit | In fattura il kit ha una testa e i suoi pezzi. Il nome e le note della riga del kit vanno sulla testa; ogni pezzo ha la descrizione del suo articolo e nessuna nota del kit |
| Fuori dalla bozza | Le note che si stampano sono ferme; una nota interna si può ancora cambiare, ma non diventa da stampare |
| Il cliente | Dal portale legge solo le note da stampare dei suoi ordini e delle sue fatture |

Perimetro: preventivi, ordini, DDT, resi e fatture. **Contratti ed eccezioni d'offerta** restano
fuori: le loro righe tengono il loro campo d'ordine (`ordine`), non hanno una descrizione propria e
non hanno le regole della posizione. Le note di riga delle eccezioni d'offerta, però, passano alla
revisione dell'offerta e alle righe dell'ordine generato dall'offerta (§5).

## 3. Il posto della riga

Il posto di una riga è il suo **numero di riga** (`riga_nr`): 1, 2, 3… nell'ordine in cui il
documento la mostra e la stampa. L'**identità** della riga invece è il suo `id`, che non cambia mai:
i legami fra documenti (la riga d'ordine che viene da una riga di preventivo, la riga di bolla che
evade una riga d'ordine) passano dall'`id`, quindi spostare una riga non rompe niente.

Il numero lo decide **solo il database**, in tre momenti:

* **Quando la riga nasce** va in fondo al documento, anche se chi la scrive passa un numero. Due
  righe aggiunte insieme allo stesso documento si mettono in fila, e non prendono lo stesso posto.
* **Quando la si sposta**, con le frecce **Sposta su** e **Sposta giù** del menu della riga, cioè col
  verbo [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia):
  la riga si scambia con la vicina **della sua sezione**, quella che la precede o la segue. Le altre
  righe non si muovono. Il verbo vale per preventivo, ordine, DDT e reso, chiede il permesso pieno sul
  documento e funziona solo quando le righe si possono modificare: fuori dalla bozza il documento è
  fermo ([Il modello del documento di vendita](/guide/modello-documento-di-vendita), §7), e le due voci
  non ci sono.
* **Quando una riga si toglie**: le righe che la seguivano scalano, e il buco si chiude.

**La sezione.** Le righe di un documento stanno in due gruppi: prima gli **articoli**, poi gli
**oneri** (trasporto, urgenza, spese). Una riga è un onere quando il suo articolo è un articolo-onere;
un servizio o un canone che onere non è resta con gli articoli. La regola è una sola per preventivo,
ordine, bolla e fattura ([script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento)),
e il documento si mostra e si stampa per sezione e poi per numero di riga.

Le frecce quindi non fanno attraversare la sezione: un articolo non scavalca un onere, né il contrario.
Fra due articoli separati da un onere nella numerazione, «giù» porta l'articolo al posto dell'articolo
seguente, e l'onere resta dov'è. «Su» è spento sulla prima riga della sua sezione e «giù» sull'ultima,
e la freccia spenta dice il motivo: lo legge la stessa regola che userebbe il verbo
([script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile)),
e chiamarlo lo stesso dà `E_RIGA_SPOSTAMENTO_AL_BORDO`. La vicina si cerca fra tutte le righe del
documento, anche quelle spente, e se la numerazione ha dei buchi lo scambio li lascia dove sono.

Una riga col prezzo **in attesa di approvazione** non si modifica, ma si può spostare: il posto non
è il suo contenuto.

Ogni altro tentativo di cambiare il numero, per esempio un aggiornamento diretto dall'applicazione,
è rifiutato con `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE`. Lo spostamento lascia nello storico due
passaggi per ogni riga spostata: il numero passa da un valore provvisorio prima di quello finale.

**La fattura** non ha lo spostamento. Le sue righe le compone la generazione, che raccoglie più
documenti e le mette in ordine di codice articolo, poi di descrizione, e a parità di tutto il resto
nell'ordine in cui le attività sono nate: ordinarle per documento d'origine spezzerebbe lo stesso
articolo in punti diversi. Uno spostamento a mano, poi, si perderebbe alla prima
rigenerazione del lotto. La posizione scelta dall'operatore vale sui documenti che compone lui.

## 4. La descrizione

Ogni riga ha una **descrizione** di 200 caratteri al massimo, sempre presente. Se chi scrive la riga
non la dà, la riga prende quella dell'articolo; poi si può cambiare finché la riga è modificabile,
anche più lunga di quella dell'articolo: è il motivo per cui si cambia. In modifica non si può
lasciare vuota: il ripiego sull'articolo vale solo quando la riga nasce.

Si cambia dal form della riga su preventivo, ordine, DDT e reso. La riga del **reso** la riceve dalla
riga di bolla, e poi si corregge come sugli altri documenti. Sulla **fattura** non si scrive a mano:
la porta la generazione (§5).

La descrizione **viaggia con la riga**: il documento successivo la riceve com'è, non la rilegge
dall'articolo. Così arriva fino all'attività di commessa e all'attività fatturabile, da cui nasce la
riga di fattura (§5).

Il **pezzo di un kit** che diventa un'attività a sé prende la descrizione del suo articolo: la
descrizione scritta sulla riga del kit è il nome del kit, non del pezzo. Il nome del kit però non si
perde: ogni pezzo lo porta accanto alla sua descrizione (`kit_descrizione`, sull'attività di commessa
e su quella fatturabile), perché in fattura la testa del kit non ha una riga da cui leggerlo. È:

1. la descrizione della riga del kit sul documento;
2. su una nota di credito, il nome che la fattura corretta ha dato al kit;
3. se il documento non ha una riga con una descrizione (un contratto, per esempio), quella
   dell'articolo del kit.

Se il nome cambia fra un pezzo e l'altro (il primo è già emesso, la riga del kit si corregge, il
secondo si emette dopo), in fattura la testa resta una, col nome del primo pezzo che ne porta uno.

⚠️ Al 2026-12-10 la generazione della fattura scrive ancora sulla testa la descrizione dell'articolo
del kit: passare a `kit_descrizione` è un passo del backend (§8).

## 5. Le note

### Che cos'è una nota

Una nota è un testo attaccato al documento (**di testata**) o a una riga (**di riga**). Ogni
documento ha la sua famiglia di note ([vendite.note](/dbzero/vendite/tabelle/note), una partizione
per documento, il reso compreso), e ogni nota dice:

* **dove sta**: una nota di testata va in intestazione, in sezione o a piè di pagina; una nota di
  riga sopra o sotto la sua riga. Dentro lo stesso posto le note hanno il loro ordine;
* **se si stampa** (`in_stampa`): una nota da stampare finisce sulla carta, una interna no. A video
  si vedono tutte;
* il testo, semplice o in Markdown, lo stile (normale, grassetto, avviso, piccolo) e, se serve, la
  lingua.

Una nota di riga appartiene a una riga **del suo documento**: una nota che punta alla riga di un
altro documento è rifiutata.

Lo stesso flag «si stampa» c'è su tutte le famiglie di note del sistema, anche acquisti, magazzino e
catalogo. Il resto di questa guida (posizione, descrizione, viaggio delle note) vale per le vendite.

### Chi le vede, e quando sono ferme

* L'**operatore** vede le note dei documenti del suo perimetro.
* Il **cliente**, dal portale, vede solo le note **da stampare** dei suoi ordini e delle sue fatture:
  sono quelle che vedrebbe comunque sulla carta. Le note interne non escono dall'azienda.
* **Fuori dalla bozza** una nota da stampare non si aggiunge, non si cambia e non si toglie
  (`E_NOTA_DOC_NON_BOZZA`; sulla fattura congelata `E_FATTURA_NOTA_CONGELATA`): è contenuto di un
  documento già emesso. Una nota interna resta libera, ma non può diventare da stampare.

### A video

* Nella tabella delle righe (preventivo, ordine, DDT, reso, fattura) le note di riga stanno **con la
  loro riga**, a tutta larghezza: quelle «prima» sopra, quelle «dopo» sotto, nell'ordine in cui
  escono sulla carta. Si vedono **tutte**; una nota che non si stampa porta l'occhio barrato
  («Non si stampa: nota interna»).
* Dal menu della riga, **Note della riga** apre le note di quella riga sola: lì si aggiungono, si
  correggono e si tolgono. La voce c'è anche a documento emesso, perché le note interne restano
  libere; quali si possono toccare lo dice il sistema (sopra). Sulla fattura la voce non c'è: le note
  di riga le scrive la generazione (§6).
* Il pulsante **Gestisci note** del documento apre tutte le note, di testata e di riga.
* Scrivendo una nota si sceglie **dove sta**: di riga, sopra o sotto la riga; di testata, in
  intestazione, in sezione o a piè di pagina (§7).
* Il **reso** ha le sue note come gli altri documenti: la riga del reso porta quelle della riga di
  bolla da cui nasce, e se ne aggiungono altre.

### Il viaggio delle note di riga

Le note di **riga** passano con la riga, col loro posto e il loro flag: la scelta di stamparle l'ha
già fatta chi le ha scritte. Le note di **testata** restano sul loro documento.

```text
preventivo ──revisione──▶ preventivo (revisione successiva)
offerta ────revisione───▶ offerta (revisione successiva: le eccezioni)
preventivo ─────────────▶ ordine
offerta (eccezioni) ────▶ ordine generato dall'offerta
ordine ─────────────────▶ DDT
DDT ────────────────────▶ reso (riga per riga, quando la riga di reso nasce)
reso ───────────────────▶ DDT di riconsegna

riga di documento ──▶ attività di commessa ──▶ attività fatturabile ──▶ riga di fattura
                      (descrizione)            (descrizione, note)       (note)

riga di un kit ─────▶ attività dei pezzi ────▶ attività fatturabili ──▶ testa del kit
                      (nome del kit)           (nome e note del kit)     (note, una volta sola)
```

* Fra documenti, la copia la fa il passaggio stesso, per tutte le righe insieme. Il reso fa
  eccezione: le sue righe nascono una alla volta dalle righe della bolla, e ognuna prende le note
  della sua riga di bolla quando nasce.
* Verso la fattura le note non passano dall'attività di commessa: le prende l'**emissione**
  dell'attività fatturabile, dalla riga di documento da cui l'attività viene. La descrizione invece
  si ferma già sull'attività di commessa.
* Quando un'attività fatturabile si lega a una riga di fattura, il database copia le sue note sulla
  riga. Se più attività finiscono nella stessa riga, una nota uguale (stesso posto, stesso testo) si
  scrive una volta sola.
* Il **pezzo di un kit** non prende come sue le note della riga del kit: sono del kit. Le porta fino
  alla fattura, segnate come note di kit, e lì vanno sulla **testa del kit**. Tutti i pezzi portano le
  stesse note, e la testa le scrive una volta sola. Una nota di credito porta il nome del kit, non le
  note: non ha una riga di documento da cui prenderle, come per le righe sciolte.
* Il **passaggio dall'offerta al contratto** non porta le note di riga delle eccezioni: il contratto
  è fuori da queste regole (§2).

## 6. Le note sulla fattura

* Una riga di fattura raccoglie le attività con la stessa chiave (articolo, prezzo, periodo e le
  altre della [fatturazione](/guide/fatturazione)), e dentro la chiave ci sono anche la
  **descrizione** e le **note di riga**: due attività con una descrizione diversa, o con note
  diverse (testo, posto, «si stampa», stile o lingua), diventano due righe. Così una riga dice una
  descrizione sola e porta le note di tutte le sue attività, che sono le stesse. Una nota ripetuta
  sulla stessa attività conta una volta, come sulla riga.
* Le **note di riga** di una fattura generata le scrive solo la generazione, come sopra: a mano non
  si scrivono in nessuno stato (`E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE`). Una nota scritta a mano
  su una fattura è una nota di testata.
* Le **note di un kit** stanno sulla sua testa, sopra o sotto. La testa non è una riga della fattura:
  la compone la rappresentazione dai pezzi, quindi la nota non punta a una riga ma alla chiave del kit
  (`target_kit_key`, la `kit_key` dei pezzi). Se lo stesso kit compare due volte nella fattura, per
  esempio su due periodi o con due aliquote, le note escono su ogni testa. Anche queste le scrive solo
  la generazione.
* A video le note di riga della fattura si vedono sopra e sotto la loro riga, in sola lettura.
  ⚠️ Quelle della testa di un kit, al 2026-12-10, aspettano il frontend (§8).
* Le **note di testata** si scrivono a mano finché la fattura è in bozza. ⚠️ Una fattura in bozza
  generata da un lotto **si ricrea** quando il lotto si rigenera, e le note di testata scritte a mano
  si perdono con lei: vanno scritte dopo l'ultima rigenerazione, o riscritte.

## 7. Sulla carta

Le note da stampare, di testata e di riga, finiscono sulla carta dei documenti di vendita:

| Nota | Sulla carta |
| --- | --- |
| di testata, in intestazione | dopo le parti, prima delle righe |
| di testata, in sezione | dopo le righe, prima dei totali |
| di testata, a piè di pagina | in fondo al documento |
| di riga, prima | sopra la riga |
| di riga, dopo | sotto la riga |
| di un kit, prima e dopo | sopra e sotto la testa del kit |

Quali note e in che ordine lo dice il database
([vendite.fn_note_da_stampare](/dbzero/vendite/funzioni/fn_note_da_stampare)); dove vanno lo dice il
modello di stampa. Come una nota in Markdown e lo stile arrivano sulla carta è in
[Documenti e Stampe](/guide/documenti-e-stampe), §5.

## 8. Per il backend e il frontend

* La posizione non si scrive: una riga nuova si inserisce senza `riga_nr`, e per cambiarla si chiama
  il verbo delle frecce con la riga e il verso (`SU` o `GIU`): la vicina la trova il database, non il
  frontend, che con un ordinamento o una ricerca a video vedrebbe un'altra riga. Il verbo risponde il
  numero finale della riga. Al bordo della sezione l'errore è `E_RIGA_SPOSTAMENTO_AL_BORDO`; righe non
  modificabili, `E_RIGA_DOC_NON_BOZZA`.
* Le frecce si accendono e si spengono dalle colonne `sale_blocco_reason(_key)` e
  `scende_blocco_reason(_key)` delle viste di dettaglio delle righe (preventivo, ordine, DDT, reso);
  le azioni sono nel registro [config.azioni_riga](/dbzero/config/tabelle/azioni_riga).
* La lista delle righe si ordina per `sezione_documento, riga_nr`, su ogni documento che ha la sezione.
* Il verbo delle frecce è l'unico che sposta una riga. Il verbo che la portava a un posto dato, col suo
  errore `E_RIGA_POSIZIONE_FUORI_DOCUMENTO`, non c'è più dal 2026-12-10.
* La descrizione si può lasciare vuota alla creazione: la riempie il database. In modifica, vuota o
  nulla è un errore di validazione sul campo, come una più lunga di 200 caratteri.
* Le note di riga dei documenti generati non si copiano dal backend: le copia il passaggio che
  genera il documento, e sulla fattura il database.
* La pagina delle righe (`righe/lista/`) di preventivo, ordine, DDT, reso e fattura porta su ogni
  riga `note_prima` e `note_dopo` (posizioni `BEFORE` e `AFTER`), con tutte le note, anche quelle
  interne, e il loro `in_stampa`: il frontend le mostra senza chiederle a parte. La lista delle note
  di un documento si restringe a una riga con `?target_riga_id=`.
* Le note per la stampa si leggono da [vendite.fn_note_da_stampare](/dbzero/vendite/funzioni/fn_note_da_stampare),
  non filtrando da sé le note del documento.
* Le **note di un kit** hanno `anchor_tipo = KIT` e si agganciano per chiave, non per riga:
  `target_kit_key` in `fn_note_da_stampare` e `nota_target_kit_key` in `vendite.vw_note` sono la
  `kit_key` della riga `KIT_PADRE` di `vendite.vw_fattura_righe_lista`. Più teste possono avere la
  stessa chiave, e le note vanno su ognuna. L'API non scrive note di kit.
* Il **nome del kit** da congelare sulla riga di fattura (`kit_descrizione_padre`) è
  `kit_descrizione` dell'attività fatturabile. Entra nella chiave con cui la generazione raggruppa le
  attività, come la descrizione: due nomi diversi non si fondono.

{% include-markdown "signature-core.md" %}
