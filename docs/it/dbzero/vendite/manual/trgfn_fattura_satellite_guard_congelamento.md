## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fattura_satellite_guard_congelamento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) · [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) · [vendite.fatture_indirizzi](/dbzero/vendite/tabelle/fatture_indirizzi) · [vendite.fatture_atti](/dbzero/vendite/tabelle/fatture_atti) · [vendite.note_fatture](/dbzero/vendite/tabelle/note_fatture) — i satelliti sorvegliati
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata, per la sola intestazione congelata
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — la soglia
>
> Approfondimento funzioni:
>
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset del lotto: la GUC e il proprietario
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia delle fatture di un lotto
> * [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_fattura) — la soglia dei riepiloghi IVA, che qui non ci sono
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Quando il documento si congela»

---

### 🎯 Scopo Principale

Impedisce di scrivere i **satelliti** di una fattura dopo che il documento è **congelato**: da lì non si inserisce, non si modifica e non
si cancella.

È **una sola funzione parametrica** montata su più tabelle, non una copia per tabella.

---

### ⭐ La soglia è un dato

La dice `config.stati_doc_fiscale.congela_fiscale`, **la** sede della domanda «da che punto in poi il documento non si tocca». Nessuna
lista di stati nella funzione: il giorno che il confine si sposta, si cambia una cosa sola.

Il confine è lo stato **definitivo**, non quello emesso: da una fattura emessa si torna ancora in bozza.

---

### Come si monta: tre argomenti, due facoltativi

1. la **colonna** che porta alla fattura;
2. il **codice del rifiuto**; senza, `E_FATTURA_SATELLITE_CONGELATO`;
3. una **colonna di condizione**, vera o falsa: il congelamento vale solo per le scritture in cui è vera, prima o dopo la modifica.

| Dove | Rifiuto | Condizione |
| --- | --- | --- |
| righe | `E_FATTURA_RIGA_CONGELATA` | — |
| rate, indirizzi, atti | quello comune | — |
| note | `E_FATTURA_NOTA_CONGELATA` | la nota è da stampare |
| testata, solo sull'intestazione congelata delle due parti | quello comune | — |

**Perché il codice è un argomento.** L'operatore legge messaggi diversi per le righe e per gli altri dati. Con un codice solo il database
continuerebbe a rifiutare, quindi **niente sembrerebbe rotto**, e l'operatore leggerebbe il messaggio generico al posto del suo. Per
questo il test guarda **il messaggio** e non solo il rifiuto.

**Perché la condizione.** Le note da stampare fanno parte del documento e si fermano con lui. Quelle interne no: si aggiungono, si cambiano e
si tolgono anche dopo. Una nota interna però non può **diventare** da stampare, né una da stampare diventare interna.

---

### ⚠️ L'uscita senza stato non è difensivismo

Se la fattura non ha uno stato, o non c'è più, il guard **lascia passare**. Serve alla cancellazione della testata, che porta via i figli:
quando i figli scattano la fattura non c'è già più. Senza quel ramo il satellite fermerebbe la cancellazione del padre, e il reset del
lotto morirebbe su un trigger.

---

### La porta del reset del lotto

Il guard lascia passare la scrittura quando la **porta del reset del lotto** è aperta. La legge
`vendite.fn_porta_reset_lotto_aperta`, che risponde sì solo se la GUC `zeroerp.maintenance_reset_lotto_draft` è accesa **e** chi scrive è il
proprietario della tabella.

La GUC la accende la pulizia delle fatture, riservata al proprietario, e la spegne prima di uscire: la porta è aperta solo mentre la
pulizia lavora. ⛔ Per l'applicazione la porta è sempre chiusa: accendere la GUC da sé e scrivere diretta non apre niente.

⚠️ Da non confondere col guard di **uscita** dalla bozza, che **non ha porta**: lì sarebbe un passaggio aperto sull'emissione.

---

### I riepiloghi IVA sono fuori, ed è voluto

La loro riscrittura passa da `vendite.fn_ricalcola_riepilogo_iva_fattura`, che la soglia ce l'ha dentro.

⚠️ **Conseguenza da conoscere**: chi scrivesse la tabella direttamente cambierebbe i riepiloghi lasciando la testata al valore vecchio. È il
motivo per cui la coerenza chiesta alla numerazione verifica anche che i riepiloghi **quadrino** con la testata: un controllo che
sembrerebbe ridondante, e non lo è.

---

### ⚠️ Che cosa oggi non copre

* **Lo spostamento di un satellite.** In modifica il guard legge la fattura della riga **nuova**. Se la modifica cambia la fattura di una
  riga, di una rata o di un indirizzo, lo stato che conta è quello della fattura d'arrivo: quella di partenza, anche congelata, non si
  guarda (FA-5).

---

### Codici errore

* `E_FATTURA_SATELLITE_CONGELATO`, `E_FATTURA_RIGA_CONGELATA`, `E_FATTURA_NOTA_CONGELATA` — la fattura è congelata; quale dei tre, lo
  decide il montaggio.
* `E_PARAMETRO_INVALIDO` — il trigger è montato male: manca la colonna della fattura, o la colonna della condizione non esiste.

---

### Test

* `db/pgtap/vendite/test-fattura-satelliti-lock-congelamento-v1.sql` — indirizzi e rate, e la cancellazione della testata.
* `db/pgtap/vendite/test-guard-congelamento-fusione-v1.sql` — il messaggio delle righe e quello dei satelliti.
* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — le note da stampare e quelle interne.
* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — con la GUC accesa dall'applicazione la porta resta chiusa.
* `db/pgtap/config/test-soglia-congelamento-sede-unica.sql` — la soglia letta dal vocabolario.

---

### Note di migrazione

* 2026-08-30 — riassorbe `vendite.trgfn_fatture_righe_guard_congelamento`, l'originale da cui era clonata; il codice del rifiuto diventa un
  argomento, e la soglia si legge da `config.stati_doc_fiscale.congela_fiscale`.
* 2026-11-25 — la porta del reset chiede anche il proprietario; prima bastava la GUC, che l'applicazione poteva accendere da sé
  (brief-db-porte-aperte-dalla-sola-guc).

---

{% include-markdown "signature-core.md" %}
