## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_saldi_rate`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — il piano delle rate, letto per intero
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il registrato, diretto o senza rata
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — il dichiarato, diretto o senza rata
>
> Approfondimento viste:
>
> * [pagamenti.vw_saldi_rate](/dbzero/pagamenti/views/vw_saldi_rate) — la porta dello scadenzario: tutte le rate visibili
> * [pagamenti.vw_rate_fuori_capienza](/dbzero/pagamenti/views/vw_rate_fuori_capienza) — la chiama una volta sull'insieme dei candidati
> * [vendite.vw_fatture_scadenze_lista](/dbzero/vendite/views/vw_fatture_scadenze_lista) — l'identità delle rate, senza saldi: chi la legge li chiede al nucleo
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_saldi_rate_con_ipotesi](/dbzero/pagamenti/funzioni/fn_get_saldi_rate_con_ipotesi) — il nucleo: la stessa formula, con in più le righe che chi chiede sta per scrivere
> * [pagamenti.fn_get_saldo_rata](/dbzero/pagamenti/funzioni/fn_get_saldo_rata) — la porta a un elemento: controllo del parametro ed `E_RATA_NON_TROVATA`
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — il guard di capienza, che ci arriva dalla porta a un elemento
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) — il saldo del documento, sugli stessi importi
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la regola dei saldi, per chi non è tecnico

---

### 🎯 Scopo Principale

La funzione **`pagamenti.fn_get_saldi_rate`** restituisce, per un insieme di rate, saldo,
dichiarato, incassato e presenza di movimenti, imputando alle rate anche i movimenti e le righe
senza rata. La formula è scritta una volta, in forma set-based, in
[`fn_get_saldi_rate_con_ipotesi`](/dbzero/pagamenti/funzioni/fn_get_saldi_rate_con_ipotesi), che
questa chiama senza ipotesi: sono i saldi sui fatti che ci sono. Questa pagina descrive la
formula, e «il nucleo» qui sotto è lei.

| Colonna | Domanda |
| --- | --- |
| `saldo` | quanto manca ancora da **registrare** su questa rata |
| `in_lavorazione` | quanto è già stato **dichiarato** e non ancora registrato |
| `incassato` | quanto di ciò che è registrato è **denaro davvero arrivato** |
| `has_movimenti` | se almeno un movimento ha toccato la rata, anche solo con una quota imputata |

Il significato delle colonne è quello della porta a un elemento
([`fn_get_saldo_rata`](/dbzero/pagamenti/funzioni/fn_get_saldo_rata)), che questa scheda non
ripete.

---

### ⭐ Una formula, tre porte

Le porte sono tre e leggono tutte questo nucleo:

* [`fn_get_saldo_rata`](/dbzero/pagamenti/funzioni/fn_get_saldo_rata), per una rata sola;
* [`vw_saldi_rate`](/dbzero/pagamenti/views/vw_saldi_rate), per lo scadenzario;
* la chiamata con l'array degli id della pagina, dal backend.

Una porta per rata, a tre letture, regge su una fattura; su uno **scadenzario** (tutte le rate
aperte, e «aperta» *è* un predicato sul residuo) sono N × 3 letture prima di poter filtrare. Uno
scadenzario è il perimetro intero per costruzione.

Le tre porte leggono lo stesso nucleo, quindi **non possono divergere** fra loro: due sedi del
residuo divergono alla prima regola nuova, e sono numeri su cui si sollecita un cliente.

Il saldo del **documento** lo calcola
[`fn_get_saldi_fatture`](/dbzero/pagamenti/funzioni/fn_get_saldi_fatture), che somma gli stessi
importi: che cosa è registrato, che cosa è cassa e che cosa è in lavorazione è scritto una volta, in
[`fn_get_importi_fatture`](/dbzero/pagamenti/funzioni/fn_get_importi_fatture). Qui si aggiunge solo
l'imputazione alle rate.

---

### ⭐ I movimenti senza rata si imputano alle rate

