## 📘 Documentazione Concettuale – Funzione `script.fn_raise_primo_motivo_se_presente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [dbops.vw_punti_primo_motivo](/dbzero/dbops/views/vw_punti_primo_motivo) — i punti che sollevano ancora il primo motivo a mano, invece di passare da qui
> * [dbops.vw_punti_canale_campo](/dbzero/dbops/views/vw_punti_canale_campo) — per ogni codice, se il campo da correggere arriva al canale
>
> Approfondimento funzioni:
>
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — la porta da cui l'errore esce: questa la chiama
>
> Guide:
>
> * [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) — §«Due funzioni per sollevare»: quando si usa questa
> * [Linee guida SQL](/linee-guida-sql) — §12.5.2: la madre chiama la check, e l'ordine dei motivi è il contratto

---

### 🎯 Scopo Principale

Solleva il codice del primo motivo restituito da una `fn_check_*`, e non fa niente se la check non ha
trovato motivi. È il punto unico da cui un guard trasforma la risposta di una check in un errore di
dominio.

---

### Il guard passa la risposta così com'è

Una `fn_check_*` risponde con un elenco di motivi: ciascuno ha il codice, i valori per la frase e un
dettaglio. Il guard che la chiama passa qui l'elenco tale e quale, senza scegliere l'elemento, senza
spacchettare i valori e senza comporre il contesto. Sono tre convenzioni che, sbagliate, non fanno
fallire niente — si solleva il motivo sbagliato, la frase esce falsa, il contesto perde un pezzo — e
per questo stanno in un posto solo.

Si solleva **il primo** motivo, e solo quello: quale motivo vince lo decide l'ordine dell'elenco dentro
la check, che è dove il contratto vive. Per sollevarne un altro si cambia l'ordine nella check, non il
chiamante.

---

### ⭐ Tace sul vuoto, e non è un via libera per sbaglio

* **Nessun motivo** — l'elenco vuoto o assente — è la risposta che dice «passa»: la funzione ritorna
  senza fare niente. Il suffisso `_se_presente` del nome lo dichiara, perché un sollevatore che a volte
  non solleva deve dirlo dal nome.
* **Una risposta che non è un elenco** è invece un contratto rotto della check, e resta rumorosa: la
  funzione fallisce con un errore tecnico. Trattarla come «nessun motivo» toglierebbe un rifiuto senza
  far fallire niente.
* **Valori assenti, o un valore `null` dentro il motivo,** valgono come nessun valore: la frase resta
  coi segnaposto, ma il codice esce lo stesso. Un `null` non deve far perdere il rifiuto dentro il
  percorso d'errore.

---

### Il contesto si compone in un ordine dichiarato

Il contesto che arriva al registro e ai canali è la fusione di quattro parti; a parità di chiave vince
quella più a destra:

```text
contesto del chiamante  <  dettaglio del motivo  <  motivi  <  campo
```

* **Il contesto del chiamante** porta le chiavi di dominio, e i canali che non dipendono dalla check:
  `reason` (il motivo che il frontend legge sulle azioni di riga), `bersaglio` (il canale `DATATYPE`),
  `parametro` (il ripiego del canale del campo).
* **L'elenco completo dei motivi** viaggia sempre, anche quando la frase ne nomina uno solo: così il
  backend li può mostrare tutti.
* **Il campo** entra solo se il chiamante lo passa: su un errore tecnico non c'è un campo da accendere,
  e promettere al frontend un input che non esiste è peggio che non dirgli niente.

---

### ⛔ Chi solleva il primo motivo passa da qui

Un punto che solleva a mano il codice del primo motivo di una check è un debito. La vista
`dbops.vw_punti_primo_motivo` li elenca, e il test del rubinetto vuole che fra i punti del perimetro
non ce ne sia nessuno, e che quelli fuori perimetro non crescano.

La funzione non difende dall'ordine sbagliato dei **valori** dentro la check: quello lo prova solo un
test che legge la frase resa.

---

### Codici errore

Solleva il codice del primo motivo, quello che la check ha nominato, attraverso
`script.fn_log_and_raise_error`. Da sola non ha codici.

---

### Test

* `db/pgtap/script/test-fn-raise-primo-motivo-se-presente-v1.sql` — tace su elenco vuoto e assente,
  fallisce su una risposta che non è un elenco; il codice sul canale, i valori nella frase, i valori
  assenti o `null`; il campo e l'ordine di fusione; il secondo motivo non esce mai; il bersaglio dal
  contesto del chiamante; l'elenco completo dei motivi nel registro.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il rubinetto: nessun punto del perimetro
  solleva a mano, nessun punto resta non classificato, il debito fuori perimetro non cresce.

---

### Note di migrazione

* 2026-09-08 — nasce, estratta dai punti che ripetevano a mano la stessa coda: scelta del primo
  elemento, spacchettamento dei valori, composizione del contesto (in due ordini opposti).

---

{% include-markdown "signature-core.md" %}
