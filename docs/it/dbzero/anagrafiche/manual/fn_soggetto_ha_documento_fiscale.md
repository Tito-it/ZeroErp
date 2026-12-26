## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_soggetto_ha_documento_fiscale`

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
> * [anagrafiche.fn_check_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_check_correzione_id_fiscale) — la finestra che questo documento chiude
> * [anagrafiche.fn_soggetto_documenti_fiscali_emittenti](/dbzero/anagrafiche/funzioni/fn_soggetto_documenti_fiscali_emittenti) — la condizione, con l'azienda di ogni documento
> * [vendite.fn_snapshot_intestazione_fattura](/dbzero/vendite/funzioni/fn_snapshot_intestazione_fattura) — il passo del lotto che copia l'intestazione nella bozza
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «L'identificativo fiscale, una volta scritto, non si cambia»

---

### 🎯 Scopo Principale

`anagrafiche.fn_soggetto_ha_documento_fiscale` dice se un soggetto ha già un documento fiscale che porta la sua
identità. La condizione sta in `anagrafiche.fn_soggetto_documenti_fiscali_emittenti`, che dice anche di quali aziende sono: la
check della correzione legge quella, perché il motivo cambia con l'azienda.

È **riservata al proprietario**: l'applicazione non la esegue per nome.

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

### ⚠️ La famiglia fiscale è scritta nella condizione

Oggi l'unica famiglia di documenti fiscali è la `FATTURA` (`vendite.famiglie_documento.ammette_regole_fiscali`),
e la funzione legge le sue tabelle per nome, con la ricevuta dello shop. Una famiglia fiscale nuova non entra
da sola: va aggiunta in `anagrafiche.fn_soggetto_documenti_fiscali_emittenti`. Un test presidia che la famiglia fiscale sia ancora una sola.

I documenti del fornitore non contano: oggi il database non ne ha di fiscali.

---

### Perché `SECURITY DEFINER`

Fatture e ricevute sono sotto row level security: una fattura di un'altra azienda, letta coi diritti di chi
corregge, sparirebbe, e la finestra resterebbe aperta. La funzione conta anche quella, e rende solo vero o falso.

---

### Codici errore

Nessuno: un soggetto `NULL` o inesistente dà falso.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-finestra-id-fiscale-v1.sql` (3, 5, 14, 19) — la sola famiglia fiscale è
  `FATTURA`; la bozza senza istantanea non conta; la bozza che prende l'istantanea dà un documento al cliente e
  all'azienda; un soggetto inesistente non ne ha. La fattura numerata e la ricevuta non sono provate: il test lo
  dichiara.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — né l'applicazione né `PUBLIC` la eseguono.

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}
