## 📘 Documentazione Concettuale – Funzione `script.fn_cliente_dal_billing_account`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — la fonte: ogni billing account sa di quale cliente e di quale utility è
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_clienti_sync_utility_from_ba](/dbzero/anagrafiche/funzioni/trgfn_clienti_sync_utility_from_ba) — chiamante: il cliente
> * [vendite.trgfn_ordini_normalize](/dbzero/vendite/funzioni/trgfn_ordini_normalize) — chiamante: l'ordine
> * [vendite.trgfn_ddt_normalize](/dbzero/vendite/funzioni/trgfn_ddt_normalize) — chiamante: il DDT
> * [vendite.trgfn_resi_guard_cliente_ddt](/dbzero/vendite/funzioni/trgfn_resi_guard_cliente_ddt) — il reso, che le copie le prende dal suo DDT e non da qui

---

### 🎯 Scopo Principale

Il cliente e la utility di un documento sono quelli del suo billing account: la funzione li mette quando il documento non li
dice, e rifiuta il documento quando ne dice di diversi.

Un billing account è una fornitura di un cliente: un luogo (l'istanza) e un servizio (la utility, per esempio gas o energia
elettrica), intestati a un ruolo cliente. Cliente, ordine e DDT portano, oltre al billing account, due colonne che dicono le
stesse cose: il ruolo del cliente e la utility. Sono **copie**, comode per le liste e i filtri, e questa funzione è l'unico
posto che dice quanto valgono.

---

### Una copia non detta si riempie, una copia diversa si rifiuta

Il chiamante passa il billing account e le due copie che il documento propone. Una copia vuota vuol dire «non detta».

* Una copia **non detta** prende il valore del billing account.
* Una copia **diversa** da quella del billing account è un errore, `E_DOC_CLIENTE_DIVERSO_DA_BA`: la frase dice quale delle
  due non torna (il cliente o la utility), di quale documento e di quale billing account si parla; il campo dell'errore è la
  colonna del documento che il chiamante indica, così il backend evidenzia il campo giusto (sul DDT è il destinatario).
* **Senza billing account** non c'è niente da copiare: il documento senza cliente (un DDT di trasferimento) tiene i suoi valori.

Le chiavi esterne composte verso il billing account restano: sono la rete sotto, per chi scrivesse senza passare dai trigger.

---

### 🔀 Il «quando» resta al documento

La funzione dice **cosa** valgono le copie, non **quando** guardarle: questo dipende dal documento, e lo decide il chiamante.

* **Cliente** e **ordine**: alla nascita, e se qualcuno prova a cambiare una delle colonne (ma lì parla prima il blocco di
  colonna, perché fornitura e cliente non cambiano).
* **DDT**: alla nascita, e in bozza quando cambia il billing account. Allora la copia che chi scrive non ha toccato arriva qui
  come non detta, e segue il billing account nuovo. Fuori bozza il cliente della bolla è bloccato.

Per questo è una funzione e non un trigger: sul DDT le copie si risolvono **dopo** che il normalize ha ereditato il billing
account dall'ordine, e fra quel trigger e i guard finali non c'è una fascia libera.

---

### ⚠️ Un billing account che non si vede

Il billing account si legge con i permessi di chi scrive, sotto la RLS. Uno inesistente e uno di un'altra azienda rispondono
allo stesso modo, con `E_CODICE`. Non viene scritto niente di sbagliato in nessuno dei due casi.

L'identificativo di transazione per il log il chiamante lo passa vuoto: il log prende la transazione in corso, mentre quello
della riga sarebbe la scrittura precedente.

---

### Codici errore

* `E_DOC_CLIENTE_DIVERSO_DA_BA` — il ruolo del cliente o la utility proposti dal documento non sono quelli del billing account.
* `E_CODICE` — il billing account non esiste, o chi scrive non lo vede.

---

### Test

* `db/pgtap/vendite/test-esecutivi-ba-coppia-v1.sql` — l'ordine col ruolo di un altro cliente, il DDT col destinatario di un
  altro cliente, il billing account cambiato in bozza con le copie che lo seguono, l'ordine con la utility sbagliata, il cliente
  col ruolo di un altro soggetto, il billing account tolto in bozza.

---

### Note di migrazione

* 2026-10-10 — prende il posto di tre copie della stessa regola, nei trigger del cliente, dell'ordine e del DDT, che allo
  stesso errore davano tre risposte diverse: il cliente copiava solo la utility e rispondeva con un codice suo, l'ordine e il
  DDT finivano sull'errore tecnico della chiave esterna. Da allora i tre documenti rispondono con la stessa frase.

---

{% include-markdown "signature-core.md" %}
