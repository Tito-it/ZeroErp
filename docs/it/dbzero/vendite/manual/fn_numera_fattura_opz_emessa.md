## 📘 Documentazione Concettuale – Funzione `vendite.fn_numera_fattura_opz_emessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il documento che prende il numero
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe, che dicono se il documento ne rettifica un altro
>
> Approfondimento funzioni:
>
> * [vendite.fn_assign_numero_fattura](/dbzero/vendite/funzioni/fn_assign_numero_fattura) — i controlli sul documento e l'assegnazione
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il motore, col cancello delle date
> * [vendite.fn_fattura_proietta_stato](/dbzero/vendite/funzioni/fn_fattura_proietta_stato) — chi scrive lo stato di una fattura
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Non si numera un documento incoerente»

---

### 🎯 Scopo Principale

Numera una fattura, e se ha già un numero restituisce quello che ha.

È la porta da cui si numera una fattura. Il numero lo assegna `vendite.fn_assign_numero_fattura`; qui stanno la risposta
ripetibile e il controllo sul documento rettificato.

---

### Ripetibile senza danni

La riga della fattura si blocca in testa. Se il numero c'è già, la funzione restituisce registro, anno, serie e numero
correnti e non controlla altro: bloccare un documento già numerato romperebbe ciò che il primo giro ha fatto bene.

---

### ⛔ Il riferimento fiscale deve esistere prima

Un documento che **rettifica** le righe di un'altra fattura non si numera finché quella fattura non ha un numero.

⚠️ Non è una questione di cronologia. Una nota di credito deve citare numero e data del documento corretto nel tracciato
della fattura elettronica: senza quel numero il blocco non si compila, e la nota nascerebbe inadatta allo SDI. Il rifiuto
arriva **prima** di consumare un numero.

* **Si guarda riga per riga.** Una nota può rettificare righe di fatture diverse, e basta che una sia senza numero.
* ⭐ **Non si guarda la natura.** Una nota di debito che rettifica ha lo stesso problema, e una fattura ordinaria non ha
  righe che rettificano: il controllo sulle righe copre tutti i casi senza toccare quelli normali.
* ⛔ **Nel dubbio si ferma.** La funzione vede solo ciò che vede chi la chiama. Una fattura rettificata fuori dal suo
  perimetro conta come bloccante: la domanda non è «risulta senza numero», è «non posso dimostrare che ce l'abbia».

---

### Che cosa dice il rifiuto

La frase porta **quanti** documenti vanno numerati prima, non i loro id. Il bersaglio porta prima il documento da
numerare e poi le fatture rettificate senza numero **che chi opera può aprire**. Una fattura invisibile entra nel
conteggio ma non fra i pulsanti: un pulsante in un vicolo cieco è peggio di nessun pulsante.

Il documento da numerare viene per primo perché la funzione gira anche su molte fatture di un lotto: è la sola cosa che
dice quale ha rifiutato.

---

### ⚠️ Chi chiama numera prima i padri

La numerazione di un lotto si ferma alla prima fattura che rifiuta. Se in uno stesso lotto ci fossero una fattura e la
sua rettifica, la fattura deve venire prima: questa funzione lo pretende, ma non riordina niente. Se la fattura
rettificata sta in un altro lotto ancora in bozza, il rifiuto è giusto: il suo numero non esiste.

---

### ⚠️ Che cosa oggi non copre

* **Non cambia lo stato della fattura.** Il nome e i due parametri dello stato promettono di portarla in `EMESSA`, ma
  quel passo scatta solo su una fattura senza stato, e lo stato è obbligatorio. I due parametri quindi non hanno effetto,
  e la funzione non lo segnala: nemmeno un codice di stato inesistente si nota. Chi ha bisogno della fattura in
  `EMESSA` ce la porta prima di numerare (NU-29).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — fattura assente o non positiva, oppure codice di stato vuoto.
* `E_FATTURA_NON_TROVATA` — la fattura non esiste o chi chiama non la vede.
* `E_FATTURA_RETTIFICATA_SENZA_NUMERO` — una fattura rettificata non ha ancora il numero.
* Quelli di `vendite.fn_assign_numero_fattura` e del motore.

---

### Test

* `db/pgtap/vendite/test-numera-fattura-opz-emessa.sql` — la numerazione e la seconda chiamata, che non cambia il numero.
* `db/pgtap/vendite/test-numera-nota-credito-riferimento-v1.sql` — la nota di credito che aspetta il numero della fattura
  rettificata, e la fattura ordinaria che passa.

---

### Note di migrazione

* 2026-08-25 — il mese esce dal risultato: nessuno lo leggeva.
* 2026-10-27 — lo stato lo scrive il verbo della fattura, e solo dove manca. Da quando lo stato è obbligatorio quel ramo
  non scatta più.

---

{% include-markdown "signature-core.md" %}
