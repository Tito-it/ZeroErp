## 📘 Documentazione Concettuale – Vista `vendite.vw_fattura_righe_esposte`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — il dettaglio da cui deriva
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — il livello sotto la riga
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta, dove si decide come esporre un componente
>
> Approfondimento viste:
>
> * [vendite.vw_fattura_righe_lista](/dbzero/vendite/views/vw_fattura_righe_lista) — la stessa rappresentazione come lista
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_consuma_plafond_titolo_iva_righe](/dbzero/anagrafiche/funzioni/fn_consuma_plafond_titolo_iva_righe) — decide come una riga si spezza per il plafond
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «La riga di fattura: aggregazione, importo, esposizione»

---

### 🎯 Scopo Principale

Dà le righe di una fattura **come il documento va rappresentato**: i kit raccolti sotto la loro testa, le righe spezzate dal plafond una accanto
all'altra.

`vendite.fatture_righe` resta il **dettaglio**, con tutti i componenti; questa vista ne dà la **sintesi**. Non esiste un secondo dato da tenere
allineato.

---

### ⛔ È per ogni uscita, non «la vista di stampa»

PDF, fattura elettronica e portale leggono da qui, mai dalle righe. Se il PDF mostrasse il kit raggruppato e un altro canale i componenti, avremmo due
uscite dello stesso documento che raccontano dettagli diversi: totali uguali, quindi niente di irregolare, ma una divergenza che nessuno ha
deciso.

---

### ⭐ Perché una vista e non una tabella

Una tabella porterebbe tre domande: quando si genera, che cosa succede se la stampa si rilancia, che cosa se qualcuno tocca le righe dopo. Con la
vista spariscono tutte.

---

### Come si espone un kit

Una riga che non è di kit passa così com'è. Per un kit esce **una testa**, che non è una riga della tabella ma si compone dai pezzi, e sotto i
componenti secondo il loro modo:

| Modo del componente | Che cosa si vede | Dove sta il suo valore |
| --- | --- | --- |
| `NASCOSTO` | niente | nella testa |
| `DESCRITTIVO` | una riga **senza prezzo né importo** | nella testa |
| `VALORIZZATO` | una riga **con quantità, prezzo, sconto e importo suoi** | sulla sua riga, **fuori** dalla testa |

Il modo è quello congelato sulla riga di fattura, copiato dalla distinta.

⭐ **Un componente resta sempre legato al suo kit**, anche valorizzato: mai una riga sciolta, come se fosse stato venduto da solo.

**Il kit tutto valorizzato** tiene la testa come **intestazione**, con importo e prezzo vuoti. Non zero: zero direbbe «omaggio».

⭐ **Il totale del documento non cambia al variare dell'esposizione**: ogni componente conta nella testa o sulla sua riga, mai in tutte e due, mai in
nessuna.

---

### Che cosa dice la testa del kit

* **L'importo** è la somma dei componenti non valorizzati; vuoto se non ce ne sono.
* **Il prezzo unitario** è importo diviso quantità: è il prezzo *implicito* della riga mostrata, non una lettura dal catalogo, che può essere
  cambiato dopo l'emissione.
* **Quantità e unità** sono quelle della **riga del kit sul documento**, congelate su ogni componente. Valgono se tutti i componenti dicono lo stesso
  numero di kit, valorizzati compresi. Se non lo dicono, come in una nota di credito che rende un componente solo, quantità e prezzo sono vuoti:
  il kit lì non ha una quantità, e il caso **non si rifiuta**.
* **Il numero di riga** è quello del primo componente.
* **Il nome** è quello del primo componente che ne porta uno. Può cambiare da un componente all'altro, e la testa resta **una**.

⚠️ I componenti si contano per articolo, sommando le righe dello stesso. Per questo una riga di kit ha sempre un articolo: due componenti senza
cadrebbero nello stesso gruppo, e la quantità del kit raddoppierebbe senza un errore.

---

### Quando lo stesso kit ha due teste

La testa è una per fattura, istanza di kit, articolo del kit, **IVA**, billing account destinatario e **periodo**.

* **Due aliquote**: una testa sola non potrebbe rappresentarle, e falserebbe il riepilogo IVA.
* **Due periodi**: lo stesso kit fatturato su due mesi dà due righe, come un articolo normale.

