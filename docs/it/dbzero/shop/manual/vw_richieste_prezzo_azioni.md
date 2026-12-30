## 📘 Documentazione Concettuale – Vista `shop.vw_richieste_prezzo_azioni`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — una riga per richiesta di prezzo
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro in cui le tre azioni sono iscritte
>
> Approfondimento viste:
>
> * [shop.vw_richieste_prezzo_lista](/dbzero/shop/views/vw_richieste_prezzo_lista) — la lista, che prende da qui i motivi
>
> Approfondimento funzioni:
>
> * [shop.fn_check_richiesta_prezzo_decidibile](/dbzero/shop/funzioni/fn_check_richiesta_prezzo_decidibile) — rispondi e rifiuta: si può?
> * [shop.fn_check_avviso_prezzo_ripartibile](/dbzero/shop/funzioni/fn_check_avviso_prezzo_ripartibile) — fai ripartire l'avviso: si può?
> * [shop.fn_richiesta_prezzo_rispondi](/dbzero/shop/funzioni/fn_richiesta_prezzo_rispondi) — il verbo della risposta
> * [shop.fn_richiesta_prezzo_rifiuta](/dbzero/shop/funzioni/fn_richiesta_prezzo_rifiuta) — il verbo del rifiuto
> * [shop.fn_avviso_prezzo_riparti](/dbzero/shop/funzioni/fn_avviso_prezzo_riparti) — il verbo della ripartenza
> * [shop.fn_stato_invio](/dbzero/shop/funzioni/fn_stato_invio) — lo stato dell'avviso
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — le azioni dell'operatore su una richiesta di prezzo

---

### 🎯 Scopo Principale

`shop.vw_richieste_prezzo_azioni` dice, per ogni richiesta di prezzo, **che cosa l'operatore può fare** e, quando non
può, perché.

---

### ⭐ Il pulsante spento e l'errore dicono la stessa frase

Le azioni sono tre: rispondere, rifiutare, far ripartire l'avviso al cliente. Per ciascuna la vista porta due colonne, il
motivo e la chiave del suo testo, vuote quando l'azione è ammessa.

I motivi non li calcola la vista: li chiede alle stesse funzioni di controllo che i verbi chiamano prima di agire. Chi
vede il pulsante acceso può agire, e chi lo vede spento legge lo stesso motivo che il verbo gli darebbe.

Rispondere e rifiutare hanno lo stesso motivo, perché sono due esiti della stessa decisione.

---

### Il permesso non è un motivo

La vista dice se **quella riga** si può decidere, non se l'operatore ne ha il permesso. Il permesso è una proprietà di chi
guarda, uguale su tutte le righe, e l'interfaccia lo conosce per altra via.

---

### Porta anche lo stato dell'avviso

Accanto ai motivi escono lo stato dell'avviso per mail al cliente, i tentativi e l'ultimo errore del processo: servono a
capire perché «fai ripartire» è acceso o spento. Finché la richiesta non ha un esito l'avviso non esiste.

---

### Chi vede che cosa

La vista gira coi permessi di chi la legge: l'operatore vede le richieste dei carrelli che vede, cioè quelli dei clienti
delle sue aziende.

⚠️ Ci sono anche le richieste dei carrelli già confermati, che non si decidono più: per quelle il motivo dice che la
riga non c'è. La lista dell'operatore, `shop.vw_richieste_prezzo_lista`, mostra i soli carrelli aperti.

---

### Test

* `db/pgtap/shop/test-negozio-richieste-prezzo-v1.sql` (12, 15) — prima della risposta nessuna azione è fermata; dopo, la vista dà il motivo del verbo con la
  sua chiave.
* `db/pgtap/shop/test-negozio-invio-mail-v1.sql` (16-19) — il motivo della ripartenza dell'avviso, prima e dopo il fallimento.
* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — per ogni azione iscritta: la vista ha le due colonne, dipende
  dalla funzione di controllo, e il verbo la chiama.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
