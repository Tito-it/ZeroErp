## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_soggetto_documenti_fiscali_emittenti`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura, col suo numero e le sue istantanee
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — gli stati abortivi, che non contano
> * [shop.ricevute](/dbzero/shop/tabelle/ricevute) — la ricevuta dello shop
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — quali famiglie sono fiscali
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_check_correzione_id_fiscale) — la finestra di correzione, che giudica azienda per azienda
> * [vendite.fn_snapshot_intestazione_fattura](/dbzero/vendite/funzioni/fn_snapshot_intestazione_fattura) — il passo del lotto che copia l'intestazione nella bozza
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «L'identificativo fiscale, una volta scritto, non si cambia»
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5 — una modifica che tocca un'altra azienda

---

### 🎯 Scopo Principale

Di **quali aziende** sono i documenti fiscali che portano già l'identità del soggetto: una riga per azienda, nessuna riga se
non ce ne sono. È la sede unica della condizione.

---

### ⭐ Conta l'identità copiata, non lo stato

Un documento porta l'identità quando l'ha **copiata** o **numerata**, non quando ha raggiunto uno stato:

* una **fattura** del soggetto come **cliente** (sul billing account di testata) che ha il numero o l'istantanea
  del cliente;
* una **fattura** del soggetto come **azienda** che la emette, che ha il numero o l'istantanea dell'emittente;
* una **ricevuta** dello shop su un billing account del soggetto: nasce emessa, e conta sempre.

Le fatture in uno stato abortivo (`config.stati_doc_fiscale.is_abortito`) non contano. L'istantanea si prende al
passo `DRAFT` del lotto (`vendite.fn_snapshot_intestazione_fattura`), prima del numero: da lì la bozza stampa già l'identificativo, e
correggerlo vorrebbe dire cambiare l'intestatario di un documento che lo porta. Una bozza che non l'ha ancora
copiato non conta.

---

### ⚠️ La famiglia fiscale è scritta qui

Oggi l'unica famiglia di documenti fiscali è la `FATTURA` (`vendite.famiglie_documento.ammette_regole_fiscali`),
e la funzione legge le sue tabelle per nome, con la ricevuta dello shop. Una famiglia fiscale nuova non entra
da sola: va aggiunta qui. Un test presidia che la famiglia fiscale sia ancora una sola.

I documenti del fornitore non contano: oggi il database non ne ha di fiscali.

---

### Quale azienda

* Il soggetto come **cliente** (fattura sul billing account di testata, o ricevuta dello shop): l'azienda del billing
  account. Vuota se il billing account non ne ha una, e allora vale come fuori dal perimetro di chiunque.
* Il soggetto come **azienda** che emette la fattura: il soggetto stesso.

---

### ⚠️ Gira coi permessi di chi la chiama

La check della correzione, che la legge, gira come il proprietario e vede ogni azienda. Chiamata direttamente dall'applicazione
risponderebbe sulle sole fatture visibili.

---

### Codici errore

Nessuno: un soggetto `NULL` o inesistente non ha righe.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-finestra-id-fiscale-v1.sql` (3, 5, 14, 15, 15-bis) — la sola famiglia fiscale è `FATTURA`; la bozza senza
  istantanea non conta; lo stesso documento, letto dalla sua azienda e da un'altra. La fattura numerata e la ricevuta non sono
  provate: il test lo dichiara.

---

### 🗂️ Storia

* 2026-12-26 — prende il posto di `anagrafiche.fn_soggetto_ha_documento_fiscale`, ritirata: rispondeva solo sì o no, e il
  motivo del rifiuto cambia con l'azienda del documento.

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}