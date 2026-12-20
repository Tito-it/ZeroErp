## 📘 Documentazione Concettuale – Funzione `script.fn_valore_parametro_non_conforme`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — la colonna `tipo_valore`, che dichiara la forma di ogni parametro
> * [config.parameter_overrides](/dbzero/config/tabelle/parameter_overrides) — gli override, che rispettano la stessa forma
>
> Approfondimento funzioni:
>
> * [config.trgfn_parameters_guard_tipo_valore](/dbzero/config/funzioni/trgfn_parameters_guard_tipo_valore) — la forma del default, quando lo si scrive
> * [config.trgfn_parameter_overrides_guard_tipo_valore](/dbzero/config/funzioni/trgfn_parameter_overrides_guard_tipo_valore) — la forma di un override, quando lo si scrive
> * [script.fn_intero_positivo_da_testo](/dbzero/script/funzioni/fn_intero_positivo_da_testo) — il lettore che prende da qui la forma «intero positivo»
>
> Guide:
>
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — la forma del valore

---

### 🎯 Scopo Principale

Dice se il valore di un parametro ha la forma del suo tipo: nulla se ce l'ha, altrimenti la forma attesa in parole, da mettere nel messaggio d'errore.

È la sede unica delle forme dei valori dei parametri: i guard di scrittura e i lettori che convertono un valore la chiedono qui, e non riscrivono le regole.

---

### Le forme sono canoniche

| Tipo | Che cosa ammette |
| --- | --- |
| `BOOLEANO` | `true` o `false`, in minuscolo |
| `INTERO_POSITIVO` | un intero da 1 a 999999 |
| `INTERO_NON_NEGATIVO` | un intero da 0 a 999999 |
| `DECIMALE_POSITIVO` | un numero maggiore di zero |
| `DECIMALE_NON_NEGATIVO` | un numero da zero in su |
| `DECIMALE_NON_NEGATIVO_O_VUOTO` | come il precedente, oppure la stringa vuota, che vuol dire «non impostato» |
| `DATA` | una data nella forma anno-mese-giorno, che esista davvero |
| `TESTO` | qualunque valore |

* Gli interi non hanno segno né zeri iniziali; i decimali hanno il punto, al più dodici cifre intere e sei decimali.
* Niente tolleranza sugli spazi: un valore con uno spazio in testa o in coda non è conforme. Una forma sola per ogni valore vuol dire che chi lo legge può convertirlo senza ripulirlo.
* Una data deve esistere: il trenta febbraio ha la forma giusta ed è rifiutato.
* Un valore nullo non è conforme a nessun tipo.

---

### La forma, non il dominio

Il tipo dice solo la forma. Il confine del dominio (un giorno del mese fra 1 e 31, una percentuale fino a 100) lo controlla chi legge il parametro; che un codice esista in un catalogo lo controlla il registro dei parametri che puntano a una riga.

---

### Un tipo sconosciuto è un errore di chiamata

Il vocabolario dei tipi è quello del vincolo sulla colonna `tipo_valore`, e la funzione ha un ramo per ciascuno. Un tipo che la funzione non conosce non è un valore sbagliato, è una chiamata sbagliata: `E_SCRIPT_CHIAMATA_NON_VALIDA`. Chi aggiunge un tipo al vincolo aggiunge il suo ramo qui; un pgTAP verifica che ogni tipo del vincolo ne abbia uno.

---

### Chi la usa

* i due guard di scrittura, sul default e sugli override, che rifiutano un valore fuori forma con `E_PARAMETER_VALORE_NON_CONFORME`; quello sul default rifiuta anche il cambio di tipo di un parametro che ha override fuori dalla forma nuova (`E_PARAMETER_OVERRIDE_NON_CONFORME_AL_TIPO`);
* `script.fn_intero_positivo_da_testo`, che legge un parametro intero positivo e si ferma se la forma non c'è.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il tipo passato non è nel vocabolario.

---

### Test

* `db/pgtap/config/test-parameters-tipo-valore-v1.sql` — ogni tipo del vincolo ha il suo ramo, il tipo sconosciuto, la tabella delle forme, i due guard di scrittura.
* `db/pgtap/script/test-intero-positivo-da-testo-v1.sql` — il lettore che prende da qui la forma «intero positivo».

---

### Note di migrazione

* 2026-10-31 — nasce con la colonna `tipo_valore`: la forma del valore si controlla quando si scrive il parametro, e non più solo dove lo si legge.

---

{% include-markdown "signature-core.md" %}
