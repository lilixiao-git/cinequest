

import consumer from "./consumer"

// Declare a variable to hold the subscription
let subscription;

document.addEventListener("turbo:load", function () {
    const messagesDiv = document.getElementById('chat-box');
    const messageForm = document.getElementById('message-form');
    const messageInput = document.getElementById('chat-input');

    if (!messagesDiv) {
        console.log('Chat box element not found');
        return;
    }

    const watchPartyId = messagesDiv.dataset.watchPartyId;
    if (!watchPartyId) {
        console.log('Watch party ID not found');
        return;
    }

    // Function to create the HTML for a new message
    function createMessageHtml(data) {
        return `
            <div class="flex items-start space-x-4 mb-4">
                <div class="flex-shrink-0 mt-4">
                    <img src="${data.user_avatar}" alt="${data.user_name}" class="rounded-full w-10 h-10">
                </div>
                <div class="flex-1">
                    <div class="flex items-center space-x-2">
                        <strong class="text-white">${data.user_name}</strong>
                        <span class="text-gray-500 text-sm">${data.timestamp}</span>
                    </div>
                    <p class="text-gray-300 mt-1 pb-2 border-b border-gray-700">${data.body}</p>
                </div>
            </div>
        `;
    }

    // Function to scroll to the bottom of the chat box
    function scrollToBottom() {
        messagesDiv.scrollTop = messagesDiv.scrollHeight;
    }

    // Handle form submission
    if (messageForm) {
        messageForm.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const messageBody = messageInput.value.trim();
            if (!messageBody) return;

            // Send message using Rails form submission
            const formData = new FormData(messageForm);
            fetch(messageForm.action, {
                method: 'POST',
                body: formData,
                headers: {
                    'X-CSRF-Token': document.querySelector("[name='csrf-token']").content,
                    'Accept': 'application/json'
                },
                credentials: 'same-origin'
            })
            .then(response => {
                if (response.ok) {
                    messageInput.value = '';
                } else {
                    console.error('Failed to send message');
                }
            })
            .catch(error => {
                console.error('Error:', error);
            });
        });

        // Handle Enter key press
        messageInput.addEventListener('keypress', function(e) {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                messageForm.dispatchEvent(new Event('submit'));
            }
        });
    }

    // Create the subscription to the WatchPartyChannel
    // If a subscription already exists, remove it
    if (subscription) {
        consumer.subscriptions.remove(subscription);
    }

    subscription = consumer.subscriptions.create(
        { channel: 'ApplicationCable::WatchPartyChannel', watch_party_id: watchPartyId }, 
        {
            connected() {
                console.log('Connected to the WatchPartyChannel');
            },
    
            disconnected() {
                console.log('Disconnected from the WatchPartyChannel');
            },
    
            received(data) {
                console.log("Received message:", data);
                const newMessageHtml = createMessageHtml(data);
                messagesDiv.insertAdjacentHTML('beforeend', newMessageHtml);
                scrollToBottom();
            }
        }
    );

    // Initial scroll to bottom
    scrollToBottom();
});