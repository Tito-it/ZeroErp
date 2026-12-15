## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_saldo_fattura`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — i movimenti registrati che abbassano il residuo
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — i due flag che separano la cassa dai trasferimenti
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il totale da pagare del documento
>
> Approfondimento viste:
>
> * [pagamenti.vw_eccedenze_da_sistemare](/dbzero/pagamenti/views/vw_eccedenze_da_sistemare) — l'elenco delle eccedenze, sugli stessi numeri
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_saldo_fattura_contabili](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura_contabili) — il solo dichiarato, con la presenza di righe
> * [pagamenti.fn_get_saldi_fatture](/dbzero/pagamenti/funzioni/fn_get_saldi_fatture) — il nucleo per insiemi, dove sta la formula
> * [pagamenti.fn_get_saldo_rata](/dbzero/pagamenti/funzioni/fn_get_saldo_rata) — la sorella della rata, con la stessa forma
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — il nucleo delle rate, sugli stessi importi
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — ne legge il saldo per misurare l'eccedenza alla conferma
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — chi ne usa il residuo per il fondo fattura
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la regola dei saldi, per chi non è tecnico

---

### 🎯 Scopo Principale

La funzione **`pagamenti.fn_get_saldo_fattura`** restituisce il saldo di una fattura in tre
numeri: quanto manca da registrare, quanto è già dichiarato e non registrato, e quanto di ciò che
è registrato è denaro davvero arrivato. Tenere separate le tre domande è il motivo per cui esiste.

| Colonna | Domanda a cui risponde |
| --- | --- |
| `saldo` | quanto manca ancora da **registrare** su questa fattura: il totale da pagare meno i movimenti attivi |
| `in_lavorazione` | quanto è già stato **dichiarato** e non ancora registrato |
| `incassato` | quanto di ciò che è registrato è **denaro davvero arrivato** |
| `has_movimenti` | se almeno un movimento attivo ha toccato la fattura |

⭐ È la **stessa forma e lo stesso ordine** di
[`fn_get_saldo_rata`](/dbzero/pagamenti/funzioni/fn_get_saldo_rata): documento e rata
rispondono con lo stesso vocabolario.

⭐ È la porta a un elemento: la formula sta nel nucleo
[`fn_get_saldi_fatture`](/dbzero/pagamenti/funzioni/fn_get_saldi_fatture), qui restano il controllo
dei parametri e l'errore sul documento che non c'è. Il nucleo del documento e quello delle rate
sommano gli stessi importi ([`fn_get_importi_fatture`](/dbzero/pagamenti/funzioni/fn_get_importi_fatture)):
la somma delle rate è il saldo del documento, su ogni colonna.

