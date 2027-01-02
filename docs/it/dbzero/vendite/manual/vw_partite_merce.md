## 📘 Documentazione Concettuale – Vista `vendite.vw_partite_merce`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga di bolla, che è la partita
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — la riga d'ordine da cui la merce parte
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la merce tornata
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — la merce resa e rispedita
>
> Approfondimento viste:
>
> * [vendite.vw_af_merce_per_riga](/dbzero/vendite/views/vw_af_merce_per_riga) — quanto è entrato nella corsia della fatturazione
> * [vendite.vw_resi_righe_effettive](/dbzero/vendite/views/vw_resi_righe_effettive) — i resi che contano
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — le partite che chiedono un accredito
> * [vendite.vw_situazione_merce_ordine](/dbzero/vendite/views/vw_situazione_merce_ordine) — la stessa merce, per riga d'ordine
>
> Approfondimento funzioni:
>
> * [vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce) — lo stesso conto, per i documenti chiesti
> * [vendite.fn_ddt_push_diagnosi](/dbzero/vendite/funzioni/fn_ddt_push_diagnosi) — quanta merce di una riga va ancora in commessa

---

### 🎯 Scopo Principale

Il conto della merce: per ogni riga di merce uscita con una bolla dice quanta ne è andata al cliente, quanta è tornata, quanta è stata
fatturata, e che cosa resta da fare.

**Una partita è una riga di bolla**, che dietro ci sia un ordine oppure no.

---

### Il conto sta nella funzione

La vista è `vendite.fn_partite_merce` senza filtro. Chi vuole le partite di una bolla o di un ordine chiama la funzione con quel documento, e
paga solo quello che serve; la vista le calcola tutte. È quello che fa l'applicazione nel pannello «Situazione merce», e che fanno la
diagnosi dell'invio a commessa, la situazione per riga d'ordine e la coda degli accrediti. Oggi la vista la leggono solo i test.

---

### ⭐ Perché la partita è la riga di bolla, e non quella d'ordine

La riga di bolla c'è sempre quando la merce si muove; la riga d'ordine no. Un conto tenuto sull'ordine non mette a zero la merce senza
ordine: non la vede affatto. Resterebbero fuori le righe aggiunte a mano, le bolle senza ordine e i kit, e un reso su quella merce,
dopo la fattura, non darebbe nessun accredito.

La riga d'ordine è una delle possibili **origini** della partita. Lo dice `origine`:

| `origine` | Quando |
| --- | --- |
| `ORDINE_VENDITA` | la riga evade una riga d'ordine |
| `MULTIPLA` | ne evade più di una: la partita esce sotto l'ordine della riga più piccola |
| `NESSUNA` | è una riga aggiunta a mano, o la bolla non ha un ordine |

---

### Le grandezze

| Colonna | Che cosa dice |
| --- | --- |
| `consegnato` | quanta merce conta su questa partita |
| `reso` | quanta ne è tornata |
| `tenuti` | quanta ne ha il cliente: consegnato meno reso |
| `in_riconsegna` | quanta di quella tornata è già su una bolla di riconsegna non ancora partita |
| `fatturato_merce` | quanta ne è stata fatturata come bolla |
| `fatturato_da_ordine` | quanta ne è stata fatturata come ordine, e attribuita a questa bolla |
| `rettificato` | quanto una nota di credito ha tolto: negativo, o zero |
| `fatturato` | la somma dei tre |
| `differenza` | il saldo: tenuti meno fatturato |
| `riconsegna_quota_nuova` | i pezzi accreditati che sono passati da una partita vecchia a questa |

⚠️ **`consegnato` è la base del conto, non la quantità fisica.** Su una riga di riconsegna è zero finché non c'è una nota di credito. La
quantità fisica è quella della riga di bolla.

---

### `stato`: la traduzione, fatta una volta sola

| `stato` | Significa |
| --- | --- |
| `PAREGGIATA` | non c'è niente da fare |
| `DA_FATTURARE` | c'è merce consegnata e non ancora fatturata |
| `DA_ACCREDITARE` | è stato fatturato più di quanto il cliente tenga |
| `NON_FATTURABILE` | questa merce non si fattura, e non per dimenticanza |
| `NON_MISURABILE` | il conto non si riesce a fare |
| `RICONSEGNA` | questa merce ha un conto, ma sta sulla partita da cui è tornata |

Un saldo negativo mostrato com'è sembra un guasto. ⛔ Chi legge la vista non ritraduce il segno per conto suo: due traduzioni, una nel pannello
dell'ordine e una in quello della bolla, prima o poi dicono due cose diverse dello stesso numero.

---

### ⚠️ Una `differenza` vuota non è zero

Vuota vuol dire «il conto non si applica», ed è diverso da «il conto torna». Succede quando:

* la causale della bolla non è fatturabile **e** niente è stato fatturato: conto visione, campionatura, trasferimento. Uno zero, o i pezzi
  consegnati, farebbero dire allo schermo che c'è merce da fatturare;
* il kit non è misurabile;
* la riga è una riconsegna, e il suo conto sta altrove.

La causale da sola non spegne il conto. Merce partita in conto visione può essere stata fatturata dal suo ordine: la causale dice che cosa ci si
aspetta dal viaggio, non se la merce è stata fatturata. Se un fatturato c'è, il conto si applica.

---

### La merce in bozza non è merce uscita

Una partita nasce quando la bolla ha fatto partire la merce: uscita dalla bozza e non annullata. Prima la merce è ancora in magazzino, e contarla
direbbe che il cliente ce l'ha.

