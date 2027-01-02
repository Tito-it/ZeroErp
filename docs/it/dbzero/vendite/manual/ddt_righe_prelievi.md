## 📘 Documentazione Concettuale – Tabella `vendite.ddt_righe_prelievi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga di bolla di cui il prelievo dice da dove esce la merce
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — il componente del kit, quando a muoversi è lui
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il movimento che il prelievo genera all'emissione
> * [vendite.resi_righe_rientri](/dbzero/vendite/tabelle/resi_righe_rientri) — la stessa forma sul reso: da dove rientra la merce
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_ddt_righe_prelievi_guard](/dbzero/vendite/funzioni/trgfn_ddt_righe_prelievi_guard) — la regola del kit: si preleva ciò che il magazzino gestisce
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — i prelievi si scrivono in bozza, salvo l'ubicazione di arrivo
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — un prelievo non cambia riga né componente
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — all'emissione: i prelievi coprono la merce, con lotto, seriale e ubicazione giusti
> * [vendite.fn_ddt_merce_da_movimentare](/dbzero/vendite/funzioni/fn_ddt_merce_da_movimentare) — la merce che la bolla muove, letta dai prelievi
> * [vendite.fn_posta_ddt](/dbzero/vendite/funzioni/fn_posta_ddt) — scrive i movimenti, uno per prelievo
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — il verbo dell'emissione: crea i prelievi della merce semplice, e all'annullo storna
>
> Approfondimento viste:
>
> * [dbops.vw_ddt_emessi_senza_scarico](/dbzero/dbops/views/vw_ddt_emessi_senza_scarico) — bolle emesse a cui manca lo scarico di un prelievo
> * [dbops.vw_ddt_trasferimenti_consegnati_senza_arrivo](/dbzero/dbops/views/vw_ddt_trasferimenti_consegnati_senza_arrivo) — trasferimenti consegnati a cui manca l'arrivo di un prelievo

---

### 🎯 Scopo Principale

Dice **da dove esce la merce** di una riga di bolla: quanta, da quale lotto, con quale seriale, da quale
ubicazione. La riga è l'unità **commerciale** (prezzo, IVA, legame all'ordine, reso, fattura); il prelievo è
l'unità **fisica**. Trenta pezzi possono uscire venti dal lotto A e dieci dal lotto B: si scrivono due prelievi
sulla stessa riga, invece di spezzare la riga e con lei il prezzo e il legame all'ordine.

Da ogni prelievo nasce **un movimento di magazzino**: un prelievo, uno scarico. Il movimento dichiara come origine la bolla
(`DDT_VENDITA`), e porta la riga e il prelievo come dettaglio. Una bolla di trasferimento ne genera due, l'uscita e l'arrivo, e
l'arrivo usa `ubicazione_arrivo_id`.

Per la merce semplice (niente lotto, seriale né ubicazioni) l'operatore non scrive prelievi: il verbo
dell'emissione li crea da sé.

---

### Che cosa si preleva: la regola del kit

Si muove ciò che il magazzino gestisce, **al livello più alto, mai entrambi**:

* un prelievo **senza componente** muove l'articolo della riga, che dev'essere gestito a magazzino;
* un prelievo **con componente** (`ddt_riga_componente_id`) muove un componente del kit: il componente è di quella
  riga ed è gestito, e l'articolo della riga **non** lo è (se lo fosse, si preleverebbe la riga).

La giudica `vendite.trgfn_ddt_righe_prelievi_guard` (`E_DDT_PRELIEVO_INCOERENTE`, col numero di riga e la regola
violata). Lotto, seriale e ubicazione rispetto all'articolo e al magazzino li giudica la check dell'emissione
(`script.fn_check_ddt_merce`, con `script.fn_check_riga_magazzino`); lotto e seriale sono della stessa azienda della
bolla (`script.trgfn_guard_riferimento_stesso_emittente`).

---

### Che cosa è fermo, e chi lo dice

