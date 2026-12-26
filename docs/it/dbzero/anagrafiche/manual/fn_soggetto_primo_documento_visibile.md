## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_soggetto_primo_documento_visibile`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_soggetto_primo_documento](/dbzero/anagrafiche/funzioni/fn_soggetto_primo_documento) — la stessa domanda, in ogni azienda
> * [anagrafiche.fn_check_cambio_natura_soggetto](/dbzero/anagrafiche/funzioni/fn_check_cambio_natura_soggetto) — la check che legge tutte e due
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5 — una modifica che tocca un'altra azienda

---

### 🎯 Scopo Principale

Il primo tipo di documento in cui il soggetto compare, **fra quelli che chi agisce vede**. È la sede unica della ricerca:
quali documenti si guardano, per quali colonne e in che ordine lo racconta la pagina di `anagrafiche.fn_soggetto_primo_documento`,
che la chiama.

---

### ⭐ Una ricerca, due risposte

La funzione gira coi permessi di chi la chiama. Chiamata dall'applicazione trova i soli documenti che la row level security
mostra a chi agisce; chiamata da `anagrafiche.fn_soggetto_primo_documento`, che gira come il proprietario, li trova tutti.

Il cambio di natura si ferma in tutti e due i casi, ma il tipo del documento lo nomina solo se il documento è visibile.

⚠️ Chi la chiama da una funzione `SECURITY DEFINER` riceve la risposta di ogni azienda.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il soggetto non è passato.

---

### Test

* `db/pgtap/rls/test-rls-rifiuti-altra-azienda-v1.sql` (1-6) — il preventivo di un'altra azienda si trova sopra la row
  security e non sotto.

---

{% include-markdown "signature-core.md" %}