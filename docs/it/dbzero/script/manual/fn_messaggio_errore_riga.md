## 📘 Documentazione Concettuale – Funzione `script.fn_messaggio_errore_riga`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.messaggi_errore](/dbzero/config/tabelle/messaggi_errore) — il catalogo dei testi, per codice e lingua
>
> Approfondimento funzioni:
>
> * [script.fn_messaggio_errore_composto](/dbzero/script/funzioni/fn_messaggio_errore_composto) — riempie i segnaposto del testo che questa trova
> * [script.fn_log_error_only](/dbzero/script/funzioni/fn_log_error_only) — ne registra l'id
>
> Guide:
>
> * [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) — il catalogo e la lingua dei messaggi

---

### 🎯 Scopo Principale

Trova la riga di catalogo di un codice nella lingua giusta: id, messaggio, causa e soluzione. È la sola
funzione che legge il catalogo dei messaggi: tutte le altre passano da qui.

---

### La lingua: tre livelli e un ripiego

La lingua si sceglie così, la prima che c'è:

1. la lingua passata alla chiamata;
2. la lingua della sessione, `myapp.user_language`, che il backend imposta a ogni richiesta;
3. l'italiano.

Una lingua vuota vale come assente. Se il codice non ha la riga in quella lingua, si prende la riga
italiana: le traduzioni si possono aggiungere un codice alla volta.

⭐ **La riga vince intera.** Se la traduzione esiste ma non ha la causa, la causa resta vuota: non si
prende dall'italiano, perché una frase in due lingue si legge peggio di una frase più corta.

---

### Che cosa non fa

* Non riempie i segnaposto: il messaggio è il modello com'è scritto nel catalogo.
* Per un codice fuori catalogo non rende nessuna riga. Il testo di ripiego lo decide chi chiama.

---

### Test

* `db/pgtap/script/test-registro-errori-conserva-i-valori-v1.sql` — test 1-6: la lingua, il ripiego, la
  riga intera, il codice assente. Test 18: nessun'altra funzione legge il catalogo.

---

{% include-markdown "signature-core.md" %}
