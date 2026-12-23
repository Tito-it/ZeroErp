## 📘 Documentazione Concettuale – Funzione `vendite.fn_recupero_fatture_contatore`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori
>
> Approfondimento funzioni:
>
> * [vendite.fn_seme_secchio_progressivo](/dbzero/vendite/funzioni/fn_seme_secchio_progressivo) — il seme di un contatore
> * [vendite.fn_recupero_fatture_insieme](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme), [vendite.fn_recupero_fatture_punti_di_partenza](/dbzero/vendite/funzioni/fn_recupero_fatture_punti_di_partenza) — chi la chiama
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Legge un contatore di fatture (registro, anno, serie) e ne dice la fascia liberabile: l'ultimo numero consegnato e
il seme. È il primo passo della domanda di recupero, e l'unico posto in cui si decide se un contatore si può
interrogare.

---

### L'anno è quello del contatore

Un registro che azzera ogni anno ha un contatore per anno. Un registro a numerazione continua ne ha uno solo, con
anno `0`. Chi chiama passa l'anno del contatore, non quello di una fattura.

---

### Il seme

Quando la politica di azzeramento di un registro cambia, nasce un contatore nuovo che non riparte da uno: riparte
dall'ultimo numero dato dai contatori di prima, per non ridare numeri già usati. Quel punto è il seme.

Un contatore può liberare solo i numeri sopra il suo seme: quelli sotto li ha dati un altro.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — registro, anno o serie assenti.
* `E_RECUPERO_CONTATORE_NON_TROVATO` — per quel registro, anno e serie non c'è un contatore.
* `E_RECUPERO_REGISTRO_NON_DI_FATTURE` — il registro numera un altro tipo di documento.

---

### Test

* `vendite/test-recupero-fatture-domanda-v1.sql` — ultimo numero e seme; il contatore che non esiste; il registro
  dei documenti di trasporto; il seme dopo il cambio di politica.

---

### Note di migrazione

* 2026-12-23 — nasce, con la domanda della procedura di recupero dei numeri.

---

{% include-markdown "signature-core.md" %}
