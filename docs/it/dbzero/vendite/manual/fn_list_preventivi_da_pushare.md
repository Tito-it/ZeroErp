## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_preventivi_da_pushare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — i preventivi accettati
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe da mandare
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_smistabili_commessa](/dbzero/vendite/views/vw_preventivi_righe_smistabili_commessa) — decide quali righe vanno in commessa
>
> Approfondimento funzioni:
>
> * [script.fn_stato_accettazione_id](/dbzero/script/funzioni/fn_stato_accettazione_id) — lo stato di accettazione, dal vocabolario
> * [script.fn_get_stato_push_segment](/dbzero/script/funzioni/fn_get_stato_push_segment) — dice se la riga è già stata mandata
> * [vendite.fn_push_preventivo_a_ordine](/dbzero/vendite/funzioni/fn_push_preventivo_a_ordine) — la strada della merce
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — la commessa del push
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — la madre che scrive le righe
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento delle righe
> * [Gestione commesse](/guide/gestione-commesse) — il push dei documenti in commessa

---

### 🎯 Scopo Principale

Elenca le righe dei preventivi accettati da mandare in commessa, con tutto ciò che serve a scrivere la riga di commessa.

---

### Quali righe

* **Il preventivo** è nello stato di accettazione, che si legge dal vocabolario. Se il vocabolario non ne marca uno la funzione si
  ferma: non elenca mai preventivi in uno stato qualunque.
* **La riga** la decide una vista sola, `vendite.vw_preventivi_righe_smistabili_commessa`, la stessa dei pulsanti e del pannello di
  smistamento: attiva, con quantità maggiore di zero e prezzo non negativo, destinata alla commessa o senza una natura di vendita.
  La merce va in un ordine, e di qui non passa.
* **Non è già in commessa**: una riga di commessa viva la esclude, emessa o no. Una riga ritirata la libera.

I filtri facoltativi si sommano: mese, billing account, un preventivo solo, un tetto al numero di righe. Un preventivo e un billing
account che non si corrispondono danno un elenco vuoto.

---

### Mandare solo alcune righe

Il pannello di smistamento può chiedere un sottoinsieme di righe, e allora deve dire anche di quale preventivo. Le righe che non si
possono mandare si saltano **in silenzio**: dire «erano già tutte allocate» spetta a chi chiama, che sa quante ne ha chieste.

---

### ⭐ Periodo e mese di fatturazione sono due cose

La riga di commessa vuole sempre un periodo e un mese, e il preventivo può non avere una validità. I valori si ricavano così:

| Valore | Da dove viene |
| --- | --- |
| inizio del periodo | l'inizio della validità; se manca, il mese di competenza; se manca, la data del preventivo |
| fine del periodo | la fine della validità, con gli stessi ripieghi, e mai prima dell'inizio |
| mese di fatturazione | il mese di competenza del preventivo; se manca, il mese dell'inizio della validità o della data |

Il periodo dice quando si fa il lavoro, il mese quando si fattura, e sono indipendenti: un'accettazione differita può avere il periodo a
giugno e il mese a settembre. Se il preventivo dichiara il mese, quello comanda. Il filtro sul mese usa lo stesso calcolo, così elenco
e filtro non divergono.

---

### ⚠️ Qui corsia e prezzo bloccato vanno insieme

`fatturazione_immediata` è quella del preventivo, e `prezzo_bloccato` la segue: un preventivo da fatturare subito ha il prezzo
bloccato, uno differito no. Vale **solo** per i preventivi. Nelle altre liste il blocco non dipende dalla corsia.

---

### Prezzo, pagamento e chiave

Insieme al prezzo escono le dieci colonne della sua provenienza (da `origine_prezzo` a `classe_utenza_id_snapshot`), quelle della riga
del preventivo. Il termine di pagamento è quello del preventivo; la modalità è vuota, perché il preventivo non la porta.

La chiave del documento esce in testo, ed è l'uid, da cui il preventivo si riconosce. La riga del preventivo diventa la riga della
provenienza.

⚠️ La funzione ha una firma sola: una seconda versione con meno parametri sarebbe ambigua, perché tutti hanno un valore predefinito.

---

### ⚠️ Che cosa oggi non copre

* **Il mese va passato come primo del mese.** La funzione lo confronta com'è: con un altro giorno l'elenco è vuoto, senza un errore
  (CO-9).

---

### Codici errore

* `E_PUSH_SORGENTE_ID_INVALIDO` — l'identificativo del preventivo è zero o negativo.
* `E_PUSH_RIGHE_IDS_SENZA_PREVENTIVO` — un sottoinsieme di righe senza il preventivo.
* `E_CODICE` — il tipo `PREVENTIVO` manca da `config.sorgenti`, o è spento.
* `E_CONFIG_MANCANTE` — il vocabolario non marca uno stato di accettazione.

---

### Test

* `db/pgtap/vendite/test-fn-list-preventivi-da-pushare-v1.sql` e `-v2` — chi entra e chi no, il preventivo singolo.
* `db/pgtap/vendite/test-fn-list-preventivi-da-pushare-competenza-v1.sql` — periodo e mese, coi ripieghi.
* `db/pgtap/vendite/test-fn-list-preventivi-da-pushare-natura-aware-v1.sql` — la merce fuori.
* `db/pgtap/vendite/test-fn-list-preventivi-da-pushare-righe-ids-v1.sql` — il sottoinsieme di righe.
* `db/pgtap/vendite/test-provenienza-prezzo-push-v1.sql` — la provenienza del prezzo.

---

### Note di migrazione

* 2026-06-10 — periodo e mese prendono i ripieghi: un preventivo senza validità faceva fallire il push.
* 2026-06-12 — arriva il sottoinsieme di righe, e il criterio di riga passa alla vista unica
  (brief-db-smistamento-preventivi).
* 2026-10-10 — senza lo stato di accettazione la funzione si ferma; prima il filtro cadeva e passavano tutti gli stati
  (brief-db-istanza-nasce-col-ba-residui).
* 2026-10-20 — la chiave del push prende il codice del tipo, al posto del prefisso `PREV:`.
* 2026-11-08 — l'uscita `sorgente_uid` diventa `sorgente_chiave`, in testo (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
