# Collaudo in-app · Titoli IVA: la nota di credito restituisce il plafond

> **Ultimo aggiornamento**: 26 dicembre 2026

> **Cos'è.** Il copione della validazione a video della restituzione del plafond: si tiene
> aperto accanto all'applicazione e si spunta, dall'alto in basso. Non è il piano: il
> *perché* sta in
> [brief-db-titoli-iva-restituzione-plafond.md](../work-done/2026/brief-db-titoli-iva-restituzione-plafond.md)
> (decisioni D-T10-1 … D-T10-13, §4 e §4-bis; giro DB §5; giro BE/FE §6.1) e nella guida
> [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md), §«La nota di credito
> restituisce il plafond».
>
> Qui c'è solo **cosa fare, cosa deve succedere, e cosa fare se non succede**.
>
> **Perché esiste.** Il giro è chiuso a codice su tutti i lati. Il DB è applicato, coi pgTAP
> verdi (la madre `fn_restituisci_plafond_nota_credito`, i due tetti, il guard del registro,
> il guard di `imponibile_utilizzato`). Il BE chiama la madre dal passo `consuma_plafond_lotto`:
> i test unitari sono verdi e il binding SQL è provato su `dbdev`. Ma i test **mockano il
> repository**, e né gli smoke né i pgTAP fanno passare una nota di credito **vera** dalla
> pipeline: la fattura emessa, il reso, l'accredito, la nota generata, numerata e
> restituita. Un'etichetta di natura sbagliata o un passo fuori seed non fanno fallire niente.
> Lasciano il plafond dov'era, e il registro sembra solo «tranquillo».
>
> **Stato**: ✏️ stesura del 2026-12-02, dal punto 7 del §6 del brief; **da eseguire**.
> **Ambiente**: sviluppo (`dbdev`). **Utente**: un operatore con Anagrafiche (titoli IVA in
> scrittura), Vendite (DDT, resi, fatturazione) e le azioni di processo della fatturazione e
> del reso. ⚠️ **Non il super admin**: la RLS dei titoli è per emittente, e il super admin la
> renderebbe verde per costruzione.
> **Dove**: Anagrafiche → *Soggetti* (kebab → «Gestisci titoli IVA»), *Titoli IVA eccedenti*;
> Vendite → *DDT*, *Resi* (tab «Da accreditare»), *Fatturazione* (lotti), *Fatture*.

---

## ⛔ Prima di cominciare

Il dato del copione va **costruito**. Letto su `dbdev` il 2026-12-02: **nessun titolo IVA**
e **nessun movimento** di plafond, con qualunque operatore. C'è una sola nota di credito
con righe di rettifica, nata prima della restituzione, quindi non dice niente.

La bolla, la consegna e il reso si fanno come nel
[collaudo di magazzino](collaudo-in-app-magazzino.md) (§7 la bolla, §11 il reso). Qui si
dice solo **cosa** mettere nella bolla e nel reso. Stessa azienda, stesso cliente.

| | Cosa | Perché conta |
| --- | --- | --- |
| **Cliente** | Un cliente **persona giuridica** dell'azienda, senza titoli IVA | La dichiarazione d'intento non è ammessa per ogni natura del soggetto (`E_TITOLO_IVA_NON_AMMESSO_PER_TIPO_SOGGETTO`) |
| **Titolo** | Sul cliente: tipo **Dichiarazione d'intento** (`INTENTO`), plafond **1.000**, valido da inizio mese a fine anno, emittente destinatario quello dell'azienda, ambito **Tutte le merci**, un codice IVA sostitutivo non imponibile | Tutti i numeri del copione sono calcolati su questo plafond |
| **Bolla** | Al cliente, **due righe**: un articolo a **10 × 100 = 1.000**, e una riga di sconto a **1 × −100** (prezzo negativo: le righe lo ammettono). Emessa e portata a **Consegnata** | Il netto della fattura è **900** (decisione C): è il caso di D-T10-13, in cui il tetto della fattura è più stretto di quello della riga |
| **Pipeline** | Il seed mette `consuma_plafond_lotto` in testa allo step **DEFINITIVA**, prima di `numera_fatture`, su tutte e due le pipeline. Guardalo nella configurazione prima di partire | Senza il passo nessuna fattura consuma e nessuna nota restituisce, e il copione sembrerebbe solo «fermo» |

⚠️ Il §0 si fa **una volta**: i casi successivi consumano il plafond e la merce resa. Se un
caso va ripetuto, si riparte da un cliente nuovo.

---

## 1. Il titolo, prima di tutto

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **1.1** | Soggetti → il cliente → kebab «Gestisci titoli IVA» → «Registra un titolo IVA», coi dati del §0 → Salva | Toast *«Titolo IVA registrato»*. Nel drawer **Plafond** 1.000, **Già utilizzato** 0, **Residuo** 1.000; il **Registro del plafond** è vuoto | — |
| **1.2** | Cambia l'ambito in «Solo alcune merci» **senza** aggiungere voci → Salva | Avviso *«Questo titolo è ristretto ma non indica nessuna merce…»*. Riporta l'ambito a **Tutte le merci** | — |
| **1.3** | Registra un secondo titolo `INTENTO` dello stesso cliente e dello stesso emittente, con validità sovrapposta | Rifiuto sulla sovrapposizione, e il campo acceso è **Ambito**, non «Valido al» (D-T10-7) | Nessun campo acceso, o «Valido al» = il drawer non lega `campiErrati` ad `ambito` |

