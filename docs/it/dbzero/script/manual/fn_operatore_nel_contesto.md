## 📘 Documentazione Concettuale – Funzione `script.fn_operatore_nel_contesto`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_aree](/dbzero/script/funzioni/fn_get_permessi_effettivi_aree) · [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) · [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — le tre catene dei permessi, che partono da qui
> * [script.fn_sessione_di_altra_veste](/dbzero/script/funzioni/fn_sessione_di_altra_veste) — la prima domanda: la sessione è di un'altra veste?
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — la domanda sul super admin
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando una veste conta
>
> Guide:
>
> * [Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena dei permessi
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — la veste di sessione

---

### 🎯 Scopo Principale

È la premessa comune dei permessi del gestionale. Prima di guardare aree, oggetti e azioni, ogni
catena deve sapere due cose dell'utente, **nella sessione in cui sta lavorando**:

* **ha un'identità di operatore utilizzabile?** Senza, non ha permessi da operatore;
* **è super admin?** Se sì, la catena gli apre tutto ciò che è a catalogo.

Le tre catene facevano queste domande ciascuna per conto suo, con lo stesso codice. Ora le fanno
qui, una volta, e la risposta è la stessa per tutte.

---

### Che cosa risponde

Due sì/no: `ha_identita` ed `e_super_admin`.

| La sessione | `ha_identita` | `e_super_admin` |
| --- | --- | --- |
| è di un'altra veste (portale, shop) | no | no |
| è da operatore, o non ha una veste (job, comando) | l'utente ha un'identità di operatore utilizzabile oggi | solo se ha l'identità **e** la sua credenziale è super admin |

Un utente non indicato non ha identità e non è super admin. `e_super_admin` non è mai sì quando
`ha_identita` è no.

---

### Il contesto viene prima della persona

Una persona può essere operatore **e** cliente. Quando entra dal portale come cliente, i suoi
permessi da operatore non valgono: la risposta è no a tutte e due le domande, qualunque profilo
abbia. È la stessa regola del bypass del super admin, e sta in un posto solo.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la sessione porta un valore che non è una veste. Lo solleva la
  sede della veste.

---

### Test

* `db/pgtap/script/test-sedi-veste-e-identita-di-sessione-v1.sql` — le risposte per veste di
  sessione (anche per un super admin costruito), l'utente non indicato, e le tre catene davanti a
  una veste rotta.
* `db/pgtap/script/test-permessi-effettivi-aree-v1.sql`, `test-permessi-tetto-area-v1.sql` — le
  catene, che la attraversano a ogni caso.

---

### Note di migrazione

* 2026-12-24 — nasce dalle tre copie della premessa nelle catene dei permessi di area, oggetto e
  azione (`20261224-25`, `-27`).

---

{% include-markdown "signature-core.md" %}
