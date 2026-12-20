## 📘 Documentazione Concettuale – Trigger function `script.trgfn_componenti_guard_pending`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — uno dei due montaggi
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — l'altro montaggio
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — la stessa regola sulla riga, con l'elenco delle colonne che si possono toccare
> * [vendite.trgfn_preventivi_righe_componenti_guard_pending](/dbzero/vendite/funzioni/trgfn_preventivi_righe_componenti_guard_pending) — la copia per dominio sui componenti del preventivo
> * [vendite.trgfn_ordini_righe_componenti_guard_pending](/dbzero/vendite/funzioni/trgfn_ordini_righe_componenti_guard_pending) — la copia per dominio sui componenti dell'ordine
> * [vendite.trgfn_ddt_righe_componenti_guard_pending](/dbzero/vendite/funzioni/trgfn_ddt_righe_componenti_guard_pending) — la copia per dominio sui componenti del DDT
>
> Guide:
>
> * [Gestione Listini e Pricing](/guide/gestione-listini) — il prezzo fuori politica e la sua approvazione

---

### 🎯 Scopo Principale

Ferma le modifiche a un componente di kit mentre il suo prezzo aspetta l'esito di una richiesta di approvazione. I
dati su cui si giudica la richiesta non cambiano finché la richiesta non è chiusa.

---

### Che cosa resta fermo in attesa

Il guard interviene solo se il componente era già in attesa prima della modifica. Allora rifiuta il cambio di un
elenco fisso di colonne: la riga a cui il componente appartiene, il legame di distinta e il componente, coefficiente
e quantità, unità e quantità operative, prezzo, IVA e origine del prezzo, ordine e stato acceso o spento. Le colonne
fuori elenco si cambiano: l'esito e la pratica dell'approvazione, i metadati, l'audit e il `tx_id`.

La colonna che lega il componente alla sua riga ha un nome diverso su ogni tabella: arriva come argomento del
montaggio. È montato `BEFORE UPDATE`, nella fase dei guard, sui componenti di contratti ed eccezioni d'offerta.

---

### ⚠️ Che cosa oggi non copre

* **Le colonne arrivate dopo l'elenco.** L'elenco nomina le colonne da fermare, e le colonne nuove restano libere
  finché qualcuno non le aggiunge. Oggi la versione di listino, la riga di listino e il contesto del risolutore del
  prezzo non ci sono: con un prezzo in attesa di approvazione se ne cambia la provenienza. Il guard della riga,
  `script.trgfn_righe_guard_pending`, elenca invece le colonne che si possono toccare, e una colonna nuova nasce
  ferma.
* **Quattro copie della stessa regola.** Sui componenti di preventivi, ordini e DDT la regola la tengono tre funzioni
  per dominio dello schema `vendite`, con lo stesso corpo e la colonna della riga scritta dentro. Le tabelle gemelle
  hanno così due sedi per la stessa regola.

---

### Codici errore

* `E_COMPONENTE_PREZZO_PENDENTE` — si cambia una colonna ferma di un componente in attesa di approvazione.

---

### Test

* `db/pgtap/vendite/test-contratti-righe-componenti-v1.sql` — il rifiuto di una modifica di struttura su un
  componente di contratto in attesa; il caso si salta quando i dati non hanno un componente in attesa.
* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — lo stesso rifiuto, dalla copia del preventivo.

---

### Note di migrazione

* 2026-05-26 — nasce per raccogliere i guard per dominio dei componenti; ne prende il posto su contratti ed
  eccezioni d'offerta, mentre su preventivi, ordini e DDT restano montate le copie.

---

{% include-markdown "signature-core.md" %}
