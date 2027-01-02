## 📘 Documentazione Concettuale – Funzione `vendite.fn_contratto_canone_pezzi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — validità, mese di partenza e prezzi bloccati
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — la riga a canone
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — ciò che è già addebitato
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni del listino
>
> Approfondimento funzioni:
>
> * [vendite.fn_canone_periodi](/dbzero/vendite/funzioni/fn_canone_periodi) — il calendario dei periodi
> * [vendite.fn_listino_versione_alla_data](/dbzero/vendite/funzioni/fn_listino_versione_alla_data) — la versione che vale un giorno
> * [vendite.fn_listino_quote_fisse](/dbzero/vendite/funzioni/fn_listino_quote_fisse) — le quote fisse di una versione
> * [script.fn_segment_key](/dbzero/script/funzioni/fn_segment_key) — la chiave di ogni pezzo
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — la chiama per ogni fonte, e mette i prezzi
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il canone e il listino che cambia, per chi non sviluppa

---

### 🎯 Scopo Principale

I pezzi di canone che **una** fonte di un contratto deve ancora addebitare a un certo giro. Non scrive niente e non dà prezzi: dice quali periodi, con quale versione di listino e con quale periodicità.

La fonte è una riga a canone del contratto oppure, se la riga non è indicata, una quota fissa del listino, che ogni contratto di quel listino paga senza una riga sua.

---

### ⭐ Si cammina dall'inizio, un periodo alla volta

Il cammino parte dal primo giorno del contratto, non dall'ultimo addebito. I tratti già addebitati si saltano, e si riparte dal giorno dopo. Così:

* un **buco** fra due periodi addebitati si vede, e torna a uscire;
* un giro **saltato** non perde niente;
* un giro **rifatto** non ripete niente.

Conta come addebitata un'attività di commessa di quella fonte, positiva e non annullata; gli storni non contano. Annullare l'attività di un periodo lo rimette quindi fra i dovuti.

Con il canone normale un periodo esce solo quando è finito; con quello anticipato appena comincia.

---

### Ogni periodo legge il listino al suo primo giorno

La versione di listino, la presenza della quota e la sua periodicità sono quelle del giorno in cui il pezzo comincia. Di conseguenza:

| Nel listino | Che cosa succede |
| --- | --- |
| cambia la versione a metà periodo | il periodo cominciato finisce com'era |
| cambia la periodicità | la nuova parte dal giorno dopo l'ultimo periodo |
| entra una quota nuova | si comincia dal primo periodo di calendario che inizia con la versione nuova, non da metà |
| esce una quota | smette, e **non** è uno scarto |

Il pezzo del nuovo anno, quando un periodo scavalca il 31 dicembre, guarda la versione del suo primo giorno come ogni altro.

A prezzi bloccati la versione è una sola per tutta la durata. Una riga che porta il suo prezzo, o un contratto senza listino, le versioni non le guarda.

---

### Quando un tratto non si può addebitare

Invece di un pezzo esce una riga col motivo, senza frazione e senza chiave:

* `LISTINO_MANCANTE` — quel giorno il listino non ha una versione in vigore. La riga copre tutto il tratto scoperto, fino alla vigilia della versione successiva, o senza fine se non ce n'è.
* `SENZA_PERIODICITA` — la quota fissa di quella versione non dice ogni quanto si paga.
* `DURATA_SENZA_CALENDARIO` — la quota si misura a durata, ma la sua unità non si conta dal calendario.

⭐ **Il tratto resta scoperto, non si perde**: al primo giro in cui il listino lo copre, anche a ritroso, si addebita.

Una quota fissa che non si è mai vista in nessuna versione non genera lo scarto del listino mancante, perché non la si aspettava. Se il vuoto è all'inizio, decide la versione più vicina.

---

### La chiave del pezzo

Ogni pezzo ha una chiave che lo riconosce in commessa: il contratto, la fonte e il giorno d'inizio. Per la quota fissa la fonte è **l'articolo**, non la riga di listino: una versione nuova cambia la riga, ma la
quota è la stessa, e non si deve addebitare due volte.

---

### Che cosa non dice

Un contratto che chi chiama non vede, una riga di un altro contratto, o una quota fissa chiesta a un contratto senza listino danno un elenco vuoto, senza errore.

---

### Test

* `db/pgtap/vendite/test-contratto-segue-listino-v1.sql` — quote che entrano e che escono, periodicità che cambia, vuoti di listino, pezzi a cavallo dell'anno.
* `db/pgtap/vendite/test-push-contratto-canoni-v1.sql` — il cammino sui periodi già addebitati.
* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — una versione sola per tutta la durata.

---

### Note di migrazione

* 2026-12-17 — nasce quando il contratto comincia a seguire il listino: prima si ripartiva dall'ultimo addebito, e un buco in mezzo non si vedeva (brief-db-listino-versione-chiusa-dalle-date).

---

{% include-markdown "signature-core.md" %}
