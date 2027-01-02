## 📘 Documentazione Concettuale – Funzione `vendite.fn_assign_numero_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata che riceve anno, serie e numero
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, che dà la serie predefinita
>
> Approfondimento funzioni:
>
> * [vendite.fn_numera_fattura_opz_emessa](/dbzero/vendite/funzioni/fn_numera_fattura_opz_emessa) — la porta da cui si numera una fattura
> * [vendite.fn_fattura_incoerenze](/dbzero/vendite/funzioni/fn_fattura_incoerenze) — le otto condizioni sul documento
> * [vendite.fn_fatture_cliente_da_risolvere](/dbzero/vendite/funzioni/fn_fatture_cliente_da_risolvere) — le altre fatture del cliente che fermano il numero
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il motore che consegna il numero, col cancello delle date
> * [vendite.fn_blocca_sequenza_progressivo](/dbzero/vendite/funzioni/fn_blocca_sequenza_progressivo) — la fila della sequenza
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Non si numera un documento incoerente»
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — registri, serie e contatori

---

### 🎯 Scopo Principale

Assegna anno, serie e numero a una fattura, dopo aver verificato che il documento meriti un numero.

Restituisce il registro, l'anno, la serie e il numero scritti sulla testata.

---

### ⭐ Prima si verifica, poi si consuma il numero

Un numero fiscale valido su un documento invalido si ripara solo con una nota di variazione. Per questo ogni controllo
viene prima del motore, in quest'ordine:

| Domanda | Dove si risponde |
| --- | --- |
| La fattura ha delle righe? | qui |
| Il documento torna? | `vendite.fn_fattura_incoerenze`, otto condizioni |
| Il cliente ha un'altra fattura da risolvere? | `vendite.fn_fatture_cliente_da_risolvere`, dentro la fila della sequenza |
| La data può stare in fondo alla sequenza, ed è ancora emettibile? | il motore, sotto lo stesso lucchetto |

Le prime due guardano **la fattura**, la terza **le altre fatture del cliente**, la quarta **la sequenza**.

La riga della fattura si blocca in testa, così due numerazioni dello stesso documento non si sovrappongono.

---

### Le otto condizioni sul documento

Si leggono tutte prima di rispondere, e l'errore è uno solo con tutti i motivi: chi lo riceve vede in una volta che cosa
manca, invece di scoprirlo un giro alla volta.

1. I totali sono calcolati.
2. C'è il riepilogo IVA.
3. Con un totale a pagare diverso da zero c'è il piano rate, e la somma delle rate è quel totale, col segno. Vale anche
   per la nota di credito, che ha una rata negativa.
4. Con un totale a pagare zero non ci sono rate.
5. I riepiloghi IVA quadrano coi totali di testata.
6. Il totale a pagare è la somma di totale documento, fondi e arrotondamenti.
7. La natura e il segno del documento vanno d'accordo.
8. Il riepilogo IVA torna con le righe, codice per codice.

Le condizioni stanno in una sede sola perché le rilegge anche la chiusura di una correzione
([vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura)).

Si guarda il **risultato**, non chi avrebbe dovuto scriverlo: il controllo copre così anche il passo di lavorazione che
non è girato affatto.

---

### ⭐ La settima: la natura dice il segno del documento

Il segno della nota di credito vive nel numero: quantità negative, totale negativo, e nessun consumatore deve sapere che
una riga va sottratta. Questa condizione lo verifica: una nota di credito non ha un totale documento positivo, e ogni
altra natura non lo ha negativo.

* Si guarda il **totale del documento**, non il totale a pagare. Il secondo somma i fondi: un credito riportato più
  grande della fattura lo porta sotto zero, e il documento resta una fattura.
* Lo **zero** è ammesso da tutte e due le parti. Una fattura a saldo nullo è strana, non sbagliata: si presidia il
  segno, non l'importo.
* La seconda metà dice «diversa da nota di credito», non «fattura»: copre così anche la nota di debito.

---

### L'ottava: il riepilogo IVA torna con le righe

