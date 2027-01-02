## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_emittibili_lane`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — emittente, utility e corsia della testata
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe, e il loro tipo di documento fiscale
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto che ogni corsia apre
>
> Approfondimento viste:
>
> * [vendite.vw_commesse_attivita_emittibilita](/dbzero/vendite/views/vw_commesse_attivita_emittibilita) — la classe di ogni riga
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili) — la scoperta per commessa, dentro un lotto
> * [vendite.fn_diagnostica_gruppi_fatturabili](/dbzero/vendite/funzioni/fn_diagnostica_gruppi_fatturabili) — perché un gruppo non compare qui
> * [vendite.fn_select_attivita_fatturabili](/dbzero/vendite/funzioni/fn_select_attivita_fatturabili) — che cosa il lotto fattura
> * [vendite.fn_esito_gruppi_giro](/dbzero/vendite/funzioni/fn_esito_gruppi_giro) — che cosa un giro ha fatturato davvero
> * [vendite.fn_gruppo_fatturabile_key_di_attivita](/dbzero/vendite/funzioni/fn_gruppo_fatturabile_key_di_attivita) — la chiave dei gruppi
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il giro di fatturazione

---

### 🎯 Scopo Principale

Dice al giro di fatturazione quali lotti aprire: le combinazioni di azienda emittente, tipo di documento fiscale e utility che hanno
lavoro pronto, e fino a quale competenza. Non scrive niente.

---

### ⭐ Una corsia, un lotto

Un lotto lavora un'azienda, un tipo di documento e un'utility. Luce, gas e acqua danno documenti distinti, e la selezione filtra
proprio su questi tre. Chi guida il giro apre un lotto per ogni corsia restituita: una corsia saltata è lavoro che nessuno fattura.

La competenza di una corsia è la **più alta** fra le sue righe, e il lotto nasce con quella. Il numero di righe candidate serve alle
prove a secco e alla diagnosi.

L'utility si legge dalla commessa, mentre la selezione la legge dal billing account. Coincidono per costruzione: la commessa nasce
con l'utility del suo billing account, e non ce n'è una senza.

È separata dalla scoperta delle commesse: là si sceglie chi visitare dentro un lotto, qui quali lotti aprire.

---

### Quali righe contano

* La **riga** è di classe `PRONTA`: approvata, non emessa, non trattenuta da un lotto o da una correzione aperta.
* La **testata** è in uno stato emittibile.

Le due condizioni si leggono da `vendite.vw_commesse_attivita_emittibilita`, e la diagnosi legge le stesse: la corsia e la sua
spiegazione non possono divergere. Il tipo di documento c'è sempre, perché una riga approvata da emettere non può esserne priva.

La competenza è **cumulativa**: fino al mese chiesto, compreso. Gli arretrati rientrano, come nella selezione. Gli altri filtri sono
billing account, utility, emittente, corsia immediata o differita, gruppi fatturabili.

---

### L'emissione mirata

Con un elenco di gruppi escono solo le corsie di quei gruppi. Senza, un'emissione chiesta per un preventivo aprirebbe un lotto vuoto
per ogni altra corsia con del lavoro pronto.

**Un gruppo può stare in più corsie**, ed è voluto: il tipo di documento sta sulla riga, non sul documento d'origine, quindi un
gruppo con righe di tipo diverso chiede più lotti. Escono tutte, e l'esito verso chi ha chiesto è un elenco di lotti.

---

### ⭐ I gruppi coperti da ogni corsia

L'operatore chiede tre gruppi ed escono due fatture: quale è rimasto fuori? Raggruppando per corsia i gruppi di partenza
sparirebbero, e «due su tre» sembrerebbe un successo. Per questo ogni corsia porta l'elenco dei suoi gruppi, e quello rimasto fuori si
ricava per differenza.

* L'ordine è sempre lo stesso: due chiamate uguali danno elenchi uguali, e chi li confronta non vede differenze inesistenti.
* L'elenco c'è sempre, anche nel giro di massa. Se a volte mancasse, non si saprebbe più distinguere «non calcolato» da «nessun
  gruppo».

⚠️ **È una previsione, non un consuntivo.** Fra questa lettura e il giro, le righe di un gruppo le può prendere qualcun altro. Che
cosa un giro ha fatturato davvero lo dice `vendite.fn_esito_gruppi_giro`. Questa serve prima, quella dopo.

---

### ⚠️ Il tetto, e le due risposte opposte

Il tetto è sulle **corsie**: mille se non si dice altro, mai più di diecimila. Una corsia tagliata porta via i suoi gruppi, e a valle
sembrerebbero «non fatturabili» quando erano solo oltre il taglio. Per questo:

| Giro | Tetto superato |
| --- | --- |
| di massa | l'elenco si ferma, senza errore: «che cosa c'è da fare» ammette una risposta parziale |
| mirato | è un errore: troncare una richiesta nominale vuol dire non aver risposto |

Nel secondo caso non esce nessuna corsia: non esiste una mezza risposta accompagnata da un errore.

---

### ⚠️ Che cosa oggi non copre

* **Aprire tutti i lotti non basta.** La prima corsia che visita una commessa ne emette tutte le righe pronte, anche quelle che
  spettano a un'altra corsia. Quelle righe restano col marchio del primo lotto, e il secondo non le trova (CO-1).
* **Gli arretrati promessi qui possono non essere presi.** La corsia li conta, ma la scoperta delle commesse cerca solo il mese del
  lotto, e non quelli prima (CO-2).

---

### Codici errore

* `E_FATTURAZIONE_MIRATA_TRONCATA` — un'emissione mirata tocca più corsie del tetto.

---

### Test

* `db/pgtap/vendite/test-fn-list-emittibili-lane.sql` — le corsie, la competenza cumulativa, i gruppi coperti, il tetto.
* `db/pgtap/vendite/test-specchio-lane-diagnostica-v1.sql` — la corsia e la diagnosi danno la stessa risposta.
* `db/pgtap/vendite/test-emissione-mirata-gruppi-fatturabili-v1.sql` — i gruppi richiesti.

---

### Note di migrazione

* 2026-06-19 — la corsia comprende l'utility: il lotto è segregato per utility (brief-db-emittibili-lane-tipo-doc-fiscale).
* 2026-07-27 — arriva l'emissione mirata (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-08-15 — arrivano i gruppi coperti, e il tetto che ferma la richiesta mirata: un'emissione parziale non si vedeva
  (brief-db-emittibilita-visibile-e-sbloccabile).
* 2026-09-09 — il criterio passa alla vista condivisa con la diagnosi.

---

{% include-markdown "signature-core.md" %}
