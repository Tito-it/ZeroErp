## 📘 Documentazione Concettuale – Vista `vendite.vw_resi_righe_dettaglio`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — le righe
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — la testata, da cui passa il perimetro
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni di riga, frecce comprese
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) — la coda delle riconsegne
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — la coda degli accrediti
>
> Approfondimento funzioni:
>
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — quanto resta da riconsegnare
> * [vendite.fn_resi_riga_accreditato_partita](/dbzero/vendite/funzioni/fn_resi_riga_accreditato_partita) — quanto è già accreditato
> * [script.fn_check_accredito_annullabile](/dbzero/script/funzioni/fn_check_accredito_annullabile) — perché l'accredito non si annulla
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — il verbo dietro quel pulsante
> * [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile) — perché una freccia è spenta
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — il verbo delle frecce
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — la sezione della riga
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — righe, note e frecce

---

### 🎯 Scopo Principale

Le righe di un reso come le mostra il suo dettaglio: l'articolo, le quantità, quanto è stato rispedito o rinunciato, quanto è stato accreditato e quali azioni sono bloccate.

La legge il backend per il dettaglio del reso, ed è la vista della lista configurabile delle righe (`vendite.reso_righe`): il catalogo delle liste ne controlla le colonne.

---

### ⚠️ La vista mostra, chi legge filtra

Se la riga è attiva è una **colonna**, non un filtro nascosto. Anche l'ordine lo sceglie chi legge. Una vista di dettaglio che tacesse delle righe darebbe un conteggio diverso da quello della tabella senza che niente lo dica.

---

### La riconsegna

Ci sono la quantità rispedita, quella rinunciata, quella che resta, e uno stato calcolato:

| Stato | Significato |
| --- | --- |
| `DA_RICONSEGNARE` | non è stato ancora fatto niente |
| `PARZIALE` | una parte è rispedita o chiusa, e ne resta |
| `COMPLETATA` | tutto rispedito |
| `RINUNCIATA` | non resta niente, e almeno una parte è stata chiusa con una rinuncia |

È vuoto se il tipo di reso non prevede la riconsegna. La regola è la stessa di `vendite.vw_resi_da_riconsegnare`, che però mostra solo le righe ancora da lavorare: le ultime due si vedono solo qui. La regola è scritta in tutte e due le viste, che cambiano insieme.

⚠️ Lo stato non guarda se il reso è confermato: su una bozza per riconsegna dice già `DA_RICONSEGNARE`.

---

### L'annullo dell'accredito vive qui

Una riga accreditata per intero esce dalla coda degli accrediti nel momento del verbo. Per lei il pulsante «Annulla l'accredito» può stare solo sulle righe del reso.

`annullo_blocco_codice` dice perché è spento. Vuoto: l'annullo è ammesso. Altrimenti:

| Valore | Significato |
| --- | --- |
| `NESSUN_ACCREDITO` | non c'è niente da annullare |
| `FUORI_PERIMETRO` | alcune rettifiche non si vedono coi permessi di chi guarda |
| `RETTIFICA_EMESSA` | almeno una rettifica è già emessa, o è agganciata a una fattura o a un lotto |

⭐ Il motivo viene da `script.fn_check_accredito_annullabile`, la stessa funzione che ferma il verbo: pulsante e rifiuto non possono dire cose diverse.

Anche la quota già accreditata viene dalla sua funzione e non da una somma rifatta qui: su un kit ogni componente porta la stessa quota, e sommarle la moltiplicherebbe.

---

### Le frecce

Quattro colonne dicono perché la freccia «su» o «giù» è spenta, le stesse di preventivo, ordine e bolla: la riga è la prima della sua sezione (`GIA_IN_CIMA`), o l'ultima (`GIA_IN_FONDO`). Vuoto vuol dire accesa.

Il motivo è quello della check che il verbo dello scambio solleva. La vicina si cerca fra tutte le righe, attive o no, e i buchi della numerazione non contano. Un reso di soli articoli ha una sezione sola.

«Solo in bozza» non è un motivo di queste colonne: lo dice la capability del documento.

---

### ⭐ Il perimetro

Vale la policy di chi legge (`security_invoker`), su tutte le tabelle che la vista incontra. Le righe e la testata del reso hanno la stessa regola, quella dell'azienda del reso.

La vista passa comunque dalla testata: un oggetto del database dev'essere sicuro da solo, perché chi lo userà domani non sa che cosa controllava chi lo usa oggi.

---

### ⭐ Codici in riga, non capability per riga

Le liste spengono i pulsanti con i codici che hanno già in riga, mai con una chiamata di capability per ogni riga. È il motivo per cui i blocchi escono come colonne. L'interfaccia traduce il codice in una frase.

Le funzioni che li calcolano si valutano una volta per riga e il risultato si riusa nelle colonne che ne dipendono.

---

### Test

* `db/pgtap/vendite/test-vw-resi-righe-dettaglio-v1.sql` — le colonne, `security_invoker`, il perimetro, nessun filtro nascosto, il motivo uguale a quello della check.
* `db/pgtap/vendite/test-righe-scambio-vicina-v1.sql` — le frecce.

---

### Note di migrazione

* 2026-08-25 — nasce: le righe del reso erano l'unico dettaglio di documento scritto nel backend, e ogni colonna calcolata andava aggiunta due volte.
* 2026-09-28 — è la vista della lista configurabile delle righe (brief-db-liste-righe-documento).
* 2026-12-09 — arrivano le quattro colonne delle frecce.

---

{% include-markdown "signature-core.md" %}
