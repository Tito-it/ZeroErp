> **Ultimo aggiornamento**: 13 dicembre 2026

### 🏗️ Lo stato del dominio `magazzino`

Il modello del magazzino è raccontato per intero nella guida
**[Il magazzino](/guide/gestione-magazzino)**: le anagrafiche e la loro fine, il registro, il valore, la
disponibilità e i blocchi, i documenti interni, le operazioni degli altri domini, i permessi. Qui resta la mappa
tecnica dello schema.

```text
operazione (riga di inventario, di rettifica, di trasferimento · prelievo di bolla · rientro di reso)
   └─→ PORTA     magazzino.fn_scrivi_movimento   (l'unica scrittura: controlla, blocca, valorizza)
          └─→ registro  magazzino.movimenti   (sorgente a catalogo · quantità con segno in unità base · identità per tranche)
                 ├─→ giacenza       vw_giacenza, vw_giacenza_ubicazione
                 ├─→ valore         magazzino.valore_giacenza   (somma del valore dei movimenti, ricostruibile: fn_ricalcola_valore_giacenza)
                 │                    └─→ vw_costo_medio, vw_costo_medio_globale, vw_giacenza_valorizzata
                 └─→ disponibilità  vw_disponibilita, vw_disponibilita_articolo   (giacenza + blocchi aperti)
attese   magazzino.movimenti_attesi   (blocco manuale: ciò che i documenti non dicono)
```

* **La porta** è `fn_scrivi_movimento` (`SECURITY DEFINER`). Le regole che applica hanno ciascuna una sede sola,
  letta anche dai pulsanti: la riga in `script.fn_check_riga_magazzino`, la merce e i blocchi in
  `script.fn_check_disponibilita_uscita`, i giorni contati in `script.fn_check_registro_chiuso`. I lucchetti li
  prende `fn_prendi_lucchetti_registro`, lo storno di un documento lo scrive `fn_storna_movimenti_sorgente`.
* **Il registro non conosce chi lo usa**: le registrazioni di bolla e reso stanno in `vendite`, e nessun oggetto di
  `magazzino` nomina uno schema di processo. Lo presidia `dbops.vw_magazzino_dipendenze_inverse`, che deve restare
  vuota.
* **Le famiglie**: anagrafiche (`magazzini`, `ubicazioni`, `lotti`, `assets`, `causali`); documenti interni
  (`inventari`, `rettifiche`, `trasferimenti`, con le righe); eventi dei seriali (`eventi_assets`); registro e
  derivati (`movimenti`, `movimenti_attesi`, `valore_giacenza` e le sette viste, tutte `security_invoker`); note
  (`magazzino.note`, partizionata per bersaglio).
* **Il perimetro**: tutto ciò che porta merce o valore è sotto row level security, ancorato all'emittente del
  magazzino, con il meccanismo comune del progetto
  ([Linee guida SQL — sezione 10](/linee-guida-sql#10-row-level-security-rls)). Fuori, per costruzione, i
  vocabolari uguali per tutti (`causali`, `config.tipi_ubicazione`, `config.assets_ownership`).
* **La scrittura**: le tabelle sono in sola lettura per l'applicazione, e ogni gesto ha il suo verbo (il modello
  comune è nella nota dei verbi di scrittura).
