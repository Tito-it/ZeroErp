## 📘 Documentazione Concettuale – Funzione `script.fn_check_fatture_legami_fermano_pulizia`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) — il vocabolario: chi disfa ogni tipo di legame
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro del plafond
>
> Approfondimento funzioni:
>
> * [vendite.fn_fatture_legami](/dbzero/vendite/funzioni/fn_fatture_legami) — i legami che questa check legge
> * [script.fn_motivo_fatture_legami_fermano](/dbzero/script/funzioni/fn_motivo_fatture_legami_fermano) — compone il terzo motivo
> * [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) — la check sorella, per la procedura di recupero
> * [script.fn_check_lotto_fatture_demolibili](/dbzero/script/funzioni/fn_check_lotto_fatture_demolibili) — la chiama per le fatture di un lotto
> * [script.fn_check_fattura_eliminabile_da_lotto](/dbzero/script/funzioni/fn_check_fattura_eliminabile_da_lotto) — la chiama per la fattura da togliere dal lotto
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia comune, che la chiama prima di cancellare
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — chi solleva il primo motivo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — le porte del reset

---

### 🎯 Scopo Principale

Dice se un gruppo di fatture ha legami che impediscono di disfarle con un verbo d'uscita ordinario. Risponde con un
elenco vuoto se niente ferma, altrimenti con i motivi in ordine.

È la sede unica di tre motivi: le righe già rettificate, il plafond già consumato, e un motivo generico per tutti
gli altri legami che fermano. La chiamano il controllo del
lotto, il controllo della fattura singola e la pulizia comune: tutti e tre ricevono la stessa risposta. La funzione
non scrive e non solleva errori di dominio.

---

### I tre motivi, in quest'ordine

1. **Righe già rettificate** (`E_FATTURE_RIGHE_RETTIFICATE`). Su una riga della fattura è registrato un accredito:
   un'attività di commessa o un'attività fatturabile nata per rettificarla, l'accredito di un reso, o la riga di una
   nota di credito. Si contano le **righe di fattura** bloccate, non gli accrediti: all'operatore serve sapere quante
   righe del suo documento non si toccano.
2. **Plafond IVA già consumato** (`E_FATTURE_PLAFOND_CONSUMATO`). La fattura ha un movimento nel registro del plafond.
   Si contano le **fatture**, non i movimenti. Basta un movimento qualunque: anche un kit a netto zero ne ha due.
3. **Altri legami che fermano** (`E_FATTURE_LEGAMI_FERMANO`). La fattura ha un legame che la pulizia non toglie e
   che non ha un motivo suo: un incasso, una riga di distinta, un riporto, un fondo dato a un'altra fattura. Si
   contano le **fatture** fermate, e la frase nomina i tipi di legame.

Ogni motivo porta il conteggio due volte: come numero, e come testo che riempie la frase del messaggio.

---

### ⭐ Chi ferma lo dice il vocabolario

La check non decide da sé che cosa ferma: legge i legami delle fatture e tiene quelli che il vocabolario dà per
«ferma la pulizia». Da qui viene il comportamento della nota di credito: se sta nello stesso gruppo della fattura che
rettifica le due si disfano insieme e non ferma, se sta fuori ferma. Il plafond ferma sempre, perché il suo movimento
lo toglie solo la procedura di recupero.

---

### ⭐ Il motivo generico è uno per tutti i tipi

Il terzo motivo non ha un codice per ogni tipo di legame: ne ha uno solo, e porta in più l'elenco `legami`, un
elemento per tipo, con quanti sono, su quante fatture e la frase «come si disfa» del vocabolario. Un tipo nuovo ha
così il suo messaggio con la sola riga nel vocabolario.

Il motivo non lo compone questa check: lo chiede alla sua sede, che lo dà nella stessa forma anche alla check del
recupero. Qui passa la regola della pulizia e i tipi che hanno già un motivo proprio.

Restano fuori solo i tipi dei primi due motivi. Nessun altro si esclude a mano: su una fattura numerata l'elenco
nomina quindi anche il numero, il PDF e il tentativo di invio allo SDI. È vero, e non cambia ciò che l'operatore
legge: chi chiama mette davanti il proprio motivo sul numero, e si solleva il primo.

---

### Le fatture che chi chiama non cancella

Il secondo parametro, facoltativo, sono le fatture del gruppo che chi chiama non cancella: i loro legami non fermano
nessuno dei tre motivi. Restano nel gruppo, perché un legame fra una di loro e un'altra fattura è ancora interno.

---

### ⚠️ Un gruppo vuoto non è un errore

Senza fatture la risposta è l'elenco vuoto: un lotto può non averne, e chi chiama lo passa così.

---

### Codici errore

* `E_FATTURE_RIGHE_RETTIFICATE`, `E_FATTURE_PLAFOND_CONSUMATO`, `E_FATTURE_LEGAMI_FERMANO` — non li solleva: sono i codici dei suoi motivi. Li
  solleva chi la chiama, col primo motivo.

---

### Test

* `vendite/test-tipi-legami-fattura-v1.sql` — la nota di credito fuori dal gruppo dà il motivo, dentro il gruppo no;
  l'incasso dà il motivo generico con l'elenco dei legami, dopo quello delle rettifiche, e sollevato ha la sua frase.
* `vendite/test-reset-fattura-plafond-consumato-v1.sql` — la fattura che ha mosso il plafond, vista dalla check, dal
  lotto e dalla pulizia.
* `vendite/test-elimina-fattura-da-lotto-v1.sql`, `vendite/test-riporta-lotto-a-draft-v1.sql` — la riga rettificata
  ferma i due verbi.
* `vendite/test-cleanup-fattura-copertura-figlie-v1.sql` — la pulizia chiama questa check e solo questa.
* `script/test-rubinetto-primo-motivo-v1.sql` — il motivo sollevato con la sua frase.

---

### Note di migrazione

* 2026-12-23 — nasce e prende il posto di due check, una per le rettifiche e una per il plafond, che cercavano
  ognuna da sé i propri legami. Codici, frasi e ordine dei motivi restano quelli. L'esclusione della nota di credito
  nello stesso gruppo, prima scritta a mano, è ora la regola della controparte nel vocabolario.
* 2026-12-23 — entra il motivo generico degli altri legami che fermano: prima, dove stato e numero non
  arrivavano, la pulizia si fermava sull'errore di chiave esterna.
* 2026-12-23 — la composizione del motivo generico esce in una funzione sua, perché serve anche alla check del
  recupero. Motivi, ordine e frasi non cambiano.
* 2026-12-25 — il secondo parametro, le fatture che chi chiama non cancella.

---

{% include-markdown "signature-core.md" %}
