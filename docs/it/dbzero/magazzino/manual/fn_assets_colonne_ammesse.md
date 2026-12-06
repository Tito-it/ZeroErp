## 📘 Documentazione Concettuale – Funzione `magazzino.fn_assets_colonne_ammesse`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.assets](/dbzero/magazzino/tabelle/assets) — la tabella di cui elenca le colonne
>
> Approfondimento funzioni:
>
> * [magazzino.fn_crea_asset](/dbzero/magazzino/funzioni/fn_crea_asset) — la nascita, che legge la lista «crea»
> * [script.fn_guard_campi_ammessi](/dbzero/script/funzioni/fn_guard_campi_ammessi) — il controllo che usa la lista

---

### 🎯 Scopo Principale

Le colonne che una persona compila per un seriale, nel gesto di crearlo o di modificarlo: la **sede unica** della lista, che oggi legge la nascita del seriale.

---

### Che cosa c'è nella lista

Alla nascita: seriale, cliente a cui è legato, note strutturate, stato e proprietà. In modifica nessuna colonna: il seriale non ha un verbo di modifica. Che cosa gli succede dopo la nascita (installazione, rientro, cambio di stato) appartiene agli eventi del suo ciclo di vita, che oggi nessuna operazione scrive. L'articolo e l'azienda sono argomenti del building block.

---

### ⭐ La sede unica della lista

Oggi la legge solo la nascita: un verbo di modifica non c'è, e il backend non la chiede. Ha la stessa forma delle liste di magazzini, ubicazioni e lotti, che leggono anche il verbo di modifica e il form del backend: una colonna nuova si aggiunge qui, e nessuno ricopia un elenco. Fuori lista restano sempre l'identificativo, le colonne di audit e quelle che scrive il sistema.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il gesto non è né «crea» né «modifica».

---

### Test

`db/pgtap/magazzino/test-colonne-ammesse-e-nascita-anagrafiche-v1.sql`.

---

### Note di migrazione

* 2026-11-22 — nasce dalle liste che stavano in tre posti: nella funzione di nascita e nelle costanti del backend (`brief-db-magazzino-tutte-le-scritture-dal-verbo`).

---

{% include-markdown "signature-core.md" %}
