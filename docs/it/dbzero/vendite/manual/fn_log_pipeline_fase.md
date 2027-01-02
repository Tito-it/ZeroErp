## 📘 Documentazione Concettuale – Funzione `vendite.fn_log_pipeline_fase`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — il giornale in cui scrive
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto, da cui copia tipo e stato operativo
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — dice se il documento è uscito dal giro
>
> Approfondimento viste:
>
> * [vendite.vw_segnalazioni_con_documento_ignoto](/dbzero/vendite/views/vw_segnalazioni_con_documento_ignoto) — le segnalazioni che nominano un documento sconosciuto al lotto
> * [dbops.vw_codici_errore_da_dichiarare](/dbzero/dbops/views/vw_codici_errore_da_dichiarare) — i codici non registrati a catalogo
>
> Approfondimento funzioni:
>
> * [script.fn_gruppi_di_commessa_nel_lotto](/dbzero/script/funzioni/fn_gruppi_di_commessa_nel_lotto) — dalla commessa ai suoi documenti nel lotto
> * [vendite.fn_log_lotto_esito_fatture](/dbzero/vendite/funzioni/fn_log_lotto_esito_fatture) — l'esito del lotto dedotto dalle fatture
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — l'uscita, che si racconta da qui
>
> Guide:
>
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — a quale registro si scrive

---

### 🎯 Scopo Principale

Scrive una riga nel giornale di un lotto di fatturazione: una fase raggiunta, un avviso o una critica.

⭐ È **l'unico canale** di scrittura di `vendite.fatturazione_lotti_log`, per il database e per il backend: tutto ciò che
quel registro deve poter contenere passa da qui, o non ci arriva.

---

### Che cosa mette di suo

* **Tipo di lotto e stato operativo** li copia dal lotto al momento della scrittura.
* **L'orario** è l'istante della scrittura, non quello della transazione: la storia di un lotto unisce tre registri i
  cui contatori di riga non sono confrontabili fra loro, e senza orari distinti non sarebbe ordinabile.
* **Il messaggio**, se manca, è il nome della fase.

---

### Di chi è la segnalazione: `p_gruppo_key`

Una segnalazione che riguarda **un documento** lo dichiara.

| Valore | Significato | Conseguenza |
| --- | --- | --- |
| una chiave di gruppo | la segnalazione è **di quel documento** | se è critica, smette di bloccare il giro quando quel documento ne esce |
| vuoto | la segnalazione è **del giro** (emittente non risolto, configurazione mancante) | se è critica **blocca**, e non c'è nessun documento da togliere |

⚠️ Il vuoto è un valore **dichiarato**, non un'assenza di informazione: una critica del giro *deve* fermare il giro.

⭐ **Chi non ha il documento ma ha la commessa**, il caso tipico del pull, la converte con
`script.fn_gruppi_di_commessa_nel_lotto` e scrive **una riga per documento**. Se la conversione non trova niente, si
scrive **una** riga senza documento: il fallimento c'è stato, e va registrato.

⛔ **Il database non deriva il proprietario da sé.** Lo si potrebbe ricavare risalendo dalla commessa al suo documento
d'origine, cioè proprio il dato che manca nel fallimento più tipico. Una derivazione che smette di funzionare nel caso
per cui serve è una trappola. **Lo dichiara chi scrive.**

---

### ⛔ Di un documento uscito non si segnala più niente

Avvisi e critiche che nominano un documento **uscito dal giro** non si scrivono: la funzione esce senza errore, con una
nota per chi guarda il log del server. Al rilancio la sua commessa può fallire ancora, e senza questa regola nascerebbe
una critica a ogni giro su un documento che non è più in gioco.

Le righe **informative** passano: sono fatti del giornale, e l'uscita stessa è un fatto che si racconta così.

La regola vale da adesso in avanti: non ritira le segnalazioni scritte prima dell'uscita, che restano leggibili e non
contano più.

---

### Una stringa vuota è assenza, ma qui costa

Una chiave di soli spazi diventa vuota, e il caso si **dichiara** con un `WARNING`. La colonna ha due stati soli: un
terzo passerebbe per «nomina un documento», e quella riga bloccherebbe il lotto per sempre senza che nessuno possa
toglierla.

---

### La commessa: `p_commessa_id`

Dice **di quale commessa** parla la segnalazione, accanto a di quale documento. La dichiara chi scrive: il pull ha la
commessa in mano, perché è da lì che ricava i documenti. Serve al riferimento della scheda Critiche: un documento senza
numero (un consumo) si nomina col codice della commessa **di quel lotto**, anche quando quella commessa è poi chiusa.

Un id assente o non positivo si scrive vuoto, senza sollevare.

---

### Il codice dell'errore: `p_error_code`

Finisce dentro il `meta`, e la differenza col documento non è un dettaglio:

| | Dove sta | Perché |
| --- | --- | --- |
| il documento e la commessa | una **colonna** | sono **chiavi di aggancio**: il conteggio del lotto e la lista delle segnalazioni ci si collegano |
| il codice dell'errore | dentro `meta` | è un dato **locale alla riga**, non un asse di ricerca |

Se il `meta` passato ne porta già uno, vince quello del parametro.

---

### ⛔ Un riferimento sbagliato non fa fallire il log

Non c'è **nessuna** verifica che il codice sia a catalogo, né che documento e commessa esistano davvero. È deliberato:
questa funzione viene chiamata mentre si gestisce un errore altrui, e fallire lì sostituirebbe il guasto vero con il
proprio. Le due viste in testa guardano questi casi senza bloccare.

⚠️ La promessa vale per codice, documento e commessa. **Lotto e livello si controllano**: un lotto non indicato o che non
si vede, o un livello fuori da `I`, `W`, `C`, sollevano.

---

### ⚠️ Che cosa oggi non copre

* **Il lotto che non si vede ha la frase sbagliata.** Un lotto inesistente o fuori dal perimetro risponde
  `E_VALORE_MANCANTE`, la cui frase invita a indicare un valore obbligatorio; le funzioni vicine usano
  `E_LOTTO_NON_TROVATO` (LF-4).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto non indicato o non positivo, livello assente o fuori vocabolario.
* `E_VALORE_MANCANTE` — il lotto non esiste o chi scrive non lo vede (vedi sopra).

---

### Test

* `db/pgtap/vendite/test-gruppo-key-segnalazioni-v1.sql` — il documento nella colonna, la chiave di soli spazi, chi ferma
  il giro.
* `db/pgtap/vendite/test-uscita-documento-dal-giro-v1.sql` — la critica su un documento uscito non si scrive,
  l'informativa sì.
* `db/pgtap/vendite/test-fatture-log-error-code.sql` — il codice dell'errore.
* `db/pgtap/vendite/test-riferimento-gruppo-fatturabile-v1.sql` — la commessa della segnalazione.

---

### Note di migrazione

* 2026-08-21 — accetta il codice dell'errore (brief-db-liste-drawer-lotto).
* 2026-09-08 — accetta il documento (brief-db-uscita-documento-dal-giro §6.1).
* 2026-09-09 — avvisi e critiche su un documento uscito non si scrivono più
  (brief-db-il-marcatore-scrive-su-un-documento-uscito).
* 2026-11-08 — accetta la commessa.

---

{% include-markdown "signature-core.md" %}
