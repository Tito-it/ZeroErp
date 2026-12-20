## 📘 Documentazione Concettuale – Trigger function `script.trgfn_doc_terminale_senza_uscita_manuale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_terminali_con_uscita_manuale](/dbzero/script/funzioni/fn_doc_terminali_con_uscita_manuale) — il giudizio: gli stati terminali che hanno un passaggio a mano in uscita
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: vocabolario e matrice di una testata
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — il vocabolario e la matrice degli stati

---

### 🎯 Scopo Principale

Impedisce di configurare un passaggio a mano che esca da uno stato terminale: da uno stato che il vocabolario marca `terminale` non si esce a mano.

La regola tiene insieme due tabelle: la colonna `terminale` del vocabolario degli stati e le righe a mano (`manuale` vero nel `meta`) della matrice dei passaggi. Nessuna delle due, da sola, basta a giudicarla.

---

### ⭐ Giudica la configurazione intera, a fine transazione

Il trigger è un vincolo differito, per riga: scatta a transazione completa e chiede a `script.fn_doc_terminali_con_uscita_manuale` se nella configurazione della testata c'è almeno una coppia (stato terminale, destinazione a mano). Così vocabolario e matrice si possono scrivere in qualunque ordine nella stessa transazione: conta lo stato finale, non quello a metà.

Alla prima coppia trovata rifiuta con `E_DOC_TERMINALE_CON_USCITA_MANUALE`, che nomina lo stato, la destinazione e la testata. Lo incontra solo chi scrive la configurazione degli stati, mai l'operatore che usa i documenti.

Una riga di matrice spenta non è un'uscita. È un'implicazione, non un'equivalenza: uno stato senza uscite a mano può non essere terminale.

---

### Dove è montato

Su ogni coppia vocabolario e matrice il cui vocabolario ha la colonna `terminale`: preventivo, offerta, contratto, ordine, bolla, reso e versione di listino. Sul vocabolario scatta quando cambia la colonna `terminale`, sulla matrice quando cambiano la partenza, l'attivazione o il `meta` di un passaggio. Il montaggio ha un argomento, la testata del documento, da cui la mappa ricava vocabolario e matrice.

Il vocabolario della commessa e quello fiscale (fatture e lotti di fatturazione) non hanno la colonna `terminale`, e su di loro il trigger non è montato.

---

### Codici errore

* `E_DOC_TERMINALE_CON_USCITA_MANUALE` — uno stato terminale ha un passaggio a mano in uscita.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — montaggio senza l'argomento della testata.

---

### Test

`db/pgtap/config/test-terminale-senza-uscita-manuale-v1.sql` — un passaggio a mano da uno stato terminale è rifiutato, sia nuovo sia diventato a mano o riacceso; un passaggio di processo e una riga spenta passano; uno stato con un'uscita a mano marcato terminale è rifiutato; la configurazione seminata rispetta la regola; la forma dei montaggi, differiti con la testata come argomento; la testata il cui vocabolario non ha la colonna.

---

{% include-markdown "signature-core.md" %}
