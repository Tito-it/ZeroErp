## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_registro_id`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.tipi_doc_fiscale_registri](/dbzero/vendite/tabelle/tipi_doc_fiscale_registri) — il collegamento fra tipo documento, natura e registro
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, con la sua azienda e la sua utility
> * [config.tipi_doc_fiscale](/dbzero/config/tabelle/tipi_doc_fiscale) — il vocabolario dei tipi documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_lookup_registro_id](/dbzero/vendite/funzioni/fn_lookup_registro_id) — la ricerca, che non solleva mai
> * [vendite.fn_get_registro_documento](/dbzero/vendite/funzioni/fn_get_registro_documento) — la stessa domanda per le altre famiglie di documento
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — registri e famiglie di documento

---

### 🎯 Scopo Principale

Dà il registro e la serie su cui numerare una fattura, dal tipo documento e dalla natura, e si ferma se non si risolvono.

È la funzione di chi **scrive**. Chi deve solo sapere, per esempio una lista che mostra una previsione, usa
`vendite.fn_lookup_registro_id`, che in mancanza risponde vuoto.

---

### La ricerca sta tutta nel lettore

Questa funzione non cerca niente da sé: chiama il lettore e trasforma una risposta vuota in un errore. La regola è
quella:

1. il registro dell'azienda dedicato a quella **utility**;
2. in mancanza, il registro dell'azienda che vale per **tutte** le utility.

L'**azienda** è sempre esatta. Il parametro si può omettere nella chiamata, ma senza azienda non si trova nessun
registro. La **natura**, se manca, è la fattura.

---

### ⚠️ La natura è un filtro esatto, non un ripiego

Se per la nota di credito non c'è un collegamento, la risposta è `E_CONFIG_MANCANTE`. Ripiegare sulla fattura emetterebbe
una nota di credito nel registro delle fatture, in silenzio.

Il lettore restituisce anche la natura risolta: è così che qui si distingue «natura non risolta» da «registro non
trovato» senza rifare il calcolo.

---

### La serie esce insieme al registro

È il collegamento a saperla. Serve quando due nature devono numerare separate **dentro** lo stesso registro.

⚠️ Esce com'è scritta sul collegamento: vuota vuol dire «vale la serie predefinita del registro», e la risolve chi
numera. Sostituirla qui scriverebbe il default dentro la colonna della serie delle fatture, dove oggi c'è vuoto.

⭐ «Registro proprio o serie dedicata?» diventa così una scelta di configurazione, che appartiene all'azienda:

| Il collegamento dice | Effetto |
| --- | --- |
| stesso registro, con una serie | le note di credito numerano in una serie a parte dentro il registro delle fatture |
| un altro registro | un sezionale proprio, con contatore e politica di azzeramento suoi |

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — tipo documento assente o non positivo. È un errore tecnico: il tipo arriva da
  un'attività già approvata, dove è obbligatorio, quindi un vuoto è un guasto del programma e non una dimenticanza.
* `E_CONFIG_MANCANTE` — natura non risolta, oppure nessun registro per quella coppia, azienda e utility.

---

### Test

* `db/pgtap/vendite/test-registro-documento-previsto-v1.sql` — solleva dove il lettore tace, e dà lo stesso registro del
  lettore.
* `db/pgtap/vendite/test-registri-per-emittente-v1.sql` — il registro trovato è dell'azienda giusta.
* `db/pgtap/vendite/test-registro-fattura-nasce-con-emittente-v1.sql` — un'azienda appena nata risolve ogni coppia.

---

{% include-markdown "signature-core.md" %}
