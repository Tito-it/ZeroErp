## 📘 Documentazione Concettuale – Funzione `script.fn_parametro_riga_proposta_id`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameter_fk_surrogate](/dbzero/config/tabelle/parameter_fk_surrogate) — il registro che dichiara quale tabella nomina il valore di un parametro
>
> Approfondimento funzioni:
>
> * [script.fn_parameter_fk_surrogate_regola](/dbzero/script/funzioni/fn_parameter_fk_surrogate_regola) — sceglie la regola del registro, anche spenta
> * [script.fn_parametro_obbligatorio_di_sessione](/dbzero/script/funzioni/fn_parametro_obbligatorio_di_sessione) — la lettura del parametro, che viene prima
> * [script.fn_stato_proposto_id](/dbzero/script/funzioni/fn_stato_proposto_id) — lo stato proposto
> * [script.fn_tipo_contatto_proposto_id](/dbzero/script/funzioni/fn_tipo_contatto_proposto_id) — il tipo di contatto proposto
> * [anagrafiche.fn_garanzia_tipo_proposto](/dbzero/anagrafiche/funzioni/fn_garanzia_tipo_proposto) — il tipo di garanzia proposto
> * [anagrafiche.fn_iscrizione_cliente_proposto](/dbzero/anagrafiche/funzioni/fn_iscrizione_cliente_proposto) — le condizioni del cliente che si iscrive
>
> Guide:
>
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — il valore proposto da un parametro

---

### 🎯 Scopo Principale

Il giudizio sul valore di un parametro che **propone una riga** (uno stato, un tipo di contatto, una categoria): dice
quale riga il valore nomina e ne rende l'id. Se non ne nomina nessuna, è un errore.

È la seconda metà di ogni funzione del valore proposto. La prima, la lettura del parametro, cambia da una all'altra
(dalla sessione o per un'azienda, obbligatorio o facoltativo) e resta a chi chiama. Il giudizio è uguale per tutte, e
sta qui.

---

### Dove cercare lo dice il registro

La funzione non sa quale tabella nomina un parametro: lo legge dal registro delle chiavi surrogate dei parametri, lo
stesso che rifiuta un valore sbagliato quando il parametro si scrive. Tabella e colonna sono dichiarate una volta, e
chi scrive e chi legge guardano la stessa dichiarazione.

⭐ **La regola si legge anche spenta.** L'interruttore del registro spegne il rifiuto alla scrittura, non questa rete:
è proprio col registro spento che un valore sbagliato può essere scritto, ed è qui che viene fermato. Allo stesso modo
viene fermato il valore che era buono, e la cui riga è stata tolta dopo.

---

### Valida e non ripiega

| Caso | Esito |
| --- | --- |
| il valore nomina una riga | il suo id |
| il valore non nomina nessuna riga | `E_DEFAULT_ERRATO`, con tabella, parametro e valore |
| il parametro non ha una regola nel registro | `E_SCRIPT_CHIAMATA_NON_VALIDA`: è un errore di montaggio |
| il valore nomina più righe | `E_SCRIPT_CHIAMATA_NON_VALIDA`: mai una riga a caso |

Dove la colonna dichiarata non è unica (il codice ISO2 delle nazioni), chi chiama scioglie prima l'ambiguità, col suo
codice d'errore.

Assente e vuoto non arrivano qui: li giudica chi chiama, che sa se il parametro è obbligatorio.

---

### Chi la chiama passa il codice per esteso

Il codice del parametro si scrive come testo fisso nella chiamata, non in una variabile: un presidio legge le chiamate
e chiede che ogni parametro passato abbia la sua regola nel registro, su una tabella che ha un id. Una funzione nuova
del valore proposto che dimentica la regola si ferma lì, prima che in esercizio.

---

### Codici errore

* `E_DEFAULT_ERRATO` — il valore non nomina nessuna riga della tabella dichiarata.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il parametro non ha una regola, o il valore nomina più righe (tecnico).

---

### Test

* `db/pgtap/script/test-fn-parametro-riga-proposta-id-v1.sql` — una tabella e una regola di prova: la riga buona, il
  valore senza riga, la regola spenta, le più righe, il parametro senza regola; un lettore vero col registro spento;
  i presidi su chi la chiama.

---

### Note di migrazione

* 2026-12-23 — nasce come giudizio comune delle funzioni del valore proposto: la ricerca e il rifiuto erano scritti
  sette volte, ognuna con la sua tabella.

---

{% include-markdown "signature-core.md" %}
