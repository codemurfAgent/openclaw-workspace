// 💬 Customer Support Chat Widget - Revenue Ready Frontend
// Integrates with deployed backend for instant revenue

class CustomerSupportChatWidget {
  constructor(config = {}) {
    this.apiUrl = config.apiUrl || 'https://your-app.vercel.app';
    this.position = config.position || 'bottom-right';
    this.primaryColor = config.primaryColor || '#007bff';
    this.isMinimized = false;
    this.isOpen = false;
  }

  // Initialize widget
  init() {
    this.createWidgetHTML();
    this.attachEventListeners();
    this.loadConversation();
    console.log('💬 Customer Support Chat Widget Initialized');
  }

  // Create widget HTML
  createWidgetHTML() {
    const widgetHTML = `
      <div id="chat-widget" style="position: fixed; ${this.position}: 20px; z-index: 9999;">
        <!-- Chat Button -->
        <div id="chat-button" style="
          background: ${this.primaryColor};
          color: white;
          border: none;
          border-radius: 50%;
          width: 60px;
          height: 60px;
          cursor: pointer;
          box-shadow: 0 4px 12px rgba(0,0,0,0.15);
          display: flex;
          align-items: center;
          justify-content: center;
          font-size: 24px;
          transition: all 0.3s ease;
        ">
          💬
        </div>

        <!-- Chat Window -->
        <div id="chat-window" style="
          display: none;
          position: absolute;
          bottom: 80px;
          width: 350px;
          height: 500px;
          background: white;
          border-radius: 12px;
          box-shadow: 0 10px 40px rgba(0,0,0,0.2);
          flex-direction: column;
          border: 1px solid #e0e0e0;
        ">
          <!-- Header -->
          <div id="chat-header" style="
            background: ${this.primaryColor};
            color: white;
            padding: 15px;
            border-radius: 12px 12px 0 0;
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-weight: bold;
          ">
            <span>Customer Support</span>
            <button id="minimize-chat" style="
              background: none;
              border: none;
              color: white;
              font-size: 18px;
              cursor: pointer;
            ">−</button>
          </div>

          <!-- Messages Area -->
          <div id="chat-messages" style="
            flex: 1;
            padding: 15px;
            overflow-y: auto;
            font-size: 14px;
            line-height: 1.4;
          ">
            <div class="welcome-message" style="
              background: #f8f9fa;
              padding: 10px;
              border-radius: 8px;
              margin-bottom: 10px;
              border-left: 4px solid ${this.primaryColor};
            ">
              👋 Hello! I'm your customer support assistant. How can I help you today?
            </div>
          </div>

          <!-- Input Area -->
          <div id="chat-input-area" style="
            padding: 15px;
            border-top: 1px solid #e0e0e0;
            display: flex;
            gap: 10px;
          ">
            <input 
              type="text" 
              id="chat-input" 
              placeholder="Type your message..." 
              style="
                flex: 1;
                padding: 10px;
                border: 1px solid #ddd;
                border-radius: 6px;
                font-size: 14px;
                outline: none;
              "
            />
            <button id="send-message" style="
              background: ${this.primaryColor};
              color: white;
              border: none;
              padding: 10px 20px;
              border-radius: 6px;
              cursor: pointer;
              font-weight: bold;
            ">Send</button>
          </div>
        </div>
      </div>
    `;

    // Add widget to page
    document.body.insertAdjacentHTML('beforeend', widgetHTML);
  }

  // Attach event listeners
  attachEventListeners() {
    const chatButton = document.getElementById('chat-button');
    const minimizeChat = document.getElementById('minimize-chat');
    const chatInput = document.getElementById('chat-input');
    const sendButton = document.getElementById('send-message');

    // Toggle chat window
    chatButton.addEventListener('click', () => {
      this.toggleChatWindow();
    });

    // Minimize chat
    minimizeChat.addEventListener('click', () => {
      this.minimizeChat();
    });

    // Send message
    const sendMessage = async () => {
      const message = chatInput.value.trim();
      if (message) {
        await this.sendMessage(message);
        chatInput.value = '';
      }
    };

    sendButton.addEventListener('click', sendMessage);
    chatInput.addEventListener('keypress', (e) => {
      if (e.key === 'Enter') {
        sendMessage();
      }
    });
  }

