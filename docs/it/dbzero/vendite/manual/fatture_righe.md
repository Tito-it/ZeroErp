## 📘 Documentazione Concettuale – Tabella `vendite.fatture_righe`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività aggregate nella riga
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — dove si calcola l'imposta
> * [vendite.fatture_atti](/dbzero/vendite/tabelle/fatture_atti) — il blocco dell'atto (CIG, CUP, commessa)
> * [config.iva](/dbzero/config/tabelle/iva) — il codice IVA
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento d'origine: la riga di fattura è la riga del tipo `FATTURA`
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo
> * [catalogo.unita_misura](/dbzero/catalogo/tabelle/unita_misura) — l'unità di misura
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account destinatario
>
> Approfondimento viste:
>
> * [vendite.vw_fattura_righe_esposte](/dbzero/vendite/views/vw_fattura_righe_esposte) — il documento come va rappresentato
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fatture_righe_importo](/dbzero/vendite/funzioni/trgfn_fatture_righe_importo) — calcola l'importo
> * [vendite.trgfn_fatture_righe_guard_normalize](/dbzero/vendite/funzioni/trgfn_fatture_righe_guard_normalize) — deriva il trattamento IVA
> * [vendite.trgfn_fatture_righe_guard_riga_capofila](/dbzero/vendite/funzioni/trgfn_fatture_righe_guard_riga_capofila) — niente catene fra le parti di una riga spezzata
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — ferma le righe di una fattura congelata
> * [vendite.fn_fattura_origini](/dbzero/vendite/funzioni/fn_fattura_origini) — i documenti a monte, letti dalla catena delle attività
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — come nasce la riga: aggregazione, importo, esposizione
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza, di cui la riga di fattura è solo bersaglio

---

### 🎯 Scopo Principale

Le **righe economiche** di una fattura: descrizione, articolo (facoltativo), unità di misura, quantità, prezzo, sconto,
trattamento IVA e imponibile, congelati col documento.

Una riga è il **dettaglio** della fattura e aggrega una o più **attività fatturabili**, che la citano in
`attivita_fatturabili.fattura_riga_id`. Può essere destinata a un billing account diverso da quello della testata.

⚠️ Chi legge questa pagina la usa come specifica: descrive **che cosa il database fa**, non che cosa potrebbe fare.

---

### Come nasce una riga, e che cosa le succede dopo

1. **La scrive il backend**, non il database, in un passo della pipeline. Aggrega le attività del lotto e produce **una riga per
   gruppo**. Un gruppo ha lo stesso articolo, billing account destinatario, unità di misura, **prezzo unitario**, IVA, periodo,
   contratto, regola di arrotondamento della quantità e, se è un pezzo di kit, la stessa istanza di kit. Una rettifica sta nella
   riga che rettifica la sua stessa riga. ⚠️ Non esiste una funzione SQL gemella.
2. **Il database calcola l'importo e deriva il trattamento IVA**, a ogni scrittura.
3. **Le righe alimentano i riepiloghi IVA**, e da lì i totali della testata.
4. **Il congelamento le ferma.** Da quando lo stato del documento ha `config.stati_doc_fiscale.congela_fiscale`, una riga non si
   inserisce, non si modifica e non si cancella (`E_FATTURA_RIGA_CONGELATA`). La soglia è un dato, non una lista di stati scritta
   nel guard.

La posizione (`riga_nr`) è univoca nella fattura, e la cambia solo il database: nello spostamento di una riga e nella
rinumerazione dopo una cancellazione.

---

### ⛔ Il trattamento IVA non si scrive a mano

Chi scrive la riga dice il **codice IVA** (`iva_id`). Gli altri quattro campi li mette il trigger
`vendite.trgfn_fatture_righe_guard_normalize`, a **ogni** scrittura, e un valore passato dall'esterno viene sovrascritto:

