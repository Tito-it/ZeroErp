## 📘 Documentazione Concettuale – Funzione `script.fn_riga_posizione_in_coda`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_default_posizione_descrizione](/dbzero/script/funzioni/trgfn_righe_default_posizione_descrizione) — il trigger che la chiama
> * [dbops.fn_trigger_lettura_ammessa](/dbzero/dbops/funzioni/fn_trigger_lettura_ammessa) — chi può chiedere una lettura da proprietario
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento#3-il-posto-della-riga) — il posto della riga

---

### 🎯 Scopo Principale

Dà il primo posto libero in fondo a un documento, per una riga che nasce.

---

### ⭐ In fila, un inserimento alla volta

Due persone che aggiungono una riga allo stesso documento leggerebbero lo stesso ultimo numero. Prima di contare si prende
quindi il lucchetto della testata: la seconda aspetta la prima. Documenti diversi non si aspettano.

---

### Conta tutte le righe, non quelle che si vedono

Gira coi diritti del proprietario: sotto la row security di chi scrive potrebbe contare solo una parte delle righe e dare
un posto già preso.

Proprio per questo non accetta nomi di tabelle: riceve il trigger che la chiama, e tabella, colonna e testata le ricava
dal suo montaggio. Risponde solo al trigger della posizione, su tabelle del proprietario.

Se la row security fosse forzata anche sul proprietario non darebbe un numero parziale: tace, e la riga la giudicano la
policy e i vincoli.

---

### Codici errore

* `E_DBOPS_CHIAMATA_NON_VALIDA`: chi chiama non è il trigger della posizione, o la colonna del montaggio non porta a una testata.

---

### Test

* `db/pgtap/vendite/test-righe-posizione-in-coda-v1.sql` — la coda di ogni documento, più righe in un inserimento solo, e la
  lettura che risponde solo al suo trigger.

---

{% include-markdown "signature-core.md" %}
