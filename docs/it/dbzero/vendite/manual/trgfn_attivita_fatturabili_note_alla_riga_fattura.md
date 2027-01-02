## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — la tabella su cui è montato
> * [vendite.note_attivita_fatturabili](/dbzero/vendite/tabelle/note_attivita_fatturabili) — le note da copiare
> * [vendite.note_fatture](/dbzero/vendite/tabelle/note_fatture) — le note della fattura
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga, e il kit di cui può essere un pezzo
>
> Approfondimento funzioni:
>
> * [script.fn_note_righe_copia](/dbzero/script/funzioni/fn_note_righe_copia) — la copia, comune a tutta la catena di vendita
> * [vendite.trgfn_note_fatture_guard_riga_dalla_generazione](/dbzero/vendite/funzioni/trgfn_note_fatture_guard_riga_dalla_generazione) — il guard che ammette solo questa strada
>
> Guide:
>
> * [Righe del documento](/guide/righe-del-documento) — le note di riga lungo la catena di vendita

---

### 🎯 Scopo Principale

Quando un'attività fatturabile si lega a una riga di fattura, copia su quella riga le note dell'attività. È l'unica strada con cui le
note di riga e di kit arrivano in fattura.

---

### Quando scatta

Dopo la scrittura, quando il legame con la riga di fattura passa da vuoto a valorizzato, o nasce già valorizzato. Un passaggio da una
riga a un'altra non copia: l'attività si stacca prima, e si lega di nuovo.

---

### Che cosa copia, e dove

* **Le note di riga** dell'attività diventano note della riga di fattura, con posizione, flag di stampa, stile e lingua. Si mettono in
  coda a quelle che la riga ha già nella stessa posizione.
* **Le note del kit** vanno sulla **testa del kit**, quando la riga di fattura è il pezzo di un kit: la nota parla del kit, non del
  componente.

⭐ **Una volta sola.** Più attività possono finire raggruppate nella stessa riga di fattura, e i pezzi di un kit portano tutti le
stesse note del kit. Una nota con la stessa posizione e lo stesso testo di una che c'è già non si ripete.

---

### ⛔ La porta che nessun altro apre

Le note di riga della fattura non si scrivono a mano: devono dire ciò che diceva il documento da cui la riga nasce. Il guard delle
note di fattura le ammette solo da una porta, fatta di due condizioni: il segnale `zeroerp.note_fattura_riga` acceso su **quella** riga e
la scrittura fatta dal proprietario.

Questa funzione gira coi diritti del proprietario, accende il segnale prima della copia e lo spegne dopo, anche quando la copia
fallisce. L'applicazione che accendesse il segnale da sé non aprirebbe niente.

---

### Codici errore

Non ne ha di suoi. Se la riga di fattura non esiste esce in silenzio, e parla la chiave esterna.

---

### Test

* `db/pgtap/vendite/test-note-riga-fattura-dalla-generazione-v1.sql` — il montaggio, la copia una volta sola, la porta chiusa per
  l'applicazione, le note scritte a mano rifiutate.
* `db/pgtap/vendite/test-righe-catena-descrizione-note-v1.sql` — la nota dal documento fino alla fattura.
* `db/pgtap/vendite/test-righe-catena-kit-v1.sql` — le note del kit sulla sua testa.

---

{% include-markdown "signature-core.md" %}