| Campo | Da dove viene |
| --- | --- |
| `iva_natura` | dal codice IVA |
| `aliquota_iva` | dal codice IVA, con l'eventuale eccezione per lo stato dell'emittente |
| `esigibilita` (`I` immediata, `D` differita, `S` scissione) | dalla scissione del cliente, dal **regime dell'emittente** (IVA per cassa), dalla partita IVA del cliente e dal codice IVA |
| `split_payment` | dalla scissione del cliente |

⚠️ **Nemmeno una differita scelta di proposito sopravvive.** Con l'IVA per cassa anche la `D` è dedotta, e una colonna non sa dire chi
l'ha scritta: esigibilità e scissione si riscrivono sempre, insieme. Vuote tutte e due vogliono dire «non determinato»: il
cliente non si risolve.

---

### ⭐ L'aliquota si legge dalla riga, non dal catalogo

⛔ Chi vuole la percentuale di una riga legge `aliquota_iva`, e non la ricalcola dal codice IVA: il catalogo dà il valore **di
oggi**, e su un documento congelato è la risposta sbagliata.

La regola in una frase: **lo snapshot diventa una fotografia quando il documento smette di essere scritto**, non perché qualcuno
smette di leggerlo. Finché il documento è vivo il trigger riallinea la colonna a ogni scrittura; una volta congelato, quella
colonna è ciò che il documento porta con sé.

⚠️ Vuota vuol dire una di due cose: la riga non ha un codice IVA, oppure è anteriore allo snapshot. Le righe già congelate quando la
colonna è nata non si sono riempite, perché scrivere su uno snapshot fiscale è ciò che il congelamento impedisce: per loro
l'aliquota sta sul riepilogo, se ce l'ha.

---

### La riga non ha imposta né totale

L'imposta di riga non esiste nel regime italiano: l'IVA si liquida per aliquota, in `vendite.fatture_riepiloghi_iva`. La
**somma delle righe** dà l'imponibile; imposta e totale si leggono dai riepiloghi, l'unica fonte corretta.

⚠️ `totale_riga` è un nome vivo **altrove**: è la colonna calcolata (imponibile più imposta) delle viste di riepilogo IVA di ordini,
DDT e preventivi. È un'omonimia.

---

### L'importo lo calcola il database

```text
imponibile_riga = quantità × prezzo unitario × (1 − sconto ÷ 100), a 2 decimali col metodo HALF_UP
```

⛔ **`imponibile_riga` non si valorizza**: un valore passato dall'esterno viene sovrascritto in silenzio. Se scrivendo codice o una
fixture serve fornirlo per far tornare un conto, il calcolo si è rotto: è il segnale, non la soluzione.

Le regole che tengono in piedi il calcolo, e che cosa succede se saltano:

| Regola | Chi la tiene | Se salta |
| --- | --- | --- |
| L'importo lo calcola il database, mai chi scrive la riga | il trigger dell'importo | importi arbitrari dall'esterno |
| L'arrotondamento avviene **una sola volta**, sul risultato | la formula: arrotonda il totale, mai gli addendi | scarti da doppio arrotondamento |
| La riga è **sempre ai centesimi**: nessuna configurazione la cambia | il trigger dell'importo | i centesimi tolti escono dall'imponibile, e nessun riporto li vede |
| La somma delle quantità aggregate è **esatta** | la quantità ha sei decimali, come gli addendi | perdita di precisione a monte dell'importo |
| Oltre la soglia del congelamento non si tocca nulla | il guard di congelamento | una fattura emessa cambia valore |

⚠️ **La regola di arrotondamento della quantità non si applica mai alla quantità aggregata** di una riga: è della **singola
attività**, a monte. Arrotondare la somma perderebbe precisione dove nessuno la cerca. Oggi non la applica nessuno
([vendite.articolo_regole_fatturazione](/dbzero/vendite/tabelle/articolo_regole_fatturazione)).

⚠️ **Non è l'arrotondamento del totale a pagare**, che segue la configurazione di emittente e utility e ha un saldo riportato fra
documenti (`vendite.fn_ricalcola_totali_fattura`). Quella di riga è fissa.

