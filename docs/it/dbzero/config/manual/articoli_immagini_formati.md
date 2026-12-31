## 📘 Documentazione Concettuale – Tabella `config.articoli_immagini_formati`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.formati_file](/dbzero/config/tabelle/formati_file) — il vocabolario comune dei formati di file
> * [catalogo.articoli_immagini](/dbzero/catalogo/tabelle/articoli_immagini) — le immagini a cui i formati si applicano
> * [config.soggetti_immagini_formati](/dbzero/config/tabelle/soggetti_immagini_formati) — la stessa tabella, per l'immagine di un soggetto
>
> Approfondimento funzioni:
>
> * [catalogo.fn_aggiungi_immagine_articolo](/dbzero/catalogo/funzioni/fn_aggiungi_immagine_articolo) — il verbo che li fa valere
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — le immagini dell'articolo

---

### 🎯 Scopo Principale

`config.articoli_immagini_formati` elenca i **formati di file ammessi** per le immagini di un articolo: una riga per
formato.

---

### Il vocabolario è di tutti, la scelta è dell'uso

I formati di file che il sistema conosce stanno in un vocabolario comune. Quale formato vale per un certo uso lo dice
una tabella di quell'uso: questa per le immagini dell'articolo, un'altra per le immagini del soggetto, un'altra ancora
per gli allegati delle mail. Così ammettere un formato per un uso non lo ammette per gli altri.

---

### ⚠️ Solo formati a punti

Sono ammessi PNG, JPEG e WebP. Un formato vettoriale può contenere codice, e l'immagine di un articolo finisce nel
browser di un cliente: per questo non entra nell'elenco.

---

### Due controlli, una lista

Il verbo che aggiunge un'immagine rifiuta un tipo che non è in elenco. Il backend legge da qui la stessa lista per
controllare il contenuto vero del file, che il database non vede: il tipo dichiarato e i byte devono dire la stessa
cosa.

---

### Un formato entra o esce con un rilascio

L'elenco è un seed: l'applicazione lo legge soltanto, e non c'è una schermata per cambiarlo. Aggiungere un formato è
una decisione sul software, perché va insieme al controllo sul contenuto.

---

### Codici errore

* `E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO` — lo solleva il verbo dell'immagine, per un tipo che non è in elenco.

---

### Test

* `db/pgtap/catalogo/test-articolo-immagini-e-testi-v1.sql` (1, 5) — il seed ammette PNG e JPEG e non il PDF; un formato non ammesso è rifiutato.
* `db/pgtap/shop/test-negozio-postura-v1.sql` — la tabella è in sola lettura per l'applicazione.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
