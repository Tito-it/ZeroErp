## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_saldi_rate_con_ipotesi`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — il piano delle rate
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il registrato
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — il dichiarato
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — la porta senza ipotesi, e la spiegazione della formula
> * [pagamenti.fn_get_importi_fatture](/dbzero/pagamenti/funzioni/fn_get_importi_fatture) — gli importi registrati e dichiarati, la base comune col saldo del documento
> * [pagamenti.fn_get_ripensamento_fuori_capienza](/dbzero/pagamenti/funzioni/fn_get_ripensamento_fuori_capienza) — chi la chiama con le ipotesi
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la regola dei saldi, per chi non è tecnico

---

### 🎯 Scopo Principale

È il nucleo dei saldi delle rate: la formula descritta in
[fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate), con un parametro in più per le
righe **ipotetiche**, cioè quelle che chi chiede sta per scrivere. Risponde alla domanda «quanto
spazio ci sarà su questa rata, se scrivo anche queste righe?».

---

### Le righe ipotetiche

`p_righe_ipotetiche` è un elenco di oggetti con `fattura_id`, `scadenza_id` (anche nullo) e
`importo`. Contano fra le righe **in lavorazione**, come se fossero già scritte sotto una distinta
aperta: quelle con la rata vanno sulla loro rata, quelle senza si imputano per scadenza come le
altre. Uno storno è una riga ipotetica con l'importo opposto, e libera spazio.

Con l'elenco nullo non c'è nessuna ipotesi: è la chiamata di `fn_get_saldi_rate`.

⚠️ La funzione non giudica le ipotesi: una rata che non è della fattura indicata non conta su
nessuna rata. La coerenza la chiede chi la chiama.

---

### ⭐ Una formula sola

Chi annuncia un rifiuto prima di scrivere deve dare la stessa risposta del guard che rifiuta. Una
seconda formula «semplificata» divergerebbe al primo movimento senza rata: qui la formula è una, e
cambia solo l'elenco delle righe.

Per tutti gli altri lettori la porta è `fn_get_saldi_rate`: la firma più corta, senza un parametro
che non li riguarda.

---

### Come legge

È `STABLE` e `LANGUAGE sql`, non solleva errori e gira con i privilegi di chi la chiama: somma ciò
che chi legge vede.

Gli importi li riceve da [fn_get_importi_fatture](/dbzero/pagamenti/funzioni/fn_get_importi_fatture),
con una chiamata sola su tutti i documenti delle rate chieste: qui resta l'imputazione.

⭐ Lo stato della distinta di ogni riga viene, attraverso quella funzione, da
[script.fn_get_contabile_stato_origine](/dbzero/script/funzioni/fn_get_contabile_stato_origine), fuori
dalla row security. Una riga si vede anche dall'azienda della sua fattura, la distinta no: letta sotto
la row security, quella riga sparirebbe dal dichiarato e la rata sembrerebbe libera.

---

### Test

* `db/pgtap/pagamenti/test-fn-get-saldi-rate-v1.sql` — la formula, attraverso le sue porte.
* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — il verso contrario nei due stadi, e la somma
  delle rate uguale al documento su tutte le colonne.
* `db/pgtap/pagamenti/test-righe-guard-distinta-vista-dalla-fattura-v1.sql` — la riga vista dalla
  sola fattura conta nel dichiarato.
* `db/pgtap/pagamenti/test-ripensamento-capienza-v1.sql` — le ipotesi: gli storni che liberano, le
  destinazioni che occupano, la riga senza rata che si imputa.

---

### Note di migrazione

* 2026-12-15 — nasce dalla formula di `fn_get_saldi_rate`, con le righe ipotetiche in più.
* 2026-12-15 — revisione pagamenti, giro 3: lo stato della distinta si legge fuori dalla row security.
* 2026-12-15 — revisione pagamenti, giro 4: gli importi vengono da `fn_get_importi_fatture`; un importo senza
  rata di verso contrario toglie prima l'eccesso dalle rate oltre il dovuto.

---

{% include-markdown "signature-core.md" %}