Con le righe al centesimo, l'arrotondamento dei riepiloghi IVA risulta zero: è la conseguenza attesa, non un difetto.

---

### Quantità e prezzi negativi sono ammessi

La tabella non vincola il segno di quantità e prezzo, ed è una scelta. Nelle utilities e nei servizi a consumo una riga può essere
negativa: conguagli su stime precedenti, restituzioni e accrediti, rettifiche di acconti, bilanciamenti fra letture reali e
stimate. Il segno negativo fa parte del modello economico e non tocca la correttezza fiscale della riga.

---

### Il periodo di competenza lo dice chi scrive la riga

Le due date sono obbligatorie e **senza default**, e la fine non precede l'inizio. Il periodo entra nel raggruppamento della
generazione.

* **Date diverse**: è un periodo (utilities, canoni), e la rappresentazione lo stampa.
* **Date uguali**: è una riga puntuale. Se raggruppa più attività di date diverse porta **la più recente**, mai la prima e
  l'ultima, che si stamperebbero come un periodo inesistente.

---

### Da dove viene una riga: dalla catena, non da una colonna sua

La riga di fattura **non ha una provenienza propria**: aggrega più attività fatturabili, ognuna con la sua origine, e una
provenienza sola non esiste per costruzione. L'origine si legge risalendo: dalla riga alle attività che la citano, da ciascuna
alla sua riga di commessa, e da lì al documento e alla riga da cui la riga di commessa nasce. È la strada di
`vendite.fn_fattura_origini`.

⚠️ La riga di fattura resta invece **bersaglio** di una provenienza: un altro documento può nascere da lei, e finché lo cita la riga
non si cancella (il lato «in uscita» del modello).

---

### Il riferimento all'atto

`fattura_atto_id` è il blocco di `vendite.fatture_atti` da cui la riga prende CIG, CUP e commessa. È vuoto sulle righe che non
nascono da un contratto.

⚠️ Il database garantisce che il blocco sia **della stessa fattura**: una riga agganciata all'atto di un altro documento non darebbe
nessun errore, farebbe solo sparire il CIG dalla fattura giusta.

---

### Il kit sta in fattura coi suoi componenti

Un articolo composto (kit) **non arriva in fattura come riga unica**: in commessa entrano **solo i componenti**, mai il padre. È il
modello unificato dei componenti, ed è voluto. Qui ci sono **sempre tutte le righe componente**, con articolo, quantità e prezzo
propri: è il dettaglio. Il raggruppamento per chi legge è una rappresentazione, e la dà `vendite.vw_fattura_righe_esposte`.

| Colonna | Significato |
| --- | --- |
| `kit_key` | l'identità dell'**istanza** di kit, non l'articolo padre: lo stesso kit può comparire due volte sulla stessa fattura, da righe d'origine diverse |
| `kit_esposizione` | come si espone **quel** componente, copiato dalla distinta |
| `kit_articolo_padre_id`, `kit_descrizione_padre` | il kit, congelato per stamparlo senza risalire a monte |
| `kit_qta` | quanti kit rappresenta la riga: la somma delle quantità della **riga del kit sul documento**. Non si ricava dividendo per il coefficiente del componente, che può essere zero |
| `kit_uom_id` | l'unità della riga del kit sul documento: in un kit di unità diverse è l'unica che si può stampare |

**I tre modi di esposizione:**

| `kit_esposizione` | In fattura | Nel totale del kit |
| --- | --- | --- |
| `NASCOSTO` | il componente non compare | **sì** |
| `DESCRITTIVO` | riga sotto il kit, senza prezzo né importo | **sì** |
| `VALORIZZATO` | riga sotto il kit con quantità, prezzo e importo suoi | **no**: il suo importo è sulla sua riga |

