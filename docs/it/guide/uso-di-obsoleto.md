# Guida — Mandare in pensione una voce di catalogo (`obsoleto_dal`)

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> **Destinatari**: analisti funzionali, sviluppatori database e backend
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [dbops.fn_get_lookup_codici](/dbzero/dbops/funzioni/fn_get_lookup_codici) — il lookup generico, con l'asse `obsoleto_dal` (`p_includi_obsoleti`)
> * [dbops.trgfn_child_requires_non_obsolete_parent](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent) — il guard che rifiuta le nuove istanze su una voce in pensione
> * [dbops.trgfn_child_requires_active_parent](/dbzero/dbops/funzioni/trgfn_child_requires_active_parent) — il gemello sull'altro asse (`attivo`)
> * [dbops.trgfn_child_requires_non_obsolete_via_ponte](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_via_ponte) — il guard a due passi: il padre sta dietro un ponte
> * [script.fn_e_obsoleto](/dbzero/script/funzioni/fn_e_obsoleto) — il predicato unico: «ritirato alla data operativa»
> * [script.fn_check_articolo_riga_su_contesto](/dbzero/script/funzioni/fn_check_articolo_riga_su_contesto) — la check delle righe di documento, con il motivo `E_ARTICOLO_OBSOLETO`
> * [script.fn_check_magazzino_ritirabile](/dbzero/script/funzioni/fn_check_magazzino_ritirabile) — il ritiro di un magazzino o di un'ubicazione: si può?
> * [catalogo.fn_articoli_ammessi](/dbzero/catalogo/funzioni/fn_articoli_ammessi) — il picker degli articoli di riga, che legge la stessa check
> * [shop.fn_articoli_in_vista](/dbzero/shop/funzioni/fn_articoli_in_vista) — la vetrina del negozio dell'area clienti, che chiede alla stessa check se l'articolo è una scelta nuova ammessa
>
> **Vedi anche** — tabelle:
>
> * [pratiche.tipi_prestazione](/dbzero/pratiche/tabelle/tipi_prestazione) · [pratiche.template_flussi](/dbzero/pratiche/tabelle/template_flussi) — i cataloghi con la colonna **e** il guard agganciato
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) · [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — le tabelle figlie protette
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — il secondo caso: l'articolo ritirato
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — il terzo caso: il conto che la banca ha chiuso
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — il quarto caso: l'azienda che ha lavorato e smette
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) · [magazzino.ubicazioni](/dbzero/magazzino/tabelle/ubicazioni) — il quinto caso: il posto che si svuota e chiude
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — il reseller che non porta più clienti
>
> **Vedi anche** — guide correlate:
>
> * [Configurazione delle pratiche](/guide/gestione-pratiche-configurazione) — il catalogo su cui il pattern è nato
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il conto chiuso si ritira, coi legami, i mandati e i canali
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — l'azienda si ritira: che cosa si ferma, che cosa continua
> * [Presidi e registri del debito](/guide/presidi-e-registri-del-debito) — gli altri ritiri che usano questo stesso asse
> * [Il negozio dell'area clienti](negozio-area-clienti.md) — la vetrina, il carrello e l'ordine del cliente
> * [Linee guida SQL](/linee-guida-sql) — le regole generali su catalogo e istanze

---

## In una frase

A volte una voce di catalogo (un tipo di pratica, un'aliquota IVA, un termine di pagamento…)
**non va più usata per le cose nuove**, ma **non si può cancellare** perché documenti e pratiche
già fatti la usano. `obsoleto_dal` serve esattamente a questo: **mandarla in pensione** senza
rompere lo storico.

> 💡 **La metafora**: è come un **modello di prodotto fuori produzione**. Non lo vendi più (non
> lo offri per un nuovo ordine), ma chi l'ha già comprato continua ad avere garanzia e ricambi.
> La voce "in pensione" resta valida per chi la usava già; semplicemente non la si sceglie più
> per il nuovo.

---

## I due concetti da non confondere

Una voce di catalogo ha **due interruttori diversi**, che rispondono a due domande diverse:

| Interruttore       | Domanda a cui risponde                     | Quando lo usi                                                                                                                               |
| ------------------ | ------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------- |
| **`attivo`**       | *"È una voce **valida**?"*                 | Spegnerlo significa *"questa voce non esiste più, per nessuno"*. Da non usare se qualcuno la sta già referenziando: rompe i dati esistenti. |
| **`obsoleto_dal`** | *"È ancora **scegliibile per il nuovo**?"* | È quello giusto per "mandare in pensione": la voce resta valida per lo storico, ma sparisce dalle scelte per il nuovo.                      |

> ⚠️ **L'errore classico** è usare `attivo = false` per "ritirare" una voce. Sembra funzionare,
> ma i documenti che la usano filtrano per `attivo` → si rompono. E giustamente il database lo
> impedisce. Per "ritirare" si usa **sempre** `obsoleto_dal`, mai `attivo`.
>
> Il rifiuto lo dice: chi prova a spegnere una voce che ha il ritiro e che altre righe usano
> riceve «si ritira con una data di ritiro» (`E_ATTIVO_BLOCK_SI_RITIRA`), col campo sulla data.
> Vale anche per un kit con la sua distinta, e per un articolo che è componente di un kit: la
> distinta lo nomina, anche col legame chiuso.

### I tre stati di `obsoleto_dal`

È semplicemente una **data**:

| Valore                    | Significato                                                                   |
| ------------------------- | ----------------------------------------------------------------------------- |
| **vuoto** (NULL)          | Voce pienamente selezionabile.                                                |
| **data futura**           | **Ritiro programmato**: ancora selezionabile fino a quella data, poi non più. |
| **data passata (o oggi)** | Voce **in pensione**: non più offerta per il nuovo.                           |

«Oggi» è la **data operativa** dell'azienda, non l'orologio del server. Il confronto lo fa un solo
building block, [`script.fn_e_obsoleto`](/dbzero/script/funzioni/fn_e_obsoleto): lo usano il lookup,
i guard, il picker degli articoli e le viste. Nessuno riscrive il confronto a mano.

---

## Cosa fa il sistema

Una volta che una voce è "in pensione", valgono **tre regole**: una sul nuovo, una sul database,
una sullo storico.

1. **Le tendine possono nasconderla — e ognuna deve chiederlo.** L'asse `obsoleto_dal` vive nel
   lookup generico, ma **una lista mostra la voce in pensione finché non chiede di escluderla**:
   il valore di default è *mostra tutto*, perché le liste esistenti non devono cambiare
   comportamento da sole. Chi vuole la "selezione per il nuovo" passa `includi_obsoleti = false`
   (sul componente di selezione: `:includi-obsoleti="false"`).

   > ⚠️ **Conseguenza operativa**: valorizzare `obsoleto_dal` **non fa sparire la voce
   > dall'applicazione**. Finché quella tendina non è dichiarata "per il nuovo", l'operatore
   > continua a vederla e a poterla scegliere. Se serve che sparisca, la tendina va adeguata.

2. **Il database rifiuta di crearci sopra cose nuove — dove il guard è agganciato.** Anche se
   qualcuno provasse a forzare la creazione (importazione, script, errore di programma), il
   database **blocca** con un messaggio chiaro
   (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`). È la rete di sicurezza: *la tendina nasconde, il
   database rifiuta*. Ma il guard è **per relazione** (vedi *Dove è applicato*, in fondo):
   su un catalogo senza guard, la colonna da sola non impedisce nulla.

3. **Lo storico resta intatto.** Le pratiche e i documenti già creati su quella voce continuano
   a funzionare e ad avanzare normalmente. Niente viene cancellato o invalidato.
   (Chi consulta lo *storico* o *filtra* continua a vedere la voce: serve a ritrovare le pratiche
   vecchie di quel tipo.)

---

## Come mettere in pensione una voce (operativo)

Per chi gestisce i dati, l'azione è una sola: **valorizzare la data `obsoleto_dal`** della voce.

* Vuoi ritirarla **da subito**? Metti la data di **oggi**.
* Vuoi un **ritiro programmato** (es. "da inizio anno prossimo")? Metti la **data futura**: fino
  a quel giorno resta selezionabile. ⛔ Non per un magazzino o un'ubicazione: si ritirano solo da
  vuoti, e il vuoto di oggi non vale per domani (*Il caso del posto vuoto*, sotto).

Non serve (e non si deve) cancellare la voce né toccare `attivo`. Per **rimetterla in uso**,
basta svuotare di nuovo `obsoleto_dal`.

---

## La ricetta per lo sviluppatore (riuso su un nuovo catalogo)

Il bello è che il meccanismo è **generico**: per applicarlo a un nuovo catalogo (es. l'IVA) il
lavoro è minimo, perché le funzioni "cervello" esistono già.

### Passo 1 — Aggiungi la colonna al catalogo

Una sola colonna sulla tabella di catalogo: una `date` NULL
([istruzione](#area-tecnica-esempi)).

### Passo 2 — La selezione si adegua da sola

Il lookup generico [`dbops.fn_get_lookup_codici`](/dbzero/dbops/funzioni/fn_get_lookup_codici)
**rileva da solo** la colonna `obsoleto_dal` (esattamente come fa con `attivo`). **Non c'è
niente da fare lato database.** Lato applicazione, chi serve la "selezione per il nuovo" chiede
di nascondere gli obsoleti (parametro `includi_obsoleti = false`); chi serve filtri/storico
lascia il valore di default e li vede tutti.

> Se il catalogo **non ha** la colonna `obsoleto_dal`, il lookup funziona come prima e restituisce
> tutto: nessuna configurazione per-tabella, nessuna rottura.

### Passo 3 — Vieta le nuove istanze (la rete di sicurezza)

Per ogni tabella "figlia" che non deve accettare nuove righe su una voce in pensione, si aggancia
**un trigger** alla funzione-guard generica già pronta
[`dbops.trgfn_child_requires_non_obsolete_parent`](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent)
([istruzione](#area-tecnica-esempi)). La funzione non ha firma: riceve i suoi argomenti dal
`CREATE TRIGGER`, in quest'ordine — schema e nome del catalogo, la colonna-data del padre, la
colonna FK del figlio, la colonna referenziata (di solito `id`) e, facoltativa, la **colonna di
esenzione**: se all'inserimento è valorizzata, la riga è *derivata* da un altro documento e passa
anche su una voce in pensione (vedi *Il secondo caso: gli articoli*). Una colonna di esenzione che
la tabella non ha è un errore di montaggio, e il guard lo dice subito.

Timing `AFTER INSERT OR UPDATE OF <colonna_fk>`: l'`UPDATE OF` fa scattare il controllo **solo
quando cambia il riferimento al catalogo**, così gli avanzamenti di stato di un'istanza storica
non vengono mai bloccati.

**Una riga `CREATE TRIGGER` per relazione**, nient'altro: la logica vive tutta nella funzione
condivisa. L'errore parlante (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`) è già registrato.

### Cosa NON devi toccare

* La funzione di lookup e la funzione-guard sono **generiche e già esistenti**: non si copiano,
  non si duplicano.
* Niente nuova logica per ogni catalogo: solo la colonna (passo 1) e l'aggancio del trigger
  (passo 3).

---

## Cosa NON fa (limiti e buon senso)

* **Non blocca le istanze esistenti.** Una pratica già creata su una voce poi andata in pensione
  continua ad avanzare di stato normalmente: il guard scatta **solo** quando si crea una riga
  nuova o si ri-collega esplicitamente la riga a un'altra voce.
* **È separato da `attivo`.** Una voce in pensione resta `attivo = true`: è voluto. I due assi
  sono indipendenti.
* **Vale per le istanze, non automaticamente per la configurazione collegata.** Se anche un altro
  pezzo di *configurazione* (es. una regola che genera automaticamente pratiche) non deve più
  puntare a una voce in pensione, è una scelta a parte: o si ritira quella configurazione, o le
  si aggancia anch'essa il trigger. Non succede da solo.

---

## Il secondo caso: gli articoli

Un articolo che non si vende più non si cancella (ha documenti, movimenti, listini) e non si
spegne: `attivo` resta `true` per sempre su un articolo usato. Si ritira con `obsoleto_dal`, come
ogni voce di catalogo. Qui però serve una distinzione in più, perché una riga di documento può
nascere in due modi.

| La riga…                                                                                        | Su un articolo ritirato                          |
| ----------------------------------------------------------------------------------------------- | ------------------------------------------------ |
| è **nuova**: l'operatore sceglie l'articolo (preventivo, ordine, listino, contratto, distinta…) | ⛔ respinta                                       |
| è **derivata**: copiata da un altro documento (l'ordine dal preventivo, la bolla dall'ordine…)  | ✅ passa: non è una scelta                        |
| esiste già, e le si **cambia l'articolo**                                                       | ⛔ è una scelta nuova                             |
| esiste già, e si modifica altro (o si riscrive lo stesso articolo)                              | ✅ passa                                          |
| è di **magazzino** (movimenti, inventari, rettifiche, trasferimenti)                            | ✅ mai bloccata: la giacenza residua va scaricata |

**Come si riconosce la riga derivata.** Dalla riga stessa, mai da un parametro di chi chiama: una
riga derivata porta la sua **sorgente** (`sorgente_tipo_id` valorizzata, con il documento e la
riga da cui nasce: [sorgente polimorfa](/guide/sorgente-polimorfa)). La scrivono i verbi che
generano una riga da un altro documento — l'ordine dal preventivo, la revisione, la bolla
dall'ordine, la riconsegna, l'ordine e il contratto dall'offerta. Il controllo vale solo alla
nascita: dopo, conta solo il cambio di articolo.

**Dove sta la regola.** In due posti, secondo la riga:

* **Le righe che hanno la check condivisa** (preventivo, ordine, bolla, offerta, contratto,
  versione di listino, distinta, promo): «ritirato» è il primo motivo di
  [`script.fn_check_articolo_riga_su_contesto`](/dbzero/script/funzioni/fn_check_articolo_riga_su_contesto),
  `E_ARTICOLO_OBSOLETO`, con il codice dell'articolo e la data del ritiro. La stessa check la legge
  il picker [`catalogo.fn_articoli_ammessi`](/dbzero/catalogo/funzioni/fn_articoli_ammessi): l'articolo
  ritirato resta nell'elenco, fra gli esclusi, con il suo motivo. Il picker propone solo ciò che
  la riga accetta.
* **Le righe dove la check non arriva**: il guard generico, con la colonna di esenzione quando la
  riga può essere derivata (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`).

**Casi particolari.**

* **La copia di una versione di listino** salta l'articolo ritirato, con i suoi componenti e il
  suo kit, e non si ferma: una versione nuova è un impegno nuovo a vendere. Il risultato dice
  quante righe ha saltato (`righe_saltate`).
* **La revisione di un preventivo** ricopia anche l'articolo ritirato: è la stessa proposta allo
  stesso cliente. L'operatore lo toglie a mano, se vuole.
* **La vetrina del negozio dell'area clienti** non mostra l'articolo ritirato, anche se è ancora
  segnato «in vendita» e sta in un listino: fra le condizioni per comparire c'è che una riga
  d'ordine lo accetti come scelta nuova, e la domanda è fatta alla stessa check
  ([`shop.fn_articoli_in_vista`](/dbzero/shop/funzioni/fn_articoli_in_vista)). L'articolo ritirato
  mentre è in un carrello ci resta come riga «non vendibile», e il carrello non si conferma
  finché il cliente non la toglie. Le righe dell'ordine nato dal carrello sono scelte nuove, non
  righe derivate: il carrello è la provenienza della sola testata. Anche **mettere in vendita** è
  una scelta nuova: l'articolo ritirato non entra in vetrina con una riga nuova, e nell'elenco di
  «Metti in vendita» esce fra gli esclusi col suo motivo; la riga che c'era già resta e si salva.
  Il resto è nella guida [Il negozio dell'area clienti](negozio-area-clienti.md).
* **L'onere di commessa**: si controlla solo l'onere scelto a mano dalla porta oneri. Quello
  arrivato da un ordine o da una bolla è derivato e passa. Le righe normali e le rettifiche non
  si controllano: arrivano in commessa già predisposte per la fattura.

**Cosa vede l'applicazione.** La vista dell'articolo
([`catalogo.vw_articoli_dettaglio`](/dbzero/catalogo/views/vw_articoli_dettaglio)) porta
`obsoleto_dal` (la data, che il form modifica; cancellarla riattiva l'articolo) ed `e_obsoleto`
(ritirato alla data operativa, già calcolato: l'applicazione non confronta date).

> ⚠️ Righe di fattura e righe d'acquisto non hanno ancora la regola: un articolo ritirato ci entra
> come in qualunque altra riga.

---

## Il caso del posto vuoto: magazzini e ubicazioni

Un deposito che chiude e uno scaffale tolto si ritirano con `obsoleto_dal`, ma qui la voce in pensione
**contiene** qualcosa, e tre regole cambiano:

| La regola di tutti | Per un magazzino o un'ubicazione | Perché |
| --- | --- | --- |
| si scrive la data e basta | si ritira solo un posto **vuoto**: saldo zero in ogni posizione, nessun blocco, nessun documento che possa ancora muovere merce lì | la merce rimasta dentro non uscirebbe più |
| la data può essere **futura** | la data va dal giorno dell'ultimo movimento a **oggi** | il saldo zero si controlla quando si scrive la data: con una data futura, quel giorno il posto potrebbe essere di nuovo pieno |
| lo storico continua ad avanzare | non si registra **nessun** movimento, nemmeno per annullare un documento vecchio | «ritirato» vuol dire «vuoto» sempre, non solo il giorno del ritiro |

Chi deve correggere qualcosa di vecchio toglie la data, corregge, e ritira di nuovo a vuoto. I motivi
li elenca [`script.fn_check_magazzino_ritirabile`](/dbzero/script/funzioni/fn_check_magazzino_ritirabile).

Anche la bolla **derivata** da un ordine si ferma, a differenza dell'articolo ritirato: da un posto
vuoto non può uscire niente. Il magazzino predefinito non si ritira: prima se ne nomina un altro.

**Lotto** e **seriale** non si ritirano: il lotto finisce col suo saldo, il seriale col suo stato. Una
data sarebbe una seconda sede dello stesso fatto.

---

## Il caso del canale d'incasso

Un canale d'incasso ([`pagamenti.enti_incasso`](/dbzero/pagamenti/tabelle/enti_incasso)) si ritira come il
posto vuoto: solo quando non ha distinte aperte, e con una data che va dal giorno dell'ultima distinta a **oggi**.
Con una data futura, fra oggi e quel giorno ne nascerebbero altre. I motivi li elenca
[`script.fn_check_ente_incasso_ritirabile`](/dbzero/script/funzioni/fn_check_ente_incasso_ritirabile).

Dopo il ritiro non nasce una distinta nuova e non esce un rimborso. Passa una cosa sola: la distinta che **corregge**
un incasso già registrato, perché eredita il canale e non lo sceglie.

---

## Quando smettere di cablare a mano

Oggi si aggancia **un trigger per relazione**: semplice e leggibile finché i casi sono pochi.
Se un domani i punti da proteggere diventassero **molti** (es. un'aliquota IVA referenziata da
decine di tabelle, per molti cataloghi), conviene passare a un **generatore automatico** dei
trigger, sullo stile del framework che già genera i controlli su `attivo`. Per ora è
**volutamente rinviato**: la funzione-cervello è già la base pronta per quel passo.

---

## Dove è applicato

**La colonna** è su venti tabelle, in sette schemi:

| Schema      | Cataloghi con `obsoleto_dal`                                                           |
| ----------- | -------------------------------------------------------------------------------------- |
| `pratiche`  | `tipi_prestazione`, `template_flussi`                                                  |
| `catalogo`  | `articoli`                                                                             |
| `config`    | `classi_errore`, `codici_errore`, `eventi_dominio`, `registri_giornale`, `tipi_entita`, `tipi_garanzia`, `stradario` (la via soppressa) |
| `dbops`     | `processi`, `presidi`                                                                  |
| `pagamenti` | `vendite_contabili_stati`, `vendite_contabili_righe_stati`; `enti_incasso`: entità, il canale che non si usa più |
| `anagrafiche` | `conti_bancari`, `emittenti_fiscali`, `resellers`: non cataloghi ma entità, il conto che la banca ha chiuso, l'azienda che smette e il reseller che non porta più clienti a un'azienda (il ritiro è della riga del reseller presso quell'azienda) |
| `magazzino` | `magazzini`, `ubicazioni`: entità, il posto che si svuota e chiude |

**Il guard generico** è agganciato su quarantuno relazioni:

| Figlio (istanza)            | FK                    | Padre (catalogo)            | Esenzione                              |
| --------------------------- | --------------------- | --------------------------- | -------------------------------------- |
| `pratiche.pratiche`         | `tipo_prestazione_id` | `pratiche.tipi_prestazione` | —                                      |
| `pratiche.flussi`           | `template_flusso_id`  | `pratiche.template_flussi`  | —                                      |
| `vendite.commesse_attivita` | `articolo_id`         | `catalogo.articoli`         | `sorgente_tipo_id`; solo righe `ONERE` |
| `vendite.listini_kit`       | `articolo_padre_id`   | `catalogo.articoli`         | —                                      |
| `anagrafiche.soggetti_conti_bancari` | `conto_bancario_id` | `anagrafiche.conti_bancari` | — |
| `anagrafiche.soggetti_ruoli_conti_bancari` | `conto_bancario_id` | `anagrafiche.conti_bancari` | — |
| `anagrafiche.emittenti_fiscali_billing_account`, `emittenti_fiscali_utilities`, `categorie_clienti_listini` | `emittente_soggetto_ruolo_id` | `anagrafiche.emittenti_fiscali` (`soggetto_ruolo_id`) | — |
| `vendite.preventivi`, `offerte_commerciali`, `contratti`, `ordini` | `emittente_fiscale_id` | `anagrafiche.emittenti_fiscali` | — |
| `vendite.listini`, `anagrafiche.resellers`, `anagrafiche.fornitori` | `emittente_soggetto_ruolo_id` | `anagrafiche.emittenti_fiscali` (`soggetto_ruolo_id`) | — |
| `vendite.ddt` | `emittente_fiscale_id` | `anagrafiche.emittenti_fiscali` | `sorgente_tipo_id`: la bolla derivata da un documento |
| `magazzino.magazzini` | `emittente_fiscale_id` | `anagrafiche.emittenti_fiscali` | — |
| `anagrafiche.billing_account` | `reseller_id` | `anagrafiche.resellers` | — |
| `magazzino.ubicazioni`, `inventari`, `rettifiche`, `movimenti_attesi` | `magazzino_id` | `magazzino.magazzini` | — |
| `magazzino.trasferimenti`, `eventi_assets` | `magazzino_id_from`, `magazzino_id_to` | `magazzino.magazzini` | — |
| `vendite.ddt` | `magazzino_id`, `magazzino_arrivo_id` | `magazzino.magazzini` | — |
| `vendite.resi` | `magazzino_id` | `magazzino.magazzini` | — |
| `magazzino.ubicazioni` | `parent_id` | `magazzino.ubicazioni` | — |
| `magazzino.movimenti_attesi`, `inventari_righe`, `rettifiche_righe` | `ubicazione_id` | `magazzino.ubicazioni` | — |
| `magazzino.trasferimenti_righe` | `ubicazione_id_da`, `ubicazione_id_a` | `magazzino.ubicazioni` | — |
| `vendite.ddt_righe_prelievi` | `ubicazione_id`, `ubicazione_arrivo_id` | `magazzino.ubicazioni` | — |
| `vendite.resi_righe_rientri` | `ubicazione_id` | `magazzino.ubicazioni` | — |
| `anagrafiche.indirizzi_dettaglio` | `stradario_id` | `config.stradario` | — |
| `anagrafiche.clienti` | `garanzia_tipo` | `config.tipi_garanzia` (`codice_interno`) | — |
| `pagamenti.vendite_contabili` | `ente_incasso_id` | `pagamenti.enti_incasso` | la distinta generata da un ripensamento |

**Il guard a due passi** serve le righe che nominano il padre attraverso un **ponte**:
[`dbops.trgfn_child_requires_non_obsolete_via_ponte`](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_via_ponte),
con lo stesso predicato e lo stesso codice (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`), e il padre letto fuori dalla row
security. Gli argomenti del montaggio dicono la colonna della figlia, il ponte (tabella, chiave unica, colonna verso
il padre) e il padre con la sua data; la grammatica è
[`dbops.fn_trigger_ponte_argomenti`](/dbzero/dbops/funzioni/fn_trigger_ponte_argomenti). Tre montaggi:

| Figlio | Ponte | Padre |
| --- | --- | --- |
| `pagamenti.sepa_mandati` (`soggetto_ruolo_conto_id`) | il legame del ruolo, `soggetti_ruoli_conti_bancari` | `anagrafiche.conti_bancari` |
| `pagamenti.enti_incasso` (`soggetto_ruolo_conto_bancario_id`) | il legame del ruolo, `soggetti_ruoli_conti_bancari` | `anagrafiche.conti_bancari` |
| `anagrafiche.clienti` (`billing_account_id`) | il collegamento del billing account, `emittenti_fiscali_billing_account` | `anagrafiche.emittenti_fiscali` |
 La vista delle candidate
([`anagrafiche.vw_conti_bancari_per_ruolo`](/dbzero/anagrafiche/views/vw_conti_bancari_per_ruolo)) non propone il
conto ritirato: è la sua «tendina» lato database.

**Il motivo `E_ARTICOLO_OBSOLETO`** della check condivisa protegge le righe di preventivi, ordini,
bolle, offerte, contratti, versioni di listino, distinte e promo; su preventivi, ordini, bolle e
contratti con l'esenzione della riga derivata.

> 💡 **Le due colonne non vanno lette insieme**: un catalogo può portare `obsoleto_dal` per
> governare le proprie *viste e selezioni* (è il caso di `config.*` e `dbops.processi`, dove le
> viste di presidio filtrano `obsoleto_dal IS NULL`) senza che nessuno debba essere bloccato
> nella creazione di istanze. Il guard si aggiunge quando esiste una **tabella figlia** che non
> deve più puntare lì.

Il primo uso è sulle pratiche, ed è quello con entrambi i pezzi: i tipi
`PREVENTIVI_IMMEDIATA` e `PREVENTIVI_DIFFERITA` sono **in pensione** — confluiti nel tipo unico
`PREVENTIVI` — senza che sia stato cancellato nulla e senza aver toccato `attivo`; le pratiche
storiche di quei tipi restano valide e avanzano.

---

## In sintesi

| Vuoi…                                           | Fai…                                                                                                                  |
| ----------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| Ritirare una voce dal nuovo, tenendo lo storico | valorizza `obsoleto_dal`                                                                                              |
| Programmare un ritiro futuro                    | `obsoleto_dal` = data futura                                                                                          |
| Rimetterla in uso                               | svuota `obsoleto_dal`                                                                                                 |
| Eliminarla davvero (nessuno la usa)             | è un altro discorso: `attivo` / cancellazione                                                                         |
| Applicare il pattern a un nuovo catalogo        | colonna `obsoleto_dal` + la tendina che chiede `includi_obsoleti = false` + (se c'è un figlio da proteggere) il guard |

---

## Area tecnica — esempi

**Aggiungere la colonna al catalogo** — è l'unico intervento sulla tabella:

```sql
ALTER TABLE <schema>.<catalogo>
  ADD COLUMN IF NOT EXISTS obsoleto_dal date NULL;
```

**Cablaggio reale del guard** — l'uno riga per relazione, con i cinque argomenti del caso
pratiche:

```sql
CREATE TRIGGER trg_pratiche_a10_tipi_prestazione_require_non_obsoleto_ins_upd
  AFTER INSERT OR UPDATE OF tipo_prestazione_id
  ON pratiche.pratiche
  FOR EACH ROW
  EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent(
    'pratiche', 'tipi_prestazione', 'obsoleto_dal', 'tipo_prestazione_id', 'id'
  );
```

**Guard con esenzione** — la riga derivata (con la sorgente) passa all'inserimento; il `WHEN`
limita il controllo alle righe che sono una scelta:

```sql
CREATE TRIGGER trg_commesse_attivita_a10_onere_articolo_non_obsoleto_ins_upd
  AFTER INSERT OR UPDATE OF articolo_id
  ON vendite.commesse_attivita
  FOR EACH ROW
  WHEN (NEW.tipo_movimento::text = 'ONERE')
  EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent(
    'catalogo', 'articoli', 'obsoleto_dal', 'articolo_id', 'id', 'sorgente_tipo_id'
  );
```

**Ritirare una voce / rimetterla in uso** — le due operazioni sui dati, una sola colonna:

```sql
-- ritiro immediato
UPDATE pratiche.tipi_prestazione SET obsoleto_dal = CURRENT_DATE WHERE codice = '<codice>';

-- ritiro programmato
UPDATE pratiche.tipi_prestazione SET obsoleto_dal = DATE '2027-01-01' WHERE codice = '<codice>';

-- ritorno in uso
UPDATE pratiche.tipi_prestazione SET obsoleto_dal = NULL WHERE codice = '<codice>';
```

**Chi ha ancora istanze su una voce in pensione** — la lista delle istanze storiche, che il
ritiro **non** tocca; serve a sapere quante ce ne sono prima di decidere:

```sql
SELECT p.tipo_prestazione_id, t.codice, t.obsoleto_dal, count(*) AS pratiche
FROM pratiche.pratiche p
JOIN pratiche.tipi_prestazione t ON t.id = p.tipo_prestazione_id
WHERE t.obsoleto_dal IS NOT NULL AND t.obsoleto_dal <= CURRENT_DATE
GROUP BY 1, 2, 3
ORDER BY pratiche DESC;
```

---

{% include-markdown "signature-core.md" %}
