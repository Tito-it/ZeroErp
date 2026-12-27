## 📘 Documentazione Concettuale – Funzione `script.fn_messaggio_errore_composto`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.error_log](/dbzero/dbops/tabelle/error_log) — il registro che conserva i valori da ricomporre
> * [config.messaggi_errore](/dbzero/config/tabelle/messaggi_errore) — il catalogo dei testi
>
> Approfondimento funzioni:
>
> * [script.fn_messaggio_errore_riga](/dbzero/script/funzioni/fn_messaggio_errore_riga) — la riga di catalogo nella lingua giusta
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — la usa per la frase dell'errore che solleva
> * [script.fn_get_messaggio](/dbzero/script/funzioni/fn_get_messaggio) — la forma breve, col solo testo
>
> Guide:
>
> * [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) — il modello di errore e i valori della frase

---

### 🎯 Scopo Principale

Compone la frase di un errore come la legge una persona: il modello del catalogo coi segnaposto riempiti
dai valori, insieme a causa e soluzione. Serve in due momenti: quando l'errore si solleva, e quando lo si
rilegge dal registro. La composizione è una sola, quindi le due frasi non possono dire cose diverse.

---

### Rileggere il registro

`dbops.error_log` conserva l'id del messaggio e i valori. Chi lo consulta passa il codice, i valori della
riga e la propria lingua, e ottiene la frase **nella sua lingua e col testo di catalogo di oggi**, non con
quello del giorno dell'errore.

⚠️ Si compone **dopo** aver scelto la pagina da mostrare, non su tutto il registro: è un lavoro per riga.

---

### ⭐ Rende sempre una riga e non solleva mai

* **Meno valori che segnaposto.** Il messaggio è il modello com'è, e `errore_composizione` dice perché.
  Succede se chi solleva sbaglia il conto, o se il testo del catalogo è cambiato dopo l'errore.
* **Più valori che segnaposto.** Quelli in più si ignorano.
* **Nessun valore.** Il messaggio è il modello com'è, e non è un errore di composizione.
* **Codice fuori catalogo.** Il messaggio è `[MESSAGGIO NON DEFINITO: <codice>]`, senza causa né soluzione.

⛔ `errore_composizione` è per chi diagnostica, non per l'operatore.

---

### ⚠️ Che cosa oggi non copre

Se il testo del catalogo è cambiato **tenendo lo stesso numero di segnaposto**, la frase si compone anche
quando i valori hanno cambiato significato, e niente lo segnala. Per questo chi mostra una riga del registro
mostra anche i valori.

---

### Test

* `db/pgtap/script/test-registro-errori-conserva-i-valori-v1.sql` — test 7-12: l'ordine, un'altra lingua,
  nessun valore, valori insufficienti o in più, il codice assente. Test 22: una riga del registro riletta.

---

{% include-markdown "signature-core.md" %}
