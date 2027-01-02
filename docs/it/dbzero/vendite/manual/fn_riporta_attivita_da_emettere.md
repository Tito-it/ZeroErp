## 📘 Documentazione Concettuale – Funzione `vendite.fn_riporta_attivita_da_emettere`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività residue
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe di commessa che tornano da emettere
> * [vendite.commesse_attivita_log](/dbzero/vendite/tabelle/commesse_attivita_log) — il giornale del riporto
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — dice se un lotto è ancora in gioco
>
> Approfondimento funzioni:
>
> * [script.fn_check_attivita_riportabile_da_emettere](/dbzero/script/funzioni/fn_check_attivita_riportabile_da_emettere) — i motivi che lo impediscono
> * [vendite.fn_libera_attivita_fatturabili](/dbzero/vendite/funzioni/fn_libera_attivita_fatturabili) — la primitiva che fa le due scritture
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — solleva il primo motivo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il giro e il lavoro che torna in coda

---

### 🎯 Scopo Principale

Il verbo «Riporta da emettere»: rimette in coda di fatturazione un elenco di attività **residue**, che nessun giro riprenderebbe.
Le libera e riporta a `NON_EMESSA` le righe di commessa che erano passate a `EMESSA` per causa loro.

Il lavoro ricompare in «Da emettere» e da lì segue il giro normale: **nessun lotto viene rigenerato, nessuna fattura viene
ricreata.** Il verbo non inventa logica: le due scritture sono quelle della pulizia delle fatture, e stanno nella primitiva
condivisa `vendite.fn_libera_attivita_fatturabili`.

---

### A che cosa serve

Quando una fattura si elimina da un lotto, il suo lavoro torna disponibile da solo. Ogni altra causa che lasci un'attività emessa
senza fattura e senza un giro che la lavori la terrebbe ferma per sempre: questo verbo è l'uscita. Non annulla e non scarta niente:
se il riporto era sbagliato si rifattura, e si è al punto di prima.

---

### ⛔ Che cosa è residuo, e che cosa è in transito

La casella «Emesse non fatturate» del cruscotto contiene due popolazioni diverse: il lavoro che sta passando dall'emissione alla
fattura, e quello rimasto senza. Un verbo fondato sulla casella disferebbe emissioni corrette.

Per un'attività senza riga di fattura decidono tre fatti: la riga di commessa, il lucchetto e il giro.

| Riga di commessa | Lucchetto | Giro | Esito |
| --- | --- | --- | --- |
| non `EMESSA` | no | — | `E_ATTIVITA_GIA_DA_EMETTERE`: il prossimo giro la prende da sé |
| `EMESSA` | no | il lotto che l'ha emessa è ancora in gioco | `E_ATTIVITA_IN_LAVORAZIONE`: sta fra l'emissione e la selezione |
| `EMESSA` | no | il lotto non è più in gioco, o il marchio non c'è | si riporta |
| qualunque | sì | l'esecuzione non è conclusa | `E_ATTIVITA_IN_LAVORAZIONE`: un lotto la sta lavorando |
| qualunque | sì | l'esecuzione è conclusa (`COMPLETED`) | si riporta |

⭐ **Il lucchetto da solo non basta a dire «è già disponibile».** Un'attività senza lucchetto, con la riga di commessa ancora
`EMESSA`, non la riprende nessuno: l'emissione vede la riga già emessa, e la selezione di un altro lotto non trova il proprio
marchio. Per questo si guardano i due livelli insieme.

«In gioco» vuol dire che il lotto non ha ancora congelato i suoi documenti, e lo dice `vendite.vw_lotti_fase`.

⚠️ È anche la via d'uscita di una riga che l'emissione ha consegnato a un lotto che non la poteva fatturare. Per un posticipo o una
competenza futura, però, il giro successivo può riprenderla e perderla di nuovo (CO-1).

---

### ⛔ Il perimetro

`script.fn_check_attivita_riportabile_da_emettere` cerca ogni attività con la sua riga di commessa e la sua commessa: se chi chiama
non le vede tutte, l'attività è «non trovata». Serve che si vedano insieme, perché le due scritture riescano tutte e due: liberare
l'attività e non riportare la riga di commessa sarebbe lo **stato spezzato** che la primitiva esiste per impedire.

---

### ⛔ Non apre la porta di manutenzione, ed è il presidio

