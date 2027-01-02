## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ordini_gen_numero`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — la tabella su cui è montata
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, che dà la forma del numero
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — il contatore, per registro e per anno
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — i valori con cui un registro nasce
>
> Approfondimento funzioni:
>
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — i passi della numerazione, comuni a tutti i documenti
> * [vendite.trgfn_ddt_gen_numero_emesso](/dbzero/vendite/funzioni/trgfn_ddt_gen_numero_emesso) — la gemella della bolla, in un altro momento
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — il motore che assegna il numero

---

### 🎯 Scopo Principale

Dà il numero all'ordine nel momento in cui nasce, prendendolo dal registro della sua azienda.

Di suo decide solo il **momento**. Come si trova il registro, si conta e si compone il numero lo sa la funzione comune a tutti i documenti.

---

### ⭐ L'ordine nasce numerato, e i buchi si accettano

Non c'è uno stato da aspettare: anche la bozza ha il suo numero. Un ordine creato e poi abbandonato **consuma un numero**, e nella progressione resta un buco.

Per una fattura sarebbe un problema fiscale, per un ordine no. È il motivo per cui i due documenti numerano in momenti diversi.

---

### Che cosa succede

1. Se il numero c'è già, arriva da fuori e non si tocca. Il progressivo resta vuoto: non viene dal contatore.
2. L'azienda si traduce da una convenzione all'altra: l'ordine porta l'emittente fiscale, il registro il soggetto nel suo ruolo.
3. La funzione comune trova il registro, ricava l'anno **dalla data dell'ordine**, prende il progressivo e compone il numero.
4. Numero, progressivo, anno, serie e registro si scrivono **insieme**.

⚠️ Il punto 4 conta: quelle colonne sono la chiave del documento. Scriverne una senza le altre lascerebbe l'ordine a dichiarare un registro diverso da quello su cui ha contato.

Un'azienda senza un registro per gli ordini ferma l'ordine: un numero non si inventa.

Un ordine retrodatato si numera lo stesso, col progressivo del suo anno: la sequenza delle date si presidia solo sulle famiglie che lo dichiarano in `vendite.famiglie_documento`, e quella degli ordini non lo fa.

---

### Da dove viene la forma del numero

Dal **registro**: prefisso, suffisso, numero di cifre, e se l'anno entra nel numero.

⚠️ Esiste ancora la sequenza `vendite.ordini_numero_seq`, ma non conta più niente: il contatore è quello del registro.

---

### ⚠️ Che cosa oggi non copre

* **Il registro di una utility può non essere scelto.** Un registro può valere per una sola utility, e la funzione comune lo preferisce a quello generale. Ma questo trigger gira **prima** di quello che ricava la utility dal billing account. Se chi
  crea l'ordine non la scrive (l'ordine creato a mano e quello nato da un'offerta non la scrivono) il numero viene dal registro generale; se l'azienda ne ha solo uno per utility, l'ordine non nasce. L'ordine da un preventivo o dal negozio la porta,
  e prende il suo.
* **Un numero arrivato da fuori senza il suo anno** lo completa il trigger di normalizzazione, con l'anno del giorno operativo e non con quello della data dell'ordine. (OR-5)

---

### Codici errore

Li solleva la funzione comune:

* `E_CONFIG_MANCANTE` — l'azienda non ha un registro attivo per gli ordini.
* `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE` — il progressivo non sta più nelle cifre del registro.

---

### Test

* `db/pgtap/vendite/test-documenti-numerazione-trasloco-v1.sql` — registro, anno e forma del numero.

---

### Note di migrazione

* 2026-08-31 — prende il posto di `trgfn_ordini_gen_codice`, che contava su una sequenza generica. Chi cerca quel nome non lo trova.
* 2026-12-25 — il progressivo del contatore si scrive in una colonna sua (brief-db-progressivo-numerico-sui-documenti).

---

{% include-markdown "signature-core.md" %}
