## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_resi_righe_guard_origine_coerente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga che controlla
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — quali righe d'ordine evade la riga di bolla
>
> Approfondimento funzioni:
>
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — se la riga di bolla è merce
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — chi usa la riga d'ordine del reso
> * [vendite.trgfn_resi_righe_guard_quantita](/dbzero/vendite/funzioni/trgfn_resi_righe_guard_quantita) — il controllo accanto, sulla quantità

---

### 🎯 Scopo Principale

Controlla da dove viene una riga di reso: la riga di bolla dev'essere merce, e la riga d'ordine indicata dev'essere una di quelle che la bolla evadeva.

---

### Un onere non si rende

È il primo controllo. Una bolla può portare oneri (trasporto, spese), che non tornano indietro (`E_RESO_RIGA_ONERE`). Decide la natura scritta sulla riga di bolla.

Fermandolo qui, riconsegna, accredito e coda sono a posto per costruzione: nessun reso nasce su un onere.

---

### Bolla e ordine devono andare d'accordo

La riga di bolla è obbligatoria. La riga d'ordine **si ricava** da lei: è una comodità, non un'informazione nuova. Le direzioni da tenere sono due:

* la riga di bolla evade un ordine: il riferimento dev'esserci, ed essere giusto;
* la riga di bolla non evade niente: il riferimento dev'essere **vuoto**.

È lo stesso errore visto dai due lati. Presidiarne uno solo lascerebbe passare il più probabile: per lasciare un campo vuoto basta non compilarlo.

⚠️ «Giusto» non vuol dire «il primo». Una riga di bolla può evadere più righe d'ordine, e il riferimento dev'essere **una** di quelle: sceglierne una d'ufficio sarebbe un arbitrio.

---

### ⭐ Che cosa succede se è sbagliato

Il residuo dell'ordine si calcola sommando i resi **per riga d'ordine**:

* vuoto su merce ordinata: la merce torna e **l'ordine non se ne accorge**. Resta evaso, e nessuno rispedisce;
* di un altro ordine: si riapre il residuo di un ordine che non c'entra.

Il conto della merce invece non ne soffre, perché guarda la riga di bolla.

Il backend ricava già il riferimento da sé. Il controllo copre le scritture che non passano di lì.

---

### Quando scatta

All'inserimento, e quando cambia una delle due righe indicate. Viene dopo i controlli che verificano che bolla e ordine esistano: confrontare due riferimenti ha senso solo se puntano a qualcosa.

---

### ⚠️ Che cosa oggi non copre

* **Non guarda la bolla citata dal reso.** La riga può essere di una bolla diversa da quella da cui il reso dichiara di nascere, e niente nel database lo ferma: lo controlla il backend. (RE-1)
* **Legge sotto la policy di chi scrive.** Una riga di bolla che chi scrive non vede sembra senza natura e senza ordine: col riferimento vuoto passa. (RE-11)

---

### Codici errore

* `E_RESO_RIGA_ONERE` — la riga di bolla è un onere.
* `E_RESO_ORIGINE_INCOERENTE` — la riga d'ordine manca, è di un altro ordine, o c'è dove non dovrebbe. Il contesto dice quale dei tre casi.

---

### Test

* `db/pgtap/vendite/test-resi-righe-guard-origine-coerente-v1.sql` — i tre casi sbagliati, e quello giusto.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — l'onere rifiutato.

---

### Note di migrazione

* 2026-08-17 — nasce col conto della merce per riga di bolla.
* 2026-11-03 — ferma anche gli oneri, che prima la bolla non aveva (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
