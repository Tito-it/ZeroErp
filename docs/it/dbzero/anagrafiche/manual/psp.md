## 📘 Documentazione Concettuale – Tabella `anagrafiche.psp`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo `PSP` a cui la riga si aggancia
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — i canali d'incasso, che chiedono un PSP censito, e acceso se il canale è acceso
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — il catalogo dei formati, da cui nasce il codice
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_psp](/dbzero/anagrafiche/funzioni/fn_crea_psp) — come nasce un PSP: il ruolo e la riga in un colpo solo
> * [anagrafiche.trgfn_psp_guard_ruolo_psp](/dbzero/anagrafiche/funzioni/trgfn_psp_guard_ruolo_psp) — il ruolo dev'essere `PSP`
> * [anagrafiche.trgfn_psp_guard_enti_incasso_attivi](/dbzero/anagrafiche/funzioni/trgfn_psp_guard_enti_incasso_attivi) — il PSP con canali accesi non si spegne
> * [pagamenti.trgfn_enti_incasso_guard_psp](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_psp) — il canale acceso vuole il PSP acceso
>
> Approfondimento viste:
>
> * [anagrafiche.vw_psp_dettaglio](/dbzero/anagrafiche/views/vw_psp_dettaglio) — la lista dei PSP, col soggetto e i canali accesi
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — dove il PSP entra negli incassi
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — le specializzazioni, col ruolo che non si sposta
> * [Numerazione dei documenti e dei codici](/guide/numerazione-documenti-e-codici) — il catalogo dei formati

---

### 🎯 Scopo Principale

`anagrafiche.psp` è la specializzazione del ruolo **PSP** (`PSP`): il prestatore di servizi di pagamento, il
gateway o processore esterno da cui arriva un flusso d'incasso.

---

### Come nasce, e dove si trova

Un PSP nasce da `anagrafiche.fn_crea_psp`: si sceglie un soggetto **esistente**, una società, e gli si danno il ruolo
`PSP` e la riga, in un'operazione sola, col contatto e gli indirizzi del ruolo. Un ruolo `PSP` senza la sua riga non è
acceso e non si sceglie. Il codice del PSP ha l'indice trigram, come quello del vettore, e la ricerca universale trova
il PSP per codice.

---

### Una riga per ruolo, con un codice

La riga nomina con `soggetto_ruolo_id` il legame «questo soggetto è un PSP», uno per ruolo (`uq_psp_ruolo`); che
il legame sia del ruolo `PSP` lo controlla il guard di ruolo. Il ruolo **non si cambia**
(`E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`): un PSP creato sul soggetto sbagliato si spegne e se ne crea uno giusto.

Il **codice** lo genera il database quando manca, dal catalogo dei formati: `PSP-` e sette cifre. È unico, si salva
in forma normalizzata (`script.trgfn_codice_maiuscolo`) e **non si cambia** (`E_CODICE_NON_MODIFICABILE`). `uid`
è l'identificativo esterno; `meta` raccoglie dati liberi che il database non legge.

Il PSP **non si cancella** (`E_DELETE_NOT_ALLOWED`): si spegne. Lo storico è continuo: la
tabella è nel registro `config.storico_set_storicizza`, classe `C`.

---

### ⭐ Il PSP e i suoi canali d'incasso

Un canale d'incasso di tipo PSP, in `pagamenti.enti_incasso`, nomina un ruolo `PSP`. I due versi:

* **il canale in uso vuole il PSP acceso**: un canale nasce, si riaccende o torna dal ritiro solo su un PSP censito e
  acceso (`pagamenti.trgfn_enti_incasso_guard_psp`). Un canale spento o ritirato si modifica anche col PSP spento;
* **il PSP con canali in uso non si spegne** (`E_PSP_ENTI_INCASSO_ATTIVI`): prima si ritirano i canali, o si spengono
  quelli senza distinte, poi il PSP.
  Il controllo conta i canali di ogni azienda, anche quelli che chi agisce non vede.

Il canale nomina il ruolo, non la riga dei PSP: nessuna chiave esterna punta alla tabella, perché il ruolo del
canale è polimorfo. Per questo i due versi li tengono due guard scritti a mano, e non l'automazione dello
spegnimento.

---

### Codici errore

* `E_SOGGETTI_RUOLI` — il ruolo non è `PSP`.
* `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE` — si cerca di cambiare il ruolo.
* `E_CODICE_NON_MODIFICABILE` — si cerca di cambiare il codice.
* `E_DELETE_NOT_ALLOWED` — si cerca di cancellarlo.
* `E_PSP_ENTI_INCASSO_ATTIVI` — si cerca di spegnerlo con canali accesi.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — lo stesso, quando i canali accesi sono solo di aziende che chi agisce non vede.

---

### Test

* `db/pgtap/anagrafiche/test-ruoli-impresa-psp-vettore-gestore-v1.sql` — il codice generato e bloccato, il ruolo
  bloccato, la cancellazione rifiutata, i due versi coi canali d'incasso.
* `db/pgtap/pagamenti/test-enti-incasso-psp.sql` — la nascita di un PSP, e il canale rifiutato quando il ruolo non
  ha una riga qui.
* `db/pgtap/anagrafiche/test-crea-vettore-psp-v1.sql` — la nascita dalla madre, il rifiuto sulla persona fisica, la
  vista della lista coi canali accesi, l'indice del codice.

---

{% include-markdown "signature-core.md" %}
