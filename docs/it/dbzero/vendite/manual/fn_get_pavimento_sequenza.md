## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_pavimento_sequenza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori, con l'ultima data numerata
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — la serie predefinita
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_pavimento_data_documento](/dbzero/vendite/funzioni/fn_get_pavimento_data_documento) — la composizione coi perimetri
> * [vendite.fn_get_pavimento_emissione](/dbzero/vendite/funzioni/fn_get_pavimento_emissione) — l'altro pavimento
> * [vendite.fn_calcola_data_documento](/dbzero/vendite/funzioni/fn_calcola_data_documento) — la data di nascita di una fattura
> * [vendite.fn_get_data_minima_numerabile_lotto](/dbzero/vendite/funzioni/fn_get_data_minima_numerabile_lotto) — la data minima di un lotto
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — il numero che non torna indietro nel tempo

---

### 🎯 Scopo Principale

Dice la data dell'ultimo documento numerato su un registro e una serie: sotto quella, la sequenza non accetta altri numeri.

Vuoto vuol dire **nessun pavimento**: da quella sequenza non è ancora uscito niente, e qualunque data va bene.

---

### È una delle due primitive

| Funzione | Che cosa guarda | Domanda |
| --- | --- | --- |
| questa | la sequenza già emessa | «questo numero può venire dopo quelli che ci sono?» |
| `vendite.fn_get_pavimento_emissione` | il termine di emissione | «questo documento si può ancora mandare?» |
| `vendite.fn_get_pavimento_data_documento` | tutte e due | «qual è la prima data ammessa, e perché?» |

⚠️ Questa funzione risponde per **qualunque** registro. Che l'ordine delle date sia una regola lo decide chi la usa: vale
solo per le famiglie che presidiano la data, oggi la fattura. Per le altre la composizione non la interroga nemmeno.

---

### ⛔ La serie si risolve come la risolve chi numera

Quella passata, altrimenti quella predefinita del registro, altrimenti vuota. È la stessa risoluzione di chi assegna il
numero e dei verbi della correzione. Se una divergesse cercherebbe un contatore che non esiste, e risponderebbe «nessun
vincolo»: la risposta più permissiva proprio dove il cancello rifiuta. Le fatture da numerare di solito non dichiarano una
serie, quindi la serie del registro è il caso normale.

⛔ La serie non ha un valore predefinito nella chiamata: dimenticarla vorrebbe dire leggere un'altra sequenza. Vuota resta
legittima, e vuol dire «quella del registro».

---

### Da dove legge

* **Dal contatore, non dalle fatture.** Il contatore non ha regole di visibilità per riga, quindi la risposta è completa
  per chiunque. Dalle fatture, chi ne vede solo una parte leggerebbe un pavimento più basso del vero.
* **Attraverso gli anni.** Altrimenti un documento retrodatato al 31 dicembre aprirebbe un numero in un anno già chiuso.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — registro assente o non positivo.
* `E_CONFIG_MANCANTE` — registro inesistente.

---

### Test

* `db/pgtap/vendite/test-registri-progressivi.sql` — la serie risolta dal registro, le due serie indipendenti, il
  pavimento a cavallo d'anno.

---

### Note di migrazione

* 2026-08-26 — si chiamava `fn_get_data_minima_numerabile`. Il nome è cambiato quando è nato il secondo pavimento: la
  «data minima» è la composizione, non questa metà. La funzione per lotto tiene invece il nome vecchio, che è un contratto
  col backend.

---

{% include-markdown "signature-core.md" %}
