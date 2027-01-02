## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_preventivi_default_valuta`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la tabella su cui è montato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — la prima fonte della valuta
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — la seconda
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_valuta_id](/dbzero/vendite/funzioni/fn_get_valuta_id) — la regola di risoluzione
> * [vendite.trgfn_contratti_default_valuta](/dbzero/vendite/funzioni/trgfn_contratti_default_valuta) — il gemello del contratto
> * [vendite.trgfn_offerte_commerciali_default_valuta](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_default_valuta) — il gemello dell'offerta

---

### 🎯 Scopo Principale

Assegna la valuta a un preventivo che nasce senza indicarla.

La regola non è scritta qui: la cerca `vendite.fn_get_valuta_id`, prima sul billing account, poi sull'azienda che emette, infine sul
gestore. Preventivi, offerte e contratti hanno ciascuno il suo trigger, con la stessa regola: un documento di vendita non nasce senza
valuta, e la valuta non dipende da chi lo crea.

---

### Una valuta indicata vince sempre

Se chi inserisce la indica, il trigger non fa niente. È il caso normale quando il backend l'ha già risolta, e quello della revisione, che
copia la valuta del preventivo di partenza.

---

### ⚠️ Solo alla nascita

Su un preventivo che esiste già il trigger non scatta: togliere la valuta non la fa ricalcolare.

---

### ⚠️ Se nessuno dice la valuta, il preventivo non nasce

Esaurite le tre fonti, la risoluzione solleva un errore invece di lasciare il campo vuoto. È voluto: un documento senza valuta è un
documento senza importi.

Va saputo quando si prepara un ambiente nuovo. Finché il gestore non ha la sua valuta, un preventivo il cui cliente e la cui azienda non ce
l'hanno non si può creare, e l'errore parla di configurazione mancante, non del preventivo.

---

### Codici errore

* `E_CONFIG_MANCANTE` — da `vendite.fn_get_valuta_id`: nessuna valuta per billing account, azienda e gestore.

---

### Test

* `db/pgtap/vendite/test-trgfn-documenti-default-valuta.sql` — le tre fonti nell'ordine, e la valuta indicata che vince, sui tre documenti.

---

{% include-markdown "signature-core.md" %}
