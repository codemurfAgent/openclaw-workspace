# AI Chatbot Widget - Embed Code Guide

## **Widget Integration Code**

### **Basic Embed (Copy & Paste)**

Add this code to your website's HTML before the closing `</body>` tag:

```html
<!-- AI Chatbot Widget -->
<script>
(function(w,d,s,o,f,js,fjs){
  w['ChatbotObject']=o;w[o]=w[o]||function(){
  (w[o].q=w[o].q||[]).push(arguments)};w[o].l=1*new Date();
  js=d.createElement(s),fjs=d.getElementsByTagName(s)[0];
  js.async=1;js.src=f;fjs.parentNode.insertBefore(js,fjs);
})(window,document,'script','chatbot','https://your-domain.vercel.app/widget.js');

// Initialize widget with your configuration
chatbot('init', {
  apiKey: 'YOUR_API_KEY',
  position: 'bottom-right',
  theme: 'light',
  colors: {
    primary: '#3B82F6',
    secondary: '#10B981',
    background: '#FFFFFF'
  }
});
</script>
```

### **Configuration Options**

```javascript
chatbot('init', {
  // Required
  apiKey: 'YOUR_API_KEY',
  
  // Position: 'bottom-right', 'bottom-left', 'top-right', 'top-left'
  position: 'bottom-right',
  
  // Theme: 'light', 'dark', 'custom'
  theme: 'light',
  
  // Custom Colors
  colors: {
    primary: '#3B82F6',      // Main brand color
    secondary: '#10B981',    // Accent color
    background: '#FFFFFF',   // Widget background
    text: '#1F2937',        // Text color
    border: '#E5E7EB'        // Border color
  },
  
  // Widget Behavior
  autoOpen: false,          // Auto-open on page load
  showBranding: true,       // Show "Powered by" branding
  allowMinimize: true,      // Allow users to minimize
  allowFullscreen: true,    // Allow fullscreen mode
  
  // Chat Settings
  welcomeMessage: "Hi! How can I help you today?",
  placeholder: "Type your message...",
  responseDelay: 1000,      // Delay before AI response (ms)
  
  // Advanced Options
  collectEmail: false,      // Collect user email
  collectName: false,       // Collect user name
  trackSessions: true,      // Track chat sessions
  analytics: true           // Enable analytics tracking
});
```

---

## **WordPress Integration**

### **Method 1: Plugin Installation**

1. Go to WordPress Admin → Plugins → Add New
2. Search for "AI Chatbot Widget"
3. Install and activate the plugin
4. Go to Settings → AI Chatbot Widget
5. Enter your API key
6. Configure appearance and behavior
7. Save settings

### **Method 2: Manual Code**

1. Go to WordPress Admin → Appearance → Theme Editor
2. Select your current theme
3. Open `footer.php`
4. Add the embed code before `</body>`
5. Update file

### **Method 3: Functions.php**

Add to your theme's `functions.php`:

```php
function add_chatbot_widget() {
    if (!is_admin()) {
        ?>
        <script>
        (function(w,d,s,o,f,js,fjs){
          w['ChatbotObject']=o;w[o]=w[o]||function(){
          (w[o].q=w[o].q||[]).push(arguments)};w[o].l=1*new Date();
          js=d.createElement(s),fjs=d.getElementsByTagName(s)[0];
          js.async=1;js.src=f;fjs.parentNode.insertBefore(js,fjs);
        })(window,document,'script','chatbot','https://your-domain.vercel.app/widget.js');

        chatbot('init', {
          apiKey: 'YOUR_API_KEY',
          position: 'bottom-right',
          theme: 'light'
        });
        </script>
        <?php
    }
}
add_action('wp_footer', 'add_chatbot_widget');
```

---

## **Shopify Integration**

### **Method 1: Theme Customization**

1. Go to Shopify Admin → Online Store → Themes
2. Click "Actions" → "Edit code" on your theme
3. Open `theme.liquid`
4. Add embed code before `</body>`
5. Save the file

### **Method 2: ScriptTag API**

Create a Shopify app to automatically add the widget:

```javascript
// Shopify ScriptTag creation
const response = await fetch('/admin/api/2023-10/script_tags.json', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'X-Shopify-Access-Token': accessToken
  },
  body: JSON.stringify({
    script_tag: {
      src: 'https://your-domain.vercel.app/shopify-widget.js',
      display_scope: 'all',
      event: 'onload'
    }
  })
});
```

---

## **Squarespace Integration**

1. Go to Website → Pages
2. Click "Settings" on your desired page
3. Go to "Advanced" → "Page Injection"
4. Add embed code to "Footer" section
5. Save changes

---

## **Wix Integration**

1. Go to Wix Editor → Settings
2. Click "Tracking & Analytics"
3. Click "New Tool" → "Custom"
4. Paste embed code in the "Head" section
5. Give it a name (e.g., "AI Chatbot")
6. Apply to all pages or specific pages
7. Save and publish

---

## **React Integration**

### **Custom Hook**

```javascript
// useChatbot.js
import { useEffect } from 'react';

export const useChatbot = (config) => {
  useEffect(() => {
    // Load chatbot script
    const script = document.createElement('script');
    script.src = 'https://your-domain.vercel.app/widget.js';
    script.async = true;
    
    script.onload = () => {
      if (window.chatbot) {
        window.chatbot('init', config);
      }
    };
    
    document.body.appendChild(script);
    
    return () => {
      document.body.removeChild(script);
    };
  }, [config]);
};
```

