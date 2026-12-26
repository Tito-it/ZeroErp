## 📘 Documentazione Concettuale – Trigger function `script.trgfn_guard_riferimento_stesso_emittente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.emittente_modi](/dbzero/dbops/tabelle/emittente_modi) — il registro dei modi con cui si risale all'azienda
> * [magazzino.lotti](/dbzero/magazzino/tabelle/lotti) — un riferimento tipico: il lotto è dell'azienda
> * [magazzino.assets](/dbzero/magazzino/tabelle/assets) — l'altro: il seriale è dell'azienda
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — trova l'azienda della riga e quella del riferimento
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il guard gemello: l'utente può scrivere per l'azienda della riga
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — lotti e seriali dell'azienda

---

### 🎯 Scopo Principale

Guard di scrittura: il riferimento che una riga nomina, per esempio un lotto o un seriale, deve essere della stessa
azienda della riga. È un building block, montato prima dell'inserimento e della modifica sulle righe di magazzino
che nominano un lotto o un seriale, sui prelievi delle righe di DDT e sugli eventi di un asset (il magazzino di
partenza e quello di arrivo).

Il guard di perimetro `trgfn_guard_emittente_scope` dice se l'utente può scrivere per l'azienda della riga. Questo
dice un'altra cosa: che dentro la riga non entri un oggetto di un'altra azienda, anche quando chi scrive le vede
tutte e due (il super admin).

---

### Il montaggio: due coppie di modo e colonna

Ogni montaggio porta quattro argomenti: il modo e la colonna da cui si risale all'azienda della **riga**, il modo e
la colonna da cui si risale all'azienda del **riferimento**. I modi sono righe del registro `dbops.emittente_modi`, e
tutte e due le aziende si trovano col risolutore `fn_resolve_emittente_fiscale_id`, che è `SECURITY DEFINER`: la
risposta non dipende da quello che chi scrive vede.

Su una tabella con due riferimenti (il lotto e il seriale) si montano due trigger, uno per riferimento.

⛔ **Un montaggio sbagliato si ferma.** Il guard controlla di essere montato prima della riga, in inserimento o
modifica, con quattro argomenti, e che le due colonne esistano nella tabella. Altrimenti si ferma con
`E_TRIGGER_ARGOMENTI_INVALIDI`: un nome di colonna sbagliato non spegne il controllo in silenzio.

---

### Come decide

* Riferimento vuoto: passa, il riferimento è facoltativo.
* Modifica che non cambia né la colonna della riga né quella del riferimento: passa, non c'è niente di nuovo da
  giudicare.
* Altrimenti si risolvono le due aziende. Se una delle due non si trova, o sono diverse: `E_RIFERIMENTO_DI_ALTRO_EMITTENTE`,
  col nome della colonna del riferimento come campo.

⭐ **Inesistente e altrui rispondono uguale.** Un riferimento che non esiste e uno di un'altra azienda danno lo stesso
errore: la risposta non rivela se un lotto o un seriale esiste presso un'altra azienda.

---

### Codici errore

* `E_RIFERIMENTO_DI_ALTRO_EMITTENTE` — il riferimento non è dell'azienda della riga, o non esiste.
* `E_TRIGGER_ARGOMENTI_INVALIDI` — il trigger è montato nel modo sbagliato.

---

### Test

* `db/pgtap/magazzino/test-lotto-dell-azienda-v1.sql` — il lotto dell'azienda sulle righe che lo nominano.
* `db/pgtap/magazzino/test-identita-magazzino-lotto-seriale-v1.sql` — l'azienda del lotto e del seriale, e il
  magazzino di partenza o di arrivo di un'altra azienda in un evento dell'asset.

---

### Note di migrazione

* 2026-11-22 — nasce col lotto dell'azienda, montato sulle righe di magazzino che nominano un lotto o un seriale.

---

{% include-markdown "signature-core.md" %}
