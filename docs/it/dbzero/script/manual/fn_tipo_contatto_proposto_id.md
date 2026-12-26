## 📘 Documentazione Concettuale – Funzione `script.fn_tipo_contatto_proposto_id`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_contatti](/dbzero/config/tabelle/tipi_contatti) — il catalogo dei tipi, cercato per codice interno
> * [config.parameter_fk_surrogate](/dbzero/config/tabelle/parameter_fk_surrogate) — il registro che controlla il parametro quando lo si scrive
>
> Approfondimento funzioni:
>
> * [script.fn_parametro_obbligatorio_di_sessione](/dbzero/script/funzioni/fn_parametro_obbligatorio_di_sessione) — la lettura del parametro, con la cascata degli override della sessione
> * [script.fn_stato_proposto_id](/dbzero/script/funzioni/fn_stato_proposto_id) — la stessa regola, per lo stato
> * [anagrafiche.fn_garanzia_tipo_proposto](/dbzero/anagrafiche/funzioni/fn_garanzia_tipo_proposto) — la stessa regola, per il tipo di garanzia
>
> Guide:
>
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — il contatto di default che nasce col soggetto
> * [Configurazione e gestione dei parametri](/guide/configurazione-e-gestione-parametri) — la cascata degli override

---

### 🎯 Scopo Principale

Restituisce il tipo di contatto che si propone quando chi crea un soggetto non lo dice: quello indicato dal parametro `TIPO_CONTATTO_PROPOSTO`, che contiene il codice interno del tipo.

---

### È una proposta, e la si può cambiare per contesto

Il parametro si legge con la cascata degli override e il contesto della sessione: valgono gli override per
utente, per gruppo, per azienda attiva e per funzione. Il livello «per funzione» usa il nome che il
chiamante passa come `p_chi`, così un'azienda può proporre un tipo diverso per i soggetti che crea, o una
sola porta può proporre un tipo diverso dalle altre.

---

### Chi la chiama

* `anagrafiche.fn_crea_soggetto_pf` e `anagrafiche.fn_crea_soggetto_pg`, quando il chiamante non passa il
  tipo del contatto di default; ognuna passa il proprio nome.
* `script.fn_applica_crea_utente_tecnico`, per il contatto del soggetto dell'utente tecnico; passa il nome
  del verbo pubblico, `script.fn_crea_utente_tecnico`, quindi è su quel nome che si scrive un override.

---

### Valida e non ripiega

Il parametro assente o vuoto lo rifiuta la lettura del parametro; un codice che non indica nessun tipo lo
rifiuta il giudizio comune (`script.fn_parametro_riga_proposta_id`), che cerca il tipo dove il registro dichiara. Non c'è mai un ripiego sul «primo tipo per id» né su un codice scritto nel corpo.
Il codice interno è unico, quindi indica al più un tipo.

Il registro `config.parameter_fk_surrogate` controlla già, quando si scrive il parametro o un suo override,
che il codice sia un tipo esistente; qui il controllo resta come rete, per un tipo tolto dopo o un codice
scritto col registro spento.

Lettura e giudizio hanno ciascuno la sua sede, comune alle funzioni del valore proposto
(`script.fn_stato_proposto_id`, `anagrafiche.fn_garanzia_tipo_proposto`,
`anagrafiche.fn_iscrizione_cliente_proposto`): questa funzione dice solo quale parametro e per chi.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il parametro è assente o vuoto (dalla lettura del parametro).
* `E_DEFAULT_ERRATO` — il codice del parametro non indica nessun tipo di contatto; il contesto porta la
  tabella, il parametro, il valore e chi chiedeva.

---

### Test

* `test-tipo-contatto-proposto-v1.sql` — le due porte senza tipo davanti a un tipo con id minore di tutti,
  gli override per funzione, la configurazione rotta che non ripiega;
* `test-fn-crea-utente-tecnico.sql` — l'utente tecnico segue l'override;
* `test-fn-parametro-obbligatorio-di-sessione-v1.sql` — le tre funzioni del codice proposto leggono il
  parametro dalla sede unica, e nessuna lo rilegge da sé.

---

### Note di migrazione

* 2026-11-24 — prende il posto di tre scelte diverse per la stessa cosa: il primo tipo per id del catalogo
  nelle due porte di creazione del soggetto e nel builder pgTAP delle persone giuridiche; `'PRINCIPALE'`
  scritto nel corpo della fabbrica degli utenti tecnici, senza controllo; `script.fn_get_tipo_contatto_id`,
  che cercava un tipo per codice ma non aveva chiamanti ed è stata ritirata, con il codice
  `E_DEFAULT_CONTATTO_MISSING`.
* 2026-12-23 — la ricerca del tipo e il rifiuto passano al giudizio comune: tabella e colonna le dichiara il
  registro, e non sono più ripetute qui.

---

{% include-markdown "signature-core.md" %}
