## 📘 Documentazione Concettuale – Funzione `script.fn_get_sorgente_emittente_sr_id`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento, che dice in quale tabella cercare
>
> Approfondimento funzioni:
>
> * [script.fn_sorgente_documento](/dbzero/script/funzioni/fn_sorgente_documento) — il BB che risolve il documento dalla sua chiave
> * [vendite.fn_check_commessa_sorgente_emittente_omogeneo](/dbzero/vendite/funzioni/fn_check_commessa_sorgente_emittente_omogeneo) — la regola «una commessa, un emittente», che la usa
> * [vendite.fn_guard_commessa_sorgente_emittente](/dbzero/vendite/funzioni/fn_guard_commessa_sorgente_emittente) — il guard che compone l'errore di quella regola
> * [vendite.trgfn_commesse_sorgenti_guard_emittente](/dbzero/vendite/funzioni/trgfn_commesse_sorgenti_guard_emittente) — il trigger che la fa valere sui documenti di una commessa
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza: tipo, documento, riga

---

### 🎯 Scopo Principale

Dato un documento indicato con le colonne della provenienza (il tipo e la chiave del documento,
`sorgente_id` oppure `sorgente_uid`), risponde alla domanda **«chi lo emette?»**, nella convenzione
del soggetto-ruolo dell'emittente.

---

### Il pezzo che serve per confrontare due documenti

Il modello della provenienza sa rispondere a più domande, ognuna col suo pezzo: **esiste?** (il
guard unico), **che documento è?** (il BB che risolve), **in che stato è?** (la vista dello stato
della sorgente). Questa funzione risponde a **chi lo emette**, che serve per dire se due documenti
appartengono allo stesso emittente: una sola definizione, invece della stessa lettura ricopiata in
ogni punto che ne ha bisogno.

Tipo, chiave e documento li giudica `script.fn_sorgente_documento_richiesto`, il primo passo che ha in
comune con chi chiede la controparte (`script.fn_get_sorgente_controparte_sr_id`) e le altre parti
(`script.fn_get_sorgente_altre_parti`): qui si legge solo l'emittente.

---

### La strada è dichiarata nel catalogo

Ogni tipo di documento dice nel catalogo delle sorgenti **quale colonna porta chi lo emette**
(`config.sorgenti.emittente_selector`). La funzione legge quella colonna, e che cosa porta lo dice la
sua chiave esterna:

1. **Un soggetto-ruolo**: commesse, fatture, distinte d'incasso. È già la risposta, purché sia il
   ruolo di un emittente: il ruolo di qualcun altro non è «chi emette».
2. **Un emittente fiscale**, tradotto nel suo soggetto-ruolo: i documenti di vendita. È la strada
   normale, e quella colonna non è mai vuota.
3. **Un billing account**, da cui si ricava l'emittente che lo fattura: le attività e le ricevute,
   che un emittente proprio non ce l'hanno.

La strada è **dichiarata, non indovinata**: non conta quali colonne la tabella ha, conta quale il
catalogo nomina. Una tabella con due colonne candidate non lascia la scelta all'ordine in cui la
funzione le cercherebbe. Un tipo che non dichiara la colonna non ha un emittente da chiedere (i
documenti di magazzino, gli acquisti): la domanda riceve un errore di configurazione, mai un vuoto.

---

### ⛔ Il billing account non viene prima dell'emittente

Chiedere l'emittente al cliente del documento sembra la strada generica, e non lo è: su bolle e
resi il billing account **può mancare**, ed è uno stato legittimo, mentre l'emittente c'è sempre.
Su ordini e preventivi il billing account è obbligatorio, ma la strada resta l'emittente: è la
risposta diretta. Un risolutore che passasse dal cliente si fermerebbe su documenti
perfettamente validi.

La regola vale oltre questa funzione: **un controllo che rifiuta una situazione che il modello
ammette non è severo, è rotto.**

---

### Perché è privilegiata

