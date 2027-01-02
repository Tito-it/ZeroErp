## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_limite_emissione_default`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — il catalogo da cui si legge il valore
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, che può dichiarare un limite suo
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_pavimento_emissione](/dbzero/vendite/funzioni/fn_get_pavimento_emissione) — chi la chiama, quando il registro non dichiara un limite
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — fa la stessa scelta sul fuso orario
> * [script.fn_get_parameter_full](/dbzero/script/funzioni/fn_get_parameter_full) — il lettore generico dei parametri, che qui non si usa
>
> Guide:
>
> * [Configurazione e gestione dei parametri](/guide/configurazione-e-gestione-parametri) — la cascata dei parametri

---

### 🎯 Scopo Principale

Legge dal catalogo dei parametri il valore di un limite di emissione e lo restituisce come numero.

Serve i due codici che governano il termine di emissione, quando il registro non ne dichiara uno suo:
`VENDITE_LIMITE_EMISSIONE_IMMEDIATA_GIORNI` e `VENDITE_LIMITE_EMISSIONE_DIFFERITA_GIORNO_MESE`.

---

### ⭐ Una funzione per due letture

Il limite si legge due volte, e con gli stessi tre modi di sbagliare: parametro assente, valore vuoto, valore non
numerico. Una sede sola evita due blocchi gemelli che possono divergere.

⛔ **Non è un lettore generico di parametri**, e non va usata come tale. Il lettore generico esiste già.

---

### ⛔ Legge il valore di default nudo, senza la cascata

Il lettore generico risolve la cascata utente, categoria cliente, gruppo, emittente, funzione, default. Qui quella
cascata sarebbe il difetto: darebbe **allo stesso documento** limiti diversi secondo chi lo genera, cioè il problema
che il limite di emissione chiude.

L'unico posto in cui il limite si può cambiare è il **registro**, che è un fatto del sezionale e non di chi ci lavora.

⚠️ È la stessa scelta, e la stessa ragione, di `script.fn_data_operativa` per il fuso orario. Chi la «correggesse» verso
il lettore generico riaprirebbe il buco.

---

### ⛔ Tre guasti, e tutti e tre fermano

| Guasto | Perché può succedere |
| --- | --- |
| il parametro non c'è | mentre il database si aggiorna, le funzioni arrivano prima dei dati del catalogo |
| il valore è vuoto | la colonna è obbligatoria, ma niente vieta una stringa vuota |
| il valore non è un numero | è un campo di testo: ci si può scrivere qualunque cosa |

Il codice è lo stesso, `E_CONFIG_MANCANTE`, perché a rimediare è sempre chi amministra la configurazione. La frase nomina
il parametro; nel terzo caso nomina anche il **valore**, che è l'unica cosa che dice dov'è l'errore di battitura.

⛔ Senza il controllo sul formato, la conversione in numero solleverebbe un errore grezzo di PostgreSQL, che arriverebbe
al backend senza traduzione. Per la stessa ragione si accettano da una a quattro cifre: un valore assurdo produce la
frase, e non un errore di intervallo.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — codice del parametro assente o vuoto: lo produce solo un chiamante rotto.
* `E_CONFIG_MANCANTE` — parametro assente, vuoto o non numerico.

---

### Test

* `db/pgtap/vendite/test-limite-emissione-v1.sql` — il valore di default usato dal pavimento, e il valore non numerico
  che solleva.

---

{% include-markdown "signature-core.md" %}
