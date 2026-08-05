import {
  createCard,
  createButton,
  createBadge,
  createInput,
  showToast
} from '@/design_system/index.js';
import {
  conversationContextManager,
  spaceContextManager
} from '@/core/index.js';

export function renderAiAssistantHubView(container) {
  container.innerHTML = '';

  const wrapper = document.createElement('div');
  wrapper.className = 'vys-ai-hub';

  // --- TOP CONTROL BAR & AI QUICK TOOLS ---
  const controlCard = createCard({
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '14px';

      const activeSpc = spaceContextManager.activeSpace;

      box.innerHTML = `
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;">
          <div>
            <span class="text-label-sm text-muted">Active Workspace Context:</span>
            <h2 class="text-headline-lg">🤖 AI Assistant Hub (${activeSpc ? activeSpc.icon + ' ' + activeSpc.name : 'All Spaces'})</h2>
          </div>
        </div>
      `;

      // Quick Tools Buttons
      const toolsRow = document.createElement('div');
      toolsRow.style.display = 'flex';
      toolsRow.style.gap = '8px';
      toolsRow.style.flexWrap = 'wrap';

      const tools = [
        { label: '📊 Weekly Review', intent: 'weekly_review' },
        { label: '📝 Summarize Notes', intent: 'summarize_notes' },
        { label: '📈 Analyze Progress', intent: 'analyze_progress' },
        { label: '✅ Create Task', intent: 'create_task' }
      ];

      tools.forEach((t) => {
        toolsRow.appendChild(
          createButton({
            label: t.label,
            variant: 'secondary',
            size: 'sm',
            onClick: () => {
              showToast({ type: 'info', message: `Executing AI Tool: ${t.label}` });
              conversationContextManager.sendMessage(`Run tool: ${t.label}`, t.intent);
            }
          })
        );
      });

      box.appendChild(toolsRow);
      return box;
    })()
  });
  wrapper.appendChild(controlCard);

  // --- CHAT INTERFACE CARD ---
  const chatCard = document.createElement('div');
  chatCard.className = 'vys-ai-chat-box';

  const messagesContainer = document.createElement('div');
  messagesContainer.className = 'vys-ai-chat-messages';
  chatCard.appendChild(messagesContainer);

  // Input Row
  const inputRow = document.createElement('div');
  inputRow.className = 'vys-ai-input-row';

  const messageInput = createInput({
    placeholder: 'Ask AI Assistant or search active workspace...',
    id: 'ai-chat-input'
  });
  messageInput.style.flex = '1';

  const sendBtn = createButton({
    label: 'Send',
    icon: '✨',
    variant: 'primary',
    size: 'sm',
    onClick: handleSend
  });

  inputRow.appendChild(messageInput);
  inputRow.appendChild(sendBtn);
  chatCard.appendChild(inputRow);

  wrapper.appendChild(chatCard);
  container.appendChild(wrapper);

  // Subscribe to ConversationContextManager
  const unsubscribeConv = conversationContextManager.subscribe((state) => {
    renderMessages(state.activeConversation, state.isProcessing);
  });

  const unsubscribeSpaces = spaceContextManager.subscribe(() => {
    conversationContextManager.refresh();
  });

  function renderMessages(conversation, isProcessing) {
    messagesContainer.innerHTML = '';

    // Welcome System Banner
    const welcomeBanner = document.createElement('div');
    welcomeBanner.style.background = 'var(--color-bg)';
    welcomeBanner.style.padding = '12px 16px';
    welcomeBanner.style.borderRadius = 'var(--radius-xl)';
    welcomeBanner.style.border = '1px solid var(--color-border)';

    const activeSpc = spaceContextManager.activeSpace;
    welcomeBanner.innerHTML = `
      <div style="display:flex;align-items:center;gap:8px;">
        <span style="font-size:18px;">💡</span>
        <strong style="font-size:14px;">Connected to Active Workspace: "${activeSpc ? activeSpc.name : 'All Spaces'}"</strong>
      </div>
      <p class="text-body-md text-muted" style="margin-top:4px;font-size:13px;">
        Vysera AI Assistant secara otomatis membaca konteks Tasks, Notes, Files, Calendar, dan Activity Feed tanpa menyalin data. Gunakan tombol Quick Tools di atas atau ketik pertanyaan di bawah.
      </p>
    `;
    messagesContainer.appendChild(welcomeBanner);

    if (conversation && conversation.messages.length > 0) {
      conversation.messages.forEach((msg) => {
        const msgEl = document.createElement('div');
        msgEl.className = `vys-ai-msg vys-ai-msg--${msg.role}`;

        let textContent = msg.content.replace(/\n/g, '<br>');

        msgEl.innerHTML = `<div>${textContent}</div>`;

        // Render Tool Execution Badges if any
        if (msg.toolCalls && msg.toolCalls.length > 0) {
          const toolsBox = document.createElement('div');
          toolsBox.style.display = 'flex';
          toolsBox.style.gap = '6px';
          toolsBox.style.marginTop = '4px';

          msg.toolCalls.forEach((tc) => {
            toolsBox.appendChild(
              createBadge({
                label: `🔧 Executed Tool: ${tc.name}`,
                variant: 'teal'
              })
            );
          });
          msgEl.appendChild(toolsBox);
        }

        messagesContainer.appendChild(msgEl);
      });
    }

    if (isProcessing) {
      const loadingEl = document.createElement('div');
      loadingEl.className = 'vys-ai-msg vys-ai-msg--assistant';
      loadingEl.innerHTML = `<em>🤖 AI Workspace Assistant is thinking and querying tools...</em>`;
      messagesContainer.appendChild(loadingEl);
    }

    messagesContainer.scrollTop = messagesContainer.scrollHeight;
  }

  async function handleSend() {
    const textInputEl = messageInput.querySelector('input');
    const val = textInputEl.value.trim();
    if (val) {
      textInputEl.value = '';
      await conversationContextManager.sendMessage(val);
    }
  }

  messageInput.querySelector('input').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') handleSend();
  });

  // Initialize
  conversationContextManager.init();

  return {
    unsubscribe: () => {
      unsubscribeConv();
      unsubscribeSpaces();
    }
  };
}