| Che cosa | Chi | Fase | Codice |
| --- | --- | --- | --- |
| il prelievo non cambia riga né componente: si toglie e se ne scrive un altro | il lucchetto delle colonne (`dbops.automation_lock_columns`, `ddt_riga_id`, `ddt_riga_componente_id`) | `a03` | `E_DDT_PRELIEVO_RIGA_IMMUTABILE` |
| i prelievi si scrivono, si cambiano e si tolgono solo con la bolla in bozza; l'ubicazione di arrivo si compila anche in EMESSO e SPEDITO | `vendite.trgfn_doc_righe_lock_fuori_bozza` | `a05` | `E_RIGA_DOC_NON_BOZZA` |
| la riga e il componente esistono | `script.trgfn_padri_esistenti` | `a09` | `E_PADRE_INESISTENTE` |
| la regola del kit | `vendite.trgfn_ddt_righe_prelievi_guard` | `a10` | `E_DDT_PRELIEVO_INCOERENTE` |

Il form legge le due colonne ferme da `dbops.vw_non_editable_fields`.

⚠️ **La porta di manutenzione** del lucchetto (`zeroerp.allow_lock_columns_override`) apre anche la riga del
prelievo. I lettori non ne risentono: lavorano su bolle fuori bozza, dove la `a05` ferma i prelievi e la porta del
lucchetto non la apre.

---

### Vincoli

* `qta` è positiva e finita; con un seriale (`asset_id`) è 1.
* `uq_ddt_righe_prelievi_posizione`: sulla stessa riga, per lo stesso componente, la stessa posizione (lotto,
  seriale, ubicazione) compare una volta sola (`NULLS NOT DISTINCT`).
* Togliendo la riga o il componente se ne vanno i suoi prelievi (`ON DELETE CASCADE`).

---

### Chi la legge

* l'emissione, nel verbo `vendite.fn_cambia_stato_ddt`: la conferma `script.fn_check_ddt_merce` (i prelievi coprono
  la merce), poi i prelievi automatici della merce semplice (da `vendite.fn_ddt_merce_da_movimentare`), poi
  `vendite.fn_posta_ddt`, un movimento per prelievo. All'annullo lo stesso verbo storna;
* il reso, che rientra sulla merce uscita (`vendite.fn_reso_merce_da_rientrare`, `script.fn_check_reso_merce`);
* i presidi `dbops.vw_ddt_emessi_senza_scarico` e `dbops.vw_ddt_trasferimenti_consegnati_senza_arrivo`.

---

### Test

* `db/pgtap/vendite/test-ddt-magazzino-testata-v1.sql` — un prelievo su una riga non gestita è rifiutato (6); un
  prelievo che cambia riga lo ferma il lucchetto, prima della regola del kit (10).
* `db/pgtap/vendite/test-righe-e-componenti-debiti-residui-v1.sql` — la bozza la dice il building block, non il guard, e parla prima (20).
* `db/pgtap/magazzino/test-ddt-scarico-v1.sql` — all'emissione uno scarico per prelievo, il prelievo automatico
  della merce semplice, lo storno all'annullo.

---

### Note di migrazione

* 2026-09-28 — nasce col lotto 3 del magazzino (brief-db-magazzino-lotto-3-scarico-da-ddt, D-L3-b, D-L3-d, D-L3-f):
  la riga commerciale e il prelievo fisico si separano.
* 2026-10-08 — la regola «solo in bozza, salvo l'arrivo» passa dal guard al building block
  `vendite.trgfn_doc_righe_lock_fuori_bozza`.
* 2026-12-08 — riga e componente entrano nel lucchetto delle colonne, col codice
  `E_DDT_PRELIEVO_RIGA_IMMUTABILE`; il guard tiene la sola regola del kit, in `a10`
  (brief-db-immutabilita-parla-per-prima, giro 4b).

---

{% include-markdown "signature-core.md" %}
