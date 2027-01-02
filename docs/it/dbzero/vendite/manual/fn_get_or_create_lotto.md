## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_or_create_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto che si ritrova o si crea
>
> Approfondimento funzioni:
>
> * [vendite.fn_create_fatturazione_lotto](/dbzero/vendite/funzioni/fn_create_fatturazione_lotto) — la creazione, quando il lotto non c'è
> * [vendite.fn_resolve_lotto_utility_emittente](/dbzero/vendite/funzioni/fn_resolve_lotto_utility_emittente) — utility ed emittente, risolti e validati
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la pipeline a lotti

---

### 🎯 Scopo Principale

Dà il lotto su cui lavora un giro di fatturazione: lo ritrova, se esiste, e controlla che sia coerente con ciò che il
chiamante ha chiesto; altrimenti lo crea. È il primo passo del runner della pipeline.

---

### Le tre strade

1. **Per id.** Il chiamante indica il lotto (rilancio, «Avanza»). Lo zero vale come «non indicato».
2. **Per marchio del giro** (`lock_batch_id`). Se un lotto con quel marchio c'è, è quello; altrimenti si passa alla terza
   strada, e il lotto nuovo prende quel marchio.
3. **Nessun riferimento**, o un marchio senza lotto: si crea.

---

### La coerenza col lotto esistente

Sul lotto ritrovato, per id o per marchio, si confronta ciò che il chiamante ha indicato: mese di competenza, utility, tipo
di documento, billing account, emittente, tipo di lotto. Il primo che non torna è un rifiuto. Il tipo di lotto si confronta
sempre: se il chiamante non lo dice, vale `MASSIVO`.

⭐ **L'emittente di un lotto esistente è quello del lotto.** Si confronta solo l'emittente che il chiamante **ha indicato**,
in modo esplicito o attraverso il billing account. Il rilancio col solo id del lotto non lo confronta con niente: senza
billing account il risolutore ripiegherebbe sull'emittente predefinito, e ogni lotto di un'altra azienda sarebbe rifiutato.

Il ripiego sull'emittente predefinito vale solo per un lotto **nuovo**, e solo lì si pretende che l'emittente sia attivo.

---

### Quando un lotto non si riusa

Un lotto si rifiuta solo se la sua corsa è `IN_ESECUZIONE` **e** lo stato operativo è `CHIUSO`. Il rifiuto porta come
bersaglio il lotto, perché l'operatore in quel momento sta lanciando un'emissione e non è sul lotto: deve poterlo aprire.

Un lotto in esecuzione e ancora aperto passa: a rifiutare il secondo avvio è il runner.

---

### ⚠️ Che cosa oggi non copre

* **Il lotto che non c'è risponde col codice sbagliato.** Un id inesistente, o fuori dal perimetro di chi agisce, solleva
  `E_VALORE_MANCANTE` («indicare un valore») invece di `E_LOTTO_NON_TROVATO` (LO-3).
* **Il confronto tace se il lotto ha la dimensione vuota.** Billing account e utility del lotto possono essere vuoti. Se il
  chiamante indica un billing account e il lotto non ne ha uno, non c'è nessun rifiuto: torna quel lotto, che non è ristretto
  al billing account chiesto. Lo stesso vale per l'utility (LO-4).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — tipo di lotto diverso da `MASSIVO` e `GIORNALIERO`, o un id negativo.
* `E_LOTTO_PARAMETRO_NON_COERENTE` — un parametro indicato non è quello del lotto.
* `E_LOTTO_NON_RIUTILIZZABILE` — in esecuzione e già chiuso.
* `E_VALORE_MANCANTE` — il lotto indicato per id non si legge (vedi sopra).
* Dal risolutore e dalla creazione: i codici delle due funzioni collegate.

---

### Test

* `db/pgtap/vendite/test-fn-get-or-create-lotto-emittente.sql` — riuso per id e per marchio, rifiuto su emittente diverso,
  rifiuto del lotto in esecuzione e chiuso.
* `db/pgtap/vendite/test-lotto-rilancio-emittente-del-lotto-v1.sql` — il rilancio col solo id su un emittente non predefinito, e
  il predefinito sul lotto nuovo.

---

### Note di migrazione

* 2026-10-22 — su un lotto esistente si confronta solo l'emittente indicato dal chiamante; prima il rilancio per id di un
  lotto di un emittente non predefinito veniva rifiutato.

---

{% include-markdown "signature-core.md" %}
