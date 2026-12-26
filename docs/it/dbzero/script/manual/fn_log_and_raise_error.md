## 📘 Documentazione Concettuale – Funzione `script.fn_log_and_raise_error`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.messaggi_errore](/dbzero/config/tabelle/messaggi_errore) — il catalogo: frase, causa e soluzione per codice e lingua
> * [dbops.error_log](/dbzero/dbops/tabelle/error_log) — il registro in cui finisce ogni errore sollevato
>
> Approfondimento funzioni:
>
> * [script.fn_log_error_only](/dbzero/script/funzioni/fn_log_error_only) — registra senza sollevare: la prima cosa che questa fa
> * [script.fn_messaggio_errore_composto](/dbzero/script/funzioni/fn_messaggio_errore_composto) — la frase, la causa e la soluzione nella lingua di sessione
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — l'altra porta: solleva il primo motivo di una check
> * [script.fn_codice_dominio](/dbzero/script/funzioni/fn_codice_dominio) — legge il contratto quando l'errore si cattura nel database
>
> Guide:
>
> * [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) — il modello di errore, i canali, i valori della frase
> * [Linee guida SQL](/linee-guida-sql) — §5: il `tx_id` di un errore, il bersaglio

---

### 🎯 Scopo Principale

Registra un errore di dominio e lo solleva: la frase per l'operatore nella sua lingua, con causa e
soluzione, e il codice, il campo da correggere e il bersaglio sui canali strutturati dell'eccezione. È
la porta unica da cui il database solleva un errore che il backend deve capire.

---

### Che cosa fa, in ordine

```text
1. registra       script.fn_log_error_only, con gli stessi argomenti
2. la frase       il testo del codice nella lingua di sessione, o in italiano
3. causa e        dalla stessa riga di catalogo: la riga della lingua vince
   soluzione      intera, anche se ha campi vuoti (niente mescolanze di lingue)
4. i valori       riempiono i segnaposto della frase (2, 3 e 4 li fa
                  script.fn_messaggio_errore_composto)
5. il campo       dal contesto: 'campo', o in mancanza 'parametro' senza 'p_'
6. il bersaglio   dal contesto: 'bersaglio', un array di {tipo, id}
7. solleva        P0001, con causa in DETAIL, soluzione in HINT,
                  codice in CONSTRAINT, campo in COLUMN, bersaglio in DATATYPE
```

Il registro viene **prima** dell'eccezione e sta fuori transazione: l'errore resta registrato anche
quando l'annullamento della transazione cancella tutto il resto. Il registro conserva i valori, e chi lo
rilegge ricompone la stessa frase con la stessa funzione.

---

### 🔑 Il contratto col backend: tre canali

> **SQLSTATE `P0001` con `CONSTRAINT` valorizzato = errore di dominio**, e `CONSTRAINT` è il codice
> del catalogo dei messaggi.

| Canale | Porta | Da dove |
| --- | --- | --- |
| `CONSTRAINT` | il **codice** di dominio | il codice passato |
| `COLUMN` | il **nome del campo** che l'operatore deve correggere | la chiave `campo` del contesto; in mancanza `parametro`, senza il prefisso `p_` |
| `DATATYPE` | il **bersaglio**: su quali righe è successo, nella forma `TIPO:id`, al più cinque, separati da virgola | la chiave `bersaglio` del contesto, sempre un array |

Il codice **non** compare nella frase: la frase è per la persona, i canali per il programma. Su una
violazione di vincolo vera (classe `23`) `CONSTRAINT` porta il nome del vincolo, per questo il
contratto vale solo con `P0001`. Un canale senza valore esce come stringa vuota, non come assente: il
backend lo tratta come assente.

⛔ **È l'unica sede autorizzata a scrivere i tre canali in un `RAISE`.** Un secondo mittente non farebbe
fallire niente: farebbe rispondere il backend con un codice, un campo o un bersaglio scritti da altri.
Lo presidia in CI `scripts/sql/guardrail_codice_errore_strutturato.sql`.

---

### ⭐ Chi riporta un errore non può distruggerlo

Due ripieghi tengono in piedi l'eccezione di dominio quando ciò che la accompagna è sbagliato:

