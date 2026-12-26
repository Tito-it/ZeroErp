## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_natura_vendita`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — la vendita nasce qui
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la natura arriva dal preventivo
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la natura arriva dall'ordine o dalla bolla resa
> * [config.nature_vendita](/dbzero/config/tabelle/nature_vendita) — il vocabolario delle nature
> * [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns) — il lock che rifiuta la natura scritta a mano
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_guard_articolo_ammesso](/dbzero/script/funzioni/trgfn_righe_guard_articolo_ammesso) — il guard delle righe, che giudica la natura scritta qui
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — «è merce», chiesto sulla natura della riga
> * [vendite.fn_push_preventivo_a_ordine](/dbzero/vendite/funzioni/fn_push_preventivo_a_ordine) — porta la natura della riga di preventivo
> * [vendite.fn_genera_ddt_da_ordine](/dbzero/vendite/funzioni/fn_genera_ddt_da_ordine) — porta la natura della riga d'ordine
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — porta la natura della riga di bolla resa

---

### 🎯 Scopo Principale

Scrive la natura di vendita di una riga di preventivo, ordine o bolla: quella con cui la riga è
stata venduta. Si scrive quando la riga nasce e quando cambia l'articolo, poi resta.

Un cambio di natura dell'articolo in anagrafica non tocca le righe già scritte. È ciò che permette
alle regole sulle righe (ordine e bolla ammettono solo merce e oneri) di giudicare la riga per
quello che è stata venduta: se la natura si leggesse viva dall'articolo, un cambio in anagrafica
renderebbe «sbagliata» una riga già venduta, e il passo dopo la rifiuterebbe per una modifica
fatta altrove.

---

### Quale natura prende la riga

| Quando | Che natura prende la riga |
| --- | --- |
| **INSERT**, modo `ARTICOLO` | quella dell'articolo, qualunque cosa porti chi scrive |
| **INSERT**, modo `CHIAMANTE` | quella portata da chi scrive, se la porta; altrimenti quella dell'articolo |
| **UPDATE** che cambia l'articolo | quella del nuovo articolo: la riga è diventata un'altra vendita |
| **UPDATE** con lo stesso articolo | questa funzione non la tocca: una scrittura a mano la giudica il lock di colonna |

Il modo si sceglie nel montaggio:

| Tabella | Modo | Perché |
| --- | --- | --- |
| `vendite.preventivi_righe` | `ARTICOLO` | il preventivo è dove la vendita nasce: la natura viene sempre dall'articolo |
| `vendite.ordini_righe` | `CHIAMANTE` | il passaggio dal preventivo porta la natura della riga di preventivo |
| `vendite.ddt_righe` | `CHIAMANTE` | la bolla da ordine porta quella della riga d'ordine, la riconsegna quella della riga di bolla resa |

⚠️ Il modo `CHIAMANTE` si fida di chi scrive la riga: alla nascita una natura portata da chi scrive
resta com'è, perché è quella della riga da cui la nuova è copiata. Chi scrive una riga nuova senza
copiarla non porta la natura, e la riga prende quella dell'articolo.

Un modo diverso dai due solleva `E_TRIGGER_ARGOMENTI_INVALIDI`. Un articolo che non esiste lascia
parlare la FK della riga.

---

### ⭐ La natura scritta a mano la rifiuta il lock, che parla prima

Non è questa funzione a rifiutare una natura scritta a mano: lo fa il **lock di colonna** generato
dal registro `dbops.automation_lock_columns`, con `E_RIGA_NATURA_VENDITA_IMMUTABILE`. Il lock sta
in fase `_a03_`, questo trigger in fase `_a10_`, e l'ordine è portante:

```text
…_a03_lock_columns_upd          giudica il valore di chi scrive
…_a10_natura_vendita_ins_upd    questo: scrive la natura (nascita, cambio di articolo)
…_a10_regole_articolo_ins_upd   il guard delle righe, che legge la natura
```

Invertendo lock e scrittura, il lock vedrebbe la natura nuova di un cambio d'articolo legittimo e
lo rifiuterebbe.

La regola «non si scrive a mano» sta **solo** nel lock, con la sua porta di manutenzione
(`zeroerp.allow_lock_columns_override`). A parità di articolo questo trigger non rimette la
natura vecchia: lo farebbe in silenzio anche quando la porta è aperta apposta.

Sulle righe di preventivo la colonna ammette il vuoto (il pregresso nato prima che la natura si
ereditasse); su ordini e bolle è obbligatoria.

---

### Codici errore

* `E_TRIGGER_ARGOMENTI_INVALIDI` — il modo del montaggio non è `ARTICOLO` né `CHIAMANTE`.

---

### Test

* `db/pgtap/vendite/test-preventivi-righe-guard-natura-ricorrente-v1.sql` — la natura scritta
  alla nascita e al cambio d'articolo, e il lock che parla prima.

---

### Note di migrazione

* 2026-10-13 — estratta alla terza copia: prima la scriveva sul solo preventivo
  `vendite.trgfn_preventivi_righe_set_natura_vendita`, oggi ritirata. Lo stesso giorno la funzione
  smette di rimettere la natura vecchia «per difesa» a parità di articolo: era una seconda copia
  del lock, e richiudeva in silenzio la sua porta di manutenzione.

---

{% include-markdown "signature-core.md" %}
