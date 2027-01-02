## 📘 Documentazione Concettuale – Funzione `vendite.fn_resi_da_accreditare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame fra la riga di bolla e l'ordine
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — la stessa coda, intera: lì stanno il significato di chi entra, delle etichette e dei blocchi
> * [vendite.vw_resi_righe_effettive](/dbzero/vendite/views/vw_resi_righe_effettive) — la merce davvero tornata
>
> Approfondimento funzioni:
>
> * [vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce) — il conto della merce da cui parte
> * [vendite.fn_resi_riga_accreditato_partita](/dbzero/vendite/funzioni/fn_resi_riga_accreditato_partita) — quanto è già accreditato
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — decide l'etichetta
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — il verbo, che la legge per la sua bolla
> * [vendite.fn_resi_riga_tetti_accredito](/dbzero/vendite/funzioni/fn_resi_riga_tetti_accredito) — la legge sopra la policy
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e l'accredito

---

### 🎯 Scopo Principale

La coda degli accrediti di uno o più documenti: le righe di reso per cui il conto della merce dichiara un accredito ancora dovuto.

È la sede della regola. `vendite.vw_resi_da_accreditare` è questa funzione senza filtro, e racconta chi entra in coda, come si divide l'accredito fra più resi e che cosa dicono le etichette.

Chi lavora un documento chiama la funzione: dalla vista pagherebbe il conto di tutti i resi.

---

### Come si chiede un documento

Si può chiedere per **bolla**, per **ordine**, o per tutti e due insieme: in quel caso esce l'unione.

* Senza nessuna richiesta esce **tutta** la coda. È il modo in cui la chiama la vista.
* Un elenco **vuoto** non dà nessuna riga. ⚠️ Vuoto e mancante sono due risposte opposte: chi compone l'elenco da una ricerca che può non trovare niente deve passare quello vuoto.

Chiedere un ordine vuol dire chiedere le righe di bolla che lo evadono.

---

### ⚠️ Per ordine non risponde come le partite di merce

Una riga di bolla che evade **due** ordini sta nella coda di **tutti e due**. In `vendite.fn_partite_merce`, invece, esce sotto uno solo, quello con la riga d'ordine più vecchia.

Le due risposte sono diverse perché lo sono le domande. Qui si chiede «che cosa c'è da accreditare per questo ordine», e la merce tornata riguarda entrambi.

---

### ⭐ Il numero è giusto anche leggendo poco

L'accredito di una riga di bolla si divide fra i suoi resi in ordine di arrivo. Per darne uno giusto bisogna quindi averli **tutti**: una riga chiesta senza quelle che la precedono si prenderebbe una quota già presa.

Per questo la funzione restringe per riga di **bolla**, mai per riga di reso. Chi vuole una riga sola chiede la sua bolla, e poi filtra.

---

### ⚠️ Due scelte di forma che non sono stile

* **Il corpo è legato agli oggetti che usa**, così il database ne conosce le dipendenze e il controllo delle policy attraversa la funzione. Il prezzo: aggiungere una colonna vuol dire ricreare la vista e chi la legge.
* **«Tutta la coda» e «un documento» sono due rami separati**, non un filtro facoltativo. Con una condizione del tipo «se manca, prendi tutto», il piano sarebbe uno solo e andrebbe male in entrambi i casi.

---

### Perimetro

Vale la policy di chi legge: un documento fuori perimetro non dà righe. Fa eccezione la chiamata di `vendite.fn_resi_riga_tetti_accredito`, che gira coi permessi del proprietario e quindi la legge sopra la policy, per scelta.

---

### ⚠️ Che cosa oggi non copre

Il conto della merce scende solo quando la rettifica diventa una riga da fatturare. Se il dovuto è meno di ciò che è stato reso, fra l'accredito e l'emissione la coda offre ancora una quota già impegnata. L'esempio è nella pagina della vista.

---

### Test

* `db/pgtap/vendite/test-fn-resi-da-accreditare-chiusura-v1.sql` — due resi sulla stessa riga con un dovuto che non basta a entrambi, la riga che evade due ordini, l'elenco vuoto, il perimetro, la vista come proiezione, il verbo.
* `db/pgtap/vendite/test-vw-resi-da-accreditare-contatore-v1.sql` — la regola della coda, dalla vista.

---

### Note di migrazione

* 2026-09-21 — nasce: la regola stava nella vista, e chi accreditava una riga pagava la coda di tutti (brief-db-partita-merce-per-documento).

---

{% include-markdown "signature-core.md" %}
