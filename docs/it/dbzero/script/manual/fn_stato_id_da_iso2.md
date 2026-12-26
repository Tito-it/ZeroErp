## 📘 Documentazione Concettuale – Funzione `script.fn_stato_id_da_iso2`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati](/dbzero/config/tabelle/stati) — gli stati, col codice ISO2 non univoco
>
> Approfondimento funzioni:
>
> * [script.fn_stato_id_dichiarato](/dbzero/script/funzioni/fn_stato_id_dichiarato) — lo stato detto dal chiamante, con il suo errore per il codice che non esiste
> * [script.fn_stato_proposto_id](/dbzero/script/funzioni/fn_stato_proposto_id) — lo stato proposto da parametro, con il suo errore per il parametro sbagliato
>
> Guide:
>
> * [Configurazione e gestione dei parametri](/guide/configurazione-e-gestione-parametri) — il parametro dello stato proposto

---

### 🎯 Scopo Principale

Restituisce l'id dell'unico stato di `config.stati` che porta un codice ISO2; il codice vale in
maiuscolo e senza spazi in testa e in coda.

---

### Una riga, nessuna, più righe

| Caso | Esito |
| --- | --- |
| una riga | il suo id |
| nessuna riga, o codice vuoto | nulla: il «non trovato» lo giudica il chiamante |
| più righe | `E_STATO_ISO2_AMBIGUO` |

⭐ Il «non trovato» resta al chiamante perché non è lo stesso errore dappertutto: un codice detto
da chi crea un soggetto che non esiste (`E_CODICE`, in `script.fn_stato_id_dichiarato`) non è un
parametro configurato male (`E_DEFAULT_ERRATO`, in `script.fn_stato_proposto_id`).

---

### Perché conta le righe

`config.stati.codice_iso2` **non è univoco, e non deve esserlo**: l'elenco ISTAT tiene righe
storiche dello stesso paese con codici catastali diversi. Prendere una riga qualsiasi vorrebbe dire
scegliere a caso: qui il caso diventa un errore.

---

### Chi la chiama

* `script.fn_stato_proposto_id` — lo stato proposto da parametro, letto da molti trigger di
  normalizzazione e dalle porte di creazione;
* `script.fn_stato_id_dichiarato` — lo stato detto dal chiamante, nelle porte di creazione dei
  soggetti (`anagrafiche.fn_crea_soggetto_pf` e `_pg`) e nella domanda d'iscrizione.

Il secondo parametro dice chi la chiede: finisce nel contesto dell'errore.

---

### Codici errore

* `E_STATO_ISO2_AMBIGUO` — più stati portano lo stesso codice ISO2.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzo-libero-due-forme-v1.sql` — un codice portato da più stati
  solleva l'errore, un codice che nessuno porta restituisce nulla.

---

{% include-markdown "signature-core.md" %}
