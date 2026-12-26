// Scopo: Store Pinia per l'assistente AI — stato conversazione, invio
//        messaggi, conferma operazioni in scrittura.
//
//        Convertito da composable module-scope (`core/composables/useAiAssistant.js`)
//        in pinia store per rientrare nel reset centralizzato al logout
//        (plugin `autoResetPlugin`, flag `userScoped: true`). Prima del
//        refactor, lo state era `const ref()` a livello di modulo e
//        sopravviveva al logout causando leak cross-user sullo stesso
//        browser.
//
//        ⛔ Una proposta di scrittura sta nel MESSAGGIO che la mostra
//        (`msg.conferme`), e «Conferma» manda il suo identificativo: con due
//        proposte aperte si esegue quella che l'utente ha davanti (S-8 di
//        brief-be-fe-db-verifica-sicurezza-2026-12).

import { defineStore } from 'pinia'
import { ref } from 'vue'
import { routerApp } from '../core/routerApp'
import { queryAI } from '../core/api/ai-api'
import { useApiHandler } from '../core/composables/useApiHandler'

// Scopo: rimuove residui tecnici dalla risposta LLM (tag XML, blocchi tool_use).
function cleanResponse(text) {
  if (!text) return ''
  return text
    .replace(/<[a-z_]+>[\s\S]*?<\/[a-z_]+>/gi, '')
    .replace(/```[\s\S]*?```/g, '')
    .replace(/\n{3,}/g, '\n\n')
    .trim()
}

export const useAiStore = defineStore('ai', () => {
  const conversationId = ref(null)
  const messages = ref([])

  // useApiHandler espone un ref `loading` locale: lo proxiamo come
  // ref dello store cosi' i consumer hanno un loading coerente con
  // le chiamate AI orchestrate qui.
  const { execute, loading } = useApiHandler()

  // Scopo: processa la risposta del backend e aggiorna lo stato.
  function _handleResponse(data) {
    if (!data) {
      messages.value.push({ role: 'assistant', content: '', error: true })
      return
    }

    conversationId.value = data.conversation_id

    messages.value.push({
      role: 'assistant',
      content: cleanResponse(data.response),
      actions: (data.actions || []).filter(a => a.type !== 'confirm'),
      toolsUsed: data.tools_used || [],
      hasMore: data.has_more || false,
      conferme: (data.actions || [])
        .filter(a => a.type === 'confirm')
        .map(a => ({ confirmationId: a.confirmation_id, summary: a.label })),
    })
  }

  // Scopo: toglie dalla chat una proposta a cui si e' risposto. Si toglie
  //        PRIMA della chiamata: il server la consuma una volta sola.
  function _togliProposta(confirmationId) {
    for (const msg of messages.value) {
      if (msg.conferme) {
        msg.conferme = msg.conferme.filter(c => c.confirmationId !== confirmationId)
      }
    }
  }

  // Scopo: invia un messaggio all'assistente AI e aggiorna la conversazione.
  async function sendMessage(text) {
    if (!text || !text.trim()) return

    messages.value.push({ role: 'user', content: text.trim() })

    const data = await execute(
      () => queryAI(text.trim(), conversationId.value),
      { silent: true }
    )
    _handleResponse(data)
  }

  // Scopo: conferma UNA proposta di scrittura, quella col suo identificativo.
  async function confirmOperation(confirmationId) {
    if (!confirmationId || !conversationId.value) return

    _togliProposta(confirmationId)
    messages.value.push({ role: 'user', content: 'Confermo l\'operazione.' })

    const data = await execute(
      () => queryAI('__confirm__', conversationId.value, confirmationId),
      { silent: true }
    )
    _handleResponse(data)
  }

  // Scopo: annulla UNA proposta di scrittura (pulisce anche il backend).
  async function cancelOperation(confirmationId) {
    if (!confirmationId || !conversationId.value) return

    _togliProposta(confirmationId)
    await execute(
      () => queryAI('__cancel__', conversationId.value, confirmationId),
      { silent: true }
    )
    messages.value.push({
      role: 'assistant',
      content: 'Operazione annullata.',
    })
  }

  // Scopo: esegue un'azione di navigazione suggerita dall'AI.
  function executeAction(action) {
    if (action.type === 'navigate' && action.route) {
      routerApp().push(action.route)
    }
  }

  // Scopo: resetta la conversazione per iniziarne una nuova (azione utente).
  function clearConversation() {
    conversationId.value = null
    messages.value = []
  }

  return {
    // state
    conversationId,
    messages,
    loading,
    // actions
    sendMessage,
    confirmOperation,
    cancelOperation,
    executeAction,
    clearConversation,
    // Contratto plugin autoReset: `clearUserState` e' la primitiva che il
    // reset centralizzato chiama al logout. Alias di clearConversation
    // perche' sono effettivamente lo stesso reset (tutti i ref a initial).
    clearUserState: clearConversation
  }
}, {
  userScoped: true
})
