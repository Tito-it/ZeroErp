## 📘 Documentazione Concettuale – Funzione `vendite.fn_posta_ddt`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — da dove legge che cosa si muove
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — dove scrive
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — l'unico che la chiama
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la scrittura di un movimento, coi suoi controlli
> * [magazzino.fn_consuma_blocchi](/dbzero/magazzino/funzioni/fn_consuma_blocchi) — la merce bloccata per il destinatario
> * [vendite.fn_ddt_beneficiario](/dbzero/vendite/funzioni/fn_ddt_beneficiario) — per chi esce la merce
> * [vendite.fn_posta_reso](/dbzero/vendite/funzioni/fn_posta_reso) — la gemella del reso
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — uscite, arrivi e costo

---

### 🎯 Scopo Principale

Scrive nel registro di magazzino i movimenti di una bolla, uno per prelievo: le uscite quando si emette, gli arrivi quando un trasferimento si consegna.

Restituisce i movimenti scritti, ognuno col suo prelievo.

---

### Le due fasi

| | Uscita, all'emissione | Arrivo, alla consegna di un trasferimento |
| --- | --- | --- |
| magazzino | quello di partenza | quello di arrivo |
| causale | quella collegata alla causale di trasporto | arrivo da trasferimento |
| ubicazione | da dove si prende | dove si mette |
| data | la **data della bolla** | il momento della consegna |
| costo | quello della merce che esce | lo stesso dell'uscita gemella |

L'uscita e l'arrivo di un trasferimento portano lo stesso identificativo di viaggio. Nel mezzo la merce è in viaggio: fuori da un magazzino, non ancora nell'altro.

---

### ⭐ Un movimento per prelievo, e sa da dove viene

Il movimento dichiara come origine la bolla, e porta la riga e il prelievo come dettaglio. È ciò che permette all'annullo di stornare esattamente ciò che la bolla ha scritto, e al reso di riprendere la
merce dal lotto e dal costo giusti.

---

### La merce bloccata per il destinatario

L'uscita è **per** qualcuno. I blocchi messi per il destinatario della bolla non la fermano: sono per lui, e l'uscita li consuma, dal più vecchio. I blocchi messi per altri la fermano. Un trasferimento non è
per nessuno, e li rispetta tutti.

---

### ⛔ Non decide e non controlla

Non guarda lo stato della bolla, non crea prelievi, non chiede se la merce basta. **Quando** scrivere lo decide il verbo di stato, che ha già controllato; l'ultima rete è la scrittura del movimento, che
rifiuta ciò che non torna.

Per questo è riservata: l'applicazione non può chiamarla. Chiamata da sola scriverebbe uno scarico per una bolla che non è stata emessa.

Prima di scrivere il primo movimento prende i lucchetti di tutta la merce della bolla, così due bolle che si emettono insieme non si fermano a vicenda a metà.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — bolla o fase non valide, una bolla che non muove merce, un arrivo su una bolla che non è un trasferimento. È un errore di chi chiama, non dell'operatore.
* `E_DDT_NOT_FOUND` — la bolla non c'è.
* `E_SORG_CONF` — manca dalla configurazione il tipo di sorgente della bolla.

Gli altri vengono dalla scrittura del movimento: la giacenza, i blocchi, il giorno chiuso.

---

### Test

* `db/pgtap/magazzino/test-ddt-scarico-v1.sql` — uno scarico per prelievo, con la provenienza, e lo storno.
* `db/pgtap/magazzino/test-ddt-trasferimento-v1.sql` — uscita e arrivo, allo stesso costo.
* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — i blocchi del destinatario.
* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — l'applicazione non la esegue.
* `db/pgtap/magazzino/test-registro-non-nomina-i-consumatori-v1.sql` — sta fra le vendite, non nel magazzino.

---

### Note di migrazione

* 2026-09-28 — nasce con lo scarico dalla bolla (brief-db-magazzino-lotto-3-scarico-da-ddt).
* 2026-10-01 — passa da `magazzino` a `vendite`: il registro non conosce chi lo usa (brief-db-magazzino-registro-anello-interno).

---

{% include-markdown "signature-core.md" %}
