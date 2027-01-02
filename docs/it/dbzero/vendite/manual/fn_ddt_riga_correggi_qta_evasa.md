## 📘 Documentazione Concettuale – Funzione `vendite.fn_ddt_riga_correggi_qta_evasa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga, che è ferma se evade qualcosa
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame con la riga d'ordine
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — il legame con la riga di reso
>
> Approfondimento funzioni:
>
> * [script.fn_check_ddt_riga_correggi_qta_evasa](/dbzero/script/funzioni/fn_check_ddt_riga_correggi_qta_evasa) — quando si può correggere
> * [vendite.fn_ddt_riga_evasa](/dbzero/vendite/funzioni/fn_ddt_riga_evasa) — che cos'è una riga evasa
> * [vendite.trgfn_ddt_righe_guard_riga_evasa](/dbzero/vendite/funzioni/trgfn_ddt_righe_guard_riga_evasa) — ferma la riga a tutti gli altri
> * [vendite.trgfn_ddt_riga_legame_guard](/dbzero/vendite/funzioni/trgfn_ddt_riga_legame_guard) — ferma il legame a tutti gli altri
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — lo stato dell'ordine dopo la correzione
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — «Correggi quantità evasa»

---

### 🎯 Scopo Principale

Cambia la quantità di una riga di bolla che evade un ordine o riconsegna un reso, finché la bolla è in bozza. Riga e legame cambiano insieme.

Restituisce la nuova quantità evasa, in unità base.

---

### ⭐ Perché ci vuole un verbo

La quantità di una riga evasa è scritta in due posti: sulla riga, e sul legame che dice all'ordine quanto è stato consegnato. Cambiarne una sola lascerebbe un ordine evaso per dieci con una
bolla da sei. Per questo la riga è ferma, il legame è protetto, e a cambiarli è una funzione sola.

In una volta:

1. la riga prende la quantità nuova, e il database ricalcola quella in unità base e quella dei componenti;
2. il legame con la riga d'ordine e quello con la riga di reso, quelli che ci sono, prendono la stessa quantità base;
3. lo stato dell'ordine si ricalcola: può tornare evaso in parte, o diventare evaso.

Si scrive la quantità **operativa**, nell'unità della riga. Articolo e unità di misura non passano nemmeno da qui.

---

### Fino a dove si può correggere

Il tetto lo giudicano i controlli dei legami, non questa funzione:

* per l'ordine, il residuo della riga, che tiene conto di ciò che è tornato con un reso (`E_QTA_SUPERA_RESIDUO`);
* per il reso, la quantità resa e non ancora riconsegnata o rinunciata (`E_RESO_RICONSEGNA_SUPERA_RESO`).

Zero non si può: una riga che non deve più partire si toglie, e il legame si ritira con lei.

---

### Quando non si può

| Motivo | Perché |
| --- | --- |
| la bolla non è in bozza | la quantità è quella partita: si annulla la bolla |
| la riga è un onere | un addebito passa intero, non si evade a pezzi |
| la riga è a mano | non evade niente: la quantità si cambia dalla riga |
| la bolla non ha un documento d'origine | il legame è stato scritto a mano su una bolla nata da sola |
| la riga ha più legami dello stesso tipo | una quantità sola non dice come dividersi |

La stessa regola spegne l'azione nell'interfaccia, riga per riga.

---

### Il permesso

La funzione controlla il perimetro: una riga di un'altra azienda risponde come una che non c'è. Il **permesso di modificare la bolla** lo controlla il backend, e qui è dichiarato che manca.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — riga mancante.
* `E_QTA_NON_POSITIVA` — quantità vuota, zero o negativa.
* `E_DDT_RIGA_NON_TROVATA` — la riga non c'è, o è fuori dal perimetro.
* `E_RIGA_DOC_NON_BOZZA`, `E_DDT_RIGA_ONERE_NON_CORREGGIBILE`, `E_DDT_RIGA_NON_EVASA`, `E_DDT_RIGA_EVASA_LEGAMI_MULTIPLI` — i motivi della tabella qui sopra; il terzo vale per la riga a mano
  e per la bolla senza origine.
* `E_QTA_SUPERA_RESIDUO`, `E_RESO_RICONSEGNA_SUPERA_RESO` — la quantità supera il tetto.

---

### Test

* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — la correzione, il tetto, i motivi, lo stato dell'ordine, la riconsegna.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — l'onere.

---

### Note di migrazione

* 2026-10-11 — nasce: prima la quantità si cambiava sulla riga, e il legame non lo vedeva (brief-db-ddt-righe-evase-dall-ordine).

---

{% include-markdown "signature-core.md" %}