Il componente resta **sempre legato al suo kit**, anche valorizzato: non diventa mai una riga sciolta. La riga del kit porta la
somma dei componenti nascosti e descrittivi; se sono tutti valorizzati resta come intestazione **senza importo** (vuoto, non zero).
Il totale del documento non cambia al variare dell'esposizione.

⚠️ **L'esposizione scritta sulla distinta è la regola**: non c'è un'altra impostazione di visibilità dei componenti.

**O è una riga di kit per intero, o non lo è.** Un vincolo rifiuta i metadati a metà: una riga così sarebbe indistinguibile da una
normale per la vista di esposizione, e sparirebbe dal raggruppamento senza un segnale. Può mancare solo ciò che manca anche sul
documento, come l'unità di misura.

**Una riga di kit ha sempre l'articolo.** La vista conta i kit componente per componente, cioè per articolo: due componenti senza
articolo cadrebbero nello stesso gruppo e la quantità del kit raddoppierebbe, senza un errore.

**Il congelamento basta da sé.** L'esposizione sta sulla riga, e le righe di una fattura congelata non si toccano: cambiare la
distinta non tocca le fatture emesse. Rigenerare una fattura rilegge invece l'esposizione corrente, e la rappresentazione cambia,
com'è giusto.

---

### Quando una riga si spezza in due

Un cliente che ha una **dichiarazione d'intento** ha diritto a un certo importo di acquisti senza IVA, un «plafond». Può succedere
che una singola riga di fattura sia più grande di quello che resta: una parte è coperta, il resto no.

⛔ **Quella riga non può restare una riga sola.** La fattura elettronica ammette una sola aliquota e una sola natura per linea: due
trattamenti fiscali diversi sullo stesso importo *devono* diventare due linee. Non è una scelta nostra, è il formato.

Le parti restano **righe di fattura collegate fra loro**:

* la prima è la **capofila**, e ha `riga_capofila_id` **vuoto**: è lei stessa la prima parte;
* le successive puntano alla capofila con `riga_capofila_id`.

⭐ **Le attività fatturabili non se ne accorgono**: continuano a puntare alla capofila, e il loro «fatturato» resta acceso da sé.

⚠️ **Chi parte da un'attività per risalire a quanto è stato fatturato deve scendere dalla capofila alle sue parti e sommare.**
Fermarsi alla capofila fa vedere **metà valore, senza nessun errore**: il numero è semplicemente più basso.

**Due regole che il database non lascia violare**, proprio perché saltando non darebbero nessun segnale:

| Regola | Che cosa impedisce |
| --- | --- |
| Una parte punta a una capofila, **mai a un'altra parte**. Vale dai due lati: nemmeno una riga che ha già delle parti può diventare parte di un'altra | una catena di tre righe: chi somma si ferma al primo passaggio e perde il resto |
| Capofila e parti stanno **sulla stessa fattura** | una parte agganciata a un'altra fattura mette in disordine i totali di due documenti insieme |

**A video** le due parti si vedono come **due righe pari e adiacenti**, non una sotto l'altra: la vista di esposizione le tiene
attaccate e marca la seconda con un tipo suo. Le loro quantità possono risultare non tonde, perché la divisione segue l'importo
coperto dal plafond e non un numero di pezzi. È voluto: il plafond è un diritto del cliente, e arrotondarlo per avere un numero più
bello glielo ridurrebbe.

⚠️ **Non si confonde con le righe di un kit.** Un kit è *un articolo composto* venduto insieme; una riga spezzata dal plafond è *lo
stesso articolo* diviso in due per ragioni fiscali. Le colonne del kit non c'entrano: la vista di esposizione **somma** le righe di
un kit in una sola, e farlo qui cancellerebbe la ragione per cui la riga si è spezzata.

---

### ⛔ Il documento per l'esterno non si legge da qui

PDF, fattura elettronica e portale leggono `vendite.vw_fattura_righe_esposte`, mai questa tabella: i kit vanno esposti secondo lo
snapshot, e la vista lo fa. Vale per **ogni** uscita, non solo per la stampa: se il PDF mostrasse il kit raggruppato e l'altro canale
i componenti, avremmo due uscite dello stesso documento con dettagli diversi.

