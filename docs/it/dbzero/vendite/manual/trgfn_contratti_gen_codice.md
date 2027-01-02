## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_contratti_gen_codice`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la tabella su cui è montato
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — la riga `contratto`, che la fa nascere
>
> Approfondimento funzioni:
>
> * [script.fn_generate_codice](/dbzero/script/funzioni/fn_generate_codice) — il generatore dei codici
> * [script.trgfn_config_sistema_codici_sync_gen_codice](/dbzero/script/funzioni/trgfn_config_sistema_codici_sync_gen_codice) — scrive questa funzione dalla configurazione

---

### 🎯 Scopo Principale

Dà il numero a un contratto quando chi lo scrive non lo indica, chiedendolo al generatore dei codici. Un numero indicato non si tocca.

---

### Quando scatta

Alla nascita del contratto, e quando qualcuno scrive la colonna del numero. Nel secondo caso in pratica non arriva a lavorare: il numero di un contratto non si cambia (`E_CODICE_NON_MODIFICABILE`), e quel lucchetto parla prima.

---

### ⚠️ È generata: non si modifica a mano

La funzione, il suo trigger e la sequenza nascono da una riga di `config.sistema_codici`, uguali per tutti i documenti che hanno un codice. Una modifica fatta qui si perde alla prima riscrittura. Per cambiare prefisso o lunghezza, o per spegnerla, si cambia la
configurazione.

---

### Codici errore

La funzione non ne ha di suoi: se manca la configurazione del codice lo dice il generatore (`E_SEQUENZA_NON_CONFIGURATA`).

---

{% include-markdown "signature-core.md" %}
