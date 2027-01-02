## 📘 Documentazione Concettuale – Tabella `vendite.preventivi_righe_componenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — la riga del kit
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — il legame della distinta da cui nasce
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica che approva un prezzo
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_riga_componenti_init](/dbzero/vendite/funzioni/fn_preventivo_riga_componenti_init) — crea i componenti
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il componente deve stare nella distinta
> * [script.trgfn_componenti_guard_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_guard_obbligatorio) — un obbligatorio non si spegne
> * [script.trgfn_componenti_check_prezzo_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_check_prezzo_obbligatorio) — un obbligatorio non vale zero
> * [script.trgfn_componenti_calcola_quantita](/dbzero/script/funzioni/trgfn_componenti_calcola_quantita) — la quantità del componente
> * [script.trgfn_componenti_propaga_qta](/dbzero/script/funzioni/trgfn_componenti_propaga_qta) — il cambio di quantità del kit
> * [script.trgfn_componenti_ricalcola_padre](/dbzero/script/funzioni/trgfn_componenti_ricalcola_padre) — il prezzo del kit
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — il componente fermo in attesa del prezzo
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — il controllo prima di emettere e accettare
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — articoli compositi e distinta
> * [Gestione listini](/guide/gestione-listini) — il prezzo e la sua approvazione

---

### 🎯 Scopo Principale

Sono i componenti di un kit venduto su un preventivo, ciascuno col **suo prezzo**, che si può trattare uno per uno.

Il prezzo del kit sulla riga è la somma dei suoi componenti.

---

### Quando la riga ha componenti

Dipende solo dall'articolo:

* **articolo composito**: tanti componenti quanti sono i legami della distinta in vigore alla data del preventivo;
* **articolo semplice**: nessuno. La riga ha il suo prezzo.

Come il componente si vedrà in fattura non conta: nascosto, descrittivo o valorizzato è una regola di presentazione della fattura, e un
componente nascosto sta qui come gli altri.

---

### ⭐ La composizione è una fotografia

La distinta dice di che cosa è fatto il kit quando il componente nasce. Il coefficiente si copia qui: se il catalogo cambia dopo, il
preventivo non si muove. Un legame chiuso a catalogo non impedisce di correggere il prezzo di un componente che c'è già.

Il componente deve appartenere alla distinta dell'articolo della riga, e compare una volta sola per riga. L'articolo del componente è
ripetuto qui accanto al legame, per trovarlo senza passare dalla distinta: un guard garantisce che siano lo stesso.

---

### Il prezzo del kit lo scrive il database

È la somma dei componenti **attivi**, ciascuno moltiplicato per il suo coefficiente. Si ricalcola a ogni modifica. ⛔ Un prezzo scritto a mano
sulla riga del kit non regge: al primo cambio di un componente viene riscritto.

La quantità del componente è il coefficiente per la quantità del kit, e segue la riga quando quella cambia. L'unità è quella **del
componente**: un kit può contenere pezzi, metri e ore.

---

### Obbligatori e opzionali

* Un componente **obbligatorio** fa sempre parte del kit: non si spegne, non si cancella da solo e non ammette prezzo zero. Per escluderlo si
  cambia la distinta a catalogo.
* Un componente **opzionale** nasce attivo e si può spegnere. Spento resta nella tabella, così si può riaccendere, e non conta nel prezzo del
  kit. Può valere zero.

Un prezzo negativo è ammesso per tutti: è uno sconto o un abbuono.

---

### Il prezzo di un componente

* L'operatore lo può cambiare, se è autorizzato, dentro i limiti di sconto e maggiorazione.
* Fuori dai limiti il prezzo chiede un'approvazione. In attesa, il componente è fermo.
* Un componente **attivo** in attesa o rifiutato, su una riga attiva, ferma il preventivo: non si emette e non si accetta. Uno spento non
  conta: resterebbe rifiutato per sempre, e bloccherebbe il documento senza rimedio.

Accanto al prezzo ci sono l'origine, il listino e il contesto con cui è stato trovato. Se il prezzo cambia e nessuno dichiara una
provenienza nuova, diventa `MANUALE`.

---

### ⭐ In commessa passa il prezzo trattato

Un kit di servizi entra in commessa **componente per componente**: una riga di commessa per ogni componente attivo, col prezzo scritto qui. Il
listino non si rilegge. Il cliente paga ciò che ha accettato, anche se il listino è cambiato.

Verso l'ordine non è così: vedi in fondo.

---

### Quando si toccano

Solo finché il preventivo è in bozza. Cancellare la riga del kit cancella i suoi componenti, obbligatori compresi.

---

### ⚠️ Che cosa oggi non copre

* **Sull'ordine i componenti spenti tornano accesi.** Lo smistamento verso l'ordine ricrea i componenti dalla distinta: uno spento rinasce
  attivo col prezzo di listino, e uno a prezzo zero prende il prezzo di listino (PR-3).

---

### Codici errore

I più frequenti fra quelli che la tabella solleva.

| Codice | Quando |
| --- | --- |
| `E_DOC_RIGA_NON_COMPOSITO` | la riga non vende un kit |
| `E_DOC_COMPONENTE_NON_BOM`, `E_DOC_COMPONENTE_ID_INCOERENTE` | il componente non è della distinta dell'articolo, o l'articolo indicato non è il suo |
| `E_DOC_COMPONENTE_BOM_NON_VALIDA` | il legame non è in vigore alla data del preventivo; si chiede solo quando il componente nasce o cambia legame |
| `E_DOC_COMPONENTE_OBBLIGATORIO` | si spegne o si cancella un obbligatorio |
| `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` | prezzo zero su un obbligatorio |
| `E_COMPONENTE_PREZZO_PENDENTE` | si modifica un componente col prezzo in attesa |

---

### Test

* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — struttura, trigger e calcoli.
* `db/pgtap/vendite/test-componenti-prezzo-in-attesa-e-obbligatorio-v1.sql` — il componente fermo e l'obbligatorio, su tutte le famiglie.
* `db/pgtap/vendite/test-componenti-propaga-qta-da-operativa-v1.sql` — la quantità che segue la riga.
* `db/pgtap/vendite/test-preventivi-approvazione-prezzo.sql` — l'approvazione del prezzo.

---

### Note di migrazione

* 2026-05-13 — la tabella tiene tutti i componenti; prima solo quelli esposti in fattura.
* 2026-09-24 — il rifiutato blocca come l'attesa, e anche l'emissione; prima un trigger a parte guardava solo l'attesa e solo
  l'accettazione.
* 2026-10-02 — l'unità di misura del componente è obbligatoria: cade il ripiego su quella del kit.

---

{% include-markdown "signature-core.md" %}
