## 📘 Documentazione Concettuale – Funzione `vendite.fn_apri_correzione_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — la traccia che il verbo scrive
> * [vendite.correzioni_fatture_attivita](/dbzero/vendite/tabelle/correzioni_fatture_attivita) — le attività che restano riservate alla fattura
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura, che torna in bozza col suo numero
>
> Approfondimento funzioni:
>
> * [script.fn_check_fattura_correggibile](/dbzero/script/funzioni/fn_check_fattura_correggibile) — che cosa ferma l'apertura
> * [vendite.fn_correzione_riprendi_attivita](/dbzero/vendite/funzioni/fn_correzione_riprendi_attivita) — il primo passo della chiusura
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — la chiusura
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — il nucleo che svuota la fattura
> * [vendite.fn_porta_correzione_fattura_aperta](/dbzero/vendite/funzioni/fn_porta_correzione_fattura_aperta) — la porta per i movimenti di plafond
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Correggere una fattura numerata, tenendo numero e data»

---

### 🎯 Scopo Principale

Apre la correzione di una fattura numerata: la svuota e la riporta in bozza, nel suo lotto, col numero e la data che ha.

Serve quando la fattura è sbagliata ma il suo numero va **tenuto**. Chi può liberarlo usa invece il recupero dei numeri.
Da qui in poi si corregge il documento da cui la fattura viene, e poi la si rigenera e si chiude. Restituisce l'id della
correzione.

---

### Chi può, e che cosa vede

Serve l'azione `correggi_fattura_numerata`. Il verbo lavora coi diritti del proprietario, quindi il perimetro di chi
chiama lo controlla lui, prima di ogni altra risposta: una fattura fuori perimetro «non c'è»
(`E_FATTURA_NON_TROVATA`).

Il **motivo** è obbligatorio, e resta nella traccia.

---

### Che cosa la ferma

Le ragioni le dà una sede sola, `script.fn_check_fattura_correggibile`, la stessa che può leggere chi mostra il
pulsante. Il verbo le rilegge a righe bloccate, e quella lettura è quella che vale. Solleva la prima; il contesto
dell'errore le porta tutte.

Fermano l'apertura: una fattura senza numero, una correzione già aperta, uno stato che il lotto non governa, un tentativo
in viaggio o arrivato allo SDI, una fattura successiva dello stesso cliente, un fondo già contabilizzato, un legame come
un incasso o una nota di credito.

---

### ⭐ La fila della sequenza, prima di guardare

Una fattura si chiude alla correzione appena lo stesso cliente ne ha una successiva numerata nello stesso registro. Se
quella successiva si sta numerando proprio adesso, chi apre non la vedrebbe.

Per questo il verbo blocca prima il lotto e la fattura, poi prende la fila della sequenza, la stessa della numerazione.
La fila è per serie, la domanda è per registro: si prende quindi per **ogni** serie in cui il cliente ha una fattura su
quel registro, in ordine fisso.

Il blocco sulla fattura ferma anche la nascita di un tentativo di invio nuovo.

---

### Che cosa fa, in ordine

Tutto in una transazione: se un passo non riesce non resta niente.

1. **La traccia**, a dati ancora intatti: la fattura com'era, con righe, riepiloghi IVA, rate, indirizzi, atti, note,
   rettifiche e fondi, e i suoi movimenti di plafond.
2. **La riserva**: le attività di commessa che stanno sulla fattura restano sue finché la correzione è aperta.
3. **Il PDF**: resta, e prende l'evento `SUPERATO`. Porta lo stesso numero col contenuto vecchio.
4. **Il tentativo SDI ancora da inviare** si cancella coi suoi eventi: porta il contenuto vecchio e non è uscito. Uno
   scartato è partito, e resta.
5. **I movimenti di plafond** si cancellano, e la capienza torna al titolo. Si va uno per volta e dal più negativo,
   perché il titolo rifiuta una somma negativa a ogni riga.
6. **La bozza**: la fattura torna allo stato iniziale e si svuota, tenendo le note di testata. Prima lo stato e poi lo
   svuotamento, perché un fondo non si azzera su una fattura congelata.

Le attività tornano così modificabili, e nessun altro lotto le prende.

---

### La porta

Cancellare un movimento di plafond è una scrittura che il suo registro rifiuta a chiunque. Il verbo accende la porta
della correzione per quella scrittura sola, e la spegne subito. Il numero della fattura e il contatore **non** passano da
questa porta: qui non cambiano.

All'ingresso il verbo spegne questa porta e quelle del recupero dei numeri, del reset del lotto e della cancellazione di
una riga contabile: l'applicazione può averle accese prima di chiamare, e non deve servire a niente.

---

### Non c'è un «annulla»

Una correzione aperta si può solo chiudere. Chi ha aperto per sbaglio chiude senza cambiare niente, e la fattura si
rigenera uguale.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca l'azione.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — fattura assente o non positiva nella chiamata.
* `E_FATTURA_NON_TROVATA` — la fattura non esiste o è fuori perimetro.
* `E_CORREZIONE_MOTIVO_OBBLIGATORIO` — motivo assente o di soli spazi.
* `E_CORREZIONE_FATTURA_SENZA_NUMERO`, `E_CORREZIONE_GIA_APERTA`, `E_CORREZIONE_STATO_NON_AMMESSO`,
  `E_CORREZIONE_FATTURA_INVIATA_SDI`, `E_CORREZIONE_ESISTE_SUCCESSIVA`, `E_CORREZIONE_FONDO_CONTABILIZZATO` e il motivo
  dei legami — le ragioni della check.

---

### Test

* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — l'apertura su una fattura scartata dallo SDI, con plafond, PDF e
  nota di testata, e la compagna di lotto che non si muove.
* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — la successiva del cliente, la scartata che fa eccezione, il
  lucchetto e la fila. Della gara fra due sessioni si prova la forma, non l'attesa.

---

{% include-markdown "signature-core.md" %}