Le altre condizioni confrontano riepilogo, testata e rate **fra loro**. Una riga che cambia codice IVA o importo dopo il
ricalcolo le lascia tutte d'accordo, su un documento che non c'è più: per esempio quando il plafond di una dichiarazione
d'intento finisce e la riga passa all'aliquota ordinaria.

Per ogni codice IVA la somma degli imponibili delle righe deve essere quella del riepilogo, contando il suo
arrotondamento. Il confronto è per codice e non sul totale, perché uno spostamento da un codice all'altro lascia il
totale com'era. Il motivo dice quale codice non torna, coi due importi. Il rimedio è rifare il ricalcolo della fattura.

---

### Il cliente con un'altra fattura da risolvere

Se il cliente ha un'altra fattura scartata dallo SDI, o in correzione sullo stesso registro, il numero non si dà.

⭐ La fila della sequenza si prende **prima** di leggere. È la stessa che prende l'apertura di una correzione: senza, una
numerazione e un'apertura contemporanee si leggerebbero a vicenda com'erano.

Quando non c'è più niente da risolvere, l'avviso `W_FATTURA_CLIENTE_DA_RISOLVERE` nato con la bozza si ritira qui: il
passo che lo scrive non rigira, e resterebbe acceso su una fattura numerata.

---

### ⚠️ La serie si risolve qui

La serie di una fattura è quella che la fattura dichiara, altrimenti quella predefinita del registro, altrimenti vuota.
Il motore la riceve già risolta. Una fattura ancora da numerare di solito non ne dichiara una, quindi la serie del
registro è il caso normale.

⛔ La stessa risoluzione la fanno anche il pavimento di sequenza e i verbi della correzione, e dev'essere identica
ovunque. Chi ne usasse un'altra cercherebbe un contatore che non esiste, e risponderebbe «nessun vincolo».

Sulla testata una serie vuota si scrive come assente.

---

### La competenza e il bersaglio passano al motore

* La **competenza** del documento serve al limite di emissione. Si legge dalla fattura, che è già bloccata, e non dal
  lotto: il lotto ha le regole di visibilità per riga, e un lotto invisibile darebbe una competenza vuota proprio dove
  serve un rifiuto. Se la fattura non la dichiara, il motore ripiega sul mese della data.
* L'**id della fattura** serve solo al bersaglio dell'errore. Questa funzione gira dentro la numerazione di un lotto, su
  molte fatture: la frase dice da quale data ripartire, il bersaglio dice su quale documento è successo.

---

### ⚠️ Che cosa oggi non copre

* Una fattura che non esiste, o che chi chiama non vede, riceve `E_VALORE_MANCANTE`, cioè «indicare un valore»: la frase
  parla di un dato mancante e non di una fattura non trovata. Ci si arriva solo chiamando questa funzione direttamente;
  da `vendite.fn_numera_fattura_opz_emessa` la risposta è quella giusta, `E_FATTURA_NON_TROVATA` (NU-4).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — fattura assente o non positiva nella chiamata.
* `E_VALORE_MANCANTE` — la fattura non si trova o non si vede.
* `E_FATTURA_SENZA_RIGHE` — il documento non ha righe.
* `E_FATTURA_NON_NUMERABILE_INCOERENTE` — almeno una delle otto condizioni non torna.
* `E_FATTURA_CLIENTE_DA_RISOLVERE` — il cliente ha un'altra fattura scartata o in correzione.
* Dal motore: `E_FATTURA_DATA_ANTERIORE_ULTIMO_NUMERO` e `E_FATTURA_DATA_OLTRE_LIMITE_EMISSIONE`.

---

### Test

* `db/pgtap/vendite/test-numerazione-guard-coerenza-v1.sql` — un documento per ogni condizione rotta, dalla prima alla
  sesta e l'ottava, e la controprova del documento coerente che si numera. Non può provare che il controllo venga prima
  del consumo del numero: il contatore è transazionale, e un rifiuto lo riporta comunque indietro.
* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — il cliente con una fattura scartata o in correzione.

---

### Note di migrazione

* 2026-08-25 — il mese esce dal risultato: veniva dalla politica di azzeramento, e nessuno lo leggeva.

---

{% include-markdown "signature-core.md" %}
