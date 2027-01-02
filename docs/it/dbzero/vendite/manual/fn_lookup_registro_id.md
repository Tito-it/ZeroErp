## 📘 Documentazione Concettuale – Funzione `vendite.fn_lookup_registro_id`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.tipi_doc_fiscale_registri](/dbzero/vendite/tabelle/tipi_doc_fiscale_registri) — il collegamento fra tipo documento, natura e registro
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, con la sua azienda e la sua utility
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_registro_id](/dbzero/vendite/funzioni/fn_get_registro_id) — l'involucro che solleva, per chi scrive
> * [vendite.fn_resolve_registro_documento](/dbzero/vendite/funzioni/fn_resolve_registro_documento) — la catena completa, dal billing account al registro
> * [vendite.fn_coppie_fattura_scoperte](/dbzero/vendite/funzioni/fn_coppie_fattura_scoperte) — le coppie che questa ricerca non trova
> * [config.fn_get_natura_doc_fiscale_id](/dbzero/config/funzioni/fn_get_natura_doc_fiscale_id) — la natura usata quando non se ne passa una
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — registri e famiglie di documento

---

### 🎯 Scopo Principale

Cerca il registro su cui andrebbe numerata una fattura, con la serie e la politica della data, e non solleva mai.

Chi non trova risponde vuoto. La risposta è **sempre una riga**, anche tutta vuota.

---

### ⭐ Una previsione non può far cadere la lista che decora

La dashboard di competenza mostra, prima di fatturare, su quale sezionale finirà il documento e che data porterà. Deve
cercare il registro senza che una ricerca a vuoto diventi un errore.

⛔ Il caso a vuoto è ammesso dal modello. Il tipo documento è obbligatorio solo su un'attività approvata e non ancora
emessa: su una ancora da approvare può mancare, e la lista la mostra. Se la vista chiamasse la funzione che solleva,
l'intera lista risponderebbe con un errore, e ogni apertura lascerebbe una riga nel giornale degli errori.

---

### ⭐ Lettore puro e involucro

Cercare e fermare sono due mestieri. La regola è scritta una volta, nel lettore: chi legge consuma il lettore, chi scrive
consuma l'involucro. È la stessa coppia dell'emittente fiscale:

| Ruolo | Sull'emittente | Sul registro |
| --- | --- | --- |
| lettore puro, risponde vuoto | `script.fn_get_ba_emittente_sr_id` | questa funzione |
| involucro, trasforma il vuoto in errore | `anagrafiche.fn_get_emittente_fiscale_id` | `vendite.fn_get_registro_id` |

Per questo qui non c'è nessun controllo sui parametri: un tipo documento vuoto non trova, e basta.

---

### La regola di ricerca: due livelli, e solo sull'utility

Fra i registri collegati alla coppia (tipo documento, natura) e dell'azienda indicata vince:

1. quello dedicato all'**utility** chiesta;
2. in mancanza, quello che vale per **tutte** le utility.

⛔ **Sull'azienda non c'è ripiego**: si confronta per uguaglianza. Senza azienda non si trova niente, ed è voluto. Un
registro di un'altra azienda farebbe numerare due partite IVA sulla stessa serie. «Non lo so» è una risposta; un registro
generico sarebbe una bugia.

⚠️ **La natura è un filtro esatto.** Se per quella natura non c'è un collegamento la risposta è vuota: ripiegare sulla
fattura emetterebbe una nota di credito nel registro delle fatture, e nessuno se ne accorgerebbe.

La ricerca non guarda se il registro è acceso. Un registro con dei collegamenti non si può spegnere, quindi uno spento
di regola qui non arriva. Il gemello per le altre famiglie,
[vendite.fn_lookup_registro_documento](/dbzero/vendite/funzioni/fn_lookup_registro_documento), pretende invece il
registro acceso.

---

### Che cosa restituisce, e perché

* **La natura risolta**: quella passata, oppure la fattura. Serve all'involucro per distinguere «natura non risolta» da
  «registro non trovato» senza rifare il calcolo.
* **Il registro**, o vuoto.
* **La serie** del collegamento, grezza. ⚠️ Vuota vuol dire «vale la serie predefinita del registro», e la risolve chi
  numera: sostituirla qui scriverebbe il default su documenti dove oggi c'è vuoto.
* **La politica della data**: la ricerca legge già il registro, e chi chiama non deve rileggerlo.

---

### ⚠️ Deve restare di sola lettura

La funzione finisce dentro `vendite.vw_dash_competenza_attivita`, su cui poggiano altre viste. Dichiarata capace di
scrivere, il pianificatore non potrebbe più scartarla per chi quelle colonne non le guarda.

Le tabelle che legge sono configurazione, senza regole di visibilità per riga: la risposta è la stessa per chiunque.

---

### Test

* `db/pgtap/vendite/test-registro-documento-previsto-v1.sql` — non solleva con un tipo documento vuoto, e dà lo stesso
  registro dell'involucro.

---

### Note di migrazione

* 2026-08-30 — i livelli passano da quattro a due. I due tolti arrivavano a un registro senza azienda, che da allora non
  può esistere.

---

{% include-markdown "signature-core.md" %}
