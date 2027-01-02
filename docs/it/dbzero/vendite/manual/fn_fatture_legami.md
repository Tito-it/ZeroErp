## 📘 Documentazione Concettuale – Funzione `vendite.fn_fatture_legami`

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) — il vocabolario dei tipi: famiglia, sede, chi disfa, come
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture del gruppo
>
> Approfondimento funzioni:
>
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — la legge per dare i motivi ai verbi d'uscita dal lotto
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia comune, che toglie i legami `PULIZIA`
> * [vendite.fn_check_fondo_cancellabile](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile) — il giudizio sul singolo fondo, che resta suo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — i passi della pipeline e le porte del reset

---

### 🎯 Scopo Principale

Dato un gruppo di fatture, elenca tutto ciò che ci sta attaccato: una riga per ogni legame, col suo tipo, dove sta,
in che stato è, chi lo disfa e se ferma.

È la mappa che serve a chi deve disfare una fattura e a chi deve capire perché non si lascia disfare. La leggono i
controlli dei verbi d'uscita dal lotto, ed è la fonte per chi mostra i legami di una fattura all'assistenza. Non scrive e
non solleva errori.

Sta a parte dalla lineage dei documenti, che risponde a «da quale documento nasce questo».

---

### ⭐ Lavora su un gruppo, non su una fattura

Se un legame ferma dipende da che cosa si disfa insieme. La nota di credito ferma la fattura che rettifica quando
resta in piedi; se le due stanno nello stesso gruppo si disfano insieme e non ferma. Per questo la funzione riceve il
gruppo intero, e per ogni legame che porta a un'altra fattura dice chi è, in che stato fiscale è e se sta nel gruppo.

Chi chiede i legami di una fattura sola passa un gruppo di uno: ogni controparte risulta fuori.

---

### Due risposte: ferma la pulizia, ferma il recupero

I verbi non disfano le stesse cose, quindi le risposte sono due.

* **Ferma la pulizia**: il legame impedisce un verbo d'uscita ordinario, come riportare il lotto in lavorazione,
  annullarlo, o togliere la fattura dal lotto. Vale per i tipi che disfa solo la procedura di recupero, per quelli
  che non si disfano da qui, e per quelli della controparte quando la controparte è fuori dal gruppo.
* **Ferma il recupero**: il legame impedisce anche la procedura di recupero. Vale per i tipi che non si disfano da
  qui, e per quelli della controparte fuori dal gruppo.

La regola non è scritta nella funzione: viene da `chi_disfa` del vocabolario.

---

### Lo stato del legame

Dove il record del legame ha uno stato, la funzione lo riporta come testo: il codice del suo vocabolario di stato, o
la sua colonna di stato. Per il numero e per l'arrotondamento, che stanno sulla fattura, è lo stato fiscale della
fattura. Dove il record non ha uno stato, il campo è vuoto.

Il legame `ARROTONDAMENTO` c'è quando il contributo della fattura al saldo del suo ambito, arrotondamento
precedente più attuale, non è zero: cioè quando svuotarla ha qualcosa da stornare.

Il legame `RICHIESTA_MAIL` è la richiesta del cliente di ricevere la fattura per mail
([shop.fatture_mail_richieste](/dbzero/shop/tabelle/fatture_mail_richieste)): una riga per richiesta, col suo stato
(da fare, in invio, fallita). Segue la fattura e non ferma nessuna uscita.

---

### ⚠️ È la regola del tipo, non il giudizio sul record

La funzione dice che un tipo di legame ferma, non se quel singolo record oggi si può togliere. I controlli di dominio
su un record restano dove sono: per un fondo decide ancora la sua check.

---

### ⚠️ L'atto di fondo si legge dalla fattura che lo riceve

Un atto di fondo lega due fatture: una lo dà, l'altra lo riceve. È un satellite di quella che lo **riceve**, e i
legami che passano da lui (l'importo applicato, la riga di distinta, il riporto) compaiono su di lei. Per la fattura
che lo dà è un legame solo, verso la controparte.

---

### ⚠️ Chi chiama vede ciò che può vedere

La funzione legge coi diritti di chi la chiama: un legame su un record fuori dal suo perimetro non compare. Non si
perde niente in silenzio: a fermare una cancellazione resta comunque la chiave esterna.

---

### Chiedere pochi tipi costa poco

La funzione ha un ramo per ogni tipo. Chi filtra il risultato per tipo fa leggere solo i rami che ha chiesto: il
controllo dei verbi d'uscita ne chiede sei, e gli altri non vengono toccati.

---

### Test

* `vendite/test-tipi-legami-fattura-v1.sql` — ogni tipo del vocabolario ha il suo ramo, la forma del risultato, il
  gruppo vuoto, e la nota di credito dentro e fuori dal gruppo, con lo stato della controparte.
* `shop/test-area-clienti-fattura-mail-v1.sql` — la richiesta di mail fra i legami della fattura (7-bis).

---

### Note di migrazione

* 2027-01-01 — il ramo `RICHIESTA_MAIL`.
* 2026-12-23 — nasce insieme al vocabolario dei tipi. Prima ogni controllo cercava da sé i legami che gli servivano:
  uno le rettifiche, un altro il plafond.

---

{% include-markdown "signature-core.md" %}
