## 📘 Documentazione Concettuale – Funzione `vendite.fn_contratti_addebiti_maturati_con_provenienza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe che il contratto addebita
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — gli addebiti già in commessa, da cui partono gli storni
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_contratti_da_pushare](/dbzero/vendite/funzioni/fn_list_contratti_da_pushare) — il giro del push: prende le righe senza scarto
> * [vendite.fn_contratti_addebiti_maturati](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati) — la stessa cosa senza la provenienza, per la dashboard
> * [vendite.fn_contratto_canone_pezzi](/dbzero/vendite/funzioni/fn_contratto_canone_pezzi) — quali periodi, con quale versione di listino
> * [vendite.fn_canone_periodi](/dbzero/vendite/funzioni/fn_canone_periodi) — il calendario dei periodi
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il prezzo del listino
> * [vendite.fn_contratto_kit_componenti](/dbzero/vendite/funzioni/fn_contratto_kit_componenti) — il prezzo di un kit che il contratto non negozia
> * [vendite.fn_contratto_prezzo_scarto](/dbzero/vendite/funzioni/fn_contratto_prezzo_scarto) — perché un addebito non ha il prezzo
> * [vendite.fn_prezzo_listino_a_periodicita](/dbzero/vendite/funzioni/fn_prezzo_listino_a_periodicita) — la conversione fra periodicità
> * [script.fn_get_stato_push_segment](/dbzero/script/funzioni/fn_get_stato_push_segment) — se un addebito è già in commessa
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — come un contratto si addebita, per chi non sviluppa

---

### 🎯 Scopo Principale

Che cosa i contratti devono addebitare a questo giro e non hanno ancora mandato in commessa: le una tantum, i canoni, gli storni, e ciò che non può partire col suo motivo. Di ogni addebito dice il prezzo e da
dove viene.

È la sede unica della regola. La leggono il push, che prende solo ciò che può partire, e la dashboard, che conta anche ciò che è fermo. Legge soltanto.

---

### Il giro

Senza un mese indicato la data del giro è oggi; con un mese è il suo ultimo giorno. Il mese di competenza dei canoni e degli storni è quello del giro.

Si guardano i contratti **attivi e cessati**. I cessati servono: generano ancora i periodi dovuti fino alla loro fine, e gli storni di ciò che era stato addebitato oltre. Le una tantum fanno eccezione, vedi sotto.

---

### Che cosa si addebita

| Da dove | Si addebita |
| --- | --- |
| Riga `ADESIONE` o `AGGIUNTA`, una tantum | una volta |
| Riga `ADESIONE` o `AGGIUNTA`, a canone | a ogni periodo |
| Riga `OVERRIDE` a canone su una **quota fissa** | a ogni periodo, al posto della quota |
| **Quota fissa** del listino, anche un kit | a ogni periodo, quantità uno, senza bisogno di una riga |

⭐ L'`OVERRIDE` altrove è solo il prezzo del cliente, per se e quando compra: addebitarlo vorrebbe dire farglielo pagare due volte. L'`ESCLUSIONE` non si addebita mai, e una qualsiasi riga del contratto sullo stesso
articolo prende il posto della quota fissa. Le righe a ore e a consumo non escono da qui: aspettano le loro fonti.

---

### Le una tantum

Si addebitano con la competenza del primo giorno del contratto. Escono solo per i contratti **attivi** e non ancora finiti. Senza un mese indicato partono appena il contratto è attivo, anche se comincia in futuro; con un
mese, solo se il contratto comincia in quel mese.

---

### I canoni

Quali periodi lo dice `vendite.fn_contratto_canone_pezzi`. Anticipato o normale lo decide la riga, o la testata se la riga tace.

**La quantità**: a quantità fissa è quella della riga per la parte di periodo addebitata. A durata la conta il calendario, in giorni o in mesi secondo l'unità dell'articolo, e il periodo incompleto è già dentro.

**Il prezzo**:

* quello della riga, se ne ha uno (`OVERRIDE`, `AGGIUNTA`);
* altrimenti quello del listino del contratto **all'inizio del pezzo**, con la variazione globale.

⭐ Il listino si interroga nominando **questo** contratto. Lo sconto è il suo, anche se è cessato o se sulla stessa fornitura ce n'è un altro; e un articolo che il suo listino non ha più resta fermo col suo motivo, mai al prezzo
di un altro listino.

**La periodicità dell'adesione** può essere diversa da quella del listino: vale quella della riga, e il prezzo si converte. Il prezzo base resta quello del listino, e l'addebito annota a quale periodo si riferisce.

**Il kit che il contratto non negozia** costa la somma dei componenti che il listino gli dà quel giorno, ciascuno per il suo coefficiente. Se non ha componenti, o uno è senza prezzo, il kit non ha prezzo. Oggi su questi componenti la
variazione globale non si applica: è la regola della ricerca del prezzo, e se cambia, cambia lì.

---

### Gli storni: la differenza, non il totale

