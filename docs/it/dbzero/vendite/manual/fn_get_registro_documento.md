## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_registro_documento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — le famiglie di documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_lookup_registro_documento](/dbzero/vendite/funzioni/fn_lookup_registro_documento) — la ricerca, che non solleva mai
> * [vendite.fn_get_registro_id](/dbzero/vendite/funzioni/fn_get_registro_id) — la stessa domanda per la fattura
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — chi la usa per numerare
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — registri e famiglie di documento

---

### 🎯 Scopo Principale

Dà il registro su cui un documento deve prendere il numero, dalla sua famiglia e dall'azienda che lo emette, e se non c'è
si ferma.

Con il registro restituisce la sua serie predefinita.

---

### Una che cerca, una che pretende

* Chi deve solo **sapere** se un registro c'è, per esempio una lista o una maschera, usa
  `vendite.fn_lookup_registro_documento` e accetta un «non c'è» come risposta.
* Chi sta **scrivendo un documento** usa questa. Lì «non c'è» vuol dire un documento che nasce senza numero, o con un
  numero di una serie non sua.

⭐ Tenerle separate evita una funzione sola che a volte tace e a volte blocca, e chi la chiama che non ricorda quale delle
due cose farà. La regola della ricerca sta tutta nella prima.

---

### Perché fermare è il verso giusto

Un'azienda senza registro per quel tipo di documento è una **configurazione incompleta**. Lasciandola passare il problema
comparirebbe molto dopo, in stampa o in un controllo di sequenza, quando ricostruire che cosa è successo costa molto di
più. Così si scopre al primo documento, con una frase che nomina la famiglia.

Un'azienda nuova riceve i suoi registri da sé, quando nasce
([vendite.fn_provision_registri](/dbzero/vendite/funzioni/fn_provision_registri)).

---

### ⛔ La fattura non passa da qui

Il registro di una fattura dipende dal tipo documento e dalla natura, e lo sceglie un'altra funzione. Qui la famiglia
`FATTURA` è **rifiutata**. Una risposta sarebbe il primo registro di fatture dell'azienda: plausibile, e per una nota di
credito sbagliato, in silenzio.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — famiglia `FATTURA`, oppure azienda assente. Sono errori di chi ha scritto la chiamata,
  non di una persona.
* `E_CONFIG_MANCANTE` — nessun registro acceso per quella famiglia e quell'azienda.

---

### Test

* `db/pgtap/vendite/test-registri-motore-trasloco-v1.sql` — solleva senza registro, rifiuta la fattura, e due aziende
  ripartono ciascuna da 1.

---

{% include-markdown "signature-core.md" %}
