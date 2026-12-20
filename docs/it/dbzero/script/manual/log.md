## 📘 Documentazione Concettuale – Funzione `script.log`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_log_error_only](/dbzero/script/funzioni/fn_log_error_only) — il motore a cui gira la chiamata
> * [script.fn_log](/dbzero/script/funzioni/fn_log) — la façade gemella, senza i valori del messaggio
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — l'altra strada: registra e solleva
>
> Guide:
>
> * [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) — il modello di errore e le funzioni di supporto

---

### 🎯 Scopo Principale

Façade di `script.fn_log_error_only` con la firma completa: registra un errore nel registro fuori
transazione senza sollevare, e gira al motore tutti gli argomenti, compresi i valori per i segnaposto
del messaggio.

---

### È una façade: il lavoro lo fa il motore

Una façade offre una firma diversa davanti a un'altra funzione e gira la chiamata. Questa non riempie
niente: inoltra i sei argomenti di `script.fn_log_error_only` così come li riceve, e ne ha solo un nome
più corto. Il comportamento — il canale di log, il ripiego sul codice non a catalogo, il fatto che non
solleva mai — è quello del motore, descritto nella sua scheda.

---

### ⚠️ Che cosa oggi non copre

* Nessun oggetto del database né il backend la usa: chi registra senza sollevare chiama direttamente
  `script.fn_log_error_only`, chi registra e solleva passa da `script.fn_log_and_raise_error`. Non la
  chiamano nemmeno i test pgTAP; la nomina solo il controllo delle forme dei changeSet, fra le funzioni
  di log che inoltrano il `tx_id`.

---

{% include-markdown "signature-core.md" %}