Lo stesso vale per la riconsegna. Il cliente rende tre pezzi su cinque e qualcuno prepara la bolla per rispedirglieli, senza emetterla:

```text
in mano al cliente .......  2
in riconsegna ............  3     ← tornati, già preparati, non ancora partiti
```

Senza `in_riconsegna` quei tre non si vedrebbero da nessuna parte: non sono dal cliente, e la coda delle riconsegne li considera già sistemati.

---

### ⭐ La riconsegna non si fattura due volte

Quando la bolla di riconsegna parte, i pezzi tornano nel consegnato della partita **d'origine**. La riga nuova resta visibile, con `e_riconsegna`
acceso e stato `RICONSEGNA`, ma non ha un conto suo: quei pezzi sono già stati consegnati e contati una volta, e una seconda partita li farebbe
fatturare due volte.

C'è un'eccezione, ed è la nota di credito. I pezzi **accreditati** sono usciti dal fatturato: se si rispediscono, contano sulla bolla nuova, e si
fatturano. Quelli non accreditati restano sulla vecchia.

| | consegnato | reso | tenuti | fatturato | esito |
| --- | --- | --- | --- | --- | --- |
| la bolla d'origine | 10 | 3 | 7 | 7 | a posto |
| la bolla di riconsegna, con i tre pezzi accreditati | 3 | 0 | 3 | 0 | 3 da fatturare |

Con più riconsegne della stessa origine, la quota accreditata va alle più vecchie, e mai oltre ciò che ognuna ha rispedito. Senza nota di credito la
regola non fa niente. La somma dei consegnati non cambia: i pezzi si spostano, non si moltiplicano.

---

### Come si attribuisce il fatturato dell'ordine

Quando si fattura l'ordine alla conferma, le bolle non ci sono ancora. Quel fatturato si versa nelle bolle di quella riga d'ordine, **dalla più
vecchia, fino a capienza**. Ciò che avanza è fatturato in anticipo: si legge nella situazione per riga d'ordine, non qui.

⚠️ **La capienza è il consegnato, non i tenuti.** Se fosse i tenuti, un reso libererebbe spazio, l'accredito verrebbe riassorbito da un'altra bolla e la
coda degli accrediti resterebbe vuota.

⚠️ **La rettifica sta sempre sulla bolla**, anche quando a fatturare è stato l'ordine. Messa nel serbatoio dell'ordine abbasserebbe l'ultima bolla, non
quella da cui la merce è tornata: il totale tornerebbe, la ripartizione no.

---

### `sospetto_duplicato_ordine`: un avviso, non un divieto

Si accende su una riga quando sono vere tre cose: la riga non evade nessun ordine, la bolla ha altre righe che ne evadono uno, e l'articolo è già
fra quelli di quell'ordine. Un operatore non la distingue da una svista.

Non si vieta perché il caso giusto esiste ed è comune: un ricambio, una sostituzione, qualche pezzo in più dello stesso codice. Vietarlo
farebbe viaggiare due bolle per una spedizione sola.

---

### ⚠️ Il fatturato di chi non vede la commessa

La merce e il fatturato passano da due controlli di visibilità diversi. Chi vedesse la bolla e non la sua commessa leggerebbe fatturato zero,
**con `misurabile` vero**: la vista non distingue «non fatturato» da «non lo vedi». `misurabile` parla solo dei kit. Oggi bolla e commessa stanno
nello stesso perimetro, perché un cliente ha una sola azienda che emette.

---

### Che cosa è, e che cosa non è

* L'universo sono le righe attive delle bolle partite. Gli **oneri** della bolla (trasporto, spese) non sono merce e non hanno una partita.
* I resi si agganciano alla riga di bolla, che c'è sempre, non alla riga d'ordine, che può mancare.
* È calcolata a ogni lettura: nessun numero memorizzato da tenere allineato.
* Gira con i permessi di chi interroga. ⚠️ Chi la ricrea deve ridichiararlo (`security_invoker`): il testo della vista non lo mostra, e si
  perderebbe in silenzio. Le colonne sono scritte per nome, e `consegnato` ridichiara la sua precisione, che una funzione non porta con sé.

---

### Test

* `db/pgtap/vendite/test-vw-partite-merce-v1.sql` — la merce senza ordine, il reso, la bozza, la causale non fatturabile, la capienza, il sospetto.
* `db/pgtap/vendite/test-vw-partite-merce-riconsegna-dopo-nc-v1.sql` — la riconsegna prima e dopo la nota di credito.
* `db/pgtap/vendite/test-fn-partite-merce-chiusura-v1.sql` — la lettura per documento.
* `db/pgtap/rls/test-rls-viste-security-invoker.sql` — la vista gira con i permessi di chi legge.

---

### Note di migrazione

* 2026-08-17 — la partita passa dalla riga d'ordine alla riga di bolla (brief-design-partita-merce-generalizzata).
* 2026-08-18 — il conto conosce la nota di credito: `rettificato` e `riconsegna_quota_nuova` (brief-design-note-credito-resi).
* 2026-09-21 — il conto passa alla funzione, e la vista ne è la proiezione (brief-db-partita-merce-per-documento).
* 2026-09-22 — si ritira `vw_contatore_merce`, il conto per riga d'ordine di prima.
* 2026-10-20 — `origine` dice `ORDINE_VENDITA`, il codice della sorgente; prima `ORDINE` (brief-db-grammatica-unica-documenti).
* 2026-11-03 — gli oneri della bolla restano fuori (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
