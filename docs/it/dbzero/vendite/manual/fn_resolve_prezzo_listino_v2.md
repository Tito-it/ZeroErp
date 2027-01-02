## 📘 Documentazione Concettuale – Funzione `vendite.fn_resolve_prezzo_listino_v2`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto del cliente, con la variazione globale
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le eccezioni del contratto
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione da cui viene il prezzo
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — il prezzo di un articolo semplice
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — il prezzo di un componente nel suo kit
> * [vendite.promo_articoli](/dbzero/vendite/tabelle/promo_articoli) — le promozioni
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il cliente, con la sua categoria
> * [anagrafiche.categorie_clienti](/dbzero/anagrafiche/tabelle/categorie_clienti) — chi partecipa alle promo
> * [anagrafiche.categorie_clienti_listini](/dbzero/anagrafiche/tabelle/categorie_clienti_listini) — la matrice da categoria a listino
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il nucleo, che contiene la regola e non solleva
> * [vendite.fn_get_contratto_attivo](/dbzero/vendite/funzioni/fn_get_contratto_attivo) — quale contratto vale
> * [vendite.fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) — quale versione vale
> * [vendite.fn_prezzo_listino_a_periodicita](/dbzero/vendite/funzioni/fn_prezzo_listino_a_periodicita) — la conversione al periodo della riga
> * [vendite.fn_origine_prezzo_ammessa](/dbzero/vendite/funzioni/fn_origine_prezzo_ammessa) — l'elenco delle origini
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — gli stadi del prezzo
> * [Gestione contratti](/guide/gestione-contratti) — il prezzo del contratto

---

### 🎯 Scopo Principale

Risolve il prezzo di un articolo per un cliente, in una data, per una utility e un'azienda, e **solleva un errore** se quel prezzo non
c'è.

