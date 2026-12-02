## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento`

> **Ultimo aggiornamento**: 2 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro su cui è montata
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — il titolo, col suo soggetto e il suo emittente
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il documento che il movimento nomina
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga che il movimento nomina
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — da dove si legge il cliente del documento
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_consuma_plafond_titolo_iva_righe](/dbzero/anagrafiche/funzioni/fn_consuma_plafond_titolo_iva_righe) — la madre che scrive i movimenti di fattura
> * [anagrafiche.fn_restituisci_plafond_nota_credito](/dbzero/anagrafiche/funzioni/fn_restituisci_plafond_nota_credito) — la madre che scrive i movimenti di nota di credito
> * [anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_movimenti_accumulatore) — chi somma il registro sul titolo

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento` rifiuta un movimento di fattura o di nota di
credito del registro del plafond che non è coerente col documento che nomina: la riga, il titolo, il tipo di
documento e di riga, e per la nota di credito quanto può restituire.

---

### ⭐ Le regole stanno sul registro, non sulle madri

I movimenti di documento li scrivono due funzioni, quella del consumo e quella della restituzione, che derivano
titolo, documento e riga da sé. Ma il registro accetta scritture anche da altre strade, e una regola che vive solo
nelle madri non vale per chi le salta. Messe qui, le regole valgono per ogni strada che scrive il registro.

Il guard scatta prima dell'inserimento, sui soli movimenti che nominano una fattura. Il registro è solo aggiunte,
quindi non serve altro momento.

---

### Le regole, nell'ordine in cui parlano

1. **La riga c'è ed è del documento.** Un movimento di documento nomina sempre la sua riga: senza, le regole
   successive non avrebbero su che cosa giudicare.
2. **Il titolo è del cliente e dell'emittente del documento.** Il cliente si legge dal billing account della
   fattura, l'emittente dalla fattura stessa. Un titolo di un altro cliente, o presentato a un'altra azienda del
   gruppo, consumerebbe un plafond che non è di quel documento.
3. **Il tipo di documento e di riga.** Un movimento di fattura sta su un documento che non è una nota di credito,
   su una riga capofila (il consumo di una riga spezzata sta sulla capofila) che non è una rettifica. Un movimento
   di nota di credito sta su una nota di credito e su una riga di rettifica.
4. **Una riga consuma un titolo solo.** Il risolutore dà un titolo per riga, e così la restituzione sa da quale
   titolo togliere.
5. **I due tetti della restituzione**, sui movimenti di nota di credito: le restituzioni delle righe che rettificano
   la stessa riga, sommate, non superano il suo consumo su quel titolo; quelle verso le righe della stessa fattura
   non superano il suo consumo netto. Una riga che non ha consumato, come uno sconto, ha tetto zero. Il
   restituibile lo calcola `anagrafiche.fn_plafond_restituibile`, la stessa che legge la madre della
   restituzione: il guard accetta esattamente quello che la madre scrive.

Le prime quattro rispondono `E_TITOLO_IVA_MOVIMENTO_INCOERENTE`, col motivo nella frase; la quinta
`E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO`, con l'importo che si voleva restituire e quello ancora restituibile.

Se il documento o il titolo non esistono il guard tace: lo dice la chiave esterna, con la sua voce.

---

### Una forzatura non passa di qui

Una forzatura non nomina documenti, e il trigger non scatta nemmeno. Una forzatura che nomina una fattura entra, ma
il guard la lascia passare: la ferma il controllo sulla riga del registro, che dice la cosa giusta («una forzatura
non nomina documenti»).

---

### Gira coi privilegi del proprietario

Il guard legge la fattura, le righe, il billing account e gli altri movimenti, che hanno la RLS. Coi permessi di chi
scrive, una riga fuori dal suo perimetro risulterebbe assente, e il guard deciderebbe su un'assenza. Per questo
gira coi privilegi del proprietario: non scrive niente e non restituisce dati, risponde solo con un rifiuto.

---

### ⚠️ Che cosa oggi non copre

* **I tetti non hanno un lock loro.** Il lock sul titolo lo prende la madre della restituzione: due scritture
  dirette concorrenti sulla stessa riga potrebbero leggere entrambe lo stesso «già restituito». La strada delle
  scritture dirette di documento è quella che il backend non espone. (Il plafond usato del titolo resta giusto
  anche in quel caso: l'accumulatore prende il titolo prima di ricalcolarne la somma.)

---

### Codici errore

* `E_TITOLO_IVA_MOVIMENTO_INCOERENTE` — riga assente o di un altro documento, titolo di un altro cliente o di un
  altro emittente, movimento di fattura su una nota di credito, su una rettifica o su una parte di riga spezzata,
  movimento di nota di credito fuori da una nota o su una riga che non rettifica, riga che ha già consumato un
  altro titolo.
* `E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO` — la restituzione supera il consumo della riga rettificata o quello
  netto della sua fattura.

Sono tutti e due errori tecnici: dalle madri non si arriva qui, solo da una scrittura diretta sul registro.

---

### Test

* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql` — la restituzione scritta a mano oltre il
  consumo, il movimento senza riga, la riga di un altro documento, il movimento di fattura su una nota di credito e
  su una rettifica, quello di nota di credito su una fattura, la riga che ha già consumato un altro titolo, il
  titolo di un altro cliente, la parte di una riga spezzata, il tetto della riga con la fattura ancora capiente;
  ogni rifiuto di coerenza col suo motivo; i due tetti letti da `fn_plafond_restituibile`.
* `db/pgtap/anagrafiche/test-soggetti-titoli-iva-due-emittenti.sql` — il titolo presentato a un altro emittente,
  su una fattura del primo, rifiutato.
* `db/pgtap/anagrafiche/test-consuma-plafond-titolo-iva-righe-v1.sql`,
  `db/pgtap/anagrafiche/test-soggetti-titoli-iva.sql`, `db/pgtap/anagrafiche/test-stiva-movimenti-annullo-v1.sql`,
  `db/pgtap/vendite/test-reset-fattura-plafond-consumato-v1.sql` — costruiscono i loro movimenti di fattura con la
  riga, e quindi passano dal guard a ogni consumo.

---

### Note di migrazione

* 2026-12-02 — nasce. Prima la madre del consumo controllava che le righe fossero della fattura, ma non che il
  titolo fosse del cliente e dell'emittente; un movimento scritto direttamente sul registro non passava da nessun
  controllo, e un movimento di fattura poteva non nominare la riga.
* 2026-12-02 — i due tetti si leggono da `anagrafiche.fn_plafond_restituibile`, la sede che legge anche la madre
  della restituzione. Il contesto del rifiuto resta lo stesso, con le quattro parti del calcolo.

---

{% include-markdown "signature-core.md" %}
