## 📘 Documentazione Concettuale – Funzione `vendite.fn_svuota_fatture_by_ids`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia: svuota e poi cancella la testata
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il recupero dei numeri: svuota e tiene la testata
> * [vendite.fn_riporta_fatture_in_bozza](/dbzero/vendite/funzioni/fn_riporta_fatture_in_bozza) — il ritorno in bozza: svuota e tiene la testata
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) · [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) — i due guard, uno per regola
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset, che questa funzione accende
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Svuota un gruppo di fatture e riporta indietro tutto ciò che avevano consumato: storno dell'arrotondamento, fondi,
attività fatturate (che tornano libere), note, riepiloghi, righe, diario. **Non cancella la testata**, e non tocca
il legame col lotto: questo lo decide chi chiama.

È il pezzo in comune fra tre operazioni che prima dello svuotamento sono diverse e dopo anche:

| Regola | Chi la usa | Prima di svuotare | Dopo |
| --- | --- | --- | --- |
| `PULIZIA` | la pulizia, per «riporta in lavorazione», l'annullo del lotto, «togli la fattura» | il guard dei legami della pulizia | chi chiama cancella legame e testata |
| `RECUPERO` | il ritorno in bozza delle fatture (`vendite.fn_riporta_fatture_in_bozza`): la procedura di recupero dei numeri, e le porte del reset quando una fattura si conserva | il guard del recupero; le fatture devono essere già senza numero, senza tentativi SDI e in bozza | la testata resta nel lotto. In più si tolgono scadenze, indirizzi, intestazione, rettifiche e stampe in coda, e gli importi della testata tornano vuoti |
| `CORREZIONE` | l'apertura di una correzione (`vendite.fn_apri_correzione_fattura`) | i legami che fermano il recupero; la fattura deve essere in bozza e avere una correzione aperta. Tiene il numero e i tentativi SDI già partiti | la testata resta vuota, con le note di testata scritte a mano |

Il gruppo si svuota **in una chiamata sola**: una nota di credito e la sua fattura possono stare in due lotti, e i
legami fra loro si giudicano sul gruppo intero.

---

### Chi la chiama

Le fatture si bloccano per prime, poi l'ambito dell'arrotondamento: lo stesso ordine del ricalcolo dei totali, così
un ricalcolo in corso finisce prima che se ne legga il contributo. Dal saldo esce il contributo intero, precedente
più attuale.

È **riservata al proprietario**: l'applicazione non la può eseguire. Non chiede permessi e non guarda il
perimetro: ci arriva solo chi è già passato da un verbo. Accende la porta del reset mentre lavora e la spegne
prima di uscire.

---

### Output

Tre contatori: righe cancellate, attività liberate, attività rimesse da emettere.
