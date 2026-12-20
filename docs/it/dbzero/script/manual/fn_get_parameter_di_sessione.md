## 📘 Documentazione Concettuale – Funzione `script.fn_get_parameter_di_sessione`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameter_overrides](/dbzero/config/tabelle/parameter_overrides) — gli override che la cascata legge
>
> Approfondimento funzioni:
>
> * [script.fn_get_parameter_full](/dbzero/script/funzioni/fn_get_parameter_full) — la cascata, che questa funzione chiama col contesto della sessione
> * [script.fn_parametro_obbligatorio_di_sessione](/dbzero/script/funzioni/fn_parametro_obbligatorio_di_sessione) — la stessa lettura, per un valore che non può mancare
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — l'utente della sessione
>
> Guide:
>
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — le due famiglie e la cascata
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — le variabili della sessione da cui viene il contesto

---

### 🎯 Scopo Principale

Restituisce il valore di un parametro con la cascata degli override, prendendo utente, gruppi e azienda dalla sessione invece che dal chiamante.

«Di sessione» vuol dire questo: il contesto viene dalle variabili della sessione. Non esiste un livello «sessione» degli override. Il backend, quando legge un parametro, passa da sé utente, gruppi e azienda; un lettore **dentro il database** (un trigger che completa una riga, una funzione che crea un soggetto) non riceve niente, e senza questa funzione gli override per utente, gruppo e azienda non scatterebbero mai.

---

### Da dove viene ogni livello

| Livello | Da dove | Se manca |
| --- | --- | --- |
| utente | l'utente autenticato della sessione | il livello salta |
| gruppo | i gruppi Django dell'utente | il livello salta |
| azienda | l'emittente attivo della sessione | il livello salta |
| funzione | il secondo argomento: chi chiede, il nome del trigger o della funzione | il livello salta |
| categoria cliente | non fa parte della sessione: dipende dal documento | sempre saltato |

Una variabile di sessione vuota vale come assente: il suo livello salta.

---

### ⭐ I gruppi si leggono solo se si può

La tabella dei gruppi è di Django, che la crea dopo il database. La funzione la cerca nel catalogo e la legge solo se esiste e se il ruolo che sta lavorando può leggerla. Altrimenti il livello gruppo resta spento, **senza errore**: i processi automatici non hanno accesso alle tabelle di Django, e il valore letto così è una proposta, non apre nessun accesso.

---

### Non giudica il valore

Non controlla che cosa il valore indica: lo fa chi lo legge, perché solo lui sa che cosa deve essere. Se il parametro non esiste, l'errore è quello della cascata. Chi non può fare a meno del valore usa `script.fn_parametro_obbligatorio_di_sessione`, che aggiunge il rifiuto del vuoto.

---

### Chi la usa

* `script.fn_parametro_obbligatorio_di_sessione`, e attraverso di lei le funzioni del valore proposto (lo stato, il tipo di contatto, il tipo di garanzia);
* `anagrafiche.fn_scrivi_dati_societari`, per i valori proposti dei dati societari;
* `vendite.fn_listini_in_scadenza_senza_successore`, per i giorni di preavviso.

---

### Test

* `db/pgtap/script/test-fn-get-parameter-di-sessione-v1.sql` — ogni livello preso dalla sessione, il livello che salta con la variabile vuota, i gruppi non leggibili.
* `db/pgtap/script/test-fn-parametro-obbligatorio-di-sessione-v1.sql` — il lettore che non ammette il vuoto.

---

### Note di migrazione

* 2026-10-18 — nasce perché il primo lettore dentro il database, lo stato proposto, passava utente, gruppi e azienda nulli e i loro override non scattavano mai.
* 2026-11-09 — esce il livello sessione degli override: la funzione non legge più la chiave di sessione. Nome e firma non cambiano.

---

{% include-markdown "signature-core.md" %}