I documenti sono protetti da regole di visibilità per emittente. Se la funzione girasse con i
permessi di chi la chiama, il documento di un altro emittente sarebbe invisibile, e chi la interroga
concluderebbe «non esiste» invece di «è di un altro». Sono due risposte diverse: la prima è un
errore da segnalare, la seconda è esattamente il caso che i controlli a valle devono bloccare.

La funzione vede tutto **per rispondere correttamente**, non per aggirare il perimetro di chi la
chiama: il filtro di visibilità resta di chi la usa.

---

### ⛔ Non risponde mai «non lo so»

Ogni strada che non porta a un risultato certo si ferma con un errore parlante. Un risolutore che
rispondesse vuoto lascerebbe passare il confronto a valle, e trasformerebbe il controllo che lo usa
in un controllo che non controlla niente, in silenzio. Un documento che non esiste e un documento
senza un emittente risolvibile sono tutti e due un errore, ognuno col suo codice.

---

### Codici errore

* `E_SORG_CONF` — il tipo manca, è spento o non ha una tabella; oppure non dichiara la colonna
  dell'emittente; oppure la colonna dichiarata non esiste o non porta né un soggetto-ruolo, né un
  emittente fiscale, né un billing account.
* `E_SORG_KEY_MISSING` — non arriva nessuna delle due chiavi.
* `E_SORG_NOT_FOUND` — il documento non esiste: lo stesso codice di chi chiede la controparte o le altre parti.
* `E_SORG_EMITTENTE_NON_RISOLTO` — il documento c'è, ma dalla colonna dichiarata non si arriva a un
  emittente: è vuota, o porta un ruolo che non è quello di un emittente.

---

### Test

* `db/pgtap/script/test-sorgente-emittente-dal-catalogo-v1.sql` — le tre strade su documenti
  costruiti, la colonna dichiarata che vince su quella presente, i rifiuti.
* `db/pgtap/config/test-grammatica-catalogo-sorgenti-entita-v1.sql` — ogni tipo la cui tabella ha una
  chiave esterna all'emittente fiscale dichiara la sua colonna.
* `db/pgtap/vendite/test-commessa-sorgente-emittente-omogeneo-v1.sql` — la regola «una commessa, un
  emittente», che si appoggia a questa funzione.
* `db/pgtap/vendite/test-sorgente-commesse-sorgenti-v1.sql` — i documenti di una commessa con le
  colonne del modello.
* `db/pgtap/vendite/test-sorgente-testate-due-grammatiche-v1.sql` — le due chiavi, e i codici dei
  rifiuti.

---

### Note di migrazione

* 2026-10-05 — la chiave, allora in testo, deve essere nella forma canonica: una chiave con
  maiuscole, zeri davanti o spazi riceve `E_SORG_FORMATO`.
* 2026-11-08 — con il cantiere della provenienza documento e riga (`brief-db-sorgente-documento-e-riga`)
  la funzione lavora sulle colonne del modello: tipo, `sorgente_id` e `sorgente_uid`, tipizzate, al
  posto di un'unica chiave in testo che il chiamante doveva scrivere nella forma canonica del tipo.
  Il documento lo risolve il BB che risolve, e la chiave in testo, dove esiste per costruzione, ha
  il suo ponte (`script.fn_sorgente_documento_da_chiave`).
* 2026-12-20 — il primo passo passa alla funzione comune alle tre parti del documento. Il documento
  che non esiste risponde `E_SORG_NOT_FOUND`; prima era `E_SORG_EMITTENTE_NON_RISOLTO`, lo stesso
  codice del documento senza emittente.
* 2026-12-23 — la colonna dell'emittente si dichiara nel catalogo (`emittente_selector`); prima la
  funzione provava tre nomi di colonna in ordine e prendeva il primo che la tabella aveva. Un tipo che
  non dichiara risponde `E_SORG_CONF`.

---

{% include-markdown "signature-core.md" %}
