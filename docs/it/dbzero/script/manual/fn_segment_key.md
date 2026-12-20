## 📘 Documentazione Concettuale – Funzione `script.fn_segment_key`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe di commessa, uniche per commessa e chiave
>
> Approfondimento funzioni:
>
> * [script.fn_segment_key_sorgente](/dbzero/script/funzioni/fn_segment_key_sorgente) — legge dalla chiave il codice della sorgente
> * [script.fn_segment_key_uid](/dbzero/script/funzioni/fn_segment_key_uid) — legge dalla chiave l'uid del documento
> * [script.fn_segment_key_riga](/dbzero/script/funzioni/fn_segment_key_riga) — legge dalla chiave la riga del documento
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — il verbo che scrive la riga di commessa con questa chiave
> * [vendite.fn_contratto_canone_pezzi](/dbzero/vendite/funzioni/fn_contratto_canone_pezzi) — i pezzi di canone, l'uso col giorno
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il push dei documenti verso la commessa

---

### 🎯 Scopo Principale

Il costruttore della chiave d'idempotenza del push di un documento verso la commessa: il codice della
sorgente, l'uid del documento e, quando servono, la riga e il giorno d'inizio di ciò che la riga
addebita.

La chiave identifica una riga di commessa dentro la sua commessa: rimandare lo stesso documento non
crea righe nuove, perché la stessa origine produce la stessa chiave. Per questo la chiave si costruisce
**solo** qui, e chi la legge (le tre funzioni `fn_segment_key_*`) può contare su una grammatica sola.

---

### La grammatica

```text
<sorgente>:<uid>[:R:<riga>][:D:<AAAA-MM-DD>]
```

* **sorgente** — il codice del tipo di documento nel catalogo (`ORDINE_VENDITA`, `DDT_VENDITA`,
  `PREVENTIVO`, `CONTRATTO`, `ATTIVITA_CONSUMI`): dice da dove viene la riga anche dove la riga di
  commessa non ha una provenienza propria.
* **uid** — l'uid della testata, anche per i tipi che la provenienza cita per id.
* **riga** — la riga del documento, quando la riga di commessa ne viene una per una.
* **giorno** — il giorno d'inizio del periodo addebitato (il pezzo di canone, l'addebito una tantum di
  un contratto). È il giorno e non il mese: due pezzi che cominciano nello stesso mese devono avere
  chiavi diverse.

---

### I suffissi li aggiunge chi scrive la riga

Alcune righe nascono da un'altra riga di commessa e ne prendono la chiave con un suffisso: il componente
di un kit, la rettifica, lo storno. Il suffisso non è parte della grammatica del costruttore: lo
aggiunge il verbo che scrive quella riga, alla chiave che riceve da qui.

Le righe inserite a mano in una commessa non passano di qui: hanno una chiave loro, con un prefisso
proprio, che non nomina un documento.

---

### ⚠️ Che cosa oggi non copre

La quota fissa di un contratto, che si addebita per **articolo** e non per riga di listino, ha nella
chiave un segmento in più, l'articolo, fra l'uid e il giorno. Questo segmento non lo compone il
costruttore: lo compone il calcolo dei pezzi di canone, che lo attacca all'uid del contratto e passa il
tutto come se fosse l'uid. La grammatica descritta qui sopra non lo nomina, mentre i lettori della
chiave devono già sapere che esiste. Una parte della grammatica vive così fuori dal suo unico
costruttore.

---

### Test

* `db/pgtap/vendite/test-push-contratto-canoni-v1.sql` — le chiavi dei pezzi di canone, col giorno e
  con l'articolo, e la riga letta dalla chiave.
* `db/pgtap/vendite/test-fn-list-preventivi-da-pushare-v2.sql`, `db/pgtap/vendite/test-fn-list-contratti-da-pushare-v1.sql`,
  `db/pgtap/vendite/test-fn-list-ddt-da-pushare-contatore-v1.sql` — la chiave proposta dalle liste del push.

---

### Note di migrazione

* 2026-10-20 — le chiavi del push prendono come prefisso il codice della sorgente, e nasce il
  costruttore unico.
* 2026-12-18 — la chiave del contratto passa dal mese al giorno d'inizio.

---

{% include-markdown "signature-core.md" %}
