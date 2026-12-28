## 📘 Documentazione Concettuale – Funzione `script.fn_iscrizione_parametri`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — i quattro parametri
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — la domanda d'iscrizione, che li applica
> * [script.fn_intero_positivo_da_testo](/dbzero/script/funzioni/fn_intero_positivo_da_testo) — la regola sul valore
> * [script.fn_login_parametri](/dbzero/script/funzioni/fn_login_parametri) — la gemella del login
>
> Guide:
>
> * [Configurazione e Gestione Parametri](/guide/configurazione-e-gestione-parametri) — come si legge e si cambia un parametro

---

### 🎯 Scopo Principale

Legge in una volta i quattro parametri dell'iscrizione da sé: quante domande può mandare una stessa provenienza, in quanto tempo, per quanto resta ferma se le supera, e per quante ore vale il link di conferma.

---

### Parametri suoi, non quelli del login

Il login conta i **tentativi falliti**, l'iscrizione conta le **domande**, anche quelle giuste. Sono due freni
diversi, e allentarne uno non deve allentare l'altro.

---

### ⛔ Un parametro sbagliato ferma, non ripiega

Un valore assente, vuoto o che non è un intero positivo è un'installazione rotta, e l'iscrizione si ferma dicendo quale. Un
valore di ripiego terrebbe aperta la porta pubblica con un freno che nessuno ha scelto. I parametri si controllano uno
alla volta: si segnala il primo sbagliato.

Si legge il valore di sistema. Chi si iscrive non è ancora nessuno, quindi non c'è un'azienda o un utente a cui
adattarlo.

---

### Codici errore

* `E_CONFIG_MANCANTE`: un parametro manca o non è un intero positivo.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` — il freno della domanda d'iscrizione, coi parametri cambiati dal test.

---

{% include-markdown "signature-core.md" %}
