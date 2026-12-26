## 📘 Documentazione Concettuale – Funzione `script.fn_check_registro_recuperabile`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro e la sua famiglia di documenti
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupero_fatture_contatore](/dbzero/vendite/funzioni/fn_recupero_fatture_contatore) — rifiuta con questo motivo
> * [vendite.fn_recupero_fatture_punti_di_partenza](/dbzero/vendite/funzioni/fn_recupero_fatture_punti_di_partenza) — dice se c'è qualcosa da liberare
> * [script.fn_check_registro_disattivabile](/dbzero/script/funzioni/fn_check_registro_disattivabile) · [script.fn_check_registro_forma_modificabile](/dbzero/script/funzioni/fn_check_registro_forma_modificabile) — le altre due domande sullo stesso registro
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri e le vie d'uscita da un lotto

---

### 🎯 Scopo Principale

Risponde a una domanda sola: **la procedura di recupero dei numeri vale per questo registro?** Un elenco vuoto vuol dire
sì; altrimenti c'è un motivo.

Vale per i soli registri delle fatture. DDT, ordini, resi, commesse e distinte non vanno allo SDI, e il loro contatore
va solo avanti.

La stessa risposta serve alla **maschera del registro**, per mostrare il gesto solo dove esiste, e al **contatore del
recupero**, che rifiuta col suo motivo. Si può leggere anche in lista, una riga per registro.

---

### ⚠️ Che cosa non dice

* Non dice se oggi c'è qualcosa da liberare: lo dice `vendite.fn_recupero_fatture_punti_di_partenza`.
* Non dice se chi chiede può farlo: lo dice il permesso `recupera_numeri_fatture`.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — registro assente, non positivo o inesistente: qui si solleva invece di rispondere
  vuoto, che vorrebbe dire «vale».
* `E_RECUPERO_REGISTRO_NON_DI_FATTURE` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `vendite/test-recupero-fatture-domanda-v1.sql` — un registro di fatture, uno di documenti di trasporto, uno che non
  esiste (test 5).

---

{% include-markdown "signature-core.md" %}