* **Meno valori che segnaposto.** La composizione della frase fallirebbe con un errore tecnico, prima
  del `RAISE`: il codice si perderebbe. Invece la frase resta con i segnaposto non sostituiti,
  l'eccezione parte col suo codice, e nel registro si scrive l'avviso `W_MESSAGGIO_ARITA`.
* **Un bersaglio malformato** — un oggetto al posto dell'array, un tipo che non è un nome in
  maiuscolo, un id che non è fatto di cifre esadecimali e trattini (un numero o un uuid). L'elemento storto si scarta, il canale resta vuoto se
  non ne avanza nessuno, e nel registro si scrive `W_BERSAGLIO_MALFORMATO`.

Tutti e due gli avvisi sono `W_`: si registrano, non si sollevano mai. Il presidio vero sui valori è
statico, nel test del catalogo dei messaggi, che vede il disallineamento prima che scatti.

Il campo, invece, deve **sembrare un identificatore** (minuscole, cifre, trattino basso): altrimenti si
scarta e `COLUMN` resta vuoto. Dal contesto esce solo il nome, mai il valore che l'operatore ha scritto.

---

### ⛔ Come si chiama

* **Sempre sei argomenti.** L'ultimo è l'elenco variadico dei valori: un messaggio senza segnaposto si
  chiama con un elenco vuoto esplicito. Con cinque argomenti la chiamata non si risolve («la funzione
  non esiste») e il guard che la contiene si annulla da solo. Lo presidia
  `scripts/guardrail_forme_changeset.py`, regola `log-cinque-argomenti`.
* **Il `tx_id` si passa vuoto**, anche nei trigger: lo prende il registro dalla transazione in corso. Un
  `tx_id` letto dalla riga è quello della scrittura precedente.
* **Nei trigger il nome del trigger si converte in testo**: è di tipo `name`, e con l'argomento
  variadico la chiamata altrimenti non si risolve.
* **I valori sono per una persona**: il dato che l'operatore riconosce, non il nome di un parametro.
  La regola è nella guida dei messaggi.

Quando la regola da sollevare è il primo motivo di una `fn_check_*`, non si chiama questa funzione: si
passa da `script.fn_raise_primo_motivo_se_presente`.

---

### Test

* `db/pgtap/script/test-fn-log-and-raise-error-constraint-codice.sql` — il codice in `CONSTRAINT` con
  `P0001`, causa e soluzione in `DETAIL` e `HINT`, il codice assente dalla frase, il canale che
  sopravvive all'annidamento e a un rilancio, il codice non a catalogo.
* `db/pgtap/script/test-fn-log-and-raise-error-fallback-lingua.sql` — il ripiego sull'italiano.
* `db/pgtap/script/test-bersaglio-canale-strutturato.sql` — la forma del bersaglio, i casi malformati
  che lasciano intatto l'errore, il tetto di cinque.
* `db/pgtap/script/test-catalogo-messaggi-errore-completo.sql` — nessun codice sollevato manca dal
  catalogo, nessun punto passa meno valori dei segnaposto.
* `db/pgtap/script/test-registro-errori-conserva-i-valori-v1.sql` — test 15 e 16: la frase composta, e il
  modello coi valori insufficienti. Test 21: i valori sollevati sono quelli registrati.
* `db/pgtap/vendite/test-ordini-guard-transizione-v1.sql`, test 8 — il percorso intero da una modifica
  fino al codice deciso dal database.

---

### Note di migrazione

* 2026-04-23 — la firma prende il `tx_id` al quinto posto, prima dei valori; causa e soluzione
  ricadono sull'italiano quando la lingua di sessione non ha la riga.
* 2026-08-05 — il codice esce sul canale `CONSTRAINT`: prima il backend lo cercava nel testo della
  chiamata, e lo perdeva quando il codice era un'espressione.
* 2026-08-08 — esce anche il campo, sul canale `COLUMN`, col ripiego su `parametro`.
* 2026-08-18 — il ripiego sulla frase con meno valori che segnaposto.
* 2026-08-23 — esce il bersaglio, sul canale `DATATYPE`.
* 2026-12-26 — la frase viene da `script.fn_messaggio_errore_composto`; ciò che la funzione solleva non cambia.

---

{% include-markdown "signature-core.md" %}
