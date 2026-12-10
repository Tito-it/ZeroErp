## 📘 Documentazione Concettuale – Funzione `vendite.fn_ddt_beneficiario`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla e il suo destinatario
> * [magazzino.movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi) — i blocchi di cui si decide il proprietario
>
> Approfondimento funzioni:
>
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — la check della merce, per il pulsante «Emetti»
> * [vendite.fn_posta_ddt](/dbzero/vendite/funzioni/fn_posta_ddt) — lo scarico
> * [magazzino.fn_consuma_blocchi](/dbzero/magazzino/funzioni/fn_consuma_blocchi) — il consumo
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — la bolla, dalla bozza alla consegna

---

### 🎯 Scopo Principale

**Dice per chi esce la merce di una bolla**: il suo destinatario, nel suo ruolo. Di lui sono i blocchi
di magazzino che l'uscita può attraversare, e che consuma.

---

### La bolla di trasferimento non ha un beneficiario

Una bolla che sposta la merce fra due magazzini ha un destinatario sul foglio, ma non consegna niente a
nessuno: la merce resta dell'azienda. Per lei la risposta è vuota, i blocchi la fermano tutti, anche
quelli intestati al suo destinatario, e nessuno si consuma.

---

### ⭐ Una regola, due lettori

La leggono la check che accende «Emetti» e lo scarico che scrive i movimenti. Con due risposte diverse
il pulsante sarebbe acceso e l'emissione rifiutata, o il contrario.

Sta in `vendite` e non in `magazzino`: che cosa sia una bolla lo sa il dominio della bolla, e il
registro riceve soltanto il beneficiario.

---

### Test

* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — il beneficiario della bolla di vendita e
  quello, assente, della bolla di trasferimento.

---

### Note di migrazione

* 2026-12-10 — nasce con `brief-db-revisione-magazzino`.

---

{% include-markdown "signature-core.md" %}
