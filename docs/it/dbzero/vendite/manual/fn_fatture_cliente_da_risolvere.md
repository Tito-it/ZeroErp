## 📘 Documentazione Concettuale – Funzione `vendite.fn_fatture_cliente_da_risolvere`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture dello stesso cliente
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — l'ultimo tentativo dice se è scartata
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — le correzioni aperte
>
> Approfondimento funzioni:
>
> * [vendite.fn_assign_numero_fattura](/dbzero/vendite/funzioni/fn_assign_numero_fattura) — si ferma se l'elenco non è vuoto
> * [vendite.fn_snapshot_fattura_lotto](/dbzero/vendite/funzioni/fn_snapshot_fattura_lotto) — lo segnala già sulla bozza
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — il gesto che toglie una fattura dall'elenco
> * [vendite.fn_fattura_precede](/dbzero/vendite/funzioni/fn_fattura_precede) — l'altra domanda: quale fattura viene prima
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Il cliente con una fattura da risolvere»

---

### 🎯 Scopo Principale

Elenca le **altre fatture dello stesso cliente** che vanno messe a posto prima di numerare quella indicata, dalla più vecchia, col
motivo in una frase. Nessuna riga vuol dire che da questo lato si può numerare.

---

### La regola

Entra nell'elenco una fattura **numerata**, dello stesso billing account e della stessa azienda, diversa da quella indicata, se:

* è **scartata dallo SDI**: il suo ultimo tentativo di invio è scartato, in qualunque registro sia;
* oppure è **in correzione**: ha una correzione aperta, ed è dello **stesso registro**.

Chi è tutte e due le cose compare una volta, come scartata.

⭐ **Perché ferma solo quel cliente.** Una fattura scartata o in correzione può ancora cambiare contenuto. Una fattura nuova dello stesso
cliente, numerata nel frattempo, nascerebbe dopo un documento che non è ancora quello definitivo. Gli altri clienti non c'entrano, e
vanno avanti.

---

### Chi la usa, e come

* **La numerazione si ferma** (`E_FATTURA_CLIENTE_DA_RISOLVERE`) e nomina le fatture da sistemare. Prende la fila della sequenza **prima**
  di chiedere: è la stessa dell'apertura di una correzione, e senza le due si leggerebbero a vicenda com'erano.
* **La bozza lo segnala** con un avviso, senza fermarsi. L'avviso si ritira quando la fattura prende il numero.

---

### Come si esce dall'elenco

Chiudendo la correzione. Una scartata ne esce quando la chiusura della sua correzione apre un tentativo nuovo: l'ultimo tentativo non è
più quello scartato. Se anche il nuovo invio è scartato, torna.

---

### ⚠️ Che cosa oggi non copre

* **La parte sulla scartata aspetta chi registri gli scarti**: nessuna funzione scrive ancora gli esiti dello SDI.
* **Una scartata che non si può correggere**, per esempio perché intestata al cliente sbagliato, non ha un modo per essere dichiarata
  risolta.
* La funzione legge col perimetro di chi chiama: una fattura che non si vede, o un id che non esiste, non dà righe né errori.

---

### Test

* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — la correzione e lo scarto fermano solo il loro cliente, la bozza lo segnala, il
  blocco cade alla chiusura.

---

{% include-markdown "signature-core.md" %}
