## 📘 Documentazione Concettuale – Funzione `vendite.fn_attiva_versione_listino`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione che si attiva
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — perché «Attiva» è spento
>
> Approfondimento funzioni:
>
> * [script.fn_check_versione_listino_attivabile](/dbzero/script/funzioni/fn_check_versione_listino_attivabile) — che cosa vieta l'attivazione
> * [vendite.fn_versioni_listino_da_chiudere](/dbzero/vendite/funzioni/fn_versioni_listino_da_chiudere) — le precedenti che si chiudono
> * [vendite.trgfn_listini_versioni_guard_per_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_per_stato) — la porta della fine
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la vita di una versione
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — il verbo e il permesso sul passaggio

---

### 🎯 Scopo Principale

È il verbo «Attiva» di una versione di listino: da bozza diventa attivata, i suoi prezzi entrano in uso e le versioni precedenti che si
sovrappongono si chiudono, tutto in una transazione.

Restituisce la versione, lo stato di prima e quello nuovo, e quante versioni ha chiuso.

---

### In ordine

1. **Si mette in fila.** Blocca prima la riga del listino, poi la versione: i gesti sulle versioni dello stesso listino passano uno alla
   volta. Senza, qualcuno potrebbe riaprire l'ultima versione finita mentre un altro ne attiva una successiva.
2. **Il perimetro.** Una versione che non c'è, o di un'azienda fuori dal perimetro, è `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND`.
3. **Lo stato e il permesso**, con la regola comune a tutti i documenti: se è già attivata è `E_DOC_GIA_NELLO_STATO`; serve l'azione
   `attiva_listino` del passaggio.
4. **Ciò che vieta**, prima di toccare altre versioni (sotto).
5. **Le precedenti si chiudono** il giorno prima della decorrenza nuova. Sono quelle che dice
   `vendite.fn_versioni_listino_da_chiudere`, la stessa che riempie l'anteprima: quello che si mostra è quello che si fa.
6. **Lo stato** si scrive per ultimo.

---

### Che cosa ferma l'attivazione

Il primo motivo di `script.fn_check_versione_listino_attivabile`, lo stesso che spegne il pulsante:

* la versione è spenta;
* non ha nemmeno un prezzo: né una riga, né un kit con un prezzo che valga in un giorno della versione;
* una quota fissa a canone, riga o kit, non ha la periodicità;
* un prezzo è in un'unità che, in un giorno del periodo, non si converte per l'articolo.

La bozza resta libera di essere incompleta: si giudica quando si attiva.

---

### Attivata non vuol dire «in vigore»

Vuol dire «non è più una bozza». Se la versione è futura, in vigore o già finita lo dicono le date. Una bozza con la fine già passata si
attiva, e nasce finita.

Una versione precedente **già finita** non si accorcia. Se il suo periodo tocca la decorrenza nuova l'attivazione si ferma sul divieto di due
versioni nello stesso giorno (`E_VENDITE_LISTINO_VERSIONE_OVERLAP`).

---

### La porta della fine

La fine di una versione attivata cambia solo dai verbi. Per chiudere le precedenti questo apre una porta, una versione alla volta, e la
richiude: il guard per stato la onora solo se chi scrive è il proprietario della tabella. Per questo la funzione gira coi permessi del
proprietario e controlla il perimetro da sé. Il permesso d'area lo chiede il backend.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca la versione.
* `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND` — non c'è, o è fuori perimetro.
* `E_DOC_GIA_NELLO_STATO` — è già attivata.
* `E_LISTINO_VERSIONE_SPENTA`, `E_LISTINO_VERSIONE_SENZA_RIGHE`, `E_LISTINO_VERSIONE_QUOTA_FISSA_SENZA_PERIODICITA`,
  `E_LISTINO_UOM_NON_CONVERTIBILE` — i quattro motivi qui sopra.
* `E_CONFIG_MANCANTE` — il vocabolario degli stati non ha quello di arrivo.

---

### Test

* `db/pgtap/vendite/test-listino-versione-al-modello-v1.sql` — l'attivazione, l'anteprima, le precedenti chiuse, la porta.
* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — non accorcia una versione già finita.
* `db/pgtap/vendite/test-listino-uom-periodo-v1.sql` — la bozza rotta dal catalogo non si attiva.

---

### Note di migrazione

* 2026-10-28 — nasce col modello del documento portato sulla versione di listino.

---

{% include-markdown "signature-core.md" %}
