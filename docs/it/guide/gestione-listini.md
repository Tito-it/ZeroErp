# Guida — Gestione Listini e Pricing

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> **Destinatari**: analisti funzionali, sviluppatori backend/frontend, DBA
>
> **Vedi anche** — schemi DB:
>
> * [vendite.listini](/dbzero/vendite/tabelle/listini) / [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) / [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe)
> * [vendite.listini_kit](/dbzero/vendite/manual/listini_kit) — il kit sul listino, con la sua periodicità
> * [anagrafiche.categorie_clienti](/dbzero/anagrafiche/tabelle/categorie_clienti) + [categorie_clienti_listini](/dbzero/anagrafiche/tabelle/categorie_clienti_listini)
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) + [contratti_righe](/dbzero/vendite/tabelle/contratti_righe) + [contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities)
> * [vendite.promo_articoli](/dbzero/vendite/tabelle/promo_articoli)
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) (BoM versionata immutabile)
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2)
> * [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/manual/fn_listino_periodicita_articolo) — la periodicità di un articolo sul listino, kit compresi
> * [vendite.fn_articolo_quota_fissa_a_canone](/dbzero/vendite/manual/fn_articolo_quota_fissa_a_canone) — quando una voce è una quota fissa a canone
>
> **Vedi anche** — API e service backend:
>
> * [PricingService (backend)](/backend/vendite/manual/pricing_service)
> * [API Pricing (resolver + limiti L2)](/backend/vendite/manual/api_pricing)
> * [API Approvazioni prezzo (workflow L3)](/backend/vendite/manual/api_approvazioni_prezzo)
> * [API Preventivi](/backend/vendite/manual/api_preventivi) (con flag `richiesta_approvazione` per L3)
> * [API Contratti](/backend/vendite/manual/api_contratti) / [API Promo articoli](/backend/vendite/manual/api_promo_articoli) / [API Matrice categorie/listini](/backend/anagrafiche/manual/api_categorie_clienti_listini)
>
> **Vedi anche** — guide correlate:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — **le regole comuni a tutti i documenti**: nascita, cambio di stato, permesso sul passaggio, emissione, annullo
> * [La distinta dei kit](/guide/distinta-dei-kit) — la struttura di un kit, e come si cambia
> * [Le unità di misura](/guide/unita-di-misura) — l'unità di un prezzo, che si converte per tutto il periodo della versione
> * [Gestione Preventivi](/guide/gestione-preventivi) — dove il prezzo viene sovrascritto (L1/L2/L3)
> * [Gestione Commesse](/guide/gestione-commesse) — dove lo snapshot pricing vive
> * [Fatturazione](/guide/fatturazione) — la propagazione dello snapshot alle righe fatturabili
> * [Modello pre-v5 (archivio)](archive/gestione-listini-pre-v5.md) — la versione precedente, per riferimento storico

---

## 1. Cosa risponde il sistema pricing

> *"Quanto costa questo articolo, per questo cliente, in questa data, per questa utility?"*

Il sistema pricing v5 risponde deterministicamente attraverso **3 stadi** valutati in sequenza:

1. **STADIO 0 — PROMO**: esiste una promozione temporanea attiva su quella coppia (articolo, uom)? Se sì, vince.
2. **STADIO 1 — CONTRATTO**: il cliente ha un contratto individuale attivo? Se sì, il prezzo viene dal contratto: dalle sue eccezioni di riga, altrimenti dal suo listino (§2.4).
3. **STADIO 2 — CATEGORIA**: in assenza di contratto, il cliente ha una categoria commerciale? Se sì, la matrice categoria→listino determina il prezzo base.

Non ci sono tie-break: la struttura dati **garantisce** che ogni stadio produca al massimo una risposta.

---

## 2. Le entità in gioco

### 2.1 Listino

È un **contenitore di prezzi** identificato dalla combinazione:

* `utility_id` — il servizio (Gas, Energia, Idrico, "Base" per commercio)
* `tipologia_id` — la categoria di voce (CONSUMO, QUOTA_FISSA, IMPOSTA, ONERE_SISTEMA, PRODOTTI, SERVIZI)
* `emittente_soggetto_ruolo_id` — chi emette la fattura (dimensione interna)

**Un solo listino** per ogni quadrupla (utility, tipologia, emittente, codice). Non esistono "listini derivati": le variazioni commerciali vivono altrove.

Un listino contiene:

