## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fondi_source_guard_transizione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — la tabella sorvegliata
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source) — la nascita `DISPONIBILE`
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — la nascita `ASSEGNATO`, il riporto
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — da `DISPONIBILE` ad `ASSEGNATO`
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — ad `ANNULLATO`, quando la sorgente si è coperta
> * [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — ad `ANNULLATO`, se la distinta contabile è chiusa
> * [pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_marca_fondo_eseguito) — ad `ESEGUITO`, quando la riga contabile del fondo si registra
> * [vendite.trgfn_fondi_source_guard_importo](/dbzero/vendite/funzioni/trgfn_fondi_source_guard_importo) · [vendite.trgfn_fondi_source_guard_motivo](/dbzero/vendite/funzioni/trgfn_fondi_source_guard_motivo) · [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — gli altri presidi della stessa tabella
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il fondo fattura visto dagli incassi

---

### 🎯 Scopo Principale

Fa rispettare il cammino degli stati di un atto di fondo, dalla nascita in poi: quattro stati, e due da cui non si torna.

```text
      nasce                        nasce (riporto)
        │                                │
        ▼                                ▼
  ┌───────────────┐   applica     ┌───────────────┐
  │  DISPONIBILE  │──────────────►│   ASSEGNATO   │
  │               │◄──────────────│               │
  └───────┬───────┘  disassegna   └───┬───────┬───┘
          │       (nessuno la fa)     │       │  la riga contabile
          │                           │       │  viene REGISTRATA
          ▼                           ▼       ▼
        ┌───────────────────────────────┐   ┌───────────────┐
        │           ANNULLATO           │   │   ESEGUITO    │
        └───────────────────────────────┘   └───────────────┘
                  ← definitivo                 ← definitivo
```

Ogni altro passaggio è rifiutato, e il messaggio dice **da dove a dove** si stava andando.

---

### ⭐ La matrice comincia dalla nascita

| Stato | Alla nascita | Perché |
| --- | --- | --- |
| `DISPONIBILE` | ammesso | è il giro automatico |
| `ASSEGNATO` | ammesso | è il riporto: nomina già la fattura di destinazione, e farlo nascere disponibile sarebbe un credito che aspetta una decisione già presa |
| `ESEGUITO` | rifiutato | un trasferimento non si dichiara: si registra |
| `ANNULLATO` | rifiutato | non si toglie dal tavolo denaro che non c'è mai stato |

Un atto che nascesse già definitivo sarebbe un record che non è mai stato vero.

---

### ⭐ Perché `ESEGUITO` è definitivo

Descrive **un fatto già avvenuto**: il trasferimento è registrato in contabilità. Uscire da lì non annullerebbe la registrazione, la renderebbe soltanto
**invisibile all'atto che l'ha prodotta**, cioè lo stesso denaro contato due volte.

Ha una parola sua perché «già eseguito» non è «non si fa più»: con `ANNULLATO` il record direbbe che il trasferimento non c'è, mentre la figlia ne porta
l'importo. E chi legge i fondi filtra sullo **stato**: un atto eseguito esce da solo da tutti i giri.

---

### ⭐ Perché `ANNULLATO` è definitivo

Un fondo annullato è **denaro tolto dal tavolo**. Riaprirlo rimetterebbe in gioco quella cifra **senza che nessuno l'abbia deciso una seconda volta**, e senza
lasciare traccia della prima decisione.

Se quel fondo serve di nuovo, si compie un **atto nuovo**. La differenza si vede quando si va a leggere: due righe raccontano che è successo due volte, una riga
riscritta racconta che non è mai successo.

---

### ⚠️ Da `ASSEGNATO` a `DISPONIBILE` si può, ma non lo fa nessuno

Quando la figlia si svuota il reset **cancella** l'atto non eseguito invece di riaprirlo, perché riaprirlo vorrebbe dire riportarsi dietro l'importo vecchio. Il
passaggio resta ammesso come unica strada per disfare l'assegnazione *senza* cancellare l'atto. È un candidato alla rimozione, e toglierlo è una decisione di
dominio (FO-25).

---

### Quando scatta, e che cosa lascia al vincolo

Alla nascita e a ogni scrittura dello stato. Riscrivere lo stesso stato non è un passaggio, e passa. Uno stato di partenza fuori dal vocabolario non ha passaggi
ammessi.

⚠️ **Il guard parla prima del vincolo** `chk_fondi_source_stato`: uno stato fuori vocabolario riceve il codice di dominio, non la violazione del vincolo. Il
vincolo resta come rete per le strade che il trigger non percorre.

Parla anche prima del guard del motivo: un passaggio non ammesso ad `ANNULLATO` riceve questo rifiuto, non la richiesta di un motivo.

---

### ⭐ Perché non è una tabella di transizioni

Sono quattro valori interni, senza etichette da tradurre né azioni dell'interfaccia da abilitare: una tabella sarebbe una configurazione che nessuno
configura. È diverso il caso delle righe contabili di `pagamenti`, dove la matrice *è* una tabella perché gli stati li muove un operatore.

---

### ⚠️ Non confondere con il blocco delle colonne

| | Che cosa difende | Errore |
| --- | --- | --- |
| **questo guard** | il **cammino** fra gli stati | `E_FONDO_STATO_NON_AMMESSO` |
| il blocco delle colonne | l'**identità** dell'atto (importo, sorgente, tipo, origine) | `E_FONDO_ATTO_IMMUTABILE` |

Il primo dice «da qui non si va lì», il secondo «questo non si tocca, mai». Insieme rendono la riga un **atto**: una cosa che si compie e si annulla, non un
valore che si aggiorna.

---

### Codici errore

* `E_FONDO_STATO_NON_AMMESSO` — nascita in uno stato definitivo, o passaggio fuori dalla matrice. Alla nascita lo stato di partenza è vuoto, e la frase dice
  «creazione».

---

### Test

* `db/pgtap/vendite/test-fondo-fattura-cancellazione.sql` — le nascite ammesse e quelle rifiutate.
* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — da `ESEGUITO` non si esce.
* `db/pgtap/vendite/test-fondi-fattura-governo.sql` — lo stato fuori vocabolario, fermato dal guard, col vincolo sotto.
* `db/pgtap/vendite/test-fondi-source-guard-motivo-v1.sql` — parla prima del guard del motivo.

---

### Note di migrazione

* 2026-08-15 — nasce con tre stati. Un quarto, `REVOCATO`, era previsto per un meccanismo di revoca e riemissione caduto insieme al ricalcolo dei fondi
  (brief-db-fondo-fattura-ricalcolo-e-governo).
* 2026-08-21 — entra `ESEGUITO`.
* 2026-08-31 — il guard vale anche alla nascita; prima lo stato iniziale lo decideva chi scriveva.

---

{% include-markdown "signature-core.md" %}
