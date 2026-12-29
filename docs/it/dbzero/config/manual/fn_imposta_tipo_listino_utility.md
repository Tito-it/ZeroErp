## 📘 Documentazione Concettuale – Funzione `config.fn_imposta_tipo_listino_utility`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.listini_tipologie_utilities](/dbzero/config/manual/listini_tipologie_utilities) — la matrice che scrive
> * [config.utilities](/dbzero/config/tabelle/utilities) · [config.listini_tipologie](/dbzero/config/manual/listini_tipologie)
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_listini_guard_tipologia_utility](/dbzero/vendite/manual/trgfn_listini_guard_tipologia_utility) — il guard che legge la matrice quando nasce un listino
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — il permesso
>
> Viste:
>
> * [config.vw_listini_tipologie_utilities_seed](/dbzero/config/manual/vw_listini_tipologie_utilities_seed) — quali righe ha proposto il programma
>
> Guide:
>
> * [L'utility: per quale tipo di business lavora l'azienda](/guide/tipo-di-business-utility)

---

### 🎯 Scopo Principale

Ammette, spegne o riaccende **un tipo di listino per un'utility**. È l'unica strada con cui l'applicazione
scrive la matrice `config.listini_tipologie_utilities`, che per il resto legge soltanto: senza una riga accesa
nella matrice, su quell'utility non nasce nessun listino di quel tipo.

```sql
SELECT config.fn_imposta_tipo_listino_utility(<utility_id>, <tipologia_id>, <attivo>);
```

Rende l'`id` della riga della matrice.

---

### La regola

* **Un verbo solo** per creare, accendere e spegnere. Se la coppia manca la crea con lo stato chiesto; se c'è, ne
  cambia lo stato. La riga è sempre la stessa: utility e tipo sono la sua chiave, e non si cambiano.
* **Chiamata ripetuta con lo stesso stato**: non scrive niente e rende lo stesso `id`.
* ⭐ **Il permesso è del SUPER_ADMIN**, controllato in prima riga sull'utente della sessione
  (`app.current_user_id`). L'utente non è un parametro. Senza utente in sessione il verbo rifiuta.
* ⚠️ **Spegnere una coppia in uso è ammesso.** I listini e le righe di contratto che ci sono restano. Un listino
  nuovo di quel tipo è rifiutato (`E_LISTINO_TIPOLOGIA_UTILITY`), e così una riga nuova di contratto o di offerta
  con un articolo di quel tipo (`E_RIGA_TIPOLOGIA_FUORI_UTILITY`).
* Una riga non si cancella: si spegne.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PERMESSO_NEGATO` | chi chiama non è SUPER_ADMIN, o in sessione non c'è un utente |
| `E_SCRIPT_CHIAMATA_NON_VALIDA` | uno dei tre argomenti è `NULL` |
| `E_PADRE_INESISTENTE` | l'utility o il tipo di listino non esistono: lo dice il trigger della tabella, non il verbo |

Un tipo di listino ritirato e gli altri controlli della tabella li dicono i suoi trigger e i suoi vincoli: il verbo
non li ricopia.

---

### Forma

`SECURITY DEFINER`, `search_path` fissato, `EXECUTE` tolto a `PUBLIC`. Scrive con `IF EXISTS → UPDATE`, altrimenti
`INSERT`, sotto `SELECT … FOR UPDATE` sulla riga.

---

### Test

* `db/pgtap/config/test-tipi-listino-utility-v1.sql` — permesso, argomenti, nascita, spegnimento e riaccensione
  sulla stessa riga, effetti su listini, contratti e offerte.
* Nei pgTAP la matrice si scrive con
  [dbops.fn_pgtap_imposta_tipo_listino_utility](/dbzero/dbops/manual/fn_pgtap_imposta_tipo_listino_utility).

---

### Note di migrazione

* 2026-12-29 — nasce (`brief-db-be-fe-tipi-di-listino-per-utility`).

---

{% include-markdown "signature-core.md" %}
