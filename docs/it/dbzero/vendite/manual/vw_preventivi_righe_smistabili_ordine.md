## 📘 Documentazione Concettuale – Vista `vendite.vw_preventivi_righe_smistabili_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — chi le ha già prese
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_smistabili_commessa](/dbzero/vendite/views/vw_preventivi_righe_smistabili_commessa) — la gemella dei servizi
>
> Approfondimento funzioni:
>
> * [vendite.fn_push_preventivo_a_ordine](/dbzero/vendite/funzioni/fn_push_preventivo_a_ordine) — lo smistamento, che copia da qui
> * [vendite.fn_preventivo_ha_residuo_ordine](/dbzero/vendite/funzioni/fn_preventivo_ha_residuo_ordine) — se resta merce da ordinare
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — che cosa è merce
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento

---

### 🎯 Scopo Principale

Elenca le righe di preventivo che si possono ancora portare in un ordine: la merce non ancora ordinata.

---

### ⭐ La regola sta qui, e solo qui

Lo smistamento copia le righe da questa vista, e la domanda «resta merce da ordinare?» la legge lei pure. Da quella domanda dipendono il
pulsante e lo stato del preventivo.

---

### Quando una riga c'è

* è attiva;
* è **merce**, cioè la sua natura ha per destinazione l'ordine. Una riga senza natura, di prima che la natura esistesse, resta fuori: si
  tratta come un servizio;
* nessuna riga d'ordine l'ha già presa. Una riga sta in un ordine solo, e lo garantisce anche un vincolo di unicità.

Annullato l'ordine, la sua riga lascia quella del preventivo, che torna qui.

Lo stato del documento non si guarda: lo fa chi legge.

---

### Porta anche la data chiesta dal cliente

⚠️ Lo smistamento copia la riga da qui: una colonna che l'ordine deve ricevere e che la vista non espone si perde nel passaggio, senza un
errore.

La vista applica il perimetro di chi la interroga.

---

### ⚠️ Che cosa oggi non copre

* **La merce con quantità negativa compare come da ordinare, ma non si può ordinare.** La vista non guarda la quantità, e la riga d'ordine
  ammette solo valori positivi: lo smistamento che la comprende si ferma (PR-2).

---

### Test

* `db/pgtap/vendite/test-date-consegna-ordine-v1.sql` — la data chiesta dal cliente.
* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — la riga che torna da ordinare dopo l'annullo.

---

### Note di migrazione

* 2026-09-13 — si aggiunge la data chiesta dal cliente, che nel passaggio all'ordine si perdeva.
* 2026-11-03 — «è merce» viene dalla funzione comune; prima il filtro era scritto qui.

---

{% include-markdown "signature-core.md" %}
