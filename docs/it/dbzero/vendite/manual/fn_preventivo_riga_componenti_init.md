## 📘 Documentazione Concettuale – Funzione `vendite.fn_preventivo_riga_componenti_init`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — la tabella che riempie
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta da cui parte
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_riga_componenti_preview](/dbzero/vendite/funzioni/fn_preventivo_riga_componenti_preview) — l'anteprima, prima di salvare la riga
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — di quali componenti è fatto il kit a una data
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il prezzo di ogni componente
> * [vendite.fn_componente_override](/dbzero/vendite/funzioni/fn_componente_override) — il prezzo dato da chi chiama
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — articoli compositi e distinta
> * [Gestione listini](/guide/gestione-listini) — come si trova il prezzo

---

### 🎯 Scopo Principale

Crea i componenti di una riga di preventivo che vende un kit: uno per ogni legame della distinta in vigore alla data indicata, ciascuno col
suo prezzo.

Restituisce quanti componenti ha inserito.

---

### Quando non fa niente

* **L'articolo non è un kit**: la riga ha il suo prezzo e nessun componente.
* **I componenti ci sono già**: una seconda chiamata non duplica e non ricalcola.

In tutti e due i casi restituisce zero, senza errore.

---

### ⭐ Entrano tutti i componenti, e nascono attivi

La composizione del kit non si sceglie sulla riga: la dice la distinta. Entrano tutti i legami attivi e in vigore alla data, obbligatori e
opzionali, e **nascono tutti attivi**. Un opzionale si spegne dopo, sulla riga.

Come il componente si vedrà in fattura non conta: l'esposizione è una regola di presentazione, non un filtro.

---

### Da dove viene il prezzo

* **Da chi chiama**, se per quel componente lo ha indicato. Può dare il solo prezzo, e l'origine è `MANUALE`. Oppure il prezzo con la sua
  provenienza (origine, versione e riga di listino, contesto): serve a chi copia i componenti da un altro documento, e non deve far
  passare per scritto a mano un prezzo che viene da un listino.
* **Dal listino**, altrimenti. Il resolver riceve anche l'articolo del kit, così un prezzo riservato a quel componente dentro quel kit
  vince sul suo prezzo da solo.

⚠️ **Se il listino non ha un prezzo, la funzione si ferma** e passa l'errore del resolver **col suo codice**. Non lo traduce in un generico
«listino mancante»: il motivo può essere un altro, e chi legge deve vederlo.

Nel giro normale non succede: l'operatore ha già visto l'anteprima, e per i componenti senza prezzo ne ha scritto uno.

---

### Che cosa resta scritto accanto al prezzo

Il contesto registra le condizioni con cui il prezzo è stato trovato: azienda, data, cliente, utility e i dati del resolver. Se il prezzo
lo ha dato chi chiama, il contesto lo dice.

La quantità e l'unità di misura sono quelle **del componente**, non del kit: un kit può contenere pezzi, metri e ore.

---

### Il prezzo della riga

Lo ricalcola il trigger dei componenti a ogni inserimento: la somma dei componenti attivi, ciascuno per il suo coefficiente.

---

### ⚠️ Che cosa oggi non copre

* **Il prezzo zero di un componente obbligatorio dice la cosa sbagliata.** È rifiutato, ma quando il prezzo arriva da chi chiama la frase è
  «Parametro non valido» seguita dall'identificativo della riga, e il motivo vero resta solo nel contesto dell'errore. Lo stesso divieto
  nel trigger della tabella ha il suo codice, `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` (PR-8).
* **La data non è controllata.** Senza una data la distinta non ha legami, e l'errore parla di un kit senza componenti, non della data che
  manca (PR-8).

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PARAMETRO_INVALIDO` | riga o emittente assente, zero o negativo; prezzo zero dato da chi chiama su un componente obbligatorio |
| `E_PREVENTIVO_RIGA_NON_TROVATA` | la riga non esiste o non è visibile |
| `E_DOC_COMPOSITO_BOM_VUOTA` | il kit non ha componenti in vigore alla data |

In più passano, col loro codice, gli errori del resolver dei prezzi e quelli dei guard della tabella dei componenti.

---

### Test

* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — la tabella, i suoi trigger e l'init.
* `db/pgtap/vendite/test-fn-init-componenti-jsonb-override-v1.sql` — il prezzo dato da chi chiama.
* `db/pgtap/vendite/test-provenienza-prezzo-copie-v1.sql` — il prezzo con la sua provenienza.
* `db/pgtap/catalogo/test-distinta-alla-data-v1.sql` — la distinta letta dalla sede unica.

---

### Note di migrazione

* 2026-05-13 — un componente esposto o nascosto in fattura entra comunque: prima entravano solo gli esposti.
* 2026-08-07 — l'errore del resolver passa col suo codice; prima qualunque errore diventava `E_DOC_COMPONENTE_LISTINO_MANCANTE`. La riga
  inesistente ha un codice suo.

---

{% include-markdown "signature-core.md" %}