`vendite.trgfn_attivita_fatturabili_guard_fatturato` rifiuta di toccare un'attività legata a una riga di fattura, salvo la porta del
reset del lotto (la GUC `zeroerp.maintenance_reset_lotto_draft` e il proprietario della tabella).

Su un'attività residua quel legame è vuoto, e il guard lascia passare da sé. Aprire la porta qui sarebbe l'unico modo di
trasformare il verbo in un modo per **scollegare una fattura viva**. Il controllo dei motivi e il guard di riga dicono la stessa cosa
da due livelli: se il primo si rompesse, il secondo tiene.

---

### Si mostrano tutti i motivi, si solleva il primo

Il controllo elenca tutti i motivi, e il verbo solleva il primo con l'elenco nel contesto. L'interfaccia deve spiegare **prima** del
clic, la scrittura deve fermare **dopo**. Il rifiuto nomina commessa e competenza, mai un id, e porta come bersaglio la commessa e,
se c'è, la fattura che tiene l'attività.

Fuori dal perimetro il motivo è uno solo e dice quante sono: di una riga che non si vede non si può dire altro.

---

### La traccia, senza chiedere un motivo

Ogni attività riportata scrive `RIGA_RIPORTATA_DA_EMETTERE` in `vendite.commesse_attivita_log`, con il giro e lo stato di esecuzione
che aveva. Si fotografano **prima** di liberare, perché la primitiva li azzera.

⭐ Il verbo non chiede un motivo, a differenza di `vendite.fn_annulla_commessa_attivita`: qui non si distrugge niente. Il giornale è
obbligatorio lo stesso: serve il **fatto**, non la ragione, perché «il lavoro è sparito da un lotto» non si confonda con un difetto.

---

### ⚠️ Due cose che sembrano dimenticanze e non lo sono

* **Vale anche per le rettifiche.** L'annullo di una riga manuale ammette solo gli oneri, perché distrugge e lascerebbe l'accredito
  senza documento. Questo verbo non distrugge: una rettifica rimessa in coda rigenera la nota di credito al giro successivo.
* **È sincrono**: due scritture, una transazione, nessuna coda di lavoro. Accodarlo importerebbe il problema dei lavori doppi, che
  qui non esiste.

---

### Un elenco, e due contatori

Riceve un elenco, con la singola attività come caso dell'elenco: una chiamata per attività non sarebbe atomica. Restituisce quante
attività sono tornate disponibili e quante righe di commessa sono tornate da emettere: sono due fatti, e possono divergere.

Le attività si bloccano **prima** di cercare i motivi, in ordine di id. Due riporti insieme non scrivono due eventi per un riporto
solo, e due elenchi che si incrociano non si aspettano a vicenda.

Il permesso è `riporta_da_emettere`, e lo controlla il backend.

---

### Codici errore

* `E_ATTIVITA_RIPORTO_SELEZIONE_VUOTA` — l'elenco è assente o vuoto: è un errore di chi chiama, e non deve uscire come «zero
  riportate».
* `E_ATTIVITA_FATTURABILE_NON_TROVATA` — un'attività non esiste o è fuori dal perimetro.
* `E_ATTIVITA_ANCORA_IN_FATTURA` — è in una fattura: si agisce sulla fattura.
* `E_ATTIVITA_GIA_DA_EMETTERE` — non c'è niente da riportare.
* `E_ATTIVITA_IN_LAVORAZIONE` — è dentro un giro ancora vivo: si aspetta.

---

### Test

* `db/pgtap/vendite/test-riporta-attivita-da-emettere-v1.sql` — il riporto, ogni rifiuto, il giornale, la simmetria fra controllo e
  verbo, la porta che resta chiusa, la frase e il bersaglio.
* `db/pgtap/vendite/test-af-emessa-non-lockata-reset-e-riporto-v1.sql` — l'attività emessa e senza lucchetto, nel giro vivo e in
  quello finito.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il passaggio del primo motivo.

---

### Note di migrazione

* 2026-08-26 — nasce il verbo: prima l'unico rimedio era una scrittura a mano sul database
  (brief-db-lavoro-che-non-torna-indietro).
* 2026-09-12 — «già da emettere» guarda anche la riga di commessa, e si aggiunge il caso dell'attività emessa da un giro vivo: il
  lucchetto da solo chiamava disponibili attività che nessuno avrebbe ripreso.

---

{% include-markdown "signature-core.md" %}
