# Clienti: i temi aperti

> Aperto il 2026-12-06 (Tid). Prende il posto di
> [sviluppo-gestione-clienti-v2](../work-done/2026/sviluppo-gestione-clienti-v2.md), archiviato perché
> scritto prima che il DB decidesse le regole.
>
> ⭐ **Qui stanno solo i temi, non le regole.** Le regole stanno nelle guide e nella doc del DB, a cui
> ogni tema rimanda: quando un tema parte, si legge da lì e si scrive il brief sul modello di quel giorno.
>
> Stato: **aperto, non iniziato**.

---

## 1. Subentro e disdetta dall'applicazione [BE/FE]

**Che cosa manca.** Le due funzioni DB esistono: `script.fn_subentro_cliente` (chiude il cedente sul
PDP) e `script.fn_disdetta_cliente` (la cessazione senza subentro). Nessuno le chiama: non ci sono
endpoint, né pulsanti o dialog nel `ClienteDrawer`.

**Che cosa vale già.**

* Il subentro è della funzione DB, in transazione con la nascita del subentrante: niente logica
  equivalente in Python.
* La data di chiusura è **inclusiva**: al subentro il cedente chiude a ieri e il subentrante parte da
  oggi; la disdetta riceve l'**ultimo giorno di servizio** (oggi = «attivo fino a stasera»).
* Da quale stato si chiude lo decide il grafo `config.transizioni_stati_cliente`, non il BE.

**Dove stanno le regole.**

* [Generazione di un cliente](../../guide/generazione-cliente.md): subentro e disdetta, nelle
  appendici.
* [Gestione delle istanze utility](../../guide/gestione-delle-istanze-utility.md): la nuova istanza
  del subentrante, la catena dei subentri (`parent_istanza_id`), il PDP che torna disponibile.
* [Catasto delle istanze](../../guide/catasto-delle-istanze.md), § «Il flusso del subentro»: la copia
  dell'unità catastale.
* [`fn_subentro_cliente`](/dbzero/script/funzioni/fn_subentro_cliente),
  [`fn_disdetta_cliente`](/dbzero/script/funzioni/fn_disdetta_cliente): il billing account resta per
  le fatture finali e i conguagli e non si riattiva.

## 2. Il conto padre a video [FE, con qualche lettura BE]

**Che cosa manca.** Il BE accetta `ba_parent_account_id` alla creazione del cliente e il repository
dei billing account legge il padre; a video non c'è nulla: il padre e i figli di un BA non si vedono,
il padre non si assegna né si toglie.

**Dove stanno le regole.** [La doc del billing account](/dbzero/anagrafiche/manual/billing_account),
§ «Il conto padre»: l'albero a un livello, il padre dello stesso cliente e della stessa azienda, un
padre per azienda, il padre che non si toglie finché il figlio ha attività da fatturare. Il FE le
mostra, non le ripete: i rifiuti arrivano dal DB.

## 3. Le azioni di permesso del cliente [DB poi BE/FE]

**Che cosa manca.** `config.azioni_processo` non ha azioni per il cliente: subentro e disdetta,
quando ci saranno, non hanno un permesso proprio.

**Con chi si progetta.** Insieme al
[permesso sul sotto-oggetto](../work-done/2026/brief-db-be-fe-permessi-sotto-oggetti.md), non per conto suo.

## 4. Domande aperte, da verificare quando si parte

* **La disdetta di un billing account che fa da padre** a figli ancora attivi: oggi
  `fn_disdetta_cliente` non guarda l'albero. Va bloccata, o chiude anche i figli, o non c'entra?
* **Subentro e disdetta sulle utility con `richiede_pdp`**: passano solo dalle pratiche, o anche
  dal drawer?
