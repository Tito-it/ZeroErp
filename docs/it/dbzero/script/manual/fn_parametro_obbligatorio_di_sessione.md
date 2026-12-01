## 📘 Documentazione Concettuale – Funzione `script.fn_parametro_obbligatorio_di_sessione()`

> **Ultimo aggiornamento**: 1 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [script.fn_get_parameter_di_sessione](/dbzero/script/manual/fn_get_parameter_di_sessione) — la cascata degli override, col contesto della sessione, che questa funzione legge
> * [script.fn_stato_proposto_id](/dbzero/script/manual/fn_stato_proposto_id) — lo stato proposto
> * [script.fn_tipo_contatto_proposto_id](/dbzero/script/manual/fn_tipo_contatto_proposto_id) — il tipo di contatto proposto
> * [anagrafiche.fn_garanzia_tipo_proposto](/dbzero/anagrafiche/manual/fn_garanzia_tipo_proposto) — il tipo di garanzia proposto

---

### 🎯 Scopo Principale

**Il valore di un parametro di cui chi lo chiede non può fare a meno.** Legge il parametro `p_code`
con la cascata degli override (utente, gruppi, azienda attiva, chi chiede, valore predefinito),
col contesto preso dalla sessione, come
[`script.fn_get_parameter_di_sessione`](/dbzero/script/manual/fn_get_parameter_di_sessione).
In più, non accetta un valore che manca.

`p_chi` è chi chiede: vale per gli override «per funzione» e finisce nel contesto del registro
errori, dove serve a chi ripara la configurazione.

---

### Valida e non ripiega

| Caso | Esito |
| --- | --- |
| il parametro non esiste | lo ferma la cascata (`E_ERRORE_PARAMETRI_TABELLA`) |
| il valore è vuoto o di soli spazi | `E_CONFIG_MANCANTE`, col codice del parametro |

Che cosa il valore indica (uno stato, un tipo, un codice di catalogo) lo giudica chi la chiama.

---

### Chi la chiama

Le tre funzioni del **valore proposto**, che leggono da un parametro il codice da scrivere quando
chi crea non lo dice:

* [`script.fn_stato_proposto_id`](/dbzero/script/manual/fn_stato_proposto_id) — `STATO_PROPOSTO_ISO2`;
* [`script.fn_tipo_contatto_proposto_id`](/dbzero/script/manual/fn_tipo_contatto_proposto_id) — `TIPO_CONTATTO_PROPOSTO`;
* [`anagrafiche.fn_garanzia_tipo_proposto`](/dbzero/anagrafiche/manual/fn_garanzia_tipo_proposto) — `GARANZIA_TIPO_PROPOSTO`.

Una funzione nuova della stessa famiglia passa da qui, e non riscrive la lettura né il rifiuto.

---

### Test

* `db/pgtap/script/test-fn-parametro-obbligatorio-di-sessione-v1.sql` — il valore, l'override per
  funzione, il vuoto e i soli spazi, il parametro che non esiste; le tre funzioni lo chiamano e
  nessuna rilegge il parametro da sola.
