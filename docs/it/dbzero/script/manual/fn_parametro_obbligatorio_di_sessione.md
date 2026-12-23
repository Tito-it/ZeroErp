## 📘 Documentazione Concettuale – Funzione `script.fn_parametro_obbligatorio_di_sessione`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_parameter_di_sessione](/dbzero/script/funzioni/fn_get_parameter_di_sessione) — la cascata degli override col contesto della sessione, che questa funzione legge
> * [script.fn_stato_proposto_id](/dbzero/script/funzioni/fn_stato_proposto_id) — lo stato proposto
> * [script.fn_tipo_contatto_proposto_id](/dbzero/script/funzioni/fn_tipo_contatto_proposto_id) — il tipo di contatto proposto
> * [anagrafiche.fn_garanzia_tipo_proposto](/dbzero/anagrafiche/funzioni/fn_garanzia_tipo_proposto) — il tipo di garanzia proposto
> * [script.fn_parametro_riga_proposta_id](/dbzero/script/funzioni/fn_parametro_riga_proposta_id) — il giudizio sul valore letto: nomina una riga?
>
> Guide:
>
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — il valore proposto da un parametro

---

### 🎯 Scopo Principale

Restituisce il valore di un parametro di cui chi lo chiede non può fare a meno: la cascata degli override col contesto della sessione, e un valore assente o vuoto è un errore.

Chi chiede si dichiara nel secondo argomento: vale per gli override «per funzione» e finisce nel contesto dell'errore, dove serve a chi ripara la configurazione.

---

### Valida e non ripiega

| Caso | Esito |
| --- | --- |
| il parametro non esiste | lo ferma la cascata, con `E_ERRORE_PARAMETRI_TABELLA` |
| il valore è vuoto o di soli spazi | `E_CONFIG_MANCANTE`, col codice del parametro |

Non c'è un valore di ripiego. Che cosa il valore indica (uno stato, un tipo, un codice di catalogo) lo giudica chi la chiama, con `script.fn_parametro_riga_proposta_id`.

---

### Il valore proposto passa da qui

Le funzioni del **valore proposto** leggono da un parametro il codice da scrivere quando chi crea non lo dice:

* `script.fn_stato_proposto_id` — `STATO_PROPOSTO_ISO2`;
* `script.fn_tipo_contatto_proposto_id` — `TIPO_CONTATTO_PROPOSTO`;
* `anagrafiche.fn_garanzia_tipo_proposto` — `GARANZIA_TIPO_PROPOSTO`.

Una funzione nuova della stessa famiglia passa da qui per la lettura e da `script.fn_parametro_riga_proposta_id` per il giudizio, e non riscrive né l'una né l'altro.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il valore risolto è assente, vuoto o di soli spazi.
* `E_ERRORE_PARAMETRI_TABELLA` — il parametro non esiste (lo solleva la cascata).

---

### Test

* `db/pgtap/script/test-fn-parametro-obbligatorio-di-sessione-v1.sql` — il valore, l'override per funzione, il vuoto e i soli spazi, il parametro che non esiste; le tre funzioni la chiamano e nessuna rilegge il parametro da sola.

---

### Note di migrazione

* 2026-12-01 — nasce come lettura comune delle funzioni del valore proposto, quando arriva la terza (il tipo di garanzia).

---

{% include-markdown "signature-core.md" %}
