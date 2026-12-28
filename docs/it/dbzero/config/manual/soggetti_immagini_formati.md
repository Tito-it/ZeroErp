## 📘 Documentazione Concettuale – Tabella `config.soggetti_immagini_formati`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.formati_file](/dbzero/config/tabelle/formati_file) — il vocabolario dei formati: tipo ed estensione
> * [anagrafiche.soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini) — le immagini, che devono essere in un formato ammesso
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_imposta_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_imposta_immagine_soggetto) — il verbo che rifiuta un formato fuori lista

---

### 🎯 Scopo Principale

La tabella `config.soggetti_immagini_formati` è la lista dei formati di file ammessi per l'immagine di un soggetto: ogni riga indica un formato del vocabolario `config.formati_file`.

---

### ⛔ Solo formati a punti

La lista ammette PNG, JPEG e WebP. Un formato vettoriale come SVG può contenere codice, e l'immagine la carica chiunque
possa modificare un soggetto, più l'operatore che cambia la propria foto. Fra le risorse dei modelli SVG resta ammesso.

---

### La lista è del software

L'applicazione la legge soltanto, e la usa per riconoscere il formato dai byte. Un formato nuovo arriva con un
aggiornamento, insieme a ciò che serve per trattarlo.

---

### Codici errore

* `E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO` — lo solleva il verbo dell'immagine, non questa tabella.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` (1, 2, 14) — la lista, la sola lettura, il rifiuto di SVG.

---

{% include-markdown "signature-core.md" %}
