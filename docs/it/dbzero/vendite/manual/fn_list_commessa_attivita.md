## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_commessa_attivita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe elencate
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il tipo del documento d'origine
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_commessa_stato](/dbzero/vendite/funzioni/fn_get_commessa_stato) — i contatori di testata
> * [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili) — le commesse pronte all'emissione
> * [script.fn_sorgente_documento](/dbzero/script/funzioni/fn_sorgente_documento) — il BB che risolve il documento d'origine
> * [vendite.fn_gruppo_fatturabile_key_di_attivita](/dbzero/vendite/funzioni/fn_gruppo_fatturabile_key_di_attivita) — il gruppo fatturabile di ogni riga
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza

---

### 🎯 Scopo Principale

Restituisce il dettaglio righe di una commessa (`commesse_attivita`) con filtri opzionali e paginazione, per uso backend in consultazione e pre-validazione dei flussi di emissione.

---

### Regole principali

* Funzione read-only (`STABLE`).
* `p_commessa_id` obbligatorio (`> 0`).
* Filtri opzionali:
  * `p_stato_emissione`
  * `p_stato_approvazione`
  * `p_competenza_mese` (normalizzato al primo giorno del mese)
  * `p_tipo_movimento` — `NORMALE` | `RETTIFICA` | `ONERE`;
    `NULL`/vuoto = tutti i movimenti.
    ⚠️ Un valore **fuori vocabolario solleva** `E_PARAMETRO_INVALIDO`, non filtra
    a vuoto: una lista vuota si legge come *«non c'è niente»*, cioè il difetto si
    traveste da dato. È la stessa classe della «freccia che non ordina».
    ℹ️ Tollera spazi e minuscole (`upper(btrim(...))`), come `p_order_by` e
    `p_order_dir`: il vocabolario resta chiuso, ma una lista non deve dipendere
    da uno spazio di troppo.
    ⚠️ I tre valori sono una **lettura** del vocabolario: a enforcarlo è il
    `CHECK chk_commesse_attivita_tipo_movimento` sulla tabella, che resta l'unica
    difesa vera. Non esiste una tabella-vocabolario per `tipo_movimento`.

> ⭐ **`p_tipo_movimento` è il NONO argomento, in coda dopo `p_order_dir`** — non
> accanto agli altri tre filtri, dove starebbe meglio a leggersi.
>
> È una scelta, non una svista: **una firma più ordinata non vale la
> ricostruzione della catena di chi la chiama.** Appeso in fondo e con un
> `DEFAULT`, ogni chiamata **posizionale** esistente continua a funzionare
> identica — i primi otto argomenti restano dove sono e il nono si omette.
> Il pgTAP lo presidia (`test-fn-list-commessa-attivita-provenienza-v1`, test 28):
> se un domani qualcuno infilasse un parametro in mezzo, quella riga diventerebbe
> rossa.
>
> ℹ️ **La posizione serve ai chiamanti, non alla logica**: nell'elenco dei filtri
> qui sopra `p_tipo_movimento` è il quarto perché è così che si legge il
> comportamento; nella firma è l'ultimo perché è così che non si rompe niente.
>
> ⚠️ Un parametro in più **non sostituisce** la funzione, ne crea una seconda
> accanto, e con tanti parametri facoltativi ogni chiamata diventerebbe
> ambigua: la firma vecchia si toglie sempre.

* Paginazione:
  * `p_limit` default `1000`, massimo `10000`
  * `p_offset` minimo `0`
* Ordinamento:
  * `p_order_by` — nome della colonna, **whitelist chiusa** di 16 voci:
    `data_attivita`, `competenza_mese`, `segment_key`, `quantita`,
    `prezzo_snapshot`, `stato_approvazione`, `stato_emissione`, `id`,
    `fatturata_il`, `fattura_numero`, `tipo_movimento`, `articolo_codice`,
    `articolo_descrizione`, `sorgente_etichetta`, `sorgente_documento_numero`,
    `gruppo_key`.
  * `p_order_dir` — `asc` (default) o `desc`.
  * ⭐ **`sorgente_documento_numero` non si ordina per testo.** Nella stessa commessa stanno righe di ordini, bolle, resi e
    preventivi: vengono per tipo di documento, poi per anno, serie e progressivo del registro
    ([`vendite.fn_get_documento_progressivo`](/dbzero/vendite/funzioni/fn_get_documento_progressivo)), poi per il testo, che
    ordina fra loro i documenti senza registro. Il verso vale per tutti i termini; le righe senza numero (consumi,
    rettifiche, oneri) stanno in fondo in tutti e due.
  * ⚠️ **La whitelist e il catalogo `ui.lista_colonna` si muovono insieme.** Una
    colonna dichiarata a catalogo con `ordinabile = t` su un nome che questa
    mappa non conosce **non** produce una freccia inerte: fa **rompere la
    lista** al primo click, perché il ramo qui sotto è fail-loud e deve
    restarlo. Chi aggiunge una colonna a catalogo aggiunge il nome qui nello
    stesso giro.
  * `NULL`/vuoto ⇒ **ordine storico `ca.id`**: chi non chiede niente ottiene
    esattamente il risultato di prima.
  * Un nome fuori whitelist **solleva** `E_PARAMETRO_INVALIDO`: non ripiega sul
    default. Un ripiego silenzioso restituirebbe un ordine che nessuno ha
    chiesto, e a video sembrerebbe funzionare.
  * Tiebreak `ca.id` sempre in coda all'`ORDER BY`: senza, due righe con la
    stessa chiave possono scambiarsi di posto fra una pagina e l'altra, e
    l'operatore vede una riga due volte o mai.