### **Component Usage**

```javascript
// ChatbotWidget.js
import React from 'react';
import { useChatbot } from './useChatbot';

const ChatbotWidget = () => {
  const config = {
    apiKey: 'YOUR_API_KEY',
    position: 'bottom-right',
    theme: 'light',
    colors: {
      primary: '#3B82F6',
      secondary: '#10B981'
    }
  };

  useChatbot(config);
  
  return null; // Component doesn't render anything
};

export default ChatbotWidget;
```

### **App Integration**

```javascript
// App.js
import React from 'react';
import ChatbotWidget from './ChatbotWidget';

function App() {
  return (
    <div className="App">
      <header className="App-header">
        <h1>Your Website</h1>
      </header>
      <main>
        {/* Your app content */}
      </main>
      <ChatbotWidget />
    </div>
  );
}

export default App;
```

---

## **Vue.js Integration**

### **Plugin**

```javascript
// chatbot.js
export default {
  install(Vue, options) {
    const script = document.createElement('script');
    script.src = 'https://your-domain.vercel.app/widget.js';
    script.async = true;
    
    script.onload = () => {
      if (window.chatbot) {
        window.chatbot('init', options);
      }
    };
    
    document.body.appendChild(script);
  }
};
```

### **Usage**

```javascript
// main.js
import Vue from 'vue';
import App from './App.vue';
import ChatbotPlugin from './chatbot';

Vue.use(ChatbotPlugin, {
  apiKey: 'YOUR_API_KEY',
  position: 'bottom-right',
  theme: 'light'
});

new Vue({
  render: h => h(App),
}).$mount('#app');
```

---

## **Angular Integration**

### **Service**

```typescript
// chatbot.service.ts
import { Injectable } from '@angular/core';

@Injectable({
  providedIn: 'root'
})
export class ChatbotService {
  
  loadChatbot(config: any) {
    const script = document.createElement('script');
    script.src = 'https://your-domain.vercel.app/widget.js';
    script.async = true;
    
    script.onload = () => {
      if ((window as any).chatbot) {
        (window as any).chatbot('init', config);
      }
    };
    
    document.body.appendChild(script);
  }
}
```

### **Component Usage**

```typescript
// app.component.ts
import { Component, OnInit } from '@angular/core';
import { ChatbotService } from './chatbot.service';

@Component({
  selector: 'app-root',
  templateUrl: './app.component.html'
})
export class AppComponent implements OnInit {
  
  constructor(private chatbotService: ChatbotService) {}
  
  ngOnInit() {
    this.chatbotService.loadChatbot({
      apiKey: 'YOUR_API_KEY',
      position: 'bottom-right',
      theme: 'light'
    });
  }
}
```

---

## **Advanced Customization**

### **Custom CSS Variables**

```css
:root {
  --chatbot-primary-color: #3B82F6;
  --chatbot-secondary-color: #10B981;
  --chatbot-background: #FFFFFF;
  --chatbot-text-color: #1F2937;
  --chatbot-border-color: #E5E7EB;
  --chatbot-border-radius: 8px;
  --chatbot-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
}

/* Custom widget styling */
.chatbot-widget {
  border-radius: var(--chatbot-border-radius);
  box-shadow: var(--chatbot-shadow);
}

.chatbot-message-bubble {
  background-color: var(--chatbot-primary-color);
}
```

### **Event Tracking**

```javascript
// Track custom events
chatbot('track', 'user_message', {
  message: 'Hello, I need help',
  timestamp: new Date().toISOString()
});

// Track conversions
chatbot('track', 'lead_generated', {
  email: 'user@example.com',
  source: 'chatbot'
});

// Custom callbacks
chatbot('on', 'message_sent', function(data) {
  console.log('User sent:', data.message);
});

chatbot('on', 'chatbot_response', function(data) {
  console.log('Chatbot responded:', data.response);
});
```

---

## **Troubleshooting**

### **Common Issues**

1. **Widget not appearing**
   - Check API key is valid
   - Verify script is loading (check browser console)
   - Ensure no CSS conflicts

2. **Chatbot not responding**
   - Check network connection
   - Verify API endpoint is accessible
   - Check browser console for errors

3. **Styling issues**
   - Use browser inspector to identify conflicts
   - Check z-index values
   - Verify responsive design

### **Debug Mode**

```javascript
// Enable debug mode
chatbot('debug', true);

// Get current configuration
const config = chatbot('config');

// Get widget instance
const widget = chatbot('instance');
```

---

## **Performance Optimization**

### **Lazy Loading**

```javascript
// Load widget on user interaction
document.addEventListener('scroll', function() {
  if (!window.chatbotLoaded && window.scrollY > 500) {
    loadChatbotWidget();
    window.chatbotLoaded = true;
  }
});
```

### **Preloading**

```html
<!-- Preload widget script -->
<link rel="preload" href="https://your-domain.vercel.app/widget.js" as="script">
```

---

## **Security Considerations**

- Always use HTTPS for widget script
- Validate API keys on server-side
- Implement rate limiting
- Sanitize user inputs
- Use Content Security Policy (CSP)

---

## **Support**

For integration support:
- Email: support@your-domain.com
- Documentation: https://docs.your-domain.com
- API Reference: https://api.your-domain.com