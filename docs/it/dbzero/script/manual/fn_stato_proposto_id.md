## 📘 Documentazione Concettuale – Funzione `script.fn_stato_proposto_id`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati](/dbzero/config/tabelle/stati) — le nazioni: qui «stato» è il paese, non lo stato di un documento
> * [config.parameters](/dbzero/config/tabelle/parameters) — il parametro `STATO_PROPOSTO_ISO2`
>
> Approfondimento funzioni:
>
> * [script.fn_stato_id_da_iso2](/dbzero/script/funzioni/fn_stato_id_da_iso2) — la ricerca per codice ISO2
> * [script.fn_stato_id_dichiarato](/dbzero/script/funzioni/fn_stato_id_dichiarato) — lo stato detto da chi scrive, o questo proposto
> * [script.fn_tipo_contatto_proposto_id](/dbzero/script/funzioni/fn_tipo_contatto_proposto_id) — il gemello, per il tipo di contatto
> * [script.fn_parametro_obbligatorio_di_sessione](/dbzero/script/funzioni/fn_parametro_obbligatorio_di_sessione) — la lettura del parametro, obbligatorio e col contesto della sessione
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi#r8-normalizzazione-automatica) — R8, lo stato non detto diventa lo stato proposto

---

### 🎯 Scopo Principale

Restituisce l'id della nazione (`config.stati`) che si propone quando chi scrive non la dice, letta dal parametro `STATO_PROPOSTO_ISO2`.

Qui «stato» vuol dire paese: la funzione non ha a che fare con gli stati dei documenti, e sta nel nome della famiglia solo per la parola.

---

### È una proposta, letta col contesto della sessione

Il parametro passa per la cascata degli override: vale l'override per utente, per gruppo, per azienda attiva e per chi chiede (il nome del trigger o della funzione che la chiama, che è l'argomento), poi il default. Il contesto lo prende dalla sessione, perché chi la chiama è un trigger o una funzione che non lo riceve. Così un utente che lavora con clienti di un altro paese può avere una proposta diversa.

Non è «il paese dell'installazione»: è un valore di partenza che chi scrive può sempre cambiare.

---

### Valida e non ripiega

* Parametro assente o vuoto: `E_CONFIG_MANCANTE`, dalla lettura del parametro obbligatorio.
* Codice che indica più nazioni: `E_STATO_ISO2_AMBIGUO`, dalla ricerca per codice ISO2.
* Codice che non indica nessuna nazione: `E_DEFAULT_ERRATO`, dal giudizio comune (`script.fn_parametro_riga_proposta_id`), che cerca la riga dove il registro delle chiavi surrogate dei parametri dichiara. Lo stesso registro controlla già il codice quando il parametro si scrive; qui resta come rete, per un codice scritto col registro spento o una nazione tolta dopo.

L'ambiguità si scioglie prima del giudizio: il codice ISO2 non è unico nel catalogo delle nazioni, e il giudizio comune vuole un valore che nomini una riga sola.

Mai un ripiego su un paese scritto nel codice.

---

### Chi la legge

I trigger di normalizzazione che riempiono una nazione non detta (indirizzi, soggetti, regioni, IVA per nazione, toponomastica), la lettura della nazione dichiarata usata dalle porte di creazione dei soggetti, e la creazione dell'utente tecnico.

---

### ⛔ Non decide le regole di un paese

Il controllo di codice fiscale e partita IVA, la forma della sigla di provincia e il motore IVA restano scritti per l'Italia dove la legge è italiana: lì il codice del paese vuol dire «la legge italiana», non «il paese proposto».

---

### Codici errore

* `E_CONFIG_MANCANTE` — parametro assente o vuoto.
* `E_STATO_ISO2_AMBIGUO` — il codice indica più nazioni.
* `E_DEFAULT_ERRATO` — il codice non indica nessuna nazione.

---

### Test

* `db/pgtap/script/test-fn-parametro-riga-proposta-id-v1.sql` — il codice senza nazione scritto col registro spento: la funzione rifiuta ancora.
* `db/pgtap/anagrafiche/test-indirizzo-libero-due-forme-v1.sql` — la nazione non detta di un indirizzo libero diventa quella proposta.
* `db/pgtap/script/test-fn-get-parameter-di-sessione-v1.sql` — l'override per utente arriva allo stato proposto e al trigger di un indirizzo.
* `db/pgtap/script/test-fn-parametro-obbligatorio-di-sessione-v1.sql` e `db/pgtap/config/test-toponomastica-stradario-generale.sql` — la lettura obbligatoria e un normalize che la usa.

---

### Note di migrazione

* 2026-10-18 — prende il posto di due parametri che dicevano la stessa cosa in due modi: un codice ISO3 letto dai trigger di normalizzazione con una ricerca senza ordine (una riga a caso quando il codice ne indicava più d'una), e un codice ISO2 letto a mano dalle creazioni dei soggetti con un ripiego silenzioso sull'Italia.
* 2026-10-18 — utente, gruppi e azienda della cascata arrivano dalla sessione; prima arrivavano vuoti, e i loro override non scattavano.
* 2026-12-23 — il rifiuto del codice senza nazione passa al giudizio comune delle funzioni del valore proposto.

---

{% include-markdown "signature-core.md" %}