* **Versioni** (`listini_versioni`) — periodi di prezzi. Una versione nasce in bozza e si attiva; da lì in avanti le sue date dicono se è futura, in vigore o finita. Per ogni data al più una versione attivata per listino (vincolo `EXCLUDE`).
* **Righe** (`listini_righe`) — per ogni versione: (articolo, uom) → prezzo. Forma pura, senza dimensioni di scope.
  Una voce a canone porta anche la **periodicità** (mensile … annuale):
  * su una voce di tipologia **quota fissa** è il ritmo con cui **ogni contratto** del listino la
    paga, da sé, senza bisogno di una riga (salvo un'eccezione che la cambia o la toglie);
  * sulle altre voci è la periodicità che il contratto (o l'offerta) **propone** quando il cliente
    la prende con un'adesione. Può sceglierne un'altra: il prezzo della voce si converte al periodo
    della riga ([Gestione contratti §4-bis.3](/guide/gestione-contratti#4-bis3-il-canone)).

  Una **quota fissa a canone** (tipologia di quota fissa, che si eroga a canone) deve avere la
  periodicità: senza, la versione non si attiva (sotto), e dopo l'attivazione la riga non si tocca
  più (sotto, «Che cosa si cambia in ogni stato»), quindi non la perde. Resta una strada sola per una quota senza periodicità su una
  versione in uso: il catalogo che cambia dopo l'attivazione (la tipologia dell'articolo, o la sua
  erogazione). Allora la quota non si addebita, e i contratti del listino compaiono nel Backlog
  come anomalia. Come il contratto addebita, lo spiega la
  [guida dei contratti §4-bis](/guide/gestione-contratti#4-bis-come-il-contratto-si-addebita-una-tantum-e-canoni).
* **Kit** (`listini_kit`) — un kit sul listino **non ha una riga** in `listini_righe`: il suo prezzo
  è la somma dei prezzi dei suoi componenti (§5.2). Quello che del kit non è un prezzo ha una riga
  sua, una per versione e kit: oggi la **periodicità**, con lo stesso significato di quella di una
  riga (il ritmo di una quota fissa, o la proposta all'adesione). Si scrive solo in bozza e solo per
  un articolo composito (`E_LISTINO_KIT_NON_COMPOSITO`). Nel form si imposta dalla riga del kit,
  «Periodicità del kit».

  La periodicità di un articolo sul listino, kit o no, la dice una funzione sola,
  [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/manual/fn_listino_periodicita_articolo):
  la leggono l'addebito dei contratti, il default della riga a canone e l'anteprima delle righe.

⭐ **Come finisce un listino.** Dipende dalla sua **storia**: un listino ha storia se ha
almeno una versione che è stata attivata (in vigore, futura o finita); una bozza
non conta ([vendite.fn_listino_ha_storia](/dbzero/vendite/funzioni/fn_listino_ha_storia)).

* **Senza storia** (nessuna versione, o solo bozze) si spegne con l'interruttore «Attivo».
* **Con storia** non si spegne: ha dato prezzi ai documenti, e quei prezzi devono restare
  riproducibili. Si chiude mettendo la **fine validità** alla versione in vigore: dal
  giorno dopo la versione è finita. Chi prova a spegnerlo riceve
  `E_LISTINO_CON_STORIA_NON_SPEGNIBILE`, con questo rimedio.

⭐ **In che stato è una versione.** Lo dicono la bozza e le date, e l'operatore vede uno di quattro stati
([vendite.fn_listino_versione_stato_visibile](/dbzero/vendite/funzioni/fn_listino_versione_stato_visibile)):

| Stato | Quando |
| --- | --- |
| in bozza | si prepara: i suoi prezzi non sono in uso, qualunque siano le sue date |
| futura | attivata, comincia dopo oggi |
| in vigore | attivata, e oggi è dentro il suo periodo |
| finita | attivata, e la sua fine è prima di oggi |

Una versione è finita dal giorno dopo la sua fine, secondo il giorno dell'azienda, senza aspettare nessun
processo.

⭐ **Riaprire una versione finita.** Si può solo con l'**ultima** del listino: con «Prolunga» si sposta la fine da
oggi in avanti, o la si toglie. La versione torna in vigore, e i suoi prezzi valgono anche per i giorni fra la
vecchia fine e oggi. Per esempio, una versione finita il 15 dicembre si può prolungare finché nessun'altra versione
attivata comincia dopo. Una bozza già preparata non conta come successiva, una versione futura sì.

* Con una versione successiva, quella finita è **ferma**: non cambia più niente, nemmeno la fine
  (`E_LISTINO_VERSIONE_NON_CHIUDIBILE`). Per prezzi diversi si fa una versione nuova.
* Prima di riaprire si ricontrollano le righe. Mentre la versione era finita un suo articolo può essere cambiato, per
  esempio nella tipologia, e non poter più stare nel listino: la riapertura si ferma
  (`E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA`), e il rimedio è una versione nuova senza quell'articolo. Un
  articolo ritirato non la ferma. Si ricontrollano anche le [unità di misura](/guide/unita-di-misura) dei prezzi.

⭐ **Il documento dietro lo stato** segue il [modello del documento di vendita](/guide/modello-documento-di-vendita):
gli stati sono un vocabolario ([config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni)),
i passaggi una matrice ([config.transizioni_stati_listino_versioni](/dbzero/config/tabelle/transizioni_stati_listino_versioni)),
e lo stato del documento lo cambiano solo operazioni del database.

* **Attiva** ([vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino)), con
  l'azione `attiva_listino`: la versione deve essere accesa, avere almeno un prezzo (una riga, o un
  composito con un prezzo bundle che valga in un giorno della versione) e dare la periodicità a ogni quota fissa a canone, riga o kit
  (`E_LISTINO_VERSIONE_QUOTA_FISSA_SENZA_PERIODICITA`, sul campo; i motivi li dice
  [script.fn_check_versione_listino_attivabile](/dbzero/script/funzioni/fn_check_versione_listino_attivabile)).
  La bozza resta libera di essere incompleta. Le versioni precedenti non ancora finite che si sovrappongono si chiudono il giorno
  prima della decorrenza nuova, nella stessa operazione. Una già finita non si accorcia: se tocca la decorrenza
  nuova, l'attivazione si ferma (`E_VENDITE_LISTINO_VERSIONE_OVERLAP`). Una bozza la cui fine è già passata si può attivare, ma nasce finita: il
  dialogo lo avverte e chiede una conferma in più. Il dialogo mostra anche le versioni che si chiudono, dallo stesso
  lettore ([vendite.fn_versioni_listino_da_chiudere](/dbzero/vendite/funzioni/fn_versioni_listino_da_chiudere)).
* **La scadenza**: quando la fine validità passa, la versione è finita da sola, dal giorno dopo. Non c'è un
  passaggio di stato né un lavoro automatico che la chiude.

⭐ **Una versione nuova cambia i prezzi dei contratti.** Un contratto segue il suo listino: dal primo periodo che
comincia con la versione nuova paga i prezzi nuovi, le quote fisse nuove, e smette di pagare quelle tolte. Fanno
eccezione i contratti a **prezzi bloccati**
([Gestione contratti §4.2](/guide/gestione-contratti#42-il-contratto-segue-il-listino-salvo-i-prezzi-bloccati)).

* Se il listino finisce, o fra due versioni resta un vuoto, i contratti che lo seguono restano **senza prezzi** per quei
  giorni: i canoni si fermano, si vedono nel Backlog, e ripartono quando una versione copre il vuoto. Quanti contratti
  riguarda una fine, e da quale giorno, lo dice
  [vendite.fn_listino_contratti_senza_prezzi](/dbzero/vendite/funzioni/fn_listino_contratti_senza_prezzi).
* Un listino in scadenza resta segnalato finché la versione successiva non è **attivata**: una bozza non dà prezzi.

Che cosa si cambia in ogni stato: in **bozza** tutto (righe, prezzi dei componenti, periodicità dei
kit, variazione percentuale), e la versione si può eliminare; di una versione **in vigore o futura** solo la
fine validità, e nessuna riga (`E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA`); di una **finita** nessuna riga
(`E_RIGA_LISTINO_VERSIONE_CHIUSA`), e la fine solo se è l'ultima del listino. Fuori dalla
bozza i prezzi dei componenti di un kit si consultano: si aprono in sola lettura, col motivo. Una
versione nasce sempre in bozza.

I prezzi dei componenti di un kit sono quelli **del periodo della versione**, non di un giorno: se nel
periodo un legame della distinta si chiude e ne comincia un altro, il componente compare due volte, ognuna
col periodo del suo legame e il suo prezzo. Il prezzo di un componente porta il periodo del **legame**, non quello
della versione: quando la versione finisce, si accorcia o si prolunga, il kit la segue come un articolo semplice. Per cambiare i prezzi di una versione in uso si crea una versione nuova
(anche clonandola) e la si attiva.

**L'eccezione: la rettifica.** Un prezzo sbagliato di una riga del listino **in vigore oggi**, che
nessun documento ha ancora usato, si corregge senza fare una versione nuova: col verbo
[vendite.fn_rettifica_riga_listino](/dbzero/vendite/manual/fn_rettifica_riga_listino), che cambia il
solo prezzo, chiede il motivo e ne lascia la traccia nella riga. È l'unica scrittura di una riga fuori
dalla bozza; quando non si può (in bozza, versione finita o futura, riga già usata) lo dice il
motivo del pulsante. Ogni pulsante della versione e delle righe si accende dal motivo che il database
mette nelle due superfici delle azioni
([versione](/dbzero/vendite/manual/vw_listini_versioni_azioni),
[righe](/dbzero/vendite/manual/vw_listini_righe_azioni)).
Il clone ([vendite.fn_clona_versione_listino](/dbzero/vendite/manual/fn_clona_versione_listino)) copia
righe con la loro periodicità, componenti e kit; l'eliminazione di una bozza
([vendite.fn_elimina_versione_listino](/dbzero/vendite/manual/fn_elimina_versione_listino)) li porta via
tutti.

### 2.2 Categoria cliente

Rappresenta la **politica commerciale trasversale** (STANDARD, BASE, SILVER, GOLD, PLATINUM).

Caratteristiche:

* ogni `billing_account` ha esattamente una `categoria_cliente_id` (default STANDARD)
* la categoria decide se il cliente **partecipa alle promo** (flag `partecipa_promo`)
* la categoria indirizza al listino corretto via la **matrice**

### 2.3 Matrice categoria → listino

Tabella `anagrafiche.categorie_clienti_listini`. Per ogni quadrupla:

```text
(categoria_cliente, utility, emittente, classe_utenza opz.) → listino + variazione opz.
```

La variazione è opzionale (`tipo_variazione` + `valore_variazione`, coppia coerente):

* `PERCENTUALE` — firmata (negativo = sconto, positivo = maggiorazione)
* `VALORE_FISSO` — firmato
* Nessuna variazione → prezzo base del listino tal quale

`classe_utenza_id` è opzionale: la ricerca prova prima il match esatto poi il fallback a NULL (dimensione pricing per utility con gradazione, es. DOM-BTA su energia).

Vincolo `EXCLUDE`: non possono esistere due righe attive sovrapposte per la stessa quadrupla → il resolver STADIO 2 non ha ambiguità.

### 2.4 Contratto

È l'**accordo individuale** tra cliente ed emittente: un listino di partenza (facoltativo), una
variazione globale (facoltativa) e le **eccezioni** di riga — un prezzo del cliente (OVERRIDE), un
articolo tolto (ESCLUSIONE), uno fuori listino (AGGIUNTA), uno del listino che il cliente prende
(ADESIONE). Senza listino tutte le righe sono AGGIUNTA. Le vecchie modalità A/B/C non esistono più:
la forma del contratto si legge dai dati (vedi la
[guida dei contratti §1.1](/guide/gestione-contratti#11-il-modello-unificato-post-refactor-maggio-2026)).

### 2.5 Promo

Tabella `vendite.promo_articoli`. È un **overlay temporale** indipendente:

* (articolo, uom, validità) → tipo e valore variazione
* batte qualsiasi altro stadio se il cliente appartiene a una categoria con `partecipa_promo = true`
* ammette `PREZZO_FISSO` (prezzo assoluto sostitutivo) — vietato negli altri stadi
* non si crea su un articolo **solo componente**: un articolo che si vende solo dentro un kit non
  ha un prezzo suo, e dentro un kit le promo non si applicano. Il kit invece la promo la può
  avere: la riceve quando il contratto gli dà un prezzo suo. Nella ricerca dell'articolo della
  promo un solo componente compare in grigio, col motivo, e non si sceglie

---

## 3. Resolver — i 3 stadi in dettaglio

La funzione `vendite.fn_resolve_prezzo_listino_v2` riceve:

* articolo, uom, data, billing_account
* utility, emittente (derivato dal JWT dell'operatore, 1-a-1)
* classe_utenza (opzionale, derivata da contratto o istanza)

### STADIO 0 — Promo overlay

```text
Esiste riga in promo_articoli (articolo, uom, data) attiva?
  E la categoria del BA ha partecipa_promo = true?
    → SÌ: prezzo_base = STADIO 1/2, applica variazione promo → STOP
           origine = PROMO
    → NO: vai allo STADIO 1
```

### STADIO 1 — Contratto

```text
Esiste contratto ATTIVO per (ba, utility, data)?
  → SÌ:
      Il contratto ha un'eccezione accesa per l'articolo?
        → OVERRIDE:   prezzo = quello della riga; origine = CONTRATTO_OVERRIDE
        → AGGIUNTA:   prezzo = quello della riga; origine = CONTRATTO_AGGIUNTA
                      (un articolo che il listino del contratto non porta)
        → ESCLUSIONE: ERRORE E_ARTICOLO_ESCLUSO_DA_CONTRATTO
        → ADESIONE, o nessuna eccezione:
             se il contratto ha un listino:
               versione = quella fissata (prezzi bloccati), o quella in vigore alla data
               prezzo_base = riga listino
               applica variazione_globale se presente
               origine = CONTRATTO_LISTINO
             altrimenti:
               ERRORE E_ARTICOLO_NON_NEGOZIATO_SU_CONTRATTO_C
  → NO: vai allo STADIO 2
```

L'eccezione si cerca per articolo: l'unità di misura chiesta non conta. L'ADESIONE non ha un prezzo suo, perché il
cliente prende l'articolo al prezzo del listino.

### STADIO 2 — Categoria cliente

```text
BA ha categoria_cliente_id (sempre sì: default STANDARD)?
  → SÌ:
      Cerca in matrice (categoria, utility, emittente, data):
        - prima: classe_utenza_id = <derivato>
        - fallback: classe_utenza_id IS NULL
      Se nessun match: ERRORE E_CATEGORIA_LISTINO_NON_MAPPATA
      Altrimenti:
        prezzo_base = riga listino
        applica variazione matrice se presente
        origine = CATEGORIA
```

### Quando chi chiede sa già la versione, o il contratto

Di norma il resolver cerca da sé il contratto. Ci sono due strade per chi ha già la risposta; sono alternative, e indicarle
insieme è un errore.

* **La versione di listino** (l'anteprima delle righe di un contratto o di un'offerta). Il contratto non si cerca: niente
  eccezioni e niente variazione globale. Una versione in bozza è un errore (`E_PREZZO_LISTINO_VERSIONE_BOZZA`). Se
  l'articolo non è in quella versione, il calcolo passa allo STADIO 2: lo dice l'origine, che diventa `CATEGORIA`.
* **Il contratto** (ciò che un contratto addebita). Si usa quello indicato, in qualunque stato, purché sia dello stesso
  billing account. Il prezzo del listino si converte alla periodicità della sua adesione a canone. Un articolo che il suo
  listino non ha è un errore, senza passare alla categoria.

### Output

Il resolver ritorna sempre:

* `prezzo` (persistito su `commesse_attivita.prezzo_snapshot`) e `prezzo_base_snapshot`
* `origine_prezzo` ∈ `{PROMO, CONTRATTO_OVERRIDE, CONTRATTO_AGGIUNTA, CONTRATTO_LISTINO, LISTINO_BUNDLE, CATEGORIA}`: sono le sei che il resolver rende. `MANUALE` e `COMPONENTI` non vengono da lui: le scrive chi mette un prezzo a mano, o la somma dei componenti di un kit
* `tipo_variazione_applicata` ∈ `{PERCENTUALE, VALORE_FISSO, PREZZO_FISSO, NESSUNA}`, `valore_variazione_applicata`
* FK popolate del caso: `listino_versione_id` + `listino_riga_id`, `contratto_id`, `promo_id`, `categoria_cliente_id_snapshot`, `classe_utenza_id_snapshot`

Su ogni riga `vendite.commesse_attivita` vengono persistite **8 nuove dimensioni snapshot v5** (`prezzo_base_snapshot`, `origine_prezzo`, `tipo_variazione_applicata`, `valore_variazione_applicata`, `promo_id`, `contratto_id`, `categoria_cliente_id_snapshot`, `classe_utenza_id_snapshot`), che si aggiungono ai campi pricing già presenti nel modello operativo (`prezzo_snapshot`, `prezzo_bloccato`, `listino_versione_id`, `listino_riga_id`, `pricing_mode`, `prezzo_da_riallineare`). Il ciclo di vita di questi ultimi è descritto nel §7.

Le stesse 8 dimensioni sono propagate su `vendite.attivita_fatturabili` all'emissione, preservando la tracciabilità fino alle righe fattura.

---

## 4. Convenzione segno delle variazioni

Le variazioni di tipo `PERCENTUALE` e `VALORE_FISSO` sono **firmate**:

| Valore                 | Effetto                                         |
| ---------------------- | ----------------------------------------------- |
| **Negativo** (es. -10) | Sconto (10%  di riduzione o -10€ di correzione) |
| **Positivo** (es. +5)  | Maggiorazione                                   |
| **Zero**               | Nessuno: il backend lo rifiuta (no-op inutile)  |

`PREZZO_FISSO` (ammesso solo in promo) è un prezzo assoluto che **sostituisce** il prezzo base. Il backend lo vuole da zero in su.

⚠️ Il no allo zero e il prezzo fisso da zero in su sono regole del **backend**: il database chiede solo un numero finito. Nemmeno
il prezzo che esce dal calcolo ha un limite nel resolver: uno sconto più grande del prezzo dà un prezzo negativo.

Formule applicate dal resolver:

```text
PERCENTUALE:  prezzo_finale = prezzo_base × (1 + valore / 100)
VALORE_FISSO: prezzo_finale = prezzo_base + valore
PREZZO_FISSO: prezzo_finale = valore
```

---

## 5. Articoli, tipologia e BoM

### 5.1 Tipologia articolo

Ogni articolo ha `listino_tipologia_id` (FK a `config.listini_tipologie`). Un articolo può essere inserito solo in listini con la **stessa tipologia** (lo dice la check per tipo di riga `script.fn_check_articolo_riga`, che il guard `trg_listini_righe_a10_guard_articolo_ammesso_ins_upd` solleva; dal 2026-10-13 anche: niente articoli «solo componente», e un kit entra coi suoi componenti).

Nella ricerca dell'articolo di una riga di versione trovi prima gli articoli che la versione
può usare; gli altri compaiono in grigio, col motivo sotto, e non si scelgono. Un **kit**
compare col suo avviso («entra come bundle») ma si sceglie: apre i prezzi dei suoi componenti.
Anche il componente di una distinta si cerca così: un componente con un'IVA diversa da quella
del kit, o il kit stesso, compaiono in grigio col motivo.

Esempi:

* articolo di tipologia `PRODOTTI` → inseribile solo in listini PRODOTTI
* articolo di tipologia `CONSUMO` (voce utility) → solo in listini CONSUMO per quella utility

### 5.2 Distinta base (BoM) — componenti di un kit

Un articolo composito (`is_composito = true`) ha una distinta base in `articoli_componenti`. Dal modello unificato del 2026-05-13 **ogni articolo composito è CASO A**: ogni componente attivo della distinta diventa una **riga negoziabile a se' stante** dentro il documento sorgente — vedi §5.2.1 sotto — e il prezzo del kit è la somma dei componenti. Al push, la pipeline espande l'articolo composito in N righe `commesse_attivita` separate. CASO B resta il nome dell'articolo **non** composito, con il suo prezzo unico.

**Una distinta contiene solo articoli semplici**, con la stessa IVA del kit: che cosa un kit ammette lo dice la guida [La distinta dei kit](/guide/distinta-dei-kit#3-che-cosa-un-kit-ammette).

**Come si vede il componente in fattura** è un'altra scelta della distinta, per singolo componente: l'**esposizione in fattura**. Non cambia né il prezzo né le righe del documento, solo cosa legge il cliente:

| Esposizione | Cosa vede il cliente in fattura |
| --- | --- |
| **Nascosto** (il default) | solo il kit: il componente non compare, il suo valore è nel prezzo del kit |
| **Descrittivo** | il componente come riga sotto il kit, **senza prezzo**: il suo valore è nel prezzo del kit |
| **Valorizzato** | il componente come riga sotto il kit **con il suo prezzo e il suo importo**, fuori dal prezzo del kit |

Il totale della fattura è lo stesso nei tre casi. Le regole complete sono nella [guida fatturazione](/guide/fatturazione) (§ *Come si espone un kit*). Fino al 2026-10-01 la scelta era un sì/no («esposto in fattura»: no = nascosto, sì = descrittivo), e fino al 2026-05-13 quel flag decideva anche CASO A / CASO B.

Logica completa in [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2),
che è **bundle-aware** tramite `p_articolo_padre_contesto`: il vecchio
`fn_resolve_prezzo_composito` è stato ritirato e il resolver canonico è uno solo
(cfr. `dev/work-done/2026/brief-db-drop-fn-resolve-prezzo-composito.md`).

Il kit che un contratto **non negozia** (una quota fissa del listino, un'adesione) non ha
componenti sul documento: componenti e prezzi li prende dal listino del contratto, alla data del
pezzo addebitato, da
[vendite.fn_contratto_kit_componenti](/dbzero/vendite/manual/fn_contratto_kit_componenti). Il prezzo
di ogni componente lo dice il resolver nel contesto del kit, e il prezzo del kit è la loro somma.
Vedi la [guida dei contratti §4-bis](/guide/gestione-contratti#4-bis-come-il-contratto-si-addebita-una-tantum-e-canoni).

#### 5.2.1 Componenti CASO A nel ciclo preventivo → commessa

> **Decisione di dominio 2026-05-11**: il prezzo della riga padre di un
> composito CASO A non e' negoziabile direttamente — e' un valore
> derivato dalla somma dei componenti. Ogni componente esposto vive
> come riga propria, con prezzo proprio risolto dal resolver e
> override manuale ammesso (L1).

**Razionale.** Prima del 2026-05-11 la riga preventivo di un composito
CASO A salvava un `prezzo_unitario` sul padre che pero' veniva
**ignorato silenziosamente al push**: il resolver risolveva N prezzi
per i componenti dal listino e quelli finivano in fattura. Cliente
vedeva X nel preventivo e Y nella fattura. Inoltre, se anche solo un
componente non aveva mappa listino, il push esplodeva **dopo** che
l'utente aveva accettato il preventivo. Bug logico del modello:
asimmetria fra preventivo (prezzo manuale ammesso sul padre) e push
(prezzo manuale ignorato, resolver obbligatorio per ogni componente).

**Modello nuovo**: per ogni documento sorgente che genera commesse
(preventivi, ordini, contratti, DDT, attivita consumi) esiste una
tabella `<sorgente>_righe_componenti` parallela a `<sorgente>_righe`.
Quando l'operatore inserisce una riga su articolo composito CASO A:

1. Il backend chiama `fn_<sorgente>_riga_componenti_init` che invoca
   il resolver e popola un record per ogni componente attivo della distinta, con
   `prezzo_unitario` = prezzo suggerito + `origine_prezzo` (una delle origini
   del resolver — vedi §3).
2. Se il resolver fallisce su un componente (es. listino mancante),
   il componente viene comunque creato con `prezzo_unitario = 0` e
   `origine_prezzo = 'MANUALE'`. L'UI mostra un warning e l'operatore
   digita il prezzo a mano (richiede L1, vedi §6).
3. Il `prezzo_unitario` della riga padre e' **readonly** lato UI e
   ricalcolato automaticamente da un trigger DB a ogni modifica dei
   componenti, contando solo quelli attivi
   ([script.fn_ricalcola_prezzo_padre_da_componenti](/dbzero/script/funzioni/fn_ricalcola_prezzo_padre_da_componenti)):
   * tutti i componenti hanno un prezzo → la somma di prezzo del
     componente per coefficiente;
   * anche un solo componente è senza prezzo (succede sul DDT, dove un
     kit può viaggiare senza vendersi) → il prezzo del kit è **vuoto**,
     non la somma degli altri: un prezzo parziale sarebbe sbagliato;
   * nessun componente attivo → zero.

   Con il prezzo il trigger scrive anche la **provenienza**: origine
   `COMPONENTI` (il prezzo sta su ciascun componente) e nessun listino.
   Quando il prezzo è vuoto, l'origine resta vuota anche lei.
4. Al push commessa, il `BoMComponentExpander` legge direttamente i
   prezzi gia' fissati su `<sorgente>_righe_componenti` — **senza
   ri-chiamare il resolver**. Snapshot pricing immutabile
   post-accettazione, simmetrico al pattern `prezzo_bloccato`.

**Componenti vs riga padre**: la riga padre composita CASO A esiste
sul documento sorgente come "ricetta" + totale calcolato. I componenti
vivono nella tabella parallela. Ogni componente, qualunque sia la sua
esposizione in fattura, genera 1 riga `commesse_attivita` con `articolo_id = componente_id`,
`quantita = quantita_componente × quantita_padre`, `prezzo_unitario =
quello fissato sul componente preventivo`. La riga cita come provenienza la riga del kit, ma
non è quella riga (l'articolo è diverso): prende il **nome del suo articolo**, non la
descrizione della riga del kit, e non ne eredita le note di riga. Il nome e le note della riga
del kit vanno sulla testa del kit in fattura: il pezzo li porta fin lì
([Le righe del documento](/guide/righe-del-documento), §4 e §5).

**Cascade quantita padre**: se l'operatore cambia la `quantita` della
riga padre, un trigger DB propaga il ricalcolo della `quantita` di
tutti i componenti come `coeff_qta_snapshot × quantita_padre`. Il
prezzo unitario dei componenti resta invariato.

**Cosa entra nella tabella componenti**: tutti i componenti attivi e
validi della distinta, anche quelli che in fattura resteranno nascosti.
(Fino al 2026-05-13 ne restavano fuori i componenti col flag
`esposto_in_fattura = FALSE`, che contribuivano al prezzo solo via
fallback "somma componenti" del resolver: il modello unificato li ha
portati dentro, e l'esposizione è diventata una regola di sola
presentazione.)

**Workflow L1/L2/L3 sui componenti**: vedi §6.2.

### 5.3 Immutabilità della BoM — pattern "chiudi + nuova versione"

La distinta è una storia: un legame non si corregge, si chiude e se ne inserisce uno nuovo dal giorno dopo. I
campi fermi, le regole della data di chiusura e il form stanno nella guida
[La distinta dei kit](/guide/distinta-dei-kit#4-la-distinta-e-una-storia).

**Perché conta per i prezzi**: le commesse e le fatture che hanno già usato una distinta restano ancorate alla
struttura del momento, e lo snapshot `prezzo_bloccato` sulle righe commessa preserva il calcolo fatto all'epoca.

**I prezzi bundle seguono il legame.** Un prezzo di un componente nel contesto del kit
(`vendite.listini_righe_componenti`) sta dentro il periodo del suo legame. Chiudere il legame chiude i prezzi che
vanno oltre la fine, anche nelle versioni già finite, e toglie quelli delle bozze che cominciano dopo: la chiusura si
conferma, e servono i permessi sul catalogo e sui listini. Allungare il legame allunga i suoi prezzi, da sé
([La distinta dei kit §4.3](/guide/distinta-dei-kit#43-un-legame-coi-suoi-prezzi)).

---

## 6. Autorizzazioni override prezzo (L1)

Nel preventivo, il prezzo suggerito dal resolver può essere **sovrascritto manualmente** dall'operatore. L1 è attivo:

* Senza prezzo nel payload → il prezzo lo dà il resolver, con la sua provenienza
  (origine, versione e riga di listino) nelle colonne della riga
* Con il prezzo **e** la provenienza ricevuta dall'endpoint di pricing (il form la rimanda
  finché l'operatore non tocca il prezzo) → il service rilancia il resolver: se prezzo e
  provenienza coincidono con quello che il listino dà adesso, la riga è da listino; se no
  `E_PRICING_PROVENIENZA_SUPERATA` (409) e non salva
* Con un prezzo senza provenienza → è un prezzo a mano: il service verifica l'azione
  processo `prezzo_override_manuale`
  * Autorizzato: salva con origine `MANUALE`
  * Non autorizzato: `E_PREZZO_OVERRIDE_NON_AUTORIZZATO` (403)

Un prezzo uguale a quello del listino ma scritto a mano resta `MANUALE`: la provenienza la
dichiara chi precompila, non la deduce il confronto fra i prezzi. Vale per i cinque
documenti (preventivo, offerta, contratto, ordine, DDT). Un prezzo cambiato dopo fa decadere
la provenienza a `MANUALE` (lo fa il DB).

Il badge UI mostra l'origine del prezzo (`PROMO` / `CONTRATTO_OVERRIDE` /
`CONTRATTO_AGGIUNTA` / `CONTRATTO_LISTINO` / `CATEGORIA` / `LISTINO_BUNDLE` / `MANUALE` /
`COMPONENTI`, elenco unico in `vendite.fn_origine_prezzo_ammessa`) e il delta eventuale.
Ogni origine che il resolver rende sta in quell'elenco: una riga che la copia dal resolver
passa il controllo della provenienza, qualunque sia il documento.

L2 (limite sconto/maggiorazione %) è attivo: vedi `VENDITE_MAX_SCONTO_PCT` / `VENDITE_MAX_MAGGIORAZIONE_PCT` in `config.parameters` e l'endpoint diagnostico `GET /vendite/pricing/limiti-utente/`. I due limiti sono soglie di autorizzazione: i loro override, anche quello personale, li imposta solo un super admin.

### 6.1 L1/L2/L3 sui componenti BoM CASO A

> **Eccezione al §6**: su articoli compositi CASO A (vedi §5.2.1)
> l'override L1 si applica **sui singoli componenti**, non sul
> prezzo padre. Il prezzo padre e' un valore calcolato readonly. Solo
> i componenti sono righe negoziabili.

Stesso flusso L1 della riga normale, applicato alla riga componente:

* Se `prezzo_unitario` del componente = suggerito dal resolver → passa
* Se diverso → service verifica `prezzo_override_manuale`
  * Autorizzato: salva con `origine_prezzo = 'MANUALE'`, traccia in
    `prezzo_resolver_context` JSONB il suggerito originale + delta
  * Non autorizzato: `E_PREZZO_OVERRIDE_NON_AUTORIZZATO` (403)

**Listino mancante sul componente**: caso speciale del L1. Quando il
resolver fallisce su un componente al popolamento iniziale (es.
`E_CATEGORIA_LISTINO_NON_MAPPATA`), il componente viene creato con
`prezzo_unitario = 0`, `origine_prezzo = 'MANUALE'`,
`prezzo_resolver_context.error = '<codice_errore>'`. L'UI mostra
warning inline "listino mancante" e l'operatore digita il prezzo a
mano. Se ha `prezzo_override_manuale` passa, altrimenti errore L1
classico (e deve far aggiungere il listino prima di proseguire).

**L2 sui componenti**: stessi parametri di sistema della riga padre
(`VENDITE_MAX_SCONTO_PCT`, `VENDITE_MAX_MAGGIORAZIONE_PCT`). Il delta %
e' calcolato componente per componente vs il suo suggerito.

**L3 sui componenti**: workflow approvazione PENDING/APPROVED/REJECTED
opera anche su `<sorgente>_righe_componenti.stato_approvazione_prezzo`.
Dal 2026-09-24 un solo componente attivo PENDING o REJECTED blocca
l'uscita dalla bozza e l'accettazione del documento sorgente (es.
preventivo → EMESSO e → ACCETTATO): lo decide
[`script.fn_check_prezzi_autorizzati`](/dbzero/script/funzioni/fn_check_prezzi_autorizzati),
chiesto dal guard di transizione di ogni documento.

Un componente PENDING non si modifica (`E_COMPONENTE_PREZZO_PENDENTE`),
come la riga padre in attesa. Il guard è uno solo per righe e componenti di
tutti i documenti,
[script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending):
in attesa passano l'esito, la pratica e i metadati, e ogni altra colonna è ferma,
provenienza del prezzo compresa (versione e riga di listino, contesto del
resolver). Una colonna nuova nasce ferma.

### 6.2 L3 — Workflow approvazione out-of-policy

Quando l'operatore richiede un prezzo che viola i limiti L2, può **richiedere approvazione al responsabile** invece di rinunciare. Il flusso:

1. **Riga oltre L2 + flag `richiesta_approvazione=true`**: il backend NON solleva errore. Crea una pratica `APPROVAZIONE_PREZZO` (stato APERTA, priorità NORMALE) e salva la riga con `stato_approvazione_prezzo='PENDING'` collegata alla pratica via `pratica_approvazione_prezzo_id`.
2. **Email best-effort al recipient configurato** in `VENDITE_APPROVAZIONE_PREZZO_RECIPIENT_EMAIL` (parameter scope user/group/emittente). Se il parameter non è configurato, la pratica resta visibile in coda senza notifica push.
3. **L'approver** (utente con azione `approva_prezzo_override` abilitata) vede la coda in `/vendite/approvazioni-prezzo/` filtrata per scope emittente. Per ogni pratica può:
   * **Approvare** → riga `stato_approvazione_prezzo='APPROVED'`, pratica CHIUSA con nota interna OK
   * **Rifiutare** → riga `stato_approvazione_prezzo='REJECTED'`, pratica CHIUSA con nota interna KO + motivazione

**Trigger DB di guardia**:

* [`script.fn_check_prezzi_autorizzati`](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) (dal 2026-09-24): un prezzo in attesa (`PENDING`) o rifiutato (`REJECTED`), su righe o componenti BoM attivi, blocca l'uscita dalla bozza e l'accettazione di preventivi, contratti, offerte, ordini e DDT (`E_DOC_PREZZO_PENDENTE` / `E_DOC_PREZZO_RIFIUTATO`); l'annullamento resta sempre possibile. Sul preventivo la chiede [`vendite.trgfn_preventivi_guard_transizione`](/dbzero/vendite/funzioni/trgfn_preventivi_guard_transizione), che ha preso il posto del trigger ritirato `trgfn_preventivi_guard_transizione_approvazione`
* [`script.trgfn_righe_guard_pending`](/dbzero/script/funzioni/trgfn_righe_guard_pending): una riga in attesa non si modifica, su nessun documento; passano l'esito, la pratica e i metadati (`E_RIGA_PREZZO_PENDENTE`). È lo stesso guard dei componenti (§6.1)

**Endpoint API**:

* `POST /api/v1/vendite/righe/<riga_id>/approva-prezzo/` (body `{nota?}`)
* `POST /api/v1/vendite/righe/<riga_id>/rifiuta-prezzo/` (body `{motivazione?}`)
* `GET /api/v1/vendite/approvazioni-prezzo/?limit=&offset=`

**Riavvio richiesta**: se l'approver rifiuta, l'utente può modificare il prezzo (riga REJECTED non è bloccata) e ri-tentare. Una nuova violazione L2 con `richiesta_approvazione=true` crea una nuova pratica.

---

## 7. Ciclo di vita del prezzo sulla riga commessa

Il resolver calcola il prezzo al **momento del push sorgente → commessa**. Da quel momento il prezzo vive sulla riga `commesse_attivita` con un piccolo set di stati operativi che ne governano riallineamento, blocco manuale e segnalazioni di revisione. Questo layer è distinto dal resolver (non lo invoca più) e opera esclusivamente su commesse in stato `modificabile` e righe **non ancora fatturate**.

### 7.1 Flag di stato pricing su `commesse_attivita`

| Campo                   | Tipo    | Default   | Ruolo operativo                                                                                        |
| ----------------------- | ------- | --------- | ------------------------------------------------------------------------------------------------------ |
| `prezzo_snapshot`       | numeric | —         | Prezzo corrente della riga (output del resolver o override manuale)                                    |
| `prezzo_bloccato`       | boolean | `FALSE`   | Se `TRUE`, il prezzo è "congelato" da override manuale: il riallineamento automatico/massivo lo salta  |
| `prezzo_da_riallineare` | boolean | `FALSE`   | Segnalazione: il prezzo di listino è cambiato rispetto allo snapshot e la riga è candidata a revisione |
| `pricing_mode`          | varchar | `'FIXED'` | Predisposizione per modalità di calcolo future (`FORMULA`, `SCAGLIONI`). Oggi solo `FIXED` è operativo |
| `listino_versione_id`   | bigint  | —         | Versione listino risolta al momento dello snapshot (serve al guard di riallineamento — vedi §7.3)      |

### 7.2 Variazione prezzo eccezionale — blocco manuale (N7)

**Scopo**: permettere all'operatore di forzare un prezzo fuori dalle regole di listino/contratto/promo per una singola riga, con motivo obbligatorio.

Endpoint: `POST /api/v1/vendite/commesse/<commessa_id>/attivita/<att_id>/variazione-prezzo-eccezionale/`
Service: `commesse_service.fn_variazione_prezzo_eccezionale` — endpoint e regole in [API Commesse pricing](/backend/vendite/manual/api_commesse_pricing)

Effetti:

* aggiorna `prezzo_snapshot = nuovo_prezzo`
* imposta `prezzo_bloccato = TRUE` (d'ora in poi il riallineamento salta la riga)
* appende una entry a `meta.variazioni_eccezionali` con `data`, `prezzo_precedente`, `prezzo_nuovo`, `motivo`, `stato_commessa`, `listino_versione_id_riferimento`
* scrive `origine_prezzo = 'MANUALE'` e azzera la provenienza da listino (`listino_versione_id`, `prezzo_base_snapshot`, variazione, promo, contratto, categoria, classe utenza): un prezzo deciso dall'operatore non ha una base di listino

Precondizioni: commessa `modificabile`, riga non fatturata. Il servizio non invoca il resolver: il prezzo è deciso dall'operatore.

### 7.3 Riallineamento dal listino

**Scopo**: ricalcolare il prezzo di una riga quando il listino è cambiato rispetto allo snapshot originale.

Endpoint: `POST /api/v1/vendite/commesse/<commessa_id>/attivita/<att_id>/riallinea-prezzo/`
Service: `fn_riallinea_prezzo`

Flusso:

1. Guard: se `prezzo_bloccato = TRUE` → errore `E_COMMESSA_VALIDATION` (per ricalcolare bisogna prima sbloccare — §7.4).
2. Invoca il resolver (`PricingService.resolve_prezzo`) sul contesto della riga: articolo, uom, data (`data_attivita`, o `competenza_mese` se manca), BA, utility, emittente, e il kit di cui la riga è componente (`meta.componente_di`). È lo stesso contesto che usa il push sorgente → commessa: lo costruisce un building block solo (`prezzo_riga_commessa`).
3. Se la **versione listino** è cambiata rispetto allo snapshot e il payload non contiene `conferma_versione_diversa=true`, ritorna un body di pre-conferma con `versione_originale_id`, `versione_attuale_id`, `prezzo_attuale`, `prezzo_ricalcolato`, `richiede_conferma=true`: l'UI chiede conferma all'operatore prima di procedere.
4. In caso di conferma (o versione invariata): aggiorna `prezzo_snapshot` con il nuovo valore e, insieme, la sua provenienza (`listino_versione_id`, `prezzo_base_snapshot`, `origine_prezzo` e gli altri campi di audit), tiene `prezzo_bloccato = FALSE`, appende a `meta.riallineamenti` la storia del cambio (`data`, `prezzo_precedente`, `prezzo_nuovo`, `listino_versione_id_precedente`, `listino_versione_id_nuovo`). Poiché la versione si aggiorna, il riallineamento successivo non chiede più conferma.

La versione «dello snapshot» è quella che il push registra sulla riga quando la crea: la versione da cui, alla data della riga, verrebbe il prezzo.

Il flag `prezzo_da_riallineare` viene azzerato come side-effect: la riga è allineata.

### 7.4 Sblocco prezzo bloccato (N7-sblocco)

**Scopo**: rimuovere un blocco da variazione eccezionale e tornare al prezzo di listino corrente.

Endpoint: `POST /api/v1/vendite/commesse/<commessa_id>/attivita/<att_id>/sblocca-prezzo/`
Service: `fn_sblocca_prezzo`

Effetti:

* guard: errore `E_VENDITE_SBLOCCO_PREZZO_NON_AMMESSO` se la riga non è bloccata
* ricalcola dal resolver (come §7.3 ma senza guard versione)
* imposta `prezzo_snapshot = ricalcolato`, `prezzo_bloccato = FALSE`, e riscrive la provenienza dal resolver
* appende a `meta.sblocchi_prezzo` (`data`, `prezzo_bloccato_precedente`, `prezzo_ricalcolato`, `motivo`)

Motivo obbligatorio come per il blocco.

### 7.5 Dashboard "prezzi da riallineare"

La funzione [`vendite.fn_get_commessa_stato`](/dbzero/vendite/funzioni/fn_get_commessa_stato) espone il contatore `total_prezzo_da_riallineare` per ogni commessa: conta le righe con `prezzo_da_riallineare = TRUE` e alimenta la coda di revisione prezzi nella dashboard commesse.

### 7.6 Propagazione a `attivita_fatturabili`

All'emissione (`fn_emit_attivita_fatturabili_da_commessa`) il flag `prezzo_bloccato` e lo snapshot pricing vengono **propagati** sulla riga AF. Questo garantisce che:

* gli step della pipeline fatturazione non sovrascrivano un prezzo manualmente bloccato;
* lo snapshot resolver (8 dimensioni v5) resti tracciabile fino alla riga fattura.

Vedi [guida fatturazione §"Snapshot pricing su commessa"](fatturazione.md#snapshot-pricing-su-commessa-e-propagazione-ad-af).

### 7.7 Su `pricing_mode`

Il campo ha dominio CHECK `FIXED | FORMULA | SCAGLIONI` ed è predisposto per estensioni future del motore pricing (calcolo a formula su variabili di commessa, tariffe a scaglioni). **Oggi tutte le funzioni sorgente → commessa producono esclusivamente `FIXED`**: non esiste implementazione operativa per le altre due modalità. Le righe nate da `FIXED` sono quelle descritte nei §§3–6 (resolver v5 deterministico).

---

## 8. Ciclo di vita operativo

### 8.1 Nuovo listino

1. Admin: crea listino (codice, descrizione, utility, tipologia) — emittente derivato dall'operatore
2. Crea versione BOZZA con `valido_dal`
3. Popola righe prezzo (articoli coerenti con tipologia)
4. Attiva versione → BOZZA passa ad ATTIVA; le versioni precedenti che si sovrappongono si chiudono il giorno prima (§2.1)

### 8.2 Assegnare un listino a un cliente (scope categoria)

1. Definisci la categoria cliente (STANDARD, SILVER, GOLD…)
2. Imposta sul `billing_account` la `categoria_cliente_id`
3. Admin: crea riga matrice per (categoria, utility, emittente, classe_utenza opz.) → listino + variazione

Tutti i clienti della stessa categoria, utility, emittente condivideranno la regola senza duplicare listini.

### 8.3 Contratto individuale

1. Commerciale: stipula il contratto con il BA, con o senza un listino, e con una variazione globale se serve
2. Inserisce le eccezioni: OVERRIDE, ESCLUSIONE e ADESIONE sugli articoli del listino, AGGIUNTA su quelli fuori. Senza listino sono tutte AGGIUNTA: ne serve almeno una col prezzo per attivare, e un articolo senza riga non ha un prezzo
3. Transizione DRAFT → ATTIVO → il resolver STADIO 1 userà il contratto

### 8.4 Promo

1. Admin vendite: crea riga in `promo_articoli` (articolo, uom, periodo, tipo+valore variazione, codice)
2. La promo vale per tutti i BA con categoria che partecipa promo
3. A scadenza periodo (`valido_al`), la promo smette di applicarsi automaticamente

---

## 9. Garanzie DB

Il database rafforza la determinismo con vincoli espliciti (non è "responsabilità del client"):

| Vincolo                                       | Tabella                     | Cosa garantisce                                                               |
| --------------------------------------------- | --------------------------- | ----------------------------------------------------------------------------- |
| `ex_contratti_no_overlap`                     | `contratti`                 | Un solo contratto attivo per (BA, istanza, utility, ambito) nel periodo       |
| `ex_categ_cli_listini_no_overlap`             | `categorie_clienti_listini` | Una sola riga matrice per (categoria, utility, emittente, classe) nel periodo |
| `ex_promo_articoli_no_overlap`                | `promo_articoli`            | Una sola promo attiva per (articolo, uom) nel periodo                         |
| `ex_listini_versioni_no_overlap`              | `listini_versioni`          | Una sola versione attivata per listino nel periodo |
| `uq_listini_righe_key_attiva`                 | `listini_righe`             | Una sola riga attiva per (versione, articolo, uom)                            |
| `uq_listini_kit_versione_articolo`            | `listini_kit`               | Un kit compare una volta per versione                                         |
| `vendite.trgfn_listini_kit_guard`             | trigger                     | Il kit sul listino si scrive solo in bozza, e solo per un composito           |
| `script.fn_check_listino_riga_scrivibile` (guard di righe, componenti e kit) | check + trigger | Le righe, i prezzi dei componenti e i kit di una versione si scrivono solo in bozza |
| `vendite.fn_rettifica_riga_listino` (porta del guard delle righe) | verbo + trigger | Fuori dalla bozza solo la rettifica del prezzo, col motivo, sulla versione in vigore |
| `script.fn_check_articolo_riga` (guard `script.trgfn_righe_guard_articolo_ammesso`) | check + trigger | Articolo e listino della stessa tipologia; niente solo componente; il kit coi componenti (dal 2026-10-13) |
| `vendite.trgfn_contratti_freeze_listino_versione` | trigger                 | Un contratto senza listino si attiva solo con almeno un'AGGIUNTA col prezzo; uno con listino, solo se il listino ha una versione in vigore |
| `script.fn_check_articolo_riga` (guard su `promo_articoli`) | check + trigger | Nessuna promo su un articolo solo componente (dal 2026-10-14) |
| `trgfn_contratti_utilities_guard_tipo_classe` | trigger                     | Tipo/classe utenza coerenti con ambito (NULL per COMMERCIO)                   |

Il resolver poggia su queste invarianti — il codice Python non deve duplicarle.

---

## 10. Errori espliciti

Nessun fallback silenzioso. Ogni scenario non risolvibile produce un errore strutturato:

| Codice                                    | Quando                                                                                                                                     |
| ----------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `E_CATEGORIA_LISTINO_NON_MAPPATA`         | Categoria esistente ma nessuna riga in matrice per la quadrupla                                                                            |
| `E_PREZZO_LISTINO_RIGA_NON_TROVATA`       | Listino risolto ma nessuna riga prezzo per (articolo, uom)                                                                                 |
| `E_LISTINO_VERSIONE_NON_ATTIVA`           | Listino risolto, ma nessuna sua versione è in vigore alla data                                                                             |
| `E_PREZZO_LISTINO_VERSIONE_BOZZA`         | La versione di listino indicata da chi chiede è in bozza (§3)                                                                              |
| `E_ARTICOLO_NON_NEGOZIATO_SU_CONTRATTO_C` | Contratto senza listino, e nessuna riga per l'articolo richiesto                                                                           |
| `E_ARTICOLO_ESCLUSO_DA_CONTRATTO`         | Il contratto ha un'ESCLUSIONE per l'articolo richiesto                                                                                     |
| `E_ARTICOLO_TIPOLOGIA_INCOMPATIBILE`      | Articolo in listino di tipologia diversa                                                                                                   |
| `E_LISTINO_KIT_NON_COMPOSITO`             | Periodicità di kit su un articolo che non è composito: la sua periodicità sta sulla riga di listino                                        |
| `E_LISTINO_VERSIONE_QUOTA_FISSA_SENZA_PERIODICITA` | Attivazione di una versione con una quota fissa a canone (riga o kit) senza periodicità                                           |
| `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA`    | Righe, componenti o kit scritti su una versione in vigore o futura                                                                                     |
| `E_RIGA_LISTINO_VERSIONE_CHIUSA`          | Righe, componenti o kit scritti su una versione finita                                                                                     |
| `E_LISTINO_VERSIONE_NON_CHIUDIBILE`       | Fine cambiata su una versione in bozza (si modifica con le altre date), o su una finita che ha una successiva |
| `E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA` | Riapertura di una versione finita con un articolo che oggi non potrebbe starci (vedi §2.1) |
| `E_VENDITE_LISTINO_VERSIONE_OVERLAP`      | Due versioni attivate dello stesso listino nello stesso periodo |
| `E_RIGA_LISTINO_RETTIFICA_*`, `E_RIGA_LISTINO_PROPAGATA` | La rettifica non si fa: in bozza, versione non in vigore, motivo mancante, riga già usata da un documento                  |
| `E_PREZZO_OVERRIDE_NON_AUTORIZZATO`       | L1: override prezzo non autorizzato                                                                                                        |
| `E_VENDITE_PRICING_FAILED`                | Errore generico pricing (envelope, dettaglio in `detail`)                                                                                  |
| `E_BOM_MODIFICA_VIETATA`                  | Tentata modifica/eliminazione campo struttura BoM. Risolvere con pattern chiudi+inserisci nuova versione (vedi §5.3)                       |
| `E_BOM_CHIUSURA_RETROATTIVA`              | Chiusura di una riga BoM con una fine prima di ieri: la fine non cambia i giorni già passati (vedi §5.3)                                 |
| `E_BOM_LEGAME_CHIUSO`                     | Modifica della fine di una riga BoM già finita: per rimettere il componente si inserisce una riga nuova (vedi §5.3)                     |
| `E_DATA_AL_MINORE_DAL`                    | Tentata chiusura riga BoM con `valido_al < valido_dal` (guard comune delle date, come su ogni periodo di validità)                        |
| `E_DOC_PREZZO_PENDENTE`                  | Tentata emissione/accettazione di un documento di vendita con un prezzo in attesa di approvazione (L3). Sostituisce `E_PREVENTIVO_RIGHE_PRICING_PENDENTI`, ritirato il 2026-09-24 |
| `E_DOC_PREZZO_RIFIUTATO`                 | Tentata emissione/accettazione di un documento di vendita con un prezzo rifiutato (L3)                                                     |
| `E_RIGA_PREZZO_PENDENTE`                  | Tentata modifica struttura riga in stato `stato_approvazione_prezzo='PENDING'`                                                             |
| `E_APPROVAZIONE_PREZZO_NON_AMMESSA`       | Tentata approva/rifiuta su riga non PENDING o senza pratica collegata; oppure coda approvazioni richiesta da admin globale senza emittente |

Tutti gestiti dal frontend con messaggi user-friendly (vedi `error_policies.py` backend).

---
{% include-markdown "signature-core.md" %}
