## 📘 Documentazione Concettuale – Vista `vendite.vw_listini_righe_azioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — le righe di cui dice le azioni
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — le azioni della versione, riga nuova compresa
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_riga_scrivibile](/dbzero/script/funzioni/fn_check_listino_riga_scrivibile) — la regola della modifica
> * [script.fn_check_listino_riga_rettificabile](/dbzero/script/funzioni/fn_check_listino_riga_rettificabile) — la regola della rettifica
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — il guard, che solleva lo stesso motivo
> * [vendite.fn_rettifica_riga_listino](/dbzero/vendite/funzioni/fn_rettifica_riga_listino) — il verbo della rettifica
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — che cosa si cambia in ogni stato

---

### 🎯 Scopo Principale

Dice, per ogni riga di listino, se si può modificare o rettificare, e se no perché.

È ciò che l'interfaccia legge per accendere i pulsanti. Un motivo vuoto vuol dire che l'azione si può fare.

---

### Le due azioni

| Azione | Quando è spenta | Chi la rifiuta, se ci si prova |
| --- | --- | --- |
| **Modifica ed elimina** (`MODIFICA_RIGA_LISTINO`) | `VERSIONE_CHIUSA`: la versione è finita. `VERSIONE_NON_IN_BOZZA`: è il listino in uso, o lo sarà | il guard di stato delle righe |
| **Rettifica** del prezzo (`RETTIFICA_RIGA_LISTINO`) | `VERSIONE_IN_BOZZA`: la riga si modifica. `VERSIONE_CHIUSA`. `NON_IN_VIGORE`: la versione non è quella di oggi. `RIGA_PROPAGATA`: un documento ha già usato il prezzo | il verbo della rettifica |

Su ogni riga al più una delle due è accesa: in bozza si modifica, nel listino in vigore si rettifica. Di ogni motivo esce anche la chiave di traduzione.

La riga **nuova** non è qui, perché una riga che non c'è non ha una sua voce: la sua azione sta nella vista delle versioni.

---

### ⭐ Il motivo è quello dell'errore

La vista chiama le stesse regole che il guard e il verbo sollevano. Il pulsante spento e il rifiuto non possono dire due cose diverse.

---

### Che cosa vede

Le sole righe dei listini del proprio perimetro. Anche i documenti che citano una riga si leggono col perimetro di chi guarda.

⚠️ Si filtra per versione o per riga: ogni riga costa due controlli, e uno cerca il prezzo in tutti i documenti che lo possono citare.

---

### Test

* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — la modifica: vista, regola e guard rispondono uguale.
* `db/pgtap/vendite/test-listino-rettifica-riga-v1.sql` — la rettifica.

---

{% include-markdown "signature-core.md" %}
