## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_periodicita_articolo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_kit](/dbzero/vendite/tabelle/listini_kit) — la periodicità di un kit
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la periodicità di un articolo semplice
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_quote_fisse](/dbzero/vendite/funzioni/fn_listino_quote_fisse) — il ritmo di ogni quota fissa
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — gli addebiti dei contratti
> * [script.trgfn_righe_default_periodicita_da_listino](/dbzero/script/funzioni/trgfn_righe_default_periodicita_da_listino) — la proposta su una riga a canone
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — la proposta di «Aderisci»
> * [vendite.fn_prezzo_listino_a_periodicita](/dbzero/vendite/funzioni/fn_prezzo_listino_a_periodicita) — la conversione del prezzo
> * [script.fn_check_versione_listino_attivabile](/dbzero/script/funzioni/fn_check_versione_listino_attivabile) — la quota fissa senza periodicità
> * [vendite.fn_articolo_quota_fissa_a_canone](/dbzero/vendite/funzioni/fn_articolo_quota_fissa_a_canone) — quando la periodicità è dovuta
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la periodicità sul listino
> * [Gestione contratti](/guide/gestione-contratti) — il canone

---

### 🎯 Scopo Principale

Dice la periodicità con cui un articolo si addebita su una versione di listino, che sia un kit o un articolo semplice. Se il listino non la dice,
non risponde niente.

---

### Dove la trova

* Per un **kit**, nella sua riga di `vendite.listini_kit`.
* Per gli altri, sulla **riga di listino** accesa. Se l'articolo ha più righe, in unità diverse, vale la prima che ha la periodicità.

---

### ⭐ Una sede sola, perché i posti sono due

La periodicità serve a cose diverse: il ritmo di una quota fissa, la proposta a chi aderisce, il periodo a cui vale il prezzo da convertire, il
controllo all'attivazione della versione. Se ognuno la leggesse da sé, qualcuno si dimenticherebbe dei kit, e un kit di quota fissa non si
addebiterebbe.

---

### Che cosa non dice

Non dice se l'articolo **deve** avere una periodicità: lo dice `vendite.fn_articolo_quota_fissa_a_canone`. Non guarda se la versione è in vigore:
la sceglie chi chiama.

Legge col perimetro di chi chiede.

---

### Test

* `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — il kit dalla sua riga, la quota dalla riga di listino, l'attivazione fermata.

---

### Note di migrazione

* 2026-10-31 — nasce con la tabella dei kit; prima la periodicità si leggeva in due posti, e solo dalla riga di listino.

---

{% include-markdown "signature-core.md" %}
