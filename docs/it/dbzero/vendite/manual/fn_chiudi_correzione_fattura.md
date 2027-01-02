## 📘 Documentazione Concettuale – Funzione `vendite.fn_chiudi_correzione_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — la correzione, che qui si chiude
> * [vendite.correzioni_fatture_attivita](/dbzero/vendite/tabelle/correzioni_fatture_attivita) — la riserva, che cade con la chiusura
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — il tentativo di invio nuovo
>
> Approfondimento funzioni:
>
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) — l'apertura
> * [vendite.fn_correzione_riprendi_attivita](/dbzero/vendite/funzioni/fn_correzione_riprendi_attivita) — il passo che viene prima
> * [vendite.fn_fattura_incoerenze](/dbzero/vendite/funzioni/fn_fattura_incoerenze) — le otto condizioni, le stesse della numerazione
> * [vendite.fn_popola_fatture_rettifiche](/dbzero/vendite/funzioni/fn_popola_fatture_rettifiche) — il legame fra una nota di credito e la sua fattura
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Correggere una fattura numerata, tenendo numero e data»

---

### 🎯 Scopo Principale

Chiude la correzione di una fattura rigenerata: la riporta allo stato del suo lotto, col numero che aveva.

Restituisce la correzione, lo stato raggiunto e il tentativo di invio aperto, se ne è nato uno.

---

### Dove sta nel giro

È l'ultimo passo. Prima, nella stessa transazione, chi chiama ha ripreso le attività, riscritto le righe, rifatto fondi,
IVA, rate e plafond, e portato la fattura in `EMESSA`. Se questo verbo si ferma torna indietro tutto, e la correzione
resta aperta.

Serve l'azione `correggi_fattura_numerata`. Il perimetro sulla fattura lo controlla il verbo, che lavora coi diritti del
proprietario.

---

### Che cosa controlla

1. **La fattura è rigenerata.** È in `EMESSA`, il suo lotto è definitivo o inviato, e ogni attività ripresa sta su una
   sua riga. ⚠️ Una ripresa senza riga resterebbe emessa e mai fatturata. L'errore è tecnico: i passi li fa il programma,
   e l'operatore non ha niente da correggere.
2. **Ha delle righe.**
3. **Il documento torna.** Valgono le stesse otto condizioni della numerazione, lette dalla stessa sede: il numero c'è
   già, e non deve finire su un documento che non lo meriterebbe.

⭐ Un plafond che non basta **non ferma**. La capienza può essere stata usata da fatture successive, e la parte scoperta è
già passata all'aliquota ordinaria, come in ogni fatturazione.

---

### Che cosa fa

1. Rifà il legame documentale di una nota di credito, che lo svuotamento aveva tolto.
2. Porta la fattura a definitiva, e da lì allo stato del suo lotto.
3. Se il lotto è già inviato apre un tentativo di invio nuovo, **per quella fattura sola**, col numero di tentativo
   successivo.
4. Segna la correzione chiusa, con chi e quando. Da lì la riserva sulle attività non vale più.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca l'azione.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — fattura assente nella chiamata, oppure non ancora rigenerata.
* `E_FATTURA_NON_TROVATA` — la fattura non esiste o è fuori perimetro.
* `E_CORREZIONE_NON_APERTA` — la fattura non ha una correzione aperta.
* `E_FATTURA_SENZA_RIGHE` — la rigenerazione non ha prodotto righe.
* `E_CORREZIONE_DOCUMENTO_INCOERENTE` — almeno una delle otto condizioni non torna. La frase le elenca.

---

### Test

* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la chiusura su un lotto inviato, col tentativo nuovo per la sola
  fattura corretta, e i rifiuti.
* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — la chiusura che toglie il blocco alle altre fatture del cliente.

---

{% include-markdown "signature-core.md" %}
