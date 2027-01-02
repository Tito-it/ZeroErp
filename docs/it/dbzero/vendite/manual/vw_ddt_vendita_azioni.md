## 📘 Documentazione Concettuale – Vista `vendite.vw_ddt_vendita_azioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla, che porta il segno
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_vendita_azioni](/dbzero/vendite/views/vw_ordini_vendita_azioni) — la gemella dell'ordine
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_conferma_vendita](/dbzero/vendite/funzioni/fn_ddt_conferma_vendita) — il verbo del pulsante
> * [vendite.fn_check_ddt_vendita_confermabile](/dbzero/vendite/funzioni/fn_check_ddt_vendita_confermabile) — la regola, la stessa per pulsante e verbo
> * [vendite.fn_ddt_vendita_confermata](/dbzero/vendite/funzioni/fn_ddt_vendita_confermata) — il segno che vale
> * [anagrafiche.fn_cliente_sospeso_del_billing_account](/dbzero/anagrafiche/funzioni/fn_cliente_sospeso_del_billing_account) — se il cliente è sospeso
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — la bolla al cliente sospeso

---

### 🎯 Scopo Principale

Dice, per ogni bolla, se il pulsante «Conferma la vendita» è acceso e, se è spento, perché.

Con la risposta porta ciò che serve a decidere se mostrarlo: se il cliente è sospeso, e se la vendita è già confermata.

---

### ⭐ Il pulsante e il verbo non possono dire due cose diverse

Il motivo viene dalla stessa funzione che il verbo interroga prima di scrivere. Motivo vuoto: l'azione è ammessa. Il motivo esce in due forme, il codice e la chiave della frase da mostrare.

| Motivo | Quando |
| --- | --- |
| `SI_CONFERMA_SULL_ORDINE` | la bolla evade un ordine: la conferma si fa lì |
| `VENDITA_GIA_CONFERMATA` | il segno c'è già |
| `DDT_NON_IN_BOZZA` | la bolla è emessa o annullata: non c'è niente da sbloccare |

⚠️ Il **permesso** non è fra i motivi: chi non ha l'azione `emetti_ordine` vede il motivo vuoto, e il rifiuto arriva dal verbo.

---

### Due colonne che si somigliano

* `vendita_confermata` è il segno che **vale per l'emissione**: quello degli ordini che la bolla evade, tutti, o il suo se non ne evade.
* `vendita_confermata_at` e chi l'ha confermata sono il segno scritto **sulla bolla**. Su una bolla nata da un ordine sono vuoti anche quando la vendita è confermata.

`cliente_sospeso` è la situazione di oggi, non quella di quando la bolla è nata: chi viene sospeso dopo si ferma lo stesso.

---

### Chi la legge

Il backend, per le sole bolle che sta mostrando. Calcola una risposta per ogni riga che restituisce: si legge chiedendo quelle bolle, non tutte. Gira con i permessi di chi interroga, quindi mostra le sole
bolle del suo perimetro.

---

### Test

* `db/pgtap/shop/test-negozio-freno-bolla-v1.sql` — il motivo prima e dopo la conferma, la bolla da ordine, quella emessa e quella annullata.

---

{% include-markdown "signature-core.md" %}
