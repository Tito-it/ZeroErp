## 📘 Documentazione Concettuale – Funzione `script.fn_check_annullo_movimento_titolo_iva`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro plafond, la riga che si vuole annullare
>
> Approfondimento viste:
>
> * [anagrafiche.vw_stiva_movimenti_dettaglio](/dbzero/anagrafiche/views/vw_stiva_movimenti_dettaglio) — il dettaglio del registro, che spegne il pulsante col primo motivo
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_annulla_movimento_titolo_iva](/dbzero/anagrafiche/funzioni/fn_annulla_movimento_titolo_iva) — il verbo, che solleva il primo motivo
> * [anagrafiche.trgfn_stiva_movimenti_guard_annullo](/dbzero/anagrafiche/funzioni/trgfn_stiva_movimenti_guard_annullo) — il guard della riga di annullo, idem
> * [script.fn_check_accredito_annullabile](/dbzero/script/funzioni/fn_check_accredito_annullabile) — la stessa forma, per l'annullo di un accredito

---

### 🎯 Scopo Principale

Elenca i motivi per cui un movimento del registro plafond IVA non si può annullare. Risponde `[]` se si può; non
scrive e non solleva errori di dominio.

Quando l'annullo non si può fare, l'operatore deve trovare il pulsante già spento col motivo, non scoprirlo premendo.
Servono quindi due lettori della stessa regola, il dettaglio che spegne il pulsante e il verbo che rifiuta, e tutti e
due chiamano questa funzione: la regola sta scritta in un posto solo e non può divergere.

---

### I motivi, in ordine

Tutti i motivi portano lo stesso codice, `E_TITOLO_IVA_ANNULLO_NON_AMMESSO`; li distingue la `reason`.

| `reason` | Quando |
| --- | --- |
| `MOVIMENTO_NON_TROVATO` | il movimento indicato non esiste |
| `NON_FORZATURA` | è il riflesso di una fattura o di una nota di credito: si corregge dal documento, con una nota di credito |
| `RIGA_DI_ANNULLO` | è esso stesso l'annullo di un'altra riga: un annullo non si annulla, se la forzatura serve ancora se ne scrive una nuova |
| `GIA_ANNULLATO` | esiste già una riga che lo annulla |
| `PLAFOND_NEGATIVO` | annullarlo porterebbe l'usato del titolo sotto zero |

⚠️ L'ordine è il contratto: il dettaglio mostra il primo motivo e il verbo solleva il primo. Se divergesse, il tooltip
direbbe una cosa e l'errore un'altra.

I primi due motivi chiudono la risposta: i successivi leggono il movimento, e senza movimento, o su un tipo che non si
annulla comunque, direbbero il falso. Gli ultimi tre invece si sommano.

Ogni motivo porta i quattro campi della famiglia `fn_check_*` e `valori`, i pezzi della frase che il verbo passa al
lanciatore d'errore (il tipo di titolo e la data del movimento): stanno accanto al motivo perché la frase non si
ricomponga in due posti diversi. Le `reason_key` stanno sotto `anagrafiche.titoli_iva.annullo_blocco.*`.

---

### ⭐ L'usato sotto zero è un motivo, non un errore che arriva dopo

Annullare una forzatura riduce l'usato, quindi di norma passa. Ma se nel frattempo le note di credito hanno superato le
fatture, togliere la forzatura porterebbe la somma sotto zero, e l'accumulatore rifiuterebbe con
`E_TITOLO_IVA_UTILIZZATO_NEGATIVO`: vero, ma in quel momento non spiega né che cosa è successo né che cosa si può fare.

La somma si calcola senza quel movimento, che è esattamente ciò che l'accumulatore troverebbe dopo aver sommato il
contro-movimento.

---

### ⛔ `SECURITY DEFINER`: «non esiste» vuol dire davvero non esiste

Il registro ha la row security per emittente, e la funzione deve leggere il movimento per sapere di che tipo è. Girando
come chi chiama non distinguerebbe «la riga non esiste» da «non la vedo», mentre la chiave esterna della riga di
annullo, che scavalca sempre la row security, accetterebbe lo stesso riferimento: le due strade divergerebbero in
silenzio.

Il perimetro non si perde: il verbo resta `INVOKER`, e la scrittura della riga di annullo passa comunque dalla policy.
Qui si scavalca la row security per una lettura di coerenza, non per una scrittura. Il `search_path` è fissato, come in
ogni funzione `SECURITY DEFINER`.

---

### ⛔ Non conia codici

I motivi nominano codici già a catalogo. Se per scriverla servisse un codice nuovo, il difetto sarebbe a monte: il verbo
starebbe rifiutando senza saper dire perché.

---

### Codici errore

* `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` — l'id del movimento manca o non è positivo: è un chiamante rotto, non un
  motivo di dominio. È il codice di invocazione dell'annullo, lo stesso dei guard di parametro della madre.

I motivi non si sollevano: il codice `E_TITOLO_IVA_ANNULLO_NON_AMMESSO` lo solleva il verbo, col primo motivo.

---

### Test

* `db/pgtap/anagrafiche/test-stiva-movimenti-annullo-v1.sql` — i motivi e il loro ordine, e la lettura da proprietario:
  la riga non si vede da un perimetro cieco e la funzione la vede lo stesso. Quel caso salta, e lo dichiara, quando il
  test gira da un ruolo a cui la row security non si applica: lì asserire sarebbe verde per costruzione. Copre anche il
  rifiuto dell'id mancante o non positivo.

---

### Note di migrazione

* 2026-08-31 — nasce con l'annullo delle forzature del registro plafond, dalla decisione del 2026-08-30 che il pulsante
  si spenga col motivo. Cantiere: `brief-db-titoli-iva-movimenti-annullo`.
* 2026-08-31 — la `reason` `RIGA_DI_ANNULLO` si chiamava `E_UN_ANNULLO`: col prefisso `E_` il cancello dei codici
  errore la leggeva come un codice. La regola è in [linee-guida-sql](/linee-guida-sql).
* 2026-12-20 — l'id mancante o non positivo solleva `E_PARAMETRO_INVALIDO`. Prima sollevava
  `E_TITOLO_IVA_ANNULLO_INCOERENTE`, che nel catalogo spiega un'altra causa: la riga di annullo che non corrisponde al
  movimento che annulla.
* 2026-12-22 — l'id mancante o non positivo solleva `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `TECNICO`.
  `E_PARAMETRO_INVALIDO` è un errore del dato (400) e su un chiamante rotto mandava a cercare un campo che non c'è; il
  codice di invocazione lo condivide con la madre.

---

{% include-markdown "signature-core.md" %}
