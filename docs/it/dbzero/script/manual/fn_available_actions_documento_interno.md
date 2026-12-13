## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_documento_interno`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari), [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche), [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — le testate delle tre famiglie
>
> Approfondimento funzioni:
>
> * [script.fn_available_actions_inventario](/dbzero/script/funzioni/fn_available_actions_inventario), [script.fn_available_actions_rettifica](/dbzero/script/funzioni/fn_available_actions_rettifica), [script.fn_available_actions_trasferimento](/dbzero/script/funzioni/fn_available_actions_trasferimento) — gli involucri che il backend chiama
> * [magazzino.fn_documento_interno_transizioni](/dbzero/magazzino/funzioni/fn_documento_interno_transizioni) — quali azioni esistono da questo stato
> * [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile) — se «Registra» è acceso, e se no perché
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12: la capability e le sue regole

---

### 🎯 Scopo Principale

La capability di un documento interno di magazzino (inventario, rettifica o trasferimento) per
il dettaglio dell'API: **quali azioni proporre, quali spegnere e perché, che cosa si può ancora
modificare**. È ciò che il drawer legge per disegnare la barra dei pulsanti, senza sapere niente
delle regole che ci stanno dietro.

---

### Che cosa risponde

| Chiave | Che cosa dice |
| --- | --- |
| `stato_codice` | lo stato corrente |
| `available_actions` | una voce per **transizione richiedibile**: `key` (`conferma` · `riapri` · `annulla`), `target_state`, `label_key`, `requires_confirm`, `enabled`, `reason`, `reason_key`, `manuale` |
| `can_change_state` | c'è almeno un'azione, **anche spenta**: la barra deve comparire proprio per mostrare il pulsante grigio col suo motivo (§12.2 punto 2) |
| `can_edit_testata`, `can_edit_righe`, `can_delete` | lo stato è `DRAFT`: lo **stesso** predicato dei controlli che rifiuterebbero |
| `can_registra`, `can_registra_reason`, `can_registra_reason_key`, `can_registra_reason_valori` | il flag del verbo irreversibile e il suo primo motivo; `can_registra_reason_valori` sono i segnaposti della frase, `[]` quando si registra |
| `stato_info_key` | sugli stati chiusi (`POSTED`, `CANCEL`), la nota che dice che cosa è successo e qual è la strada; `NULL` altrove |

Solo l'annullamento chiede conferma: è l'uscita da cui non si torna (`CANCEL` è definitivo).

Le chiavi di traduzione emesse sono `magazzino.documenti_interni.azione.{conferma, riapri,
annulla}`, `magazzino.documenti_interni.registra_reason.{non_confermato, gia_registrato,
annullato, senza_righe, righe_non_postabili}` (le emette la check) e
`magazzino.documenti_interni.stato_info.{posted, cancel}`: senza le voci nei locales del
frontend, il pulsante mostra un'etichetta vuota. Le presidia `scripts/check_i18n_keys.py`.

---

### ⭐ Non contiene nessuna regola, ed è il suo pregio

Le azioni vengono dalla **matrice** che il guard degli stati fa rispettare; la terna di
«Registra» dal **primo motivo** della check che le registrazioni sollevano. Questa funzione
compone, non decide: un pulsante non può promettere ciò che il database rifiuterà, non perché
qualcuno tenga allineate due copie, ma perché la copia è una sola.

---

### ⚠️ `POSTED` non è un pulsante

La matrice ammette `CONFIRM → POSTED`, ma quella porta la apre **solo** l'operazione di
registrazione, firmandosi con la sua variabile di transazione: un pulsante «porta a POSTED»
prenderebbe `E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE`. Perciò `POSTED` esce dalle
`available_actions` e rientra come terna `can_registra`: il verbo irreversibile, che chiede
l'azione `registra_magazzino`.

---

### ⚠️ Fuori perimetro: `NULL`, non una capability vuota

Gira con i permessi di chi la chiama, sotto la sicurezza di riga: se la testata non si legge
(inesistente, o di un'altra azienda) la funzione torna `NULL`, e il «non trovato» lo dà il
backend sulla testata. È lo stampo delle capability di `vendite`.

Ed è il motivo per cui la testata si guarda **prima** di chiamare la check: la check su un
documento non visibile *solleva*, e una capability non solleva mai.

---

### Un corpo, un involucro per famiglia

La regola è la stessa per le tre famiglie: una matrice, un guard, una check. Il corpo è uno, e
riceve la famiglia come primo argomento. Gli involucri esistono perché il backend chiama per
**entità** (`fn_available_actions_<entità>`, come negli altri domini), e perché il giorno in cui
una famiglia avesse una chiave in più si sdoppia l'involucro, non la regola.

---

### ⚠️ Che cosa oggi non copre

Gli involucri sono tre, uno per famiglia, ma il backend conosce solo l'inventario e la rettifica:
oggi la capability del trasferimento non la legge nessuno.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — famiglia diversa da `INVENTARIO`, `RETTIFICA`, `TRASFERIMENTO`, o
  id nullo o non positivo: chi chiama è rotto.

---

### Test

`db/pgtap/magazzino/test-capability-documenti-interni-v1.sql`: la matrice confrontata con ciò
che il guard lascia davvero passare, transizione per transizione (test 3); le azioni stato per
stato; la terna di «Registra». Il test passa dagli involucri dell'inventario e della rettifica.
`db/pgtap/magazzino/test-documenti-interni-merce-e-identita-v1.sql`: «Registra» spento col motivo
della merce, per la rettifica e, dall'involucro, per il trasferimento.

---

### Note di migrazione

* 2026-09-22 — nasce (`brief-db-magazzino-lotto-2-bis-be-fe`, R-1) per inventario e
  rettifica, con i due involucri.
* 2026-09-28 — il corpo accetta la terza famiglia, il trasferimento interno
  (`brief-db-magazzino-lotto-3-scarico-da-ddt`); l'involucro del trasferimento non nasce.
* 2026-11-15 — entra `can_registra_reason_valori`, i segnaposti del primo motivo
  (`brief-db-stati-documento-dal-vocabolario`).
* 2026-12-12 — nasce l'involucro del trasferimento (`brief-db-revisione-magazzino`).

---

{% include-markdown "signature-core.md" %}
