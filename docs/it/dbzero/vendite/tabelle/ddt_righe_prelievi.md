{% include-markdown "it/dbzero/vendite/manual/ddt_righe_prelievi.md" %}
# 📚 Tabella `ddt_righe_prelievi`

> 📝 **Descrizione**
>
> I prelievi di una riga di bolla: quanta merce esce, da quale lotto, con quale seriale, da quale ubicazione. La riga e' l'unita' commerciale (prezzo, IVA, legame all'ordine), il prelievo quella fisica: la stessa riga puo' uscire da piu' lotti senza spezzarsi. E' la sorgente del movimento di magazzino (DDT_VENDITA_PRELIEVO): un prelievo, uno scarico; due per la bolla di trasferimento, l'uscita e l'arrivo (ubicazione_arrivo_id). Si muove cio' che il magazzino gestisce, al livello piu' alto: senza componente l'articolo della riga; con ddt_riga_componente_id un componente gestito di un kit non gestito (vendite.trgfn_ddt_righe_prelievi_guard). Per la merce semplice (niente lotto, seriale ne' ubicazioni) il prelievo lo crea da se' il verbo dell'emissione (vendite.fn_cambia_stato_ddt). Si scrive, si cambia e si toglie solo con la bolla in bozza, salvo ubicazione_arrivo_id in EMESSO e SPEDITO (vendite.trgfn_doc_righe_lock_fuori_bozza); ddt_riga_id e ddt_riga_componente_id non cambiano mai: il prelievo si toglie e se ne scrive un altro (lucchetto delle colonne, dbops.automation_lock_columns, E_DDT_PRELIEVO_RIGA_IMMUTABILE).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| ddt_riga_id | bigint | NO |  |
| ddt_riga_componente_id | bigint | YES |  |
| qta | numeric | NO |  |
| lotto_id | bigint | YES |  |
| asset_id | bigint | YES |  |
| ubicazione_id | bigint | YES |  |
| ubicazione_arrivo_id | bigint | YES |  |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_ddt_righe_prelievi_asset_qta_unitaria |  |
| CHECK | chk_ddt_righe_prelievi_qta_finito |  |
| CHECK | chk_ddt_righe_prelievi_qta_positiva |  |
| FOREIGN KEY | fk_ddt_righe_prelievi_asset | asset_id |
| FOREIGN KEY | fk_ddt_righe_prelievi_componente | ddt_riga_componente_id |
| FOREIGN KEY | fk_ddt_righe_prelievi_lotto | lotto_id |
| FOREIGN KEY | fk_ddt_righe_prelievi_riga | ddt_riga_id |
| FOREIGN KEY | fk_ddt_righe_prelievi_ubicazione | ubicazione_id |
| FOREIGN KEY | fk_ddt_righe_prelievi_ubicazione_arrivo | ubicazione_arrivo_id |
| PRIMARY KEY | pk_ddt_righe_prelievi | id |
| UNIQUE | uq_ddt_righe_prelievi_posizione | ddt_riga_id, ddt_riga_componente_id, lotto_id, asset_id, ubicazione_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_ddt_righe_prelievi | `CREATE UNIQUE INDEX pk_ddt_righe_prelievi ON vendite.ddt_righe_prelievi USING btree (id)` |
| uq_ddt_righe_prelievi_posizione | `CREATE UNIQUE INDEX uq_ddt_righe_prelievi_posizione ON vendite.ddt_righe_prelievi USING btree (ddt_riga_id, ddt_riga_componente_id, lotto_id, asset_id, ubicazione_id) NULLS NOT DISTINCT` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_ddt_righe_prelievi_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('ddt_riga_componente_id', 'E_DDT_PRELIEVO_RIGA_IMMUTABILE', 'ddt_riga_id', 'E_DDT_PRELIEVO_RIGA_IMMUTABILE')` |
| trg_ddt_righe_prelievi_a05_doc_bozza_ins_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION vendite.trgfn_doc_righe_lock_fuori_bozza('DDT_VENDITA', 'ddt_riga_id', 'DRAFT', 'RIGA', 'ubicazione_arrivo_id', 'EMESSO,SPEDITO')` |
| trg_ddt_righe_prelievi_a05_doc_bozza_ins_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION vendite.trgfn_doc_righe_lock_fuori_bozza('DDT_VENDITA', 'ddt_riga_id', 'DRAFT', 'RIGA', 'ubicazione_arrivo_id', 'EMESSO,SPEDITO')` |
| trg_ddt_righe_prelievi_a05_doc_bozza_ins_upd_dlt | BEFORE | INSERT | `EXECUTE FUNCTION vendite.trgfn_doc_righe_lock_fuori_bozza('DDT_VENDITA', 'ddt_riga_id', 'DRAFT', 'RIGA', 'ubicazione_arrivo_id', 'EMESSO,SPEDITO')` |
| trg_ddt_righe_prelievi_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_ddt_righe_prelievi_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_ddt_righe_prelievi_a10_assets_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'assets', 'attivo', 'asset_id', 'id')` |
| trg_ddt_righe_prelievi_a10_assets_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'assets', 'attivo', 'asset_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ddt_righe_componenti_require_93f6e8 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'ddt_righe_componenti', 'attivo', 'ddt_riga_componente_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ddt_righe_componenti_require_93f6e8 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'ddt_righe_componenti', 'attivo', 'ddt_riga_componente_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ddt_righe_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'ddt_righe', 'attivo', 'ddt_riga_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ddt_righe_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'ddt_righe', 'attivo', 'ddt_riga_id', 'id')` |
| trg_ddt_righe_prelievi_a10_guard_kit_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION vendite.trgfn_ddt_righe_prelievi_guard()` |
| trg_ddt_righe_prelievi_a10_guard_kit_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION vendite.trgfn_ddt_righe_prelievi_guard()` |
| trg_ddt_righe_prelievi_a10_guard_rif_asset_emittente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_riferimento_stesso_emittente('ddt_riga', 'ddt_riga_id', 'asset', 'asset_id')` |
| trg_ddt_righe_prelievi_a10_guard_rif_asset_emittente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_riferimento_stesso_emittente('ddt_riga', 'ddt_riga_id', 'asset', 'asset_id')` |
| trg_ddt_righe_prelievi_a10_guard_rif_lotto_emittente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_riferimento_stesso_emittente('ddt_riga', 'ddt_riga_id', 'lotto_magazzino', 'lotto_id')` |
| trg_ddt_righe_prelievi_a10_guard_rif_lotto_emittente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_riferimento_stesso_emittente('ddt_riga', 'ddt_riga_id', 'lotto_magazzino', 'lotto_id')` |
| trg_ddt_righe_prelievi_a10_lotti_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'lotti', 'attivo', 'lotto_id', 'id')` |
| trg_ddt_righe_prelievi_a10_lotti_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'lotti', 'attivo', 'lotto_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ubic_arrivo_non_ritirata_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'ubicazioni', 'obsoleto_dal', 'ubicazione_arrivo_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ubic_arrivo_non_ritirata_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'ubicazioni', 'obsoleto_dal', 'ubicazione_arrivo_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ubicazione_non_ritirata_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'ubicazioni', 'obsoleto_dal', 'ubicazione_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ubicazione_non_ritirata_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'ubicazioni', 'obsoleto_dal', 'ubicazione_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ubicazioni_require_attivo_ins_708662 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'ubicazioni', 'attivo', 'ubicazione_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ubicazioni_require_attivo_ins_708662 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'ubicazioni', 'attivo', 'ubicazione_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ubicazioni_require_attivo_ins_b9ef73 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'ubicazioni', 'attivo', 'ubicazione_arrivo_id', 'id')` |
| trg_ddt_righe_prelievi_a10_ubicazioni_require_attivo_ins_b9ef73 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'ubicazioni', 'attivo', 'ubicazione_arrivo_id', 'id')` |
| trg_ddt_righe_prelievi_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_ddt_righe_prelievi_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_ddt_righe_prelievi_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_ddt_righe_prelievi_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_ddt_righe_prelievi_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('ddt_righe_prelievi_id')` |
| trg_ddt_righe_prelievi_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('ddt_righe_prelievi_id')` |
| trg_vendite_ddt_righe_prelievi_a10_sorgente_in_uscita_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_sorgente_in_uscita()` |

---
{% include-markdown "signature-core.md" %}