---

### Nessuno storico

La tabella non è nel registro delle tabelle storicizzate: è un dato calcolato.

---

### ⚠️ Che cosa oggi non copre

* **Togliere il codice IVA da una riga.** Natura e aliquota restano quelle di prima: in bozza la riga senza codice mostra
  un'aliquota che non ha più, e il riepilogo la raggruppa sotto la natura vecchia. La fattura così non si emette
  (`E_FATTURA_RIGA_IVA_MANCANTE`), quindi il fatto resta in bozza (FA-7).
* **Lo spostamento di una riga su un'altra fattura.** In modifica il guard di congelamento guarda la fattura **d'arrivo**, non quella
  di partenza, e la colonna `fattura_id` non ha un lucchetto suo (FA-5).

---

### Codici errore

* `E_FATTURA_RIGA_CONGELATA` — la fattura della riga è congelata.
* `E_FATTURA_RIGA_CAPOFILA_INCOERENTE` — la riga formerebbe una catena di parti.
* `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE` — la posizione è stata cambiata a mano.

---

### Test

* `db/pgtap/vendite/test-fatture-righe-importo-e-kit-v1.sql` — l'importo calcolato, e un valore imposto che non sopravvive.
* `db/pgtap/vendite/test-fatture-righe-esigibilita-split.sql` — esigibilità e scissione derivate, mai scelte a mano.
* `db/pgtap/vendite/test-fatture-righe-capofila-v1.sql` — la riga spezzata.
* `db/pgtap/vendite/test-fatture-righe-kit-qta-periodo-v1.sql` — quantità del kit e periodo.
* `db/pgtap/vendite/test-guard-congelamento-fusione-v1.sql` — il congelamento, col messaggio delle righe.

---

### Note di migrazione

* 2026-06-05 — `chk_fatture_righe_sconto_perc` diventa `chk_fatture_righe_sconto`.
* 2026-07-28 — arriva il trigger che calcola `imponibile_riga`: la pagina lo descriveva come
  «opzionale», il backend lo dava per fatto, e fino a quel giorno ogni fattura restava a
  0,00 €; si ritirano `imposta_riga`, `totale_riga`, la funzione SQL gemella
  `vendite.fn_generate_fatture_righe` (ferma dal 2026-02-03) e
  `articolo_regole_fatturazione.visibilita_componenti`, che nessuno applicava
  (brief-fix-importi-riga-fattura-zero, brief-db-ritiro-generatore-righe-fattura-sql).
* 2026-08-29 — arriva `aliquota_iva`, la percentuale congelata; le righe già congelate restano
  vuote.
* 2026-08-30 — il congelamento si legge da `congela_fiscale` e passa alla guardia generica dei
  satelliti della fattura.
* 2026-08-31 — arrivano `riga_capofila_id` (riga spezzata dal plafond) e `fattura_atto_id`.
* 2026-10-01 — il booleano `kit_esposto_in_fattura` diventa `kit_esposizione`, convertito sul
  posto: `false` → `NASCOSTO`, `true` → `DESCRITTIVO`. Esigibilità e scissione si riscrivono sempre:
  prima una `D` scritta a mano sopravviveva.
* 2026-10-02 — arrivano il periodo di competenza (le righe più vecchie portano il giorno della
  migrazione in entrambe le date), `kit_qta`, `kit_uom_id` e `chk_fatture_righe_kit_articolo`.
* 2026-11-08 — la riga di fattura perde la provenienza: si ritirano le colonne
  `sorgente_tipo_id`, `sorgente_id`, `sorgente_uid`, `sorgente_riga`, col loro guard. Le
  scriveva solo il backend, quasi sempre vuote; le poche righe che le portavano dicevano la
  stessa cosa della catena delle attività (brief-db-sorgente-documento-e-riga, G-4).

---

{% include-markdown "signature-core.md" %}
