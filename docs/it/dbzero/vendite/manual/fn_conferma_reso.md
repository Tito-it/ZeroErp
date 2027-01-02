## 📘 Documentazione Concettuale – Funzione `vendite.fn_conferma_reso`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — la testata
> * [vendite.resi_righe_rientri](/dbzero/vendite/tabelle/resi_righe_rientri) — la merce che rientra
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — quale stato è di emissione
> * [config.transizioni_stati_reso](/dbzero/config/tabelle/transizioni_stati_reso) — i passaggi ammessi, e il permesso che chiedono
>
> Approfondimento viste:
>
> * [vendite.vw_resi_righe_effettive](/dbzero/vendite/views/vw_resi_righe_effettive) — la merce davvero tornata
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_reso](/dbzero/vendite/funzioni/fn_annulla_reso) — il verbo opposto
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — il permesso del passaggio
> * [script.fn_check_reso_merce](/dbzero/script/funzioni/fn_check_reso_merce) — i controlli della merce
> * [vendite.fn_reso_merce_da_rientrare](/dbzero/vendite/funzioni/fn_reso_merce_da_rientrare) — che cosa rientra
> * [vendite.fn_posta_reso](/dbzero/vendite/funzioni/fn_posta_reso) — i carichi di magazzino
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — lo stato dell'ordine
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — che cosa si può fare dopo
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso della merce
> * [Gestione magazzino](/guide/gestione-magazzino) — il rientro
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — stati, verbi e permessi

---

### 🎯 Scopo Principale

Conferma un reso: gli dà il numero, fa rientrare la merce in magazzino, riapre il residuo dell'ordine e, se la bolla è stata resa per intero, la porta a `RESO`.

Tutto sta in una transazione. Prima della conferma un reso è un'intenzione e non ha nessun effetto: è qui che diventa reale.

---

### Chi può, e su quale reso

Gira coi permessi del proprietario, quindi controlla da sé:

* **il perimetro**: il reso si prende, e si blocca, fra quelli che chi agisce può vedere. Un reso di un'altra azienda risponde come uno che non c'è;
* **il permesso**: quello scritto nella riga del passaggio, *Conferma reso*, prima di qualunque scrittura. Vale per ogni conferma, anche di un reso che non muove merce.

---

### Da quale stato

La destinazione è lo stato che il vocabolario marca come **emissione**. Da dove ci si arriva lo dice la matrice dei passaggi: oggi dalla bozza. Un reso già confermato lo ferma il controllo del permesso (`E_DOC_GIA_NELLO_STATO`).

Serve almeno una riga attiva.

---

### Che cosa succede, in ordine

1. **La merce si controlla**, se il reso ne fa rientrare. Il verbo blocca la bolla d'origine e solleva il primo motivo di `script.fn_check_reso_merce`, la stessa check che spegne il pulsante: manca il magazzino, i rientri non coprono le righe, rientrerebbe più di quanto era uscito, il giorno è chiuso.
2. **Nascono i rientri automatici**, dove non c'è niente da scegliere.
3. **Lo stato cambia**, e con lui arriva il numero.
4. **Gli ordini si ricalcolano**, quelli delle righe per riconsegna: la merce tornata riapre il residuo.
5. **La bolla passa a `RESO`**, se è stata resa per intero.
6. **La merce si carica**, un carico per rientro, al costo dell'uscita.

La bolla si blocca prima dei controlli perché il tetto di ogni prelievo somma i rientri di tutti i suoi resi: due conferme insieme si mettono in fila lì.

---

### La bolla resa per intero

Passa a `RESO` solo una bolla `CONSEGNATO`, e solo quando i resi **confermati** coprono tutta la merce. Contano tutti i tipi di reso; le bozze no. Su un reso parziale la bolla resta `CONSEGNATO`.

⭐ **Conta solo la merce.** Un onere della bolla (trasporto, spese) non si rende: se contasse, una bolla con un onere non arriverebbe mai a `RESO`. Decide la natura scritta sulla riga.

Lo stesso conto lo fa l'annullo, al contrario: le due funzioni cambiano insieme.

---

### Il residuo dell'ordine si riapre da sé

La quantità evasa non si tocca: la legge del residuo conta i resi confermati, e qui si aggiorna solo lo **stato** dell'ordine.

---

### ⚠️ Che cosa oggi non copre

* **Un reso che non muove merce non blocca la bolla.** Il conto «resa per intero» si fa senza lucchetto: due resi della stessa bolla confermati insieme non si vedono a vicenda. (RE-4)
* **La riga resa può non essere della bolla citata dal reso.** Nessun controllo lo impone. Lo stato cambia alla bolla citata dal reso; la merce rientra dai prelievi della riga. (RE-1)
* **La frase di `E_RESO_STATO_NON_CONFERMABILE` nomina lo stato `DRAFT`**, mentre la regola sta nella matrice. (RE-6)

---

### Codici errore

* `E_VALIDAZIONE` — reso mancante o non valido.
* `E_RESO_NOT_FOUND` — il reso non c'è, o è fuori dal perimetro.
* `E_PERMESSO_NEGATO` — manca *Conferma reso*.
* `E_DOC_GIA_NELLO_STATO` — il reso è già confermato.
* `E_RESO_STATO_NON_CONFERMABILE` — da quello stato non si conferma.
* `E_RESO_SENZA_RIGHE` — nessuna riga attiva.
* `E_RESO_MAGAZZINO_OBBLIGATORIO`, `E_RESO_RIENTRI_INCOMPLETI`, `E_RESO_RIENTRO_OLTRE_USCITO`, e i motivi del magazzino — dalla check della merce.

---

### Test

* `db/pgtap/vendite/test-resi-motore-v1.sql` — numero, residuo riaperto, bolla a `RESO`, la bozza che non conta.
* `db/pgtap/magazzino/test-reso-carico-v1.sql` — il permesso, la check, i rientri automatici e i carichi.
* `db/pgtap/magazzino/test-reso-carico-kit-seriali-v1.sql` — kit, lotti, seriali e ubicazioni.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — la bolla con un onere va a `RESO`.
* `db/pgtap/vendite/test-reso-stati-dal-vocabolario-v1.sql` — gli stati dal vocabolario e dalla matrice.

---

### Note di migrazione

* 2026-07-13 — nasce col reso di vendita (brief-db-resi-vendita).
* 2026-09-28 — la conferma fa rientrare la merce, e controlla da sé perimetro e permesso (brief-db-magazzino-lotto-3-bis-carico-da-reso).
* 2026-10-25 — il permesso si legge dalla riga del passaggio (brief-modello-documento-vendita).
* 2026-11-03 — il reso totale conta solo la merce (brief-db-addebito-trasporto-ordine).
* 2026-11-14 — gli stati si leggono dal vocabolario (brief-db-stati-documento-dal-vocabolario).

---

{% include-markdown "signature-core.md" %}
