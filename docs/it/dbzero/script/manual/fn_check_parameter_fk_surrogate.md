## 📘 Documentazione Concettuale – Funzione `script.fn_check_parameter_fk_surrogate`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameter_fk_surrogate](/dbzero/config/tabelle/parameter_fk_surrogate) — il registro: per quale codice di parametro, in quale tabella e colonna deve esistere il valore
> * [config.parameters](/dbzero/config/tabelle/parameters) — il default controllato
> * [config.parameter_overrides](/dbzero/config/tabelle/parameter_overrides) — gli override controllati
>
> Approfondimento viste:
>
> * [dbops.vw_parameter_fk_surrogate_dangling](/dbzero/dbops/views/vw_parameter_fk_surrogate_dangling) — il presidio dei valori che non puntano più a niente
>
> Approfondimento funzioni:
>
> * [script.fn_parameter_fk_surrogate_regola](/dbzero/script/funzioni/fn_parameter_fk_surrogate_regola) — la scelta della regola che governa un codice
> * [config.trgfn_parameters_fk_surrogate_dispatch](/dbzero/config/funzioni/trgfn_parameters_fk_surrogate_dispatch) — il controllo sul default
> * [config.trgfn_parameter_overrides_fk_surrogate_dispatch](/dbzero/config/funzioni/trgfn_parameter_overrides_fk_surrogate_dispatch) — il controllo su un override
>
> Guide:
>
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — i parametri che puntano a una riga di un'altra tabella

---

### 🎯 Scopo Principale

Dice se il valore di un parametro rispetta la sua regola FK-surrogata: vero se il valore è assente, se nessuna regola governa il codice o se il valore esiste nella tabella indicata dalla regola; falso solo se una regola lo governa e il valore non esiste.

È la regola condivisa dai due trigger che controllano il valore scritto nel default e in un override: chi traduce il falso in errore, col codice giusto per la tabella, è il trigger.

---

### «Assente» è nullo o stringa vuota

Il default e il valore di un override non possono essere nulli: su un parametro la stringa vuota è l'unica forma che «nessun valore» può prendere, ed è per questo che anche il vuoto passa. Solo la stringa vuota, non il bianco: un valore fatto di spazi resta controllato, e rifiutato, perché un codice di catalogo non è mai bianco e quegli spazi sono un refuso.

---

### La regola la sceglie un'altra funzione

Quale riga del registro governa un codice lo decide `script.fn_parameter_fk_surrogate_regola` (fra le regole abilitate, quella esatta prima di quella per pattern, poi il pattern più lungo). È la stessa scelta che usa il presidio dei valori pendenti, così la check e il presidio parlano della stessa regola. Senza regola il codice non è soggetto al controllo.

---

### La ricerca è dinamica, sui nomi del registro

Il controllo cerca il valore nella colonna e nella tabella che il registro indica, con i nomi quotati come identificatori. Il registro è configurazione del sistema, scritta dai dati di impianto, non dall'utente.

---

### Chi la usa

* `config.trgfn_parameters_fk_surrogate_dispatch` — sul default; il rifiuto è `E_PARAMETER_DEFAULT_VALUE_INVALID`;
* `config.trgfn_parameter_overrides_fk_surrogate_dispatch` — su un override; il rifiuto è `E_PARAMETER_OVERRIDE_VALUE_INVALID`.

---

### Test

* `db/pgtap/config/test-parameter-fk-surrogate-dispatch-v1.sql` — il registro, la check e il trigger sul default: regola esatta, regola per pattern, valore che manca.
* `db/pgtap/config/test-parameter-fk-surrogate-vuoto-v1.sql` — la stringa vuota che passa, il bianco che resta rifiutato.

---

### Note di migrazione

* 2026-05-02 — nasce col registro e i due trigger, al posto dei controlli scritti a mano per singolo parametro.
* 2026-08-31 — anche la stringa vuota vale come assente: il ramo del solo nullo non si raggiungeva da nessuno dei due chiamanti.
* 2026-11-08 — la scelta della regola passa a `script.fn_parameter_fk_surrogate_regola`, che la condivide col presidio.

---

{% include-markdown "signature-core.md" %}
