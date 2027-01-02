## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ddt_gen_numero_emesso`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla che riceve il numero
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro: forma e contatore
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — i valori con cui un registro nasce
>
> Approfondimento funzioni:
>
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — i passi della numerazione, per tutti i documenti
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — numero e progressivo non si cambiano
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — il motore dei registri

---

### 🎯 Scopo Principale

Dà il numero alla bolla quando entra nello stato di emissione, chiedendolo al registro della sua azienda.

In bozza il numero non c'è: una bozza scartata non lascia un buco nella numerazione. Qual è lo stato di emissione lo dice il vocabolario degli stati.

---

### ⭐ Qui sta il momento, e basta

Trovare il registro, ricavare l'anno dalla data della bolla, chiedere il progressivo, leggere il formato e comporre il numero li fa `vendite.fn_assegna_numero_documento`, la stessa per tutti i documenti.

Il **momento** resta qui di proposito: è ciò che distingue i documenti fra loro. La bolla numera all'emissione, il reso alla conferma, ordine e commessa alla nascita.

---

### La forma viene dal registro

Prefisso, suffisso e quante cifre stanno sul registro. ⛔ Non si leggono da `config.sistema_codici`, che della bolla non ha più una riga.

---

### ⚠️ Le colonne si scrivono insieme

Registro, anno, serie, numero e progressivo sono una cosa sola, la chiave del documento. Scriverne una senza le altre farebbe dichiarare alla bolla un registro su cui non ha contato.

Il progressivo è il numero nudo del contatore, e lo scrive solo questa funzione. Alla nascita parte sempre vuoto. Se il numero arriva da chi crea la bolla, la funzione non lo tocca, e il progressivo resta vuoto.

Numero e progressivo non si cambiano dopo, nemmeno in bozza.

---

### Perché gira per ultima

Il registro dipende dall'azienda e dalla utility della bolla, e su una bolla nata da un ordine le scrive il trigger di normalizzazione. Per questo sta in fascia `_z10_`, dopo di lui.

---

### Codici errore

* `E_CONFIG_MANCANTE` — l'azienda non ha un registro per le bolle. Lo solleva la numerazione, ed è voluto: una bolla senza registro non va emessa.

---

### Test

* `db/pgtap/vendite/test-documenti-numerazione-trasloco-v1.sql` — la numerazione dei quattro documenti.
* `db/pgtap/vendite/test-ddt-da-ordine-emittente-prima-dei-lettori-v1.sql` — la fascia.
* `db/pgtap/vendite/test-ddt-stati-dal-vocabolario-v1.sql` — il numero nello stato di emissione.

---

### Note di migrazione

* 2026-08-31 — forma e passi della numerazione passano al registro e alla funzione comune.
* 2026-10-13 — passa in fascia `_z10_`.

---

{% include-markdown "signature-core.md" %}