Restituisce una riga sola: il prezzo finale, il prezzo base prima della variazione, l'origine, e tutto ciò che serve a fotografare il
calcolo sulla riga che lo usa (variazione applicata, listino, versione, riga, contratto, promo, categoria e classe d'utenza).

---

### ⭐ Il guscio e il nucleo

Le funzioni sono due, e questa è il guscio: la regola sta tutta nel nucleo, `vendite.fn_resolve_prezzo_listino_v2_esito`.

| | A chi serve | Quando il prezzo non si trova |
| --- | --- | --- |
| il **nucleo** | a chi può accettare un prezzo assente, come il DDT | **restituisce** il motivo, e una riga esce sempre |
| il **guscio** (questa) | a chi deve rifiutarlo: preventivi, ordini, contratti, offerte | **solleva** il codice che il nucleo ha preparato, col suo contesto |

I parametri e le colonne del prezzo sono gli stessi. Chi modifica il calcolo lavora sul nucleo: se la logica finisse anche qui, le due
funzioni potrebbero dare due prezzi diversi.

---

### Gli stadi, nell'ordine in cui si decide

| Stadio | Da dove viene il prezzo | Origine |
| --- | --- | --- |
| **1a**, eccezione del contratto | il prezzo scritto sulla riga del contratto: OVERRIDE o AGGIUNTA | `CONTRATTO_OVERRIDE`, `CONTRATTO_AGGIUNTA` |
| **1b**, listino del contratto | la riga della versione di listino, con la variazione globale del contratto | `CONTRATTO_LISTINO` |
| **2**, categoria | il listino che la matrice dà alla categoria del cliente, con la variazione della matrice | `CATEGORIA` |
| **componente di un kit**, dentro 1b e 2 | il prezzo del componente in quel kit, senza variazione | `LISTINO_BUNDLE` |
| **0**, promo, sopra il prezzo trovato | la variazione della promo sul prezzo base | `PROMO` |

Con un contratto attivo si resta nello stadio 1: se il prezzo lì non c'è, è un errore, non un passaggio alla categoria. Lo stadio 2 vale per
chi non ha un contratto.

---

### Stadio 1a: le eccezioni del contratto

Il contratto è quello in vigore per il billing account, l'utility e la data. Fra le sue righe accese si cerca quella dell'articolo:

* **OVERRIDE** e **AGGIUNTA** danno il loro prezzo, e vincono sul listino e sul prezzo nel kit;
* **ESCLUSIONE** ferma il calcolo con `E_ARTICOLO_ESCLUSO_DA_CONTRATTO`: l'articolo non si fattura con quel contratto;
* l'**ADESIONE** non è un prezzo: il cliente prende l'articolo al prezzo del listino, quindi si va allo stadio 1b.

L'eccezione si cerca per articolo; l'unità di misura chiesta non conta.

---

### Stadio 1b: il listino del contratto

Se il contratto ha una versione fissata (prezzi bloccati) si usa quella; altrimenti quella in vigore alla data di riferimento. La
variazione globale si applica al prezzo della riga, non ai prezzi dei componenti di un kit.

Un contratto **senza listino** è tutto negoziato: un articolo che non ha una riga sua non ha un prezzo
(`E_ARTICOLO_NON_NEGOZIATO_SU_CONTRATTO_C`).

---

### Stadio 2: la categoria del cliente

La matrice si cerca per categoria, utility, azienda e data. Una riga con la classe d'utenza chiesta vince su quella senza classe. Il listino
della matrice dà la versione in vigore alla data, e la riga il prezzo.

---

### Il componente di un kit

Vale solo se chi chiede dice di quale kit l'articolo è componente. Trovata la versione di listino, si cerca prima il prezzo del componente in
quel kit; se non c'è, quello dell'articolo da solo. Il prezzo nel kit non prende né variazioni né promo: è già il prezzo specifico per quel
contesto.

---

### La promo si decide per ultima, e vince

Il calcolo trova prima il prezzo base, poi ci mette sopra la promo, se la categoria del cliente partecipa e ce n'è una per l'articolo,
l'unità e la data. La variazione della promo **prende il posto** di quella del contratto o della categoria, e vale anche su un prezzo
negoziato. Se il prezzo base non c'è, la promo non lo crea.

Le formule e la convenzione del segno sono quelle di [vendite.promo_articoli](/dbzero/vendite/tabelle/promo_articoli): un valore negativo è
uno sconto.

---

### Quando il chiamante sa già la versione

Chi conosce la versione di listino (l'anteprima delle righe di un contratto o di un'offerta) la può indicare. Il contratto allora non si
cerca: niente eccezioni e niente variazione globale, e nel risultato il contratto è vuoto. L'origine è `CONTRATTO_LISTINO`, o
`LISTINO_BUNDLE` per un componente.

* Una versione **in bozza** è un errore (`E_PREZZO_LISTINO_VERSIONE_BOZZA`): una bozza si modifica ancora, e il prezzo non sarebbe
  riproducibile.
* ⚠️ Se l'articolo **non è** in quella versione, o la versione non esiste, il calcolo passa allo stadio 2 senza dirlo: il prezzo che esce
  può venire dal listino della categoria. Lo dice solo l'origine.

---

### Quando il chiamante sa già il contratto

È la strada di ciò che un contratto **addebita**. Il contratto non si cerca: si usa quello indicato, in qualunque stato, purché sia del
billing account della chiamata.

* Il prezzo del listino si converte alla periodicità dell'adesione a canone del contratto; il prezzo base resta quello del listino.
* Un articolo che il listino del contratto non ha è `E_PREZZO_LISTINO_RIGA_NON_TROVATA`: nessun ripiego sulla categoria.
* Chi compra lo stesso articolo con un altro documento non passa il contratto, e paga il prezzo del listino.

Versione e contratto sono alternativi: indicarli insieme è `E_PARAMETRO_INVALIDO`.

---

### ⭐ Perché la risposta è una sola

* Una versione in vigore per listino e per giorno, una riga accesa per versione, articolo e unità, una promo accesa per articolo, unità e
  giorno, una riga della matrice per categoria, utility, azienda, classe e giorno: lo tengono i vincoli delle tabelle.
* I contratti in vigore possono essere **più di uno** per lo stesso billing account e la stessa utility: il vincolo di non sovrapposizione
  guarda anche l'istanza e l'ambito, che qui non arrivano. Sceglie `vendite.fn_get_contratto_attivo`, che prende l'ultimo creato. La stessa
  funzione la usa il risolutore dell'IVA, così prezzo e aliquota di una riga vengono dallo stesso contratto.

---

### Che cosa si fotografa

La **categoria** del risultato è quella congelata sul contratto, o quella del billing account se il contratto non l'ha o non c'è. La
**classe d'utenza** è quella dichiarata sul contratto, o quella ricevuta. Servono alla riga che salva il prezzo per spiegare, dopo, come è
nato.

---

### ⚠️ Che cosa oggi non copre

* **Un prezzo vuoto che passa per risolto.** Un contratto può avere il tipo della variazione globale e non il valore: nessun vincolo tiene la
  coppia, come invece sull'offerta e sulla matrice. In quel caso il prezzo del listino esce vuoto e senza errore. Ordini e preventivi si
  fermano, perché lì il prezzo è obbligatorio; dove il prezzo può mancare (DDT, righe di contratto, eccezioni d'offerta, attività
  fatturabili) la riga resta senza prezzo in silenzio (LI-1).
* **Un prezzo negativo.** Una variazione più grande del prezzo, o un componente di kit con un prezzo negativo, danno un prezzo sotto zero, e
  il calcolo lo rende come risolto (LI-3).
* **Due eccezioni sullo stesso articolo.** Il contratto ammette un'AGGIUNTA insieme a un OVERRIDE o a un'ESCLUSIONE: gli indici unici sono
  due, uno per l'AGGIUNTA e uno per le altre eccezioni. Lo stadio 1a ne prende una senza un ordine dichiarato: con un'AGGIUNTA e
  un'ESCLUSIONE può uscire un prezzo oppure il rifiuto (LI-5).
* **Le promo di tutte le aziende.** La promo non porta l'azienda: quella scritta da una vale per i clienti di tutte (LI-2).
* **I messaggi parlano per id.** Gli errori del prezzo nominano articolo, contratto e listino con i loro identificativi, e uno parla ancora
  della «modalità C» dei contratti, che non esiste più (LI-8).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — un parametro mancante o fuori dominio, un billing account che non c'è, un contratto indicato che non c'è o è di un
  altro billing account, versione e contratto insieme. Lo solleva il nucleo.
* `E_ARTICOLO_ESCLUSO_DA_CONTRATTO` — l'articolo è un'ESCLUSIONE del contratto.
* `E_ARTICOLO_NON_NEGOZIATO_SU_CONTRATTO_C` — contratto senza listino, e nessuna riga per l'articolo.
* `E_LISTINO_VERSIONE_NON_ATTIVA` — il listino c'è, ma nessuna versione è in vigore alla data.
* `E_PREZZO_LISTINO_VERSIONE_BOZZA` — la versione indicata è in bozza.
* `E_PREZZO_LISTINO_RIGA_NON_TROVATA` — la versione c'è, ma non ha un prezzo per quell'articolo in quell'unità.
* `E_CATEGORIA_LISTINO_NON_MAPPATA` — nessuna riga della matrice per la categoria, l'utility, l'azienda e la data.
* `E_VENDITE_PRICING_ESITO_ASSENTE` — il nucleo non ha restituito nessuna riga: un'invariante interna rotta, che nessun dato dell'operatore
  provoca. Il controllo c'è perché, senza, un prezzo vuoto passerebbe per risolto.

---

### Test

* `db/pgtap/vendite/test-fn-resolve-prezzo-listino-v2-v1.sql` — gli stadi, la classe d'utenza e il ripiego senza classe, la promo.
* `db/pgtap/vendite/test-fn-resolve-prezzo-listino-v2-step24-v1.sql` — le eccezioni del contratto e la versione fissata.
* `db/pgtap/vendite/test-fn-resolve-prezzo-listino-v2-bundle-prioritario-v1.sql` — il prezzo nel kit prima di quello da solo.
* `db/pgtap/vendite/test-fn-resolve-prezzo-listino-v2-classe-da-contratto-v1.sql` — la classe d'utenza del contratto.
* `db/pgtap/vendite/test-fn-resolve-prezzo-listino-esito-v1.sql` — guscio e nucleo danno lo stesso prezzo.
* `db/pgtap/vendite/test-canoni-sconto-e-periodicita-v1.sql` — il contratto indicato: variazione globale e periodicità.
* `db/pgtap/vendite/test-righe-adesione-v1.sql` — l'adesione al prezzo del listino.

---

### Note di migrazione

* 2026-05-13 — il prezzo nel kit entra nel risolutore; la funzione separata per i compositi è stata poi ritirata.
* 2026-05-20 — chi conosce la versione di listino la può indicare.
* 2026-08-19 — il corpo passa nel nucleo, e qui resta il guscio. Ritirato `E_PREZZO_LISTINO_NON_TROVATO`, che sorvegliava un billing account
  senza categoria: la categoria è obbligatoria.
* 2026-12-16 — chi addebita un contratto lo può indicare.

---

{% include-markdown "signature-core.md" %}