  // Toggle chat window
  toggleChatWindow() {
    const chatWindow = document.getElementById('chat-window');
    const chatButton = document.getElementById('chat-button');

    if (this.isOpen) {
      chatWindow.style.display = 'none';
      chatButton.innerHTML = '💬';
      this.isOpen = false;
    } else {
      chatWindow.style.display = 'flex';
      chatButton.innerHTML = '✕';
      this.isOpen = true;
    }
  }

  // Minimize chat
  minimizeChat() {
    const chatWindow = document.getElementById('chat-window');
    chatWindow.style.display = 'none';
    this.isMinimized = true;
    document.getElementById('chat-button').innerHTML = '💬';
  }

  // Send message to backend
  async sendMessage(message) {
    try {
      // Add user message to chat
      this.addMessageToChat(message, 'user');

      // Show typing indicator
      this.showTypingIndicator();

      // Generate unique customer ID (in production, use auth)
      const customerId = this.getCustomerId();

      // Send to backend
      const response = await fetch(`${this.apiUrl}/api/chat`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message,
          customerId
        })
      });

      const data = await response.json();

      // Remove typing indicator
      this.hideTypingIndicator();

      // Add bot response to chat
      if (data.success) {
        this.addBotResponse(data.data);
      } else {
        this.addMessageToChat('Sorry, I encountered an error. Please try again.', 'error');
      }

    } catch (error) {
      console.error('Chat widget error:', error);
      this.hideTypingIndicator();
      this.addMessageToChat('Connection error. Please try again.', 'error');
    }
  }

  // Add message to chat
  addMessageToChat(message, sender = 'user') {
    const messagesContainer = document.getElementById('chat-messages');
    
    const messageElement = document.createElement('div');
    messageElement.style.cssText = `
      margin-bottom: 10px;
      padding: 8px 12px;
      border-radius: 8px;
      max-width: 80%;
      ${sender === 'user' ? `
        background: #007bff;
        color: white;
        margin-left: auto;
        text-align: right;
      ` : `
        background: #f1f3f4;
        color: #333;
        margin-right: auto;
      `}
    `;

    messageElement.innerHTML = message;
    messagesContainer.appendChild(messageElement);
    this.scrollToBottom();
  }

  // Add bot response with actions
  addBotResponse(response) {
    let messageHTML = response.message;

    // Add action buttons if available
    if (response.data && response.data.actions) {
      const buttonsHTML = response.data.actions.map(action => 
        `<button class="chat-action-btn" data-action="${action.action}" style="
          background: ${this.primaryColor};
          color: white;
          border: none;
          padding: 8px 12px;
          border-radius: 4px;
          margin: 5px 5px 5px 0;
          cursor: pointer;
          font-size: 12px;
        ">${action.text}</button>`
      ).join('');

      messageHTML += `<div class="chat-actions">${buttonsHTML}</div>`;
    }

    // Add message with actions
    const messagesContainer = document.getElementById('chat-messages');
    const messageElement = document.createElement('div');
    messageElement.style.cssText = `
      margin-bottom: 15px;
      padding: 10px;
      border-radius: 8px;
      background: #f1f3f4;
      color: #333;
      max-width: 80%;
      margin-right: auto;
      border-left: 3px solid ${this.primaryColor};
    `;
    
    messageElement.innerHTML = `
      <div style="font-weight: bold; margin-bottom: 5px;">🤖 Support Assistant</div>
      <div>${messageHTML}</div>
      <div style="font-size: 11px; color: #666; margin-top: 5px;">
        ${new Date().toLocaleTimeString()}
      </div>
    `;

    messagesContainer.appendChild(messageElement);
    this.scrollToBottom();

    // Attach action button listeners
    const actionButtons = messageElement.querySelectorAll('.chat-action-btn');
    actionButtons.forEach(btn => {
      btn.addEventListener('click', () => {
        this.handleAction(btn.dataset.action);
      });
    });
  }

  // Handle action buttons
  handleAction(action) {
    switch (action) {
      case 'escalate':
        this.addMessageToChat('Connecting you to a human agent...', 'system');
        // In production, this would trigger escalation
        break;
      case 'troubleshoot':
        this.addMessageToChat('Let me help you troubleshoot this issue...', 'system');
        break;
      case 'start_refund':
        this.addMessageToChat('I can help you process a refund. Please provide your order number.', 'system');
        break;
      case 'refund_policy':
        this.addMessageToChat('Our refund policy allows returns within 30 days of purchase...', 'system');
        break;
      default:
        this.addMessageToChat(`Processing action: ${action}...`, 'system');
    }
  }

  // Show typing indicator
  showTypingIndicator() {
    const messagesContainer = document.getElementById('chat-messages');
    const typingElement = document.createElement('div');
    typingElement.id = 'typing-indicator';
    typingElement.style.cssText = `
      margin-bottom: 10px;
      padding: 8px 12px;
      border-radius: 8px;
      background: #f1f3f4;
      color: #666;
      font-style: italic;
      max-width: 80%;
      margin-right: auto;
      border-left: 3px solid ${this.primaryColor};
    `;
    typingElement.innerHTML = '🤖 Support Assistant is typing...';
    messagesContainer.appendChild(typingElement);
    this.scrollToBottom();
  }

  // Hide typing indicator
  hideTypingIndicator() {
    const typingIndicator = document.getElementById('typing-indicator');
    if (typingIndicator) {
      typingIndicator.remove();
    }
  }

  // Get customer ID
  getCustomerId() {
    let customerId = localStorage.getItem('chat_customer_id');
    
    if (!customerId) {
      customerId = 'customer_' + Math.random().toString(36).substring(2, 15);
      localStorage.setItem('chat_customer_id', customerId);
    }
    
    return customerId;
  }

  // Load previous conversation
  async loadConversation() {
    try {
      const customerId = this.getCustomerId();
      const response = await fetch(`${this.apiUrl}/api/conversation/${customerId}`);
      const data = await response.json();

      if (data.success && data.data.length > 0) {
        const messagesContainer = document.getElementById('chat-messages');
        
        // Show conversation history
        data.data.forEach(msg => {
          if (msg.user) {
            this.addMessageToChat(msg.user, 'user');
          }
          if (msg.bot) {
            this.addBotResponse(msg.bot);
          }
        });
      }
    } catch (error) {
      console.log('No previous conversation found');
    }
  }

  // Scroll to bottom
  scrollToBottom() {
    const messagesContainer = document.getElementById('chat-messages');
    messagesContainer.scrollTop = messagesContainer.scrollHeight;
  }

  // Show notification
  showNotification(message) {
    if ('Notification' in window && Notification.permission === 'granted') {
      new Notification('Customer Support', {
        body: message,
        icon: 'https://your-domain.com/chat-icon.png'
      });
    }
  }

  // Request notification permission
  requestNotificationPermission() {
    if ('Notification' in window && Notification.permission === 'default') {
      Notification.requestPermission();
    }
  }
}

// Auto-initialize when DOM is ready
document.addEventListener('DOMContentLoaded', () => {
  // Request notification permission
  if (typeof CustomerSupportChatWidget !== 'undefined') {
    const chatWidget = new CustomerSupportChatWidget();
    chatWidget.requestNotificationPermission();
    
    // Initialize widget
    if (window.location.hostname !== 'localhost') {
      chatWidget.init();
    }
  }
});

// Export for manual initialization
if (typeof module !== 'undefined' && module.exports) {
  module.exports = CustomerSupportChatWidget;
}