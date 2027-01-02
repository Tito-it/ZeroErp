## 📘 Documentazione Concettuale – Funzione `vendite.fn_posta_reso`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_rientri](/dbzero/vendite/tabelle/resi_righe_rientri) — da dove legge che cosa rientra
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — lotto e seriale con cui la merce era uscita
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — dove scrive
>
> Approfondimento funzioni:
>
> * [vendite.fn_conferma_reso](/dbzero/vendite/funzioni/fn_conferma_reso) — l'unico che la chiama
> * [vendite.fn_annulla_reso](/dbzero/vendite/funzioni/fn_annulla_reso) — storna ciò che questa ha scritto
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la scrittura di un movimento, coi suoi controlli
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la provenienza da scrivere
> * [vendite.fn_posta_ddt](/dbzero/vendite/funzioni/fn_posta_ddt) — la gemella della bolla
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — il rientro del reso e il costo

---

### 🎯 Scopo Principale

Scrive nel registro di magazzino i carichi di un reso, uno per rientro, quando il reso si conferma.

Restituisce i movimenti scritti, ognuno col suo rientro e la quantità.

---

### Che cosa scrive

Per ogni rientro delle righe attive, un carico (`CARICO_RESO_VEN`):

* nel magazzino del reso, e nell'ubicazione scelta dal rientro;
* con l'articolo, il lotto e il seriale del **prelievo d'origine**. Su un kit uscito per componenti rientrano i componenti;
* alla **data del reso**, non a quella della conferma.

Il movimento dichiara come origine il reso, e porta la riga e il rientro come dettaglio. È ciò che permette all'annullo di stornare esattamente ciò che il reso ha scritto.

---

### ⭐ Il costo è quello dell'uscita

La merce rientra al valore al quale era uscita: il costo si rilegge dal movimento della bolla che aveva scaricato quel prelievo. Così un'andata e ritorno non sposta il costo medio.

Se l'uscita non aveva un costo, il carico ne è senza e vale la media: è la regola della scrittura del movimento.

---

### ⛔ Non decide e non controlla

Non guarda lo stato del reso, non crea rientri, non chiede se la merce può rientrare. **Quando** scrivere lo decide la conferma, che ha già controllato; l'ultima rete è la scrittura del movimento, che rifiuta ciò che non torna.

Per questo è riservata: l'applicazione non può chiamarla. Chiamata da sola caricherebbe la merce di un reso che nessuno ha confermato.

Prima di scrivere il primo carico prende i lucchetti di tutta la merce del reso, così due documenti che si confermano insieme non si fermano a vicenda a metà.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — reso mancante o non valido. È un errore di chi chiama, non dell'operatore.
* `E_RESO_NOT_FOUND` — il reso non c'è.
* `E_SORG_CONF` — manca dalla configurazione il tipo di sorgente del reso.
* `E_CONFIG_MANCANTE` — manca dalla configurazione il tipo di sorgente della bolla, da cui si rilegge il costo.

Gli altri vengono dalla scrittura del movimento: l'ubicazione, il lotto, il giorno chiuso.

---

### Test

* `db/pgtap/magazzino/test-reso-carico-v1.sql` — un carico per rientro, con la provenienza e il costo dell'uscita, e lo storno.
* `db/pgtap/magazzino/test-reso-carico-kit-seriali-v1.sql` — i componenti del kit, il lotto e il seriale d'origine, l'ubicazione.
* `db/pgtap/magazzino/test-registro-non-nomina-i-consumatori-v1.sql` — sta fra le vendite, non nel magazzino.

---

### Note di migrazione

* 2026-09-28 — nasce col rientro in magazzino della merce resa (brief-db-magazzino-lotto-3-bis-carico-da-reso).
* 2026-10-01 — passa da `magazzino` a `vendite`: il registro non conosce chi lo usa (brief-db-magazzino-registro-anello-interno).

---

{% include-markdown "signature-core.md" %}
