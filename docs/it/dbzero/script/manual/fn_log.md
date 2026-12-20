## 📘 Documentazione Concettuale – Funzione `script.fn_log`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_log_error_only](/dbzero/script/funzioni/fn_log_error_only) — il motore a cui gira la chiamata
> * [script.log](/dbzero/script/funzioni/log) — la façade gemella, con i valori del messaggio
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — l'altra strada: registra e solleva
>
> Guide:
>
> * [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) — il modello di errore e le funzioni di supporto

---

### 🎯 Scopo Principale

Façade di `script.fn_log_error_only`: registra un errore nel registro fuori transazione senza sollevare,
con una firma più corta. Esiste in due forme, a quattro e a cinque argomenti.

---

### È una façade: il lavoro lo fa il motore

Una façade offre una firma più comoda davanti a un'altra funzione: riempie i parametri che al chiamante
non interessano e gira la chiamata. Le due forme passano a `script.fn_log_error_only` area, funzione,
codice e contesto; la forma a quattro argomenti lascia vuoto il `tx_id`, che il motore prende allora
dalla transazione in corso, quella a cinque lo inoltra. Tutte e due passano un elenco vuoto di valori
per i segnaposto del messaggio.

Il comportamento — il canale di log, il ripiego sul codice non a catalogo, il fatto che non solleva mai
— è quello del motore, descritto nella sua scheda.

---

### ⚠️ Che cosa oggi non copre

* Nessun oggetto del database né il backend la usa: chi registra senza sollevare chiama direttamente
  `script.fn_log_error_only`, chi registra e solleva passa da `script.fn_log_and_raise_error`. Non la
  chiamano nemmeno i test pgTAP; la nomina solo il controllo delle forme dei changeSet, fra le funzioni
  di log che inoltrano il `tx_id`.

---

{% include-markdown "signature-core.md" %}