Lo leggono la conferma di una sistemazione (per misurare l'eccedenza), il guard di capienza per
la riga senza rata e `vendite.fn_saldo_sorgente_fondo`.

---

### ⭐ «Incassato» non è «saldato»

Un movimento su un centro di riscossione **interno** (il fondo fattura, la
compensazione) **salda il documento**: il denaro si è mosso davvero, per trasferimento. Ma **in banca non è
entrato niente**.

Chi misura gli incassi sommando tutti i movimenti sta misurando un'altra cosa e non lo sa. Da qui
la terza colonna, che somma **solo** i movimenti il cui centro è di cassa.

⚠️ Un movimento **senza centro** non entra in `incassato`: «canale non dichiarato» non è
«denaro arrivato», e su una misura di cassa si sta dalla parte prudente.

⇒ **Regola d'uso**: qualunque colonna, badge o totale che dica «incassato» deve
dichiarare **quale dei due** è. «Questa fattura è a posto?» si risponde col `saldo`; «quanto è entrato in
banca?» con `incassato`.

---

### ⭐ `in_lavorazione` non si calcola qui

Che cosa è **dichiarato** lo dice una sede sola,
[`fn_get_righe_in_lavorazione`](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione): le righe
contabili in stato *postabile* sotto una testata **non finale**.

Non è pignoleria: due formule per la stessa regola divergono al primo aggiustamento, e sono
numeri su cui qualcuno decide se sollecitare un cliente.

⚠️ E `saldo` e `in_lavorazione` **non si sommano**: sono due stati diversi dello stesso denaro
(promesso, registrato), e sommarli fa perdere di vista quale si sta guardando.

---

### ⭐ Escludere una riga: «quanto c'era prima di me»

`p_escludi_contabile_riga_id`, facoltativo, serve a chi sta correggendo una riga contabile:
chiede il saldo del documento *senza* quella riga, altrimenti si confronterebbe con sé stesso e
leggerebbe come «già dichiarato» l'importo che sta cambiando.

La riga esclusa esce da **entrambi** i conti:

* dal dichiarato;
* dal registrato: il movimento che quella riga ha scritto, se è già stata registrata.

È la stessa forma e lo stesso parametro della sorella
[`fn_get_saldo_rata`](/dbzero/pagamenti/funzioni/fn_get_saldo_rata): lo stesso nome deve
rispondere alla stessa domanda su rata e documento, o il pannello dei saldi direbbe due cose
diverse con le stesse parole. Senza esclusione i numeri sono quelli di sempre.

---

### ⚠️ «Non esiste» e «non la vedi» sono lo stesso errore

La fattura ha la row security: una fattura inesistente e una fuori perimetro danno lo **stesso**
errore, per scelta. Chi ha bisogno della differenza la chiede a una funzione che gira fuori dalla
row security.

Conta solo i movimenti attivi.

ℹ️ Il movimento **da attribuire** (una sospesa registrata, senza fattura né cliente) non entra:
il saldo cerca i movimenti per fattura, e un movimento senza fattura non ne ha nessuna. Entra
quando lo si ripensa verso una fattura: lo storno resta senza fattura, la destinazione è un
movimento nuovo su quella giusta. Lo storno di un movimento sulla fattura invece entra, con
l'importo opposto, e restituisce al residuo ciò che l'originale aveva tolto.

---

### Volatilità

È `STABLE` e `LANGUAGE plpgsql`. Per molti documenti insieme non si chiama riga per riga: si
chiede al nucleo, che li legge in un passaggio.

---

### ⚠️ Che cosa vede la veste del cliente

`saldo`, `incassato` e `has_movimenti` sono veri: il cliente legge i movimenti delle sue fatture.
`in_lavorazione` è **sempre zero**, perché le righe contabili restano interne all'azienda: zero lì
non vuol dire «niente in arrivo», e la colonna non si mostra al cliente.

---

### Codici errore

* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` (`TECNICO`) — `p_fattura_id` nullo o non positivo, oppure
  un'esclusione fornita e non positiva: valori che nessuna interfaccia produce, li produce un
  chiamante rotto.
* `E_FATTURA_NON_TROVATA` (`NON_TROVATO`) — la fattura non esiste, oppure non è visibile.

---

### Test

* `db/pgtap/pagamenti/test-fn-get-saldo-fattura-tre-numeri.sql` — i tre numeri lungo la vita
  di una fattura: una riga pronta entra in `in_lavorazione` senza muovere il residuo, il posting
  su banca abbassa il residuo e alza `incassato`, un movimento su un centro fondo fattura abbassa
  il residuo e **non** tocca `incassato`; `in_lavorazione` coincide con la funzione del solo dichiarato;
  l'esclusione di una riga, pronta o già postata; la quadratura residuo = totale − movimenti; i
  rifiuti dei parametri e della fattura inesistente.
* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — la porta e il nucleo danno gli stessi
  numeri, e la somma delle rate è il documento.
* `db/pgtap/rls/test-rls-movimenti-cliente-v1.sql` — il saldo letto con la veste del cliente.

---

### Note di migrazione

* 2026-02-13 — prima stesura.
* 2026-08-21 — i due `E_GENERICO` passano ai codici registrati.
* 2026-08-25 — da due colonne a quattro. Fino ad allora la
  distinzione fra registrato e incassato esisteva sulla rata e non sul documento, cioè mancava
  proprio al livello che si guarda per primo. Nessun predicato preesistente è cambiato: `saldo`
  e `has_movimenti` rispondevano come prima.
* 2026-09-18 — nasce `p_escludi_contabile_riga_id`:
  l'esclusione «prima di sé» esisteva solo sulla rata, e chi correggeva una riga **senza rata**
  (fondo fattura, riga manuale «fattura sì, rata no») leggeva un dichiarato che contava la riga
  stessa. Cambiando la firma la funzione è stata ricreata, e con lei, identica, la vista
  `vw_eccedenze_da_sistemare` che ne dipende. Nessun numero è cambiato per chi chiama con un
  argomento solo.
* 2026-12-15 — revisione pagamenti, giro 4: diventa la porta a un elemento di `fn_get_saldi_fatture`, e
  `STABLE`. Firma e numeri invariati.

---

{% include-markdown "signature-core.md" %}
