## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_ordini_da_pushare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — gli ordini, col momento in cui si fatturano
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe da mandare
> * [config.stati_doc_ordini](/dbzero/config/tabelle/stati_doc_ordini) — gli stati che restano fuori
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_ddt_da_pushare](/dbzero/vendite/funzioni/fn_list_ddt_da_pushare) — gli ordini che si fatturano alla consegna
> * [script.fn_get_stato_push_segment](/dbzero/script/funzioni/fn_get_stato_push_segment) — dice se la riga è già stata mandata
> * [vendite.fn_provenienza_prezzo_esplosa](/dbzero/vendite/funzioni/fn_provenienza_prezzo_esplosa) — la provenienza del prezzo, in colonne
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — la commessa del push
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — la madre che scrive le righe
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — quando un ordine si fattura
> * [Gestione commesse](/guide/gestione-commesse) — il push dei documenti in commessa

---

### 🎯 Scopo Principale

Elenca le righe degli ordini di vendita pronte da mandare in commessa, con tutto ciò che serve a scrivere la riga di commessa.

---

### ⭐ Ordine o bolla, mai tutti e due

Quando fatturare un ordine lo dice il suo `fatturazione_trigger`, ereditato dal billing account quando l'ordine nasce. Da quel valore
dipende quale documento va in commessa:

| Quando si fattura | Chi va in commessa | Elenco |
| --- | --- | --- |
| `CONFERMATO` | l'ordine | questo |
| `SPEDITO` | la bolla, alla spedizione | `vendite.fn_list_ddt_da_pushare` |
| `CONSEGNATO` | la bolla, alla consegna | `vendite.fn_list_ddt_da_pushare` |

I due elenchi si escludono, e la stessa merce non si fattura due volte.

---

### Quali righe

* **L'ordine** è in qualunque stato tranne quello iniziale e quello d'annullo, che il vocabolario marca. Un ordine già evaso, in tutto
  o in parte, resta eleggibile: per chi si fattura alla conferma la spedizione non c'entra. Un elenco di stati ammessi lascerebbe
  indietro l'ordine evaso prima del push.
* **La riga** è attiva, con quantità maggiore di zero e prezzo non negativo.
* **Non è già in commessa**: passa solo la riga che `script.fn_get_stato_push_segment` dice `LIBERA`. Una riga di commessa viva la
  esclude, emessa o no, anche quando è il componente di un kit; una riga ritirata la libera.

I filtri facoltativi si sommano: mese, billing account, un ordine solo, un tetto al numero di righe. Un identificativo di ordine
zero o negativo è un errore di chi chiama.

---

### La corsia e il prezzo bloccato

`fatturazione_immediata` è quella dell'ordine. Fa parte della chiave della commessa: un ordine da fatturare subito va in una commessa
diversa, e quindi in un lotto diverso. Dopo il push non si può più cambiare sul documento.

⚠️ `prezzo_bloccato` è sempre vero, e **non** dipende dalla corsia: il prezzo di un ordine confermato non si ricalcola. I due valori
vanno insieme solo nell'elenco dei preventivi: copiare qui quella regola cambierebbe i prezzi in silenzio.

---

### La provenienza del prezzo

Insieme al prezzo escono le dieci colonne che dicono da dove viene: origine, versione e riga di listino, prezzo di partenza, variazione
applicata, promozione, prezzo di contratto, categoria del cliente e classe d'utenza in quel momento. Sono quelle della riga d'ordine,
e arrivano fino alla fattura.

---

### La riga-onere va in commessa come onere

Una riga che non è merce (il trasporto addebitato, per esempio) esce col tipo di movimento `ONERE` e con la causale del suo articolo.
La provenienza resta l'ordine.

⚠️ La madre pretende la causale su ogni onere, e chi chiama gliela deve passare. Un articolo a cui la causale fosse stata tolta dopo la
vendita esce come onere senza causale, e la madre lo rifiuta: meglio un rifiuto che una merce in silenzio.

---

### La chiave del documento

La chiave esce in testo, ed è l'uid dell'ordine. La madre la traduce nella colonna di provenienza giusta, che per l'ordine è l'id. La
riga dell'ordine diventa la riga della provenienza.

---

### ⚠️ Che cosa oggi non copre

* **Il mese va passato come primo del mese.** La funzione lo confronta com'è: con un altro giorno l'elenco è vuoto, senza un errore
  (CO-9).

---

### Codici errore

* `E_PUSH_SORGENTE_ID_INVALIDO` — l'identificativo dell'ordine è zero o negativo.
* `E_CODICE` — il tipo `ORDINE_VENDITA` manca da `config.sorgenti`, o è spento.

---

### Test

* `db/pgtap/vendite/test-fn-list-ordini-da-pushare-v1.sql`, `-v2` e `-v3` — chi entra e chi no, l'ordine singolo, gli stati.
* `db/pgtap/vendite/test-provenienza-prezzo-push-v1.sql` — la provenienza del prezzo.
* `db/pgtap/vendite/test-fatturazione-immediata-simmetria-sorgenti-v1.sql` — la corsia letta dal documento.

---

### Note di migrazione

* 2026-07-10 — l'eleggibilità non dipende più dallo stato di spedizione: un ordine evaso prima del push restava orfano.
* 2026-07-27 — la corsia si legge dall'ordine: prima era sempre la differita
  (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-10-20 — la chiave del push prende il codice del tipo, al posto del prefisso `ORD:`.
* 2026-11-03 — la riga-onere esce come onere con la sua causale (brief-db-addebito-trasporto-ordine).
* 2026-11-08 — l'uscita `sorgente_uid` diventa `sorgente_chiave`, in testo (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
