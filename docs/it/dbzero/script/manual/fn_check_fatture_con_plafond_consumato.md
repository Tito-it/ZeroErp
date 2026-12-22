## 📘 Documentazione Concettuale – Funzione `script.fn_check_fatture_con_plafond_consumato`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro dei movimenti del plafond, che legge
>
> Approfondimento funzioni:
>
> * [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — la porta del ritorno in bozza
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile) — la porta dell'annullamento
> * [script.fn_check_fattura_eliminabile_da_lotto](/dbzero/script/funzioni/fn_check_fattura_eliminabile_da_lotto) — la porta della singola fattura
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia, che la chiama come propria difesa
> * [anagrafiche.fn_restituisci_plafond_nota_credito](/dbzero/anagrafiche/funzioni/fn_restituisci_plafond_nota_credito) — la nota di credito che restituisce il plafond
> * [script.fn_check_fatture_con_rettifiche](/dbzero/script/funzioni/fn_check_fatture_con_rettifiche) — la sorella, sullo stesso stampo
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — il plafond, e la nota di credito che lo restituisce

---

### 🎯 Scopo Principale

Dice se delle fatture hanno già mosso il plafond di una dichiarazione d'intento; se nessuna l'ha mosso risponde con un
elenco vuoto, altrimenti con un motivo solo.

Una fattura il plafond lo consuma, una nota di credito che la rettifica lo restituisce: contano allo stesso modo. Il
nome della funzione e del codice dice «consumato», la frase all'operatore dice tutti e due i casi. La funzione non
scrive e non solleva errori di dominio.

---

### Il motivo

Il motivo `PLAFOND_CONSUMATO`, col codice `E_FATTURE_PLAFOND_CONSUMATO`, porta nel dettaglio quanti documenti hanno
mosso il plafond, lo stesso conteggio come testo nei `valori` che riempiono la frase del codice, e la `reason_key`
`vendite.lotti.azione_reason.plafond_consumato`. La porta della singola fattura la
sostituisce con quella al singolare.

---

### ⭐ Un movimento del plafond vuol dire «non si torna indietro»

Il plafond si consuma all'emissione, nel passaggio a definitiva, **prima** che il documento prenda il numero. Il
movimento scritto nel registro è un fatto contabile: il registro è fatto solo di aggiunte, e le sue chiavi verso la
fattura e la riga non lasciano cancellare il documento.

Disfare la fattura vorrebbe dire cancellare quel fatto, e uno storno non basterebbe, perché anche lo storno nominerebbe
la fattura. Un documento che ha mosso il plafond si tratta quindi come una fattura numerata: il lotto va avanti. Il
passaggio a definitiva riprende fattura per fattura, e né il consumo né la restituzione si ripetono.

---

### Chi la chiama

* le tre porte del reset, ognuna nella sua check: il ritorno in bozza e l'annullamento del lotto, e la singola fattura
  tolta dal lotto. Per loro tramite il pulsante si spegne col motivo, e il verbo rifiuta con la frase giusta invece che
  con l'errore della chiave esterna;
* la pulizia delle fatture, che la chiama come difesa propria e rifiuta prima di cancellare, chiunque la chiami.

---

### Regole

* Conta **qualunque** movimento che nomini la fattura, consumo o restituzione: a impedire la cancellazione è la chiave
  esterna, non il segno. Anche un kit che vale zero ha due movimenti, e blocca.
* Conta i **documenti**, non i movimenti: all'operatore serve sapere quali documenti sono intoccabili.
* Un insieme vuoto o assente non è un errore: risponde con l'elenco vuoto, perché un lotto senza fatture è un caso
  legittimo.
* ⚠️ Legge con i diritti di chi la chiama, sotto le regole di visibilità per emittente. Un chiamante fuori perimetro
  potrebbe non vedere i movimenti: allora è la chiave esterna a fermare la cancellazione, con l'errore tecnico. Nessun
  documento si perde, ma la frase non è quella giusta.

---

### Codici errore

* `E_FATTURE_PLAFOND_CONSUMATO` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `test-reset-fattura-plafond-consumato-v1.sql` — le tre porte del reset davanti a un plafond consumato.
* `test-cleanup-fattura-copertura-figlie-v1.sql` — la pulizia e le figlie che trattengono una fattura.

---

### Note di migrazione

* 2026-10-04 — nasce, sullo stampo della check delle righe rettificate: prima il reset di una fattura che aveva
  consumato plafond passava il controllo e si fermava sulla chiave esterna dentro la pulizia.
* 2026-12-22 — il motivo porta i `valori` della frase.

---

{% include-markdown "signature-core.md" %}