Un periodo addebitato che va oltre la fine del contratto si storna per la parte non goduta, al prezzo addebitato, con una riga per ogni riga addebitata, componenti dei kit compresi.

⭐ La fine si può spostare finché il contratto è attivo, perciò lo storno è ogni volta la **differenza** fra quanto è dovuto con la fine di oggi e quanto è già stato stornato. Se la fine arretra è negativo; se avanza o sparisce è positivo, e si
riaddebita.

Ogni pezzo si misura **com'era quando è stato addebitato**: le date sono quelle dell'attività, periodicità e durata quelle annotate su di essa, il mese di partenza quello del contratto, che fuori bozza non cambia. Il listino di oggi non
c'entra: si storna anche una quota uscita dal listino, o una che nel frattempo ha cambiato periodicità.

Ogni rettifica ha una chiave sua, derivata da quella del periodo (`#STO`, poi `#STO:2` e così via). Una rettifica annullata non conta nella somma ma conta nella numerazione, perché la sua chiave resta occupata in
commessa.

---

### Ciò che non può partire

| Motivo | Quando |
| --- | --- |
| `LISTINO_MANCANTE` | il listino non ha una versione in vigore il primo giorno. Per i canoni la riga dice il tratto scoperto |
| `ARTICOLO_NON_A_LISTINO` | la versione c'è, ma non ha più l'articolo a cui il contratto aderisce |
| `SENZA_PREZZO` | l'articolo c'è, ma il prezzo non si ricava |
| `SENZA_PERIODICITA` | la quota fissa del listino non dice ogni quanto si paga |
| `QUOTA_FISSA_SENZA_CANONE` | la quota fissa del listino, per il catalogo, non si eroga a canone |
| `DURATA_SENZA_CALENDARIO` | si misura a durata, ma l'unità non si conta dal calendario |

Un periodo fermo per il listino mancante non si perde: quando una versione ne copre il primo giorno, esce. Una quota fissa **tolta** dal listino smette invece di addebitarsi, e non è uno scarto.

Una quota fissa senza periodicità, o non più a canone, su un listino attivo può nascere solo da un cambio del catalogo: l'attivazione della versione la rifiuterebbe.

---

### ⭐ Un addebito non parte due volte

Esce solo ciò che non è **mai** stato instradato in commessa, riconosciuto dalla sua chiave. Basta che l'attività esista: non deve essere emessa. Una quantità a zero non è un addebito. Ciò che è scartato esce invece sempre, finché il motivo
resta.

---

### La provenienza del prezzo

Ogni addebito porta le stesse informazioni che la riga di commessa conserva: origine, versione e riga di listino, prezzo base, variazione, promozione, contratto, categoria e classe d'utenza. Vengono dalla riga del contratto se il prezzo è suo,
dalla ricerca del prezzo se è del listino; il kit a somma dice `COMPONENTI`, e uno storno ripete quelle del periodo che storna.

---

### ⚠️ Che cosa oggi non copre

* **Un'una tantum si perde se il contratto finisce prima del giro.** Un contratto attivato e poi cessato, o finito, prima che il push passi non la addebita più, e non la mostra nemmeno fra gli scartati: nessuno se ne accorge (OC-3).
* **Il giro per mese non recupera le una tantum arretrate.** Con un mese indicato, quelle di un contratto cominciato in un mese precedente non escono. Il mese va indicato col suo primo giorno: con un altro giorno non ne esce nessuna, mentre
  canoni e storni funzionano lo stesso (OC-3).
* **Gli errori nominano la funzione sorella**, `vendite.fn_contratti_addebiti_maturati`, come origine.

---

### Codici errore

* `E_PUSH_SORGENTE_ID_INVALIDO` — il contratto indicato non è un id valido.
* `E_CONFIG_MANCANTE` — il vocabolario degli stati non marca lo stato attivo o quello cessato. Senza, il giro si ferma: non lista mai contratti in uno stato qualunque.

---

### Test

* `db/pgtap/vendite/test-push-contratto-canoni-v1.sql` — canoni, chiavi, storni e rettifiche successive.
* `db/pgtap/vendite/test-contratto-segue-listino-v1.sql` — il listino che cambia, i vuoti, gli storni sul periodo com'era.
* `db/pgtap/vendite/test-canoni-sconto-e-periodicita-v1.sql` — sconto, conversione di periodicità, kit, provenienza.
* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — i contratti a prezzi bloccati.
* `db/pgtap/vendite/test-provenienza-prezzo-push-v1.sql` — la provenienza, e l'uguaglianza con la funzione sorella.

---

### Note di migrazione

* 2026-10-29 — il contratto comincia ad addebitare i canoni a periodi; prima solo le una tantum (brief-db-contratto-righe-periodiche-in-commessa).
* 2026-12-17 — ogni periodo legge la versione di listino del suo primo giorno (brief-db-listino-versione-chiusa-dalle-date).

---

{% include-markdown "signature-core.md" %}
