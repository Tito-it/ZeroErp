## 📘 Documentazione Concettuale – Funzione `config.fn_resolve_email_template`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_template](/dbzero/config/tabelle/email_template) — i testi fra cui sceglie
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — i tipi di documento, una delle dimensioni della scelta
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — come si personalizzano i testi

---

### 🎯 Scopo Principale

Sceglie il testo di una mail: dato il codice del template e le dimensioni della richiesta (lingua, tipo di
documento, reparto, tipo di prestazione) risponde il template più specifico fra quelli che valgono.

---

### Un template vale quando ciò che dichiara coincide

Ogni template ha le quattro dimensioni, e una dimensione lasciata vuota vuol dire «vale per tutti». Un template vale
per una richiesta quando ogni sua dimensione compilata è quella chiesta. I template spenti non contano.

---

### Fra quelli che valgono vince il più specifico

Le dimensioni si guardano in quest'ordine:

```text
1. la lingua chiesta
2. il tipo di documento
3. il reparto
4. il tipo di prestazione
```

⭐ Il tipo di documento viene prima del reparto: il testo parla del documento, e il testo generico di un reparto non
copre quello scritto per la fattura o per il preventivo.

---

### Il ripiego sull'italiano

Se nella lingua chiesta non c'è niente, si cerca in italiano, e solo fra i template senza reparto e senza tipo di
prestazione: prima quello del tipo di documento, poi quello generico. Un testo scritto per un reparto in italiano non
diventa il ripiego di un'altra lingua.

---

### Che cosa non fa

* Non rende il testo: le variabili le sostituisce chi compone la mail.
* Non solleva: senza un template che valga, o senza codice, risponde vuoto, e decide chi chiama.
* Chi non spedisce un documento non passa il tipo di documento, e riceve solo template che non ne dichiarano uno.

Il codice si confronta senza badare a maiuscole e spazi, perché la tabella lo conserva in maiuscolo.

---

### Test

* `db/pgtap/config/test-fn-resolve-email-template.sql` — ogni dimensione, l'ordine fra le dimensioni, il ripiego
  sulla lingua, i template spenti.

---

### Note di migrazione

* 2026-11-04 — il codice si confronta normalizzato.
* 2026-12-20 — entra il tipo di documento, che vince sul reparto. Prima la catena aveva cinque livelli: reparto e
  tipo di prestazione, reparto, tipo di prestazione, generico, generico in italiano.

---

{% include-markdown "signature-core.md" %}
