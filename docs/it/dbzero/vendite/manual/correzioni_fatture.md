## 📘 Documentazione Concettuale – Tabella `vendite.correzioni_fatture`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.correzioni_fatture_attivita](/dbzero/vendite/tabelle/correzioni_fatture_attivita) — le attività riservate alla fattura in correzione
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura corretta
> * [vendite.recuperi_numeri](/dbzero/vendite/tabelle/recuperi_numeri) — l'altra traccia: i numeri liberati invece che tenuti
>
> Approfondimento funzioni:
>
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) — chi scrive la riga
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — chi la chiude
> * [script.fn_check_fattura_correggibile](/dbzero/script/funzioni/fn_check_fattura_correggibile) — quando si può aprire
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Correggere una fattura numerata, tenendo numero e data»
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — le tracce che non scadono

---

### 🎯 Scopo Principale

È il registro delle correzioni di fatture numerate, quelle che tengono numero e data. Ogni riga è un atto.

Fa due mestieri. È la **traccia**: dice com'era la fattura prima, chi l'ha corretta e perché. Ed è lo **stato**: finché
la data di chiusura è vuota la correzione è aperta, e gli altri processi lasciano stare quella fattura.

---

### Aperta o chiusa, e una per volta

* Una fattura ha al più **una** correzione aperta. Dopo la chiusura se ne può aprire un'altra.
* Data di chiusura e chi ha chiuso stanno insieme: o ci sono tutti e due, o nessuno.
* Mentre è aperta, la fattura non si stampa, non si invia, non si recupera e non riceve riporti; le fatture nuove dello
  stesso cliente, sullo stesso registro, non prendono il numero.

---

### ⛔ Si tocca una volta sola

Una riga non si cancella e non si modifica, nemmeno da chi amministra il database. L'unico cambio ammesso è la chiusura,
e a patto che il resto della riga non cambi. Il rifiuto è `E_CORREZIONE_TRACCIA_IMMUTABILE`.

La scrivono solo i due verbi: l'applicazione la legge soltanto, e un operatore vede le correzioni delle aziende del suo
perimetro.

---

### Che cosa porta un atto

* **La fattura e il suo numero**: anno, serie e numero sono copiati. Sono quelli che la correzione non cambia.
* **Il mese di competenza**: quello della fattura, o in mancanza del suo lotto. Un'attività aggiunta correggendo non lo
  supera.
* **Il motivo**, obbligatorio, e la credenziale di chi ha aperto.
* **Il contenuto di prima**: testata, righe, riepiloghi IVA, rate, indirizzi, atti, note, rettifiche e fondi, come
  stavano prima dello svuotamento. È l'unico posto in cui restano.
* **I movimenti di plafond** cancellati all'apertura: dopo, nel loro registro non ci sono più.

---

### ⚠️ La fattura e il lotto sono nominati senza legame

`fattura_id` e `lotto_id` non hanno una chiave esterna, di proposito. Una fattura corretta può essere recuperata dopo, e
il suo lotto rigenerato: un legame fermerebbe quel lavoro oppure toglierebbe la riga a un registro che non deve perdere
niente.

---

### Codici errore

* `E_CORREZIONE_TRACCIA_IMMUTABILE` — cancellazione, o modifica diversa dalla chiusura.

---

### Test

* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la traccia scritta all'apertura, la chiusura, e dal catalogo la sola
  aggiunta.

---

{% include-markdown "signature-core.md" %}