---

## 2. La fattura consuma il netto

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **2.1** | Manda in fatturazione la bolla del §0 e porta il lotto fino a **DEFINITIVA** («Avanza step») | La fattura è emessa e numerata. Le due righe portano il **codice IVA sostitutivo** del titolo | Righe ad aliquota ordinaria = il risolutore non vede il titolo: controlla emittente e validità |
| **2.2** | Riapri il titolo | **Già utilizzato 900**, residuo 100. Nel registro i movimenti **Fattura** della fattura, che sommano **900**: la merce consuma, lo sconto restituisce | 1.000 = il consumo non è sul netto (decisione C) |
| **2.3** | Colonna «Documento» di un movimento Fattura | Porta il riferimento alla fattura | — |

---

## 3. Il titolo sfonda, con una forzatura

È ciò che porta il titolo nella lista degli eccedenti: il superamento non si blocca, una
forzatura registra un consumo avvenuto fuori dal sistema.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.1** | Nel drawer del titolo → «Forza una rettifica» → **+200**, un motivo → «Registra la rettifica» | Toast *«Rettifica registrata nel plafond»*. Già utilizzato **1.100**; nel registro una riga **Forzatura**, marcata *manuale* | — |
| **3.2** | Anagrafiche → **Titoli IVA eccedenti** | Il titolo c'è, con **eccedenza 100** | Assente = la lista non confronta `imponibile_utilizzato` col plafond |

---

## 4. La prima nota di credito: 6 pezzi su 10

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **4.1** | Un reso dalla bolla del §0: **6 pezzi** dell'articolo (non lo sconto) → conferma il reso | Il reso compare in Resi → tab **«Da accreditare»** | — |
| **4.2** | «Accredita questa riga» → «Registra l'accredito» | Toast *«Accredito registrato… La nota di credito nascera' al prossimo giro di fatturazione.»* | — |
| **4.3** | Il giro di fatturazione della rettifica, fino a **DEFINITIVA** | Nasce una **nota di credito** da **−600**, numerata. La sua riga porta lo **stesso codice IVA** della riga rettificata (non imponibile), non l'ordinaria | Aliquota ordinaria = la rettifica non copia l'IVA dalla riga rettificata (N-1) |
| **4.4** | Riapri il titolo | Già utilizzato **500** (1.100 − 600). Nel registro una riga **Nota di credito** da **−600**, con la data **della nota** e il documento della nota | 1.100 = la nota non ha restituito: il passo non la riconosce come nota, o la madre non è stata chiamata. Fermati e segnala |
| **4.5** | **Titoli IVA eccedenti** | Il titolo **non c'è più**: 500 è sotto il tetto | — |
| **4.6** | Il diario del task `consuma_plafond_lotto` di quel lotto (log del backend) | `restituzioni=1` | `restituzioni=0` con il registro a −600 = il conteggio legge il campo sbagliato |

---

## 5. La seconda nota: il tetto della fattura morde

Restano 4 pezzi. Il tetto della **riga** lascerebbe restituire 400 (1.000 consumati, 600 già
resi). Il tetto della **fattura** lascia solo 300 (900 di consumo netto, 600 già resi). Vale il
più stretto (D-T10-13).

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **5.1** | Reso degli altri **4 pezzi** → conferma → accredita → giro di fatturazione fino a DEFINITIVA | Nasce una nota di credito da **−400**, numerata | — |
| **5.2** | Riapri il titolo | Già utilizzato **200**: il registro ha una seconda riga **Nota di credito** da **−300**, non −400 | −400 (utilizzato 100) = il tetto della fattura non c'è: lo sconto verrebbe restituito due volte. Fermati e segnala |
| **5.3** | Somma a mente i movimenti della fattura e delle due note | 900 − 600 − 300 = **0**: la fattura non ha più plafond da rendere. Il residuo 200 è la forzatura | — |

---

## 6. Il registro resta un registro

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **6.1** | Nel registro, «Annulla movimento» su una riga **Nota di credito** | Il pulsante è **spento**, e il motivo dice che un movimento che viene da un documento si corregge dal documento, con una nota di credito (`NON_FORZATURA`) | Se annulla, il guard dell'annullo non legge il tipo |
| **6.2** | «Annulla movimento» sulla **Forzatura** del §3 → conferma | Una riga di annullo di segno opposto, che punta alla forzatura; tutte e due restano visibili. Già utilizzato **0** | — |
| **6.3** | Prova a eliminare il titolo | Rifiutato: ha movimenti | — |

---

## 7. Il titolo spento nel mezzo (facoltativo)

