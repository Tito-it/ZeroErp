## 📘 Documentazione Concettuale – Tabella `vendite.fatture_sdi`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture)
> * [config.stati_sdi](/dbzero/config/tabelle/stati_sdi) — gli stati di un tentativo
> * [vendite.fatture_sdi_eventi](/dbzero/vendite/tabelle/fatture_sdi_eventi)
>
> Approfondimento funzioni:
>
> * [vendite.fn_fattura_partita_sdi](/dbzero/vendite/funzioni/fn_fattura_partita_sdi) — la fattura è partita
> * [vendite.fn_fattura_inviata_sdi](/dbzero/vendite/funzioni/fn_fattura_inviata_sdi) — la fattura è inviata
> * [vendite.trgfn_fatture_sdi_guard_fattura_numerata](/dbzero/vendite/funzioni/trgfn_fatture_sdi_guard_fattura_numerata)
> * [vendite.trgfn_fatture_sdi_guard_partito_non_torna](/dbzero/vendite/funzioni/trgfn_fatture_sdi_guard_partito_non_torna)
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il recupero dei numeri
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) · [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — la correzione di una fattura, anche scartata
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

I **tentativi di invio allo SDI** di una fattura: uno per ogni volta che il file si prepara per uscire.

Di ogni tentativo si sa:

* lo stato (`stato_sdi_id`)
* quando è stato inviato e quando è arrivata la risposta
* l'identificativo assegnato dallo SDI
* l'errore, in breve, e se è bloccante (`critical`)
* il dettaglio tecnico in `meta`

---

### ⭐ Perché conta: da qui si legge se la fattura è uscita

Due domande si rispondono su questa tabella, e ne dipendono due regole.

* **La fattura è partita?** Sì se un suo tentativo non è più «da inviare». Una fattura partita non si recupera: il
  suo numero non si libera.
* **La fattura è inviata?** Sì se il suo ultimo tentativo è inviato o consegnato. Solo allora il suo PDF si spedisce
  per email.

Per questo i tentativi non si scrivono liberamente.

---

### Regole

* Una fattura può avere più tentativi: il numero del tentativo cresce, e la coppia fattura e numero è unica.
* **Un tentativo parte solo da una fattura numerata.** In uno stato diverso da «da inviare» chiede che la fattura
  abbia il numero.
* **Un tentativo partito non torna indietro.** Non si cancella e non torna «da inviare». Dopo uno scarto si apre un
  tentativo nuovo: se la fattura va corretta, lo apre la chiusura della sua correzione.
* **La fattura e il numero del tentativo non cambiano**: sono la sua identità.
* Il tentativo ancora «da inviare» si cancella in due casi: nel recupero dei numeri, perché porta nel tracciato il
  numero vecchio, e all'apertura di una correzione, perché porta il contenuto vecchio.
* `critical = true` segna un tentativo con un errore bloccante.

---

### ⭐ Per chi invia

Lo stato «in invio» si scrive, e si conferma, **prima** di chiamare lo SDI. Se quella scrittura non trova il
tentativo, la fattura è stata recuperata o aperta in correzione nel frattempo: il file non si spedisce.

---

### Note operative

* `identificativo_sdi` è il protocollo restituito dallo SDI.
* `meta` conserva il dettaglio tecnico: le ricevute, i codici, il contenuto grezzo.
* La storia passo per passo sta in `vendite.fatture_sdi_eventi`.

---

{% include-markdown "signature-core.md" %}