Il saldo di una **fattura** somma i movimenti per `fattura_id`. Se il saldo di una rata contasse
solo i movimenti che la **nominano**, un incasso registrato «sulla fattura, senza rata» (il fondo
fattura lo scrive sempre così, e l'operatore può farlo dal lookup) abbasserebbe il saldo del
documento e **non** quello delle rate: una fattura a rata unica pagata senza rata avrebbe saldo
documento 0 e saldo rata 100. È il punto cieco della rata, e il nucleo lo chiude con una regola
derivata, che nessuno scrive: lo stato della rata si calcola, non si registra.

* I movimenti attivi del documento **senza** `scadenza_id` si attribuiscono alle sue rate in
  ordine di `data_scadenza` (poi `numero_rata`, `id`), fino alla capienza di ciascuna al netto
  dei movimenti diretti; **l'ultima rata assorbe l'eccedenza**, così, su un documento che ha
  rate, la somma dei saldi delle rate è uguale al saldo del documento.
* Lo stesso, in un secondo stadio, per le righe postabili senza rata (`in_lavorazione`): così il
  guard di capienza vede lo spazio che il documento conosce anche **prima** del posting (la riga
  del fondo è in lavorazione finché non si registra).
* `incassato` segue l'imputazione in proporzione, e la somma delle rate è l'incassato del
  documento. Se i movimenti senza rata si annullano fra loro non c'è niente da imputare: la loro
  cassa e la loro traccia restano sulla prima rata.
* Il verso è quello del **documento**: su una nota di credito le rate sono negative e la capienza
  si misura in valore assoluto.
* Un importo di **verso contrario** (un rimborso, una compensazione) toglie prima l'eccesso dalle
  rate pagate **oltre il dovuto**, dalla più vecchia; solo ciò che avanza va sulla **prima** rata,
  dove resta visibile come anomalia. Su rate da 50 e 50 con 80 sulla seconda, un rimborso di 20 dà
  50 e −10: la prima non c'entrava. Vale anche per un importo solo dichiarato, così la rata
  risponde lo stesso prima e dopo la registrazione.

⚠️ Se l'importo contrario supera l'eccesso, la parte che avanza va sulla prima rata in entrambi gli
stadi, ma il resto dell'imputazione riparte da ciò che lo stadio precedente ha lasciato: con altre
righe senza rata in lavorazione, la divisione fra le rate può cambiare alla registrazione. La somma
no.

⚠️ **L'ordine dei fatti conta, ed è una scelta.** Su un piano 30/70 un acconto di 20 senza rata
va sulla rata 1; una riga diretta da 30 sulla rata 1 che arriva *dopo* trova 10, e il guard la
respinge coi numeri. Nell'ordine inverso l'acconto scivola sulla rata 2. Non è un difetto: il
picker delle rate mostra **esattamente** i numeri del nucleo, quindi l'operatore vede «10» e il
guard accetta «10». Far accettare al guard ciò che il picker non mostra sarebbe la divergenza fra
suggerimento e rifiuto che le linee guida vietano. La forzatura a due tempi resta la via per il
caso vero.

---

### ⛔ L'array è obbligatorio, e nullo vuol dire nessuna rata

`p_scadenza_ids` si filtra con un confronto `= ANY` nudo: un array nullo restituisce **zero
righe**, non «tutte». ⛔ Non si scrive il «nullo = tutte» con un `p IS NULL OR …`: provato con
`EXPLAIN`, dentro un `LATERAL` o con un parametro plpgsql in piano generico il ramo `IS NULL` non
si piega, e l'`OR` diventa una scansione intera dei movimenti per rata, sul percorso del guard di
capienza. Per tutte le rate c'è `vw_saldi_rate`, che costruisce l'array.

Per imputare servono **tutte** le rate del documento: il nucleo legge il piano intero dei
documenti delle rate chieste e restituisce solo le chieste.

Una rata **senza movimenti torna lo stesso**, con `has_movimenti = false`: senza, il picker
perderebbe le rate mai toccate.

`p_escludi_contabile_riga_id` toglie la riga che sta scrivendo, diretta o senza rata: «quanto
spazio c'era prima di me».

---

### ⭐ Non solleva di suo, e somma ciò che chi legge vede

È `STABLE` e `LANGUAGE sql`, e nel suo corpo non c'è nessun errore: una rata invisibile è zero
righe, e a dire `E_RATA_NON_TROVATA` è la porta a un elemento. Gira con i privilegi di chi
legge: somma ciò che chi legge vede, e le tabelle lette hanno la row security. Le funzioni
delle policy possono sollevare a loro volta (per esempio `script.fn_utente_di_sessione`, se la
sessione non ha un utente), e quell'errore arriva al chiamante attraverso il nucleo.

`has_movimenti` è vero se la rata ha almeno un movimento diretto, oppure se le è stata imputata
una quota diversa da zero. Movimenti senza rata che si annullano fra loro lo accendono sulla prima.

---

### ⚠️ Che cosa oggi non copre

* **Un documento senza rate resta fuori.** Un documento a totale zero non ha rate, ma può
  ricevere movimenti e righe senza rata: il nucleo non li vede, e la somma dei saldi delle
  rate (zero rate, zero) non è il saldo del documento.
* **`in_lavorazione` per la veste del cliente è sempre zero.** Il cliente legge i movimenti delle
  sue fatture, quindi saldo e incassato sono veri; le righe contabili restano interne.

---

### Test

* `db/pgtap/pagamenti/test-fn-get-saldi-rate-v1.sql` — le tre porte danno gli stessi numeri; una
  rata mai toccata torna lo stesso; un array nullo dà zero righe. I casi dell'imputazione sono
  **costruiti**: rata unica pagata senza rata → 0; acconto distribuito per scadenza su tre rate;
  somma delle rate = documento; la riga in lavorazione occupa lo spazio e il guard la vede; il
  verso contrario resta visibile sulla prima; l'esclusione vale anche su una riga senza rata;
  l'eccedenza resta sull'ultima; `vw_saldi_rate` coincide col nucleo e legge con i diritti di chi
  la interroga.
* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — il verso contrario registrato e dichiarato,
  due rate oltre il dovuto, l'arrotondamento dell'incassato, i movimenti che si annullano, e la
  somma delle rate uguale al documento su ogni colonna.
* `db/pgtap/rls/test-rls-movimenti-cliente-v1.sql` — il saldo della rata con la veste del cliente.

---

### Note di migrazione

* 2026-09-17 — nasce come nucleo set-based dei saldi delle rate, e `fn_get_saldo_rata` ne
  diventa la porta a un elemento. Fino ad
  allora il saldo di una rata aveva una porta sola, per rata, in plpgsql a tre letture.
* 2026-09-17 — lo stesso giorno arriva l'imputazione derivata dei movimenti e delle righe senza
  rata. Prima la rata contava solo i movimenti che la
  nominavano, e la rata di una nota di credito avrebbe contato due volte il credito riportato.
* 2026-12-15 — la formula passa in `fn_get_saldi_rate_con_ipotesi`, e questa la chiama senza
  ipotesi. Firma e risultati non cambiano.
* 2026-12-15 — revisione pagamenti, giro 4: un importo senza rata di verso contrario toglie prima l'eccesso
  dalle rate oltre il dovuto (prima andava tutto sulla prima rata), e rate e documento leggono gli
  stessi importi.

---

{% include-markdown "signature-core.md" %}
