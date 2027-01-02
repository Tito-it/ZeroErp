## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_resi_accrediti_guard`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — la tabella che protegge
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga che si rettifica
>
> Approfondimento funzioni:
>
> * [vendite.fn_resi_riga_tetti_accredito](/dbzero/vendite/funzioni/fn_resi_riga_tetti_accredito) — il tetto, letto sopra la policy
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — il verbo, che tiene il tetto della merce
> * [vendite.trgfn_resi_riconsegne_guard](/dbzero/vendite/funzioni/trgfn_resi_riconsegne_guard) — il gemello delle riconsegne
> * [vendite.trgfn_resi_rinunce_guard](/dbzero/vendite/funzioni/trgfn_resi_rinunce_guard) — il gemello delle rinunce

---

### 🎯 Scopo Principale

Impedisce di accreditare di una riga di fattura più pezzi di quanti ne abbia fatturati.

Se una riga ha fatturato 10 pezzi non se ne possono accreditare 11, nemmeno con resi diversi e in momenti diversi: la somma è per riga di fattura, non per riga di reso. È una misura indipendente dal conto della merce. Le due devono concordare, e quando divergono c'è un difetto da guardare.

---

### La riga che il plafond ha coperto in parte

Sta in fattura su due righe e qui conta come una sola: i pezzi fatturati sono la somma, e così gli accrediti.

---

### ⭐ Un tetto solo, e non due

Il tetto della **merce** («non più del dovuto») non sta qui, e non è una dimenticanza. Su un kit la merce si misura in kit e il documento in righe: tre accrediti da un pezzo valgono un kit. Un controllo riga per riga leggerebbe «3» dove la merce dice «1», e rifiuterebbe il secondo componente di un accredito giusto.

Ogni tetto sta dove si può misurare:

| Tetto | Chi | Perché lì |
| --- | --- | --- |
| il documento | questo controllo | è esatto riga per riga, e vale anche contro una scrittura diretta |
| la merce | `vendite.fn_accredita_riga_reso`, come uguaglianza | solo lei conosce l'unità del kit, e sa quando l'operazione è finita |
| lo stesso accredito scritto due volte | un vincolo di unicità | è il doppio clic |

---

### ⚠️ Il tetto si legge sopra la policy

Sotto la policy «non lo vedo» e «non c'è» sono la stessa risposta. Una riga di fattura fuori perimetro darebbe un tetto falso. Per questo la quantità fatturata viene da `vendite.fn_resi_riga_tetti_accredito`, che gira coi permessi del proprietario, e se la riga non c'è risponde zero: il valore che rifiuta.

Il **già accreditato**, invece, si somma con i permessi di chi scrive.

---

### 🔒 I lucchetti

Blocca la riga di reso e gli accrediti già scritti sulle stesse righe di fattura: due resi diversi che accreditano la stessa riga si mettono in fila. Come nei due gemelli, questo protegge anche chi scrive senza passare dal verbo.

---

### Codici errore

* `E_QTA_NON_POSITIVA` — una delle due quantità è vuota, zero o negativa.
* `E_RESO_ACCREDITO_SUPERA_RIGA_FATTURA` — la somma supererebbe i pezzi fatturati dalla riga.

---

### Test

* `db/pgtap/vendite/test-fn-accredita-riga-reso-v1.sql` — non si accredita più di quanto la riga ha fatturato.
* `db/pgtap/vendite/test-accredita-riga-spezzata-plafond-v1.sql` — il tetto sulle due parti insieme.

---

### Note di migrazione

* 2026-08-18 — nasce con la nota di credito dei resi: prima l'unico limite era il conto della merce.

---

{% include-markdown "signature-core.md" %}
