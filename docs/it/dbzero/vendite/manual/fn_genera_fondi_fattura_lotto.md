## 📘 Documentazione Concettuale – Funzione `vendite.fn_genera_fondi_fattura_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.tipi_fondi_fattura](/dbzero/vendite/tabelle/tipi_fondi_fattura) — il tipo di fondo, cercato per codice interno
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_scope_fatture_lotto](/dbzero/vendite/funzioni/fn_get_scope_fatture_lotto) — lo scope del lotto
> * [vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source) — la generazione per chiave
> * [vendite.fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile) — se una fattura merita un fondo
> * [vendite.fn_applica_fondi_lotto](/dbzero/vendite/funzioni/fn_applica_fondi_lotto) — la sorella, che applica i fondi
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — lo step EMESSA e i suoi task

---

### 🎯 Scopo Principale

Genera in una chiamata sola gli atti di fondo che servono alle fatture di un lotto: dal lotto ricava le chiavi distinte, e per
ognuna crea i fondi delle fatture precedenti «di minimo».

Restituisce quante fatture ha guardato, quante chiavi distinte ne ha ricavato, quanti fondi ha creato.

---

### ⭐ Una volta per chiave, non per fattura

La generazione non riceve una fattura: riceve una **chiave** (billing account, utility, tipo di documento, emittente, valuta), e ogni
chiamata riesamina tutte le sorgenti di minimo di quella chiave. Ripeterla per ogni fattura con la stessa chiave rifarebbe la
stessa ricerca per non creare niente, perché l'atto è unico.

*Chi itera sulle fatture per passare una chiave sta iterando sull'oggetto sbagliato.*

Il conteggio delle chiavi esiste per rendere questo **osservabile**: senza quel numero un test non potrebbe verificarlo.

---

### ⚠️ Prende il codice interno, non l'id del tipo di fondo

Il parametro arriva dalla configurazione del task, ed è una stringa. Con l'id il chiamante dovrebbe fare prima una ricerca sua. Il codice si
cerca fra i tipi attivi, e uno sconosciuto è un errore.

⛔ Il parametro non ha un valore predefinito: il ripiego lo risolve già il chiamante, e un valore predefinito aprirebbe la strada a
chiamate ambigue.

---

### La validazione precede la scrittura

1. i **parametri**, prima di leggere qualunque cosa;
2. il **tipo di fondo**: un codice sbagliato si scopre subito;
3. lo **scope** e la sua validazione, dentro `vendite.fn_get_scope_fatture_lotto`;
4. la **generazione** sulle chiavi distinte.

⭐ L'ordine degli ultimi due è una garanzia: se una fattura del lotto ha lo scope incompleto nessun fondo nasce, nemmeno per le fatture sane
dello stesso lotto.

---

### Tutto o niente

Una funzione è una sola istruzione, quindi una sola transazione: il giro non può restare a metà, **nemmeno se chiamato fuori dalla
pipeline**. La garanzia non dipende da come il chiamante scrive la query.

---

### Cosa non fa

Non decide **se** una fattura meriti un fondo: lo dice `vendite.fn_fondo_fattura_proponibile`, attraverso la generazione per chiave. Questa
funzione porta soltanto il lotto fino alla chiave: è **orchestrazione**, non una regola.

---

### ⚠️ Che cosa oggi non copre

* **Accetta qualunque tipo di fondo attivo, ma il resto della catena ne conosce uno.** Con un tipo diverso da `F_F_ADD_ACC` gli atti nascono e
  si possono applicare, ma il sync contabile, il reset e l'elenco dei fondi da decidere non li seguono (FO-3).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto mancante o non positivo, codice del tipo vuoto.
* `E_TIPO_FONDO_NOT_FOUND` — nessun tipo attivo con quel codice interno.
* `E_LOTTO_NON_TROVATO`, `E_PIPELINE_SCOPE_INCOMPLETE` — dallo scope del lotto.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura-lotto.sql` — il giro una volta per chiave, la seconda corsa che non aggiunge niente, lo scope incompleto che
  non crea nessun fondo, i codici rifiutati, il lotto vuoto.

---

### Note di migrazione

* 2026-08-15 — prende il posto della query che il backend scriveva da sé, una chiamata per ogni fattura
  (brief-db-fondo-fattura-ricalcolo-e-governo).

---

{% include-markdown "signature-core.md" %}
