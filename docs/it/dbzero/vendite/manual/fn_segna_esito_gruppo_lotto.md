## 📘 Documentazione Concettuale – Funzione `vendite.fn_segna_esito_gruppo_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — dove scrive
> * [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) — il perimetro, che restringe i documenti
>
> Approfondimento funzioni:
>
> * [script.fn_gruppi_di_commessa_nel_lotto](/dbzero/script/funzioni/fn_gruppi_di_commessa_nel_lotto) — dalla commessa ai suoi documenti nel lotto
> * [vendite.fn_build_gruppo_fatturabile_key](/dbzero/vendite/funzioni/fn_build_gruppo_fatturabile_key) — la forma della chiave del documento
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — l'uscita, che non passa da qui

---

### 🎯 Scopo Principale

Dice come è andato un documento dentro un lotto, scrivendo la sua riga su `vendite.fatturazione_lotti_esiti`.

La riga si **crea** quando c'è qualcosa da dire: così vale anche per i giri di massa, che non dichiarano nessun
perimetro.

---

### Il chiamante passa ciò che ha in mano

| Ha… | Passa | Che cosa succede |
| --- | --- | --- |
| il **documento** | `p_gruppo_key` | si marca quel documento, se il lotto lo stava lavorando |
| solo la **commessa** (è il caso di chi fallisce al pull) | `p_commessa_id` | si marcano **tutti** i documenti che quella commessa alimenta nel lotto: possono essere più di uno |

Se arrivano tutti e due vale il documento.

---

### ⭐ La risoluzione dalla commessa non è scritta qui

La conversione «questa commessa quali documenti alimenta, dentro questo lotto» vive in
`script.fn_gruppi_di_commessa_nel_lotto`, e questa funzione la **chiama**.

⛔ Non è un riordino di comodo. Quella regola serve anche a **chi scrive la segnalazione**, che al pull ha in mano la
commessa e non il documento. Se vivesse solo qui andrebbe ricopiata; e ciò che si ricopierebbe non è un calcolo ma la
**scelta della tabella da cui leggere**, che è la parte che, spostandosi, produce chiavi mute senza fallire.

---

### ⚠️ Il perimetro si applica anche qui, e non è un doppione

La funzione chiamata filtra sul perimetro perché è **la sua domanda** («nel lotto»). Questa lo rifiltra perché è **la
sua invariante**, e presidia un ingresso che l'altra non vede: il documento passato direttamente dal chiamante. Senza,
una chiave arbitraria scriverebbe un esito su un documento che il lotto non ha mai preso in carico. Sulla via della
commessa il filtro non cambia niente.

Un lotto senza perimetro non restringe: si marca ciò che viene indicato.

---

### ⛔ Un documento uscito dal giro non si marca

`ESCLUSO` è terminale. Il documento uscito si **salta**, e gli altri documenti della stessa commessa si marcano lo
stesso.

⭐ Il filtro sta dentro la scrittura e non in un controllo che la precede. Il trigger dell'uscita rifiuta qualunque
cambio di stato su una riga esclusa, e la scrittura è una sola per tutti i documenti: se il documento uscito ci
arrivasse, resterebbero senza esito anche quelli sani, e l'errore fermerebbe il rilancio del lotto.

---

### I tre numeri che torna, e i tre zeri

Torna **tre** conteggi: i documenti **marcati**, quelli saltati perché **usciti**, quelli **fuori dal perimetro**.
Sono tre colonne, e si leggono per nome: chi la chiama come se tornasse un valore solo riceve un dato plausibile e
sbagliato.

«Nessuno marcato» ha più di una causa, e una sola è un difetto:

* gli unici documenti sono usciti dal giro: è normale, ed esce come avviso informativo;
* il documento indicato non è nel perimetro del lotto: va guardato;
* alla commessa non è appeso nessun documento: il fallimento non è stato appeso a niente, e il lotto racconterà un
  errore su qualcosa che non mostra.

---

### Si rifiuta con un avviso, non con un errore

La chiama un **gestore d'eccezione**: un errore suo coprirebbe quello vero. Per questo i rifiuti che la funzione
conosce escono come `WARNING` e tre zeri: lotto non indicato, stato non indicato, né documento né commessa, commessa
non positiva, errore senza causa né frase.

⚠️ `script.fn_gruppi_di_commessa_nel_lotto` invece **solleva** su un id non positivo, ed è giusto: chi la chiama
direttamente con un id invalido è rotto. Le due promesse convivono perché il controllo sulla commessa sta **prima**
della chiamata. E la diagnosi è quella vera: «commessa non valida», non «nessun documento trovato».

---

### Che cosa resta scritto

* Un **errore muto** non si scrive: su `ERRORE` serve almeno una fra causa e frase. Lo pretende anche il vincolo di
  tabella; si controlla prima per non doverlo far scoprire a lui.
* Un **secondo tentativo sovrascrive**, non duplica: la chiave è (lotto, documento) e la domanda è «com'è finita», non
  «quante volte ci abbiamo provato». Lo storico dei tentativi sta nel giornale del lotto.
* Ogni stato diverso da `ERRORE` **azzera** causa, frase e orario: un rosso che non scade mai è peggio di nessun rosso.

---

### ⚠️ Che cosa oggi non copre

* **Può ancora sollevare.** Lo stato è controllato solo contro il vuoto. Un valore fuori dal vocabolario, o `ESCLUSO`
  (che vuole un motivo), arriva alla tabella ed esce come violazione grezza; lo stesso vale per un lotto che non
  esiste o che chi chiama non può scrivere. In quei casi l'errore copre quello che il gestore stava registrando (LF-2).
* **Dalla commessa il terzo numero è sempre zero.** La conversione della commessa scarta già i documenti fuori
  perimetro, quindi qui non arrivano e non si contano. «La commessa alimenta solo documenti fuori dal lotto» e «la
  commessa non alimenta niente» rispondono uguale; i documenti fuori perimetro si contano solo quando si passa il
  documento.

---

### Test

* `db/pgtap/vendite/test-lotti-gruppi-esito.sql` — la marcatura, il secondo tentativo, il lotto senza perimetro, il
  documento fuori perimetro.
* `db/pgtap/vendite/test-gruppo-key-segnalazioni-v1.sql` — la conversione della commessa, e la commessa non valida che
  non solleva.
* `db/pgtap/vendite/test-uscita-documento-dal-giro-v1.sql` — il documento uscito si salta, quelli sani si marcano.

---

### Note di migrazione

* 2026-09-07 — l'esito lascia la tabella del perimetro e prende una tabella sua (brief-db-esito-gruppo-lotto §15).
* 2026-09-08 — la conversione della commessa esce in una funzione sua (brief-db-uscita-documento-dal-giro §6.1).
* 2026-09-09 — il documento uscito si salta, e il ritorno passa da un numero a tre
  (brief-db-il-marcatore-scrive-su-un-documento-uscito).

---

{% include-markdown "signature-core.md" %}
