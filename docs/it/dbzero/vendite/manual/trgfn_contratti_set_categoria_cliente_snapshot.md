## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_contratti_set_categoria_cliente_snapshot`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la tabella su cui è montato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — la categoria di partenza
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — il lucchetto che ferma la categoria fuori bozza

---

### 🎯 Scopo Principale

Alla nascita di un contratto copia la categoria del cliente dal billing account, se chi crea non l'ha indicata.

---

### ⭐ Una fotografia

Il valore si prende dall'anagrafica una volta sola, poi è un fatto del contratto. Se il cliente viene riclassificato l'anno dopo, il contratto già attivo continua a valere sulle condizioni con cui è stato firmato.

Dopo una riclassificazione billing account e contratto dicono quindi cose diverse, ed è voluto: per il contratto vale la sua.

---

### Chi la ferma

Non questa funzione, che lavora solo alla nascita. In bozza la categoria si cambia: una riclassificazione mentre il contratto si prepara è legittima. Fuori bozza la ferma il lucchetto della testata, con le altre condizioni (`E_DOC_CONDIZIONI_FUORI_BOZZA`).

---

### ⚠️ Se il billing account non ha categoria, resta vuota

Il valore si copia così com'è, senza errori. Fuori bozza non si può più rimediare, perché anche riempire un vuoto è un cambio: la finestra per farlo è la bozza.

---

### Test

* `db/pgtap/vendite/test-contratto-stati-dal-vocabolario-v1.sql` — la copia alla nascita; la categoria si cambia in bozza e non fuori.

---

### Note di migrazione

* 2026-11-14 — si ritira il ramo che fermava la categoria fuori bozza: era una seconda copia del lucchetto, che parla prima. Il suo codice, `E_CONTRATTO_CATEGORIA_SNAPSHOT_IMMUTABILE`, resta a catalogo come obsoleto
  (brief-db-stati-documento-dal-vocabolario).

---

{% include-markdown "signature-core.md" %}
