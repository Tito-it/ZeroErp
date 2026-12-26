// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la CORREZIONE di una fattura numerata, che tiene numero e data
//        (brief-db-be-correzione-fattura-numerata §7.4): le due azioni per la
//        barra del `FatturaDrawer`, «Correggi» e «Chiudi correzione», coi loro
//        gesti.
//
// ⛔ QUI NON SI DECIDE CHE COSA E' CORREGGIBILE: il dettaglio porta
//    `correzione.motivi`, dalla stessa funzione con cui il verbo rifiuta
//    (`script.fn_check_fattura_correggibile`). Lo stato spegne «Correggi» col
//    primo motivo; il permesso la nasconde (`action`, lo applica la barra).
// ⭐ Aperta e chiudibile si escludono: a video c'e' sempre UNA delle due.
// ------------------------------------------------------------
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useChiaveGesto } from '../../core/composables/useChiaveGesto'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useNotify } from '../../core/composables/useNotify'
import { MANAGE_ICONS } from '../../core/constants'
import { labelOrCode } from '../../core/utils/i18nLabel'
import { apriCorrezione, chiudiCorrezione } from '../api/fatture'
import { AZIONE_CORREGGI_FATTURA } from '../constants'

// `dettaglio`: ref del dettaglio fattura. `getId`: l'id a video, come funzione.
// `onCambiata`: la fattura e' un'altra cosa, chi la mostra rilegge.
export function useCorrezioneFattura({ dettaglio, getId, onCambiata }) {
  const { t, te } = useI18n()
  const notify = useNotify()
  const { confirmAction } = useConfirmAction()
  const { execute, loading, campiErrati } = useApiHandler()
  const gestoApri = useChiaveGesto()
  const gestoChiudi = useChiaveGesto()

  const motivoVisibile = ref(false)
  const aperta = computed(() => dettaglio.value?.correzione?.aperta ?? null)

  // Il primo motivo: e' quello che il verbo solleverebbe.
  const blocco = computed(() => {
    const m = dettaglio.value?.correzione?.motivi?.[0]
    return m ? labelOrCode(t, te, m.reason_key, m.reason ?? m.codice, m.valori ?? []) : null
  })

  const azioni = computed(() => {
    if (!dettaglio.value?.correzione) return []
    const comune = {
      kind: 'state', action: AZIONE_CORREGGI_FATTURA, hideWhenReadonly: true,
    }
    if (aperta.value) {
      return [{
        ...comune,
        key: 'chiudi_correzione',
        label: t('vendite.fatture.correzione.azione_chiudi'),
        icon: MANAGE_ICONS.CONFIRM,
        severity: 'success',
        disabled: loading.value,
        command: chiediChiusura,
      }]
    }
    return [{
      ...comune,
      key: 'correggi',
      label: t('vendite.fatture.correzione.azione_apri'),
      icon: MANAGE_ICONS.EDIT,
      severity: 'warn',
      disabled: Boolean(blocco.value) || loading.value,
      tooltip: blocco.value ?? undefined,
      command: () => { gestoApri.azzera(); motivoVisibile.value = true },
    }]
  })

  // Scopo: apre la correzione. A un rifiuto che nomina il campo il dialog
  //        resta aperto; ogni altro dice che la situazione e' cambiata.
  async function apri(motivo) {
    const id = getId()
    const corpo = { motivo }
    const res = await execute(
      () => gestoApri.invia({ id, ...corpo }, (config) => apriCorrezione(id, corpo, config)),
      { successMessage: t('vendite.fatture.correzione.aperta_ok') },
    )
    if (res === null && campiErrati.value.length) return
    motivoVisibile.value = false
    onCambiata(id)
  }

  function chiediChiusura() {
    gestoChiudi.azzera()
    confirmAction({
      header: t('vendite.fatture.correzione.azione_chiudi'),
      message: t('vendite.fatture.correzione.chiudi_conferma'),
      acceptLabel: t('vendite.fatture.correzione.azione_chiudi'),
      onAccept: chiudi,
    })
  }

  // Scopo: rigenera e chiude. A un rifiuto la frase del database dice che cosa
  //        sistemare. ⚠️ Si rilegge anche allora: di norma la correzione e'
  //        ancora aperta, ma puo' averla chiusa un altro, o questa stessa
  //        chiamata se si e' persa solo la risposta.
  async function chiudi() {
    const id = getId()
    const res = await execute(
      () => gestoChiudi.invia({ id }, (config) => chiudiCorrezione(id, config)),
    )
    if (res === null) {
      onCambiata(id)
      return
    }
    notify.success(t('vendite.fatture.correzione.chiusa_ok'))
    // V-4: il plafond che non basta non ferma, ma si dice.
    if (res.righe_scoperte > 0) {
      notify.warn(t('vendite.fatture.correzione.plafond_scoperto', { n: res.righe_scoperte }))
    }
    onCambiata(id)
  }

  return { aperta, azioni, motivoVisibile, apri, loading, campiErrati }
}
