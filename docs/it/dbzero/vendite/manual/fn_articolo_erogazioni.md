## 📘 Documentazione Concettuale – Funzione `vendite.fn_articolo_erogazioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — tipologia di listino, natura di vendita, composito, unità di misura
> * [config.listini_tipologie_erogazioni](/dbzero/config/tabelle/listini_tipologie_erogazioni) — le combinazioni ammesse da una tipologia
> * [config.nature_vendita_erogazioni](/dbzero/config/tabelle/nature_vendita_erogazioni) — quelle ammesse da una natura
> * [catalogo.unita_misura](/dbzero/catalogo/tabelle/unita_misura) — quali unità si contano dal calendario
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_default_erogazione_da_articolo](/dbzero/script/funzioni/trgfn_righe_default_erogazione_da_articolo) — la riga eredita la combinazione
> * [script.fn_check_riga_erogazione](/dbzero/script/funzioni/fn_check_riga_erogazione) — il guard rifiuta quelle fuori dal perimetro
> * [vendite.fn_documento_riga_erogazioni](/dbzero/vendite/funzioni/fn_documento_riga_erogazioni) — la lettura del form
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — le righe del contratto e il canone
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — le righe dell'offerta

---

### 🎯 Scopo Principale

Dice come si può erogare un articolo su una riga di contratto o di offerta: le combinazioni ammesse di erogazione e fonte della
quantità, qual è quella di partenza, e in che ordine si propongono.

L'**erogazione** è come si addebita la riga, per esempio a canone o a consumo. La **fonte** è da dove viene la sua quantità: la scrive
l'operatore (fissa), la conta il sistema dal calendario (durata), e così via.

---

### ⭐ Una sede per tre domande

La stessa risposta la leggono l'eredità, che riempie la riga quando l'operatore non sceglie; il guard, che rifiuta una combinazione fuori
perimetro; e il form, che mostra le scelte. Così il form preseleziona ciò che il database scriverebbe e propone solo ciò che il
database accetterebbe: non possono dissentire, perché leggono le stesse righe.

---

### Vince la tipologia, altrimenti decide la natura

* L'articolo ha una **tipologia di listino**: valgono le combinazioni di quella tipologia.
* Non ce l'ha: valgono quelle della sua **natura di vendita**, che c'è sempre.

Le due non si sommano. Il risultato dice da quale delle due viene ogni combinazione.

---

### Un kit si vende in pezzi

Su un articolo composito restano solo le combinazioni a quantità **fissa**. I componenti si calcolano dalla quantità della riga: un
kit senza quantità nascerebbe senza componenti e con prezzo zero.

Se la combinazione di partenza non era fissa, lo diventa la prima fissa nell'ordine. Un composito la cui tipologia è solo a consumo non ha
**nessuna** combinazione, e non si può mettere su una riga.

---

### La durata vale solo dove il tempo si conta

La fonte «durata» entra solo se l'unità di misura dell'articolo si conta dal calendario, come il giorno o il mese. Un articolo a pezzi o a
ore non la vede: né nel form, né nell'eredità, e il guard la rifiuta.

⭐ Dove c'è, per il canone viene prima della fissa, e se la combinazione di partenza è un canone lo diventa lei. Un noleggio a 30 euro al
giorno: i giorni li conta il sistema, non l'operatore.

---

### L'ordine conta

Prima la combinazione di partenza, poi per erogazione, poi per fonte. Chi deve sceglierne una sola prende la prima che gli serve. Per
questo la prima fonte che il form propone per un'erogazione è quella che il database scriverebbe.

---

### La lettura del form guarda anche il documento

Il form non chiama questa funzione da sola ma
[vendite.fn_documento_riga_erogazioni](/dbzero/vendite/funzioni/fn_documento_riga_erogazioni), che riceve anche il documento: un
contratto o un'offerta. Restituisce le stesse combinazioni nello stesso ordine, oppure **nessuna** quando l'articolo ha una tipologia che la
utility del documento non prevede: per quell'articolo nessuna scelta sarebbe accettata.

---

### ⚠️ Zero righe ha più di un significato

Da questa funzione nessuna riga vuol dire che l'articolo non c'è, oppure che non ha nessuna combinazione. Dalla lettura del form può voler
dire anche che la tipologia è fuori dalla utility, o che il documento non si vede. Il motivo, in parole, lo danno le verifiche
della riga.

---

### ⛔ Anticipati o normali non lo dice l'articolo

Quando si genera il canone lo decide la testata del documento, e la riga vuota la segue. Un valore proposto dall'articolo
riempirebbe la riga e la staccherebbe dalla testata.

---

### Test

* `db/pgtap/vendite/test-righe-erogazione-da-articolo-v1.sql` — tipologia e natura, il composito, l'eredità, il guard e la lettura del form.
* `db/pgtap/vendite/test-canone-durata-v1.sql` — la durata: dove c'è, quando è quella di partenza, il kit a giorni.

---

### Note di migrazione

* 2026-10-29 — entra la durata, ed esce la generazione del canone.
* 2026-10-21 — il composito si eroga solo a quantità fissa.
* 2026-10-07 — nasce, al posto delle regole scritte nel programma e nella maschera.

---

{% include-markdown "signature-core.md" %}
