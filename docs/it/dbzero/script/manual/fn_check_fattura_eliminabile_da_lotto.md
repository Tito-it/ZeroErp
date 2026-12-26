## 📘 Documentazione Concettuale – Funzione `script.fn_check_fattura_eliminabile_da_lotto`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il legame fra la fattura e il lotto (motivo 2)
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — la soglia del congelamento fiscale della fattura (motivo 3)
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — la fase del lotto, già letta come pre-fiscale o no (motivo 1)
>
> Approfondimento funzioni:
>
> * [vendite.fn_elimina_fattura_da_lotto](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto) — il verbo che la chiama e rifiuta col primo motivo
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — toglie un documento dal giro passando dal verbo, fattura per fattura
> * [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — la forma plurale, sul lotto intero
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — i motivi 5, 6 e 7, letti dai legami della fattura
> * [vendite.fn_fatture_legami](/dbzero/vendite/funzioni/fn_fatture_legami) — i legami che quella check legge
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — chi può uscire da un lotto, e la porta del reset

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di togliere una fattura da un lotto; se la fattura si può togliere, risponde con un
elenco vuoto.

Togliere una fattura dal lotto vuol dire cancellarla. La risposta serve al verbo che la toglie, che rifiuta col primo
motivo, e alla lista delle fatture del lotto nel backend, che per ogni riga legge il primo motivo e spegne l'azione con
quella frase. La funzione non scrive e non solleva errori di dominio.

---

### I motivi, in ordine

| Ordine | `reason` | Codice | Quando |
| --- | --- | --- | --- |
| 1 | `STATO_LOTTO_NON_PRE_FISCALE` | `E_LOTTO_NON_PRE_FISCALE` | il lotto è oltre il pre-fiscale |
| 2 | `FATTURA_NON_COLLEGATA` | `E_FATTURA_NON_COLLEGATA_AL_LOTTO` | la fattura non appartiene a quel lotto |
| 3 | `FATTURA_NON_PRE_FISCALE` | `E_FATTURA_GIA_FISCALE` | la fattura è oltre il pre-fiscale |
| 4 | `FATTURA_NUMERATA` | `E_FATTURA_GIA_NUMERATA` | la fattura ha già un numero |
| 5 | `RIGHE_RETTIFICATE` | `E_FATTURE_RIGHE_RETTIFICATE` | su una riga della fattura è già registrato un accredito |
| 6 | `PLAFOND_CONSUMATO` | `E_FATTURE_PLAFOND_CONSUMATO` | la fattura ha già mosso il plafond di una dichiarazione d'intento |
| 7 | `LEGAMI_FERMANO` | `E_FATTURE_LEGAMI_FERMANO` | la fattura ha un altro legame che la pulizia non toglie: incasso, distinta, riporto, fondo dato a un'altra fattura |

Ogni motivo porta nei `valori` ciò che riempie la frase del suo codice: la fase del lotto per il motivo 1, l'id della
fattura per il 2, lo stato della fattura per il 3, il suo numero per il 4, il conteggio per il 5 e il 6. Il verbo
solleva il primo motivo con `script.fn_raise_primo_motivo_se_presente`, che la frase la compone da lì.

---

### Il confine è lo stesso del lotto intero: non ancora numerato

Una fattura si toglie finché il lotto è pre-fiscale, cioè anche quando è emesso e non ancora numerato: è lo stesso
confine del ritorno in bozza del lotto intero. Il motivo 1 legge il derivato `pre_fiscale` di `vendite.vw_lotti_fase`,
che è già fail-closed: un lotto con lo stato non risolvibile blocca.

Il motivo 3 è il cancello fiscale della singola fattura: una fattura già congelata resta intoccabile anche se il lotto
che la contiene sarebbe aperto. Legge il flag `congela_fiscale` del suo stato, e una fattura con lo stato non
risolvibile conta come congelata.

---

### ⚠️ Il motivo 4 è ridondante di proposito

Una fattura pre-fiscale non ha numero, quindi il motivo 3 basterebbe. Il 4 resta: cancellare una fattura numerata
aprirebbe un buco irreparabile nella numerazione fiscale, e su un danno che non si ripara si guarda il fatto, il numero,
non lo stato che dovrebbe implicarlo. Non va semplificato via.

---

### I motivi 5 e 6 pesano di più qui che sul lotto intero

Questa è la porta più esposta delle tre del reset: lavora su una fattura e la ammette anche a lotto emesso, cioè proprio
nello stato in cui può già esserci un accredito registrato o un plafond consumato, entrambi prima della numerazione. Il
motivo sul numero non li copre.

Le due domande vivono in una sede sola, `script.fn_check_fatture_legami_fermano_pulizia`, condivisa con le altre porte
e con la pulizia delle fatture: legge i legami della fattura e dà i suoi motivi (5, 6 e 7) in una chiamata, in quest'ordine. Qui il
gruppo è la fattura sola, quindi la nota di credito che la rettifica sta sempre fuori, e blocca. La frase dei motivi
6 e 7 invece è di questa porta: la sede parla del lotto al plurale, qui si toglie una fattura sola. La funzione sostituisce
la sola `reason_key` del motivo con quella al singolare (`vendite.lotti.azione_reason.fattura_plafond_consumato`,
`vendite.lotti.azione_reason.fattura_legami_fermano`) e lascia codice, `reason` e dettaglio della sede. I due motivi
li riconosce dal codice; quello delle righe rettificate
passa com'è. È la stessa coppia singolare e plurale che i motivi 3 e 4 hanno con le porte del
lotto.

---

### ⭐ Il PDF superato non ferma «togli la fattura»

La fattura passata da un recupero dei numeri e già stampata esce dal lotto vuota, senza essere cancellata: se i PDF
superati sono l'unica cosa che la ferma, il motivo 7 non esce. Lo dice `vendite.fn_fatture_da_conservare`, chiesta sulla
fattura **sola**: una nota di credito nello stesso lotto resterebbe lì, quindi continua a fermare.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto o fattura assenti o non positivi.
* `E_LOTTO_NON_TROVATO`, `E_FATTURA_NON_TROVATA` — il lotto o la fattura non esistono o non sono visibili.
* `E_LOTTO_NON_PRE_FISCALE`, `E_FATTURA_NON_COLLEGATA_AL_LOTTO`, `E_FATTURA_GIA_FISCALE`, `E_FATTURA_GIA_NUMERATA`,
  `E_FATTURE_RIGHE_RETTIFICATE`, `E_FATTURE_PLAFOND_CONSUMATO` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-elimina-fattura-da-lotto-v1.sql` — il verbo e i suoi rifiuti, righe rettificate comprese.
* `test-soglia-congelamento-sede-unica.sql` — il confine letto dal vocabolario.
* `test-reset-fattura-plafond-consumato-v1.sql` — il motivo del plafond e la sua frase al singolare.
* `test-check-lotto-motivi-valori-v1.sql` — i `valori` dei motivi 1, 2 e 3 accanto al `dettaglio`.

---

### Note di migrazione

* 2026-08-04 — nasce quando togliere una fattura dal lotto diventa cancellarla. Il verbo pretendeva il lotto in bozza;
  il confine passa al lotto non ancora numerato, quello che il frontend già proponeva.
* 2026-08-22 — entra il motivo delle righe rettificate.
* 2026-08-30 — la soglia della fattura si legge dal vocabolario degli stati.
* 2026-08-31 — la lista delle fatture del lotto nel backend comincia a leggerne il primo motivo per ogni riga.
* 2026-09-09 — la fase del lotto si legge da `vendite.vw_lotti_fase`; nessuna decisione cambia.
* 2026-10-04 — entra il motivo del plafond consumato, con la `reason_key` al singolare.
* 2026-12-22 — i motivi portano i `valori` della frase, e il verbo solleva il primo con l'helper comune invece di
  comporre lui il messaggio.
* 2026-12-23 — i motivi 5 e 6 vengono da una check sola, che legge i legami della fattura; le due check di prima, una
  per motivo, sono ritirate. Codici, frasi e ordine restano quelli.
* 2026-12-23 — dalla stessa check arriva il motivo 7, generico, per gli altri legami che fermano. Come il 6 ha la
  `reason_key` al singolare (`vendite.lotti.azione_reason.fattura_legami_fermano`), e porta l'elenco dei legami.
* 2026-12-25 — la fattura recuperata con soli PDF superati si può togliere (deciso da Tid).

---

{% include-markdown "signature-core.md" %}
