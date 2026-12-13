## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_dati_precontrattuali_nominati_da`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — la riga di cui si chiede chi la nomina
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — il contratto che la nomina
> * [vendite.offerte_commerciali_utilities](/dbzero/vendite/tabelle/offerte_commerciali_utilities) — l'offerta che la nomina
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update](/dbzero/anagrafiche/funzioni/trgfn_istanze_dati_precontrattuali_protect_update) — il blocco che la legge

---

### 🎯 Scopo Principale

`anagrafiche.fn_dati_precontrattuali_nominati_da` dice chi nomina una riga dei dati precontrattuali di
un'istanza: `CONTRATTO`, `OFFERTA` o nessuno (`NULL`).

---

### Una riga nominata non cambia

I dati precontrattuali sono i parametri tecnici e le condizioni preliminari di un'istanza. Quando un contratto o
un'offerta li nomina, sono la base su cui quel documento è stato fatto: cambiarli, o cancellarli, cambierebbe il
documento senza toccarlo. Il blocco della tabella, `anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update`, chiede
qui chi nomina la riga, e la ferma se qualcuno la nomina; la risposta gli serve anche per la frase («un
contratto», «un'offerta»).

Il contratto vince sull'offerta: una riga che li ha tutti e due risponde `CONTRATTO`. Una riga che nessuno nomina
si modifica e si cancella liberamente.

---

### Perché `SECURITY DEFINER`

Contratti e offerte sono sotto row level security: il blocco deve vederli anche quando sono di un'altra azienda,
altrimenti la riga nominata da un documento che chi scrive non vede risulterebbe libera. La funzione li legge da
proprietario, col `search_path` fissato, e risponde solo il tipo, mai il documento.

---

### Codici errore

Nessuno: risponde un tipo o `NULL`. I rifiuti, `E_DATI_PRECONTRATTUALI_NOMINATI` e
`E_DATI_PRECONTRATTUALI_NOMINATI_DELETE`, li solleva il blocco.

---

### Test

* `db/pgtap/anagrafiche/test-dati-precontrattuali-nominati-v1.sql` (5, 9, 10) — la riga nominata da un'offerta
  risponde `OFFERTA`; una riga che nessuno nomina si modifica; la funzione è `SECURITY DEFINER` col `search_path`
  fissato.
* `db/pgtap/vendite/test-contratti-utilities-snapshot.sql` (13) — la riga nominata da un contratto risponde
  `CONTRATTO`.

---

{% include-markdown "signature-core.md" %}
