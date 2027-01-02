## 📘 Documentazione Concettuale – Vista `vendite.vw_ordini_vendita_azioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine, che porta il segno
>
> Approfondimento viste:
>
> * [vendite.vw_ddt_vendita_azioni](/dbzero/vendite/views/vw_ddt_vendita_azioni) — la gemella della bolla
>
> Approfondimento funzioni:
>
> * [vendite.fn_ordine_conferma_vendita](/dbzero/vendite/funzioni/fn_ordine_conferma_vendita) — il verbo del pulsante
> * [vendite.fn_check_ordine_vendita_confermabile](/dbzero/vendite/funzioni/fn_check_ordine_vendita_confermabile) — la regola, la stessa per pulsante e verbo
> * [anagrafiche.fn_cliente_sospeso_del_billing_account](/dbzero/anagrafiche/funzioni/fn_cliente_sospeso_del_billing_account) — se il cliente è sospeso
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — «Conferma la vendita» a un cliente sospeso

---

### 🎯 Scopo Principale

Dice, per ogni ordine, se il pulsante «Conferma la vendita» è acceso e, se è spento, perché.

Con la risposta porta ciò che serve a decidere se mostrarlo: se il cliente è sospeso, e se la vendita è già confermata, quando e da chi.

---

### ⭐ Il pulsante e il verbo non possono dire due cose diverse

Il motivo viene dalla stessa funzione che il verbo interroga prima di scrivere. Motivo vuoto: l'azione è ammessa. Il motivo esce in due forme, il codice e la chiave della frase da mostrare.

| Motivo | Quando |
| --- | --- |
| `VENDITA_GIA_CONFERMATA` | il segno c'è già |
| `ORDINE_ANNULLATO` | l'ordine non ha più bolle da sbloccare |

⚠️ Il **permesso** non è fra i motivi: chi non ha l'azione `emetti_ordine` vede il motivo vuoto, e il rifiuto arriva dal verbo.

---

### Acceso non vuol dire utile

Il motivo non guarda se il cliente è sospeso: la vendita si può confermare anche quando non serve. Se mostrare il pulsante lo decide chi legge, con `cliente_sospeso`.

`cliente_sospeso` è la situazione di oggi, non quella di quando l'ordine è nato: chi viene sospeso dopo si ferma lo stesso.

---

### Chi la legge

Il backend, per i soli ordini che sta mostrando. Calcola una risposta per ogni riga che restituisce: si legge chiedendo quegli ordini, non tutti. Gira con i permessi di chi interroga, quindi mostra i soli ordini del suo perimetro.

---

### Test

* `db/pgtap/shop/test-negozio-freno-bolla-v1.sql` — il motivo prima e dopo la conferma, l'ordine annullato.

---

{% include-markdown "signature-core.md" %}
