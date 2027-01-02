## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_preventivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il documento che si annulla
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe di commessa che si ritirano
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — la conferma e il ritiro, comuni a tutti i documenti
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — l'elenco dei legami da mostrare a chi annulla
> * [vendite.fn_cambia_stato_preventivo](/dbzero/vendite/funzioni/fn_cambia_stato_preventivo) — il verbo che scrive lo stato
> * [script.fn_check_preventivo_annullabile](/dbzero/script/funzioni/fn_check_preventivo_annullabile) — i motivi che vietano l'annullo
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — annullare un preventivo che ha generato altro
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — l'annullo, uguale per tutti i documenti

---

### 🎯 Scopo Principale

Annulla un preventivo. Se il preventivo ha righe in commessa ancora da emettere, chiede la conferma a chi annulla, le ritira e poi
cambia lo stato, tutto in una transazione.

Restituisce quanti legami sono stati confermati: zero se non ce n'erano.

---

### L'ordine dei passi

1. Il preventivo si prende in scrittura, nel perimetro di chi agisce. Un preventivo di un'altra azienda risponde come uno che non esiste.
2. **Prima ciò che vieta.** Se l'annullo non si può fare (un ordine vivo nato dal preventivo, righe già emesse dalla commessa) si ferma
   qui: nessuno deve confermare un ritiro che verrebbe rifiutato comunque.
3. **Poi la conferma**, se ci sono legami.
4. Il ritiro delle righe di commessa.
5. Il cambio di stato, dal verbo di stato del preventivo. I guard della tabella giudicano la matrice e ripetono i divieti.

Se un passo fallisce, tutto torna com'era: non resta un preventivo vivo con le righe di commessa già ritirate.

---

### ⭐ Chi conferma dichiara quanti legami ha visto

La conferma non è un sì: è il **numero** dei legami che l'operatore aveva davanti, cioè le righe di commessa del preventivo non ancora
emesse. Se nel frattempo il numero è cambiato, o se la conferma manca, la funzione rifiuta: chi annulla deve rivedere che cosa si ritira.

Senza legami non c'è niente da confermare, e il preventivo si annulla come sempre.

---

### ⭐ Il permesso sta sul passaggio

La funzione non chiede un permesso suo. Lo chiede il verbo di stato, dalla riga della matrice: annullare un preventivo emesso o accettato
vuole l'azione `emetti_preventivo`, annullare una bozza solo il permesso sul documento.

Lo stato di arrivo è quello che il vocabolario `config.stati_doc_preventivi` marca come annullo, non un codice scritto nella funzione.

---

### La porta del ritiro

Le righe di commessa di un documento vivo non si ritirano da sole: il ritiro passa da una porta che vale per quel solo documento. La apre
il blocco comune del ritiro e la chiude questa funzione, subito dopo il cambio di stato. Per questo la funzione gira coi diritti del
proprietario, e controlla il perimetro da sé.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_VENDITE_CHIAMATA_NON_VALIDA` | identificativo del preventivo assente, zero o negativo |
| `E_PREV_NOT_FOUND` | preventivo inesistente o fuori dal perimetro |
| `E_PREV_ORDINE_GIA_GENERATO` | c'è un ordine non annullato nato dal preventivo |
| `E_PREV_ANNULLA_COMMESSA_EMESSA` | la commessa ha già emesso righe del preventivo |
| `E_DOC_ANNULLO_CON_LEGAMI` | la conferma manca, o non corrisponde ai legami di adesso |

Gli errori del passaggio di stato (matrice, permesso, documento già annullato) arrivano dal verbo di stato e sono nella sua pagina.

---

### Test

* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — la conferma e il ritiro, comuni ai documenti.
* `db/pgtap/vendite/test-annullo-commessa-v1.sql` — il preventivo e la sua commessa.
* `db/pgtap/vendite/test-preventivo-stati-dal-vocabolario-v1.sql` — lo stato d'annullo letto dal vocabolario.

---

{% include-markdown "signature-core.md" %}
