## 📘 Documentazione Concettuale – Funzione `script.fn_check_ba_cambio_emittente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il collegamento su cui si cambia l'azienda
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_ba_cambio_emittente](/dbzero/anagrafiche/funzioni/fn_guard_ba_cambio_emittente) — il guard che solleva il primo motivo
> * [anagrafiche.fn_ba_ha_storia_emittente](/dbzero/anagrafiche/funzioni/fn_ba_ha_storia_emittente) — che cosa è la storia: qualunque documento, anche in bozza
> * [anagrafiche.fn_get_storia_emittente_ba](/dbzero/anagrafiche/funzioni/fn_get_storia_emittente_ba) — i documenti per famiglia, per la frase
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — i billing account e l'azienda per cui fatturano

---

### 🎯 Scopo Principale

Elenca i motivi per cui un billing account non può passare da un'azienda all'altra: il cambio è ammesso solo se il
billing account non ha nessun documento, di qualunque famiglia e in qualunque stato, anche in bozza.

Non blocca niente e non scrive niente: **nomina** i motivi e li restituisce in ordine. Nessun motivo vuol dire «si
può».

---

### Il cambio d'azienda si fa modificando il collegamento

Ogni billing account ha sempre il suo collegamento, che non si cancella (`E_BA_COLLEGAMENTO_NON_SI_TOGLIE`) e non passa
a un altro conto (`E_BA_COLLEGAMENTO_NON_SI_SPOSTA`). L'unico gesto che cambia l'azienda di un cliente è la
**modifica** dell'azienda sul suo collegamento: è lì che `anagrafiche.fn_guard_ba_cambio_emittente` chiama questa
funzione, con il billing account e le due aziende, prima e dopo.

| L'azienda dopo… | Il billing account ha documenti | Si può cambiare? |
| --- | --- | --- |
| è la stessa di prima | sì o no | ✅ sì: non si sposta niente |
| è diversa | no | ✅ sì: è la finestra di correzione |
| è diversa | sì, anche solo una bozza | ⛔ no (`E_BA_EMITTENTE_CON_STORIA`) |

⭐ Anche una bozza chiude il cambio: è già un documento di quell'azienda, e chi ha sbagliato azienda cancella prima i
documenti.

**La riga dell'azienda predefinita** (senza billing account) non ha motivi: la storia è quella di un billing account, e
il trigger della storia non la passa mai a questa funzione. Che quella riga non si tolga lo dicono il controllo
dell'azienda predefinita unica (`E_EMITTENTE_DEFAULT_SINGLETON`) e il blocco della cancellazione del collegamento.

---

### La frase dice quale documento blocca

La storia è fatta di più famiglie di documenti, e una frase che ne nominasse due sarebbe **peggio** di una che non ne
nomina nessuna: manderebbe a cercare fatture a un cliente bloccato da un documento di trasporto.

La frase porta quindi un **elenco** per famiglia, nell'ordine del catalogo delle famiglie: *«Documento di trasporto: 2,
Commessa: 1»*. Le parole sono le descrizioni del catalogo, non etichette ricopiate qui, e una famiglia in più domani
cambia la frase da sé.

I valori della frase sono tre: il cliente e l'azienda di prima, nominati per **codice**, e l'elenco. Il dettaglio porta
l'elenco per famiglia e il totale dei documenti.

---

### ⭐ Prima si chiede «sì o no», i conteggi vengono dopo

Il caso normale è che non ci sia storia. Lì si chiede solo *«c'è almeno un documento?»*
(`anagrafiche.fn_ba_ha_storia_emittente`), e ci si ferma al primo che si trova.

I conteggi per famiglia si pagano **soltanto** quando si è già deciso di rifiutare, cioè per scrivere la frase.

---

### ⭐ La regola è scritta in un posto solo

Il guard che blocca la scrittura non ne ha una propria: **chiama questa** e solleva il primo motivo. Un test lo verifica
sul testo del guard, che chiama la check e non contiene il conteggio della storia.

⚠️ Ne discende che **l'ordine dei motivi è un contratto**: chi blocca solleva il primo.

La check non ha una lettura per riga: la scheda dei collegamenti di un'azienda è in sola consultazione. Per questo i
motivi non portano una `reason_key`, che è l'indirizzo del testo di un pulsante spento.

---

### Perché è privilegiata

La storia si conta su tabelle protette da regole di visibilità per emittente. Con i permessi di chi chiama, la funzione
risponderebbe **«nessuna storia»** proprio nel caso in cui il cambio va respinto, e lo lascerebbe passare.

---

### Codici errore

La funzione non solleva: **nomina** `E_BA_EMITTENTE_CON_STORIA`, un codice del catalogo, che solleva il guard. Non
serve un codice nuovo: se per scrivere questo controllo ne servisse uno, vorrebbe dire che chi blocca stava rifiutando
senza saper dire perché.

---

### Test

* `db/pgtap/anagrafiche/test-ba-storia-qualunque-documento-v1.sql`: un DDT in bozza fa già storia e il cambio è
  respinto; la frase nomina la famiglia del documento che blocca.
* `db/pgtap/anagrafiche/test-ba-cambio-emittente-storia-v1.sql`: il cambio passa sul cliente appena nato, è respinto
  dopo una commessa, passa se l'azienda non cambia davvero; il guard chiama questa check; la riga predefinita non ha
  motivi, e i motivi non portano una `reason_key`.

---

### Note di migrazione

* 2026-11-26 — la storia diventa «qualunque documento, anche in bozza», e la domanda smette di essere «si può togliere
  il collegamento?»: il collegamento non si toglie più, e l'azienda si cambia modificandolo.
* 2026-11-28 — con la scheda dei collegamenti in sola consultazione, la check perde la lettura per riga: la riga
  predefinita non risponde più `E_EMITTENTE_DEFAULT_SINGLETON`, e i motivi non portano più la `reason_key`.

---

{% include-markdown "signature-core.md" %}
