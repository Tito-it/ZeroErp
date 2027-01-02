## 📘 Documentazione Concettuale – Funzione `vendite.fn_programma_chiusura_versione_listino`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione di cui cambia la fine
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — perché «Chiudi» è spento
>
> Approfondimento funzioni:
>
> * [script.fn_check_versione_listino_chiudibile](/dbzero/script/funzioni/fn_check_versione_listino_chiudibile) — che cosa vieta la nuova fine
> * [vendite.fn_listino_contratti_senza_prezzi](/dbzero/vendite/funzioni/fn_listino_contratti_senza_prezzi) — quanti contratti restano scoperti, da mostrare prima
> * [vendite.fn_listino_versione_ferma](/dbzero/vendite/funzioni/fn_listino_versione_ferma) — quando la fine non si tocca più
> * [vendite.fn_listino_versione_stato_visibile](/dbzero/vendite/funzioni/fn_listino_versione_stato_visibile) — in vigore, futura, finita
> * [vendite.trgfn_listini_versioni_guard_per_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_per_stato) — la porta della fine
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — come finisce un listino, e come si riapre

---

### 🎯 Scopo Principale

È il verbo «Chiudi» di una versione di listino attivata: ne fissa la fine della validità, la sposta, oppure la toglie.

Restituisce la versione, la fine di prima e quella di adesso.

---

### Tre gesti, una data

* **Chiudere**: si scrive una fine, da oggi in avanti. È una chiusura programmata, e la versione resta in uso fino a quel giorno compreso.
* **Prolungare**: si sposta la fine, o la si toglie lasciando la data vuota.
* **Riaprire** una versione finita, se è l'ultima del listino: i suoi prezzi tornano in uso, anche per i giorni fra la vecchia fine e oggi.

Lo stato scritto non cambia in nessuno dei tre: che la versione sia in vigore, futura o finita lo dicono le date.

---

### In ordine

1. **Si mette in fila.** Blocca prima la riga del listino, poi la versione: i gesti sulle versioni dello stesso listino passano uno alla volta. Non
   trovata o fuori perimetro: `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND`.
2. **Ciò che vieta**, sul campo della fine:
   * la versione è in bozza: la fine si decide insieme alle altre date;
   * è finita e il listino ha già una versione successiva: è storia;
   * la fine nuova è nel passato: i documenti già datati dopo perderebbero il prezzo;
   * si riapre una versione finita, e una sua riga oggi non sarebbe più ammessa.
3. **La nuova fine**, con la porta aperta solo per questa versione e subito richiusa. Se la data è quella di prima non scrive niente.

---

### Che cosa giudicano gli altri

* Una fine prima dell'inizio: il controllo comune delle date.
* Un periodo più lungo che arriva a un giorno in cui l'unità di un prezzo non si converte: il guard del periodo.
* Togliere la fine quando dopo c'è già un'altra versione attivata: il divieto di sovrapposizione.

---

### ⭐ Perché serve un verbo

Una modifica diretta della fine di una versione attivata la rifiuta la tabella (`E_LISTINO_VERSIONE_FINE_SOLO_DAL_VERBO`). Altrimenti la regola
«la fine non sta nel passato» si aggirerebbe con una scrittura qualunque.

Per aprire la porta la funzione gira coi permessi del proprietario della tabella, e controlla il perimetro da sé, come l'attivazione. Il permesso
d'area lo chiede il backend.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca la versione.
* `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND` — non c'è, o è fuori perimetro.
* `E_LISTINO_VERSIONE_NON_CHIUDIBILE` — in bozza, o finita con una successiva.
* `E_LISTINO_VERSIONE_FINE_NEL_PASSATO` — la fine è prima di oggi.
* `E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA` — una riga oggi non potrebbe starci.

---

### Test

* `db/pgtap/vendite/test-fn-chiudi-clona-versione-listino-v1.sql` — chiudere, spostare, togliere la fine; i rifiuti; la porta.
* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la riapertura.
* `db/pgtap/vendite/test-listino-uom-periodo-v1.sql` — la riapertura oltre una conversione che non c'è più.

---

### Note di migrazione

* 2026-10-29 — nasce al posto della modifica diretta della data che faceva il backend.
* 2026-12-16 — una versione finita che è l'ultima del listino si può riaprire.

---

{% include-markdown "signature-core.md" %}
