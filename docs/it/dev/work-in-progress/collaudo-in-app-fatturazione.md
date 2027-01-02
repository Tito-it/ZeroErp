# Collaudo in-app · Fatturazione: «Dichiara inviata», il lotto, le fatture nell'area clienti

> **Ultimo aggiornamento**: 2 gennaio 2027

> **Cos'è.** Il copione della validazione a video: si tiene aperto accanto all'applicazione e si spunta, dall'alto in
> basso. Il *perché* sta nella guida [fatturazione](../../guide/fatturazione.md), «Dichiarare inviata una fattura», e in
> [brief-area-clienti-fatture-e-saldi](../work-done/2027/brief-area-clienti-fatture-e-saldi.md), archiviato il 2027-01-02.
> Che cosa vede il cliente lo racconta la [guida d'uso](../../uso/area-clienti-fatture.md).
>
> Le parti I e II vengono da quel brief. La parte III viene dal
> [registro dei residui](registro-residui-aperti.md) (`brief-db-be-residui-fattura-numerata`).
>
> **Stato**: **da eseguire**. Già provati da Tid il 2027-01-02: «Mostra altre» col ricordo della posizione e «Torna su».
> **Un difetto trovato** apre un brief nuovo; qui si scrive il passo e che cosa si è visto.

## ⛔ Prima di cominciare

- [ ] Ricaricare il backend (`kill -HUP` sul master di gunicorn) e la pagina del frontend.
- [ ] **Due operatori**: uno con l'azione di processo `dichiara_fatture_inviate` (nessun profilo la riceve alla nascita) e
      uno senza. ⚠️ Non il super admin per il §2.6: passa senza azioni.
- [ ] **Un cliente** con l'accesso all'area clienti, intestatario delle fatture di prova.
- [ ] **Un lotto definitivo** con almeno tre fatture numerate e non inviate di quel cliente, e **un lotto emesso**, con
      le fatture ancora senza numero.

⚠️ **Dichiarare inviata una fattura non si annulla**: il numero non si libera più. Si usano solo fatture di prova.
I passi vanno fatti nell'ordine: il §2 parte dalla fattura dichiarata al §1.

---

## Parte I — L'operatore

### 1. «Dichiara inviata» sulla fattura

- [ ] **1.1** Aprire una delle fatture del lotto definitivo. «Dichiara inviata» è in barra, accesa.
- [ ] **1.2** Premerla. La conferma, in rosso, dice che non si torna indietro. Annullare: non cambia niente.
- [ ] **1.3** Premerla di nuovo e confermare. Messaggio: «Fattura dichiarata inviata.»
- [ ] **1.4** Il pulsante resta a video, **spento**, col motivo «La fattura … risulta già inviata.»

### 2. «Dichiara inviate» sul lotto

- [ ] **2.1** Aprire il lotto definitivo: una sua fattura è già inviata, le altre no. «Dichiara inviate» è **accesa**.
- [ ] **2.2** Confermare. Il messaggio «Fatture dichiarate inviate: N» conta **solo quelle dichiarate ora**: le fatture del
      lotto meno quella del §1.
- [ ] **2.3** Il pulsante ora è **spento**, col motivo «In questo lotto non resta nessuna fattura da dichiarare inviata…».
- [ ] **2.4** Aprire il lotto emesso. Il pulsante è **spento**, col motivo «Questa fattura non ha ancora un numero…».
- [ ] **2.5** Dall'elenco dei lotti, menu di riga, sui lotti del 2.3 e del 2.4: la voce c'è; il clic mostra il motivo e
      **non** chiede conferma.
- [ ] **2.6** Con l'operatore senza l'azione: la voce non c'è, né in barra né nel menu, né sulla fattura né sul lotto.

**Da guardare al 2.5 (scelta T-2).** La voce compare nel menu di **ogni** lotto, anche dove non si può fare. Se dà fastidio,
serve un campo sulla riga che lo dica: è una richiesta al team DB.

---

## Parte II — Il cliente

### 3. L'elenco

- [ ] **3.1** Entrare nell'area clienti col cliente di prova. La voce «Fatture» è nella barra, anche senza negozio.
- [ ] **3.2** Le fatture dichiarate ai §1 e §2 ci sono. Quelle del lotto emesso **non** ci sono.
- [ ] **3.3** «Resta da pagare» torna con la somma dei residui delle fatture da pagare; «di cui scaduti» compare solo se c'è
      qualcosa di scaduto. Toccando una cifra, l'elenco si restringe.
- [ ] **3.4** I filtri «Tutte», «Da pagare», «Scadute» e il periodo, anche insieme.
- [ ] **3.5** Un cliente che non deve niente legge «Non hai niente da pagare», e sotto trova le sue fatture.
- [ ] **3.6** Il ritorno all'elenco dal dettaglio ritrova filtri e posizione: col link, col tasto del browser e **col gesto
      del telefono**.
- [ ] **3.7** «Torna su» sul telefono: non copre la barra in basso, né la barra d'azione del carrello.

### 4. Il dettaglio

- [ ] **4.1** Rate, pagamenti ricevuti, altri importi regolati, imponibile, IVA e totale tornano con la scheda della
      fattura lato operatore.
- [ ] **4.2** Una nota di credito inviata: «A tuo credito» mostra la cifra **senza** il segno meno. Non abbassa da sola
      «Resta da pagare».

### 5. Il PDF e la mail

- [ ] **5.1** Una fattura senza stampa: i due pulsanti sono **spenti** e dicono perché.
- [ ] **5.2** Con la stampa fatta: «Scarica il PDF» dà il documento giusto.
- [ ] **5.3** «Mandami la fattura per email»: sotto si legge «invio in corso», e una seconda richiesta non si può fare.
- [ ] **5.4** ⚠️ **Parte una mail vera** se l'invio è attivo: il contatto del cliente di prova deve avere un indirizzo
      nostro. Dopo il giro di `invia_conferme_negozio` e di `send_pending_emails` la mail arriva con la fattura allegata, e
      la pagina dice «Te l'abbiamo inviata per email».
- [ ] **5.5** Un cliente senza un indirizzo email: il pulsante è spento e invita a chiedere all'azienda di registrarne uno.

---

## Parte III — La fattura numerata: cinque passi ereditati

Il codice è provato dai test, non a schermo. I riferimenti sono a
[brief-db-be-residui-fattura-numerata](../work-done/2026/brief-db-be-residui-fattura-numerata.md).

- [ ] **6.1** Le testate uscite dal lotto (§2.2): nella lista delle fatture non si vedono; l'interruttore «Mostra uscite dal
      lotto» dice quante sono e le mostra col segno; l'export segue la videata.
- [ ] **6.2** «Escludi dal giro» su una fattura recuperata e già stampata (§1.2): il messaggio dice quante fatture sono
      uscite vuote.
- [ ] **6.3** La voce «Arrotondamento» e il totale a pagare nella scheda della fattura (§4.8).
- [ ] **6.4** Il reso di una riga spezzata dal plafond (§9.2, 4c-2): la nota rende tutte le parti, al loro prezzo se il reso
      è intero, a quello concordato se è parziale.
- [ ] **6.5** Il recupero dei numeri con un PDF già uscito (§9.2, 6b): c'è la casella della dichiarazione, e la conferma
      resta spenta finché non è segnata. ⚠️ Serve una fattura **non** dichiarata inviata: il suo numero non si recupera più.

---

## Esito

| Passo | Data | Esito | Che cosa si è visto |
| --- | --- | --- | --- |
| | | | |

---
{% include-markdown "signature-core.md" %}
