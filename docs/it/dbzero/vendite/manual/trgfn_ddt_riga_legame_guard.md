## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ddt_riga_legame_guard`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame con la riga d'ordine
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — il legame con la riga di reso
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_riga_correggi_qta_evasa](/dbzero/vendite/funzioni/fn_ddt_riga_correggi_qta_evasa) — l'unico verbo che cambia la quantità
> * [vendite.fn_ddt_riga_ritira_legami](/dbzero/vendite/funzioni/fn_ddt_riga_ritira_legami) — il ritiro dei legami di una riga
> * [vendite.fn_annulla_ddt](/dbzero/vendite/funzioni/fn_annulla_ddt) — l'annullo, che li ritira fuori bozza
> * [vendite.fn_doc_porta_ritiro_ammette](/dbzero/vendite/funzioni/fn_doc_porta_ritiro_ammette) — la porta dell'annullo
> * [vendite.trgfn_dlt_block_ordrig_ddtrig](/dbzero/vendite/funzioni/trgfn_dlt_block_ordrig_ddtrig) — la riga tolta in bozza
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — ferma inserimenti e modifiche fuori bozza
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — chi toglie un legame

---

### 🎯 Scopo Principale

Protegge il legame fra una riga di bolla e ciò che consegna, la riga d'ordine o la riga di reso: nessuno lo cambia o lo toglie a mano.

Regge una regola sola: **il legame fotografa ciò che è spedito**. Da lui dipendono il residuo dell'ordine, il suo stato e quanto resta da riconsegnare di un reso.

---

### Chi può fare che cosa

| Operazione | Chi la può fare |
| --- | --- |
| cambiare la quantità | solo `vendite.fn_ddt_riga_correggi_qta_evasa`, che cambia anche la riga |
| spostare il legame su un'altra riga | nessuno |
| togliere il legame, con la bolla in bozza | il ritiro, quando si toglie la riga |
| togliere il legame, con la bolla fuori bozza | solo l'annullo della bolla, dopo la conferma |
| cambiare nota e dati accessori | chiunque possa scrivere la riga |

Tutto il resto è rifiutato (`E_DDT_LEGAME_EVASIONE_SOLO_DA_VERBO`).

---

### ⭐ Le porte, e perché non sono uguali

Una porta è un parametro di sessione che nomina **quella** riga o **quella** bolla, e vale fino alla fine della transazione. Se nessuno l'ha aperta, è chiusa.

* **La quantità** vuole il parametro e, in più, che a scrivere sia il proprietario della tabella, cioè che si sia dentro il verbo.
* **Il ritiro in bozza** vuole solo il parametro. È una scelta: la bozza la scrive l'applicazione, che toglie la riga direttamente, e niente è ancora partito.
* **Il ritiro fuori bozza** vuole anche la porta dell'annullo di quella bolla, che si apre solo al proprietario. Un'applicazione che accendesse i parametri da sé resterebbe fuori.

La bolla che non c'è più vale come bozza: è la cancellazione di una bozza, che porta via le sue righe.

---

### Uno solo per i due legami

È montata sulle due tabelle con il nome della colonna della quantità e di quella che punta al documento a monte. Le due regole non possono divergere, perché sono la stessa.

Lo stato della bolla si legge con i permessi del proprietario: righe e testate sono sotto la policy, e «non la vedo» non deve passare per «non c'è più».

---

### Che cosa non giudica

* **La nascita del legame.** In bozza un legame si può inserire, e che quantità, articolo e cliente tornino lo dicono i controlli delle due tabelle. Fuori bozza lo ferma il controllo delle righe.
* **Quanto si può evadere.** Il tetto è di `vendite.trgfn_ordini_ful_guard_consistenza` e `vendite.trgfn_resi_riconsegne_guard`.

Fuori bozza, su una modifica, parla prima il controllo delle righe («il documento non è in bozza»). La cancellazione la governa solo questa funzione.

---

### Codici errore

* `E_DDT_LEGAME_EVASIONE_SOLO_DA_VERBO` — si cambia o si toglie un legame da fuori. È un errore di programma: dall'interfaccia non ci si arriva.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — la funzione è montata con gli argomenti sbagliati.

---

### Test

* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — la modifica, lo spostamento e la cancellazione diretti rifiutati; la correzione, la riga tolta e l'annullo ammessi.
* `db/pgtap/vendite/test-ddt-stati-dal-vocabolario-v1.sql` — la bozza letta dal vocabolario.

---

### Note di migrazione

* 2026-10-11 — nasce (brief-db-ddt-righe-evase-dall-ordine); lo stesso giorno la porta dell'annullo diventa quella comune a tutti i documenti
  (brief-db-annullo-documento-con-legami).

---

{% include-markdown "signature-core.md" %}
