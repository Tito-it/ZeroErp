## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_backlog_documenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.motivi_fermo](/dbzero/config/tabelle/motivi_fermo) — la classe e l'azione di ogni motivo
>
> Approfondimento viste:
>
> * [vendite.vw_dash_fatturazione_documenti](/dbzero/vendite/views/vw_dash_fatturazione_documenti) — i documenti, col motivo per cui sono fermi
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) · [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — il lavoro arretrato dei resi
> * [vendite.vw_dash_backlog_riepilogo](/dbzero/vendite/views/vw_dash_backlog_riepilogo) — i contatori
>
> Approfondimento funzioni:
>
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno da cui si conta l'anzianità
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — la lente del backlog, motivo per motivo

---

### 🎯 Scopo Principale

Che cosa è fermo prima della fattura, da quanto, e che cosa serve per sbloccarlo: la lista dei documenti che chiedono un'azione.

L'asse non è la competenza, che un documento fermo spesso non ha: è l'**anzianità**, insieme a ciò che si può fare.

---

### Chi c'è: i documenti e i resi

La lista unisce tre parti:

1. i documenti di tutte le aree che hanno un motivo di fermo;
2. i resi con merce da rispedire al cliente;
3. i resi con merce già fatturata per cui l'accredito è **dovuto**. Un accredito facoltativo è un'opzione, non un arretrato, e qui non entra.

I resi non stanno fra gli altri documenti perché vanno nel verso opposto: non alimentano la commessa, la correggono. Nel backlog invece ci
stanno, perché hanno lavoro arretrato vero.

---

### ⭐ La classe decide chi entra, ed è configurazione

Ogni motivo ha una classe, in `config.motivi_fermo`:

| Classe | Che cosa vuol dire |
| --- | --- |
| `RECUPERABILE` | lavoro interno: si fa e si sblocca |
| `SOLLECITO_CLIENTE` | la palla è al cliente |
| `ANOMALIA` | qualcosa non torna, da rivedere |
| `FISIOLOGICO` | è normale che sia così: **resta fuori** dalla lista |

La classe si legge una volta, dopo aver unito le tre parti: nessuna area ha un caso speciale. Cambiare la classe di un motivo cambia il backlog senza
toccare la vista.

⚠️ **Un motivo che la configurazione non conosce compare come anomalia**, non sparisce in silenzio. Un motivo nuovo si aggiunge alla
configurazione prima di farlo uscire da una vista.

---

### L'anzianità

È il numero di giorni fra la data di riferimento e il giorno operativo, quello che il sistema considera oggi. La data di riferimento è quella
del documento; per una commessa il mese della riga; per un contratto l'addebito più vecchio che aspetta; per un reso la data del reso.

L'ordine per anzianità lo mette chi legge.

---

### Il valore fermo

È il totale meno ciò che è già passato avanti. Dove non c'è una misura in euro, come per offerte, contratti e resi, è **vuoto** e non zero. Sui resi
le unità sono le righe del reso con quel motivo.

---

### Un reso può comparire due volte

Una riga è un reso **per motivo**. Un reso misto, con una parte da rispedire e una da accreditare, ha davvero due cose in corso, ciascuna con la sua
azione. È la sola area in cui succede, ed è voluto: non è un doppione da togliere.

---

### ⚠️ L'azienda dei resi si legge in un'altra colonna

Il nome dell'azienda c'è su ogni riga. Dei suoi due identificativi, `emittente_soggetto_ruolo_id` è valorizzato solo sulle commesse: per filtrare si
usa `emittente_fiscale_id`, che sulle commesse è vuoto.

Le colonne della vista sono elencate una per una: una colonna nuova nata nella vista a monte qui va aggiunta a mano.

---

### Per ordinare per numero

Si ordina per area, poi per anno, serie e progressivo, poi per codice. Sui resi la serie è vuota. Le tre colonne sono vuote per preventivi,
offerte e contratti, che non hanno un registro: fra loro ordina il codice.

---

### Chi vede che cosa

Ogni operatore vede i documenti delle sue aziende. Le commesse hanno in più un filtro dentro la loro vista: senza un utente nella sessione la
loro parte è vuota, anche per chi scavalca le regole di visibilità.

---

### Test

* `db/pgtap/vendite/test-vw-dash-backlog-v1.sql` — le classi, e che ogni motivo emesso sia in configurazione.
* `db/pgtap/vendite/test-vw-dash-backlog-resi-v1.sql` — i resi.
* `db/pgtap/vendite/test-vw-dash-contratti-giudizio-v1.sql` — i contratti.
* `db/pgtap/vendite/test-viste-dash-emittente-v1.sql` — il nome dell'azienda.

---

### Note di migrazione

* 2026-07-18 — entrano i resi, e la vista diventa un'unione.
* 2026-10-31 — entrano i contratti: prima il loro giudizio era sospeso.

---

{% include-markdown "signature-core.md" %}
