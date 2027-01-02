## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_listini_righe_guard_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la tabella su cui è montato
> * [config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni) — il vocabolario, che dice qual è la bozza
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — la riga nuova
> * [vendite.vw_listini_righe_azioni](/dbzero/vendite/views/vw_listini_righe_azioni) — la riga che c'è
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_riga_scrivibile](/dbzero/script/funzioni/fn_check_listino_riga_scrivibile) — la regola
> * [script.fn_check_listino_riga_rettificabile](/dbzero/script/funzioni/fn_check_listino_riga_rettificabile) — la regola della rettifica
> * [vendite.fn_rettifica_riga_listino](/dbzero/vendite/funzioni/fn_rettifica_riga_listino) — il verbo della rettifica
> * [vendite.fn_varia_prezzi_versione_listino](/dbzero/vendite/funzioni/fn_varia_prezzi_versione_listino) — il verbo della variazione percentuale
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — che cosa si cambia in ogni stato

---

### 🎯 Scopo Principale

Fa sì che le righe di listino si scrivano **solo in bozza**: rifiuta ogni inserimento, modifica o eliminazione in una versione attivata.

La regola non sta qui: la dice `script.fn_check_listino_riga_scrivibile`, e il guard ne solleva il primo motivo. Le stesse risposte le danno le viste
che l'interfaccia legge, quindi il pulsante e l'errore non possono dire due cose diverse.

---

### Che cosa ammette

| Versione | Riga nuova, modifica, eliminazione | Rettifica del prezzo (dal verbo) |
| --- | --- | --- |
| in bozza | sì | no: si modifica (`E_RIGA_LISTINO_RETTIFICA_IN_BOZZA`) |
| attivata, in vigore oggi | no (`E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA`) | sì, finché il prezzo non è stato usato (`E_RIGA_LISTINO_PROPAGATA`) |
| attivata, non ancora iniziata | no (`E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA`) | no (`E_RIGA_LISTINO_RETTIFICA_NON_IN_VIGORE`) |
| attivata, già finita | no (`E_RIGA_LISTINO_VERSIONE_CHIUSA`) | no (`E_RIGA_LISTINO_VERSIONE_CHIUSA`) |

La bozza è lo stato che il vocabolario marca come iniziale.

---

### ⭐ La porta della rettifica

La sola scrittura di una riga fuori dalla bozza è la rettifica, che passa dal suo verbo: chiede il motivo e lascia la traccia. Il verbo apre la porta
per una riga, con la variabile di transazione `zeroerp.listino_riga_rettifica`. Il guard la onora solo dal proprietario della tabella, e solo per una
modifica che cambia il prezzo e `meta`; lì risponde la regola della rettifica. Una porta aperta che cambia altro ricade sulla regola di sempre.

È la stessa forma della porta che governa la fine di una versione attivata.

---

### Il verbo nel registro

Le righe si aggiungono, si modificano e si eliminano direttamente, e chi le rifiuta è questo guard. Per questo nel registro è lui il verbo delle azioni
`AGGIUNGI_RIGA_LISTINO` e `MODIFICA_RIGA_LISTINO`: ognuna tocca sempre una riga, e il guard la giudica.

⚠️ La **variazione percentuale** no. È un gesto della versione, che può non prendere nessuna riga: un filtro che non trova articoli, una versione senza
righe accese. Lì il guard non scatterebbe. Ha il suo verbo, che chiede la stessa regola alla versione prima di toccare le righe. Le righe che scrive
passano comunque da qui.

---

### Codici errore

* `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA`, `E_RIGA_LISTINO_VERSIONE_CHIUSA` — una scrittura fuori dalla bozza.
* `E_RIGA_LISTINO_RETTIFICA_IN_BOZZA`, `E_RIGA_LISTINO_RETTIFICA_NON_IN_VIGORE`, `E_RIGA_LISTINO_PROPAGATA` — dentro la porta della rettifica.

---

### Test

* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — la regola, le viste e i tre guard rispondono uguale.
* `db/pgtap/vendite/test-listino-rettifica-riga-v1.sql` — il verbo, la porta, il pulsante della rettifica.

---

{% include-markdown "signature-core.md" %}
