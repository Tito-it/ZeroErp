## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_contratti_da_pushare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — la regola: che cosa il contratto addebita a ogni giro, e da dove viene il prezzo
> * [vendite.fn_contratti_addebiti_maturati](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati) — la stessa regola, per la dashboard
> * [vendite.fn_canone_periodi](/dbzero/vendite/funzioni/fn_canone_periodi) — i periodi del canone
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — la commessa del push
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — la madre che scrive le righe
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti#4-bis-come-il-contratto-si-addebita-una-tantum-e-canoni) — come il contratto si addebita, una tantum e canoni

---

### 🎯 Scopo Principale

Elenca le righe che i contratti devono mandare in commessa a questo giro: una tantum, canoni maturati e storni, con tutto ciò che
serve a scrivere la riga di commessa.

---

### ⭐ La regola non sta qui

Che cosa un contratto addebita lo decide `vendite.fn_contratti_addebiti_maturati_con_provenienza`, la stessa regola che legge la
dashboard dei contratti. Questa funzione ne tiene le righe **senza scarto**, e aggiunge solo ciò che non dipende dalla riga: il tipo di
sorgente col suo tipo di documento fiscale, il tipo di movimento normale, valuta e condizioni di pagamento vuote, l'ordine e il tetto.

Una riga scartata (senza prezzo, senza periodicità, con l'articolo fuori dal listino) qui non si vede: la segnala la dashboard.

---

### Che cosa esce

| Ramo | Che cosa | Come si riconosce nella chiave del push |
| --- | --- | --- |
| una tantum | le righe di adesione e di aggiunta dei contratti attivi, una volta sola | la riga del contratto e il giorno di attivazione |
| canone | i periodi maturati e non ancora addebitati, comprese le quote fisse del listino | la riga, o l'articolo per la quota fissa, e il giorno d'inizio del periodo |
| storno | la parte non goduta di un periodo addebitato oltre la fine del contratto | la chiave del periodo più il suffisso `#STO`, numerato dal secondo in poi |

⭐ La chiave nomina il **giorno** d'inizio, non il mese. Due pezzi della stessa fonte possono cominciare nello stesso mese, quando la
fine si sposta dopo un addebito o la periodicità cambia: con il mese, il secondo sembrerebbe già inviato.

Una riga già in commessa e viva non esce; una ritirata torna da mandare.

---

### La riga di provenienza può mancare

La chiave del documento esce in testo, ed è l'uid del contratto; la madre la traduce nell'id. La riga del contratto diventa la riga
della provenienza, ma è **vuota** sulle quote fisse del listino e sugli storni, che non corrispondono a una riga del contratto: su
quelle chi chiama non espande i componenti di un kit.

---

### Il giro, e i filtri

Il mese chiesto fissa la data del giro alla sua fine; senza un mese vale la data operativa. I filtri facoltativi sono il billing
account, un contratto solo e il tetto di righe.

---

### La corsia e il prezzo bloccato

`fatturazione_immediata` è quella del contratto. Fa parte della chiave della commessa, e così separa le commesse da fatturare subito
dalle altre. Dopo il push non si può più cambiare sul documento.

⚠️ `prezzo_bloccato` dipende dalla **riga**, non dalla corsia: è vero quando la riga ha un prezzo suo, e sempre sugli storni, che
usano il prezzo addebitato. I due valori vanno insieme solo nell'elenco dei preventivi.

Insieme al prezzo escono le dieci colonne della sua provenienza (da `origine_prezzo` a `classe_utenza_id_snapshot`). Uno storno porta
quella del periodo che storna.

---

### ⚠️ Che cosa oggi non copre

* **Il mese va passato come primo del mese.** I canoni lo normalizzano, le una tantum lo confrontano com'è: con un altro giorno escono
  i canoni e non le una tantum, senza un errore (CO-9).

---

### Codici errore

* `E_CODICE` — il tipo `CONTRATTO` manca da `config.sorgenti`, o è spento.
* Dalla regola: `E_PUSH_SORGENTE_ID_INVALIDO` per un identificativo di contratto zero o negativo, `E_CONFIG_MANCANTE` se il vocabolario
  non marca lo stato di emissione o quello di cessazione.

---

### Test

* `db/pgtap/vendite/test-push-contratto-canoni-v1.sql` — canoni e storni.
* `db/pgtap/vendite/test-push-contratto-dalla-madre-v1.sql` — la riga scritta dalla madre.
* `db/pgtap/vendite/test-fn-list-contratti-da-pushare-v1.sql` e `-v2` — l'elenco e il contratto singolo.
* `db/pgtap/vendite/test-provenienza-prezzo-push-v1.sql` — la provenienza del prezzo.

---

### Note di migrazione

* 2026-10-13 — solo le una tantum: un canone partiva una volta sola con la competenza di tutto il contratto.
* 2026-10-30 — arrivano i tre rami; l'eccezione di prezzo non si addebita più come riga a sé
  (brief-db-contratto-righe-periodiche-in-commessa).
* 2026-10-31 — la regola passa a una funzione condivisa con la dashboard, e lo storno segue la fine del contratto anche quando si
  sposta di nuovo.
* 2026-11-08 — l'uscita `sorgente_uid` diventa `sorgente_chiave`, in testo (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