⛔ **Il nome non divide la testa.** I componenti si agganciano per fattura, kit, IVA, destinatario e periodo: una colonna che dividesse la testa senza
stare anche in quell'aggancio metterebbe ogni componente sotto due teste, con l'importo ripetuto. L'articolo del kit fa eccezione senza danno,
perché un'istanza di kit ha un articolo solo.

---

### La riga spezzata dal plafond

Quando il plafond di una dichiarazione d'intento copre solo una parte di una riga, quella riga diventa **due righe di fattura**: la fattura
elettronica ammette una sola aliquota e una sola natura per linea.

Qui escono **entrambe, ognuna col proprio importo**, allo **stesso livello** e con lo **stesso ordinamento**, quello della capofila. La seconda si
riconosce dal tipo `PARTE_PLAFOND`.

⛔ **Non è il trattamento del kit.** Il kit *somma* le sue righe in una sola: farlo qui cancellerebbe la ragione per cui la riga si è spezzata. E la parte
non scende di livello: non è un componente, è la stessa riga divisa in due.

⭐ L'ordinamento condiviso tiene le due parti **adiacenti** anche quando fra loro finisce un'altra riga dello stesso articolo a prezzo diverso. Senza,
si leggerebbero due righe con quantità strane in punti diversi del documento, e niente direbbe che vengono dalla stessa origine. Il numero di riga
resta quello di ognuna.

**Un kit spezzato dal plafond** si divide come un'unità sola: ogni componente con la stessa frazione. Le due metà, con IVA diverse, escono come due
teste, ciascuna con la sua quantità di kit. ⚠️ Lì le due parti non si vedono come una sola origine.

---

### Come si legge

* **L'ordine** è ordinamento, livello, numero di riga. L'ordinamento è il numero del capogruppo: tiene i componenti con la loro testa e le parti con la
  loro capofila.
* **Il livello** è 1 per i componenti di un kit, 0 per tutto il resto.
* **La testa di un kit non ha un id di riga**, perché non esiste come riga.
* **Il periodo si stampa quando `ha_periodo` è vero.** È la regola unica per ogni uscita: una riga puntuale non stampa nulla.
* **`kit_riga_nr`** dice a quale testa appartiene una riga. Oggi coincide con l'ordinamento, ma l'ordinamento è un ordine, non un riferimento: è il
  legame che un tracciato a linee piatte dovrà dichiarare.

⚠️ **Chi somma gli importi somma tutte le righe che ne hanno uno**, a qualunque livello: un componente valorizzato ha il suo. Il vuoto vuol dire
«questa riga non porta importo», e una somma lo ignora.

---

### ⚠️ Che cosa oggi non copre

* **L'aliquota congelata sulla riga non esce.** La vista dà codice IVA e natura, non la percentuale applicata: chi la mostra la prende dal catalogo di
  oggi (FA-2).

---

### Test

* `db/pgtap/vendite/test-vw-fattura-righe-esposte-tre-modi-v1.sql` — i tre modi, il kit tutto valorizzato, il totale che non cambia.
* `db/pgtap/vendite/test-fatture-righe-kit-qta-periodo-v1.sql` — quantità del kit, due periodi, componenti discordanti.
* `db/pgtap/vendite/test-fatture-righe-capofila-v1.sql` — la riga spezzata.

---

### Note di migrazione

* 2026-07-28 — nasce la vista (brief-fix-importi-riga-fattura-zero).
* 2026-08-31 — arriva la riga spezzata dal plafond.
* 2026-09-28 — il raggruppamento dei kit si calcola sulla sola fattura chiesta; prima si calcolava su tutte a ogni lettura
  (brief-db-liste-righe-documento).
* 2026-10-01 — i modi di esposizione diventano tre: prima un componente era esposto o no, e il livello 1 voleva dire «senza importo».
* 2026-10-02 — quantità e unità del kit vengono dalla riga del documento; prima erano la media e il massimo dei componenti. Il periodo divide le teste.
* 2026-12-10 — il nome del kit esce dal raggruppamento.

---

{% include-markdown "signature-core.md" %}