⚠️ Un titolo **con movimenti** non si spegne, quindi quello dei §1-§6 non serve: il caso
vuole un **secondo cliente** con un titolo nuovo, mai consumato, costruito come nel §0.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **7.1** | Una bolla per il secondo cliente, mandata in fatturazione e portata fino **prima** di DEFINITIVA (le righe hanno già il codice del titolo). Poi spegni il titolo. Poi «Avanza step» | Il passo si ferma con *«Il titolo IVA delle righe e' spento: il suo plafond non si consuma…»*, e la fattura **non** viene numerata | Numerata, o un errore tecnico senza frase = `E_TITOLO_IVA_CONSUMO_TITOLO_SPENTO` non arriva dalla madre |
| **7.2** | Riaccendi il titolo → riprendi il passo | Consuma e numera | — |

---

## 7-bis. Il cambio di natura col titolo di un'altra azienda (facoltativo)

Viene da [brief-db-be-fe-messaggi-cross-azienda.md](brief-db-be-fe-messaggi-cross-azienda.md) §9.2: la regola è provata
sul database (9 controlli su 9, 2026-12-26), a video si guarda **la frase** e che il rimedio che dà si possa fare.

⚠️ **Qui serve il `SUPER_ADMIN`**, al contrario del resto del copione: il motivo lo legge solo lui, con un'azienda di
lavoro scelta. Il soggetto deve vedersi da due aziende, **A** e **B**: per esempio cliente di tutte e due. Il titolo dei
§1-§6 va bene se quel soggetto ha un ruolo anche presso un'altra azienda; altrimenti se ne costruisce uno come nel §0.
La natura da proporre è una che **non ammette** quel tipo di titolo, nella stessa famiglia (una società che diventa ente
non si può: la famiglia cambia e parla un altro motivo).

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **7b.1** | Da `SUPER_ADMIN` scegli l'azienda **A**, quella a cui il titolo **non** è stato presentato. Apri il soggetto e la tendina delle nature | La natura che non ammette il titolo è spenta, e il motivo dice di **scegliere l'azienda a cui i titoli sono stati presentati**, chiuderli e tornare. Non dice più «togli la scelta dell'azienda» | La frase di prima = il frontend non è aggiornato. Un motivo generico («rivolgiti a un amministratore») = la sessione non è di un `SUPER_ADMIN` |
| **7b.2** | Scegli l'azienda **B**, apri lo stesso soggetto → «Gestisci titoli IVA» → chiudi il titolo con una data di fine validità passata | Il titolo si vede e si chiude | Non si vede = il soggetto non è di B, o il titolo è di una terza azienda |
| **7b.3** | Torna sull'azienda **A**, riapri la tendina delle nature e cambia la natura | La natura ora è accesa e il cambio passa | Ancora spenta con lo stesso motivo = c'è un altro titolo in vigore, presso un'altra azienda ancora |

⚠️ Se il salvataggio viene rifiutato dal database invece che dalla tendina, la riga della soluzione sotto il messaggio dice
ancora di togliere la scelta dell'azienda finché il DB non chiude il §9.3 di quel brief: è noto, non è un difetto nuovo.

---

## 8. 🔴 I punti già noti, da non scambiare per difetti

| | Cosa | Dove sta scritto |
| --- | --- | --- |
| **Nota dal segno** | La nota di credito nata **dal segno** di un'attività (lo storno di un canone), senza riga rettificata, **non restituisce**: le sue righe passano dal risolutore, sotto un titolo coprono zero e vanno all'ordinaria. È la decisione C, segnalata al tema vendite | brief, D-T10-3-bis |
| **Rettifica di uno sconto** | Una nota che rettifica una riga **negativa** (lo sconto del §0) non muove il plafond | brief, D-T10-12 |
| **Titolo scaduto** | La restituzione va allo **stesso titolo** anche se nel frattempo è scaduto. Non si prova in giornata: la nota ha la data della fattura o una successiva, e il titolo del §0 è valido fino a fine anno. La provano i pgTAP | brief, D-T10-3 |
| **Plafond usato a mano** | `imponibile_utilizzato` non si scrive: il serializer non lo porta, e a DB un valore diverso dalla somma è rifiutato. A video non c'è un campo da provare | brief §6 punto 4 |

---

## 9. Registro

| Data | Cosa |
| --- | --- |
| **2026-12-02** | ✏️ Stesura, dal punto 7 del §6 del brief (fattura con merce e sconto, una nota su una riga, una seconda nota che non restituisce oltre), estesa ai lettori censiti nel §6.1 (titoli eccedenti, registro, annullo) e al campo dell'ambito (D-T10-7). Dati di partenza letti su `dbdev`: nessun titolo IVA. Tutto a codice, **niente visto a video** |
| **2026-12-26** | ➕ §7-bis, il cambio di natura col titolo di un'altra azienda: la frase e il rimedio del `SUPER_ADMIN`, da `brief-db-be-fe-messaggi-cross-azienda` §9.2. Provato sul database, **niente visto a video** |
