// app/javascript/channels/watch_party_channel.js
import consumer from './consumer';

document.addEventListener("turbo:load", function () {
    const messagesDiv = document.getElementById('chat-box');
    if (!messagesDiv) {
        console.error('Chat box element not found');
        return;
    }

    const watchPartyId = messagesDiv.dataset.watchPartyId;
    if (!watchPartyId) {
        console.error('Watch party ID not found');
        return;
    }

    // Function to create the HTML for a new message
    function createMessageHtml(data) {
        return `
            <div class="flex-shrink-0 mt-4">
                <img src="${data.user_avatar || 'default_avatar.png'}" alt="${data.user_name}" class="rounded-full w-10 h-10">
            </div>
            <div class="flex-1">
                <div class="flex items-center space-x-2">
                    <strong class="text-white">${data.user_name}</strong>
                    <span class="text-gray-500 text-sm">${data.timestamp}</span>
                </div>
                <p class="text-gray-300 mt-1 pb-2 border-b border-gray-700">${data.body}</p>
            </div>
        `;
    }

    // Function to scroll to the bottom of the chat box
    function scrollToBottom() {
        messagesDiv.scrollTop = messagesDiv.scrollHeight;
    }

    // Create the subscription to the WatchPartyChannel
    consumer.subscriptions.create({ channel: 'ApplicationCable::WatchPartyChannel', watch_party_id: watchPartyId }, {
        connected() {
            console.log('Connected to the WatchPartyChannel');
        },

        disconnected() {
            console.log('Disconnected from the WatchPartyChannel');
        },

        received(data) {
            console.log("Received data:", data); // Log received data

            // Create and insert the new message HTML
            const newMessageHtml = createMessageHtml(data);
            messagesDiv.insertAdjacentHTML('beforeend', newMessageHtml);
            scrollToBottom(); // Scroll to the bottom after adding a new message
        }
    });
});