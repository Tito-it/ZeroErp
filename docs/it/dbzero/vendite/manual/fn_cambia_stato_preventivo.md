## 📘 Documentazione Concettuale – Funzione `vendite.fn_cambia_stato_preventivo(...)`

> **Ultimo aggiornamento**: 1 dicembre 2026
>
> 👀 **Vedi anche**
>
[vendite.preventivi](/dbzero/vendite/tabelle/preventivi)
> [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi)
> [config.transizioni_stati_preventivi](/dbzero/config/tabelle/transizioni_stati_preventivi)
> [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio)
> [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato)
> [vendite.trgfn_preventivi_guard_transizione](/dbzero/vendite/funzioni/trgfn_preventivi_guard_transizione)
> [vendite.trgfn_preventivi_guard_annullamento](/dbzero/vendite/funzioni/trgfn_preventivi_guard_annullamento)

---
### 🎯 Scopo Principale

`vendite.fn_cambia_stato_preventivo(p_preventivo_id, p_stato)` è il **verbo** di ogni cambio di
stato manuale di un preventivo. Porta il preventivo nello stato chiesto e ritorna lo stato di
prima e quello nuovo.

Il verbo non giudica il passaggio da solo. Controlla il perimetro e il permesso, poi scrive lo
stato attraverso la porta comune dei documenti. Che il passaggio sia ammesso lo decidono i guard
della tabella, all'`UPDATE`.

---

### Regole principali

* **Il perimetro.** La testata si legge con il predicato della policy e si blocca (`FOR UPDATE`).
  Un preventivo fuori dal perimetro dell'operatore risponde come inesistente.
* **Lo stato chiesto** è un `codice_interno` del vocabolario `config.stati_doc_preventivi`, e deve
  essere uno stato attivo.
* **Il permesso** viene dalla riga del passaggio in `config.transizioni_stati_preventivi`
  (`script.fn_guard_passaggio`), prima di ogni scrittura. Un passaggio che fa un processo (per
  esempio la scadenza, o l'evasione dello smistamento) non si chiede qui.
* **Lo stato lo scrive `script.fn_doc_scrivi_stato`**, l'unica strada che la porta della tabella
  lascia passare. Il resto lo giudicano i guard della tabella:
  * la matrice delle transizioni;
  * le condizioni dell'emissione: righe attive e totale (`vendite.trgfn_preventivi_guard_transizione`);
  * i prezzi all'accettazione;
  * l'annullabilità (`vendite.trgfn_preventivi_guard_annullamento`) e i legami con altri documenti.
* **Chi cambia lo stato** non lo passa il chiamante: `user_update` lo scrive il trigger di audit, con
  l'operatore della sessione (GUC `app.jwt_user`).
* `SECURITY DEFINER`, con `search_path` bloccato.

---

### Parametri

| Parametro | Tipo | Note |
|-----------|------|------|
| `p_preventivo_id` | `vendite.preventivi.id%TYPE` | ID del preventivo. Obbligatorio, > 0. |
| `p_stato` | `config.stati_doc_preventivi.codice_interno%TYPE` | `codice_interno` dello stato di destinazione (es. `'EMESSO'`). |

---

### 📦 Output

| Campo | Tipo | Descrizione |
|-------|------|-------------|
| `preventivo_id` | bigint | ID del preventivo |
| `stato_precedente` | varchar | `codice_interno` dello stato prima del cambio |
| `stato_nuovo` | varchar | `codice_interno` dello stato dopo il cambio |

---

### Codici errore

Quelli che solleva il verbo. Gli errori del passaggio (matrice, emissione, prezzi,
annullabilità) li sollevano i guard della tabella: sono nelle loro pagine.

| Codice | Quando |
|--------|--------|
| `E_PARAMETRO_INVALIDO` | `p_preventivo_id` NULL o <= 0 |
| `E_PREV_NOT_FOUND` | Preventivo inesistente o fuori dal perimetro dell'operatore |
| `E_STATO_WORKFLOW_NON_TROVATO` | Nessuno stato attivo con quel `codice_interno` |
| `E_DOC_GIA_NELLO_STATO` | Il preventivo è già nello stato chiesto (`script.fn_guard_passaggio`) |
| `E_DOC_PASSAGGIO_DI_PROCESSO` | Il passaggio lo fa un processo, non un cambio manuale (`script.fn_guard_passaggio`) |

---

### Esempio d'uso

```sql
-- Emissione preventivo
SELECT * FROM vendite.fn_cambia_stato_preventivo(42, 'EMESSO');

-- Accettazione
SELECT * FROM vendite.fn_cambia_stato_preventivo(42, 'ACCETTATO');
```

---

{% include-markdown "signature-core.md" %}
