# Guida — La distinta dei kit

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> **Destinatari**: analisti funzionali, operatori del catalogo, sviluppatori backend/frontend, DBA
>
> **Vedi anche** — schemi DB:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo, che è un kit quando è composito
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta: un legame fra un kit e un suo componente, per un periodo
> * [catalogo.note_articoli_componenti](/dbzero/catalogo/tabelle/note_articoli_componenti) — le note di un legame
> * [catalogo.vw_articoli_componenti_dettaglio](/dbzero/catalogo/views/vw_articoli_componenti_dettaglio) — le righe della distinta per il form, con ciò che si può fare su ognuna
> * [catalogo.vw_articoli_componenti_note](/dbzero/catalogo/views/vw_articoli_componenti_note) — le note dei legami, da leggere o stampare
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — i componenti di un kit a una data
> * [catalogo.fn_articolo_componente_di_distinta_in_vigore](/dbzero/catalogo/funzioni/fn_articolo_componente_di_distinta_in_vigore) — se un articolo sta in una distinta oggi
> * [catalogo.fn_articolo_padre_di_distinta_da_oggi](/dbzero/catalogo/funzioni/fn_articolo_padre_di_distinta_da_oggi) — se un articolo ha una distinta da oggi in poi
> * [catalogo.trgfn_articoli_componenti_guard_componente](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_componente) — quali componenti un kit ammette
> * [script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga) — la regola sul componente, la stessa che usa la ricerca dell'articolo
> * [catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva](/dbzero/catalogo/funzioni/trgfn_articoli_guard_flags_struttura_bom_attiva) — un kit resta kit, un componente non diventa kit
> * [catalogo.trgfn_articoli_guard_iva_bom_attiva](/dbzero/catalogo/funzioni/trgfn_articoli_guard_iva_bom_attiva) — kit e componenti con la stessa IVA
> * [catalogo.trgfn_articoli_componenti_guard_legame_chiuso](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_legame_chiuso) — un legame già finito non si riapre
> * [catalogo.trgfn_articoli_componenti_guard_chiusura](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_chiusura) — la data di chiusura di un legame
> * [script.fn_storia_datata_chiusura](/dbzero/script/funzioni/fn_storia_datata_chiusura) — la regola della chiusura, la stessa delle unità di misura
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — i campi del legame che non si cambiano
> * [script.trgfn_prevent_modification_generic](/dbzero/script/funzioni/trgfn_prevent_modification_generic) — un legame non si cancella
> * [script.trgfn_componenti_guard_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_guard_obbligatorio) — un componente obbligatorio non si toglie dal documento
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il componente di un documento contro la distinta, quando entra o cambia legame
> * [vendite.trgfn_componenti_guard_riga_con_prezzo](/dbzero/vendite/funzioni/trgfn_componenti_guard_riga_con_prezzo) — niente componenti sotto un'adesione o un'esclusione
> * [vendite.fn_tipo_eccezione_porta_prezzo](/dbzero/vendite/funzioni/fn_tipo_eccezione_porta_prezzo) — quali righe di contratto e offerta portano un prezzo proprio
> * [catalogo.fn_chiudi_legame_distinta](/dbzero/catalogo/funzioni/fn_chiudi_legame_distinta) — la chiusura di un legame insieme ai suoi prezzi
> * [script.fn_check_legame_distinta_chiudibile](/dbzero/script/funzioni/fn_check_legame_distinta_chiudibile) — perché un legame, per i suoi prezzi, non si chiude
> * [vendite.fn_prezzi_legame_oltre_la_fine](/dbzero/vendite/funzioni/fn_prezzi_legame_oltre_la_fine) — i prezzi che una chiusura tocca
>
> **Vedi anche** — guide correlate:
>
> * [Gestione listini](/guide/gestione-listini#52-distinta-base-bom-componenti-di-un-kit) — il prezzo di un kit e dei suoi componenti, e come il kit entra nei documenti
> * [Fatturazione](/guide/fatturazione) — come un kit si vede in fattura
> * [Le unità di misura](/guide/unita-di-misura) — l'unità di ogni componente
> * [Modello logico dei componenti](/dev/manual/modello-componenti-bom) — il modello a tre livelli (struttura, prezzo, documento), per chi sviluppa

---

## 1. Che cos'è un kit

Un **kit** è un articolo venduto come una cosa sola ma fatto di altri articoli: il «kit installazione caldaia»,
il «pacchetto manutenzione annuale». Nel catalogo è un articolo **composito**, e la sua **distinta** dice di quali
componenti è fatto e in che quantità.

Il kit ha un'identità commerciale sua (codice, descrizione, unità di misura, IVA). Il suo prezzo è la somma dei
prezzi dei componenti: come si forma lo spiega la guida [Gestione listini](/guide/gestione-listini).

---

## 2. Che cosa dice un legame

Ogni riga della distinta è un **legame** fra il kit e uno dei suoi componenti, e porta:

| Che cosa | Significato |
| --- | --- |
| **il kit e il componente** | quale articolo sta dentro quale |
| **il coefficiente** | quante unità del componente per un'unità del kit: nei documenti la quantità del componente è sempre la quantità del kit per il coefficiente |
| **obbligatorio** | nel documento il componente non può avere prezzo zero, e non si spegne né si cancella da solo: esce soltanto con la riga del kit |
| **l'esposizione in fattura** | come il componente si vede sotto il kit: nascosto, descrittivo o valorizzato (la guida [Fatturazione](/guide/fatturazione)). È solo presentazione: tutti i componenti entrano comunque nei documenti |
| **il periodo** | il primo e l'ultimo giorno in cui il legame vale; l'ultimo è facoltativo |

L'**unità di misura** di un componente è la sua, e non dipende da quella del kit: un kit può essere fatto di pezzi,
metri e ore.

Un legame può avere delle **note**, che annotano il componente dentro quel kit, non il componente come articolo.

---

## 3. Che cosa un kit ammette

* **La distinta ha un livello solo.** Un componente è sempre un articolo semplice: un kit non contiene altri kit,
  perché vendita, magazzino e fattura leggono i componenti diretti, e quelli di un kit interno resterebbero
  invisibili. Se servono, si mettono nella distinta direttamente i componenti del kit interno.
* **Il componente non è il kit stesso**, e non è un articolo ritirato quando il legame nasce.
* **Kit e componenti hanno la stessa IVA.** L'IVA di un articolo che sta in un legame attivo non si cambia da sola:
  quando cambia per legge, si cambia quella del kit e dei suoi componenti insieme, nella stessa operazione.
* **Il kit resta un kit** finché ha una distinta in vigore o futura, e **un componente non diventa un kit** finché
  sta in una distinta in vigore o futura. Allo stesso modo resta fermo se il kit chiede il numero di serie, finché
  ha una distinta in vigore o futura, e se il componente è «solo componente», finché sta in una distinta in vigore.
  Nel form dell'articolo quei campi sono spenti.
* **Kit e componente sono attivi.**

La stessa regola sul componente la usa la ricerca dell'articolo: un componente che il kit non ammette compare in
grigio, col motivo, e non si sceglie.

---

## 4. La distinta è una storia

Le commesse e le fatture che hanno già usato una distinta devono restare spiegabili con la struttura di allora.
Per questo **un legame non si corregge: si chiude, e se ne apre uno nuovo**.

* Il kit, il componente, il coefficiente, l'obbligatorietà, l'esposizione e il primo giorno **non si cambiano**.
  Il form li mostra non modificabili.
* **Un legame non si cancella**, mai: si chiude.
* Si cambiano liberamente le note e lo stato attivo. Un legame che un documento o una nota cita non si spegne.
* Due versioni dello stesso componente nello stesso kit **non valgono nello stesso giorno**.

⭐ **Se il kit cambia davvero, conviene farne uno nuovo e ritirare il vecchio**
([Uso di obsoleto](/guide/uso-di-obsoleto)). Il kit ritirato non si sceglie più nei documenti nuovi, e quelli già
scritti vanno avanti: un'offerta che lo contiene diventa ancora un contratto. È un consiglio, non un obbligo: i
componenti di un kit si cambiano come segue.

### 4.1 Cambiare un legame: chiudi e nuova versione

1. **Chiudi il legame corrente**: gli dai come ultimo giorno l'ultimo in cui la versione vecchia vale. Dal form,
   «Chiudi riga» nel menu della riga.
2. **Inserisci la versione nuova dal giorno dopo**, con i valori nuovi. Dal form, «Duplica come nuova versione»
   parte dai valori della riga.

⚠️ **Il periodo comprende il primo e l'ultimo giorno.** Un legame chiuso oggi vale ancora per tutto oggi, e una
versione nuova che parte oggi si sovrapporrebbe. Per far valere la versione nuova già da oggi, chiudi la vecchia
**a ieri**.

### 4.2 Le regole della chiusura

La chiusura non toglie giorni già passati, contando dal giorno aziendale:

* **un legame già finito non si tocca più**: la sua fine non si sposta, non si anticipa e non si toglie. Per
  rimettere il componente nel kit si inserisce un legame nuovo, che parte da oggi;
* **la prima fine ammessa è ieri**, o il primo giorno del legame se viene dopo. Una fine prima di ieri toglierebbe
  al legame giorni in cui era in vigore;
* **una fine ancora futura si può anticipare** come ogni chiusura, oppure **togliere o spostare in avanti**.
  Allungare un legame è come farne uno nuovo: si ricontrollano le regole del §3, come quando si riattiva un
  legame spento.

Il form sa in anticipo se un legame si chiude, e propone la data minima e quella di default (oggi, o il primo
giorno del legame se comincia nel futuro). Usa la stessa regola del database, che vale anche per le unità di
misura ([Le unità di misura](/guide/unita-di-misura)).

### 4.3 Un legame coi suoi prezzi

Un componente può avere dei **prezzi bundle** nei listini, cioè il suo prezzo dentro quel kit. Un prezzo bundle sta
dentro il periodo del suo legame: chiudendo il legame, i prezzi che vanno oltre la fine vanno chiusi, oppure
tolti se sono di una bozza che comincia dopo. Se una versione già attivata comincia dopo quella fine, la chiusura non
passa: la fine deve arrivare almeno al suo primo giorno.

La prima volta il database risponde con un avviso che dice quanti prezzi la chiusura tocca, compresi quelli delle
versioni di listino già finite, e la chiusura si
conferma: chiude il legame e sistema i suoi prezzi nella stessa operazione. Servono i permessi sul catalogo e sui
listini.

I prezzi nei listini di un'altra azienda fermano la chiusura: chi non li vede legge solo che la modifica non è possibile dal suo
profilo (`E_MODIFICA_RISERVATA_AMMINISTRATORE`), senza sapere quanti sono. La fa il `SUPER_ADMIN`: anche quando ha scelto
un'azienda di lavoro, l'avviso conta i prezzi di tutte, l'elenco dice di quale azienda è ogni prezzo, e la conferma li chiude
tutti insieme.

**Allungare un legame** (togliere una fine futura, o spostarla in avanti) porta con sé i suoi prezzi: in ogni listino
i prezzi di quel componente arrivano alla stessa fine del legame, senza chiedere conferma. Altrimenti il componente
resterebbe nel kit senza il suo prezzo.

---

## 5. Come la distinta arriva nei documenti

Quando in un preventivo, un ordine, un contratto, un'offerta o un DDT si sceglie un kit, il documento **ricopia**
i componenti della distinta in vigore alla sua data: componente, coefficiente, esposizione, quantità. Da lì in
poi il documento tiene la sua copia, e una versione nuova della distinta non cambia i documenti già scritti. Il
dettaglio (le righe dei componenti, i prezzi, il passaggio in commessa) sta nella guida
[Gestione listini](/guide/gestione-listini#521-componenti-caso-a-nel-ciclo-preventivo-commessa).

* **Un componente si confronta con la distinta quando entra** nel documento, o quando si cambia il suo legame. Una
  voce chiusa o spenta dopo non blocca il documento: prezzo e quantità del componente si cambiano ancora.
* **Su contratto e offerta** una riga di adesione o di esclusione non ha componenti: la prima prende prezzo e
  componenti dal listino, la seconda dice che il kit non si vende (`E_DOC_COMPONENTE_RIGA_SENZA_PREZZO`).

---

## 6. Per chi sviluppa

* **Chi parla per primo.** Su un legame, il rifiuto di ciò che non si cambia mai arriva prima di ogni giudizio sul
  valore scritto: il campo fermo e il legame già finito prima della data di chiusura, la data di chiusura prima
  delle regole sul componente. L'ordine dei controlli è descritto nelle
  [linee guida dei trigger](/linee-guida-trigger), «La fase».
* **I campi fermi** stanno nel registro dei lucchetti (`dbops.automation_lock_columns`), e li fa rispettare il
  database. Il form del legame non li legge uno per uno: un legame salvato si apre tutto in sola lettura, perché
  l'unica scrittura che l'applicazione ne fa è la chiusura, dal suo verbo. La porta di manutenzione dei lucchetti li apre, solo per chi esegue una manutenzione: i
  documenti già scritti non cambiano, perché tengono la loro copia.
* **Che cosa si può fare su una riga** lo dice la vista di dettaglio, con la stessa regola dei controlli: il form
  la legge, e non la ricalcola.

---

## Errori

| Codice | Quando |
| --- | --- |
| `E_BOM_MODIFICA_VIETATA` | si cambia un campo fermo del legame, o lo si cancella |
| `E_BOM_LEGAME_CHIUSO` | si cambia la fine di un legame già finito |
| `E_BOM_CHIUSURA_RETROATTIVA` | la fine nuova è prima di ieri (il messaggio dice la prima data ammessa) |
| `E_BOM_CHIUSURA_CON_PREZZI` | la chiusura tocca dei prezzi bundle: va confermata |
| `E_ARTICOLO_NON_COMPOSITO` | il kit non esiste o non è composito |
| `E_BOM_COMPONENTE_PADRE`, `E_BOM_COMPONENTE_COMPOSITO`, `E_BOM_IVA_DISCORDANTE`, `E_ARTICOLO_OBSOLETO` | il componente non è ammesso (§3) |
| `E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA` | si cambia un carattere di struttura di un articolo mentre una distinta lo legge: composito e numero di serie di un kit con una distinta in vigore o futura, «solo componente» di un componente di una distinta in vigore |
| `E_BOM_COMPONENTE_DIVENTA_COMPOSITO` | si rende composito un articolo che è componente di una distinta in vigore o futura |
| `E_DATA_AL_MINORE_DAL` | la fine viene prima dell'inizio |
