## 📘 Documentazione Concettuale – Funzione `ui.fn_guard_misura_pagina`

> **Ultimo aggiornamento**: 3 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [ui.misure_pagina](/dbzero/ui/tabelle/misure_pagina) — il catalogo delle misure ammesse
>
> Approfondimento funzioni:
>
> * [ui.fn_misura_pagina_ammessa](/dbzero/ui/funzioni/fn_misura_pagina_ammessa) — la domanda a cui il guard si appoggia
> * [ui.fn_intero_da_jsonb](/dbzero/ui/funzioni/fn_intero_da_jsonb) — il valore è un intero?
> * [ui.trgfn_preferenza_guard_forma](/dbzero/ui/funzioni/trgfn_preferenza_guard_forma) — il guard di forma della preferenza

---

### 🎯 Scopo Principale

`ui.fn_guard_misura_pagina` rifiuta una misura «righe per pagina» che non è un numero intero del
catalogo, con un messaggio che riporta il valore scritto e le misure ammesse.

---

### Il rifiuto della preferenza

La chiama il guard di forma della preferenza di una persona, dopo aver giudicato il resto della
configurazione. Riceve il valore com'è scritto, in JSONB, perché nella preferenza la misura sta in un
campo libero e può non essere un numero: così il rifiuto parte da un punto solo, con lo stesso
codice, per una misura fuori catalogo e per un valore che numero non è.

Sul preset la misura è una colonna con una FK verso il catalogo: la misura che il catalogo non ha
la rifiuta l'[automazione PADRI_ESISTENTI](/guide/automazione-db#410-padri_esistenti-la-chiave-che-il-padre-non-ha-detta-prima-della-fk), col codice comune `E_PADRE_INESISTENTE`.

---

### Che cosa passa e che cosa no

* Nessun valore passa: vuol dire «il default».
* Un numero intero del catalogo passa.
* Si rifiuta una stringa, anche se contiene un numero, un numero con decimali, un numero negativo,
  un oggetto o un elenco, e un intero che non è nel catalogo.

Il controllo della forma viene prima della domanda al catalogo: un valore non intero non arriva mai
a un cast che solleverebbe un errore tecnico al posto del codice di catalogo. «È un intero?» lo
chiede a [fn_intero_da_jsonb](/dbzero/ui/funzioni/fn_intero_da_jsonb), la stessa domanda che fa la
lista configurabile quando legge la preferenza: un valore che il guard rifiuta, la lettura non lo
onora.

---

### ⚠️ Che cosa oggi non copre

* **Giudica il valore anche quando non cambia.** Il guard della preferenza le passa la misura com'è
  nella riga nuova: una preferenza la cui misura è uscita dal catalogo dopo il salvataggio non si
  modifica più, in nessuna chiave, finché la misura non si toglie o si cambia nella stessa scrittura.
  Passa solo la scrittura che lascia la configurazione com'è (chiudere il banner del preset).
* **Con un catalogo vuoto** l'elenco delle misure ammesse nel messaggio è vuoto.

---

### Codici errore

* `E_UI_MISURA_PAGINA_NON_AMMESSA` — misura fuori catalogo, o valore che non è un numero intero.
  Il campo dell'errore è `pagina_dimensione`.

---

### Test

* `db/pgtap/ui/test-misure-pagina-v1.sql` — preferenza (e preset) con una misura fuori catalogo, la
  stringa che contiene un numero, il valore assente che passa, e il guard eseguibile
  dall'applicazione.

---

### Note di migrazione

* 2026-09-30 — nasce col catalogo delle misure: prima una misura fuori elenco passava, e il
  selettore della lista restava senza misura scelta.
* 2026-11-21 — la forma del valore la giudica `ui.fn_intero_da_jsonb`, comune ai resolver; il
  comportamento non cambia. Sulla preferenza la chiama il guard di forma, che prende il posto del
  guard della sola misura.
* 2026-12-03 — il preset non la chiama più: la sua misura fuori catalogo la dice l'automazione
  PADRI_ESISTENTI, e il guard del preset si ritira.

---

{% include-markdown "signature-core.md" %}