* Il tipo dell'origine arriva con una join su `config.sorgenti`, evitando risoluzioni N+1 lato backend.

> ⚠️ **Perché l'ordinamento sta qui e non nel backend.** `ORDER BY` e
> `LIMIT/OFFSET` vivono nella stessa funzione: ordinare a valle ordinerebbe **la
> pagina già estratta**, non la lista. Sarebbe un ordinamento che sembra
> funzionare e mente — peggio di una colonna non ordinabile, perché non ripiega:
> risponde sbagliato.
>
> ℹ️ L'`ORDER BY` non è parametrizzabile, quindi la query passa da `format()`.
> È sicuro perché l'espressione **non viene mai dal parametro**: viene da un
> `CASE` chiuso che mappa nome → espressione. I valori restano parametri.
>
> ⚠️ **I vuoti stanno in fondo in tutti e due i versi.** Alcune colonne possono essere
> vuote (`fatturata_il`, `sorgente_documento_numero`), e nel verso discendente
> PostgreSQL le metterebbe in **testa**. Chi ordina per una colonna vuole
> vedere per prime le righe che quel valore ce l'hanno; scriverlo per entrambi
> i versi evita che l'ordinamento si comporti in due modi a seconda della
> freccia.

---

### Output

Elenco righe `commesse_attivita` della commessa con i principali campi operativi:

* identificativi (`id`, `commessa_id`, `segment_key`)
* dati di competenza/quantita`/prezzo
* stati (`stato_approvazione`, `stato_emissione`)
* classificazione sorgente (`sorgente_tipo_id`, `sorgente_codice_interno`,
  `sorgente_uid`, `sorgente_apribile`, `sorgente_etichetta`) — vedi sotto
  «Il tipo dell'origine». ⚠️ `sorgente_uid` qui è l'**uid del documento d'origine per ogni
  tipo**, in testo, risolto dal BB: non la colonna omonima della riga, che porta la chiave solo
  per i tipi a chiave `uid`
* legame con la fattura (`fatturata`, `fatturata_il`, `fattura_id`,
  `fattura_numero`, `fattura_stato`) — vedi sotto «Fatturata, e in quale fattura»
* `meta` e `data_update`

#### Fatturata, e in quale fattura

Sono due domande. **Se** la riga è fatturata lo dice la sua attività fatturabile, e chi vede la
commessa vede anche quella. **In quale** fattura lo dice la fattura, che può essere fuori dal perimetro
di chi legge: allora la riga risulta fatturata con le colonne del documento vuote. Ricavare la prima
risposta dalla seconda direbbe «da fatturare» a una riga già fatturata.

`fatturata_il` è il momento in cui è nata la riga di fattura, non l'ultimo aggiornamento.

#### Il tipo dell'origine

Tre colonne dicono **di che tipo è il documento d'origine** e come trattarlo,
e ognuna risponde a una domanda sola:

| Colonna | A che cosa serve |
| --- | --- |
| `sorgente_codice_interno` | **aprire** il documento: è il nome del tipo (`DDT_VENDITA`, `FATTURA`…), lo stesso con cui il frontend sceglie la pagina |
| `sorgente_apribile` | **se** il documento si apre: alcuni tipi una pagina non ce l'hanno |
| `sorgente_etichetta` | **mostrarlo** all'utente («DDT», «Fattura»…): è la colonna «Tipo origine» della lista, e anche la chiave per ordinarla |

> ⚠️ **Perché non `codice`.** `config.sorgenti.codice` è il nome che
> l'operatore può cambiare. Un documento che si apre da un valore modificabile smette di aprirsi il giorno
> in cui qualcuno lo rinomina. `codice_interno` è l'unico protetto dal lock.
> Oggi sulle sorgenti seminate i due valori coincidono, ed è il motivo per cui
> il pgTAP costruisce una sorgente rinominata invece di guardare quelle che ci
> sono (`test-fn-list-commessa-attivita-sorgente-codice-interno-v1`).
>
#### La provenienza della riga

Cinque colonne che rispondono a **da dove viene questa riga**, ed è la domanda
con cui nasce la fattura: il documento si separa per **gruppo fatturabile**, una
fattura per documento sorgente.

| Colonna | Cosa dice |
| --- | --- |
| `tipo_movimento` | `NORMALE` / `RETTIFICA` / `ONERE`: una rettifica si riconosce da qui, non dalla quantità negativa |
| `articolo_codice`, `articolo_descrizione` | di cosa parla la riga |
| `sorgente_documento_numero` | il numero che l'operatore legge (`DDT0010839`), accanto all'id nudo |
| `gruppo_key` | l'unità con cui nasce la fattura, da `vendite.fn_gruppo_fatturabile_key_di_attivita` (che compone `vendite.fn_build_gruppo_fatturabile_key`) |

> 🔴 **Perché sono cinque e non quattro.** Le righe `RETTIFICA` e `ONERE` manuale sono
> **senza documento sorgente per progetto** — `fn_accredita_riga_reso` e la porta oneri le
> scrivono con la provenienza tutta vuota (`chk_commesse_attivita_sorgente_forma`). Su quelle,
> che sono tutte le righe di nota di credito, `sorgente_documento_numero` è vuoto.
>
> `gruppo_key` risponde comunque, e risponde la cosa giusta: su una riga senza
> sorgente vale `MAN:<commessa_id>`, cioè **il gruppo «oneri di commessa»**, che
> è davvero il contenitore da cui quella riga verrà fatturata. Le due colonne
> rispondono a due domande diverse — *«da quale documento discende»* e *«in che
> gruppo verrà fatturata»* — che sulle righe normali coincidono e sulle
> sourceless no.
>
> ⭐ **E non è un difetto del documento**: `fn_build_fattura_key` porta la
> **natura**, quindi una rettifica non finisce nella fattura ordinaria in nessun
> caso. Il gruppo è l'unità dell'**emissione mirata**, non del documento.

> ℹ️ `sorgente_documento_id`, `sorgente_documento_numero` e `sorgente_uid` arrivano da **una
> sola** chiamata al BB che risolve,
> [`script.fn_sorgente_documento`](/dbzero/script/funzioni/fn_sorgente_documento), sulle colonne
> tipizzate della provenienza della riga: due funzioni gemelle vorrebbero due letture per riga e
> due copie della stessa regola.
>
> ⚠️ Entrambe sono `NULL` anche quando il documento **esiste ma non è visibile**
> a chi chiede (RLS): l'azione «apri» va nascosta, e il numero non si mostra.

---

### ⚠️ Che cosa oggi non copre

* **La commessa che non c'è, o che chi chiama non vede**, risponde `E_VALORE_MANCANTE`, «dato obbligatorio», e non che
  non è stata trovata (CO-6).
* **`prezzo_da_riallineare` è sempre falso**: la lista mostra il segnale, ma oggi nessuno lo accende (CO-27).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca la commessa, oppure l'ordinamento o il tipo di movimento sono fuori elenco.
* `E_VALORE_MANCANTE` — la commessa non esiste o non si vede.

---

### Note di migrazione

* 2026-08-02 — arriva l'ordinamento con whitelist; esteso il 16 e il 20-08-2026, con
  `NULLS LAST` esplicito dal 16-08-2026.
* 2026-08-16 — arriva il legame con la fattura.
* 2026-08-20 — arrivano la provenienza della riga (tipo movimento, articolo, numero del documento,
  gruppo fatturabile) e il filtro `p_tipo_movimento`, nono argomento in coda per non rompere le
  chiamate posizionali (`DROP + CREATE`).
* 2026-10-21 — `sorgente_codice` (il nome modificabile) diventa `sorgente_codice_interno`, e
  arriva `sorgente_etichetta`.
* 2026-11-07 — il documento d'origine si risolve col BB che risolve sulle colonne tipizzate della
  riga, al posto di `vendite.fn_get_sorgente_documento_ref` sulla chiave testuale `sorgente_uid`;
  la colonna d'uscita `sorgente_uid` resta, ed è l'uid del documento risolto. Il gruppo
  fatturabile viene da `vendite.fn_gruppo_fatturabile_key_di_attivita`
  (brief-db-sorgente-documento-e-riga).
* 2026-12-26 — il numero del documento d'origine si ordina per tipo e progressivo, non per testo
  (brief-db-progressivo-numerico-sui-documenti, D-PN-10).

---

{% include-markdown "signature-core.md" %}
